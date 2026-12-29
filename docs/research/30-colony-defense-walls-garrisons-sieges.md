# 30 — Colony defense: walls, garrisons, raid waves, and sieges

**Target file:** `docs/research/30-colony-defense-walls-garrisons-sieges.md`
**Scope:** System Lands (RBX) only.
**Status:** Research and proposals. Not canon; requires lead review and owner approval.

This report expands the defense overview in [19 §5](19-colony-campsite-to-kingdom.md#5-colony-defense-overview-q5--proposal) without changing settlement stages. Raid triggers and pacing remain with [23](23-living-world-storyteller-events.md), political wars with [22](22-factions-diplomacy-territory.md), player raids with [13](13-banditry-crime-notoriety.md), combat with [20](20-party-tactical-combat.md), and simulation budgets with [12](12-npc-party-ai-offscreen-simulation.md). Under the owner's decisions, the player receives a warning first, and a colony raid resolves off-screen if the player does not return ([vision §5, decision 11](../vision.md#5-decisions--owner-2026-12-28)).

**Verified facts** carry source links and were read on 2026-12-28. Community wikis and guides may lag behind current game versions. Everything proposed for System Lands is a **proposal**, including all new values. Reference games are inspiration only.

## 1. Reference comparison — verified facts

| Game | Observed design | Lesson for System Lands (opinion) |
| --- | --- | --- |
| *RimWorld* | Walls block movement and line of fire, and their durability depends on material ([Walls](https://rimworldwiki.com/wiki/Walls)). Barricades provide cover from ranged attacks ([Barricades](https://rimworldwiki.com/wiki/Barricades)). Traps are single-use, and some raiders know and avoid some of them ([Trap](https://rimworldwiki.com/wiki/Trap)). Drafted colonists stop normal work and can be ordered to positions ([Drafting](https://rimworldwiki.com/wiki/Drafting)). Colonists repair buildings within the home area ([Home area](https://rimworldwiki.com/wiki/Home_area)). Raids include sappers that break through walls, breachers, drop-pod attacks, and sieges with mortars ([Events](https://rimworldwiki.com/wiki/Events)). A single entrance can funnel ordinary raiders into a killbox, while sappers, breachers, and drop pods can bypass it ([Defense structures](https://rimworldwiki.com/wiki/Defense_structures)). | Combine simple cover with varied, announced enemy approaches so one corridor cannot solve every defense. |
| *Kenshi* | Gates and walls upgrade after research; better walls let defenders walk along them and mount turrets ([Defensive gates](https://kenshi.wiki/defensive-gates), [Defensive walls](https://kenshi.wiki/defensive-walls)). Turret jobs and medic jobs take priority when a viable target is found ([Jobs](https://kenshi.wiki/jobs)). Mercenaries can be hired to guard the player or an outpost, and allies can also guard an outpost temporarily ([Events](https://kenshi.wiki/events)). A victorious bandit raid is intended to loot food, free prisoners, and leave; the wiki notes a vanilla bug in which those raiders remain indefinitely ([Bandit Raid](https://kenshi.wiki/bandit-raid)). | Give guards automatic priority during danger, allow temporary outside help, and make every raid end reliably. |
| *Manor Lords* | Militia are drawn from families in burgage plots. When raised, eligible villagers leave their jobs and take weapons from settlement stockpiles ([Mobilestalk militia guide](https://mobilestalk.net/how-to-make-and-use-militia-troops-in-manor-lords/), [TheGamer militia guide](https://www.thegamer.com/manor-lords-how-to-make-army-militia-troops-weapons/)). Raising militia takes villagers away from farms, logging, and transport; disbanding sends them back to civilian work ([Casual Game Guides militia guide](https://casualgameguides.com/walkthroughs/manor-lords/combat-militia-retinue-tactics)). | Make mustering an economic choice, and return defenders to work automatically afterward. |
| *Wartales* | Adjacent melee units engage each other, and leaving can provoke an attack of opportunity. Tanks hold enemies while flankers reach the back line ([Wartales Combat](https://game.wiki/wartales/combat)). Initial placement affects how easily units protect one another and whether ranged attacks have a clear line of fire ([Wartales Combat Mechanics](https://wartales.fandom.com/wiki/Combat_Mechanics)). | Keep narrow gates useful because front-line defenders can hold them, while giving flankers other ways around. System Lands keeps real positions at the start of combat rather than adding a deployment phase. |

## 2. Defense structures by settlement stage (Q1) — proposal

Use the stages in [19](19-colony-campsite-to-kingdom.md). Existing stages unlock the structures below; larger settlements retain earlier options. All are built from Roblox primitives using physical materials hauled by residents.

| Stage | Newly available defenses | Purpose |
| --- | --- | --- |
| **Temporary campsite** | Movable low barriers made from available wood; camp alarm | Provide simple cover at camp. Resting at camp does not itself cause a colony raid |
| **Primitive Shelter** | Fence, reinforced shelter door | A modest obstacle and a place for a few people to shelter |
| **Permanent Outpost** | Wooden palisade, timber gate, low barricade, communal shelter | Protect a small group and define one or two entrances |
| **Village** | Watch platform or watchtower, armory crate, alarm bell, rope snares | Improve warning, store defensive equipment, and slow attackers at a marked tile |
| **Town** | Reinforced timber or stone walls, second gates, manned crossbow platform | Cover several approaches and give ranged defenders a fixed position |
| **Stronghold or regional seat** | Wall walkways, inner gates, larger refuge | Support fallback positions after an outer breach |
| **Kingdom** | Shared defense plans across settlements; no separate new wall type required | Coordinate repairs, reserve supplies, and reinforcement requests |

**Placement and editing:**
- Use the top-down view for wall planning. The player may pause, but switching views does not pause automatically.
- **Phone:** choose **Wall**, tap a starting tile, tap an ending tile or drag along the grid, then inspect the preview. Tap **Add gate** to replace a preview segment with a gate. Confirm the whole line with **Place**, or choose **Undo** or **Cancel**.
- **Xbox:** move a cursor with the left stick, press **A** to set the start, move to the end, and press **A** again. Use **X** to toggle a gate on the selected segment, then confirm from the on-screen menu. **B** cancels the current step.
- Snap lines to tiles and allow a line to turn at a right angle between endpoints. Show the total materials needed, materials still missing, and which tiles are invalid before confirming.
- Select an existing segment or an entire line to **Upgrade**, **Replace with gate**, or **Remove**. Removing an unbuilt plan releases reservations. Removing a built structure reuses materials only through recorded salvage.
- Prioritize gates and the refuge in a settlement's repair list. Repairs consume physical materials from that stock.

**Condition:** use **Intact**, **Damaged**, and **Ruined**, consistent with [19](19-colony-campsite-to-kingdom.md). Damaged walls still block movement but are easier to break; ruined segments become passable openings. During combat, only safe positions can be repaired, and repairs stop if the worker comes under attack. After a raid, workers repair automatically up to a player-set reserve.

**Terrain and traversability:** walls and gates are saved structures and do not change the underlying terrain value `is_walkable`. They change `is_traversable`: intact walls block movement; a ruined wall opens; an open gate passes; a closed gate blocks hostile attackers and line of fire ([02 §1.1](02-portability-architecture.md#11-inherited-system-lands-invariants), [20](20-party-tactical-combat.md)). Friendly characters open gates as they pass; during an alarm, the gate closes behind them. Do not allow placement that removes every passage into or out of an occupied area. Require a gate or another passage. Friendly routing treats gates as passages; enemy routing treats a closed gate as an obstacle. Never place a new blocking wall on a tile occupied by a character.

**Traps:** prefer non-graphic snares that slow or briefly hold an attacker. Each triggered snare needs physical material to reset. Friendly residents and ordinary visitors know the settlement's traps and do not trigger them. Show trap locations to the player while building.

## 3. Garrison model (Q2) — proposal

A garrison is a list of residents assigned to defensive duties. Garrison duty does not count against the travelling party's Leadership limit. Taking a resident on an expedition temporarily removes that resident from the garrison.

| Role | Normal time | During a raid |
| --- | --- | --- |
| **Dedicated guard** | Patrol or watch during assigned shifts; rest afterward | Go to assigned post immediately |
| **Reserve militia** | Ordinary work | Collect equipment and muster at the alarm |
| **Healer** | Medical work and other tasks at the refuge | Stay at the refuge and treat downed or injured residents |
| **Essential worker** | Food, cooking, hauling, or repairs | Shelter nearby or continue safe work; repair only in secure areas |
| **Noncombatant** | Ordinary daily life | Go to the refuge |
| **Hired guard or ally** (later) | Serve for a paid or agreed period | Follow the same posts and orders as dedicated guards |

- Defending one's home is separate from leaving home to become an adventurer. Under [vision §5, decision 10](../vision.md#5-decisions--owner-2026-12-28), each resident has their own status menu and simulated life, outlined by the Paths they have taken and completed ([27](27-npc-lives-status-recruitment.md)). Show that menu when selecting a defender, including relevant Paths. Residents who are unwilling or unable to fight can still haul, heal, or shelter; children never fight.
- **Automatic assignment:** offer **Fewest defenders**, **Balanced** (default), and **Full muster**. Balanced assigns roughly half of willing, able adult residents, rounded down, to guard or militia duty, keeping at least one adult for food or shelter duties when more than one adult is present. Show the resulting count and let the player change individuals.
- **Mustering:** each post has a named muster point, initially **Main gate**, **Side entrance**, or **Refuge**. Workers reserve and finish or release current jobs under existing scheduling rules before leaving.
- **Equipment:** the armory crate is a physical storage container. At an alarm, reserve a suitable weapon for each assigned defender and send that defender to collect it. If no weapon is available, the defender helps shelter others or carries a warning. Do not take a resident's personally owned equipment without consent. After the raid, borrowed weapons return to the crate through physical transfers.
- **Fallback:** defenders who are badly injured retreat to the refuge according to their orders. Defeat is recoverable by default. Characters can also receive lasting injuries, which medicine can heal ([vision §5, decisions 4 and 12](../vision.md#5-decisions--owner-2026-12-28)).

**Standing orders:** set one order per post and one absence policy per settlement.

| Order | Behavior |
| --- | --- |
| **Hold post** | Use Hold or Guard stances from [20](20-party-tactical-combat.md); do not chase beyond the post |
| **Defend area** | Intercept enemies inside the assigned area, then return |
| **Protect refuge** | Move to the refuge and protect noncombatants |
| **Reinforce breach** | Move to a breached wall if the alarm reports one; otherwise hold post |
| **Fall back if wounded** | Additional toggle; retreat to the refuge when heavily injured |

Defenders do not pursue retreating enemies far outside the settlement.

Defenders gain progress only through existing Path rules. Keep [01](01-unified-path-system.md) unchanged: Rare Elite Class Paths have 5 Tiers, standard Elite Paths have 3, and the dedicated Profession Path slot unlocks on completing, or reaching Tier 3 on, a Profession Path in a shared slot.

## 4. Raid and siege flow (Q3) — proposal

Every attack comes from an existing group and cause selected by [23](23-living-world-storyteller-events.md). Storyteller pacing follows the owner's Calm, Standard, and Eventful settings.

1. **Warning:** normally give at least **1 simulation day** of warning, with a shorter one if the threat is detected late, following [19](19-colony-campsite-to-kingdom.md). At the prototype 1,200-second day, this is 20 minutes at 1× ([05](05-original-system-lands-audit.md)). Show the attacker, known cause, approximate size, likely approach, any demand, and estimated arrival. Always warn before a colony raid. Do not interrupt direct-control combat with a blocking dialog.
2. **Preparation:** show a short checklist: number of defenders, missing weapons, damaged walls, refuge access, and repair stock. The player can negotiate, pay an existing demand, intercept the approaching group on the road, or evacuate. Interception reduces the same attacking group; it does not create a second group later.
3. **Approach:** attackers enter from a known outer route. A watchtower reveals their approach earlier. Ring the alarm and send defenders and civilians to their positions.
4. **Battle:** fight in real time with optional tactical pause. Show breach warnings and direction markers when another group flanks.
5. **End:** attackers withdraw when their morale breaks, when they have taken their intended goods, or when a time limit is reached. Proposed limit for an ordinary assault: **5 minutes of simulation time** after the attack begins. Defenders win by driving attackers away or surviving until they withdraw.
6. **Cleanup:** treat the injured, return borrowed equipment, collect dropped goods, and repair. Show one summary listing injuries, damaged structures, and goods taken, with the direction the thieves left. Stolen goods remain with the attackers and may be recoverable.

| Form | How it works | Strength | Weakness | Stage |
| --- | --- | --- | --- | --- |
| **Single assault** | One group attacks, possibly splitting between two approaches | Short and easy to read on a phone | Less escalation | First raid |
| **Waves** | One existing attacking force divides into at most **2–3 waves**, with a break of **30–45 simulation seconds** between them | Allows limited repairs and keeps active fighters within budget | Can exhaust a small garrison | Later Village or Town |
| **Siege** | A faction at war camps on supply roads and blocks incoming caravans for up to **1–2 simulation days**, then launches one assault | Creates choices: negotiate, attack the camp, slip supplies through, or hold out | Interrupts the economy longer | Deferred to kingdoms and wars |

- A wave is not an endless spawn. Each later wave consists of previously recorded members waiting outside the active area.
- During a siege, residents eat food already stored locally. No thirst is added. If food runs short, use existing hunger and satisfaction rules.
- The siege ends early if its road blockade is broken, a peace agreement is reached, or the attackers lack supplies. Only a faction war under [22](22-factions-diplomacy-territory.md) may lead to occupation, and the resulting ownership follows that document.
- Ordinary bandit raids cannot destroy an entire settlement or permanently remove residents. If the attackers overrun the defenses, survivors shelter or escape and the attackers take a limited amount of stored goods before leaving.

## 5. Attacker routes and performance (Q4) — proposal

| Attacker behavior | Approach |
| --- | --- |
| **Assault group** | Use the cheapest passable route through an open gap or toward a gate; attack a closed gate if needed |
| **Breakers** (later) | Move to a chosen outer wall segment, show a warning, and break it; mark them with a distinct tool and silhouette |
| **Flankers** (later) | Use a second approach around the settlement and enter through another gate, gap, or quieter side |
| **Wary raiders** (later) | Follow a route that avoids or penalizes known traps, if their group has learned about them |
| **Wildlife** | Approach exposed food or creatures through an open gap or weak barrier, then flee or retreat |

- Calculate one route **per attacking group**, then let members follow that shared route with small local adjustments. Use the game's own tile grid and the request limits in [12](12-npc-party-ai-offscreen-simulation.md): at most **4** engine paths in flight and at most **1** new engine path per frame.
- Build a small settlement graph from approaches, gates, wall segments, and interior objectives. A straight run of similar wall tiles forms wall segments, reducing the number of choices compared with testing every tile.
- Compare route cost using travel distance, time needed to break the blocking structure, and known danger from towers and traps. Add a small seeded variation between groups so all groups do not always choose the same entrance. Do not give attackers knowledge of hidden characters.
- Recalculate only affected groups when a wall breaks, a gate changes state, or a route becomes blocked. Roblox reports blocked paths through `Path.Blocked` and recommends recomputing a path when the blockage is ahead of the character ([Roblox pathfinding](https://create.roblox.com/docs/characters/pathfinding)).
- Attackers never spawn inside the perimeter. Infiltration is unnecessary for this design; announced flanking and breaking provide enough variety.
- **Limits:** propose **3–4 attackers** for the first raid and no more than **8 active attackers** at once in later raids. Count attackers, defenders, and civilians against the existing global caps of **24 full rigs and 24 reduced rigs** in [12](12-npc-party-ai-offscreen-simulation.md). Sheltered civilians can remain abstract inside the refuge. Test these limits on phones and Xbox.
- If an attacker cannot find a route, choose another entrance or attack the nearest suitable barrier. If still unable to proceed, withdraw at the raid's time limit. Always record the raid as ended.

To avoid one dominant layout, do not remove the value of a well-built chokepoint. Instead, make traps and towers require materials and staff, and tell the player when a later raid includes breakers or flankers. A layered defense with an inner fallback should remain useful against all of them.

## 6. Absent player, several settlements, and offline play (Q5) — proposal

| Option | Advantages | Disadvantages |
| --- | --- | --- |
| **Player must return** | Every defense is a hands-on fight | Interrupts adventuring and conflicts with an absent-player resolution |
| **Always resolve absent raids abstractly** | Predictable and cheap | Player may miss a fight they want to join |
| **Warn, allow physical return, otherwise resolve abstractly** | Gives the player a real choice and follows decision 11 | Requires the warning to leave enough travel time |

**Recommend the third option.** Show the estimated journey time beside the warning. If the party cannot arrive in time, say so clearly. Do not add free teleportation: there is no fast travel at first, and paid carriages come later ([vision §5, decision 15](../vision.md#5-decisions--owner-2026-12-28)). The warning can offer **Show route**, **Change defense preset**, or **Leave to governor**. Under decision 26, every warning lets the player choose among the settlement's existing absence presets from that warning screen, representing instructions already left with the governor. Creating entirely new orders would still require a messenger.

- **Absence presets:** retain **Hold inside**, **Negotiate**, and **Evacuate** from [19](19-colony-campsite-to-kingdom.md). Negotiate may hand over a preapproved maximum amount of stored goods. Evacuate moves residents and the goods they can carry to a refuge.
- **Abstract resolution:** compare available defenders and their equipment, intact gates and walls, staffed towers, attacker strength, and the chosen preset. Use saved seeded RNG for only a small variation. Output **Repelled**, **Held with losses**, or **Overrun**, and list the main reasons.
- Show a rough readiness label, such as **Prepared**, **Uncertain**, or **Vulnerable**, before the attack. Keep abstract results consistent with attended battles.
- Abstract results transfer only existing goods and damage existing structures. They may cause recoverable defeat and treatable injuries, but by default do not permanently kill any character. A resident's resulting experiences are saved as life events.
- **Arrival during a raid:** if the player arrives after some abstract progress, preserve current health, damage, ammunition, and stolen goods and continue from that state under [12](12-npc-party-ai-offscreen-simulation.md). If the player leaves mid-fight, switch the remaining fight to abstract resolution once. Save the raid's stable ID and outcome so looting or rewards cannot happen twice.
- **Several settlements:** run full detail only where a player is present. Resolve other settlements abstractly after their own warnings. Prefer scheduling threats apart under the pacing rules in [23](23-living-world-storyteller-events.md). Later, one settlement can send actual guards along the road to reinforce another; they leave only if the sending settlement keeps its minimum guard.
- **Private servers:** if any human player is present at the threatened settlement, run the attended battle. Every human player should see the warning.
- **Offline:** recommend that time, warnings, and raids freeze completely while the world is offline, consistent with the owner's decision that there is no offline progress. An alternative would be to resolve raids based on elapsed real time, but that would contradict that decision and could punish players for leaving. Do not create a backlog of raids on return. When the player loads the world, resume the remaining warning time.

## 7. Commanding a defense (Q6) — proposal

- **Top-down, paused:** press pause to plan. Select a post or drag-select a group, then choose **Hold**, **Move**, **Reinforce**, or **Fall back to refuge**. Select a gate to **Close** or **Open**, or a trap to inspect it. Show known attacker approaches and breach warnings. Orders take effect after resuming; if unpaused with no plan, defenders act automatically.
- **Top-down controls:** on phone, tap a post icon or tap and drag a group, then tap the destination and an order. On Xbox, use bumpers to cycle between defense posts, the left stick to move the cursor, **A** to select and confirm, and **B** to cancel.
- **First-person and third-person:** the controlled character fights, closes a nearby gate, rings the alarm, or repairs using existing interaction controls. A small command button on phone, or a held menu button on Xbox, opens three quick commands: **Hold**, **Come to me**, and **Fall back**. Default quick commands apply to the party; a second option applies them to nearby guards.
- Changing views preserves positions and committed actions under [20](20-party-tactical-combat.md). In all views, mark a breach with a shape, sound, and icon, not color alone.
- Mounted combat is included from the start and is built after on-foot party combat is solid ([vision §5](../vision.md#5-decisions--owner-2026-12-28), decision 16). Defensive layouts should allow mounted characters to use gates and wider passages, but mounting is not required for the first defenses.

## 8. Staged cut list — proposal

| Stage | Include |
| --- | --- |
| **First adventuring loop** | Reuse low barricades, simple gates, and shelter points at NPC outposts or ruins, so the player learns cover and protection without founding a colony |
| **First colony addition** | Palisades, gates, line placement on phone and Xbox, one refuge, automatic sheltering, and physical repairs |
| **First village defenses** | Watchtower, armory, automatic balanced garrison, Hold post and Fall back orders, one warned single assault, cleanup, and off-screen resolution when absent |
| **Later Town and Stronghold** | Non-graphic snares, stone walls, manned crossbow platforms, breakers, flankers, limited waves, hired guards, and more standing orders |
| **Kingdom and later** | Reinforcements between settlements, wall walkways, sieges that block supply routes, and occupation only through approved wars |

Founding a settlement remains optional. No defense, repair, or reinforcement requires Robux.

**Owner decisions needed:** approve the defense unlocks, the balanced garrison default, and the limits on ordinary raid losses. Remote choice of a defense preset from a warning is settled by decision 26.
