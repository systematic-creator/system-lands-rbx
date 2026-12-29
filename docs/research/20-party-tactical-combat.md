# 20 — Party tactical combat blending real-time action and tactical pause

> **Decision 62 (owner, 2026-12-28):** Perception (stat ID `PERCEPTION`) is the 12th core stat. Where this document lists 11 stats or derives awareness or Observation checks from WIS, [vision §5](../vision.md#5-decisions--owner-2026-12-28) and the [first-loop spec §3.4](../design/first-loop-spec.md#34-character-stats-proficiencies-and-skills) now govern: the 12 stats are STR, DEX, CON, WIS, INT, END, CHA, VITALITY, AGILITY, REFLEX, WILLPOWER and PERCEPTION, and a person's Perception = K(PERCEPTION) + Observation − 1.

**Target file:** `docs/research/20-party-tactical-combat.md`
**Scope:** System Lands (RBX) only.
**Status:** Research and proposals. Not canon; requires lead review and owner approval.

Combat is **real-time with tactical pause**, signed off by the owner ([05, conflict C07](05-original-system-lands-audit.md#2-conflicts)). Overhead command zooms into first- or third-person direct control. World positions carry into combat, with no free repositioning at the start. This report builds on the camera controls in [06](06-camera-controls-ux.md), party management in [09](09-party-adventuring-core-loop.md), pause planning in [10](10-topdown-pause-planning-ux.md), and the earlier NPC simulation research. See also [12 — NPC and off-screen simulation](12-npc-party-ai-offscreen-simulation.md) for pausing behaviour across simulation levels.

**Verified facts** carry source links and were read on 2026-12-28. Community wikis and guides may lag behind current game versions. Everything proposed for System Lands is a **proposal**, including all balancing values. Reference games are inspiration only.

## 1. Reference comparison — verified facts

| Reference | Observed combat design | Useful element for System Lands (opinion) |
| --- | --- | --- |
| *Wartales* | Turn-based grid combat. Each unit gets one movement and one action per turn. Adjacent melee units become engaged; leaving without disengaging risks an attack. Tanks hold enemies while flankers reach the back line. Different unit types fight at different ranges. | Readable engagement, distinct weapon reach, and a cost for walking away from a melee enemy. |
| *Kenshi* | Real-time squad combat in which skills such as Melee Defense improve through use. Players assign roles and stances such as Passive, Taunt, and Block. Injuries reduce combat speed. Retreating toward guarded towns is a survival option. | A few persistent stances, and retreat as a valid outcome. |
| *Dragon Age: Origins* | Real-time combat with pause. Companions follow ordered condition-and-action tactics, with presets and additional slots unlocked through progression. | Prioritized companion rules with ready-made defaults. |
| *Dragon Age: Inquisition* | Direct third-person action plus a paused tactical camera for inspecting enemies and coordinating the party. Companion tactics set which abilities the AI may use. | Keep pausing optional for small fights and useful for larger ones; keep AI settings simpler on phone. |
| *RuneScape: Dragonwilds* | Direct melee, ranged, and magic combat. Actions use stamina; blocking just before a hit parries and staggers the attacker. Controller bindings separate primary and secondary actions. | Clear defensive timing and distinct combat styles sharing one resource. |

Sources: [Wartales Combat](https://game.wiki/wartales/combat), [Kenshi Combat Strategies](https://kenshi.wiki/combat-strategies), [Kenshi Melee Defense](https://kenshi.wiki/melee-defense), [Kenshi Combat Speed](https://kenshi.wiki/combat-speed), [Prima Games: Origins tactics](https://primagames.com/eguides/dragon-age-origins-eguide/essentials/the-party/tactics), [Prima Games: Inquisition tactics](https://primagames.com/eguides/dragon-age-inquisition-eguide/classes-and-abilities/advanced-combat-tactics), [ScreenRant: Inquisition tactics](https://screenrant.com/set-behaviors-tactics-dragon-age-inquisition/), [Dragonwilds Combat](https://dragonwilds.runescape.wiki/w/Combat), [Dragonwilds Parry](https://dragonwilds.runescape.wiki/w/Parry), [Dragonwilds controls](https://primagames.com/tips/runescape-dragonwilds-complete-controls-for-pc-controller).

The earlier camera research records the view differences: Origins offers an overhead view on PC but not on console ports, while Inquisition has a tactical camera on both PC and Xbox ([06 §2.1](06-camera-controls-ux.md#21-comparison-table)).

## 2. Combat models (Q1, Q2) — opinion

| Criterion | Real-time with tactical pause (signed off) | Wartales-style turn-based combat |
| --- | --- | --- |
| Tactical depth | Positioning, timing, facing, and coordinated orders; depth depends on readable pauses | Precise turns and predictable action counts make each decision easy to inspect |
| Pacing | Small fights can finish quickly; pause only when needed | Every fight takes a sequence of turns, which can lengthen simple encounters |
| Phone and Xbox | Supports simple automatic companions and direct action; needs aim assistance and clear telegraphs | Fewer timing demands, but more menus and repeated selections |
| Continuous open world | Begins and ends in place without separating the fight from the world | Usually benefits from a distinct battle setup; Wartales triggers battles from world-map or quest encounters |

Keep the signed-off model. Borrow from turn-based combat: visible threat areas, distinct weapon ranges, protection of ranged allies by front-line fighters, flanking, and queued orders. **Optional change for the owner only:** an alternate slow-motion planning mode could be offered later as an accessibility setting. It is not recommended for the first loop and would not replace full pause.

## 3. Unified combat rules (Q3) — proposal

One server-side combat state governs every character. Direct input, planned orders, and AI all submit the same actions to that state.

| Action | Timing and cost | Top-down command | First- and third-person control |
| --- | --- | --- | --- |
| Light attack | Short wind-up, hit moment, recovery; proposed 1 Fatigue | Select enemy; character approaches and attacks | Attack toward reticle or soft-lock target |
| Heavy attack | Longer wind-up and recovery; proposed 2 Fatigue; can interrupt some enemy wind-ups | Queue against a selected enemy | Hold and release attack |
| Ranged attack | Draw or cast time; uses physical ammunition where applicable | Select a known enemy with line of sight; character moves into range if needed | Aim with gentle assistance; release to fire |
| Block | Frontal protection while facing the attacker; proposed 1 Fatigue per blocked hit | Character blocks automatically according to stance | Hold Block and face the attack |
| Dodge | Short movement with limited avoidance; proposed 3 Fatigue | Use only when ordered or when an automatic response is allowed | Dodge in movement direction, or backward |
| Skill | Same cooldown, range, and cost in every view | Choose target or area | Choose target or area with reticle |
| Revive or treat | Adjacent to ally; uses the same treatment rules for medicine | Queue on downed ally | Interact with adjacent ally |

**Costs:** Health and Fatigue are separate; some skills also consume Mana. Use the Fatigue proposals from the light survival research ([18 §3](18-light-survival-camping-wounds.md#3-fatigue-model-q3--proposal)): 0 is fresh and 100 is exhausted, with soft penalties as Fatigue rises. At 90 or above, walking and light attacks remain possible, but heavy attacks, sprinting, and dodging are unavailable. Do not add a separate stamina meter. Mana recovers slowly during simulation time under one rule for all views; tune the rate in playtesting.

**Committing actions:** reserve the cost when an action starts and apply it when the action commits. An attack interrupted during its early wind-up can be cancelled without paying; once it reaches its hit or release moment, the cost is spent. Changing views never cancels a committed action or resets a cooldown.
- Define cooldowns in simulation seconds. They stop during tactical pause.
- Ranges are measured in tiles or world distance from the character, independent of camera. Tile size is still undecided, so express the first weapon values relatively: daggers and swords shortest, spears longer, bows and staves longest.
- Ranged attacks and targeted skills need line of sight. Trees, walls, and closed doors block them.
- A direct-control hit and an automatic hit use the same damage calculation. Direct control can improve positioning and defensive timing, but gives no hidden damage multiplier.
- Phone and Xbox aim assistance selects among visible, known enemies within a narrow area near the reticle. It does not reveal hidden enemies. The player can reduce or disable assistance.
- Use the existing 11 stats without merging DEX, AGILITY, and REFLEX. As a starting interpretation, STR affects heavy melee, DEX fine control such as aiming, AGILITY movement and dodging, REFLEX reaction timing, END Fatigue efficiency, and VITALITY Health. Exact formulas remain tunable.

**Starting and ending:** a fight begins from current positions when a hostile character attacks or detects the party and engages. There is no deployment phase. The fight ends when enemies are defeated, surrender, or disengage, or when the party escapes. Reward pop-ups never pause direct-control combat; they queue until a safe moment.

**Disengaging:** leaving melee reach of an enemy during that enemy's wind-up does not automatically protect the character. If the attacker has already committed, the attack continues in its original direction. A deliberate dodge or block is the reliable escape. This preserves the tactical meaning of engagement without turn-based opportunity attacks.

## 4. Switching characters and views (Q4) — proposal

Switching to top-down view does not pause the game on its own; the game pauses only when the player presses pause ([vision §5, owner decision 5](../vision.md#5-decisions--owner-2026-12-28)).

Use the camera and input handoff already proposed in [04 §2.7](04-roblox-camera-controls-streaming.md#27-possession-handoff-recommendation) and [06 §4](06-camera-controls-ux.md). The following rules define combat state during those switches.

| Switch | Previous character | New controlled character | Rest of party |
| --- | --- | --- | --- |
| Direct control → another character in direct control | Finishes any committed action, then resumes its remaining queued orders; if none remain, follows its stance | Takes control immediately; its unstarted queued orders are saved | Continue current plans or automatic behaviour |
| Direct control → top-down command | Finishes committed action, then resumes its remaining queued orders; if none remain, follows its stance | No direct character while in top-down command | Continue current plans or automatic behaviour; show existing plans and pause only if the player presses pause |
| Top-down → direct control | Not applicable | Resume real time on the selected character; save that character's unstarted queued orders | Carry out planned orders or act automatically |
| Controlled character is downed | Character stays down | Offer selection of another available character; do not force a camera jump | Continue fighting or protecting according to stance |

- A new manual movement or attack takes priority over the saved queue of the controlled character.
- When leaving a character, restore their saved queue unless the player cleared it. Show a small **Resume plan** indicator. If the saved queue is no longer valid, skip invalid orders under the rules in [10](10-topdown-pause-planning-ux.md).
- Switching characters does not reset Health, Fatigue, Mana, cooldowns, ammunition, or target locks held by enemies.
- Ignore attack input that is still held during a switch until the player releases and presses again, so one button press does not trigger an unintended action.
- In a solo fight, the same rules apply. Top-down pause lets a solo player inspect threats and plan movement; direct control performs the action.

## 5. Automatic companion tactics (Q5) — proposal

When unpaused with no plan, companions act automatically. Explicit orders take priority, followed by immediate emergency responses, then stance behaviour. A companion defending itself keeps its remaining plan paused and resumes it afterward, consistent with [10 §4](10-topdown-pause-planning-ux.md#4-automatic-behaviour-and-interruptions-proposal).

| Stance | Default behaviour |
| --- | --- |
| **Balanced** (default) | Fight nearby enemies that threaten the party; stay near the leader when following |
| **Guard** | Stay near a chosen ally or position; intercept enemies approaching them; prefer blocking |
| **Aggressive** | Pursue a target farther, within a leash; use offensive skills more freely |
| **Keep distance** | For ranged and support characters; maintain range and move away from approaching melee enemies |
| **Hold** | Remain at the current position and attack only enemies that come into reach |
| **Passive** | Do not start attacks; follow and avoid danger unless the player gives an attack order |

**Default priority list:**
1. Escape an ongoing area attack if the character can react in time.
2. Revive an adjacent or nearby downed ally if no enemy is immediately attacking that ally; reserve the revive so only one companion performs it.
3. Protect an ally if using Guard.
4. Execute the current order.
5. Choose a target: an enemy attacking the character, then an enemy attacking an ally, then the leader's target, then the nearest known enemy.
6. Use basic attacks; save some Mana for defensive or support skills.
7. Return to the leader or held position when combat ends.

Limit automatic chasing with the leash proposed in [09](09-party-adventuring-core-loop.md). Companions never attack neutral NPCs automatically, start crimes, or use up the last medicine on a minor wound. A **Regroup** or **Retreat** order sends everyone toward a chosen safe point or the leader's direction; retreat ends when the party breaks contact.

For the first loop, offer stance presets only. Later, allow up to three simple conditional rules per companion, such as "if an ally is below half Health, use a healing skill." Keep rule editing out of direct combat or within pause.

## 6. Enemies, telegraphs, and terrain (Q6) — proposal

| Enemy role | Behaviour | Telegraph in all views |
| --- | --- | --- |
| **Charger**, such as a forest animal | Closes distance quickly along a straight line | Lowers its body; a straight ground strip shows direction; distinct sound |
| **Brute** | Slow, heavy strike with long recovery | Raises both arms or weapon; wide cone on the ground |
| **Harrier** | Circles toward the side or back of a character | Short sideways movement and a narrow marker |
| **Ranged** | Keeps distance and seeks line of sight | Draws a bow; thin aiming line appears before release |
| **Support** (later) | Encourages or protects nearby enemies | Raised staff and a visible link to affected allies |

- Every dangerous attack has a readable wind-up, proposed as at least 0.6 seconds for ordinary attacks and about 1 second for heavy area attacks.
- Use shape, motion, and sound together, not color alone. In first person, show an edge indicator for attacks coming from outside the view. In third person and top-down, show the same ground shape. Freeze telegraphs during tactical pause.
- Limit simultaneous heavy attacks against one character, proposed as one at a time in the first loop, so phone players can respond.
- Enemies know only what they have detected. Do not show the player hidden enemy information beyond existing Observation rules.

**Terrain and distance:**
- Fights use the terrain where the party stands. Roads, trees, rocks, fords, and ruins retain their movement and blocking rules.
- Blocked obstacles provide cover against ranged attacks. Fords and rough ground slow movement.
- **Flank:** an attack from the side or rear cannot be blocked by a frontal block and gains a small proposed bonus of 15% damage. Show facing with body orientation; in top-down, add a subtle direction marker for selected or threatening units.
- Higher ground may later extend visibility, but defer height-based damage bonuses until terrain scale is settled.
- Because positions carry into combat, approaching carefully, spreading out, or using a narrow path beforehand is itself a tactical choice.

## 7. Solo, party, and Paths (Q7) — proposal

Solo and party fights use identical timing, damage, costs, cooldowns, and telegraphs. Tune encounters by showing danger beforehand and by using fewer enemies for solo encounters where appropriate, without secretly changing rules between views.

- **Class Paths:** Hunter provides ranged and tracking skills such as **Hunter's Mark** and **Snare Trap**; Warden provides protection skills such as **Brace** and **Rally Call**. Skills work through the same action rules in every view.
- **General Paths:** Path of the Bow improves bow use and grants **Aimed Shot**.
- **Solo Paths:** **Path of the Lone Hunt** rewards combat actions with no ally within 12 tiles.
- **Party Paths:** **Path of the Shieldmates** rewards assists, protection, revives, and combinations, and grants **Cover Ally**.
- Solo and Party Paths retain the same grade curves and reward budgets ([01 §9](01-unified-path-system.md#9-anti-exploit-and-balance-math)).

Only the character performing a successful action earns practice. Automatic companion actions count under the same thresholds and repetition limits as direct actions. Trivial actions give no steps, and Dormant Paths gain none. Characters can use only their equipped skills, starting with four skill slots under [01 §8.1](01-unified-path-system.md#81-skill-slots). Granting skills through Class Paths still follows Insight from completed Path Tiers. There is no generic character level.

Gareth Ashwood follows these same combat rules as a temporary tutorial teammate and becomes permanent only after his personal quest.

## 8. Example fight across three views — proposal

On the eastern trail through Valewood, the Lost Wanderer, Gareth, and a recruited archer approach a fallen tree. Two harriers wait beside the trail, and a charger stands farther back near rocks.

1. **Top-down, paused:** the charger notices the party and combat begins. The player presses pause. Nobody moves for free. The player sees the charger lowering its body and places the Lost Wanderer behind the fallen tree's end by drawing a short route. Gareth is ordered to Guard the archer. The archer receives an attack order on the nearer harrier.
2. **Third-person:** the player takes control of the Lost Wanderer. Time resumes. The charger runs along the marked strip and misses. Gareth moves beside the archer, and the archer fires. The Lost Wanderer strikes the recovering charger.
3. **First-person:** the player switches to the archer when a harrier circles around a rock. The Lost Wanderer finishes the current strike and resumes automatic Balanced behaviour. The archer's reticle softly follows the harrier; a tree blocks the first line of fire, so the player steps sideways and shoots.
4. **Return to top-down:** Gareth's Health drops, and the player presses pause to stop the fight. The player orders the Lost Wanderer to intercept the second harrier. One harrier is defeated; the other flees when the archer and the Lost Wanderer approach from different sides. The party then treats its wounds and collects only existing loot.

## 9. Roblox constraints (Q8)

**Verified facts:**
- Roblox's security guidance says the server should receive input, validate whether an action is possible, execute it, and replicate the result. For weapons, it recommends server checks on firing rate, ammunition, character state, and reported positions. Server-side rate limiting is also required; client-side limits alone are insufficient. [Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary)
- `Workspace:Raycast()` casts a ray of a given direction and length and can filter which objects it includes. [Raycasting](https://create.roblox.com/docs/workspace/raycasting)
- The server always owns anchored parts. Roblox may assign unanchored parts near a player to that client; `SetNetworkOwner(nil)` gives ownership to the server, but the documentation advises using manual ownership conservatively because it can cause jitter. [Network ownership](https://create.roblox.com/docs/physics/network-ownership)
- As recorded in [10 §6](10-topdown-pause-planning-ux.md#6-roblox-pause-constraints), `RunService:Pause()` requires Plugin security, while `AnimationTrack:AdjustSpeed(0)` pauses an animation and setting particle time scale to zero freezes particles. [RunService](https://create.roblox.com/docs/reference/engine/classes/RunService), [AnimationTrack](https://create.roblox.com/docs/reference/engine/classes/AnimationTrack), [ParticleEmitter](https://create.roblox.com/docs/reference/engine/classes/ParticleEmitter)

**Proposal:** extend the single simulation pause already described in 10 to all combat state.
- Store each attack's phase, remaining cooldown, projectile position, and status duration against the simulation clock. On pause, stop advancing that clock for players, companions, and enemies together.
- Hold character movement and restore saved movement and animation speeds on resume. Cancel the effect of held inputs across the transition.
- Use simulation-driven projectiles for gameplay, with visual parts following them. Do not let engine physics continue moving a combat projectile during pause.
- Resolve hits on the server. Clients send an intent such as attack, direction, and selected target. The server checks control rights, distance, facing, line of sight, cooldown, Fatigue, Mana, and ammunition, then applies damage once per action.
- Keep core combat decisions engine-agnostic under [02](02-portability-architecture.md); Roblox adapters handle input, animation, and spatial queries.
- Play local animation and sound immediately for responsiveness only if they cannot apply damage themselves. Reconcile them with server results.
- Build telegraphs and simple weapons from Roblox primitives. Test pause and hit timing on real phones and Xbox. Who controls pause in a private server with several human players remains an owner decision.

## 10. First-loop cut list (Q9) — proposal

| First Valewood loop | Deferred |
| --- | --- |
| Light and heavy melee, basic bow attack, block, dodge, revive | Parry timing rewards, weapon combos, advanced magic |
| One shared action and resource model across three views | Additional combat modes |
| Consistent switching between characters and command | Custom control schemes beyond basic settings |
| Balanced, Guard, Keep distance, Hold, and Passive stances; Retreat order | Editable conditional tactic rules and Aggressive stance tuning |
| Charger, brute or simple melee fighter, and ranged enemy | Support enemies, bosses, large battles |
| Frontal blocking and simple rear or side attacks | Height bonuses, destructible terrain, complex elemental interactions |
| Server-validated hits and full tactical pause | Multi-player pause negotiation |

The first loop retains recoverable defeat as proposed in [09](09-party-adventuring-core-loop.md). No combat advantage requires Robux.

## Sources

- [Wartales Wiki: Combat](https://game.wiki/wartales/combat)
- [Kenshi Wiki: Combat Strategies](https://kenshi.wiki/combat-strategies)
- [Kenshi Wiki: Melee Defense](https://kenshi.wiki/melee-defense)
- [Kenshi Wiki: Combat Speed](https://kenshi.wiki/combat-speed)
- [Prima Games: Dragon Age: Origins Tactics](https://primagames.com/eguides/dragon-age-origins-eguide/essentials/the-party/tactics)
- [Prima Games: Dragon Age: Inquisition Advanced Combat Tactics](https://primagames.com/eguides/dragon-age-inquisition-eguide/classes-and-abilities/advanced-combat-tactics)
- [ScreenRant: Dragon Age: Inquisition Behaviors and Tactics](https://screenrant.com/set-behaviors-tactics-dragon-age-inquisition/)
- [Dragonwilds Wiki: Combat](https://dragonwilds.runescape.wiki/w/Combat)
- [Dragonwilds Wiki: Parry](https://dragonwilds.runescape.wiki/w/Parry)
- [Prima Games: Dragonwilds Controls](https://primagames.com/tips/runescape-dragonwilds-complete-controls-for-pc-controller)
- [Roblox: Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary)
- [Roblox: Raycasting](https://create.roblox.com/docs/workspace/raycasting)
- [Roblox: Network ownership](https://create.roblox.com/docs/physics/network-ownership)
- [Roblox: RunService](https://create.roblox.com/docs/reference/engine/classes/RunService)
- [Roblox: AnimationTrack](https://create.roblox.com/docs/reference/engine/classes/AnimationTrack)
- [Roblox: ParticleEmitter](https://create.roblox.com/docs/reference/engine/classes/ParticleEmitter)
