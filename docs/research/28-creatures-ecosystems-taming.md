# 28 — Creatures, ecosystems, and taming

**Target file:** `docs/research/28-creatures-ecosystems-taming.md`
**Scope:** System Lands (RBX) only.
**Status:** Research and proposals. Not canon; requires lead review and owner approval.

This report adds a lightweight ecosystem and optional taming. Under [vision §5](../vision.md#5-decisions--owner-2026-12-28), every NPC and character has its own status menu and simulated life. Under decision 24, every creature has a compact status card and tamed creatures get a fuller card (layouts in [39](39-ui-ux-wireframes-spec.md)). Wild animals do not need full Path histories. This report reuses combat roles from [20](20-party-tactical-combat.md), simulation tiers from [12](12-npc-party-ai-offscreen-simulation.md), world events from [23](23-living-world-storyteller-events.md), and transport rules from [26](26-mounts-caravans-travel-logistics.md).

**Verified facts** carry source links and were read on 2026-12-28. Everything proposed for System Lands is a **proposal**, including creature names and values. Reference games are inspiration only.

## 1. Reference comparison — verified facts

| Game | Observed design | Lesson for System Lands (opinion) |
| --- | --- | --- |
| *Valheim* | Creatures are listed by biome and include passive creatures, which provide resources, and aggressive creatures. Feeding calm animals tames them; fed tamed animals can breed. Tamed animals can follow, guard, or be ridden, depending on the animal. Aggressive and passive creatures are sources of loot or resources when killed. | Give each habitat a recognizable set of creatures. Connect hunting to physical crafting materials. |
| *Palworld* | Capture uses capture items, and success depends partly on the creature's remaining health. Captured creatures can join the party, help with travel, or work at bases according to their work suitability. They need food and care. | Separate travelling companions from settlement workers. Do not require weakening a creature to befriend it. |
| *Wartales* | Wild animals can be encountered in the world and some can be captured for the warband. Captured animals usually act automatically in combat, with special ways to direct them. | Keep animal companions simple to command, with automatic behavior by default. |
| *RuneScape: Dragonwilds* | Hunting supplies materials such as meat for cooking and hides for making leather. Regions have distinct wildlife; undead dominate Fellhollow, including its wildlife. | Use wildlife to distinguish regions and connect hunting to existing crafting and cooking. |

Sources: [Valheim Creatures](https://valheim.wiki/w/Creatures), [Valheim Taming](https://valheim.wiki/w/Taming), [Palworld Pals](https://palworld.wiki.gg/wiki/Pal), [Wartales Animals](https://game.wiki/wartales/animals), [Dragonwilds Animal Hide](https://dragonwilds.runescape.wiki/w/Animal_Hide), [Dragonwilds Raw Game Meat](https://dragonwilds.runescape.wiki/w/Raw_Game_Meat), [Dragonwilds Fellhollow guide](https://runescape-dragonwilds.wiki/guides/fellhollow-region-guide/).

## 2. Ecosystem roles and simulation (Q1) — proposal

| Role | Normal behavior | Response to the player |
| --- | --- | --- |
| **Prey** | Graze and drink; eat local forage | Flee when approached closely or when startled |
| **Scavenger** | Seek remains and dropped food; stay near trails | Keeps its distance; later versions may take unattended food through a recorded physical transfer |
| **Predator** | Rest in a den, patrol a small area, hunt prey | Watch, warn, then attack if hungry, cornered, or provoked |
| **Territorial guardian** | Remain near a ruin, grove, or nest | Warn when the party enters its boundary; return if the party leaves |
| **Domestic animal** | Stay near an owner's farm or pen; eat provided feed | Usually calm. Taking an owned animal is treated as stealing under [13](13-banditry-crime-notoriety.md) |

**Lightweight population model:**
- Divide each region into a few **habitats**, each associated with forage, water, and dens.
- Each habitat stores a population count per species, a maximum capacity, and a next update time.
- Update each habitat once per simulation day or when the player approaches, whichever is needed. Do not process individual distant animals every frame.
- Each day, compare the habitat's prey and predator counts. If prey are plentiful, predators recover; if prey are scarce, predators range farther. Wild feeding is abstract and does not create collectible items.
- When the player comes near, show a small group drawn from that habitat's population. Full and reduced creature models count toward the existing NPC limits in [12](12-npc-party-ai-offscreen-simulation.md); proposed limit is **8 visible wild creatures** in the first loop, within those overall limits.
- A creature that becomes injured, is tracked, is being tamed, or is involved in a quest receives a stable string ID and an individual record, saved as a delta from the world seed ([02 §1.1](02-portability-architecture.md#11-inherited-system-lands-invariants)). Preserve that state when it leaves view.
- **Drops are recorded once.** When a creature dies, remove it from its habitat or individual record and create its drops once. Taming the same creature also removes it from the wild population.
- **Regrowth:** a habitat below capacity recovers by a proposed **1 animal per species per day**, or less after heavy hunting. Never restore a killed animal immediately in the player's view.
- If heavy hunting empties a habitat, after **2 simulation days** one animal migrates in from a neighboring habitat, reducing that habitat's count. If no neighbor has that species, normal regrowth restores one animal after the same delay.
- Monster surges use [23](23-living-world-storyteller-events.md) and draw from existing habitats or dens.

## 3. Valewood starter creatures (Q2) — proposal

All creatures below are original proposals.

| Creature | Role and habitat | Behavior and danger cues | Physical drops | Taming |
| --- | --- | --- | --- | --- |
| **Fernback deer** | Prey; forest clearings and streams | Grazes in small groups. Raises its broad, leaf-shaped ears and runs if startled | 1 hide and 1 raw meat | Feeding or tracking; can become a pack animal later |
| **Burrtail** | Scavenger; roadsides, fallen logs, edges of settlements | Small, round forager with a bristled tail. Sniffs near food; puffs its tail if cornered and then flees | 1 coarse fiber; rarely worth hunting | Feeding; peaceful camp companion later |
| **Greyroot hound** | Predator; northern forest and rocky paths | Hunts in pairs or small groups. Low crouch and repeated bark before circling; uses the Harrier combat role | 1 hide and 1 fang | Rescue or extended feeding; difficult |
| **Mossbell** | Territorial guardian; overgrown Lost Concord ruins | Large, slow, broad-backed creature. Stamps and lowers its head before charging; uses the Charger role | 1 thick hide and 1 shed horn | Not tameable in the first versions |
| **Lanternwing** | Non-hostile bird; warm clearings | Flutters above tall grass. Flies up loudly when predators or the player approach, warning the player of nearby danger | 1 feather | Feeding; later scouting companion |
| **Hearth sheep** | Domestic animal; Valewood farms | Grazes in fenced fields and follows its owner home | Wool gathered by its owner; hide and meat only if killed | Already owned by villagers; can be bought later |

Shape every creature from Roblox primitives with a distinct silhouette visible from above. Keep hunting non-graphic.

Drop quantities are tuning proposals. Drops remain physical items where the creature fell.

## 4. Taming flow (Q3) — proposal

| Method | How it works | Strength | Limitation |
| --- | --- | --- | --- |
| **Feeding** | Place or offer suitable food from a character's inventory and step back | Simple and peaceful | Uses food; uneaten food can be picked up again |
| **Calming** | Approach slowly, avoid weapons, and complete a short, clearly shown interaction | Works when the player has little food | Fails if the player rushes or combat starts |
| **Rescuing** | Free a creature from a natural entanglement or drive away an attacker | Creates memorable encounters | Depends on available situations |
| **Tracking** | Follow tracks to observe feeding habits, then approach at the right place | Rewards Tracking and exploration | Takes longer |

**Recommended flow:** feeding is the default, with calming and rescue as alternatives.
1. **Observe:** inspect the creature from a distance to learn its food preference and whether it can be tamed.
2. **Approach:** move slowly or stay crouched. The creature shows **Calm**, **Wary**, or **Frightened**.
3. **Offer:** feed, calm, or help. Show progress with a simple bond indicator.
4. **Bond:** proposed **2 successful interactions** for gentle creatures and **3** for predators. Separate interactions by a cooldown of **1 minute**; later interactions can happen during travel.
5. **Choose:** invite the creature to travel with the party or leave it at a known safe place.
6. **Release:** the player can release a creature outside combat. Return any carried player goods first. Released wild creatures return to a suitable habitat; owned domestic animals remain subject to their ownership rules.

**Failure:** running toward the creature or starting combat ends the attempt with a warning. The creature retreats and can be approached again later. No punishment actions are needed.

**Bonding and training:**
- Bond grows through feeding, resting together, and successful shared actions, at most a small amount per day.
- Training unlocks simple commands, not a separate generic character level.
- Orders: **Follow**, **Hold**, **Guard**, **Retreat**, and, for suitable creatures, **Carry** or **Scout**.
- If a tamed creature is defeated, it recovers like a companion by default ([vision §5](../vision.md#5-decisions--owner-2026-12-28)). Propose that defeated creatures can also have lasting injuries, which medicine can heal, consistent with the owner's injury rule.
- Habitat updates, taming cooldowns, and creature feeding advance only during simulation time. They freeze when the player presses pause; switching to top-down view does not pause the game. Nothing advances while the player is offline ([vision §5](../vision.md#5-decisions--owner-2026-12-28)).
- Tamed creatures eat physical food. If food is short, they become tired and less willing to work, without graphic suffering or sudden disappearance.

## 5. Party, colony, and camera views (Q4) — proposal

**Recommendation: both, with different limits.**
- A travelling tamed creature uses **one additional creature slot**. Offer **1 creature slot** initially, separate from the Leadership limit for human companions, so the first creature does not force the player to dismiss a companion. Under owner decision 37, this is **one shared slot** for any travelling tamed creature or bought riding mount ([26](26-mounts-caravans-travel-logistics.md)), so buying a mount does not bypass the limit. Only fighting creatures add to encounter difficulty ([34 §7](34-stats-combat-formulas-balance.md)). If a tamed creature can later be ridden, it follows mounted combat under decision 16: mounted combat is included from the start and is built after on-foot party combat is solid ([vision §5](../vision.md#5-decisions--owner-2026-12-28)).
- Extra tamed creatures can live at a colony or, before founding one, at a friendly stable or camp that agrees to house them. The player need not found a colony to tame a creature.
- Colony creatures perform simple assigned work under existing schedules and physical material rules.

| View | Following behavior |
| --- | --- |
| **First-person** | Follows behind or beside the controlled character; stays out of the center of the camera |
| **Third-person** | Follows in the same formation, keeping a small distance |
| **Top-down** | Select the creature and give an order using existing planning controls. During pause, orders wait until resume. If unpaused with no plan, it follows its current stance |

Switching views preserves the creature's position. If a creature becomes stuck, use the existing companion recovery rules.

## 6. Paths, progression, and anti-farming (Q5) — proposal

Use the existing Path System unchanged ([01](01-unified-path-system.md)). Rare Elite Class Paths still have 5 Tiers and standard Elite Paths 3, and the dedicated Profession Path slot keeps its existing unlock rule.
- **Tracking:** following and identifying a creature's tracks awards Tracking practice.
- **Hunter:** successful bow, tracking, stealth, and beast-related actions contribute according to the existing Hunter rules. Path of the Lone Hunt and other existing Paths keep their own conditions.
- **Beast Dismantle:** dismantling a creature yields its recorded materials once.
- **Observation:** identifying a creature's behavior can award Observation once per creature or according to existing repetition rules.
- Approach tame creatures without adding a new progression track. Award existing Tracking or Observation practice only where the approved rules already cover the action. A new taming Profession Path requires owner approval.
- Apply the existing repetition throttle: the same action on the same target within **60 seconds** earns steps only the first **3** times ([01 §4.1](01-unified-path-system.md#41-steps)). Also award taming completion practice only **once per creature**. Releasing and retaming, feeding repeatedly, or moving items between inventories gives no additional completion reward.
- Limit habitat regrowth so repeated hunting in one place becomes less productive for a while.

## 7. Readability and controls (Q6) — proposal

- Show creature state with posture, a distinct icon, and a short sound: **Calm**, **Wary**, **Warning**, **Attacking**, or **Fleeing**. Do not rely only on color.
- Use the attack warnings in [20](20-party-tactical-combat.md) in all three views.
- **Phone:** tap a creature and choose **Approach**, **Offer food**, or **Leave**. Select food from a short list. Show the result before confirming if a choice consumes food.
- **Xbox:** select the creature, use the displayed interaction button to open a small action list, move with the D-pad, press **A** to confirm, and **B** to cancel.
- Avoid rapid button-mashing or precise timing tests for taming. Make any hold action available as a press-and-confirm alternative.

| Stage | Include |
| --- | --- |
| **First Valewood loop** | Fernback deer, Greyroot hounds, and one Mossbell or similar territorial creature; simple hunting and physical drops; habitat population limits; compact status cards for every creature |
| **First taming addition** | Tame Fernback deer or Burrtail through feeding; one shared travelling slot for a tamed creature or bought mount; fuller cards for tamed creatures; Follow, Hold, and Retreat |
| **Later** | Rescue and tracking taming methods, more commands, additional Valewood creatures, and domestic animals |
| **Colonies** | Creature housing, colony work, and storing several tamed creatures |
| **Further deferred** | Breeding and complex food chains across regions |

The first version gives the small party a readable choice: avoid wild creatures, hunt them for materials, or later befriend one. No opening quest requires hunting or taming.
