# 12 — NPC and party AI budget and off-screen simulation

**Target file:** `docs/research/12-npc-party-ai-offscreen-simulation.md`
**Scope:** System Lands (RBX) only. This extends [04 — Roblox camera, controls, and streaming](04-roblox-camera-controls-streaming.md), especially §3.3–3.5, from one party to many settlements. World streaming is covered separately in [11 — Region and world streaming](11-region-world-streaming.md).
**Status:** Research and proposals. Not canon; requires lead review and owner approval.

Sections marked **Verified** cite sources read on 2026-12-28. All System Lands values below are **proposals** to tune, except the prototype baselines quoted from [05](05-original-system-lands-audit.md#3-runtime-registry-prototype-baselines). No performance tests were run for this report.

## 1. Limits: documented and community (Q1)

### Official Roblox documentation

| Area | Verified fact | Source |
| --- | --- | --- |
| NPC count | The official NPC, pathfinding, and performance pages reviewed here state **no maximum number of NPCs** and no guaranteed safe count. | [Improving performance](https://create.roblox.com/docs/performance-optimization/improve) |
| Humanoids | Humanoids have a significant computation cost. Roblox advises disabling unused states, using AnimationController for static NPCs or custom movement, pooling models, and spawning NPCs only near users. | [Improving performance](https://create.roblox.com/docs/performance-optimization/improve) |
| Model changes | Long `updateInvalidatedFastClusters` tags (over 4 ms) often signal excessive invalidation from instantiating or modifying avatars. Moving skinned meshes without a Humanoid can also rebuild clusters, while adding a Humanoid adds overhead; benchmark both. | [Improving performance](https://create.roblox.com/docs/performance-optimization/improve) |
| Animations | Server-run NPC animations run on the server and replicate; Roblox suggests client-side NPC animations. `Animator.PreferLodEnabled` defaults to true and may reduce evaluation for remotely simulated characters by distance, screen coverage, and frame budget. | [Improving performance](https://create.roblox.com/docs/performance-optimization/improve), [Animator](https://create.roblox.com/docs/reference/engine/classes/Animator) |
| Pathfinding | Direct start-to-finish distance must not exceed **3,000 studs**; a computation may exhaust a **20,000-node** budget; waypoints below Y −65,536 or above Y 65,536 are ignored. No public per-second request quota was found in these pages. | [Pathfinding](https://create.roblox.com/docs/characters/pathfinding) |
| Time | Server heartbeat is capped at 60 FPS; a 60 FPS frame is 16.67 ms. Luau runs synchronously and blocks the main thread unless run in parallel, so long work should be split up. | [Identifying performance issues](https://create.roblox.com/docs/performance-optimization/identify), [Improving performance](https://create.roblox.com/docs/performance-optimization/improve) |
| Server memory | Total is `6.25 GiB + (100 MiB × largest number of connected players)`. Roblox advises staying below 50%. `ServerLowMemoryWarning` gives early warning. This is total server memory, not an NPC allowance. | [Identifying performance issues](https://create.roblox.com/docs/performance-optimization/identify), [Monitoring](https://create.roblox.com/docs/performance-optimization/monitor) |

### Community observations (not guarantees)

| Observation | Source |
| --- | --- |
| One developer said they had seen people run around 20 or 30 Humanoid NPCs with raycasting and no other optimization. It is anecdotal. | [DevForum thread](https://devforum.roblox.com/t/how-laggy-are-humanoid-npcs-how-many-is-a-lot/3894280) |

**Opinion:** Roblox gives cost guidance rather than fixed caps. Set our own caps from the benchmark in section 7, starting conservatively.

### Reference games (verified)

- **Kenshi:** the developers described loading nine zones around the camera and simulating everything in them. Because terrain is not in memory outside those zones, characters sent farther away use an abstract global road system for AI. [Rock Paper Shotgun interview](https://www.rockpapershotgun.com/how-kenshis-world-is-designed-not-to-care-about-you)
- **RimWorld:** caravans travel on the world map, eat carried food, and may forage. Their status persists into a map if an event creates one. [RimWorld Wiki: Caravan](https://rimworldwiki.com/wiki/Caravan) Multiple colonies are limited by default; one community guide attributes the default of one colony to performance. [Community guide](https://rimworldhub.com/post/second_colony_survival_in_rimworld_avoid_this_nightmare)
- **Wartales:** the upper layer is an overworld where the warband travels between landmarks, and fights switch to battle. [PC Gamer review](https://www.pcgamer.com/wartales-review-the-mercenary-life-isnt-flashy-but-it-is-rewarding) Travel posts keep companions and items physically at that post. [Pro Game Guides](https://progameguides.com/wartales/wartales-travel-post-guide/)
- **Romestead:** citizens need food and sleep, and eat from Food Storage at the beginning of the day. [Romestead Wiki: Citizens](https://romestead.wiki.gg/wiki/Citizens) A daily scheduled meal is an example of avoiding per-frame needs checks.
- **RuneScape: Dragonwilds:** dedicated servers host persistent game instances independent of a player's client. [Dragonwilds Wiki](https://dragonwilds.runescape.wiki/w/Dedicated_Servers) This shows persistence, not how its distant NPCs are simulated.

I found no developer description of the internal off-screen simulation in Wartales, Romestead, or Dragonwilds. Kenshi is the clearest developer source for switching to abstract travel.

## 2. Proposed tiered simulation (Q2)

Keep one authoritative record per character in the engine-agnostic core. A Roblox rig only displays that record. Only one tier may advance a given character at a time.

Measure areas in 32×32-tile Local Cells, because no stud size is fixed. Use the active party and every split expedition member as anchors. Camera and preview views do not change simulation tiers; preview cells show terrain only.

| Tier | Enters when | Output | Decision rate | Rigs and animation |
| --- | --- | --- | --- | --- |
| **A — Full** | In the 3×3 window around an anchor; or pinned (see below) | Full combat, perception, individual avoidance, work cycles | Party and active combat 10 Hz; other full NPCs 5 Hz | Full rig; client animations for nearby NPCs |
| **B — Reduced** | In the outer ring of the 5×5 window | Same jobs and recipes; follow cached tile routes; sense only coarse threats | 1–2 Hz perception and decisions | Lightweight rig only if visible; otherwise hidden. No individual separation |
| **C — Abstract** | Outside the 5×5 window | Timed events on road graph: travel, eat, gather, haul, craft, change shift | Process only due events; schedule boundaries at shift changes | No rig |
| **D — Quiet abstract** | Abstract and no current job, travel, or conflict; mostly other regions | Next scheduled event only; evaluate food and work when an event is due | Event-driven | No rig |

Proposed starting caps, global across all anchors and split parties: **24** full rigs and **24** reduced rigs. Count all visible NPC rigs toward these caps. Party members near the player get first claim on full rigs. A distant split member follows the same tier rules, preserving its own inventory and orders.

**Pinning:** keep an actor in A while it is in active combat with the party, talking to the player, carrying out a direct player order near the player, or witnessing an unresolved nearby crime. Pin the whole engagement group so one fighter does not demote mid-fight.

If caps are exceeded, fill them in this order: controlled character and party, engaged enemies, interacting NPCs, nearby civilians and caravans, then ambient life. Lower-ranked actors near the player should still appear if the player can see them; prefer reducing their decision rate before removing a visible rig. If removal is unavoidable, choose occluded or off-camera ambient actors first.

## 3. Shared AI and pathfinding budget (Q3)

Use one server scheduler. Proposed starting budget: **3 ms per 60 FPS frame** for custom AI decisions and custom grid pathfinding together, with a hard ceiling of **4 ms**. This excludes engine Humanoid and physics work, which must be measured separately; reserve another **1 ms** for creating or recycling rigs. At full detail, only the benchmarks can confirm these numbers.

| Priority | Work | Share |
| --- | --- | --- |
| 1 | Controlled character, party combat, engaged enemies | Served first; up to the whole budget if needed |
| 2 | Nearby civilians, witnesses, visible caravans | At least 0.5 ms reserved in normal conditions |
| 3 | Reduced-tier actors | 0.5 ms reserved |
| 4 | Abstract settlers, caravans, settlement events | 0.5 ms reserved |

Reservations are soft: unused time flows to other queues, but each queue keeps its minimum outside emergencies. Stagger actors across frames by stable ID.

**Path requests (proposed):** at most 4 engine paths in flight, starting at most 1 new engine path per frame. Custom grid searches share the millisecond budget and must be split into small pieces. Merge repeated requests for the same actor so only the latest order remains. Abstract travel uses the regional road graph and never requests engine paths.

If a lower-priority request has waited 2 seconds of simulation time, raise it one priority; this prevents starvation without letting distant work delay combat. If the scheduler exceeds 4 ms for several frames, skip optional perception for reduced and ambient NPCs first. Do not skip material transfers or alter their results.

**Game speed:** at 2× and 5×, simulation work per real second can rise by the same factor. Benchmark every speed. If the server cannot keep up, slow the effective game speed and show a notice rather than dropping events or changing output.

**Low memory:** on `ServerLowMemoryWarning`, release unused pooled rigs and discard reconstructable path caches. Never discard persistent character or item data.

## 4. Abstract simulation while preserving materials (Q4) — proposal

Use the same action rules in every tier. Abstract mode changes only how often the state is evaluated.

- **Ledger:** every transfer is one atomic event with a unique stable ID, source, destination, item type, quantity, and simulation time. Sources include finite resource nodes; destinations include individual inventories, storage, carts, ground piles, and recorded consumption (eating) or transformation (crafting). Starting balances plus later sources, minus consumption and transformations, must equal current holdings.
- **Travel:** route over a regional graph of roads, fords, and connections between settlements. Compute duration from the summed tile costs along the route and the traveller's speed. Store route ID, progress, and departure time. Roads and fords keep their existing costs. If a route becomes blocked, stop at the last reachable point and reroute or report the blockage.
- **Hunger:** apply the same loss as detailed play. Prototype baseline: satiety 0–100, 100 Food Value per day, 1,200 simulation seconds per day; auto-eat below 60. No thirst. Schedule the next meal when satiety would cross the threshold. The character eats food it carries or walks to nearby designated food storage. If none exists, it becomes hungrier by the normal rules. Do not draw food from remote storage.
- **Gathering:** reserve a real node and its remaining units. At the end of each work cycle, remove those units from the node and add them to the worker's individual inventory, within carry limits. Depleted nodes end the job. Regrowth, if approved, must be an explicit source in all tiers.
- **Hauling:** pick up at the source, carry during travel, and deposit at arrival. The cargo belongs to the carrier throughout. Reserve destination capacity before pickup. Hauling gives no construction practice, including off-screen.
- **Crafting and schedules:** at each shift boundary, select work by the same priorities 1–4 and fixed category order. Process in deterministic order: simulation time, then priority, then stable ID. A worker finishes or commits the current cycle before switching. A committed cycle consumes inputs once and creates outputs once.
- **Grouping:** a large settlement may batch events that occur at the same time, but keep individual characters, inventories, and results. Do not replace a distant settlement with a single net production number.
- **Combat off-screen:** by default, hold important characters' outcomes until the interaction is resolved by a shared rule. Use the same saved seeded RNG streams. If an abstract battle is later approved, it needs a separate design; for now, abstract hostile groups can avoid, pursue, or wait unless they belong to a scheduled encounter.
- **Progression:** award practice only for successful authoritative work events, once per event, using the existing [v1 Paths](01-unified-path-system.md). Changing tiers must not grant or remove practice.

## 5. Transition and accounting checklist (Q5) — proposal

Use hysteresis: an actor enters A or B at the entry boundary and leaves only after it has been at least half a cell farther away for 5 simulation seconds. Reassess tiers twice per second and spread rig creation across frames.

**Promote (abstract → reduced → full)**
- [ ] Bring the character's due events up to the current simulation time before changing tier.
- [ ] Compute a safe traversable tile from saved route progress.
- [ ] Prepare or take a pooled rig outside the client view when possible; prepare ahead of the player along the direction of travel.
- [ ] Copy position, carried items, health, Fatigue, satiety, current job, and job progress from the core record. Do not create items with the rig.
- [ ] Mark the character as advancing only under the new tier, incrementing a transition counter. Ignore late callbacks from an older counter.
- [ ] If promotion happens within the camera view, prefer a short visual fade; never move the character to a different logical tile to hide the pop.

**Demote (full → reduced → abstract)**
- [ ] Check that the character is not pinned.
- [ ] At a simulation step boundary, write position, active route, job state, and progress to the core record.
- [ ] Convert the remaining local route into a road-graph route from the current tile back to a graph connection; include the cost of that connecting walk.
- [ ] Remove the rig only after the core record is complete. Clear pooled rig state so a reused model shows no previous character's items.
- [ ] If visible to the player, delay demotion briefly or keep a low-cost visual while the core runs the lower tier; keep only one authority.

**Settlements**
- [ ] Transition settlements by cell, but commit each cross-cell handover (for example, a hauler passing an item) atomically.
- [ ] Rebuild storage, piles, depleted nodes, and structures from seed plus deltas. Decorative changes must not alter stock.
- [ ] Keep unrelated ambient creatures separate from owned goods; ambient spawning must never create transferable materials already counted elsewhere.

**Accounting and saves**
- [ ] Each item or stack has exactly one location.
- [ ] Reservations remain with their job across a tier change.
- [ ] Cancelling releases claims and keeps items already moved. Committed cycles do not refund consumed inputs.
- [ ] Ground piles hold at most 4 distinct stacks; overflow uses the same deterministic nearby-tile search in every tier.
- [ ] Saving during a transition saves one consistent state: either before or after the handover. Reload rebuilds runtime reservations from saved jobs, as described in [02 §1.1](02-portability-architecture.md#11-inherited-system-lands-invariants).
- [ ] Visual randomness uses a separate stream. Store gameplay random decisions with the event that first required them, so repeating a transition cannot reroll them.

**What "same outcome" means:** inventory, consumption, completions, and random results should match exactly where the same events occur. Detailed combat depends on positions and cannot always match an abstract model exactly, so keep player engagements detailed and do not let a tier change decide a fight.

## 6. True tactical pause (Q6)

**Verified:** `RunService:Pause()` requires Plugin security. `AnimationTrack:AdjustSpeed(0)` pauses an animation, and `ParticleEmitter.TimeScale` of 0 freezes particles. See the sources in [10 — Top-down pause planning](10-topdown-pause-planning-ux.md#6-roblox-pause-constraints).

**Proposal, extending that report to off-screen simulation:**
1. One server simulation clock drives every tier. Pause takes effect at the end of the current simulation step, after any atomic transfer finishes. Resume does not add the paused real time.
2. Freeze the event queue for abstract travel, hunger, production, schedules, and caravans. Do not use unguarded `task.delay()`, `task.wait()`, or real-time timers to complete gameplay actions.
3. Stop movement and hold each detailed rig and physics object that the game controls. Save velocities and animation speeds and restore them on resume.
4. Queue new path requests made during planning. A path computation already in flight may finish, but store its result and apply it only after resume, after checking that the order and transition counter are still current.
5. Block tier changes that would alter simulation state while paused. Camera panning may load terrain only; defer character promotion or demotion until resume. If a visual must load, show the frozen state.
6. Pausing is a safe save point. On reload, restore the same simulation time and remaining event times.
7. Who controls pause when a private server has several human players remains an owner decision.

Keep planning edits as proposed orders until resume, or apply them to a plan queue that cannot advance the world.

## 7. Benchmark plan (Q7) — proposal

**Verified:** Roblox recommends testing on real devices; the MicroProfiler and Developer Console run on client devices. It suggests 10–15 minutes of active mobile play to reveal thermal throttling. `debug.profilebegin()` and `debug.profileend()` add labels to the MicroProfiler. [Testing on hardware](https://create.roblox.com/docs/performance-optimization/test-on-hardware), [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler)

| Scenario | Contents |
| --- | --- |
| 0. Baseline | Valewood terrain with only the controlled character |
| 1. Party stress test | Six-character party plus 0, 6, 12, then 24 active enemies or NPCs; repeat with and without combat. The first-loop case is the three-character party in [42 §3](42-technical-prototypes-performance-budget.md). Party members count within the 24 full rigs (§2); loads above that cap only probe the limit |
| 2. Local settlement | 10, 25, then 50 workers gathering, hauling, and crafting |
| 3. Kingdom | 1, 3, then 6 settlements with 50 residents each, split between nearby and distant |
| 4. Abstract load | 100, 500, then 1,000 abstract characters on roads and schedules |
| 5. Transitions | Travel repeatedly across cell boundaries, including two split groups |
| 6. Pause and speed | Pause each scenario for 60 seconds; repeat scenarios at 1×, 2×, and 5× |

- **Measure:** server heartbeat, average and 95th/99th percentile frame time, custom labels for perception, decisions, grid paths, abstract events, and transitions; engine Humanoid and animation time; path latency and failures; queue age; server and client memory; replication traffic; client frame time on phone and Xbox.
- **Devices:** a live private server, a real low-end Android phone, and a real Xbox. Record device models and quality settings. Studio emulation is not a substitute. Change one cost at a time, such as Humanoid versus custom movement, while holding the scenario fixed.
- **Run:** three repetitions of at least 3 minutes per scenario on the same seed, plus one 15-minute mixed session on the Android phone and Xbox.
- **Proposed pass criteria:** no material discrepancy; server custom AI at or below the 3 ms budget in the 95th percentile; no recurring server spikes above 16.67 ms caused by transitions; client holds at least 30 FPS on the low-end phone and 60 FPS on Xbox, or the owner's chosen device targets; memory stays below half of the server limit and does not keep growing after repeated transitions.
- **Correctness checks:** compare ledger totals before and after every tier change, save/load, and cancellation. While paused, compare a snapshot of detailed and abstract state at the start and end; they must match.
- **Output:** record the highest tested population that passes on all three platforms and set caps below it with headroom.

## 8. Minimal requirements for the first small-party loop — proposal

1. Core records own all persistent character and item state; rigs are disposable views.
2. Implement full and abstract tiers first. Use reduced tick rates for full actors that are not in combat if needed; add separate reduced rigs later.
3. Use one central scheduler with party and combat priority, and configurable caps.
4. Support abstract travel and hunger for a split companion or temporary teammate, using the same hunger rules. Gather and haul off-screen only if the first loop includes those tasks.
5. Preserve every character's individual inventory through transitions and saves.
6. Freeze all implemented tiers with one pause clock.
7. Run benchmark scenarios 0, 1, 5, and 6 on a live server, Android phone, and Xbox before raising NPC caps.
8. Defer settlement-wide scheduling, kingdoms, off-screen battles, and quiet-region batching until those play styles are added.

## Sources

- [Roblox: Improving performance](https://create.roblox.com/docs/performance-optimization/improve)
- [Roblox: Identifying performance issues](https://create.roblox.com/docs/performance-optimization/identify)
- [Roblox: Monitoring performance](https://create.roblox.com/docs/performance-optimization/monitor)
- [Roblox: Pathfinding](https://create.roblox.com/docs/characters/pathfinding)
- [Roblox: Animator](https://create.roblox.com/docs/reference/engine/classes/Animator)
- [Roblox: Testing on hardware](https://create.roblox.com/docs/performance-optimization/test-on-hardware)
- [Roblox: MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler)
- [Roblox Developer Forum: How laggy are humanoid NPCs?](https://devforum.roblox.com/t/how-laggy-are-humanoid-npcs-how-many-is-a-lot/3894280) (community)
- [Rock Paper Shotgun: How Kenshi's world is designed](https://www.rockpapershotgun.com/how-kenshis-world-is-designed-not-to-care-about-you)
- [RimWorld Wiki: Caravan](https://rimworldwiki.com/wiki/Caravan)
- [PC Gamer: Wartales review](https://www.pcgamer.com/wartales-review-the-mercenary-life-isnt-flashy-but-it-is-rewarding)
- [Pro Game Guides: Wartales Travel Post](https://progameguides.com/wartales/wartales-travel-post-guide/)
- [Romestead Wiki: Citizens](https://romestead.wiki.gg/wiki/Citizens)
- [RuneScape: Dragonwilds Wiki: Dedicated Servers](https://dragonwilds.runescape.wiki/w/Dedicated_Servers)
