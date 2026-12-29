# 45 — Universal tag registry

**Scope:** System Lands (RBX) only.
**Status:** Owner decision 43 ([vision §5](../vision.md#5-decisions--owner-2026-12-28)) establishes a universal tag system. The particular families, tags, rules and numbers here are proposals. Those used by the [first-loop spec](../design/first-loop-spec.md) are adopted when the owner signs that spec off. Owner decisions, the [v1 Path canon](01-unified-path-system.md) and the invariants in [02](02-portability-architecture.md) take precedence.

## 1. What a tag is

A tag is a yes-or-no label that several kinds of content share, so that one rule can refer to "any wood" or "any arcane skill" without listing each one.

- A tag is **not** a number. Weight, damage, durability, supply tier, Path grade and Loyalty stay typed fields.
- A tag is **not** a unique identity. "Exactly this item" refers to the item ID.
- A tag is **not** hidden state. Ownership, stolen goods, recruitment state and factions stay in their own fields, and a filter must never expose a fact the player has not learned (D19, D21).
- Tags say nothing about Concord ancestry (D29) or morality.

### 1.1 Entity types

| Entity type | Covers | Required families |
| --- | --- | --- |
| Path | General, Class and Profession Paths | Role |
| Ability | Skills, proficiencies, Runes, Rituals, titles, perks | Role (perks may inherit their source's tags) |
| Item | Materials, components, gear, food, quest items | Use, Rarity |
| Recipe | Crafting and building recipes | Role |
| Creature | Species and variants | Creature kind, Ecology, Biome, Rarity |
| Character | Player and NPCs | Creature kind, Age; NPCs add their job's tags |
| Group | Factions, houses, clans | Role |
| World object | Nodes, pre-generated trees and rocks, devices, markers, caches | Origin, Feature |
| Structure | Built structures, stations and fixtures | Origin, Use |
| Place | Biomes, regions, cells, habitats, locations and sites | Biome for cells; Climate and Danger for regions; Place for locations |
| Quest | Quests, templates, world events | Errand |
| Status | Combat statuses, needs, wounds, injuries | Condition |

Every definition of these types carries at least one tag. Records with no gameplay interaction, such as decorative scenery, achievement badges, settings and stats, are exempt, because a tag on them would be decorative. Biomes are themselves defined by tags plus spawn weights.

## 2. Where tags live

| Source | Example | Saved? |
| --- | --- | --- |
| **Type**, authored on the definition | An oak is `origin.nature`, `feat.tree`, `mat.wood` | No |
| **Type**, derived from a typed field | `dmg.cut` from the weapon's damage type | No |
| **Inherited** from another definition | A recipe takes its output's Use tags; an NPC takes its job's tags | No |
| **Instance, generated** from the world seed | A tree's starting age and `trait.mana_dense` | Only if it later differs from what the seed gives |
| **Instance, derived** from saved state | `age.elder` from age; `elem.merewake` from affinity; `biome.forest` from the cell | No, the state is already saved |
| **Instance, acquired** | `trait.mana_dense` on harvested wood | Yes, on that record |

An entity's effective tags are the union of all sources. Tags are only added; no source removes a type tag.

- **Single source of truth.** Where a typed field already holds the fact, the tag is derived from it and cannot be authored separately. This covers damage type, danger, creature kind, affinity and human age. If the older `kind` field in [35 §8](35-items-crafting-recipe-catalog.md) and Use tags overlap, the first Use tag fills `kind`.
- **Implicit defaults.** A definition that leaves Rarity out is `rarity.common`.
- **Harvesting.** Only traits marked transferable in the registry pass from a node to what it yields. In the first loop that is `trait.mana_dense`. Tree age does not pass on.
- **Crafting.** Input instance tags do not pass to the output unless the recipe says so.
- **Stacking.** Two stacks merge only if their instance tags match, along with the existing conditions.

## 3. Registry

Family count: 22. Tag count: 170, of which 146 are used in the first loop and 24 are reserved for later content. A reserved tag is defined now so later work reuses it. First-loop content may not reference one except in an example.

| Family | Prefix | Tags | Of which later | Storage |
| --- | --- | --- | --- | --- |
| Discipline | `disc.` | 3 | 0 | Type |
| Role | `role.` | 10 | 0 | Type |
| Form | `form.` | 17 | 0 | Type |
| Element | `elem.` | 4 | 0 | Type |
| Damage | `dmg.` | 5 | 0 | Type |
| Material | `mat.` | 16 | 6 | Type |
| Use | `use.` | 25 | 0 | Type |
| Origin | `origin.` | 3 | 0 | Type |
| Feature | `feat.` | 8 | 0 | Type |
| Age | `age.` | 6 | 0 | Instance |
| Biome | `biome.` | 13 | 6 | Type |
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
| Condition | `cond.` | 11 | 2 | Type |
| **Total** | 22 families | 170 | 24 | |

ID format is `<family>.<name>`: lowercase ASCII letters, digits and underscores, at most 32 characters. Family prefixes never overlap content ID prefixes such as `item.`, `site.`, `habitat.` or `status.`. The four innate social traits in the spec therefore use `persona.*`; they are personality choices with their own effects, not tags.

### 3.1 Discipline

- **Purpose:** Where a practice draws its strength: trained body and arms (martial), care of living things, bonds and mending (spiritual), or shaped magic and Runes (arcane). Spiritual describes a kind of practice. It implies no deity and says nothing about what the Great System is.
- **ID format:** `disc.<name>`, for example `disc.martial`.
- **Carried by:** Paths, skills, proficiencies, Runes, Rituals, titles, perks, recipes, items, creatures, NPCs, world objects.
- **Storage:** Type. **How many:** 0 or more. Plain everyday work such as ordinary trading carries none.
- **Consumed by:** Path prerequisites and later Class scoring; synergies; filters on Paths, skills and recipes.

| Tag | Used by |
| --- | --- |
| `disc.martial` | Filter for arms training; later martial synergies |
| `disc.spiritual` | Mending and calming filter; later prerequisites for Paths of care and living bonds |
| `disc.arcane` | Magical-act filter and later arcane prerequisites |

### 3.2 Role

- **Purpose:** What an activity is for.
- **ID format:** `role.<name>`, for example `role.combat`.
- **Carried by:** Paths, skills, proficiencies, Runes, Rituals, titles, perks, recipes, NPCs, groups, quests.
- **Storage:** Type (an NPC's comes from their job). **How many:** 1 or more on each Path and skill. A Path has exactly one of `combat` and `noncombat`; the rest add detail.
- **Consumed by:** NPC stat spreads; understudy choice; Class scoring; filters.

| Tag | Used by |
| --- | --- |
| `role.combat` | Fighter stat spread; Paths and quest filters |
| `role.noncombat` | Paths and skill filter |
| `role.production` | Picks producer-type Paths for generated workers; recipe filter |
| `role.management` | Organizer filter and understudy matching |
| `role.gathering` | Decides which harvested goods feed gathering perks; Paths filter |
| `role.social` | Quest and Paths filter |
| `role.support` | Companion AI finds helpful skills; filter |
| `role.exploration` | Observe and discover filter; understudy matching |
| `role.stealth` | Hunter Class scoring |
| `role.defense` | Warden Class scoring; companion AI finds protective skills |

### 3.3 Form

- **Purpose:** The particular technique or style. It carries the narrow tags R01 uses for Class scoring and merges.
- **ID format:** `form.<name>`, for example `form.bow`.
- **Carried by:** Paths, skills, proficiencies, Runes, Rituals, titles, perks, recipes, NPCs.
- **Storage:** Type. **How many:** 0 or more
- **Consumed by:** Class scoring; R01 §8.3 merge recipes; perk targets; AI choice of action.

| Tag | Used by |
| --- | --- |
| `form.bow` | Hunter Class scoring |
| `form.melee` | Close Guard counts melee hits |
| `form.ranged` | Keep distance stance prefers these actions |
| `form.hunt` | Hunter Class scoring |
| `form.track` | Hunter Class scoring |
| `form.observe` | Observe actions; Trailwise steps |
| `form.trap` | Placed-trap handling |
| `form.control` | AI does not repeat control on a target already stopped |
| `form.ward` | Overlap check for protective magic |
| `form.party` | Warden Class scoring |
| `form.solo` | Lone bonuses; Paths filter |
| `form.build` | Warden Class scoring; building-speed bonuses |
| `form.farm` | Fieldkeeper steps |
| `form.trade` | Trader stat spread and steps; People filter |
| `form.treat` | Treatment perks such as Steady Hands |
| `form.inscribe` | Inscription practice; later Runewright prerequisites |
| `form.rite` | Ritual prerequisites and filter |

### 3.4 Element

- **Purpose:** One element for each of R33's four affinities. There are no separate fire, frost, light or storm elements.
- **ID format:** `elem.<name>`, for example `elem.cinderwake`.
- **Carried by:** Skills, Runes, Rituals, Paths, items, creatures, NPCs and characters, world objects, locations, status effects.
- **Storage:** Type. On a character, derived from the saved affinity.. **How many:** 0 or 1. Untagged means no element.
- **Consumed by:** Affinity gating; mapping to damage type; later resistances and reactions.

| Tag | Used by |
| --- | --- |
| `elem.cinderwake` | (warmth, light, fire) Gates Cinderwake magic; harms as Heat |
| `elem.merewake` | (water, soothing) Gates Merewake magic; harms as Flow; later puts out Burning |
| `elem.loamwake` | (stone, roots, protection) Gates Loamwake magic; harmful effects deal Flow |
| `elem.galevane` | (air, pushing) Gates Galevane magic; harms as Flow; later clears steam |

### 3.5 Damage

- **Purpose:** The damage types of R34.
- **ID format:** `dmg.<name>`, for example `dmg.cut`.
- **Carried by:** Weapons, skills, creature attacks.
- **Storage:** Type, derived from the attack's damage field. **How many:** Exactly 1 per damaging attack
- **Consumed by:** Armor percentage; inventory and creature filters.

| Tag | Used by |
| --- | --- |
| `dmg.cut` | 100% Armor; can carry the Cut status |
| `dmg.pierce` | 90% Armor |
| `dmg.blunt` | 80% Armor |
| `dmg.heat` | 75% Armor plus Ward |
| `dmg.flow` | 75% Armor plus Ward |

### 3.6 Material

- **Purpose:** What something is made of. These are the substitution groups.
- **ID format:** `mat.<name>`, for example `mat.wood`.
- **Carried by:** Items, world objects, structures.
- **Storage:** Type. **How many:** Usually 1–2. Required on materials.
- **Consumed by:** Recipe inputs; repair; creature diets; prices.

| Tag | Used by |
| --- | --- |
| `mat.wood` | Any-wood inputs, repair, Ritual fuel and campfires |
| `mat.stone` | Stone inputs and Inscription |
| `mat.fiber` | Fiber inputs and clothing repair |
| `mat.cord` | Binding inputs |
| `mat.herb` | Poultice inputs; herbalists' buying |
| `mat.hide` | Hide inputs; bedroll repair |
| `mat.leather` | Leather inputs |
| `mat.produce` | Deer diet and berry inputs |
| `mat.meat` | Hound diet; roast inputs |
| `mat.catch` | Fish and other landed catch; roast inputs |
| `mat.grain` *(later)* | Later food inputs and trade |
| `mat.ore` *(later)* | Later smelting |
| `mat.metal` *(later)* | Later forged inputs and repair |
| `mat.clay` *(later)* | Later kiln inputs |
| `mat.cloth` *(later)* | Later tailoring and repair |
| `mat.crystal` *(later)* | Later resonant inputs |

### 3.7 Use

- **Purpose:** What an item or fixture is for.
- **ID format:** `use.<name>`, for example `use.raw`.
- **Carried by:** Items, structures, fixtures (recipes inherit their output's tags).
- **Storage:** Type. **How many:** 1 or more on every item
- **Consumed by:** Inventory filters; wipe pack; prices; merchants; Rune targets; tool matching; auto-eat.

| Tag | Used by |
| --- | --- |
| `use.raw` | Unworked material; left in the wipe pack |
| `use.part` | Worked component; left in the wipe pack |
| `use.goods` | Sold only; left in the wipe pack |
| `use.food` | Kept after a wipe; winter price |
| `use.meal` | Gives Well Fed; counts for Trail Cook |
| `use.medicine` | Herbalists buy it; kept after a wipe |
| `use.weapon` | Weapon filter |
| `use.ammo` | Arrow recovery; stack of 50 |
| `use.armor` | Target for the Keeping Rune |
| `use.shield` | Target for the Keeping Rune; 70% block |
| `use.clothing` | Outer-layer filter |
| `use.relic` | Quest item: cannot be sold, dropped or crafted with |
| `use.kit` | Reusable camp gear filter |
| `use.bench` | Any station with it serves Bench recipes |
| `use.fire` | Any station with it serves Fire recipes |
| `use.light` | Removes the night or fog detection penalty nearby |
| `use.text` | Carries Rune knowledge |
| `use.storage` | Holds stored goods |
| `use.shelter` | Counts as sheltered camp |
| `use.tool` | Target for the Reading Rune |
| `use.cutter` | Speeds fiber cutting |
| `use.chopper` | Speeds wood cutting |
| `use.miner` | Speeds stone gathering |
| `use.rod` | Required to fish |
| `use.hammer` | Speeds building and repair |

### 3.8 Origin

- **Purpose:** Whether a thing grew naturally, was made by present-day hands, or remains from the Concord.
- **ID format:** `origin.<name>`, for example `origin.nature`.
- **Carried by:** World objects, structures, items, creatures, locations.
- **Storage:** Type. **How many:** Exactly 1 on world objects and structures; optional elsewhere
- **Consumed by:** Foraging; property checks; magical traces.

| Tag | Used by |
| --- | --- |
| `origin.nature` | Forage role gathers only from these |
| `origin.built` | Repair and property handling |
| `origin.concord` | Reading Rune shows traces on these |

### 3.9 Feature

- **Purpose:** The physical form of a world object.
- **ID format:** `feat.<name>`, for example `feat.tree`.
- **Carried by:** World objects.
- **Storage:** Type. **How many:** Exactly 1
- **Consumed by:** Regrowth; Bushcraft steps; spacing in generation.

| Tag | Used by |
| --- | --- |
| `feat.tree` | Regrows after 7 days; wood steps |
| `feat.plant` | Regains 2 charges a day; plant steps |
| `feat.rock` | Stone handling; no regrowth unless its definition gives some |
| `feat.shoal` | Fishing handling |
| `feat.blockade` | Clearable roadblock handling; does not regrow |
| `feat.device` | Inspectable mechanism or marked object |
| `feat.marker` | Orientation object |
| `feat.cache` | First opening earns Loot practice |

### 3.10 Age

- **Purpose:** Stage of life of one instance. Trees use the three stages the owner named. People use their own three stages from the life clock, because the rules that read them differ.
- **ID format:** `age.<name>`, for example `age.young`.
- **Carried by:** Trees (later other objects); characters.
- **Storage:** Instance. **How many:** Exactly 1 of the applicable three
- **Consumed by:** Placement and harvesting for trees; recruitment, combat and succession rules for people.

| Tag | Used by |
| --- | --- |
| `age.young` | Trees in their growing years, the usual stage in ordinary woods. Standard harvest |
| `age.old` | Long-established trees, commoner near groves. Slow to fell, richer harvest |
| `age.ancient` | Remnant trees of Ancient Forest. Observed rather than felled |
| `age.child` | People under 18. Cannot fight, be recruited or be targeted |
| `age.adult` | People aged 18–49. May work and be recruited |
| `age.elder` | People 50 and over. Same rights as adults; drives late-life notices |

### 3.11 Biome

- **Purpose:** Local landscape, following R31.
- **ID format:** `biome.<name>`, for example `biome.forest`.
- **Carried by:** Cells, locations, regions, habitats, creatures, world objects.
- **Storage:** Type. A placed object inherits its cell's biome.. **How many:** 1 per cell; 1 or more on regions, creatures and object types
- **Consumed by:** Generation and spawning; map filters.

| Tag | Used by |
| --- | --- |
| `biome.forest` | Trees and deer |
| `biome.ancient_forest` | Ancient trees; higher mana-dense chance |
| `biome.meadow` | Berries and herbs |
| `biome.coast` | Shore stones |
| `biome.riverbank` | Fishing spots and fiber |
| `biome.gully` | Stone and hounds |
| `biome.farmland` | Domestic animals; no wild nodes |
| `biome.hills` *(later)* | Later Hollenreach placement |
| `biome.wetland` *(later)* | Later Weylmere placement |
| `biome.upland` *(later)* | Later high plateau and mountain placement |
| `biome.badlands` *(later)* | Later Orvane placement |
| `biome.tundra` *(later)* | Later Kestrow placement |
| `biome.volcanic` *(later)* | Later volcanic pockets |

### 3.12 Climate

- **Purpose:** A region's weather profile in R31.
- **ID format:** `climate.<name>`, for example `climate.temperate`.
- **Carried by:** Regions.
- **Storage:** Type. **How many:** Exactly 1
- **Consumed by:** Picks the weather table.

| Tag | Used by |
| --- | --- |
| `climate.temperate` | Temperate weather table |
| `climate.marsh` *(later)* | Fen weather table |
| `climate.cold` *(later)* | Cold weather table |
| `climate.dry` *(later)* | Dry weather table |

### 3.13 Place

- **Purpose:** The kind of site a location is.
- **ID format:** `place.<name>`, for example `place.settlement`.
- **Carried by:** Locations, regions.
- **Storage:** Type. **How many:** 1–2 per location
- **Consumed by:** Event placement; building limits; map filter.

| Tag | Used by |
| --- | --- |
| `place.settlement` | Settlement rules; no stranded-traveller event |
| `place.campsite` | Camp and wake-up filter |
| `place.holdings` | Held land: no player building |
| `place.wilds` | Open land: events and building allowed |
| `place.ruin` | Discovery and lore placement |
| `place.vault` | Rules for an enclosed interior |
| `place.lookout` | Reveals nearby cells |
| `place.roadside` | Roadside events |
| `place.anomaly` | Target for calming Rituals |

### 3.14 Danger

- **Purpose:** Threat level of an area.
- **ID format:** `danger.<name>`, for example `danger.low`.
- **Carried by:** Regions, locations, cells.
- **Storage:** Type, derived from the danger field. **How many:** Exactly 1
- **Consumed by:** Soft gates (D9) and enemy scaling.

| Tag | Used by |
| --- | --- |
| `danger.low` | Standard enemies |
| `danger.moderate` | 1.2× Health and 1.1× damage |
| `danger.high` *(later)* | Later: 1.4× Health and 1.2× damage (R34) |
| `danger.severe` *(later)* | Later scaling for the hardest regions in R31 |

### 3.15 Rarity

- **Purpose:** How seldom something occurs. It is separate from supply tier, danger and workmanship.
- **ID format:** `rarity.<name>`, for example `rarity.common`.
- **Carried by:** Items, creatures, world objects, Paths.
- **Storage:** Type, unless a later rule derives it. **How many:** Exactly 1. Left implicit on common things.
- **Consumed by:** Generation weights and sorting.

| Tag | Used by |
| --- | --- |
| `rarity.common` | Full generation weight |
| `rarity.uncommon` | Reduced generation weight; sorts above common |
| `rarity.rare` | Low generation weight; marks rare Paths later |

### 3.16 Trait

- **Purpose:** A notable property that only some copies of a thing have.
- **ID format:** `trait.<name>`, for example `trait.mana_dense`.
- **Carried by:** World objects, items, creatures.
- **Storage:** Instance. **How many:** 0–2 stored per instance
- **Consumed by:** Recipe inputs and bonuses; prices; later resistances.

| Tag | Used by |
| --- | --- |
| `trait.mana_dense` | Rare. Passes to harvested material, raises its value, extends Camp Ward |
| `trait.sturdy` *(later)* | Later: tougher material for sturdier results |
| `trait.warded` *(later)* | Later: carries Ward against Heat and Flow |

### 3.17 Creature kind

- **Purpose:** The broad body type of a being.
- **ID format:** `kind.<name>`, for example `kind.beast`.
- **Carried by:** Creatures, characters.
- **Storage:** Type, derived from species or character kind. **How many:** Exactly 1
- **Consumed by:** Bonuses against a kind; how defeat ends.

| Tag | Used by |
| --- | --- |
| `kind.beast` | Keen Quarry's bonus; Beast Dismantle |
| `kind.person` | Surrenders in place of defeat |
| `kind.bird` *(later)* | Later flying behavior |

### 3.18 Ecology

- **Purpose:** A creature's part in its habitat (R28).
- **ID format:** `eco.<name>`, for example `eco.prey`.
- **Carried by:** Creatures.
- **Storage:** Type. **How many:** Exactly 1
- **Consumed by:** Wild behavior and hunting targets.

| Tag | Used by |
| --- | --- |
| `eco.prey` | Flees; target of predators |
| `eco.predator` | Hunts prey; supplies hound events |
| `eco.sentinel` | Holds ground and warns (R28's territorial guardian) |
| `eco.domestic` | Belongs to someone; cannot be attacked |
| `eco.forager` *(later)* | Later R28 scavenger behavior |

### 3.19 Bond

- **Purpose:** What a creature can do as a companion.
- **ID format:** `bond.<name>`, for example `bond.tameable`.
- **Carried by:** Creatures.
- **Storage:** Type. **How many:** 0 or more. Without `tameable` a creature cannot be tamed.
- **Consumed by:** Taming, orders and the encounter budget (D37).

| Tag | Used by |
| --- | --- |
| `bond.tameable` | Taming is offered |
| `bond.carrier` | Carry order |
| `bond.brawler` | Guard order; adds 0.5 to the budget while guarding |
| `bond.mount` *(later)* | Riding in F1 |

### 3.20 Civic

- **Purpose:** The public function attached to a job or group.
- **ID format:** `civic.<name>`, for example `civic.vendor`.
- **Carried by:** NPCs, groups.
- **Storage:** Type, from the job or group. **How many:** 0–2
- **Consumed by:** Service cover by understudies; hostility; People filter.

| Tag | Used by |
| --- | --- |
| `civic.vendor` | Trades in opening hours and is covered by an understudy |
| `civic.healer` | Offers healer visits |
| `civic.officer` | Receives reports and settles cases |
| `civic.speaker` | Speaks for a group |
| `civic.outlaw` | Can start hostile |

### 3.21 Errand

- **Purpose:** The kind of quest or event.
- **ID format:** `errand.<name>`, for example `errand.main`.
- **Carried by:** Quests, quest templates, events.
- **Storage:** Type. **How many:** 1–3
- **Consumed by:** Storyteller weighting; completion count; Journal filter.

| Tag | Used by |
| --- | --- |
| `errand.main` | Main arc filter |
| `errand.side` | Counts toward the two required side quests |
| `errand.generated` | Tied to a real event and can expire |
| `errand.supply` | Goods to hand over |
| `errand.retrieve` | Something to bring back |
| `errand.parley` | Has a spoken resolution |
| `errand.threat` | Multiplied by the hostile weight |
| `errand.mishap` | Unweighted by hostility; Journal and notice filter |
| `errand.encounter` | Roadside meeting; notice filter |

### 3.22 Condition

- **Purpose:** Groups of status effects.
- **ID format:** `cond.<name>`, for example `cond.boon`.
- **Carried by:** Status effects, wounds, injuries.
- **Storage:** Type. **How many:** 1–3
- **Consumed by:** Status cap, resistance stat and cures.

| Tag | Used by |
| --- | --- |
| `cond.boon` | Helpful effect |
| `cond.bane` | Harmful effect; timed combat banes count toward the cap of 3 |
| `cond.linger` | Deals damage over time |
| `cond.hinder` | Slows movement or actions; status filter |
| `cond.stop` | Prevents action; followed by immunity |
| `cond.body` | Resisted by CON |
| `cond.need` | Caused by hunger or Fatigue |
| `cond.wound` | Ordinary wound treatment |
| `cond.lasting` | Lasting-injury treatment |
| `cond.mind` *(later)* | Later: resisted by WIL |
| `cond.taint` *(later)* | Later: resisted by WIS |

### Notes on particular families

- **Element.** Each element is the in-world element of one affinity in [33 — Runes, Rituals and magic](33-runes-rituals-magic-system.md). A candidate for a cold, light or healing effect belongs to the nearest of the four: light with Cinderwake, cold or soothing with Merewake. Harmful Cinderwake effects deal Heat and the other three deal Flow ([34](34-stats-combat-formulas-balance.md)). The first loop adds no elemental resistances.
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
| fire | `elem.cinderwake` |
| earth | `elem.loamwake` |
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
| `self` | the character's own tags | `elem.merewake` |
| `place` | tags of the location where the action happens | Inside `biome.ancient_forest` |

- Prerequisites combine with all-of or any-of. Dormant and completed Paths count toward `paths`.
- An action event exposes the tags of the ability or recipe used, the target, and any item gained or used. `action` narrows the event kind.
- Unlock counters for tag `actions` are stored per unlock rule, not per tag.
- Tag prerequisites may gate later content only. The eight canon Paths, everyday farming and trade, and every required quest step must stay open without a particular element or trait. Class candidates are filtered first, then scored (R33).
- Class Paths still advance on Insight alone. Tags never grant proficiency levels, Insight or Leadership.
- A synergy is a perk or bonus whose target is a query, for example "+5% speed on `form.build` work". The Paths screen shows which active Paths share tags with the equipped Class ([07](07-progression-pacing-economy.md)).

### 4.4 Other consumers

- **Spawning.** A generated object or creature may appear where its Biome tags include the cell's biome. Habitat tables still set the numbers in the first loop. Instance traits roll from a table keyed by biome, using an independent seeded stream.
- **AI preferences.** Diets, prey choice, and skill choice by role are queries. They advise the existing priority order and do not override it.
- **Damage and resistance.** Later gear and creatures may adjust damage through a query over `elem.*` and `dmg.*`, inside R34's limits. D44 still decides whether a directly controlled strike hits.
- **Filters.** Lists offer chips for the families relevant to that screen. Chips in one family combine as `any`; different families combine as `all`. Filters show display names with an icon or word, never color alone. They work by controller without typing.

## 5. Saving (R41)

Follow [41 §5](41-data-schemas-save-format.md#5-datastore-budget-q4--estimates-to-validate). Its estimates use uncompressed JSON, 0.2 KB per changed cell, and an inline limit below 400 KB.

- Type, inherited and derived tags cost **0 bytes** per save.
- Seed-generated instance tags cost **0 bytes** until changed. A felled tree that regrows as the same type needs no tag data beyond its existing regrowth delta.
- Acquired or changed instance tags go in one optional field on the existing record, `tg`, holding stable string IDs: `"tg":["trait.mana_dense"]`. Leave the field out when empty. At most **2** are stored per record.
- Stored IDs remain strings, as 02 requires. Integer codes are a fallback only if measurement demands it, and would need a fixed, append-only table.
- One stored tag costs about 25 bytes. In the first loop each such tree yields one unit per growth cycle. An allowance of 200 tagged records × 60 bytes, enough to cover a split stack, is **12 KB** and raises the spec's 159 KB estimate to 171 KB, inside its 200 KB target. Mana-dense wood grows only while fewer than 200 units exist in the world, so hoarding cannot exceed that allowance.
- In R41's larger stages the same per-record cost applies. Later traits that could sit on thousands of records, such as one per tree in 2,000 cells, must be generated or derived. Storing two tags on 5,000 trees would add roughly 200 KB.
- Do not add region, cell or cohort-wide tags one object at a time; record them once at that level.
- Retired instance tags in a save are mapped through the registry's alias table during load. An unknown tag fails validation and the save is left untouched, as R41 requires for incompatible data.
- The root `content` version covers the registry, so no separate field is needed.

At runtime, type tags are interned and indexed once at load from tag to definitions. Queries on hot paths, such as combat, resolve against that index.

## 6. Governance

**Registry row:** `id`, `family`, `label_key`, `definition`, `carriers`, `source` (type or instance), `consumers` (rule IDs, or `filter:<screen>`), `availability` (active, reserved, retired), `transferable`, `since` (content version), `replaced_by`.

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
- Do not repeat another family's meaning. Where two look close, `role.production` is making things, `form.build` is construction, `use.medicine` is an item and `form.treat` is the act.

**Permanence**
- Never rename or reuse an ID. The display label and wording may change if the meaning holds.
- To retire a tag, mark it retired, name a replacement when there is one, and keep the alias for as long as old saves or data can mention it. Retired IDs stay in the registry.
- Tags are flat. There is no parent hierarchy beyond the family.

**Automatic checks** fail the build on an unknown tag, a tag on a disallowed entity type, a broken cardinality rule, an untagged definition, an active tag without a consumer, a negated or duplicate ID, a deleted ID, or an input query nothing can satisfy.

## 7. Worked examples

**An oak tree.**
```json
{ "id": "node.tree", "label": "Oak", "tags": ["origin.nature", "feat.tree", "mat.wood", "biome.forest", "biome.ancient_forest", "rarity.common"], "yields": "item.wood" }
```
The world seed gives the oak at cell (11, 5), node 3, the instance tags `age.old` and `trait.mana_dense`. It also inherits `biome.forest` from the cell. It matches `all: [feat.tree, trait.mana_dense]`. Until someone touches it the save holds nothing for it. The first unit gathered becomes a stack of `item.wood` with `"tg":["trait.mana_dense"]`, and the cell stores that tree's normal charge delta.

**An arcane Path** (illustration of R33's later Runewright; not first-loop content).
```json
{ "id": "path.runewright.basic", "tags": ["disc.arcane", "role.noncombat", "role.production", "form.inscribe", "form.build"],
  "unlock": { "allOf": [
    { "from": "actions", "match": { "all": ["form.inscribe"] }, "need": 3 },
    { "from": "actions", "action": "gather", "match": { "all": ["mat.stone", "use.raw"] }, "need": 5 } ] } }
```
The counts are illustrative. Because universal Runes exist, this Profession Path needs no `elem` tag. A later Merewake Mender would instead require `{ "from": "self", "match": { "all": ["elem.merewake"] } }` alongside its Class requirement.

**A recipe.**
```json
{ "id": "recipe.herbal_poultice", "tags": ["disc.spiritual", "role.production", "role.support", "form.treat"],
  "inputs": [ { "item": "item.bandage", "n": 1 }, { "match": { "all": ["mat.herb", "use.raw"] }, "n": 1 } ],
  "station": "station.hands", "out": "item.herbal_poultice" }
```
In the first loop only field herb matches. A later marsh herb with the same two tags would work without editing the recipe. A later "warded staff" could ask for `{ "match": { "all": ["mat.wood", "use.raw", "trait.mana_dense"] }, "n": 2 }`.

**A creature.**
```json
{ "id": "creature.greyroot_hound", "tags": ["eco.predator", "bond.tameable", "bond.brawler", "biome.forest", "biome.gully", "rarity.common"],
  "diet": { "all": ["mat.meat"], "none": ["use.meal"] }, "hunts": { "all": ["eco.prey"] } }
```
`kind.beast` and `dmg.cut` are derived from its species and attack. In the world, a predator looks for `eco.prey`, `bond.tameable` offers taming, and `bond.brawler` with the Guard order adds 0.5 to the encounter budget. Nothing extra is saved for a tamed hound.

## 8. First-loop assignments

Notation: `disc: arcane, spiritual` means `disc.arcane` and `disc.spiritual`. Derived tags are written out here for review. The same assignments appear beside the content in [spec §4](../design/first-loop-spec.md).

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
| `skill.warmth_flick` | `disc: arcane`; `role: combat`; `form: ranged`; `elem: cinderwake`; `dmg: heat` |
| `skill.dawn_thread` | `disc: arcane, spiritual`; `role: combat, support`; `form: ranged`; `elem: merewake`; `dmg: flow` |
| `skill.root_shield` | `disc: arcane`; `role: defense, support`; `form: ward`; `elem: loamwake` |
| `skill.side_gust` | `disc: arcane`; `role: combat`; `form: ranged, control`; `elem: galevane` |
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
| `node.berry_bush` | `origin: nature`; `feat: plant`; `mat: produce`; `biome: meadow, forest`; `rarity: common` |
| `node.fiber_plant` | `origin: nature`; `feat: plant`; `mat: fiber`; `biome: riverbank, meadow`; `rarity: common` |
| `node.field_herb` | `origin: nature`; `feat: plant`; `mat: herb`; `biome: riverbank, meadow`; `rarity: uncommon` |
| `node.tree` | `origin: nature`; `feat: tree`; `mat: wood`; `biome: forest, ancient_forest`; `rarity: common` |
| `node.tree_alder` | `origin: nature`; `feat: tree`; `mat: wood`; `biome: riverbank, coast`; `rarity: common` |
| `node.fallen_tree` | `origin: nature`; `feat: blockade`; `mat: wood`; `rarity: common` |
| `node.stone_deposit` | `origin: nature`; `feat: rock`; `mat: stone`; `biome: gully, forest`; `rarity: common` |
| `node.shore_stones` | `origin: nature`; `feat: rock`; `mat: stone`; `biome: coast`; `rarity: common` |
| `node.fishing_spot` | `origin: nature`; `feat: shoal`; `mat: catch`; `biome: riverbank, coast`; `rarity: common` |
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
| `creature.fernback_deer` | `kind: beast`; `eco: prey`; `bond: tameable, carrier`; `biome: forest, meadow, riverbank`; `rarity: common` |
| `creature.greyroot_hound` | `kind: beast`; `eco: predator`; `bond: tameable, brawler`; `dmg: cut`; `biome: forest, gully`; `rarity: common` |
| `creature.greyroot_hound_weak` | `kind: beast`; `eco: predator`; `dmg: cut`; `biome: forest`; `rarity: common` |
| `creature.mossbell` | `kind: beast`; `eco: sentinel`; `dmg: blunt`; `biome: forest`; `rarity: rare` |
| `creature.hearth_sheep` | `kind: beast`; `eco: domestic`; `biome: farmland`; `rarity: common` |
| `tpl.npc.barkcutter` | `kind: person`; `disc: martial`; `role: combat`; `form: melee`; `civic: outlaw` |

### 8.11 Quests and events
A cargo loss caused by theft gains `errand.threat` on that instance.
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

### 8.12 Status effects
| Status | Tags |
| --- | --- |
| `status.cut` | `cond: bane, linger, body` |
| `status.slowed` | `cond: bane, hinder, body` |
| `status.stunned` | `cond: bane, stop, body` |
| `status.marked` | `cond: bane` |
| `status.braced` | `cond: boon` |
| `status.rallied` | `cond: boon` |
| `status.shielded` | `cond: boon`; `elem: loamwake` |
| `status.ward` | `cond: boon` |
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

## 9. Open points
- Whether later content should add Paths devoted wholly to `disc.spiritual`. None is designed yet.
