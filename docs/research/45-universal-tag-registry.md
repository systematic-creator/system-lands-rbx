# 45 — Universal tag registry

**Scope:** System Lands (RBX) only.
**Status:** Owner decision 43 ([vision §5](../vision.md#5-decisions--owner-2026-12-28)) establishes a universal tag system. Decisions 49–55 approve the Element family, the four first-loop element interactions, mana-dense wood in the first loop and the Unknown marker for undiscovered tags. The other particular families, tags, rules and numbers here are proposals. Those used by the [first-loop spec](../design/first-loop-spec.md) were adopted when the owner signed that spec off on 2026-12-29. Owner decisions, the [v1 Path canon](01-unified-path-system.md) and the invariants in [02](02-portability-architecture.md) take precedence.

**Revision.** This version applies the tag and element research in [46](46-tag-systems-in-games.md), [47](47-tag-mechanics-in-litrpg.md), [48](48-tag-coverage-and-usage-patterns.md), [49](49-tag-system-technical-design-roblox.md), [50](50-elemental-taxonomy.md). Where those reports differ, it follows the resolutions in [49 §9](49-tag-system-technical-design-roblox.md).

## 1. What a tag is

A tag is a yes-or-no label that several kinds of content share, so that one rule can refer to "any wood" or "any arcane skill" without listing each one.

- A tag is **not** a number. Weight, damage, durability, supply tier, Path grade and Loyalty stay typed fields.
- A tag is **not** a unique identity. "Exactly this item" refers to the item ID.
- A tag is **not** hidden state. Ownership, stolen goods, recruitment state and factions stay in their own fields, and a filter must never expose a fact the player has not learned (D19, D21).
- Tags **never** describe morality, ancestry or bloodline power (D29), or the nature of the Great System. `civic.outlaw` marks an openly known legal standing attached to a role, not moral worth. `origin.concord` marks objects and places left by the Concord, not people. Light and Darkness elements carry no moral meaning (47 §5–§6).

### 1.1 Entity types

| Entity type | Covers | Required families |
| --- | --- | --- |
| Path | General, Class and Profession Paths | Role |
| Ability | Skills, proficiencies, Runes, Rituals, titles, perks | Role (perks may inherit their source's tags) |
| Item | Materials, components, gear, food, quest items | Use, Rarity |
| Recipe | Crafting and building recipes | Role |
| Creature | Species and variants | Creature kind, Ecology, Rarity; at least one `spawn_biomes` entry |
| Character | Player and NPCs | Creature kind, Age; NPCs add their job's tags |
| Group | Factions, houses, clans | Role |
| World object | Nodes, pre-generated trees and rocks, devices, markers, caches | Origin, Feature |
| Structure | Built structures, stations and fixtures | Origin, Use |
| Place | Biomes, regions, cells, habitats, locations and sites | Biome for cells; Climate and Danger for regions; Place for locations |
| Quest | Quests, templates, world events | Errand |
| Status | Combat statuses, needs, wounds, injuries, temporary surface effects | Condition |

Every definition of these types carries at least one tag. Records with no gameplay interaction, such as decorative scenery, achievement badges, settings and stats, are exempt, because a tag on them would be decorative. Biomes are themselves defined by tags plus spawn weights.

## 2. Where tags live

| Source | Example | Saved? |
| --- | --- | --- |
| **Type**, authored on the definition | An oak is `origin.nature`, `feat.tree`, `mat.wood` | No |
| **Type**, derived from a typed field | `dmg.cut` from the weapon's damage type | No |
| **Inherited** from another definition, one step only | A recipe takes its output's Use and Material tags; an NPC takes its job's tags; a perk may take its source's | No |
| **Instance, generated** from the world seed | A tree's starting age and `trait.mana_dense` | Only if it later differs from what the seed gives |
| **Instance, derived** from saved state | `age.elder` from age; `elem.water` from affinity; `biome.forest` from the current cell; `errand.threat` from a theft cause | No, the state is already saved |
| **Instance, acquired** | `trait.mana_dense` on harvested wood | Yes, on that record |

**Resolution order** (49 §1):
1. The definition's authored type tags and the tags derived from its typed fields.
2. Explicitly inherited tags.
3. Generated and acquired instance tags. Later, an explicit removal rule may drop an instance tag here.
4. Derived instance tags: current age, affinity, the actual biome of the current cell, event cause and active statuses.
5. Implicit defaults such as `rarity.common`, only where that family is still empty.

The result is deduplicated. When the field behind a derived tag changes, the new derived tag replaces the old one. No source removes a type tag.

- **One step of inheritance.** The source contributes only its own authored and type-derived tags, never tags it inherited from elsewhere. Chains longer than one step and cycles fail validation. Review tools show the resolved list.
- **Spawn biomes and actual biome.** Creature and world-object definitions list the biomes they can spawn in under a separate `spawn_biomes` field, using IDs from the same Biome family. Generation reads that list; hand-placed authored objects may stand elsewhere. A placed creature or object's only `biome.*` tag is the biome of the cell it is in now. Cells, regions and places keep their own Biome tags. Items in an inventory take no biome from their holder.
- **Temporary tags.** Conditions from statuses, wounds and area effects are derived from those records and disappear with them. An area effect is stored once on its cell or area. Temporary tags are never written to `tg`.
- **Single source of truth.** Where a typed field already holds the fact, the tag is derived from it and cannot be authored separately. This covers damage type, danger, creature kind, affinity and human age. If the older `kind` field in [35 §8](35-items-crafting-recipe-catalog.md) and Use tags overlap, the first Use tag fills `kind`.
- **Implicit defaults.** A definition that leaves Rarity out is `rarity.common`.
- **Harvesting.** Only traits marked transferable in the registry pass from a node to what it yields. In the first loop that is `trait.mana_dense`. Tree age does not pass on.
- **Crafting.** Input instance tags do not pass to the output unless the recipe says so.
- **Stacking.** Two stacks merge only if their instance tags match, along with the existing conditions.

## 3. Registry

Family count: 22. Tag count: 188, of which 149 are used in the first loop and 39 are reserved for later content (49 §9, 50 §5, plus the three surface conditions added for D52). A reserved tag is defined now so later work reuses it. First-loop content may not reference one except in an example.

| Family | Prefix | Tags | Of which later | Storage |
| --- | --- | --- | --- | --- |
| Discipline | `disc.` | 3 | 0 | Type |
| Role | `role.` | 10 | 0 | Type |
| Form | `form.` | 17 | 0 | Type |
| Element | `elem.` | 19 | 15 | Type |
| Damage | `dmg.` | 5 | 0 | Type |
| Material | `mat.` | 16 | 6 | Type |
| Use | `use.` | 25 | 0 | Type |
| Origin | `origin.` | 3 | 0 | Type |
| Feature | `feat.` | 8 | 0 | Type |
| Age | `age.` | 6 | 0 | Instance |
| Biome | `biome.` | 13 | 6 | Type on places; derived on placed things |
| Climate | `climate.` | 4 | 3 | Type |
| Place | `place.` | 9 | 0 | Type |
| Danger | `danger.` | 4 | 2 | Type |
| Rarity | `rarity.` | 3 | 0 | Type |
| Trait | `trait.` | 3 | 2 | Instance |
| Creature kind | `kind.` | 3 | 1 | Type |
| Ecology | `eco.` | 5 | 1 | Type |
| Bond | `bond.` | 4 | 1 | Type |
| Civic | `civic.` | 5 | 0 | Type |
| Errand | `errand.` | 9 | 0 | Type |
| Condition | `cond.` | 14 | 2 | Type |
| **Total** | 22 families | 188 | 39 | |

ID format is `<family>.<name>`: one dot, lowercase ASCII letters, digits and single underscores, at most 32 characters. The name starts with a letter and does not end in an underscore. Family prefixes never overlap content ID prefixes such as `item.`, `site.`, `habitat.` or `status.`. The four innate social traits in the spec therefore use `persona.*`; they are personality choices with their own effects, not tags.

**Visibility and descriptions.** Every tag has a `visibility` of `public`, `discoverable` or `internal` (49 §9). A family without its own Visibility line defaults to `public`. A `discoverable` tag also names the existing knowledge rule that reveals it. `internal` tags serve rules only and are never shown or filterable; no current tag needs that. A single entity can be stricter than the family default: on NPCs, Discipline, Role, Form, Civic, Element and human Age tags appear only as far as the player's familiarity with that person allows (D19). Every public and discoverable tag has a short player description, given in the tables below, that matches what the rule does. This text is a draft for the localization strings.

### 3.1 Discipline

- **Purpose:** Where a practice draws its strength: trained body and arms (martial), care of living things, bonds and mending (spiritual), or shaped magic and Runes (arcane). Spiritual describes a kind of practice. It implies no deity and says nothing about what the Great System is.
- **ID format:** `disc.<name>`, for example `disc.martial`.
- **Carried by:** Paths, skills, proficiencies, Runes, Rituals, titles, perks, recipes, items, creatures, NPCs, world objects.
- **Storage:** Type. **How many:** 0 or more. Plain everyday work such as ordinary trading carries none.
- **Consumed by:** Path prerequisites and later Class scoring; synergies; filters on Paths, skills and recipes.

| Tag | Player description | Used by |
| --- | --- | --- |
| `disc.martial` | Power from trained bodies and weapons | Filter for arms training; later martial synergies |
| `disc.spiritual` | Care for living things, bonds and mending | Mending and calming filter; later prerequisites for Paths of care and living bonds |
| `disc.arcane` | Shaped magic, Runes and Rituals | Magical-act filter and later arcane prerequisites |

### 3.2 Role

- **Purpose:** What an activity is for.
- **ID format:** `role.<name>`, for example `role.combat`.
- **Carried by:** Paths, skills, proficiencies, Runes, Rituals, titles, perks, recipes, NPCs, groups, quests.
- **Storage:** Type (an NPC's comes from their job). **How many:** 1 or more on each Path and skill. A Path has exactly one of `combat` and `noncombat`; the rest add detail.
- **Consumed by:** NPC stat spreads; understudy choice; Class scoring; filters.

| Tag | Player description | Used by |
| --- | --- | --- |
| `role.combat` | Used for fighting | Fighter stat spread; Paths and quest filters |
| `role.noncombat` | Used outside fighting | Paths and skill filter |
| `role.production` | Making goods and structures | Picks producer-type Paths for generated workers; recipe filter |
| `role.management` | Leading and organizing | Organizer filter and understudy matching |
| `role.gathering` | Collecting resources | Decides which harvested goods feed gathering perks; Paths filter |
| `role.social` | Dealing with people | Quest and Paths filter |
| `role.support` | Helping allies | Companion AI finds helpful skills; filter |
| `role.exploration` | Finding and studying things | Observe and discover filter; understudy matching |
| `role.stealth` | Staying unseen | Hunter Class scoring |
| `role.defense` | Protecting against harm | Warden Class scoring; companion AI finds protective skills |

### 3.3 Form

- **Purpose:** The particular technique or style. It carries the narrow tags R01 uses for Class scoring and merges.
- **ID format:** `form.<name>`, for example `form.bow`.
- **Carried by:** Paths, skills, proficiencies, Runes, Rituals, titles, perks, recipes, NPCs.
- **Storage:** Type. **How many:** 0 or more
- **Consumed by:** Class scoring; R01 §8.3 merge recipes; perk targets; AI choice of action.

| Tag | Player description | Used by |
| --- | --- | --- |
| `form.bow` | Use of bows | Hunter Class scoring |
| `form.melee` | Close-range fighting | Close Guard counts melee hits |
| `form.ranged` | Acts from a distance | Keep distance stance prefers these actions |
| `form.hunt` | Hunting beasts | Hunter Class scoring |
| `form.track` | Following tracks | Hunter Class scoring |
| `form.observe` | Studying what is around you | Observe actions; Trailwise steps |
| `form.trap` | Setting and handling traps | Placed-trap handling |
| `form.control` | Stops or moves an opponent | AI does not repeat control on a target already stopped |
| `form.ward` | Protective magic | Overlap check for protective magic; Earth wards reduce Fire damage (D52) |
| `form.party` | Working with companions | Warden Class scoring |
| `form.solo` | Acting alone | Lone bonuses; Paths filter |
| `form.build` | Construction work | Warden Class scoring; building-speed bonuses |
| `form.farm` | Farm work | Fieldkeeper steps |
| `form.trade` | Buying and selling | Trader stat spread and steps; People filter |
| `form.treat` | Treating injuries | Treatment perks such as Steady Hands |
| `form.inscribe` | Carving Runes | Inscription practice; later Runewright prerequisites |
| `form.rite` | Performing Rituals | Ritual prerequisites and filter |

### 3.4 Element

- **Purpose:** The kind of magic something uses or holds. Elements have plain names (D48). The list, tiers and components come from [50 — Elemental taxonomy](50-elemental-taxonomy.md) §2 and §5 and are **owner-approved** (D49): 5 base, 8 advanced and 6 rare elements. Only Fire, Water, Earth and Air are in the first loop (D50).
- **ID format:** `elem.<name>`, for example `elem.fire`.
- **Carried by:** Skills, Runes, Rituals, Paths, items, creatures, NPCs and characters, world objects, locations, status effects and temporary surface effects.
- **Storage:** Type. On a character, derived from the saved `affinity`. **How many:** 0 or 1. Later, a character may show up to 3: its one innate element, one specialization and one learned element, each derived from its own saved field and labelled as such. Untagged means no element.
- **Visibility:** `discoverable`. The player's own element appears when their aptitude is revealed; an NPC's appears through familiarity or after seeing it used; a creature's or object's appears through Observation. An element on a skill, Rune or item the player already knows is shown with it.
- **Consumed by:** Aptitude and casting permission (D51); mapping to damage type; element filters; the four first-loop interactions (D52); later strengths, resistances and surface reactions.
- **Tiers and components:** each row also stores `element_tier` and, for composite advanced elements, `components`. Components feed the interaction chart, most of which is deferred. They add no tags, and a query for `elem.water` does not match `elem.ice`.

| Tag | Tier | Components | Player description | Used by |
| --- | --- | --- | --- | --- |
| `elem.fire` | Base | — | Warmth, flame, and burning | Gates Fire magic such as Warmth Flick; harms as Heat; makes Steam from Wet (D52) |
| `elem.water` | Base | — | Flowing water, wetting, and soothing | Gates Water magic such as Dawn Thread; harms as Flow; wets tiles; puts out Burning (D52) |
| `elem.earth` | Base | — | Soil and stone used for barriers and binding | Gates Earth magic such as Root Shield; harmful effects deal Flow; active Earth protection reduces Fire damage to the protected target (D52) |
| `elem.air` | Base | — | Wind, breaths of air, and clearing effects | Gates Air magic such as Side Gust; harms as Flow; clears steam (D52) |
| `elem.kinetic` *(later)* | Base | — | Direct force and movement | Later: gates Kinetic magic and its interaction rules (50) |
| `elem.ice` *(later)* | Advanced | Water, Air | Cold that freezes water and slows targets | Later: gates Ice magic and its interaction rules (50) |
| `elem.lightning` *(later)* | Advanced | Fire, Air | Quick electrical bursts that travel through water | Later: gates Lightning magic and its interaction rules (50) |
| `elem.steam` *(later)* | Advanced | Fire, Water | Hot vapor that obscures a small area | Later: gates Steam magic and its interaction rules (50). First-loop steam clouds use `cond.steam` instead |
| `elem.nature` *(later)* | Advanced | Earth, Water | Growth and control of living plants | Later: gates Nature magic and its interaction rules (50) |
| `elem.metal` *(later)* | Advanced | Earth, Fire | Shaping and reinforcing metal | Later: gates Metal magic and its interaction rules (50) |
| `elem.sound` *(later)* | Advanced | Kinetic, Air | Vibrations that signal, distract, or interrupt | Later: gates Sound magic and its interaction rules (50) |
| `elem.light` *(later)* | Advanced | — | Illumination and revealing magical traces | Later: gates Light magic and its interaction rules (50) |
| `elem.darkness` *(later)* | Advanced | — | Shadow and concealment | Later: gates Darkness magic and its interaction rules (50) |
| `elem.mind` *(later)* | Rare | — | Sensing nearby emotions and sending simple willing messages | Later: gates Mind magic and its interaction rules (50) |
| `elem.space` *(later)* | Rare | — | Bending short distances within sight | Later: gates Space magic and its interaction rules (50) |
| `elem.time` *(later)* | Rare | — | Briefly slowing or hastening one local action | Later: gates Time magic and its interaction rules (50) |
| `elem.life` *(later)* | Rare | — | Mending ordinary injuries and restoring plants | Later: gates Life magic and its interaction rules (50) |
| `elem.death` *(later)* | Rare | — | Ending lingering magical effects and weakening a target's defenses | Later: gates Death magic and its interaction rules (50) |
| `elem.gravity` *(later)* | Rare | — | Increasing or reducing weight in a small area | Later: gates Gravity magic and its interaction rules (50) |

### 3.5 Damage

- **Purpose:** The damage types of R34.
- **ID format:** `dmg.<name>`, for example `dmg.cut`.
- **Carried by:** Weapons, skills, creature attacks.
- **Storage:** Type, derived from the attack's damage field. **How many:** Exactly 1 per damaging attack
- **Consumed by:** Armor percentage; inventory and creature filters.

| Tag | Player description | Used by |
| --- | --- | --- |
| `dmg.cut` | Slicing damage. Armor applies fully | 100% Armor; can carry the Cut status |
| `dmg.pierce` | Stabbing damage. 90% of Armor applies | 90% Armor |
| `dmg.blunt` | Crushing damage. 80% of Armor applies | 80% Armor |
| `dmg.heat` | Fire damage. Armor and Ward apply at 75% | 75% Armor plus Ward |
| `dmg.flow` | Other magical damage. Armor and Ward apply at 75% | 75% Armor plus Ward |

### 3.6 Material

- **Purpose:** What something is made of. These are the substitution groups.
- **ID format:** `mat.<name>`, for example `mat.wood`.
- **Carried by:** Items, world objects, structures.
- **Storage:** Type. **How many:** Usually 1–2. Required on materials.
- **Consumed by:** Recipe inputs; repair; creature diets; prices.

| Tag | Player description | Used by |
| --- | --- | --- |
| `mat.wood` | Made of wood | Any-wood inputs, repair, Ritual fuel and campfires |
| `mat.stone` | Made of stone | Stone inputs and Inscription |
| `mat.fiber` | Plant fiber | Fiber inputs and clothing repair |
| `mat.cord` | Cord for binding | Binding inputs |
| `mat.herb` | Useful herb | Poultice inputs; herbalists' buying |
| `mat.hide` | Untreated animal hide | Hide inputs; bedroll repair |
| `mat.leather` | Tanned leather | Leather inputs |
| `mat.produce` | Fruit and other crops | Deer diet and berry inputs |
| `mat.meat` | Animal meat | Hound diet; roast inputs |
| `mat.catch` | Fish and other catch | Fish and other landed catch; roast inputs |
| `mat.grain` *(later)* | Grain | Later food inputs and trade |
| `mat.ore` *(later)* | Unsmelted ore | Later smelting |
| `mat.metal` *(later)* | Worked metal | Later forged inputs and repair |
| `mat.clay` *(later)* | Clay | Later kiln inputs |
| `mat.cloth` *(later)* | Woven cloth | Later tailoring and repair |
| `mat.crystal` *(later)* | Crystal | Later resonant inputs |

### 3.7 Use

- **Purpose:** What an item or fixture is for.
- **ID format:** `use.<name>`, for example `use.raw`.
- **Carried by:** Items, structures, fixtures (recipes inherit their output's tags).
- **Tools:** anything with `use.cutter`, `use.chopper`, `use.miner`, `use.rod` or `use.hammer` also carries `use.tool`. `use.meal` marks prepared meals; diets that exclude meals say so with `none`.
- **Storage:** Type. **How many:** 1 or more on every item
- **Consumed by:** Inventory filters; wipe pack; prices; merchants; Rune targets; tool matching; auto-eat.

| Tag | Player description | Used by |
| --- | --- | --- |
| `use.raw` | Unworked material for crafting | Unworked material; left in the wipe pack |
| `use.part` | Worked crafting component | Worked component; left in the wipe pack |
| `use.goods` | Trade goods for selling | Sold only; left in the wipe pack |
| `use.food` | Can be eaten | Kept after a wipe; winter price |
| `use.meal` | A prepared meal that leaves you Well Fed | Gives Well Fed; counts for Trail Cook |
| `use.medicine` | Treats or prevents harm | Herbalists buy it; kept after a wipe |
| `use.weapon` | Held for fighting | Weapon filter |
| `use.ammo` | Ammunition for a ranged weapon | Arrow recovery; stack of 50 |
| `use.armor` | Worn protection | Target for the Keeping Rune |
| `use.shield` | Held for blocking | Target for the Keeping Rune; 70% block |
| `use.clothing` | Outer-layer clothing | Outer-layer filter |
| `use.relic` | Needed for a quest. Cannot be sold or dropped | Quest item: cannot be sold, dropped or crafted with |
| `use.kit` | Reusable camp gear | Reusable camp gear filter |
| `use.bench` | Station for workbench recipes | Any station with it serves Bench recipes |
| `use.fire` | Station for cooking and fire recipes | Any station with it serves Fire recipes |
| `use.light` | Lights the area nearby | Removes the night or fog detection penalty nearby |
| `use.text` | Holds writing or Rune knowledge | Carries Rune knowledge |
| `use.storage` | Holds stored goods | Holds stored goods |
| `use.shelter` | Makes a camp sheltered | Counts as sheltered camp |
| `use.tool` | A tool for work | Target for the Reading Rune |
| `use.cutter` | Cuts fiber faster | Speeds fiber cutting |
| `use.chopper` | Cuts wood faster | Speeds wood cutting |
| `use.miner` | Gathers stone faster | Speeds stone gathering |
| `use.rod` | Needed for fishing | Required to fish |
| `use.hammer` | Builds and repairs faster | Speeds building and repair |

### 3.8 Origin

- **Purpose:** Whether a thing grew naturally, was made by present-day hands, or remains from the Concord.
- **ID format:** `origin.<name>`, for example `origin.nature`.
- **Carried by:** World objects, structures, items, creatures, locations.
- **Storage:** Type. **How many:** Exactly 1 on world objects and structures; optional elsewhere
- **Consumed by:** Foraging; property checks; magical traces.

| Tag | Player description | Used by |
| --- | --- | --- |
| `origin.nature` | Grown or found in nature | Forage role gathers only from these |
| `origin.built` | Made by people | Repair and property handling |
| `origin.concord` | Left by the Lost Concord | Reading Rune shows traces on these |

### 3.9 Feature

- **Purpose:** The physical form of a world object.
- **ID format:** `feat.<name>`, for example `feat.tree`.
- **Carried by:** World objects.
- **Storage:** Type. **How many:** Exactly 1
- **Consumed by:** Regrowth; Bushcraft steps; spacing in generation.

| Tag | Player description | Used by |
| --- | --- | --- |
| `feat.tree` | A standing tree | Regrows after 7 days; wood steps |
| `feat.plant` | A plant that regrows daily | Regains 2 charges a day; plant steps |
| `feat.rock` | A source of stone | Stone handling; no regrowth unless its definition gives some |
| `feat.shoal` | A place to fish | Fishing handling |
| `feat.blockade` | Blocks the way until cleared | Clearable roadblock handling; does not regrow |
| `feat.device` | A mechanism or marked object to inspect | Inspectable mechanism or marked object |
| `feat.marker` | A landmark for finding your way | Orientation object |
| `feat.cache` | A container of stored goods | First opening earns Loot practice |

### 3.10 Age

- **Purpose:** Stage of life of one instance. Trees use the three stages the owner named. People use their own three stages from the life clock, because the rules that read them differ.
- **ID format:** `age.<name>`, for example `age.young`.
- **Carried by:** Trees (later other objects); characters.
- **Storage:** Instance. **How many:** Exactly 1 of the applicable three
- **Consumed by:** Placement and harvesting for trees; recruitment, combat and succession rules for people.

| Tag | Player description | Used by |
| --- | --- | --- |
| `age.young` | A tree in its usual growing years | Trees in their growing years, the usual stage in ordinary woods. Standard harvest |
| `age.old` | A long-established tree. Slower to fell, gives more wood | Long-established trees, commoner near groves. Slow to fell, richer harvest |
| `age.ancient` | A very old tree. Can be studied, not felled | Remnant trees of Ancient Forest. Observed rather than felled |
| `age.child` | Under 18. Cannot fight or be recruited | People under 18. Cannot fight, be recruited or be targeted |
| `age.adult` | Aged 18 to 49 | People aged 18–49. May work and be recruited |
| `age.elder` | Aged 50 or over | People 50 and over. Same rights as adults; drives late-life notices |

### 3.11 Biome

- **Purpose:** Local landscape, following R31.
- **ID format:** `biome.<name>`, for example `biome.forest`.
- **Carried by:** Cells, locations, regions, habitats, creatures, world objects.
- **Storage:** Type on cells, locations, regions and habitats. Creature and world-object definitions use these IDs only in `spawn_biomes`; a placed one derives its tag from its current cell. **How many:** 1 per cell and per placed creature or object; 1 or more on regions and habitats
- **Consumed by:** Generation and spawning; map filters.

| Tag | Player description | Used by |
| --- | --- | --- |
| `biome.forest` | Woodland | Trees and deer |
| `biome.ancient_forest` | Very old woodland with a stronger trace of mana | Ancient trees; higher mana-dense chance |
| `biome.meadow` | Open grassland | Berries and herbs |
| `biome.coast` | Shoreline | Shore stones |
| `biome.riverbank` | Land beside a river | Fishing spots and fiber |
| `biome.gully` | Rocky ravine | Stone and hounds |
| `biome.farmland` | Worked fields | Domestic animals; no wild nodes |
| `biome.hills` *(later)* | Rolling hills | Later Hollenreach placement |
| `biome.wetland` *(later)* | Marshes and fens | Later Weylmere placement |
| `biome.upland` *(later)* | High ground | Later high plateau and mountain placement |
| `biome.badlands` *(later)* | Barren, broken land | Later Orvane placement |
| `biome.tundra` *(later)* | Cold, open land | Later Kestrow placement |
| `biome.volcanic` *(later)* | Volcanic ground | Later volcanic pockets |

### 3.12 Climate

- **Purpose:** A region's weather profile in R31.
- **ID format:** `climate.<name>`, for example `climate.temperate`.
- **Carried by:** Regions.
- **Storage:** Type. **How many:** Exactly 1
- **Consumed by:** Picks the weather table.

| Tag | Player description | Used by |
| --- | --- | --- |
| `climate.temperate` | Mild seasons | Temperate weather table |
| `climate.marsh` *(later)* | Damp marsh weather | Fen weather table |
| `climate.cold` *(later)* | Cold weather | Cold weather table |
| `climate.dry` *(later)* | Dry weather | Dry weather table |

### 3.13 Place

- **Purpose:** The kind of site a location is.
- **ID format:** `place.<name>`, for example `place.settlement`.
- **Carried by:** Locations, regions.
- **Storage:** Type. **How many:** 1–2 per location
- **Consumed by:** Event placement; building limits; map filter.

| Tag | Player description | Used by |
| --- | --- | --- |
| `place.settlement` | A lived-in settlement | Settlement rules; no stranded-traveller event |
| `place.campsite` | A place to camp | Camp and wake-up filter |
| `place.holdings` | Someone's land. No building | Held land: no player building |
| `place.wilds` | Open, unclaimed land | Open land: events and building allowed |
| `place.ruin` | Remains of an old site | Discovery and lore placement |
| `place.vault` | An enclosed interior | Rules for an enclosed interior |
| `place.lookout` | A high point that reveals nearby land | Reveals nearby cells |
| `place.roadside` | Beside a road | Roadside events |
| `place.anomaly` | A disturbed place that a Ritual can calm | Target for calming Rituals |

### 3.14 Danger

- **Purpose:** Threat level of an area.
- **ID format:** `danger.<name>`, for example `danger.low`.
- **Carried by:** Regions, locations, cells.
- **Storage:** Type, derived from the danger field. **How many:** Exactly 1
- **Consumed by:** Soft gates (D9) and enemy scaling.

| Tag | Player description | Used by |
| --- | --- | --- |
| `danger.low` | Ordinary dangers | Standard enemies |
| `danger.moderate` | Stronger enemies | 1.2× Health and 1.1× damage |
| `danger.high` *(later)* | Dangerous enemies | Later: 1.4× Health and 1.2× damage (R34) |
| `danger.severe` *(later)* | The most dangerous lands | Later scaling for the hardest regions in R31 |

### 3.15 Rarity

- **Purpose:** How seldom something occurs. It is separate from supply tier, danger and workmanship.
- **ID format:** `rarity.<name>`, for example `rarity.common`.
- **Carried by:** Items, creatures, world objects, Paths.
- **Storage:** Type, unless a later rule derives it. **How many:** Exactly 1. Left implicit on common things.
- **Consumed by:** Generation weights and sorting.
- **Display:** compact cards hide `rarity.common`. Other values are labelled by context, such as **Item rarity**, so they are not confused with Path grades or rare Elite Class Paths.

| Tag | Player description | Used by |
| --- | --- | --- |
| `rarity.common` | Found often | Full generation weight |
| `rarity.uncommon` | Found now and then | Reduced generation weight; sorts above common |
| `rarity.rare` | Found seldom | Low generation weight; marks rare Paths later |

### 3.16 Trait

- **Purpose:** A notable property that only some copies of a thing have.
- **ID format:** `trait.<name>`, for example `trait.mana_dense`.
- **Carried by:** World objects, items, creatures.
- **Storage:** Instance. **How many:** 0–2 stored per instance
- **Visibility:** `discoverable` on things in the world, revealed by Observation or by gathering. Shown on items the player carries.
- **Consumed by:** Recipe inputs and bonuses; prices; later resistances.

| Tag | Player description | Used by |
| --- | --- | --- |
| `trait.mana_dense` | Rich in mana. Worth more and lengthens Camp Ward | Rare. In the first loop (D54): passes to harvested wood, gives 1.5× base value, extends Camp Ward from 5 to 8 minutes |
| `trait.sturdy` *(later)* | Tougher than usual | Later: tougher material for sturdier results |
| `trait.warded` *(later)* | Guarded against magical damage | Later: carries Ward against Heat and Flow |

### 3.17 Creature kind

- **Purpose:** The broad body type of a being.
- **ID format:** `kind.<name>`, for example `kind.beast`.
- **Carried by:** Creatures, characters.
- **Storage:** Type, derived from species or character kind. **How many:** Exactly 1
- **Consumed by:** Bonuses against a kind; how defeat ends.

| Tag | Player description | Used by |
| --- | --- | --- |
| `kind.beast` | An animal | Keen Quarry's bonus; Beast Dismantle |
| `kind.person` | A person | Surrenders in place of defeat |
| `kind.bird` *(later)* | A bird | Later flying behavior |

### 3.18 Ecology

- **Purpose:** A creature's part in its habitat (R28).
- **ID format:** `eco.<name>`, for example `eco.prey`.
- **Carried by:** Creatures.
- **Storage:** Type. **How many:** Exactly 1
- **Consumed by:** Wild behavior and hunting targets.

| Tag | Player description | Used by |
| --- | --- | --- |
| `eco.prey` | Flees from danger | Flees; target of predators |
| `eco.predator` | Hunts other animals | Hunts prey; supplies hound events |
| `eco.sentinel` | Guards its ground | Holds ground and warns (R28's territorial guardian) |
| `eco.domestic` | A kept animal | Belongs to someone; cannot be attacked |
| `eco.forager` *(later)* | Scavenges for food | Later R28 scavenger behavior |

### 3.19 Bond

- **Purpose:** What a creature can do as a companion.
- **ID format:** `bond.<name>`, for example `bond.tameable`.
- **Carried by:** Creatures.
- **Storage:** Type. **How many:** 0 or more. Without `tameable` a creature cannot be tamed.
- **Consumed by:** Taming, orders and the encounter budget (D37).

| Tag | Player description | Used by |
| --- | --- | --- |
| `bond.tameable` | Can be tamed | Taming is offered |
| `bond.carrier` | Can carry goods when tamed | Carry order |
| `bond.brawler` | Can guard you when tamed | Guard order; adds 0.5 to the budget while guarding |
| `bond.mount` *(later)* | Can be ridden | Riding in F1 |

### 3.20 Civic

- **Purpose:** The public function attached to a job or group.
- **ID format:** `civic.<name>`, for example `civic.vendor`.
- **Carried by:** NPCs, groups.
- **Storage:** Type, from the job or group. **How many:** 0–2
- **Consumed by:** Service cover by understudies; hostility; People filter.

| Tag | Player description | Used by |
| --- | --- | --- |
| `civic.vendor` | Buys and sells | Trades in opening hours and is covered by an understudy |
| `civic.healer` | Treats injuries | Offers healer visits |
| `civic.officer` | Takes reports | Receives reports and settles cases |
| `civic.speaker` | Speaks for a group | Speaks for a group |
| `civic.outlaw` | Openly lives outside local law | Can start hostile |

### 3.21 Errand

- **Purpose:** The kind of quest or event.
- **ID format:** `errand.<name>`, for example `errand.main`.
- **Carried by:** Quests, quest templates, events.
- **Storage:** Type, except that `errand.threat` is derived on an event whose saved cause is theft. **How many:** 1–3
- **Consumed by:** Storyteller weighting; completion count; Journal filter.

| Tag | Player description | Used by |
| --- | --- | --- |
| `errand.main` | Part of the main story | Main arc filter |
| `errand.side` | An optional side quest | Counts toward the two required side quests |
| `errand.generated` | Arose from a world event. Can expire | Tied to a real event and can expire |
| `errand.supply` | Deliver goods | Goods to hand over |
| `errand.retrieve` | Bring something back | Something to bring back |
| `errand.parley` | Can be settled by talking | Has a spoken resolution |
| `errand.threat` | A hostile threat | Multiplied by the hostile weight; derived on a robbed cargo |
| `errand.mishap` | An accident or mishap | Unweighted by hostility; Journal and notice filter |
| `errand.encounter` | A roadside meeting | Roadside meeting; notice filter |

### 3.22 Condition

- **Purpose:** Groups of status effects.
- **ID format:** `cond.<name>`, for example `cond.boon`.
- **Carried by:** Status effects, wounds, injuries, temporary surface effects.
- **Storage:** Type. **How many:** 1–3
- **Consumed by:** Status cap, resistance stat and cures; first-loop element reactions (D52).

| Tag | Player description | Used by |
| --- | --- | --- |
| `cond.boon` | Helpful | Helpful effect |
| `cond.bane` | Harmful | Harmful effect; timed combat banes count toward the cap of 3 |
| `cond.linger` | Hurts over time | Deals damage over time |
| `cond.hinder` | Slows you | Slows movement or actions; status filter |
| `cond.stop` | Stops you acting | Prevents action; followed by immunity |
| `cond.body` | Resisted by CON | Resisted by CON |
| `cond.need` | Caused by hunger or Fatigue | Caused by hunger or Fatigue |
| `cond.wound` | A treatable wound | Ordinary wound treatment |
| `cond.lasting` | A lasting injury | Lasting-injury treatment: four healer visits fully clear it; medicine is faster (D53) |
| `cond.mind` *(later)* | Resisted by WILLPOWER | Later: resisted by WIL |
| `cond.wet` | Wet ground. Fire turns it into steam | Wet surface; reacts with Fire; reduces Fire damage to a target standing on it (D52) |
| `cond.steam` | A cloud of steam that blocks sight | Steam surface; blocks sight for 3 seconds; Air clears it (D52) |
| `cond.burning` | Burning ground. Water puts it out | Burning surface; hurts those standing on it; Water puts it out (D52) |
| `cond.taint` *(later)* | Resisted by WIS | Later: resisted by WIS |

### Notes on particular families

- **Element.** The 19 owner-approved elements are those of [50 — Elemental taxonomy](50-elemental-taxonomy.md) (D49). The four invented affinity names in the earlier draft were removed before release and have no aliases or tombstones. Harmful Fire effects deal Heat and all other harmful elements deal Flow ([34](34-stats-combat-formulas-balance.md)). Only Fire, Water, Earth and Air are active in the first loop (D50). The first loop has four interactions (D52): Fire on `cond.wet` makes `cond.steam`; Air clears `cond.steam`; Water removes `cond.burning`; and Fire deals 20% less to a target on `cond.wet` or to a target protected by an active `elem.earth` + `role.defense` effect, such as Root Shield, while that protection lasts. These Fire reductions do not stack beyond −20% in total in the first loop. Read the protection tags from the active effect, not from the character's affinity. All other strengths, weaknesses and surface reactions, and all specializations and learned elements, come later. The chart is separate interaction data keyed by element IDs, with no tag per resistance pair. Ordinary materials and physical attacks carry no element, and `trait.mana_dense` stays neutral.
- **Age of trees.** `age.young` is the broad first stage and covers most ordinary woodland. The registry keeps to the owner's three stages.
- **Materials on finished goods.** The Material tag on gear names its main material and, except for leather gear in the first loop, its repair material. Basic recipe inputs accept only raw materials (`use.raw`), so an axe never counts as stone.
- **Diet.** Deer and sheep eat `mat.produce` without `use.meal`. Hounds eat `mat.meat` without `use.meal`.

### Canon and legacy names

R01's example tags and the loose tags in older reports map onto the registry. These aliases exist only for reading older documents; new data uses registry IDs.

| Older name | Registry tag |
| --- | --- |
| combat, stealth, support | `role.combat`, `role.stealth`, `role.support` |
| guard, protect, protection | `role.defense` |
| craft | `role.production` |
| forage | `role.gathering` |
| survival | `role.support` when recovering, otherwise `role.gathering` |
| bow, ranged, track, observe, trap, control, party, solo | same name under `form.` |
| tracking | `form.track` |
| beast (on a Path or skill) | `form.hunt` |
| beast (on a creature) | `kind.beast` |
| build, construction | `form.build` |
| shield (on a skill) | `role.defense` |
| movement | `form.control` for forced movement, otherwise `role.exploration` |
| fire | `elem.fire` |
| earth | `elem.earth` |
| cut | `dmg.cut` |
| cutting_tool | `use.cutter` |

Class scoring reads only each Class's listed query, so broader shared tags such as `role.combat` do not change who qualifies.

## 4. Matching rules

### 4.1 Queries

```json
{ "all": ["mat.wood", "use.raw"], "any": [], "none": ["trait.mana_dense"] }
```

- `all`: every listed tag is present. `any`: at least one is. `none`: none is. An empty or missing clause passes. All clauses must pass.
- For "A and (B or C)" use `all` plus `any`. Anything more complex is a list of alternatives, `oneOf`, where any one query passes. `oneOf` cannot nest.
- An entirely empty query is invalid in content. A rule that means "everything of this type" says so explicitly.
- A query names the entity type it searches. Matching an unknown or retired tag fails validation.
- Results that feed the simulation are returned in a stable order: definition ID, then instance or entry ID.
- One entity counts once per query, however many of its tags match.
- Tag-based bonuses obey the existing caps: +50% additive per kind and one multiplier per kind of at most ×1.25.
- An invalid query returns an error and no entities. It never matches everything.
- Later extensions from 49 §2, not used in the first loop: nested query objects inside a clause (at most 2 levels, 16 terms, 4 `oneOf` alternatives) and a `prefer` list of up to 4 weights from −5 to 5 that only ranks matches. Weights never apply to automatic crafting or Class scoring.

### 4.2 Recipe inputs by tag

Each input is either a fixed `item` or a `match` query, plus a count `n`.

| Wording | Input |
| --- | --- |
| Any wood | `all: [mat.wood, use.raw]` |
| Wood + mana-dense | `all: [mat.wood, use.raw, trait.mana_dense]` |
| Any herb | `all: [mat.herb, use.raw]` |

- Units of different definitions may be mixed to fill one input. A definition may give `units`, the number of input units one item supplies (thick hide supplies 2). The excess from an indivisible item is lost, and the screen warns first.
- Never eligible, whatever the query: `use.relic` items, items reserved elsewhere, other people's property, equipped items and inscribed items.
- **Automatic choice** takes, in order: items without instance traits, then lowest spoilage time left, then lowest market value per unit, then ID. Each unit goes to one input only. Fixed inputs are filled first, then the most restrictive query.
- A query that does not ask for a trait skips items carrying one unless the player picks that stack by hand.
- The player sees what will be consumed before confirming. The chosen units are then reserved and consumed under the normal physical accounting rules.
- Output, time and station do not depend on which matching item was used, unless the recipe lists a variant with its own output.
- An optional bonus clause can grant a recorded side benefit when the player knowingly supplies a tagged input.
- Validation checks that every query input has a reachable source, and that no loop of substitutions creates value from nothing.
- Recipes that must take one exact thing, such as an authored key or the bandage inside a poultice, keep a fixed input.
- Merchant acceptance, creature diets, repair materials, fuel, quest deliveries and Ritual materials use the same input form.

### 4.3 Path prerequisites and synergies

A prerequisite over tags has the form `{ from, match, need, at }`, where `from` is one of:

| From | `need` counts | Example |
| --- | --- | --- |
| `paths` | distinct Paths unlocked, reached `at` Tier n, or completed | Completed 2 Paths matching `disc.arcane` |
| `skills` | known skills at level `at` or higher | 2 arcane skills at level 5 |
| `proficiencies` | proficiencies at level `at` or higher | Any `role.gathering` proficiency at 4 |
| `actions` | successful actions whose definition matches, with R01's throttle | 10 `form.inscribe` actions |
| `self` | the character's own tags | `elem.water` |
| `place` | tags of the location where the action happens | Inside `biome.ancient_forest` |

- Prerequisites combine with all-of or any-of. Dormant and completed Paths count toward `paths`.
- An action event exposes the tags of the ability or recipe used, the target, and any item gained or used. `action` narrows the event kind.
- Unlock counters for tag `actions` are stored per unlock rule, not per tag.
- Tag prerequisites may gate later content only. The eight canon Paths, everyday farming and trade, and every required quest step must stay open without a particular element or trait. Class candidates are filtered first, then scored (R33).
- Class Paths still advance on Insight alone. Tags never grant proficiency levels, Insight or Leadership.
- A synergy is a perk or bonus whose target is a query, for example "+5% speed on `form.build` work". The Paths screen shows which active Paths share tags with the equipped Class ([07](07-progression-pacing-economy.md)).
- **Merge and evolution preview.** Before the player confirms a skill merge or evolution, the confirmation shows the tags the resulting skill will have (47 §4). The first loop applies this to its canon merges and evolutions; the wider set of merges comes later. Completed Tiers and granted rewards are kept.

### 4.4 Other consumers

- **Spawning.** A generated object or creature may appear where its `spawn_biomes` list includes the cell's biome. Once placed, it carries that cell's biome. Habitat tables still set the numbers in the first loop. Instance traits roll from a table keyed by biome, using an independent seeded stream.
- **AI preferences.** Diets, prey choice, and skill choice by role are queries. They advise the existing priority order and do not override it.
- **Damage and resistance.** The first loop uses only the four interactions in D52 and [spec §3.11](../design/first-loop-spec.md#311-magic). Its only damage changes are the two Fire resistances, which do not stack beyond −20% in total. Later element interactions follow 50 §3. Later gear and creatures may adjust damage through a query over `elem.*` and `dmg.*`, inside R34's limits. D44 still decides whether a directly controlled strike hits.
- **Filters.** Lists offer chips for the families relevant to that screen. Chips in one family combine as `any`; different families combine as `all`. Filters show display names with an icon or word, never color alone. They work by controller without typing. Filters, sorting, search and result counts use only tags the player knows.

### 4.5 Gradual discovery

Tags are revealed in stages through knowledge the game already tracks (47 §3, 49 §9). This adds no new discovery system and saves nothing extra.

- **First look:** the plain category and the `public` tags.
- **Observation:** less obvious properties such as `trait.mana_dense`, through Observation, gathering or the Reading Rune.
- **Familiarity:** an NPC's tags follow the inspection levels (D19), and their element appears once known.
- **Unknown (D55, owner-approved):** each inspected entry that still has tags the player can reasonably learn shows **one** fixed **Unknown** marker, with the hint "There is more to learn about this." It never shows a hidden tag's name or a count of hidden tags. It disappears once every learnable tag is known. Internal tags and secrets never cause the marker to appear.
- Revealed tags are always accurate. Ownership disputes, stolen goods, secret harm and ancestry are never revealed as tags.
- Deeper discovery, such as a codex of hidden traits per species or separate lore names for categories, is optional later content.

## 5. Saving (R41)

Follow [41 §5](41-data-schemas-save-format.md#5-datastore-budget-q4--estimates-to-validate). Its estimates use uncompressed JSON, 0.2 KB per changed cell, and an inline limit below 400 KB.

- Type, inherited and derived tags cost **0 bytes** per save.
- Seed-generated instance tags cost **0 bytes** until changed. A felled tree that regrows as the same type needs no tag data beyond its existing regrowth delta.
- Acquired or changed instance tags go in one optional field on the existing record, `tg`, holding sorted stable string IDs: `"tg":["trait.mana_dense"]`. Leave the field out when empty. At most **2** are stored per record, and never a type tag. In the first loop the only stored tag is `trait.mana_dense` on wood. Removing an acquired trait later deletes it from `tg`. A later `tg_off` field, for removing a seed-generated trait, would share the limit of 2 and need a schema migration.
- Stored IDs remain strings, as 02 requires. Integer codes are a fallback only if measurement demands it, and would need a fixed, append-only table.
- By 49 §4, the `trait.mana_dense` entry costs **26 bytes**. One and two maximum-length IDs cost 42 and 77 bytes. In the first loop each such tree yields one unit per growth cycle. 200 separate stacks at 26 bytes add 5.2 KB. The planning allowance of 200 tagged records × 60 bytes is **12 KB** and raises the spec's 159 KB estimate to **171 KB** (175 KB with 4 KB of stealth records), inside its 200 KB target. The rest of a split stack belongs to the inventory budget. Mana-dense wood grows only while fewer than 200 units exist in the world, so hoarding cannot exceed that allowance. Across the three slots this is 36 KB of tags, 72 KB with backups and 108 KB with migration backups too.
- With the same 12 KB allowance, R41's stages become **100.1 KB** for its first loop, **401.5 KB** for the middle stage and **1,570 KB** for the later kingdom. The middle stage now exceeds 400 KB, so it uses R41's split layout (core, lineage and population, regional sections) and its spec must build split writes. In 49's stress cases, one two-tag record per changed cell gives 428 KB for the middle stage and 1,712 KB for the kingdom. Later traits that could sit on thousands of records must be generated or derived. Later character elements are stored in their own optional fields, outside `tg`.
- Do not add region, cell or cohort-wide tags one object at a time; record them once at that level.
- Retired instance tags in a save are mapped through the registry's alias table during load. An unknown tag fails validation and the save is left untouched, as R41 requires for incompatible data.
- The root `content` version covers the registry, so no separate field is needed.

At runtime, gameplay tags are stable string IDs held in plain Luau sets, indexed once at load from tag to definitions. Queries on hot paths, such as combat, resolve against that index. Roblox CollectionService tags and attributes only link a model to its data record. Performance targets and tests are in 49 §5 and §8.

## 6. Governance

**Registry row** (49 §9): `id`, `family`, `label_key`, `description_key` (required unless internal), `definition`, `carriers`, `source` (a list from type, derived, inherited, instance), `derived_from`, `visibility` (public, discoverable, internal), `reveal` (required for discoverable), `consumers` (rule IDs, or `filter:<screen>`), `availability` (active, reserved, retired), `transferable`, `since` (content version), `deprecated_in`, `replaced_by`. Optional fields are `derived_from`, `deprecated_in` and `replaced_by`. Element rows add `element_tier` and optional `components`. Family carriers, counts and exclusive groups live once in a family table; aliases and search synonyms live in separate maps in the same registry. A definition holds `tags` and, for creatures and world objects, `spawn_biomes`.

**Adding a tag**
1. Look for an existing tag or alias that already means it.
2. Write one sentence defining it and name the rule or filter that will consume it.
3. Check whether a typed field or a direct ID is the better tool. A tag with a single member needs a stated reason.
4. Add it to the registry and this document in the same change that first uses it. Content may not introduce ad hoc strings.
5. New families and any change to these rules need owner approval. Ordinary additions inside an existing family go through normal review.

**No near-duplicates**
- Reject synonyms and spelling variants of an existing tag (`timber` for `wood`, `magic` for `arcane`, `craft` for `production`). Put them in the alias or search-synonym list instead.
- Reject negated tags such as `untameable`; use `none`. `role.noncombat` is the one exception, kept because it is the owner's name and a filter of its own.
- Do not combine two meanings in one tag (`magic_wood`); use an `all` query.
- Do not repeat another family's meaning. Where two look close, `origin.nature` is a natural origin, `mat.metal` and `use.light` describe objects, `cond.mind` is a kind of resisted effect, and the same words under `elem.` name magic alone. Likewise `role.production` is making things, `form.build` is construction, `use.medicine` is an item and `form.treat` is the act.

**Permanence**
- After release, never rename or reuse an ID. The display label and wording may change if the meaning holds.
- To retire a tag, optionally deprecate it first with `deprecated_in` to block new uses, then mark it retired, name a replacement when there is one, and keep the alias for as long as old saves or data can mention it. Retired IDs stay in the registry.
- Tags are flat. There is no parent hierarchy beyond the family. Element components serve only the interaction chart. Interface-only filter groups may come later.

**Automatic checks** fail the build on an unknown tag, a tag on a disallowed entity type, a broken cardinality rule, an untagged definition, an active tag without a consumer, a negated or duplicate ID, a deleted ID, or an input query nothing can satisfy. They also fail on inheritance deeper than one step or in a cycle, a missing visibility, reveal rule or description, a derived tag authored separately, a specific tool without `use.tool`, a filter consumer that no screen implements, and unknown or cyclic element components. Near-duplicates raise a warning for review (49 §3).

## 7. Worked examples

**An oak tree.**
```json
{ "id": "node.tree", "label": "Oak", "tags": ["origin.nature", "feat.tree", "mat.wood", "rarity.common"],
  "spawn_biomes": ["biome.forest", "biome.ancient_forest"], "yields": "item.wood" }
```
The world seed gives the oak at cell (11, 5), node 3, the instance tags `age.old` and `trait.mana_dense`. Its only Biome tag is `biome.forest`, derived from that cell. The player sees `trait.mana_dense` after observing or gathering. It matches `all: [feat.tree, trait.mana_dense]`. Until someone touches it the save holds nothing for it. The first unit gathered becomes a stack of `item.wood` with `"tg":["trait.mana_dense"]`, and the cell stores that tree's normal charge delta.

**An arcane Path** (illustration of R33's later Runewright; not first-loop content).
```json
{ "id": "path.runewright.basic", "tags": ["disc.arcane", "role.noncombat", "role.production", "form.inscribe", "form.build"],
  "unlock": { "allOf": [
    { "from": "actions", "match": { "all": ["form.inscribe"] }, "need": 3 },
    { "from": "actions", "action": "gather", "match": { "all": ["mat.stone", "use.raw"] }, "need": 5 } ] } }
```
The counts are illustrative. Because universal Runes exist, this Profession Path needs no `elem` tag. A later Water Mender would instead require `{ "from": "self", "match": { "all": ["elem.water"] } }` alongside its Class requirement.

**A recipe.**
```json
{ "id": "recipe.herbal_poultice", "tags": ["disc.spiritual", "role.production", "role.support", "form.treat"],
  "inputs": [ { "item": "item.bandage", "n": 1 }, { "match": { "all": ["mat.herb", "use.raw"] }, "n": 1 } ],
  "station": "station.hands", "out": "item.herbal_poultice" }
```
In the first loop only field herb matches. A later marsh herb with the same two tags would work without editing the recipe. A later "warded staff" could ask for `{ "match": { "all": ["mat.wood", "use.raw", "trait.mana_dense"] }, "n": 2 }`.

**A creature.**
```json
{ "id": "creature.greyroot_hound", "tags": ["eco.predator", "bond.tameable", "bond.brawler", "rarity.common"],
  "spawn_biomes": ["biome.forest", "biome.gully"],
  "diet": { "all": ["mat.meat"], "none": ["use.meal"] }, "hunts": { "all": ["eco.prey"] } }
```
`kind.beast` and `dmg.cut` are derived from its species and attack, and its Biome tag from the cell it is in. In the world, a predator looks for `eco.prey`, `bond.tameable` offers taming, and `bond.brawler` with the Guard order adds 0.5 to the encounter budget. Nothing extra is saved for a tamed hound.

## 8. First-loop assignments

Notation: `disc: arcane, spiritual` means `disc.arcane` and `disc.spiritual`. Derived tags are written out here for review. The same assignments appear beside the content in [spec §4](../design/first-loop-spec.md). `spawn_biomes: forest, gully` lists where a creature or world object may spawn (`biome.forest`, `biome.gully`). It is not a tag on the individual, which takes the biome of its current cell.

### 8.1 Paths
Class scoring queries: Hunter `any: [form.bow, form.track, role.stealth, form.hunt]`; Warden `any: [role.defense, form.party, form.build]`.

| Path | Tags |
| --- | --- |
| `path.bow.basic` | `disc: martial`; `role: combat`; `form: bow, ranged` |
| `path.trailwise.basic` | `role: noncombat, exploration`; `form: observe, track` |
| `path.bushcraft.basic` | `role: noncombat, gathering` |
| `path.builder.basic` | `role: noncombat, production`; `form: build` |
| `path.lone_hunt.basic` | `disc: martial`; `role: combat`; `form: hunt, solo` |
| `path.shieldmates.basic` | `disc: martial`; `role: combat, defense`; `form: party` |
| `path.hunter.class` | `disc: martial`; `role: combat, stealth`; `form: bow, track, hunt` |
| `path.warden.class` | `disc: martial`; `role: combat, defense`; `form: ward, party, build` |
| `path.close_guard.basic` | `disc: martial`; `role: combat, defense`; `form: melee` |
| `path.fieldkeeper.basic` | `role: noncombat, production, gathering`; `form: farm` |
| `path.trader.basic` | `role: noncombat, social, management`; `form: trade` |
| `path.herbal.basic` | `disc: spiritual`; `role: noncombat, support, gathering`; `form: treat` |
| `path.angler.basic` | `role: noncombat, gathering` |
| `path.crafter.basic` | `role: noncombat, production`; `form: build` |
| `path.quiet_step.basic` | `role: noncombat, stealth` |

### 8.2 Skills, Runes and Rituals
| ID | Tags |
| --- | --- |
| `skill.aimed_shot` | `disc: martial`; `role: combat`; `form: bow, ranged`; `dmg: pierce` |
| `skill.foragers_eye` | `role: noncombat, gathering, exploration`; `form: observe` |
| `skill.self_reliant` | `role: noncombat, support`; `form: solo` |
| `skill.cover_ally` | `disc: martial`; `role: defense, support`; `form: party` |
| `skill.heavy_swing` | `disc: martial`; `role: combat`; `form: melee` |
| `skill.hunters_mark` | `disc: martial`; `role: support`; `form: bow, track` |
| `skill.snare_trap` | `disc: martial`; `role: combat, stealth`; `form: trap, control` |
| `skill.brace` | `disc: martial`; `role: defense` |
| `skill.rally_call` | `disc: martial`; `role: support`; `form: party` |
| `skill.warmth_flick` | `disc: arcane`; `role: combat`; `form: ranged`; `elem: fire`; `dmg: heat` |
| `skill.dawn_thread` | `disc: arcane, spiritual`; `role: combat, support`; `form: ranged`; `elem: water`; `dmg: flow` |
| `skill.root_shield` | `disc: arcane`; `role: defense, support`; `form: ward`; `elem: earth` |
| `skill.side_gust` | `disc: arcane`; `role: combat`; `form: ranged, control`; `elem: air` |
| `skill.longshot` | `disc: martial`; `role: combat`; `form: bow, ranged`; `dmg: pierce` |
| `skill.snap_shot` | `disc: martial`; `role: combat`; `form: bow, ranged`; `dmg: pierce` |
| `skill.covering_shot` | `disc: martial`; `role: combat, support`; `form: bow, ranged, control`; `dmg: pierce` |
| `skill.keen_quarry` | `disc: martial`; `role: combat, exploration`; `form: bow, observe`; `dmg: pierce` |
| `skill.hunters_mark_deep` | `disc: martial`; `role: support`; `form: bow, track` |
| `skill.brace_deep` | `disc: martial`; `role: defense` |
| `rune.keeping` | `disc: arcane`; `role: defense`; `form: ward` |
| `rune.reading` | `disc: arcane`; `role: exploration`; `form: observe` |
| `ritual.camp_ward` | `disc: arcane`; `role: defense`; `form: rite, ward` |
| `ritual.settling_circle` | `disc: arcane, spiritual`; `role: noncombat`; `form: rite` |

### 8.3 Proficiencies
| Proficiency | Tags |
| --- | --- |
| `prof.swords`, `prof.daggers`, `prof.axes`, `prof.spears`, `prof.hammers` | `disc: martial`; `role: combat`; `form: melee` |
| `prof.bows` | `disc: martial`; `role: combat`; `form: bow, ranged` |
| `prof.staves` | `disc: martial`; `role: combat, defense`; `form: melee` |
| `prof.shields` | `disc: martial`; `role: defense` |
| `prof.tracking` | `role: exploration`; `form: track` |
| `prof.beast_dismantle` | `role: gathering`; `form: hunt` |
| `prof.loot` | `role: exploration` |
| `prof.leadership` | `role: management`; `form: party` |
| `prof.observation` | `role: exploration`; `form: observe` |
| `prof.bushcraft` | `role: gathering` |
| `prof.carpentry`, `prof.leatherworking`, `prof.stoneworking`, `prof.cooking`, `prof.tailoring`, `prof.smithing` | `role: production` |
| `prof.construction` | `role: production`; `form: build` |
| `prof.herbalism` | `role: gathering, support`; `form: treat` |
| `prof.inscription` | `disc: arcane`; `role: production`; `form: inscribe` |
| `prof.mining`, `prof.fishing` | `role: gathering` |
| `prof.stealth` | `role: stealth, noncombat` |

### 8.4 Titles
| Title | Tags |
| --- | --- |
| `title.road_finder` | `role: exploration` |
| `title.mender_of_asterisk` | `role: production`; `form: build` |
| `title.walked_alone` | `role: combat`; `form: solo` |
| `title.hound_turner` | `role: combat`; `form: hunt` |
| `title.homebringer` | `role: support`; `form: party` |
| `title.trail_cook` | `role: production` |

### 8.5 Items
| Item | Tags |
| --- | --- |
| `item.berries` | `use: food`; `mat: produce`; `rarity: common` |
| `item.fiber` | `use: raw`; `mat: fiber`; `rarity: common` |
| `item.wood` | `use: raw`; `mat: wood`; `rarity: common` |
| `item.stone` | `use: raw`; `mat: stone`; `rarity: common` |
| `item.field_herb` | `use: raw`; `mat: herb`; `rarity: common` |
| `item.hide` | `use: raw`; `mat: hide`; `rarity: common` |
| `item.raw_meat` | `use: food`; `mat: meat`; `rarity: common` |
| `item.raw_fish` | `use: food`; `mat: catch`; `rarity: common` |
| `item.fang` | `use: goods`; `rarity: uncommon` |
| `item.thick_hide` | `use: raw`; `mat: hide`; `rarity: rare` |
| `item.shed_horn` | `use: goods`; `rarity: rare` |
| `item.sharpened_stone` | `use: part`; `mat: stone`; `rarity: common` |
| `item.lashings` | `use: part`; `mat: cord`; `rarity: common` |
| `item.stone_knife` | `use: weapon, tool, cutter`; `mat: stone`; `dmg: cut`; `rarity: common` |
| `item.wooden_stake` | `use: weapon`; `mat: wood`; `dmg: pierce`; `rarity: common` |
| `item.camp_workbench` | `use: kit, bench`; `mat: wood`; `rarity: common` |
| `item.leather` | `use: part`; `mat: leather`; `rarity: common` |
| `item.stone_axe` | `use: weapon, tool, chopper`; `mat: stone`; `dmg: cut`; `rarity: common` |
| `item.stone_pick` | `use: tool, miner`; `mat: stone`; `rarity: common` |
| `item.wooden_hammer` | `use: weapon, tool, hammer`; `mat: wood`; `dmg: blunt`; `rarity: common` |
| `item.simple_bow` | `use: weapon`; `mat: wood`; `dmg: pierce`; `rarity: common` |
| `item.arrow` | `use: ammo`; `mat: wood`; `rarity: common` |
| `item.wooden_shield` | `use: shield`; `mat: wood`; `rarity: common` |
| `item.walking_staff` | `use: weapon`; `mat: wood`; `dmg: blunt`; `rarity: common` |
| `item.hide_vest` | `use: armor`; `mat: leather`; `rarity: common` |
| `item.fiber_wrap` | `use: armor`; `mat: fiber`; `rarity: common` |
| `item.rain_cape` | `use: clothing`; `mat: fiber`; `rarity: common` |
| `item.bandage` | `use: medicine`; `rarity: common` |
| `item.herbal_poultice` | `use: medicine`; `rarity: common` |
| `item.brace` | `use: medicine`; `rarity: common` |
| `item.bedroll` | `use: kit`; `mat: hide`; `rarity: common` |
| `item.fishing_rod` | `use: tool, rod`; `mat: wood`; `rarity: common` |
| `item.torch` | `use: light`; `mat: wood`; `rarity: common` |
| `item.teaching_tablet` | `use: text`; `disc: arcane`; `rarity: common` |
| `item.meal_meat` | `use: food, meal`; `mat: meat`; `rarity: common` |
| `item.meal_fish` | `use: food, meal`; `mat: catch`; `rarity: common` |
| `item.meal_berries` | `use: food, meal`; `mat: produce`; `rarity: common` |
| `item.tavi_notebook`, `item.carved_whistle`, `item.record_box`, `item.seed_jar`, `item.builders_request` | `use: relic`; `rarity: common` |
| `item.cistern_tablet` | `use: relic`; `origin: concord`; `rarity: common` |

### 8.6 Recipes, structures and stations
Recipes also inherit their output's Use and Material tags for filtering. Each structure row covers both the building job and the finished structure. `station.hands` is the absence of a station.
| Recipe | Tags |
| --- | --- |
| `recipe.sharpened_stone` | `role: production` |
| `recipe.lashings` | `role: production` |
| `recipe.stone_knife` | `disc: martial`; `role: production` |
| `recipe.wooden_stake` | `disc: martial`; `role: production` |
| `recipe.camp_workbench` | `role: production`; `form: build` |
| `recipe.leather` | `role: production` |
| `recipe.stone_axe` | `disc: martial`; `role: production, gathering` |
| `recipe.stone_pick` | `role: production, gathering` |
| `recipe.wooden_hammer` | `role: production`; `form: build` |
| `recipe.simple_bow` | `disc: martial`; `role: production`; `form: bow` |
| `recipe.arrow` | `disc: martial`; `role: production`; `form: bow` |
| `recipe.wooden_shield` | `disc: martial`; `role: production, defense` |
| `recipe.walking_staff` | `disc: martial`; `role: production` |
| `recipe.hide_vest` | `role: production, defense` |
| `recipe.fiber_wrap` | `role: production, defense` |
| `recipe.rain_cape` | `role: production` |
| `recipe.bandage` | `role: production, support`; `form: treat` |
| `recipe.herbal_poultice` | `disc: spiritual`; `role: production, support`; `form: treat` |
| `recipe.brace` | `role: production, support`; `form: treat` |
| `recipe.bedroll` | `role: production` |
| `recipe.fishing_rod` | `role: production, gathering` |
| `recipe.torch` | `role: production` |
| `recipe.teaching_tablet` | `disc: arcane`; `role: production`; `form: inscribe` |
| `recipe.bark_cordage` | `role: production` |
| `recipe.roast_meat` | `role: production` |
| `recipe.roast_fish` | `role: production` |
| `recipe.roast_berries` | `role: production` |
| `struct.storage_crate` | `role: production`; `form: build`; `origin: built`; `use: storage`; `mat: wood` |
| `struct.primitive_shelter` | `role: production`; `form: build`; `origin: built`; `use: shelter`; `mat: wood` |

| Station | Tags |
| --- | --- |
| `station.campfire` | `origin: built`; `use: fire, light` |
| `station.camp_workbench` | `origin: built`; `use: bench` |
| `station.asterisk_workbench` | `origin: built`; `use: bench` |

### 8.7 World objects
Standing trees (`feat.tree`) also carry one of `age.young`, `age.old`, `age.ancient`, and rarely `trait.mana_dense`.
| Object | Tags |
| --- | --- |
| `node.berry_bush` | `origin: nature`; `feat: plant`; `mat: produce`; `spawn_biomes: meadow, forest`; `rarity: common` |
| `node.fiber_plant` | `origin: nature`; `feat: plant`; `mat: fiber`; `spawn_biomes: riverbank, meadow`; `rarity: common` |
| `node.field_herb` | `origin: nature`; `feat: plant`; `mat: herb`; `spawn_biomes: riverbank, meadow`; `rarity: uncommon` |
| `node.tree` | `origin: nature`; `feat: tree`; `mat: wood`; `spawn_biomes: forest, ancient_forest`; `rarity: common` |
| `node.tree_alder` | `origin: nature`; `feat: tree`; `mat: wood`; `spawn_biomes: riverbank, coast`; `rarity: common` |
| `node.fallen_tree` | `origin: nature`; `feat: blockade`; `mat: wood`; `rarity: common` |
| `node.stone_deposit` | `origin: nature`; `feat: rock`; `mat: stone`; `spawn_biomes: gully, forest`; `rarity: common` |
| `node.shore_stones` | `origin: nature`; `feat: rock`; `mat: stone`; `spawn_biomes: coast`; `rarity: common` |
| `node.fishing_spot` | `origin: nature`; `feat: shoal`; `mat: catch`; `spawn_biomes: riverbank, coast`; `rarity: common` |
| `obj.vw.practice_stone` | `origin: concord`; `feat: device`; `mat: stone`; `disc: arcane` |
| `obj.vw.dial_cabinet` | `origin: concord`; `feat: device` |
| `obj.vw.counterweight` | `origin: concord`; `feat: device` |
| `obj.vw.basin_device` | `origin: concord`; `feat: device` |
| `obj.vw.waymark` | `origin: built`; `feat: marker`; `mat: stone` |
| `obj.vw.cache` | `origin: built`; `feat: cache` |

### 8.8 Places
| Place | Tags |
| --- | --- |
| `region.valewood` | `climate: temperate`; `biome: forest, coast`; `danger: low` |
| `loc.vw.clearing` | `place: wilds`; `biome: meadow`; `origin: nature`; `danger: low` |
| `loc.vw.captors` | `place: campsite`; `biome: forest`; `danger: low` |
| `site.vw.fenrahollow` | `place: ruin`; `biome: meadow`; `origin: built`; `danger: low` |
| `loc.vw.overlook` | `place: lookout`; `biome: meadow`; `danger: low` |
| `loc.vw.first_camp` | `place: campsite`; `biome: meadow`; `danger: low` |
| `loc.vw.junction` | `place: roadside`; `biome: forest`; `danger: low` |
| `loc.vw.root_stream` | `place: wilds`; `biome: riverbank`; `origin: nature`; `danger: low` |
| `loc.vw.orrel_farm` | `place: holdings`; `biome: farmland`; `origin: built`; `danger: low` |
| `loc.vw.mossel_rest` | `place: settlement`; `biome: forest`; `danger: low` |
| `loc.vw.reedbank` | `place: holdings`; `biome: forest`; `danger: low` |
| `loc.vw.asterisk` | `place: settlement`; `biome: meadow`; `origin: built`; `danger: low` |
| `loc.vw.side_road` | `place: roadside`; `biome: forest`; `danger: low` |
| `loc.vw.old_grove` | `place: wilds`; `biome: forest`; `origin: nature`; `danger: low` |
| `loc.vw.gulch_fringe` | `place: wilds`; `biome: gully`; `origin: nature`; `danger: moderate` |
| `loc.vw.ancient_pocket` | `place: wilds`; `biome: ancient_forest`; `origin: nature`; `danger: moderate` |
| `site.vw.teaching_court` | `place: ruin`; `biome: forest`; `origin: concord`; `danger: low` |
| `site.vw.coast_post` | `place: ruin`; `biome: coast`; `origin: concord`; `danger: low` |
| `site.vw.bellroot` | `place: vault, ruin`; `biome: forest`; `origin: concord`; `danger: moderate` |
| `loc.vw.ridge` | `place: lookout`; `biome: gully`; `danger: low` |
| `site.vw.leaves` | `place: anomaly`; `biome: forest`; `danger: low` |
| `site.vw.waymark_1..3` | `place: roadside`; `biome: forest`; `danger: low` |
| `site.vw.cache_1..4` | `place: wilds`; `biome: forest`; `danger: low` |
| `site.vw.story_1..2` | `place: wilds`; `biome: forest`; `danger: low` |
| `habitat.vw.west` | `biome: forest, meadow, coast` |
| `habitat.vw.north` | `biome: gully, forest` |
| `habitat.vw.middle` | `biome: forest, riverbank, ancient_forest` |
| `habitat.vw.east` | `biome: forest, meadow` |

### 8.9 Characters and groups
Every character is `kind.person` with one of `age.child`, `age.adult`, `age.elder`, plus the element of any affinity, which is shown only once known.
| Job | Used by | Tags |
| --- | --- | --- |
| `job.hunter` | `npc.gareth_ashwood` | `disc: martial`; `role: combat, gathering`; `form: hunt, bow, track` |
| `job.organizer` | `npc.lessa_ashwood` | `role: management, social`; `civic: speaker` |
| `job.collector` | `npc.tavi_orrel` | `role: exploration, gathering`; `form: observe` |
| `job.veteran` | `npc.marn_vey` | `disc: martial`; `role: combat, defense` |
| `job.builder` | `npc.sava_assel`, `npc.pell_durn` | `role: production`; `form: build` |
| `job.drifter` | `npc.toren_kestil` | `disc: martial`; `role: combat`; `form: melee` |
| `job.trader` | `npc.rian_assel` | `role: social`; `form: trade` |
| `job.herbalist` | `npc.yara_mossel` | `disc: spiritual`; `role: support, gathering`; `form: treat`; `civic: vendor` |
| `job.coordinator` | `npc.onessa_durn` | `role: management, exploration` |
| `job.guard` | `npc.alis_merret` | `disc: martial`; `role: defense`; `civic: officer` |
| `job.driver` | `npc.esi_merret` | `role: social`; `form: trade` |
| `job.farmer` | `npc.tomas_orrel`, `npc.edda_orrel` | `role: production, gathering`; `form: farm` |
| `job.speaker` | `npc.halen_mossel`, `npc.iven_alder` | `role: social, management`; `civic: speaker` |
| `job.merchant` | `npc.brenna_hollis`, also the travelling trader | `role: social`; `civic: vendor`; `form: trade` |
| `job.healer` | `npc.corin_osk` | `role: support`; `form: treat`; `civic: healer, vendor` |
| `job.outlaw` | `tpl.npc.barkcutter` | `disc: martial`; `role: combat`; `civic: outlaw` |
| `job.hire` | `tpl.npc.hire` | `disc: martial`; `role: combat` |
| `job.villager` | other generated adults (may instead take farmer, builder, herbalist, collector or trader) | `role: noncombat, production` |

| Group | Tags |
| --- | --- |
| `faction.survey_guild` | `role: exploration`; `form: observe` |
| `faction.hearth_council` | `role: management, support`; `civic: speaker` |
| `faction.barkcutters` | `role: combat`; `civic: outlaw` |
| `house.ashwood` | `role: support` |
| `house.durn` | `role: production, exploration`; `form: build` |
| `house.mossel` | `role: management, support`; `form: treat` |
| `clan.reedbank` | `role: gathering, social`; `form: observe` |

Player-founded houses and unnamed households take `role.social` by default.

### 8.10 Creatures and foes
| Creature | Tags |
| --- | --- |
| `creature.fernback_deer` | `kind: beast`; `eco: prey`; `bond: tameable, carrier`; `spawn_biomes: forest, meadow, riverbank`; `rarity: common` |
| `creature.greyroot_hound` | `kind: beast`; `eco: predator`; `bond: tameable, brawler`; `dmg: cut`; `spawn_biomes: forest, gully`; `rarity: common` |
| `creature.greyroot_hound_weak` | `kind: beast`; `eco: predator`; `dmg: cut`; `spawn_biomes: forest`; `rarity: common` |
| `creature.mossbell` | `kind: beast`; `eco: sentinel`; `dmg: blunt`; `spawn_biomes: forest`; `rarity: rare` |
| `creature.hearth_sheep` | `kind: beast`; `eco: domestic`; `spawn_biomes: farmland`; `rarity: common` |
| `tpl.npc.barkcutter` | `kind: person`; `disc: martial`; `role: combat`; `form: melee`; `civic: outlaw` |

### 8.11 Quests and events
A cargo loss caused by theft also matches `errand.threat`. The tag is derived from the cause already saved on the event record and is never stored.
| Quest | Tags |
| --- | --- |
| `quest.vw.wake` | `errand: main`; `role: exploration` |
| `quest.vw.rescue` | `errand: main, parley`; `role: stealth, support, combat` |
| `quest.vw.village` | `errand: main`; `role: exploration` |
| `quest.vw.camp` | `errand: main`; `role: support` |
| `quest.vw.tracks` | `errand: main`; `role: exploration` |
| `quest.vw.asterisk` | `errand: main, parley`; `role: social` |
| `quest.vw.home_news` | `errand: main, parley`; `role: social` |
| `quest.vw.home_sister` | `errand: main, parley`; `role: social` |
| `quest.vw.home_relics` | `errand: main, retrieve`; `role: support, social, combat` |
| `quest.vw.home_again` | `errand: main, supply`; `role: support, production` |
| `quest.vw.tavi` | `errand: side, retrieve`; `role: exploration` |
| `quest.vw.shelves` | `errand: side, supply`; `role: production, gathering` |
| `quest.vw.road` | `errand: side`; `role: support` |
| `quest.vw.herbs` | `errand: side, supply`; `role: gathering, support` |
| `quest.vw.farm` | `errand: side, supply`; `role: production` |
| `quest.vw.timber` | `errand: side, supply, parley`; `role: gathering, social` |
| `quest.vw.cistern` | `errand: side`; `role: exploration` |
| `quest.vw.reformed` | `errand: side, parley`; `role: social` |
| `quest.vw.leaves` | `errand: side`; `role: exploration` |
| `template.vw.missing_cart` | `errand: generated, retrieve, parley`; `role: social, combat` |
| `event.vw.cargo_loss` | `errand: mishap, retrieve` |
| `event.vw.road_tree` | `errand: mishap`; `role: gathering` |
| `event.vw.rescue` | `errand: mishap, encounter`; `role: support` |
| `event.vw.trader` | `errand: encounter`; `role: social` |
| `event.vw.hounds` | `errand: threat`; `role: combat` |
| `event.vw.toll` | `errand: threat, parley`; `role: social, combat` |
| `event.vw.road_ambush` | `errand: threat, parley` |

### 8.12 Status effects
`status.shielded` marks active Earth protection such as Root Shield; while active, it reduces Fire damage (D52).

The three `status.surface_*` rows are temporary surface effects on one tile. Their tags belong only to that surface and are not added to the character standing on it.

| Status | Tags |
| --- | --- |
| `status.cut` | `cond: bane, linger, body` |
| `status.slowed` | `cond: bane, hinder, body` |
| `status.stunned` | `cond: bane, stop, body` |
| `status.marked` | `cond: bane` |
| `status.braced` | `cond: boon` |
| `status.rallied` | `cond: boon` |
| `status.shielded` | `cond: boon`; `elem: earth` |
| `status.ward` | `cond: boon` |
| `status.surface_wet` | `cond: wet`; `elem: water` |
| `status.surface_steam` | `cond: steam` |
| `status.surface_burning` | `cond: burning, linger`; `elem: fire` |
| `status.well_fed` | `cond: boon` |
| `status.hungry` | `cond: need` |
| `status.starving` | `cond: need` |
| `status.tired` | `cond: need, hinder` |
| `status.weary` | `cond: need, hinder` |
| `status.exhausted` | `cond: need, hinder` |
| `wound.bruise` | `cond: wound` |
| `wound.sore_leg` | `cond: wound, hinder` |
| `wound.sore_arm` | `cond: wound, hinder` |
| `wound.serious` | `cond: wound, hinder` |
| `injury.lasting_arm` | `cond: lasting` |
| `injury.lasting_leg` | `cond: lasting` |

### 8.13 Basic stealth actions
Stealth adds no new tag IDs (51 §6). Decision 57 adds the Stealth proficiency (`prof.stealth`) and the stealth Profession Path (`path.quiet_step.basic`), which are assigned existing tags in §8.1 and §8.3; the registry stays at 188 tags in 22 families. `use.light` restores sight range, `place.roadside` marks eligible ambush sites, and `cond.steam` blocks sight for both sides. Sneaking, notice states, knockouts, carrying and cover are typed state. These basic actions may carry their listed tags.
| ID | Basic action | Tags |
| --- | --- | --- |
| `action.sneak` | Sneak | `role: stealth, noncombat`; `form: track` |
| `action.distract` | Distract | `role: stealth, noncombat` |
| `action.ambush` | Ambush | `disc: martial`; `role: combat, stealth` |
| `action.knock_out` | Knock out | `disc: martial`; `role: stealth`; `form: control` |
| `action.pick_up` | Pick up | `role: stealth, noncombat` |
| `action.set_down` | Set down | `role: stealth, noncombat` |

## 9. Open points
- Whether later content should add Paths devoted wholly to `disc.spiritual`. None is designed yet.
- Later candidates, none registered yet: `trait.discordant` and `trait.seasoned`, and Anomaly and Environment families (47, 48). Each is added only with the content that uses it, and new families need owner approval.
