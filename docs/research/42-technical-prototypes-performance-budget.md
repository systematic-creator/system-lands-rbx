# 42 — Technical prototypes and performance budget

**Target file:** `docs/research/42-technical-prototypes-performance-budget.md`
**Scope:** System Lands (RBX) only.
**Status:** **This entire report is a proposal pending owner sign-off.** Every new name, rule, and number below is a tunable proposal. All performance targets must be validated on real devices. Owner decisions in [vision §5](../vision.md#5-decisions--owner-2026-12-28) take precedence.

This is a plan only; no prototype was built. Begin any spike only after research sign-off. Camera, streaming, and AI details remain in [04](04-roblox-camera-controls-streaming.md), [11](11-region-world-streaming.md), and [12](12-npc-party-ai-offscreen-simulation.md). Saves follow [21](21-world-persistence-datastores.md) and doc [41](41-data-schemas-save-format.md).

## 1. Reference comparison — verified facts

Sources read on 2026-12-28.

| Reference | Verified fact | Opinion: use in System Lands |
| --- | --- | --- |
| Roblox hardware testing | Emulation does not fully reproduce physical devices. Roblox recommends a low-end baseline device and **10–15 minutes** of active mobile play to reveal thermal throttling ([Test on hardware](https://create.roblox.com/docs/performance-optimization/test-on-hardware)) | Judge each spike on a real Android phone and Xbox |
| Roblox profiling | **30 FPS** corresponds to **33.33 ms** per frame and **60 FPS** to **16.67 ms**; consistent frame times also matter ([MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler)) | Measure average frame rate, slow-frame percentiles, and individual stutters |
| Roblox memory guidance | Roblox recommends keeping server memory below **50%** of its capacity and checking client memory in the Developer Console ([Identify performance issues](https://create.roblox.com/docs/performance-optimization/identify)) | Repeat transitions and check whether memory returns to a stable level |
| Roblox Developer Forum | Roblox identifies out-of-memory errors as a common cause of crashes on low-end devices ([Roblox announcement](https://devforum.roblox.com/t/real-world-building-and-scripting-optimization-for-roblox/3145364)). One developer described seeing roughly **20–30** Humanoid NPCs without optimization ([NPC discussion](https://devforum.roblox.com/t/how-laggy-are-humanoid-npcs-how-many-is-a-lot/3894280)). Another community optimization guide recommends smaller textures for mobile and describes results from its own terrain tests ([Optimization guide](https://devforum.roblox.com/t/the-hitchhikers-guide-to-optimization-optimize-your-game-using-just-one-post-instead-of-many/3358345)) | Treat community figures as anecdotes, not universal budgets; benchmark System Lands scenes |
| Game production article | Prototypes establish whether the game works; a vertical slice demonstrates a small portion at finished quality ([Vertical slice](https://yuvalgg.com/game-development/what-is-a-vertical-slice/)) | Run narrow technical spikes before assembling a polished Valewood slice |

## 2. Risk list (Q1) — proposal

| Rank | Risk | Why it matters to the first loop |
| --- | --- | --- |
| 1 | Three camera views and top-down party commands with tactical pause | The entire first loop depends on switching between direct control and command without moving characters or pausing unintentionally |
| 2 | Saves, item transfers, and three separate worlds | Lost or duplicated items and corrupted worlds would damage every later feature |
| 3 | Cell streaming, especially when the top-down camera pans | The party must travel continuously from the Awakening Clearing to Asterisk |
| 4 | NPC counts, pathfinding, and on-foot combat | A small party and several enemies may move and fight together |
| 5 | Off-screen simulation, births, aging, and families | Decisions 10, 22, and 27 require living NPCs and families from the start |
| 6 | Phone UI and Xbox navigation | Players must inspect NPCs, transfer items, and choose Paths on small screens and televisions |
| 7 | Mounted combat | Included from the start under decision 16, but built after on-foot party combat is solid |

## 3. Ordered spike plan and pass/fail metrics (Q2, Q3) — proposal

**Target devices:** proposed baseline phones are one Android phone with **2–3 GB** of RAM and one with **4 GB**, plus an optional mid-range phone. Also test an Xbox Series S, or another available Xbox console as the Xbox baseline. Record exact models. Roblox reports that about **60%** of Android players in its typical device data have **2–4 GB** of RAM ([Test on hardware](https://create.roblox.com/docs/performance-optimization/test-on-hardware)).

Use isolated test data stores. Each spike is time-boxed to **3–5 working days**, except the final integrated slice. Every spike must also meet the overall budget in section 5. A single crash, duplicated item, or loss of saved data fails the spike.

| Order and spike | Scope and dependency | Proposed pass criteria |
| --- | --- | --- |
| **S1. Cameras, party orders, and pause** | Three party members on a flat Valewood test area; switch among first person, third person, and top-down; fight one enemy | **20** consecutive view switches preserve positions. Switching to top-down leaves the world running. Pausing for **60 seconds** freezes simulation time, movement, and combat telegraphs. Planned orders begin only on resume. Camera switch finishes within **0.5 seconds**. Every required action works with touch and controller |
| **S2. Saves and item ownership** | Create three test worlds; transfer items; save, interrupt saves, migrate, and reload. Can run alongside S1 | **20** save-and-load cycles preserve all items and Path data. **10** deliberately interrupted saves each load a complete previous or new world. A failed read never creates a replacement world. No character or item moves between worlds. First-loop save ≤ **200 KB**; later kingdom test save ≤ **2 MB**, matching docs 21 and 41 |
| **S3. Valewood cell streaming** | Two connected test areas representing neighboring parts of Valewood, plus entry to a cistern interior. After S1 and S2 | Cross the same boundaries **10** times in each camera mode without falling through terrain. Ordinary walking never exposes an empty playable cell. Panning does not reveal undiscovered map areas. Harvested nodes remain harvested after reload. No recurring client frame above **100 ms** during transitions |
| **S4. On-foot combat, NPCs, and pathfinding** | Three-character first-loop party, then a six-character stress party; increase enemies and civilians gradually. After S3 | Sustain **24** full rigs and **24** reduced rigs under doc 12, including party members. **95%** of path requests on reachable routes begin movement within **0.5 seconds**. Server custom AI 95th percentile ≤ **3 ms**. No material discrepancies after combat or looting |
| **S5. Phone and Xbox UI** | Status, NPC inspection, Paths, inventory, dialogue, map, and party orders from doc 39. Start with simple versions during S1; finish after S4 | **3** testers on phone and **3** on Xbox each complete five tasks: inspect an NPC, view a Path, transfer an item, issue a paused order, and trade. At least **5 of 6** testers complete each task without help. No accidental world order from touching UI. Menu opens within **0.3 seconds** |
| **S6. Off-screen life and families** | **100**, **500**, then **1,000** abstract characters; caravans, births, aging, marriage, and inheritance. After S2 and S4 | At **5×** speed, retain the same frame budget. Family records contain no ancestry cycles or duplicate births. A birth, inheritance, or cargo transfer occurs exactly once across save and reload. No world change occurs while offline. Life-event processing stays within doc 27's **0.25 ms per frame** |
| **S7. Integrated Valewood vertical slice** | Opening through Asterisk, one early recruit, one camp, and one return after saving. After S1–S6 | Complete the route on both phone and Xbox with no blocker or crash. Meet all budgets during a **15-minute** session. Skipping guidance still permits the same story |
| **S8. Mounted combat** | Included build phase after S4 and on-foot party combat are proven; can follow S7 | Three mounted party members mount, move, attack, pause, and dismount in all three views. Save and reload preserves rider and mount state. Movement remains readable, and the overall budget still passes |

If S4 cannot sustain the upper caps, record the highest stable count and lower the cap with headroom; do not treat a lower count as passing the original target without owner approval. The first-loop scene remains usable with fewer NPCs while this is decided.

## 4. Device test plan (Q4) — proposal

1. **Prepare:** record build version, device, operating system, network type, graphics setting, world seed, and starting memory. Use the same seed for repeated runs.
2. **Automate preliminary checks:** run data and simulation checks first to catch logical errors. These checks do not replace live-scene testing.
3. **Run live sessions:** publish the spike to a private test environment and join from the actual phone and Xbox. Add labeled MicroProfiler scopes for AI, streaming, saves, and UI.
4. **Repeat:** run **3** repetitions of at least **3 minutes** for each performance scenario, following doc 12. Report the median and the worst result. Any failed correctness check fails the spike.
5. **Use each spike on both devices:**
   - **S1:** the tester physically taps and uses the controller to switch views, pause, plan, and resume.
   - **S2:** save and quit from the device, then rejoin. Interrupt network access during a save and force the test server to stop at controlled points.
   - **S3:** walk through the cells and inspect the terrain on screen; include a cellular or constrained Wi-Fi run on the phone.
   - **S4:** observe actual attack warnings, crowding, and movement along the route.
   - **S5:** use touch on the phone and a controller with Xbox displayed on a television.
   - **S6:** play during accelerated simulation, save, close the session, and reload.
   - **S7 and S8:** play complete sequences while recording performance.
6. **Sustained session:** finish S7 with **15 minutes** of active play on phone and Xbox. Compare the first and last **3 minutes**. Investigate a decline greater than **10%** in average frame rate.
7. **Record:** keep performance captures, memory readings, errors, save results, and short observations. Only the person conducting the test needs to handle the diagnostic tools.

A spike passes only when both target platforms pass. If Xbox performance alone is lower than **60 FPS**, report it as a failure against the proposed target rather than averaging the platforms together.

## 5. Overall performance budget (Q5) — proposal

| Budget | Low-end Android phone | Xbox |
| --- | --- | --- |
| Client frame rate | At least **30 FPS**; 95th percentile frame time ≤ **33.33 ms** | At least **60 FPS**; 95th percentile frame time ≤ **16.67 ms** |
| Severe client stutters | No more than **1** frame above **100 ms** per minute outside initial loading | Same |
| Total client memory | Initial ceiling **1,000 MB**; recalibrate from the measured baseline | Initial ceiling **2,000 MB**; recalibrate from the measured baseline |
| Memory after repeated transitions | Return within **10%** of the settled value after the first complete route, with no continuing growth | Same |
| Initial load to playable world | ≤ **15 seconds** | ≤ **10 seconds** |
| Load another saved world from the menu | ≤ **10 seconds** | ≤ **7 seconds** |
| Visible scene | Start below **1,000** draw calls and **1,000,000** triangles; adjust after measurement | Measure separately; avoid needing more simulation detail |
| Audio | ≤ **16** simultaneous sounds, as in doc 40 | ≤ **32** simultaneous sounds |

The memory ceilings are proposed starting values, not Roblox-published limits. Doc 04 notes that Roblox does not publish official Android part-count, draw-call, or memory budgets. Set final client memory budgets after measuring an empty test experience and S1 on the chosen devices.

Shared server budget:
- Keep server heartbeat at or near **60 FPS**; 95th percentile ≤ **16.67 ms**.
- Custom AI and custom pathfinding: **3 ms**, hard ceiling **4 ms**, plus **1 ms** for rig creation or recycling, from [12 §3](12-npc-party-ai-offscreen-simulation.md#3-shared-ai-and-pathfinding-budget-q3).
- Propose an additional **2 ms** per frame for constructing streamed cells and **1 ms** for other simulation work, averaged over time; split longer operations across frames. Do not let these additions repeatedly exceed the server frame budget.
- Keep server memory below **50%** of capacity.
- Retain doc 12's limits of **4** engine path requests in flight and **1** new request per frame.
- Use the save limits in section 3. Roblox allows **4,194,304 characters** per DataStore key ([Limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits)); the proposed save budgets remain well below it.

## 6. Failure outcomes and fallbacks (Q6) — proposal

| Spike | If it fails |
| --- | --- |
| S1 | Freeze all custom simulation through one clock first, then simplify animations and physics handling. Keep all three camera views because they are required by the vision. Escalate to the owner if reliable pause still fails |
| S2 | Return to one inline save for the first loop, reduce saved redundant data, or enable split saves if size requires them. Block further dependent work until data integrity passes |
| S3 | Reduce decorative objects, load smaller batches, and shorten top-down camera panning distance. Retain continuous travel without loading screens if possible |
| S4 | Reduce ambient NPC counts and decision rates, use simpler rigs, and cache routes. Preserve party members, combat warnings, and NPC status records |
| S5 | Use fewer visible controls, larger touch targets, and simpler single-column panels. Retest the same tasks |
| S6 | Spread life checks across more frames and summarize minor events. Keep births, aging, and families active from the start |
| S7 and S8 | Fix the responsible component and rerun its spike and the integrated test. For mounted combat, reduce mount physics complexity while retaining mounted combat |

After any failure, allow one focused revision within the same time box or record a request for more time. Stop dependent spikes if the failure affects their foundations. Record the decision, evidence, and owner approval for any change to scope or targets.

Businesses, colonies, and large settlements are deferred until the first loop and mounted combat phase have been assessed. Later, reuse doc 12's settlement and kingdom scenarios.

### Open questions for the owner
1. Which exact Android phones and Xbox models should be the baseline devices?
2. Is **30 FPS** on the low-end phone and **60 FPS** on Xbox the desired target?
3. Should the mounted-combat spike run immediately after on-foot combat passes or after the integrated Valewood slice?
4. If NPC tests fail at the proposed caps, what minimum number of nearby NPCs is acceptable for the first loop?
