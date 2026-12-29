# 05 — Original System Lands Audit (Summary)

> **Decision 62 (owner, 2026-12-28):** Perception (stat ID `PERCEPTION`) is the 12th core stat. Where this document lists 11 stats or derives awareness or Observation checks from WIS, [vision §5](../vision.md#5-decisions--owner-2026-12-28) and the [first-loop spec §3.4](../design/first-loop-spec.md#34-character-stats-proficiencies-and-skills) now govern: the 12 stats are STR, DEX, CON, WIS, INT, END, CHA, VITALITY, AGILITY, REFLEX, WILLPOWER and PERCEPTION, and a person's Perception = K(PERCEPTION) + Observation − 1.

**Date:** 2026-12-28

**Scope:** System Lands (RBX) only.

This is a condensed summary of an audit of the original System Lands repository and its design documents. The game was formerly called **Wildwood**. The original audit ran no engine or device tests, so reported test results were not independently re-verified. Where the original material and the owner's decisions of 2026-12-28 differ, the owner's decisions win. See [01 — Unified Path System](01-unified-path-system.md) and [02 — Portability architecture](02-portability-architecture.md).

## 1. Canon snapshot

This is a brief summary. The fuller lore summary is in [outline §1](../outline.md#1-premise-and-lore), with history proposals in [32](32-lore-bible-history-timeline.md). Where they differ, owner decisions in [vision §5](../vision.md#5-decisions--owner-2026-12-28) come first.

### Game and world
- Three perspectives: **Direct Control**, **Party Command**, and **Settlement Management**. Progression adds options rather than replacing earlier play styles.
- The world is structured as World → Region → Local Cell → Tile. Cells are square, **32×32 tiles**. Valewood is the starter forest region.
- The interface and rules are known in-world as **the Great System**. The lost civilization is the **Lost Concord**; **Threshold Trials** test readiness and act as gates only where the current design already names a gate; they add no new Path or character locks. The failed historical event is the continent-scale Threshold Trial.
- The player starts as the **Lost Wanderer**, an amnesiac at the Awakening Clearing. The opening leads through rescuing **Gareth Ashwood** and the ruined village to tracks heading east toward **Asterisk**, a Guild Outpost under construction. Gareth's personal arc is **Home Again**. Founding a settlement is optional.
- **Combat (signed off 2026-12-28):** real-time with tactical pause, matching 3D overhead command that zooms into first- or third-person direct control. World positions carry into combat; there is no free repositioning at the start of a fight.

### Character and progression
- **11 stats**, in canonical order: STR, DEX, CON, WIS, INT, END, CHA, VITALITY, AGILITY, REFLEX, WILLPOWER. The source IDs for the last four are the full names. DEX, AGILITY, and REFLEX are separate and must not be merged.
- **Lost Wanderer creation:** all stats start at 5, plus 10 free points, 3 innate-trait rerolls, and exactly one guaranteed innate Magical Aptitude.
- **No generic character level.** **Essence is folded into Race Level** (signed off 2026-12-28). Race Levels stay tied to proficiency development. **Insight** is separate and advances only Class Paths, earned from Path Tier completions. The exact Race Level growth formula is still open.
- **Proficiencies** remain the underlying action-growth tracks.
  - Weapon: Swords, Daggers, Axes, Spears, Hammers, Bows, Staves/Wands, Shields/Block.
  - Utility and production: Tracking, Beast Dismantle, Loot, Leadership, Observation, Bushcraft, Carpentry, Construction, Leatherworking, Stoneworking, Herbalism, Cooking, Tailoring, Smithing.
  - Crossbows remain an open question.
- **Professions are folded into Profession Paths** (signed off 2026-12-28). Viable activities, most often combining several proficiencies, grant access to Profession Paths.
- **Proficiency ranks**, presentation only: **Novice → Apprentice → Journeyman → Expert**.
- Hidden aptitudes gate special classes, professions, and magical affinities. How Paths interact with aptitudes is still open.
- Health and Fatigue are separate; some skills also consume Mana. Hunger is in scope; thirst is not.

### Settlement and logistics
- Expeditions unlock after a temporary campsite becomes a permanent Outpost. Expedition setup selects the leader, participants, stay-behind roster, supplies, and destination.
- Carry capacity limits items; Leadership limits party size. Characters retain individual inventories.
- Materials are physical and must be hauled between inventories, storage, stations, construction sites, and world objects. The full technical invariants are in [02 §1.1](02-portability-architecture.md#11-inherited-system-lands-invariants).

## 2. Conflicts

### Resolved by the owner (2026-12-28)
| ID | Original conflict | Resolution |
| --- | --- | --- |
| C03 | **Gareth Ashwood:** the Design Bible made him the first permanent companion; the Source of Truth said he does not permanently join at the second village. | Gareth joins as a **temporary teammate in the tutorial** and does **not** permanently join until his **personal quest** is fulfilled. His Home Again arc remains, and settlement stays optional. See [vision §6](../vision.md#6-relationship-to-existing-canon). |
| C07 | **Combat:** real-time direct control with tactical pause versus the Design Bible's tactical turn-based combat. | **Real-time with tactical pause.** Positions carry into combat without free repositioning (see §3 and decision 5 in [vision](../vision.md)). |

### Remaining conflicts

The cross-document consistency audit ([44](44-cross-document-consistency-audit.md)) proposes the resolutions below. They remain **proposals**, not new owner decisions; see the [resolution log](44a-audit-resolutions.md).
| ID | Conflict | Proposed resolution |
| --- | --- | --- |
| C01 | Cell size: legacy workbook 20×20, older files 25×25, current 32×32. One Codex phrase can be misread as one cell per movement step. | Use 32×32-tile Local Cells with tile-by-tile movement ([11](11-region-world-streaming.md)). |
| C02 | Some documents list 10 core stats and omit Agility; the Design Bible and implementation have 11. | Keep all 11 stats, with DEX, AGILITY, and REFLEX separate ([01](01-unified-path-system.md)). |
| C04 | One document calls the roadblock open; later decisions and code implement a clearable fallen tree. | Every Fallen Tree is a clearable roadblock, with a way around consistent with soft gates ([38](38-valewood-first-loop-quest-content-catalog.md)). |
| C05 | Camera rotation: older directional rotation versus a stationary overhead camera. | Use stepped quarter turns that reproject the real 3D view, plus reset rotation ([06](06-camera-controls-ux.md)). |
| C06 | Time speeds above 5× are locked until Village tier; the prototype included a 10× test speed. | Offer Pause, 1×, 2×, and 5× in the first loop. Keep 10× for testing only. |
| C08 | An older summary says cross-cell roads are unsupported, while a later authored road network crosses cells. | Keep roads continuous across cells and regions, and check routes and visuals during implementation ([11](11-region-world-streaming.md)). |
| C09 | Split-party movement across cells: older documents limit it; later prototypes support per-character crossing and multi-hop routes. | Allow individual party members to cross cells and follow multi-hop routes in the first loop. Inventories stay separate and discovery is shared ([17 §4](17-exploration-ruins-dungeons-discoveries.md)). Defer larger independent expeditions. |
| C10 | Ford topology: 24-tile slab default versus the recommended "Natural Gravel Run" candidate. | Keep the 24-tile slab default. Change it only after approval, with save relocation if any saved world uses it. |
| C11 | Art palette: fully neutral recolorable tiles versus restrained color modulation. | Use continuous ground with restrained color variation (§5 and [08 §3](08-valewood-art-direction.md)), keeping the readability values and the accessibility cues in [43](43-accessibility-and-controls.md). |
| C12 | Newer road and transition art experiments were never integrated into gameplay. | Integrate an experiment only after a separate review against traversal, readability, and phone and Xbox performance. |
| C13 | Older statements say Leadership is the only proficiency or that stats, hunger, and proficiencies have no gameplay effect. | Stats, hunger, and proficiencies affect gameplay; Leadership limits party size ([01](01-unified-path-system.md), [18](18-light-survival-camping-wounds.md)). Hunger is in scope and thirst is not. |
| C14 | Automated or static tests versus real-device proof. | Use automated checks for preliminary verification and require real phone and Xbox tests before accepting the first loop ([42 §4](42-technical-prototypes-performance-budget.md)). |
| C15 | Older onboarding documents disagree with later documents about source precedence. | Owner decisions first, then signed-off canon and current design documents, following the order in [44 §1](44-cross-document-consistency-audit.md). |

## 3. Runtime registry prototype baselines

**All values in this section are prototype balance from the original implementation, not final canon.** Treat them as tunable defaults.

### Proficiencies and Leadership
- Only three proficiencies were registered: **Leadership** (grant-only; appointment grants access, not progression), **Bushcraft**, and **Construction** (both learned by use). Maximum level was **10**.
- Each successful authoritative work event gives **+1** practice, regardless of output count. Cancelled or failed work gives none. Hauling gives no construction practice.
- Primitive harvesting awards no Axe or Pickaxe proficiency until real tool use exists. Award practice from declared actions, not from output item names.
- **Leadership party cap:** no Leadership means leader only; levels 1–2 allow 3; 3–4 allow 4; 5–7 allow 5; 8+ allow 6. Leadership awards: +1 on launch, +1 per first new cell, +2 on a completed trip.

### Items, recipes, nodes, and construction
| Item | Weight | Notes |
| --- | --- | --- |
| Berries | 0.05 | Food Value 10 |
| Fiber | 0.10 | |
| Wood | 1.00 | |
| Stone | 1.50 | |
| Sharpened stone | 1.00 | |
| Lashings | 0.20 | |
| Stone knife | 0.50 | |
| Wooden stake | 0.80 | |

- **Recipes:** sharpened stone (1 stone, on the ground); lashings (2 fiber, on the ground); stone knife (sharpened stone + lashings + wood, on the ground); wooden stake (2 wood + 1 fiber, workstation only). Where an output weighs less than its inputs, the difference is proposed to count as consumed-material waste ([35 §7](35-items-crafting-recipe-catalog.md)); weights stay unchanged.
- **Nodes:** Berry Bush and Fiber Plant hold 8 each; Tree and Stone Deposit hold 6 each; Fallen Tree holds 4 wood and blocks 3 road tiles. All practice Bushcraft.
- **Construction:** Primitive Shelter (4 wood, 2 fiber); Permanent Outpost (6 wood, 4 stone, 4 fiber).
- **Work priorities:** tiers 1–4, with a fixed default category order and no hidden dynamic bonuses.

### Hunger, time, and movement
- **Hunger:** satiety 0–100; 100 Food Value per day; 1,200 simulation seconds per day. Hungry below 50, starving below 15, auto-eat below 60. No thirst.
- **Time:** the prototype offered Pause, 1×, 2×, 5×, and 10×. Canon locks speeds above 5× until Village tier.
- **Terrain:** OPEN_GROUND, BLOCKED_OBSTACLE, ROAD_OPEN, WATER_BLOCKED, FORD_OPEN. Road cost 1.0; off-road and ford cost 1.35. A* allows diagonals but no corner cutting.

## 4. Streaming and camera lessons

- Prebuild and reuse the 9 cell views of the 3×3 neighborhood. Do not create or free them during an ordinary crossing.
- The camera must **not move or recenter** when the active cell changes.
- Split static terrain from dynamic overlay layers.
- A cell holding party characters stays drawn.
- The active cell follows the expedition leader.
- Preview cells show **terrain only**: visible does not mean simulated.
- A tap resolves against the **cell under the finger**, not the active cell.
- Camera panning is bounded to the active neighborhood and must not reveal undiscovered cells.
- The original withdrew camera rotation because swapping sprite variants without turning the world misled players. In 3D, rotation is real, so this is a caution rather than a ban: if rotation is offered, it must actually reproject the view.
- **Scale reference:** the original phone view showed about 14–18 tiles across by default, 8–10 zoomed in, and 24–28 zoomed out. An actor occupies 1 tile, with a touch region of about 1.3–1.6 tiles. The original audit gives no Roblox stud size.
- **Other pitfalls:** tasks must approach a reachable tile beside a blocked object, not the blocked object's own tile. Character-versus-object occlusion needs attention. Headless tests once passed while the live scene showed no sprites. Device checks on a test Android phone caught visual problems that automated tests missed.

## 5. Valewood art readability rules

- **Readability priority order:** characters > interaction affordances > resource nodes, structures, and roadblocks > traversability and routes > terrain boundaries > decoration.
- **Interaction-first dressing:** no decorative look-alikes of harvestable or blocking objects. A fallen tree always means a clearable roadblock. Presentation-only vegetation does not block movement or change path cost.
- **Four distinct traversability reads:** road (with verge), bridge, ford (wet), and blocked water. A ford gets no road movement bonus.
- **Palette and value limits:** luminance 5th percentile ≥ 0.09, 95th percentile ≤ 0.78, median saturation 0.45–0.58.
- **Ground:** a continuous material field, not illustrated diamonds or visible tile patterns. Broad transition bands were rejected on device because they caused double outlines, and independent per-tile random variation caused checkerboarding.
- **Fords:** the 24-tile slab is the default. The "Natural Gravel Run" candidate is recommended but not approved.
- **Environmental continuity:** placement follows the terrain at the contact point. Canopies may overhang; anchors may not. Appearance follows world state (stump, root scar, excavation).
- **Known debt:** some art was authored for 3× zoom while maximum zoom needed 4×, and procedural objects such as fords and fallen trees were invisible to missing-asset audits.
- These measurements come from 2D art. Translate them into 3D guidance rather than copying pixel values.

## 6. Legacy Wildwood workbook policy

The legacy Wildwood workbook is historical and **is not canon**. The owner approved using its **traits, aptitudes, items, and profession roster as proposal seeds only** (2026-12-28). Anything derived from it needs its own approval before becoming canon.

**Warning: do not adopt the legacy workbook's silver prices or silver currency, its level-gated classes, or its level 20 cap.** Do not invent currencies or base prices from this obsolete workbook. Classes and professions are not unlocked by a generic character level, and System Lands has no generic character level.

- Candidate seeds: 24 traits, 8 aptitudes, 55 items, and 12 professions (Forager, Woodcutter, Miner, Hunter, Fisher, Cook, Carpenter, Smith, Tanner, Healer, Scholar, Trader). Any adopted profession would be implemented as a **Profession Path**.
- The workbook also lists 10 classes, including Hunter. **Warden** is new RBX content and was not in the original material.
- Other superseded workbook content includes 20×20 cells, a 5×5 Valewood, 4 starting companions, a shared inventory, thirst/water, 3× speed, and the legacy rank ladder (Apprentice I–IV → Adept).

## Addendum — later owner decisions

**Addendum note.** The summary above records the original material. Later owner decisions in [vision §5](../vision.md#5-decisions--owner-2026-12-28) add to it:

- **Decision 32:** the player gets Leadership 1 once, when Gareth temporarily joins or at the first permanent recruit, whichever comes first. An Outpost appointment remains another source. The §3 Leadership caps stay prototype baselines.
- **Decision 38:** three new proficiencies are added to the §1 list: **Inscription** (rune carving), **Mining** (split from Stoneworking) and **Fishing** (split from Bushcraft).
- **Decision 34:** the currency is tallies, alongside barter. This is a new currency and does not adopt the legacy workbook's silver currency or prices (§6).
