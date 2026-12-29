# 51 — Stealth, sightlines, ambushes, detection and non-lethal takedowns

> **Decisions 61 and 62 (owner, 2026-12-28):** each observer's sight range scales with its Perception, and Perception is the 12th core stat, `PERCEPTION`. Where this report reads observer awareness or the road-ambush Observation checks as K(WIS) + Observation − 1, the [first-loop spec §3.22](../design/first-loop-spec.md#322-stealth-ambushes-and-knockouts) now uses K(PERCEPTION) + Observation − 1.

**Target file:** `docs/research/51-stealth-ambush-detection.md`
**Scope:** System Lands (RBX) only.
**Status:** **Adopted in part (2026-12-28).** Decision 56 in [vision §5](../vision.md#5-decisions--owner-2026-12-28) puts stealth in the game and core stealth from this report in the first loop. The first-loop details were adopted when the owner signed off (2026-12-29) the [first-loop spec](../design/first-loop-spec.md#322-stealth-ambushes-and-knockouts), whose §3.22 and §8 win where they differ.

**Versions read.** Main of system-lands-rbx at `43e69f1` and the open PR #14 branch `design/first-loop-spec` at `73cc4f6`. The [vision](https://github.com/systematic-creator/system-lands-rbx/blob/73cc4f6faa6f14eb5f2eb388fd3fe6692d217350/docs/vision.md) (decisions 1–55), [outline](https://github.com/systematic-creator/system-lands-rbx/blob/73cc4f6faa6f14eb5f2eb388fd3fe6692d217350/docs/outline.md), [first-loop spec](https://github.com/systematic-creator/system-lands-rbx/blob/73cc4f6faa6f14eb5f2eb388fd3fe6692d217350/docs/design/first-loop-spec.md) (below, **spec**), and registry were read from that branch. "Spec §" refers to the first-loop spec; numbered documents refer to existing research. Owner decisions and the v1 Path canon in [01](01-unified-path-system.md) take precedence.

**Recommendation.** Use one gradual detection system for the player's party, enemies, and other NPCs. Give the player several seconds to notice and react, make NPCs investigate only what they actually saw or heard, and make knocking out the default takedown. Core stealth, including ambushes in both directions, belongs in the first loop, with a small version in the S7 slice.

**Reading this report.** Section 1 separates linked verified facts about other works from opinions. External games are inspiration only; their names appear only as references. Sections (a)–(h) and the later sections are proposals pending owner sign-off.

## 1. Research survey

| Reference | Verified facts | Opinion: readability, risks, and lesson |
| --- | --- | --- |
| Assassin's Creed IV: Black Flag | A circular meter fills according to the player's actions and distance. Running and climbing fill it faster, very close range can mean instant detection, and the meter shows whether enemies still see the player. Guards may investigate the last known position and return to patrol when they find nothing. Residual suspicion can make a brief second sighting restart hostilities ([guide](https://primagames.com/eguides/assassins-creed-iv-black-flag-eguide/primer/stealth)). | The same icon shows rising danger and loss of sight, and off-screen markers help. Residual meters could surprise a player who thinks the chase is over. Use a visible meter with decay, and show the calm-down period separately. Do not show meters through walls as that guide describes. |
| Shadow Tactics | Squad members have visible view cones with separate areas for crouching, fast discovery, and bushes. The developers used sharp boundaries so players could follow them precisely. Showing cones can also break immersion ([developer article](https://www.gamedeveloper.com/design/game-design-deep-dive-dynamic-detection-in-i-shadow-tactics-i-)). | Draw cones from the same data the simulation uses, with crisp edges. Showing too many cones would clutter a phone screen, so show only selected or nearby known watchers and let the player hide them. |
| Desperados III | Players record actions for several characters and execute them together, for example to deal with guards who watch each other or to combine a distraction with sneaking. Planning pauses time except on the highest difficulty. Planned actions can be deleted ([guide](https://www.gamepressure.com/desperados-iii/showdown-mode/zfe2ec)). | Coordinated plans make a party feel capable. A plan can become outdated when enemies move, so define what happens if a target moves or discovers the party, and let the player cancel easily. |
| Metal Gear Solid V | Guards move between calm, curiosity, increased vigilance, and full alarm. They investigate suspicious sights and sounds, can be lured by dropped objects, and calm down over time. In the open, only nearby opponents may respond to an alarm; inside a base, most may respond. Found bodies raise vigilance ([guide](https://www.gamepressure.com/mgs5thephantompain/enemies-states-of-alert/z27b18)). The player can recruit enemy soldiers to develop a base ([Wikipedia](https://en.wikipedia.org/wiki/Metal_Gear_Solid_V:_The_Phantom_Pain)). | Local alerts reward isolating a watcher, but an unclear alarm radius feels arbitrary. Show who heard an alarm. Recruitment stays voluntary in System Lands and follows existing NPC rules. |
| Hitman (2016) | NPCs follow routines. Disguises give access, but certain NPCs see through them. Crouching in a crowd raises suspicion, trespassers may be escorted out, and players can knock people out or create distractions. Reviewers found the pattern of disguise recognition sometimes hard to discern ([Wikipedia](https://en.wikipedia.org/wiki/Hitman_(2016_video_game))). | Suspicion should depend on what a person does in a given place. Make suspicious behavior predictable and shown in words. Keep disguises out of the first loop. |
| Thief: The Dark Project | Soft ground makes quiet footsteps and hard floors are louder. Players can throw objects to lure NPCs. A suspicious noise draws an investigation rather than immediate hostility. One tool knocks people out while weapons can kill ([Wikipedia](https://en.wikipedia.org/wiki/Thief:_The_Dark_Project)). | Light and sound give two separate ways to hide. Subtle boundaries between safety and danger took practice to judge. Give a few labeled noise levels and show when the character stands in light. |
| Dishonored | All missions can be completed without killing anyone, including boss characters. The world tracks violence and deaths, and the story changes with it; some characters may refuse to help the player ([Wikipedia](https://en.wikipedia.org/wiki/Dishonored)). | Offer a non-lethal route through every first-loop encounter. NPCs and factions should remember conduct individually. The Great System measures capability, not morality, so it assigns no moral score. |
| Mark of the Ninja | Visible sound waves show which guards may hear a noise, light shows where the player is hidden, and a marker shows the suspected location after a brief detection. The reviewer still could not find a peaceful route through some rooms ([review](https://arstechnica.com/gaming/2012/09/review-mark-of-the-ninja-brings-2d-stealth-with-style/)). | Copy the idea of drawing the noise radius and the place an NPC is investigating, using shapes and labels rather than color alone. Test that every core encounter can be avoided or resolved without killing. |
| Kenshi | Sneaking works better in darkness, while carrying heavy loads and wearing armor make it worse. A screen indicator shows the light on the character ([stealth](https://kenshi.wiki/stealth)). A separate skill determines stealth knockouts from behind and how long they last; it does not work on animals, and knocked-out people can be carried ([assassination](https://kenshi.wiki/assassination)). | Show the current light and load effect. Deterministic knockouts suit System Lands, where checks are deterministic. Carrying people can be turned against peaceful NPCs, so defer it. |
| Wartales and Mount & Blade | Wartales moves from an open overworld meeting into turn-based tactical combat ([Wikipedia](https://en.wikipedia.org/wiki/Wartales)); captured enemies there can be delivered to jail, kept, or recruited ([prisoners](https://game.wiki/wartales/prisoners)). Mount & Blade starts battles when hostile parties meet on the world map and includes bandit events ([Wikipedia](https://en.wikipedia.org/wiki/Mount_%26_Blade)). Its blunt damage knocks enemies unconscious so they can be taken prisoner ([weapons](https://strategywiki.org/wiki/Mount&Blade/Weapons)). | The checked sources describe encounters on the world map more than the details of road ambushes. In an open world, a sudden map transition gives little chance to spot a trap. Keep System Lands on the same terrain and place physical warning signs before any road ambush. In System Lands, make the non-lethal choice independent of weapon type so every build can use it. |
| Skyrim | Detection combines sound, light, and the skills of the observer and the sneak. Running is noisier, and invisibility does not stop a character from being heard. The reticle changes shape with the enemy's awareness. Some perks make sneak attacks deal many times normal damage, up to fifteen times for daggers ([Sneak](https://en.uesp.net/wiki/Skyrim:Sneak)). | A single indicator gives the player one place to look. Very large sneak multipliers make stealth dominate combat. Keep sight and sound separate and keep ambush damage inside the existing bonus cap. |
| Sea of Thieves and Roblox | Sea of Thieves is not a Roblox experience. Its pirates carry a lantern they can light or put out; raising it lights the area a little more ([lantern](https://seaofthieves.wiki.gg/wiki/Lantern)). Roblox provides raycasts that can include or exclude chosen objects and ignore water ([raycasting](https://create.roblox.com/docs/workspace/raycasting)), engine streaming that loads nearby 3D content ([streaming](https://create.roblox.com/docs/workspace/streaming)), and the MicroProfiler for measuring frame time ([MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler)). | A portable light is a simple trade-off between seeing and being seen. This design uses Roblox primitives and the game's existing tile grid, so it does not depend on a particular Roblox experience. |

## 2. (a) Detection model — proposal pending owner sign-off

This section and all of its names and values are a **proposal pending owner sign-off**. The same rules apply when the party watches enemies, when enemies watch the party, and when NPCs watch one another. The server decides detection.

### Sight

| Property | Proposed first-loop value |
| --- | --- |
| Horizontal cone | 120°, matching the frontal block arc in spec §3.10. Facing comes from the character, never from the player's camera. |
| Daytime range | 8 tiles (32 studs), keeping spec §3.10. Distances are measured between character positions on the ground. |
| Vertical limit | 2 tiles (8 studs) between the two characters' feet. A greater difference gives no sight. |
| Close awareness | Within 1.5 tiles, an observer also detects a standing, walking, or sprinting target in any direction if the line is clear. A sneaking or still target in the rear 120° arc is not detected this way, which allows a takedown from behind. |
| Alerted or searching | For people and creatures in these states, add 2 tiles to the base range before weather reduction, to a maximum of 10. |

The party shares sight: a target discovered by any conscious party member is shown to the player. Undiscovered hidden enemies are not marked, even if the top-down camera pans over them.

### Blocking and light

- **Solid blockers:** standing trees, rocks, walls, closed doors, and any `BLOCKED_OBSTACLE` tile marked as blocking sight. Add an authored sight-blocking flag to obstacle definitions. Low fences and a fallen road tree block movement but not sight. Water, fords, and characters never block sight. A line that passes exactly through a corner between two blocking tiles is blocked.
- **Night or fog:** reduce sight range by 25%, from 8 to 6 tiles. If both apply, use only one reduction, as in spec §3.2 and [29](29-seasons-weather-day-night.md) §4. Dawn and dusk use normal sight.
- **Light:** the target's tile decides. If the target is within 4 tiles of a lit lamp, fire, or torch and there is a clear solid-obstacle line from that light, the target is seen at normal range. Steam between a light and a target does not change this light rule, but still blocks sight between observer and target. A character carrying a lit torch is lit. Toggling a carried light off takes 0.5 s and is available through Orders.
- **Foliage:** mark authored clusters of existing `feat.plant` as soft cover, with a visible dotted outline when the player sneaks. A sneaking or still character inside soft cover is seen only from 2 tiles or less. Walking or sprinting through it gives no concealment. Soft cover does not block arrows. Only marked plants provide soft cover.
- **Rain:** no change in the first loop, keeping spec §3.2. Later, rain or storms may reduce noise radius by 25%, rounding up to whole tiles.

### Movement and noise

Base walking speed is 3 tiles/s, modified by the existing agility, terrain, Fatigue, load, and wound factors (spec §3.3).

| State | Speed | Visual fill multiplier | Noise radius | Noise fill per second |
| --- | --- | --- | --- | --- |
| Standing still | 0 | ×0.5 | 0 tiles | 0 |
| Sneaking | 0.5 × walking = 1.5 tiles/s before modifiers | ×0.6 | 1.5 tiles | 20 |
| Walking | 3 tiles/s before modifiers | ×1.0 | 4 tiles | 30 |
| Sprinting | 1.4 × walking = 4.2 tiles/s before modifiers | ×1.5 | 8 tiles | 60 |

- Sprinting ends sneak mode. Sneaking adds no Fatigue. A sneaking party follows its slowest member, as normal groups do.
- Roads add 1 tile to walking and sprinting noise. Soft off-road ground and foliage reduce walking and sprinting noise by 1 tile. Standing still and sneaking are unchanged. Heavy or overloaded characters add 1 tile to any nonzero movement noise.
- The listener must be within the noise radius. Steam does not reduce sound. If no clear solid-obstacle line exists, the radius is halved. Use Euclidean distance; listeners hear in all directions.
- Greyroot hounds have twice the hearing radius for every sound. This is their only first-loop sensory difference; both wild and tamed hounds use it.
- **Distraction:** a character can toss an unowned pebble up to 6 tiles. It makes a noise with a 6-tile radius and sets each hearing observer's meter to 60 if it is lower. Cost: no item, 1 s recovery, 8 s cooldown shared by the whole party. It is a separate action, not a combat skill.
- Ranged or magical attacks create a noise of 8 tiles and are treated as attacks under (b).

### Steam and Air

Keep decision 52 and spec §3.11. Fire on a wet tile makes steam on 1 tile for 3 seconds. A sight line that starts in, ends in, or crosses that tile is blocked for both sides. This includes close awareness, foliage checks at short range, ranged attacks, harmful spells, and crime witnesses. Movement, melee and sound continue. Fords are naturally wet.

Air clears 1 steam tile immediately, following the existing aiming limits. Combat telegraphs remain fully visible through steam.

While steam blocks sight, an observer keeps the last known position and does not learn the target's current one. The meter begins its normal decay process described in (b). When steam expires or Air clears it, give the affected sight lines priority for recalculation in the next simulation step, as described in (g). If sight returns, the existing meter continues from its current value; clearing steam never resets it or causes automatic full detection. Three seconds of steam is shorter than the time needed to lose an alerted pursuer, so it is a way to cross a gap or escape a sight line, not an instant escape from combat.

Other elemental strengths and resistances do not change sight or sound. Every first-loop stealth encounter must be passable without any element.

## 3. (b) Notice meter — proposal pending owner sign-off

This section and all of its names and values are a **proposal pending owner sign-off**. Each observer keeps a meter from 0 to 100 for each opposing target, updated on the server. An observer tracks at most 4 party targets, or 4 hostile or suspicious targets if the observer is on the player's side.

### Fill and decay

- **Visual fill per second** = (20 + 60 × (1 − distance ÷ effective range)) × movement multiplier × skill multiplier. At the edge of sight the base is 20; at distance 0 it is 80.
- **Skill multiplier** = 1 + 0.03 × (observer awareness − target concealment), clamped to 0.70–1.30. Observer awareness = K(WIS) + Observation level − 1. Target concealment applies only when sneaking or still and equals K(AGILITY) + Tracking level − 1; otherwise it is 0. An unlearned proficiency counts as level 1. The same formula applies to both sides.
- **Noise:** add the noise fill from (a), but noise alone cannot raise a meter above 80, except an ally's full alarm or an attack. Noise and sight do not add together in one tick: use the greater increase.
- **Distraction:** sets a meter below 60 to 60; a meter already at 60 or above is unchanged.
- **Examples:** two characters with all stats 5 and unlearned proficiencies have a skill multiplier of 1. A walking target seen at 4 of 8 tiles fills 50 per second and is fully detected in 2 s. The same target sneaking fills 30 per second, about 3.4 s. A sprinting target at that distance fills 75 per second, about 1.4 s.

### States

| State | Entry | Behavior | Exit |
| --- | --- | --- | --- |
| **Unaware** | Meter 0 | Continues routine or patrol. | Meter above 0 and below 20: still Unaware, with a small rising arc. At 20 or more → Suspicious. Attacked → Alerted. Receives an ally's alarm → Searching (see Sharing alerts). |
| **Suspicious** | Meter 20–59 | Stops for 1 s and turns toward the last seen or heard position, saving that position but not the identity. Then resumes its routine if nothing more happens. | At 60 → Investigating. At 100 → Alerted. Meter reaches 0 → Unaware. |
| **Investigating** | Meter 60–99 | Walks to the last known position, updates it whenever it sees or hears the target again, waits 3 s, and looks left and right in 90° turns. Only 1 NPC per group of up to 2, or 2 per group of 3–4, goes to investigate a noise; the others hold and turn toward it. | At 100 → Alerted. After 3 s at the location, after 10 s if unable to reach it, or at 16 tiles from its anchor → Calm-down. |
| **Alerted** | Meter 100 or attacked | Becomes hostile if the two sides are enemies; otherwise reacts as a witness or warning NPC. Starts combat from current positions and shares the alert. Meter stays at 100 while the target is seen or being fought. | After 3 s without seeing or hearing the target → Searching. |
| **Searching** | Lost contact after Alerted | Goes to the last known position and checks up to 2 nearby walkable points within 3 tiles of it. Meter drops to 80 on entry and stays at 80 during the search. | Sees or hears the target: meter resumes increasing from 80; if it reaches 100 → Alerted. After 5 s of searching (8 s total without contact), or beyond 16 tiles from its anchor → Calm-down. |
| **Calm-down** | Investigation or search ended | Sets meter to 40 and returns along a walkable route to the current point of its daily routine or patrol. | Meter falls to 0 after 4 s without new evidence → Unaware. Any new evidence raises the meter normally; thresholds above apply, so reaching 60 starts another investigation. |

- **Decay:** in Unaware and Suspicious, wait 2 s after the last evidence, then reduce the meter by 10 per second. In Calm-down, reduce by 10 per second immediately. In Investigating, the meter does not fall below 60 until the investigation ends; if no new evidence occurs, decay stops at 60. Seeing a target during decay restarts the 2 s delay.
- **Attack:** a damaging attack, or a takedown attempt seen by its target, immediately sets the victim's meter for that attacker to 100. Others learn of it through sight or the shared alert rules below.
- **Disengagement:** an alerted NPC goes to Searching after 3 s without contact. The search lasts 5 s. At 8 s without contact, or beyond 16 tiles from its anchor, the fight ends and Calm-down begins. This preserves the existing escape timings in spec §3.10.

- Each suspicious NPC that turns to look keeps its original patrol timetable; on returning it walks to the nearest patrol point and resumes. NPCs then continue their daily routine from spec §3.9.
- **Peaceful NPCs:** seeing an ordinary traveller does not fill a hostile meter. They build a notice meter only when they see sneaking, trespass, or a crime. At Suspicious they look at the person. At Investigating a guard asks the person to explain or, for trespass, to leave; other residents step back. At Alerted, a resident flees or reports and a guard challenges the person. Sneaking in a public place is suspicious, but standing quietly is not. Sneaking alone never creates a crime or notoriety. Peaceful residents also ignore ordinary footsteps; they react to noise only from an attack, an alarm, or a distraction.
- **Player party as observer:** the same meter determines when hidden enemies are discovered by the party. At 20 the player sees a general direction marker; at 60 an approximate area; at 100 the enemy is revealed to all party members. The player's camera itself does not reveal hidden enemies.

### Sharing alerts

- Suspicion and ordinary investigation are individual. Other group members notice only if they perceive the same evidence.
- An NPC that becomes Alerted starts a **1 s** call, shown by a labeled ring. If that NPC is knocked out or otherwise stopped before the call ends, no call is sent.
- The call reaches conscious allies of the same group within **8 tiles**, or **4 tiles** through solid blockers. Steam does not block it. Recipients learn only the caller's last known position of the target.
- A recipient that can itself see the target follows normal detection. Otherwise it enters **Searching** with meter **80** and goes to the reported position. A recipient does not pass the call on unless it personally becomes Alerted. This prevents one shout from alarming an entire area.
- The player's party members send and receive alerts with exactly the same delay and radius. The human player's interface may display any enemy already discovered by one party member, but companion AI acts on shared information only after receiving it.

- Up to **4** enemies may engage, keeping spec §3.10. Additional aware enemies wait outside the active fight without attacking. They do not act as extra attackers.

### Witnesses, memory and notoriety

- **Crime witnesses:** every conscious NPC that has the actor in its sight cone at the moment of the act, within its effective sight range and with a clear line, is a direct witness. This replaces the two different ranges in [13](13-banditry-crime-notoriety.md) §3 and spec §3.15 for the first loop. Hearing a crime draws an NPC to investigate but does not identify anyone.
- **Identification:** a direct witness identifies the actor if the distance is at most half the effective range, or if the witness has already met that actor (Met or higher in spec §3.9). Otherwise the witness records only a description. Steam and foliage follow (a).
- **Conflicting documents:** 13 proposes daytime witness sight of 12 tiles and 6 in darkness; spec §3.15 says each NPC within 8 tiles with line of sight, without naming a cone. Use 8 tiles, 6 in unlit night or fog, and the 120° cone. Keep the existing night and light rules of spec §3.2.
- **Reports:** a direct witness reports after **60 s** of simulation time, as in spec §3.15. Knocking out that witness pauses its pending report until it wakes. Other witnesses and delivered reports are unaffected. The authority itself needs no courier if it witnessed the act. Companions keep the existing Protective exception.
- **Discovery after the fact:** an ally who sees a knocked-out person wakes them if possible, or investigates and starts Searching. Finding a knocked-out person or other evidence creates an unknown-culprit case with no notoriety.
- **Notoriety:** grows only when a report identifying the culprit reaches another person or authority. In the first loop, apply it when the 60 s report reaches the faction. Doc 13 also applies it when a witness first tells any other person; for the first loop, tactical shouts describe a location and a fight and do not count as crime reports. Each faction counts one crime once.
- **Decision 21:** a knockout never gives a hidden recruitment advantage. If an NPC later learns who attacked them, use the existing harm and memory rules. Keep secret harm limited to the existing first-loop cases in spec §3.9.
- **Memory:** tactical memory of a position ends with Calm-down. A person who was Alerted and identified someone remembers that encounter for **1 simulation day**; meeting that person again raises suspicion to **20**, not directly to Alerted. Crime records and personal life memories persist under the existing rules.

### Saves

| Saved | Temporary, not saved |
| --- | --- |
| Every active meter above 0 with its observer, target, state, last known position, and remaining timers; pending alert calls; pending ambush plans; knockout remaining time and immunity; who knows the ambush; road-ambush event and cooldowns; practiced stealth events needed to prevent duplicate rewards; witness and crime records | Current visibility cache, noise impulses already processed, drawn cones, sound markers, temporary surface effects including steam (cleared on save and load under spec §3.11) |

Save only nonzero records, with a proposed cap of **4 KB** for stealth records at 80 NPCs. If the cap would be exceeded, never drop crime, knockout, or event records; do not create additional ambient detection records, and report the overflow in testing. Old saves load with empty stealth records. Pause and offline time freeze all timers. On loading, give the player **2 s** before restored enemies begin a new attack, while keeping their saved states. Reloading does not reroll a storyteller event.

## 4. (c) Ambushes in both directions — proposal pending owner sign-off

This section and all of its names and values are a **proposal pending owner sign-off**.

### The player sets an ambush

1. The player switches to top-down view if desired and presses **Pause**. Switching views never pauses by itself. The same plan can also be made during a tactical pause in the other views.
2. Under **Orders → Sneak**, the player selects one member or the whole party and queues movement to covered positions. A planned sneak move uses one slot of the existing queue of **4** orders per member.
3. **Orders → Ambush** assigns each participating member, up to **3 people plus 1 creature**, to Attack or Knock out a known target. Several members may target the same enemy; only one may be assigned a knockout to that enemy. The ambush action uses one queue slot.
4. The player chooses a trigger: **All in position** (default) or **On my signal**. Preview each member's route, range, line of sight, and expected bonus. Invalid assignments show the reason.
5. On resume, members move to their positions and wait. With **All in position**, every member acts in the same simulation step once all are ready, after a **0.2 s** check. With **On my signal**, members wait until the player presses **Start ambush**. Waiting has no time limit for the player's chosen trigger other than discovery; show a reminder after **30 s**.

**Target moved:** if the target is still within range and line of sight, strike its current position. If not, that member may adjust by up to **2 tiles**; if the target remains unreachable, cancel that member's attack and hold. With All in position, cancel the whole unstarted plan and show **Target moved**, keeping everyone sneaking. With On my signal, the player may resume individual actions or cancel.

**Party discovered:** if any target or nearby enemy becomes Alerted before the opener, cancel the unstarted ambush, keep positions, and show **Ambush discovered**. Members defend themselves under existing AI priorities. Do not pause automatically unless the player has enabled the existing auto-pause assist from [43](43-accessibility-and-controls.md). If only suspicion rises, show the meter and let the plan continue.

**Two members on one target:** resolve simultaneous opener damage from a snapshot taken at the start of the step. If a target surrenders or is knocked out, extra planned attacks against that target become no action without spending an arrow.

**Solo:** the same plan works with one person. In first or third person, a solo player can also strike directly or start a knockout without pausing. The direct strike counts as an ambush if the target has not become Alerted and the player is sneaking or the target cannot see the player.

### Ambush bonuses

| Opener | Effect |
| --- | --- |
| Any first attack on an enemy whose group is not Alerted | **+20%** additive damage, or the existing **+15%** flank bonus if from side or rear. Use only the larger value, never both. |
| Side or rear opener | Also unblockable, under the existing flank rule. |
| Rolled attack | Existing hit formula, including +5 for a flank. Add **+10** hit points for an ambush, still within 50–95%. |
| Direct control | A connected strike always hits under decision 44. No hit roll and no conversion of this ambush accuracy bonus into critical chance. Range and line of sight still apply. |
| Affected enemies | Their first attack after the opener is delayed by **0.5 s**. Every attack still shows its normal telegraph. |

The existing **+50%** cap on additive damage bonuses remains ([34](34-stats-combat-formulas-balance.md) §3). Each enemy can receive ambush bonuses from the party's **one** opening step per encounter. All simultaneous openers are evaluated before any of them alerts the group. Leaving combat and hiding does not restore the bonus against the same enemy until that enemy has returned to Unaware and **60 s** have passed. Ambush bonuses do not change elemental damage rules or stack as a separate multiplier. Barkcutters use the same bonus when they ambush the player.

### Barkcutter road ambushes on the player

**Setup:** use existing Barkcutters at one of the existing road points. Choose a point at least **20 tiles** from the party and outside the party's sight. Never place an ambush in a settlement, protected camp, or the opening tutorial. Respect encounter budgets: **2** enemies for a solo player, **3** for two people, **4** for three.

**Warning signs:** every ambush has at least two physical signs that any player can notice: cart goods scattered beside the road, and a split-axe marker or cut branches at the roadside. Place the first sign **16 tiles** before the ambush and the second **8 tiles** before it. Approaching from another direction still shows the signs within those distances. Show a caption with any sound cue. Following [17](17-exploration-ruins-dungeons-discoveries.md) §5, do not use false clues with the same shapes.

**Observation:** when the nearest party member first comes within **12 tiles**, and again at **8 tiles** and **4 tiles**, check each conscious party member separately using spec §3.3: **K(WIS) + Observation level − 1 ≥ difficulty**. At night or in fog, the distances remain the same, but only a member who has a clear line to the roadside signs can check.

| Distance | Difficulty | Success reveals |
| --- | --- | --- |
| 12 tiles | 10 | All hidden Barkcutters, their positions, and one safe direction away |
| 8 tiles | 5 | All hidden Barkcutters and their positions |
| 4 tiles | 0 | The nearest hidden Barkcutter; the others are revealed when the ambush starts |

A character with WIS 5 cannot fail difficulty 0 unless a modifier lowers WIS. The Scout creation spread has WIS 7, so it passes only difficulty 0 at the start; with Observation 4 it passes difficulty 5 (2 + 4 − 1 = 5). A successful companion says one short line. Checking again by pacing back and forth gives no new roll and no extra practice. A tamed Greyroot hound gives a visual warning at **8 tiles** regardless of the check, without revealing positions.

**If spotted:** the player can take another road, go around off-road, negotiate, set a counter-ambush, warn the caravan, or walk away. The Barkcutters do not spring the planned ambush on a party that moves away. If the party approaches within **3 tiles** after spotting them, they step out and offer to let the party pay **5 tallies**, talk, or fight.

**Order at 4 tiles:** resolve the party's final Observation check first. If anyone succeeds, the Barkcutters hesitate, and the party receives the choices for a spotted ambush.

**If not spotted:** Barkcutters wait until a party member is within **4 tiles**, then step out. They show a **1.5 s** warning with a directional arrow, caption, and text **Ambush!** before their first attack, longer than the normal minimum telegraph of 0.6 s. The player may pause and plan during this warning. Their opener uses the ambush bonus only against party members who did not reveal them. They still offer surrender at 25% Health.

**Storyteller hook:** add major event `event.vw.road_ambush` to spec §4.6, tagged `errand.threat` and `errand.parley`, through the existing scheduler in [23](23-living-world-storyteller-events.md) §5. Cause: Barkcutters are present near a road and a caravan or the party is travelling. Use the saved storyteller random stream.

| Setting | Event | Barkcutters | Minimum time between road ambushes |
| --- | --- | --- | --- |
| Calm | Replace the surprise attack with a **minor** roadside warning; one Barkcutter offers a choice to turn back or talk and attacks only if the player attacks | 1 | 40 minutes |
| Standard | Major | Up to 2 | 20 minutes |
| Eventful | Major | Up to the encounter budget | 15 minutes |

Keep one active road ambush at most, and the existing limits: at most 1 major threat, 10 minutes between major threats, no repeat of the same event type in one settlement within a day, none during the first 3 minutes after loading, none in the protected camp or finale, and no new major threat while a solo character or two members are seriously wounded. A road ambush does not overlap with hounds or the toll event. Use the same place rule for the road point as for settlements. An ignored ambush expires after **1 simulation day**. The cooldown starts when the ambush ends and survives saving. Reducing or changing the storyteller setting affects only future events.

## 5. (d) Non-lethal takedowns — proposal pending owner sign-off

This section and all of its names and values are a **proposal pending owner sign-off**.

**Default choice.** The contextual action is **Knock out**. In the first loop, killing people is unavailable, consistent with spec §1.5 and §3.10. Later, killing appears as a separate item in the action menu, never as the default, and requires a second confirmation with **Cancel** focused first. The choice never carries over to the next target.

| Rule | Proposed value |
| --- | --- |
| Position | Attacker is sneaking, within **1 tile** of the target, in the target's rear **120°** arc, within **0.5 tile** vertically, with no solid blocker between them. |
| Target awareness | Target is Unaware, Suspicious, Investigating, or Calm-down, and the target is not currently seeing the attacker. Not available against an Alerted or Searching target; in that case fight normally until surrender. |
| Timing | **1.2 s** channel, costing **2 Fatigue**. Success is guaranteed if the channel completes. The attacker cannot move during it. |
| Interruption | Taking damage, the target turning to see the attacker, moving, or cancelling stops the action. An interrupted takedown creates a **4-tile** noise and alerts the target. A voluntary cancel before **0.4 s** is silent. |
| Result | Knocked out for **60 s**. No Health is removed by the knockout itself. No weapon or new skill is required. |
| Waking | Timer ends; an ally uses **2 s** to wake the person; the person takes any damage; or the world advances through sleep. On waking, the person enters Investigating at meter **60** and looks around the place where they woke. If they saw the attacker during an interrupted attempt, they wake Alerted. |
| Repeat protection | After waking, **30 s** immunity to another knockout. Surrendered people cannot be knocked out again to farm progress. |

**Presentation:** the attacker wraps both arms around the target's shoulders in a brief restraining hold, and both figures lower to the ground. No blood, neck-breaking, choking close-up, or weapon impact is shown. A steady **Knocked out** label and remaining time appear above the person. With Reduce motion, use a short fade to the resting pose.

**Excluded targets:** children and anyone under 18; all peaceful people in the first loop; party members; surrendered, downed, or already knocked-out people; all creatures and animals; Mossbell; and anyone protected by an essential quest role while that role is active, unless the quest explicitly allows it. Show the reason on the disabled action. Companions perform knockouts only on a player order. Enemies do not use instant knockouts on the player's party; their attacks keep normal telegraphs, and companion defeat remains recoverable.

**Carrying and hiding:** defer carrying or dragging people. In the first loop, a knocked-out person stays where they fell. If they fell inside soft cover, another observer must come within **2 tiles** to see them, using the existing foliage rule. No automatic hiding occurs. Later, allow carrying an unconscious hostile adult up to **6 tiles** at **1.5 tiles/s**, with no sprinting or attacking while carrying; put them down with one action. Carrying someone never removes a witness's existing knowledge.

**After waking and recruitment:** a knocked-out Barkcutter who wakes while the rest of the group is defeated or gone withdraws as released surrendered people do. If the player is nearby, offer **Talk**, **Let go**, or **Leave**. The person remembers whether the player spared them. A generated adult Barkcutter who was spared becomes available for the **Reformed** route in [27](27-npc-lives-status-recruitment.md) §5: the player offers a lawful alternative, and the normal recruitment score and blocks apply. Add a proposed **+1** modifier for having been spared, replacing the single existing modifier and never stacking above +1. If the player attacked that person unlawfully or robbed them, this modifier is not granted. Recruitment is never automatic, and authored routes such as Toren Kestil's quest remain unchanged. A knockout creates no loot; taking belongings would be looting, and robbing surrendered people remains unavailable in the first loop.

### Crime and justice

| Act | Classification | If an identified report spreads | If nobody reports |
| --- | --- | --- | --- |
| Knock out a Barkcutter who is holding a captive, setting an ambush, or attacking | Proposed lawful stopping of an active hostile in the first loop | No crime or notoriety. Other Barkcutters may still become wary | No notoriety |
| Knock out a peaceful person (later) | Assault, [13](13-banditry-crime-notoriety.md) §2 | Assault notoriety **10**; fine **4 units = 20 tallies**, plus compensation for lost property; no-money alternative **2 service tasks** or short jail ([25](25-law-justice-guards-trials.md) §3) | The victim wakes and knows only that someone attacked them, unless they identified the attacker. Unknown-culprit evidence adds no notoriety |
| Kill a person (later) | Killing, unless an existing lawful exception in 13 applies | Killing notoriety **25**; fine **12 units = 60 tallies**, with a hearing available; jail or a longer restoration task | Unknown-culprit case if the body is found; no notoriety until a culprit is reported |
| Harm a surrendered or already knocked-out person | Assault; if killed, killing | Apply the corresponding penalty above | Same reporting rule |

Doc 13 defines lawful self-defense narrowly as defending against an ongoing attack. The first row is therefore a proposed clarification: before committing an opener, show **Hostile — no crime** or **Crime if reported**. Do not treat a faction label alone as making every member a lawful target. A Barkcutter who has withdrawn is no longer an active hostile.

A victim attacked from behind does not automatically identify the attacker. If the attacker is still visible when the victim wakes, use the normal identification rule at that moment. The victim may describe the place and time. Later trials and jail stay tied to 25; combined payments remain capped at **16 units = 80 tallies**. First-loop basic crime keeps its existing settlement flow, with no pursuit or arrest.

## 6. (e) Paths, proficiencies and tags — proposal pending owner sign-off

This section and all of its names and values are a **proposal pending owner sign-off**.

**Proficiency.** Reuse existing **Tracking** (`prof.tracking`) for quiet movement in the first loop. This avoids adding a proficiency beyond those approved, including decision 38, and gives the Scout and Hunter approach a use outside combat. Observation remains the proficiency for noticing danger. Unlearned proficiencies count as level 1 for checks; a first successful meaningful use learns Tracking under the existing rule.

**Practice.** Award 1 Tracking practice for each of: passing a hostile observer's sight area and reaching safety without alerting that group; a successful knockout; a successful ambush opener. Award 1 Observation practice for the member who first reveals a road ambush. Apply existing growth settings and the throttle of **3** paid repeats per action and target per **60 s**. Award each encounter's practice once. Merely toggling sneak is Trivial and gives nothing.

**Paths.** Do not add a Path in the first loop. Add the same successful stealth events as optional step sources to existing Paths:
- **Path of the Trailwise** (`path.trailwise.basic`): first successful unnoticed passage past each distinct hostile group, weight ×1.
- **Path of the Lone Hunt** (`path.lone_hunt.basic`): successful ambush opener or knockout with no ally within 12 tiles, weight ×1.
- **Path of the Shieldmates** (`path.shieldmates.basic`): assisting another member's successful ambush or knockout, weight ×1.
- Existing hits continue to feed the **Path of the Bow**. **Hunter** already scores from `role.stealth`. Add `role.stealth` to Trailwise only if the owner approves; the recommendation is to leave its existing tags unchanged and let Hunter score through its existing `form.track` match.

A dedicated **Path of the Quiet Step** is deferred. If added later, give it the normal Basic Path budget and recalculate Insight supply. None of this changes v1 canon: Rare Elite Class Paths retain 5 Tiers, standard Elite Paths retain 3, and the dedicated Profession Path slot keeps its existing unlock rule. Companions earn only for their own actions.

**Skills.** Sneak, Distraction, Ambush, and Knock out are basic actions outside the 4 skill slots. Existing elemental actions keep their current costs.

### Tags

All tags below are existing unless marked new. Reuse [45](https://github.com/systematic-creator/system-lands-rbx/blob/73cc4f6faa6f14eb5f2eb388fd3fe6692d217350/docs/research/45-universal-tag-registry.md). Type tags live once on the definition. No new instance tag is proposed, and no tag describes morality.

| Stable ID | Existing or new | Storage | Rule or filter |
| --- | --- | --- | --- |
| `disc.martial` | Existing | Type | Tags the knockout action; filters it under physical techniques |
| `role.stealth` | Existing | Type | Tags sneak, distraction, ambush, and knockout actions; Hunter scoring already reads it; filter for stealth actions |
| `role.combat` | Existing | Type | Distinguishes an ambush attack; filter |
| `role.noncombat` | Existing | Type | Distinguishes sneaking and distraction as noncombat actions |
| `role.exploration` | Existing | Type | Tags checking roadside warning signs through Observe; filter |
| `form.control` | Existing | Type | Marks knockout as a disabling action; AI avoids targeting an already disabled person |
| `form.track` | Existing | Type | Connects quiet movement to existing Tracking; filter |
| `form.observe` | Existing | Type | Marks roadside warning-sign checks; filter |
| `form.melee`, `form.ranged` | Existing | Type | Distinguish the two kinds of ambush attack; filter |
| `form.party`, `form.solo` | Existing | Type | Filter for coordinated and solo ambush actions on the planned-order card; do not change existing Path tags |
| `use.light` | Existing | Type | A lit carrier restores normal sight range within 4 tiles; gear filter |
| `use.clothing` | Existing | Type | Filter for clothing that may later carry quiet-movement effects; no first-loop bonus |
| `use.armor` | Existing | Type | Gear filter; armor affects noise only through existing load |
| `feat.plant` | Existing | Type | Only plants whose definitions also have the sight-cover flag provide soft cover; filter |
| `feat.tree`, `feat.rock` | Existing | Type | Standing trees and rocks block sight; filter |
| `place.roadside` | Existing | Type | Eligible location filter for road-ambush events |
| `place.settlement`, `place.campsite` | Existing | Type | Exclude settlements and protected camps from road ambushes |
| `cond.steam` | Existing | Derived, temporary | Blocks sight on that tile for both sides |
| `cond.wet` | Existing | Derived, temporary | Allows the existing steam reaction |
| `elem.fire`, `elem.air` | Existing | Type | Identify the existing actions that create and clear steam |
| `civic.outlaw` | Existing | Type | Public legal standing; never by itself decides whether a takedown is lawful |
| `errand.threat`, `errand.parley` | Existing | Type or existing derived errand | Road-ambush event receives hostile weighting and offers a spoken resolution |
| `kind.person` | Existing | Type | Only people can be knocked out |

Terrain remains the existing typed terrain (`OPEN_GROUND`, `BLOCKED_OBSTACLE`, `ROAD_OPEN`, `WATER_BLOCKED`, `FORD_OPEN`); noise reads those values directly. Sneaking, notice states, and knockout are typed state, not new tags. Sight-blocking flags are definition fields. This adds **0** tags and **0** families to the registry's **188** tags. Store these action classifications on the action definitions, adding those definitions as carriers in 45 if needed; each definition still stores its type tags only once.

Undiscovered tags follow decision 55: one **Unknown** marker, revealing neither hidden tag names nor their count. Cones, foliage outlines, and filters must not reveal unknown tags. A hidden enemy's cone is not sent to the client before discovery.

## 7. (f) Phone and Xbox controls and readability — proposal pending owner sign-off

This section and all of its names and values are a **proposal pending owner sign-off**. All bindings below are remappable, following [43](43-accessibility-and-controls.md) §2. No existing default binding is removed.

| Action | Phone | Xbox, direct control | Xbox, top-down |
| --- | --- | --- | --- |
| Sneak on or off | New **Sneak** button beside Orders; also in Orders | Click left stick, which is unassigned in spec §3.18; alternative in Orders | **X → Sneak**; click left stick for selected members |
| Sneak the whole party | **Orders → All → Sneak** | Open Orders; select all | LB + RB selects all, then **X → Sneak** |
| Knock out | Contextual **Knock out** button, which runs the 1.2 s action on one tap | **A** when the context prompt reads **Knock out** | **X → Knock out**, then choose target with **A** |
| Kill (later only) | **Orders → More → Kill**, then confirmation | Open Orders, choose **More → Kill**, then confirmation | **X → More → Kill**, then confirmation |
| Distract | **Orders → Distract**, then tap a tile within 6 tiles | Open Orders, choose **Distract**, aim, press **A** | **X → Distract → A** |
| Plan an ambush | **Pause → Orders → Ambush** | **D-pad down**, then open Orders and choose **Ambush** | **D-pad down → X → Ambush** |
| Assign an ambush target | Tap member, tap target, choose Attack or Knock out | LB/RB select member; **A** assign; **Y** cycle targets | Same |
| Start ambush on signal | **Start ambush** button | Open Orders → **Start ambush** | **X → Start ambush** |
| Cancel | **Cancel** button | **B** | **B**; while paused, B undoes the last order as now |
| Toggle carried light | **Orders → Light** | Orders → **Light** | **X → Light** |

- Opening Orders on Xbox in direct control uses the existing control: hold **RT** outside combat (spec §3.18). In combat, RT blocks, so offer Sneak and other stealth orders through D-pad down pause, during which RT is not needed to defend. Add a paused direct-control rule: while paused, **X** opens Orders. This avoids changing the live combat block.
- Sneak defaults to **Toggle**, with a **Hold** option under 43. Leaving sneak mode happens on sprint. Each character keeps their own sneak state when control switches. Followers copy a change to the leader's state unless they have an individual order.
- The normal Interact action keeps priority for picking up items, talking, and reviving only when the player is not sneaking. While sneaking behind a valid target, **Knock out** takes priority; the other actions remain in Orders. Show the action's name before activation.
- Every action has a visible button alternative, so no action depends on a long press or gesture. Phone targets remain at least **48dp** with **8dp** spacing, including mirrored and resized layouts. Keep the centre clear in first person ([39](39-ui-ux-wireframes-spec.md) §5).

### Views and cues

| View | Proposed display |
| --- | --- |
| First person | A compact exposure label below the reticle: **Hidden**, **Being noticed**, or **Detected**. Known watchers show a meter above their heads. Edge arrows point to watchers outside the view and to incoming road-ambush warnings. Show one selected watcher's ground cone only when sneaking or inspecting. |
| Third person | The same exposure label, meters above known watchers, and ground cones for up to **2** nearby known watchers while sneaking. Do not cover the controlled character. |
| Top-down | Ground cones for up to **4** known watchers on phone and **6** on Xbox, prioritizing the selected watcher, then those with the highest meters, then distance. Show planned sneak routes as dashed lines and an ambush line to each target. Freezing a paused cone keeps its exact shape. |

- Draw cones from the same grid used for detection, cut off by solid blockers and steam. A cone shows where that watcher can look; foliage still reduces detection inside it, and its boundary is marked separately.
- **States:** Unaware, no icon or an empty ring; Suspicious, half-open eye and a question-mark badge; Investigating, diamond with **?**; Alerted, open eye and **!**; Searching, magnifying-glass icon; Calm-down, downward chevron. Write the state name next to the selected icon. Fill the ring as well as changing its shape. Colors only supplement these cues and follow 43's palettes.
- A movement noise made by the controlled character shows a short outlined ring when it reaches any listener. Mark the place an NPC is investigating with a small square labeled **Checking here**.
- Show **In light** or **In darkness** and **Soft cover** as small words near the exposure label while sneaking.
- Text is at least **16** logical pixels on phone and **26 px at 1080p** on Xbox, supports up to 200%, and has at least **4.5:1** contrast. Markers and boundaries have at least **3:1** contrast against the scene.
- Attack warnings always draw above stealth overlays. Reduce motion disables pulsing; use steady outlines and stepped meter changes instead. Provide captions for calls and warning sounds, and use the existing haptic setting.
- A setting **Vision cones** offers **Off**, **Selected**, and **Automatic** (default). Hiding cones does not change detection.

## 8. (g) Performance budget — proposal pending owner sign-off

This section and all of its names and values are a **proposal pending owner sign-off**. These are targets to measure, not measured results. Keep the targets of **30 FPS** on low-end Android and **60 FPS** on Xbox in [42](42-technical-prototypes-performance-budget.md) §5 and spec §5.4.

**Server time:** at most **0.5 ms** per frame for all detection, inside the existing **3 ms** AI and pathing budget (hard ceiling **4 ms**). Tag queries made by detection also count toward the existing **0.3 ms** tag-query limit in [49](49-tag-system-technical-design-roblox.md); they are not an additional allowance. Cache each definition's relevant tags.

| Observer distance to nearest party member | Rate | Targets |
| --- | --- | --- |
| Engaged in stealth or combat, or within **16 tiles** | **5 Hz** | At most 4 opposing targets each |
| More than **16** and up to **32 tiles** | **2 Hz** | At most 4 |
| More than **32 tiles**, Reduced or Abstract tier | No individual sight checks | Use scheduled storyteller and crime events only |

- Two NPCs neither of whom is in the party check each other only if at least one is within 16 tiles of the party and an event involves them. This limits NPC-to-NPC checks.
- **Spread work:** the server runs at about 60 frames per second. Process at most **4 observers per frame**, in round-robin order with engaged observers and overdue observers first. At most **16** observer–target pairs per frame, giving a capacity of **240** observer updates per second.
- **Expected load:** 12 nearby observers at 5 Hz = 60 updates/s; 12 more distant observers at 2 Hz = 24 updates/s. Total **84** updates/s, or **336** pair checks/s at four targets each. This fits within the rig caps of 24 full and 24 reduced.
- **Cheap tests first:** distance and height, then cone angle, then a walk over the authoritative tile grid for blockers and steam. At 10 tiles the grid walk touches only a short sequence of tiles. Use an engine raycast only for an additional blocker that the grid cannot represent, with a filter that includes blockers only. Do not let client streaming change server sight.
- **Noise:** send each noise only to listeners in neighboring cells within its radius. Merge continuous footsteps into one noise per moving character every **0.2 s**.
- **Immediate changes:** an attack always checks line of sight at impact. When steam appears or clears, mark affected observers for the next frame and give them priority, staying within the same per-frame cap. At most 12 temporary surfaces can exist.
- **Client cones:** at most **0.3 ms** on phone and **0.3 ms** on Xbox per frame. Draw each cone as one flat set of primitives or an equivalent single overlay, using **12** rays across 120°. Rebuild at **5 Hz** on phone and **10 Hz** on Xbox, and only when the watcher, blockers, or steam changed. At most **2** cone rebuilds per frame. Reuse overlays and add no lights.
- **Network:** send meter changes at most **5 Hz**, only to the local player, and only for known watchers. Send state changes when they occur.

**World setup caps (decision 42).** Population scale stays at most **1.5×**, with starting populations of 35, 40, or 51 and a hard cap of **80** living NPCs. Creature density stays at most **1.5×**, with at most **8** visible wild creatures. One region, two settlements, and the same rig caps remain. Higher settings may increase the number of nearby candidates but do not raise the per-frame cap. No new world-setup slider is needed.

**Downgrade.** If detection exceeds **0.5 ms** or total AI exceeds **3 ms** for **1 s**, first reduce client cones to **2** on either device and lower distant observers from 2 Hz to **1 Hz**. If still over budget after another **2 s**, lower peaceful observers that have no meter above 0 from 5 Hz to **2.5 Hz**. Keep party observers, hostile observers with an active meter, and combat telegraphs at their normal rates. Never change sight ranges, meter speeds, or witness rules to save time. Restore one level after **5 s** with total AI below **2.5 ms**. If the overload persists, follow 42's fallback of reducing ambient NPCs. Use the same scheduling for both sides wherever possible; under downgrade, symmetric priority means a hostile observer and a party observer in the same encounter keep equal rates.

## 9. (h) First loop, later phases and spec changes — proposal pending owner sign-off

This section and all of its names and values are a **proposal pending owner sign-off**.

| First-loop core | Later |
| --- | --- |
| Sneaking, symmetric sight and hearing, light, soft cover, steam and Air | Disguises, height bonuses, stealth clothing effects |
| Full notice meter, investigation, local alert sharing, crime witnesses | Wider rumor networks already planned for later crime |
| Distraction with a pebble | Traps and additional distractions |
| Solo and party ambushes from paused planning | Mounted ambushes, after the mounted phase |
| Barkcutter road ambushes with Observation checks | Ambushes on caravans as a player crime, other regions |
| Knockouts of hostile adult people only | Lethal choice, knockouts of peaceful people, carrying and hiding people |
| Existing Tracking, Observation, and Paths | Dedicated stealth proficiency or Path, if approved |

**S7 slice (decision 47).** Include the opening rescue in `quest.vw.rescue` as the teaching encounter: one patrolling captor, the existing **10 s** gap every **30 s**, two soft-cover patches, sneaking, the notice meter with investigation, one pebble distraction, one knockout, and a solo planned ambush that also works with Gareth once he joins. Keep paying or fighting as alternative ways through. Provide the optional road ambush as a separate playtest scenario that the owner can start, using 2 Barkcutters, so the opening route remains unchanged. Steam integration can be checked at M6, when the spec introduces element interactions; if steam is available earlier, test it too.

### Changes to the first-loop spec

| Section | Proposed change |
| --- | --- |
| §1.1–1.5 | Add core stealth, ambushes, and knockouts to scope. Keep peaceful assault, lethal killing, and disguises out. |
| §2.1–2.2 | Mention avoiding or ambushing an encounter as a minute-to-minute option. |
| §3.1 | No new world setting. Confirm that downgrade behavior respects existing caps. |
| §3.2–3.3 | Reference the shared detection model; add sneak speed, noise, soft-cover flags, and sight-blocking flags. |
| §3.4–3.5 | Add Tracking practice and Path step sources from (e). Leave the proficiency list unchanged. |
| §3.7 | Add a skippable stealth lesson at the captors' camp. Lessons still never pause or move the camera. |
| §3.8 | Add Sneak, Distraction, Knock out, and Ambush orders; define group sneak behavior and cancellation. |
| §3.9 | Add the knockout interruption of a routine, the proposed spared modifier, and NPC memory of being spared. |
| §3.10 | Replace simple detection at 8 tiles with (a)–(b); add ambush bonuses and knockout rules while keeping direct hits, surrender, and encounter limits. |
| §3.11 | State that steam and Air affect party sight, enemy sight, and witnesses equally, and that sound passes through steam. Elemental damage follows decision 52: Wet ground and an Earth shield each reduce Fire damage by 20%, at most −20% together, and no first-loop interaction increases damage. |
| §3.15 | Use the unified witness rule; pause a knocked-out witness's pending report; add lawful knockout clarification. |
| §3.16 | Add doubled hearing for Greyroot hounds; tame creatures follow sneak orders. |
| §3.17 and §5.3 | Add saved stealth records described in (b), migration defaults, and the 4 KB cap. |
| §3.18–3.20 | Add controls, cues, captions, and accessibility settings from (f). |
| §3.21 | Add the tag uses from (e), with no new tags. |
| §4.2 | Add soft-cover patches to the captors' camp and selected roadside points. |
| §4.4 | Add hearing radius for hounds and knockout eligibility as typed definition fields. |
| §4.6 | Use this model in `quest.vw.rescue`; add `event.vw.road_ambush`. |
| §4.7–4.8 | Add step sources; list basic stealth actions separately from slotted skills. |
| §5.1–5.2 and §5.4 | Add the server detection module, scheduler limits, and performance and downgrade rules. |
| §6.1–6.2 | S4: basic sight, meter, and direct and ordered openers. S5 and M3: controls and opening lesson. **S7:** content above. **M4**, after owner approval: witnesses and random road ambushes. **M6**: steam. Keep M7–M9 regression and device tests. |
| §7 | Add risks: stealth too strong, too hard for solo players, phone clutter, and save growth. |

**Acceptance tests on Android and Xbox, to run during later development:**
- In all three views, a player and an enemy placed in mirrored positions detect each other at the same distance and time.
- Day, night, fog, and light give 8, 6, 6, and 8 tiles respectively.
- Steam blocks both sides for 3 s; Air restores sight immediately; sound still passes.
- A partial meter leads to investigation and return to routine; a full meter shares only within the alert radius.
- A solo player and a party of 3 plus 1 creature each complete a paused ambush; moving and discovering targets cancel it correctly.
- A road ambush can be spotted, avoided, and survived without spotting it, under all three storyteller settings.
- Knockout is the default; excluded targets cannot be knocked out; reports and saves preserve witness knowledge.
- Saving and loading during investigation, an ambush plan, and a knockout restores the same state.
- Run the performance tests of spec §5.4 at maximum population and creature density.
- At least 5 of 6 testers per device complete the opening stealth lesson without help; proposed as a usability target matching S5.

### Changes to other documents

- **01:** no canon change. Record the additional step sources in the spec, as it already does for other filled-in step sources, and get owner approval because they extend existing Paths.
- **04, 06, 10, 39, 43:** add controls, cone display, and ambush planning.
- **12:** add notice states and shared alerts to NPC AI.
- **13, 25:** record the unified first-loop witness range and the lawful knockout clarification.
- **17:** add roadside ambush signs to clues.
- **20, 34:** add ambush bonuses within existing caps.
- **23, 38:** add the road-ambush event and opening stealth lesson.
- **24:** add the stealth lesson to onboarding.
- **27, 28:** add NPC memory after a knockout and hound hearing.
- **29:** point detection reductions to this common model.
- **40:** add captions and sounds for suspicion, investigation, alarm, and knockout.
- **41, 42, 49:** add save fields, performance tests, and tag uses.
- **45:** add the new uses to existing tag rows; registry count stays 188.

## 10. Open questions for the owner

All options are a **proposal pending owner sign-off**.

1. **How should quiet movement improve?**
   - A. Reuse Tracking, as proposed here (recommended).
   - B. Add a new Stealth proficiency in the first loop.
   - C. Use Agility only in the first loop.
   - D. Add a dedicated stealth Path in the first loop.
2. **How much stealth should S7 contain?**
   - A. The opening rescue plus an optional road-ambush scenario (recommended).
   - B. Only the opening rescue.
   - C. The full first-loop stealth system, delaying S7 if needed.
   - D. No stealth before S7; add it afterward.
3. **What should Calm do with road ambushes?**
   - A. Use a minor roadside warning with one Barkcutter (recommended).
   - B. No random road ambushes on Calm.
   - C. Use the Standard ambush with a longer cooldown.
   - D. Let the player choose road-ambush frequency separately.
4. **When should carrying knocked-out people be added?**
   - A. After the first loop (recommended).
   - B. In the first loop, for hostile people only.
   - C. In the first loop, for any adult the player can knock out.
   - D. Never add carrying.
5. **Can the player choose a lethal takedown later?**
   - A. Yes, after the first loop, as a separate confirmed choice (recommended).
   - B. Add it in the first loop only against active hostiles.
   - C. Allow it only after a target surrenders, later in the game.
   - D. Keep all takedowns non-lethal.
