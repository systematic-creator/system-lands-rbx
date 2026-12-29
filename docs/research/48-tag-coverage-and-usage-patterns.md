# 48 — Tag coverage and usage patterns

**Target file:** `docs/research/48-tag-coverage-and-usage-patterns.md`
**Scope:** System Lands (RBX) only.
**Status:** **This entire report is a proposal pending owner sign-off.** Every new name, tag, rule, and number in it is a **proposal** pending owner sign-off.

**Versions read.** Main of system-lands-rbx at `efc353d`, including the merged audit 44 and its resolution log 44a. The open PR #14 branch `design/first-loop-spec` at `b35fb4c` supplied the vision, outline, [first-loop spec](https://github.com/systematic-creator/system-lands-rbx/blob/b35fb4ca92c24d86470802dea160c8f027613e50/docs/design/first-loop-spec.md), and the draft registry [45](https://github.com/systematic-creator/system-lands-rbx/blob/b35fb4ca92c24d86470802dea160c8f027613e50/docs/research/45-universal-tag-registry.md). That branch now records owner decisions 1–47 in vision §5. Sections below marked **verified** summarize external sources; all other design statements are **proposals**.

## 1. Basis

**Verified from System Lands documents:** decision 43 requires one master registry with stable IDs, at least one rule or filter for every tag, type tags stored once, and instance tags saved per object. [45](https://github.com/systematic-creator/system-lands-rbx/blob/b35fb4ca92c24d86470802dea160c8f027613e50/docs/research/45-universal-tag-registry.md) §3 proposes 22 families and 170 tags. The catalog below reuses those tags wherever possible. IDs marked **new** are proposed additions.

**Verified external examples:** Minecraft lets one recipe refer to a tag that includes many items ([Minecraft Wiki](https://minecraft.wiki/w/Tag_%28Java_Edition%29)). RimWorld recipes accept material categories, and the chosen material affects the result ([RimWorld Wiki](https://www.rimworldwiki.com/wiki/Stuff)). Kenshi personality tags influence dialogue and some recruitment ([Kenshi Wiki](https://kenshi.wiki/personality)).

## 2. Entity catalog — proposal

"Derived" means the tag is calculated from another saved field and is not saved a second time, as in 45 §2.

| # | Entity type | Type tags | Saved per instance or derived | Stage |
| --- | --- | --- | --- | --- |
| E01 | Paths, including Class and Profession Paths | `disc.martial`, `role.combat`, `form.bow` | A character saves which Paths it holds; no copied Path tags | First loop |
| E02 | Skills and perks | `form.melee`, `elem.fire`, `role.support` | None in the first loop; later an evolved skill may gain a defined tag | First loop |
| E03 | Proficiencies | `role.gathering`, `form.inscribe` | Derived proficiency practice stays numeric | First loop |
| E04 | Classes (records separate from Class Paths) | `form.hunt`, `role.defense` | None; preserve alias mappings from 45 §3 | First loop |
| E05 | Items and equipment | `use.weapon`, `use.medicine`, `mat.wood`, `rarity.common` | `trait.mana_dense`; later `trait.seasoned` (new), gained through long use | First loop |
| E06 | Materials | `mat.stone`, `mat.herb`, `use.raw` | Same transferable traits as items | First loop |
| E07 | Recipes | `role.production`, `disc.spiritual`, `form.treat` | None | First loop |
| E08 | Runes | `disc.arcane`, `form.inscribe` | An inscribed item records its Rune in its existing field | First loop |
| E09 | Rituals | `disc.arcane`, `form.rite`, `elem.water` | Active Ritual state remains in existing saved fields | First loop |
| E10 | Creatures | `kind.beast`, `eco.prey`, `bond.tameable`, `biome.forest` | Tamed state derived from bond records; injury tags from saved wounds | First loop |
| E11 | Mounts | `bond.mount`, `bond.carrier` | Shared creature slot (decision 37) | Later, mounted phase |
| E12 | NPCs and player character | `kind.person`, job tags such as `civic.healer` | `age.child`, `age.adult`, `age.elder`, derived from saved age; job change updates derived tags | First loop |
| E13 | Families and households | `role.social` | Lineage and membership stay in lineage records | First loop |
| E14 | Clans and houses | `role.management`, `role.production` | None; founding a new house uses a chosen role | First loop |
| E15 | Factions | `role.exploration`, `civic.outlaw` | Standing stays in faction records | First loop |
| E16 | Cultures | Shared preference records keyed by culture ID; tags such as `role.gathering` | No new trait implying ancestry (decision 29) | Later |
| E17 | Structures and workstations | `origin.built`, `use.bench`, `use.shelter` | Damage state derived from saved structure state | First loop |
| E18 | World objects: trees, plants, rocks, caches, devices | `origin.nature`, `feat.tree`, `mat.wood` | Age and `trait.mana_dense` from seed; saved only when changed | First loop |
| E19 | Generated cells and habitats | `biome.forest`, `biome.riverbank` | Current biome if an anomaly changes it later | First loop |
| E20 | Biomes | `biome.meadow` | None | First loop |
| E21 | Regions | `climate.temperate`, `danger.low` | None | First loop |
| E22 | Anomalies | `place.anomaly` | Proposed `anom.corruption`, `anom.glitch` (new), stored once on the anomaly | First loop for the existing Anomaly place; subtypes later |
| E23 | Weather and seasons | Proposed `env.rain`, `env.fog`, `env.winter` (new) | Derived from the shared clock and weather | Later; first loop keeps typed weather fields |
| E24 | Quests | `errand.main`, `errand.retrieve` | `errand.threat` on a cargo loss caused by theft | First loop |
| E25 | World events | `errand.mishap`, `errand.encounter` | Same cause-based change as quests | First loop |
| E26 | Status effects, wounds, and injuries | `cond.boon`, `cond.wound`, `cond.lasting` | Derived from existing active conditions | First loop |
| E27 | Titles | `role.exploration`, `form.solo` | None; character stores earned title IDs | First loop |
| E28 | Businesses | `role.management`, `role.production`, `form.trade` | Business focus chosen by its owner | Later |
| E29 | Colonies and defenses | `place.settlement`, `role.defense` | Growth stage derived from settlement record | Later |
| E30 | Vehicles, carts, and caravans | `bond.carrier` or a proposed shared transport tag | Cargo remains physical inventory | Later |
| E31 | Lore entries and discoveries | `origin.concord`, `use.text` | Discovery saved as known IDs | First loop, minimal |
| E32 | Crime and legal cases | No tags proposed | Keep witnesses, evidence, and notoriety in law records | Not recommended |
| E33 | Audio and visual presentation cues | Reuse existing material, biome, and condition tags | None | First loop, minimal reuse only |
| E34 | Actions and jobs | `form.build`, `role.gathering` | None; events expose tags from their source | First loop |

## 3. Usage patterns — proposal

| # | Pattern | System Lands example | Stage |
| --- | --- | --- | --- |
| U01 | Prerequisites and Path unlocks | A later Runewright Path checks `form.inscribe` actions. The eight approved starter Paths remain available as in [01 §11](01-unified-path-system.md). | First loop for existing Class scoring; broader prerequisites later |
| U02 | Synergies and set bonuses | An equipped Warden Perk improves `form.build` work. Later, two items sharing a specific set could add a small bonus. | First loop only for existing synergies; sets later |
| U03 | Crafting by tag | A campfire accepts any item with `mat.wood` and `use.raw`, including oak and alder wood. | First loop |
| U04 | Damage, resistance, and elemental interactions | Keep existing damage tags. Later, a Mossbell variant could resist `dmg.blunt`. Direct-control strikes that connect always hit (decision 44); tags may change damage but never turn such a strike into a miss. | First loop for existing damage; resistances later |
| U05 | AI preferences and NPC Paths | Sava Assel prefers building work; a Greyroot hound seeks `eco.prey`. | First loop |
| U06 | Spawning and ecology | Fernback deer appear in cells whose biome matches the deer definition. | First loop |
| U07 | Quest generation | The Missing Cart requests any `use.food` from a real cargo loss. Every generated quest still comes from a real world event (decision 8). | First loop for The Missing Cart; more templates later |
| U08 | Faction and culture preferences | The Valewood Hearth Council gives slightly higher standing for completing quests tagged `role.support` in Valewood. | Later |
| U09 | Economy pricing | Mana-dense wood keeps its existing 1.5× value; healers buy `mat.herb` or `use.medicine`. | First loop for existing rules |
| U10 | UI search and filter | Inventory chips for Medicine, Food, and Wood on phone and Xbox. | First loop |
| U11 | Discovery and lore | Observation reveals `trait.mana_dense`; the Reading Rune shows traces on `origin.concord` objects. | First loop |
| U12 | Titles | Hound Turner keeps its existing bonus against Greyroot hounds under spec §4.9. Title tags filter the title list. A later title could target a broader creature query, with a small situational bonus under decision 6. | First loop for existing titles |
| U13 | Anomalies and mana density | A closing anomaly removes temporary anomaly effects, while preserved corruption remains on an affected tree later. | First loop for existing mana-dense trees; wider spread later |
| U14 | Tag evolution | An axe used for many successful cuts gains `trait.seasoned` (new). | Later |
| U15 | Companion assignment and delegation | Tell a companion to gather unowned `origin.nature` objects, preserving current Forage exclusions. | First loop |
| U16 | Treatment and cleansing | A medicine or later Ritual removes only appropriate `cond.bane` effects. Lasting injuries still follow decisions 12 and 31. | First loop for existing treatment |
| U17 | Business and colony scheduling | A later craft house assigns a worker with `form.build` to construction. | Later |
| U18 | Presentation | Footstep and tool sounds use existing material and biome tags. | First loop, reuse only |
| U19 | Animal diets and taming | Hounds eat `mat.meat` but not prepared meals; only `bond.tameable` creatures can be tamed. | First loop |
| U20 | Stealth and ownership | Keep ownership and stolen status in their existing fields; do not encode secret crimes as public tags. | Not recommended as tags |

## 4. Generated trees — proposal

Use the oak definition in 45 §7 and the existing generation rules in [first-loop spec](https://github.com/systematic-creator/system-lands-rbx/blob/b35fb4ca92c24d86470802dea160c8f027613e50/docs/design/first-loop-spec.md) §3.13.

1. **Type:** `node.tree` stores `origin.nature`, `feat.tree`, `mat.wood`, and allowed biomes `biome.forest` and `biome.ancient_forest` once. An alder uses a different definition with riverbank and coast biomes.
2. **Generation:** the world seed assigns one age: `age.young`, `age.old`, or `age.ancient`. A minority also receive `trait.mana_dense`. The opening route uses young trees with no mana-dense trait.
3. **Location:** the tree stands in a specific cell. Display and query that cell's actual biome as its location, separate from the species' list of allowed biomes.
4. **Aging:** in the first loop, keep ages fixed as generated. Later, derive age from a saved or seeded planting day. A young tree may become old after a long period of simulation time; do not automatically turn trees ancient, and do not advance anything offline (decision 7).
5. **Anomaly:** store an active anomaly once on the area. A tree inside it is affected while the area effect lasts, without writing a tag to every tree. Later, if the anomaly leaves lasting corruption, save one acquired trait on that tree. Use the proposed `trait.discordant`, the same idea proposed for altered objects in [doc 47](47-tag-mechanics-in-litrpg.md). Removing the effect deletes that instance trait.
6. **Harvesting:** each gather action takes one unit. Only the first unit in a growth cycle receives `trait.mana_dense`, under the current spec. Age does not transfer. Ancient trees cannot be felled. A felled tree regrows after 7 days; propose that a regrown tree start as `age.young` only if tree aging is approved, otherwise restore the seed-defined tree. Record a different resulting age as a delta.
7. **Saving:** keep the 45 §5 limit of two stored instance tags per record and the cap of 200 mana-dense units.

## 5. Rankings — proposal

Value and cost are relative design judgments, not measurements. The lists run from highest to lowest value relative to cost.

**First loop, entity types:** E06 Materials; E05 Items; E07 Recipes; E18 World objects; E26 Status effects; E01 Paths; E02 Skills and perks; E10 Creatures; E12 NPCs and player; E24 Quests; E03 Proficiencies; E04 Classes; E08 Runes; E09 Rituals; E19 Cells; E17 Structures; E25 Events; E20 Biomes; E21 Regions; E34 Actions; E27 Titles; E15 Factions; E14 Clans and houses; E13 Families; E22 Anomalies (existing place tag only); E31 Lore; E33 Presentation.

**First loop, usage patterns:** U03 Crafting; U10 UI filters; U06 Spawning; U04 Existing damage; U05 AI; U19 Diets and taming; U11 Discovery; U15 Delegation; U01 Existing Class scoring; U09 Economy; U16 Treatment; U07 Quest generation; U02 Existing synergies; U12 Titles; U13 Existing mana density; U18 Presentation.

**Later builds, entity types, without fixing a build order (decision 40):** E11 Mounts; E23 Weather and seasons; E22 Anomaly subtypes; E28 Businesses; E30 Vehicles and caravans; E29 Colonies; E16 Cultures.

**Later builds, usage patterns, without fixing a build order:** U04 Resistances; U13 Wider anomaly effects; U01 Broader prerequisites; U07 More quest templates; U17 Business and colony scheduling; U08 Faction and culture preferences; U02 Set bonuses; U14 Item evolution.

**Not recommended:** E32 Crime and legal cases as tagged entities; U20 encoding ownership or secret crimes as tags.

The first loop should cover every entity type already assigned in 45 §8. Families, houses, and clans remain present from the start under decision 27; their low tag ranking means only that they need few tags, because lineage records already hold their relationships.

## 6. Risks and limits — proposal

| Risk | Example | Proposed limit |
| --- | --- | --- |
| Crafting loops | Converting tagged materials back and forth for a gain | Keep 45 §4.2's loop validation and physical accounting. Reject any cycle that increases quantity or market value. |
| Losing rare materials | Automatic crafting consumes mana-dense wood | Keep manual selection for trait materials and show a preview before confirming. |
| Runaway synergies | A broad `role.combat` tag activates many bonuses | Count each entity once; preserve the existing +50% additive cap and ×1.25 multiplier cap. |
| Item evolution farming | Repeated trivial actions grant `trait.seasoned` | Count only successful actions under 01's repetition throttle; grant at most one evolved trait per item. |
| Hidden-information leaks | A filter shows which NPC has an unknown affinity, or which item is stolen | Apply filters, sorting, counts, and search only to information the player has learned. Extend the existing rule in spec §3.21, which sends clients only known tags, to counts and sorting. |
| Companion overcollection | Forage takes owned or ancient resources | Check ownership separately and retain existing exclusions. |
| Save growth | Every tree stores anomaly tags | Store shared effects on the area; keep two stored instance tags per record. |
| Readability | A phone card shows a dozen internal IDs | Show up to three relevant tags on a card and the rest in details. Use words and icons, never color alone, and make filters usable with a controller. |
| Progression changes | A broad tag changes Class offers | Keep 45's rule that Class scoring reads only each Class's listed query. |

## 7. Review of the draft registry — proposal

**Missing families or tags**
- Add later an **Anomaly** family distinguishing active corruption and glitches from the single place tag `place.anomaly`. This needs owner approval as a new family.
- Add later an **Environment** family for rain, fog, and seasons only when a rule needs it. The first loop already handles weather through typed fields.
- Add later `trait.discordant` and `trait.seasoned` within Trait. Neither is needed in the first loop.
- Consider a later transport category before adding carts and caravans; first check whether existing tags suffice.
- Doc 45 §1.1 does not list weather, businesses, colonies, titles as separate entity types, or lore entries. Titles currently sit under Ability, which is acceptable; add the other entity types when their content is built.

**Redundant or overlapping tags**
- `use.tool` overlaps the specific tool tags `use.cutter`, `use.chopper`, `use.miner`, `use.rod`, and `use.hammer`. The stone knife carries both `use.tool` and `use.cutter`. Keep both only where a rule needs each, and state that every specific tool also carries `use.tool`.
- `use.food` and `use.meal` are distinct because animal diets exclude meals. Keep both and document the distinction.
- `biome.ancient_forest` is a variant of a forest. Keep it, because it changes generation, but do not imply a parent hierarchy.
- `rarity.common` is an implicit default for items. Keep it for generation weights, and avoid displaying it on every common item.
- `place.anomaly` combines location and anomaly state. Keep it for the first loop.
- `errand.main`, `errand.side`, and `errand.generated` describe quest categories, while other Errand tags describe objectives. Keep them but label the two groups in the interface.

**Tags with weak justification**
- Every tag listed in 45 §3 names at least one consumer, so none is entirely unused on paper. Reserved later tags have no first-loop consumer; keep them unavailable until used.
- `use.weapon`, `use.clothing`, `use.kit`, `feat.marker`, and `errand.main` are listed mainly or only as filters. Keep them if those filters ship; otherwise remove them.
- Several Discipline and Form tags name only later synergies, such as `disc.spiritual`. Keep the three Discipline tags because the owner named them.

**Other changes**
- Separate allowed spawning biomes from an object's actual location, as described in section 4.
- Allow explicit removal of acquired instance traits, for example when an anomaly effect ends. Keep the ban on removing definition tags.
- Add visibility to each registry row so the same rule controls inspection and filters.

**Changes needed in the first-loop spec**
1. §3.3 and §3.13: distinguish allowed biomes from actual cell biome.
2. §3.13: state which age a regrown tree has and whether a tree keeps an anomaly trait after regrowth.
3. §3.18: specify that filters and result counts use only discovered tags.
4. §5.2 and §5.3: confirm that removing an instance trait and storing area-wide anomaly effects fit the save format.
5. §3.21: extend the existing secrecy rule to filter result counts and sorting. §4.5: update any tool assignments if every cutting, chopping, mining, fishing, and hammering tool must carry `use.tool`.
6. Include a tag inspection and filtering check in the playable slice reviewed under decision 47.

## 8. Open questions for the owner

1. Should trees remain at their generated age, or age during long play?
2. Should anomalies leave lasting traits on individual trees and creatures, or affect only the area while active?
3. Should later work add item evolution through use, such as a Seasoned trait?
4. Are the proposed later families for anomalies and weather acceptable in principle?
