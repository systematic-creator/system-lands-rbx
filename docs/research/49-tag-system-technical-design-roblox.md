# 49 — Tag system technical design on Roblox

**Target file:** `docs/research/49-tag-system-technical-design-roblox.md`
**Scope:** System Lands (RBX) only.
**Status:** **This entire report is a proposal pending owner sign-off.** Every new name, tag, field, rule, and number in it is a **proposal** pending owner sign-off.

**Versions read.** Main of system-lands-rbx at `efc353d`, including the merged audit 44 and resolution log 44a. The open PR #14 branch `design/first-loop-spec` at `b35fb4c` supplied the vision with decisions 1–47, the outline, the [first-loop spec](https://github.com/systematic-creator/system-lands-rbx/blob/b35fb4ca92c24d86470802dea160c8f027613e50/docs/design/first-loop-spec.md), and draft registry [45](https://github.com/systematic-creator/system-lands-rbx/blob/b35fb4ca92c24d86470802dea160c8f027613e50/docs/research/45-universal-tag-registry.md). Docs 46 (`46-tag-systems-in-games.md`), 47 (`47-tag-mechanics-in-litrpg.md`), and 48 (`48-tag-coverage-and-usage-patterns.md`) were read in their 2026-12-28 versions, before those documents were merged. Docs 47 and 48 were read again after minor element-name corrections on the same evening. Doc 50 was read in the version named in §9. Statements marked **verified** come from external sources. Everything else is a **proposal**. All timings, memory figures, and save sizes below are estimates or targets, not measurements.

**Recommendation.** Keep the 22 families of [45](https://github.com/systematic-creator/system-lands-rbx/blob/b35fb4ca92c24d86470802dea160c8f027613e50/docs/research/45-universal-tag-registry.md) §3, replacing its rejected elements with the 19 plain-named elements from doc 50. Store authored tags once as stable strings and match them with plain Luau sets. Add visibility metadata, separate allowed spawning biomes from an object's actual location, and add no other tags to the first loop.

## 1. Data model

### Comparison

| Option | Benefits | Costs | Recommendation |
| --- | --- | --- | --- |
| Flat IDs grouped by family | Easy to explain why a rule matched; stable saved strings | A broad filter must list its members or use a broad tag | Keep, as in 45 §6 |
| Hierarchical IDs | One query can match descendants. Unreal supports matching parent tags or requiring an exact match ([Unreal](https://docs.unrealengine.com/5.1/using-gameplay-tags-in-unreal-engine/)) | Changing a parent changes every broad query; players may not expect the wider match | Do not use as gameplay data |
| String sets | Readable, portable, no mapping to maintain | More memory than packed bits, still small at this scale | Use for the first loop |
| Bitsets | Compact storage and fast set operations | Every index must map to a stable ID; harder to inspect and migrate | Optional later optimization |
| Hybrid | String IDs in content and saves; numeric sets only at runtime | Two representations to keep consistent | Use only if measurements show string sets miss the budget |

**Verified:** Roblox `bit32` treats numbers as unsigned 32-bit integers ([bit32](https://create.roblox.com/docs/reference/engine/libraries/bit32)). A Roblox buffer is a fixed-size mutable memory block ([buffer](https://create.roblox.com/docs/reference/engine/libraries/buffer)). Lua's manual does not specify the order in which table indices are enumerated ([Lua 5.1 manual](https://www.lua.org/manual/5.1/manual.html)); sorting query results avoids depending on iteration order.

**Estimate:** 185 tags need 6 words of 32 bits, or 24 bytes, before any table or object overhead. A runtime bit map rebuilt at each load could use any ordering because saves would still contain strings. [02 §1](02-portability-architecture.md) limits the core to plain Luau tables, numbers, strings, and booleans, so the first loop uses plain sets.

**Verified engine comparison:** Roblox CollectionService manages string tags on instances. Its tags replicate from server to client, and all tags on an instance replicate together ([CollectionService](https://create.roblox.com/docs/reference/engine/classes/CollectionService)). Attributes hold individual values such as strings, numbers, and booleans, and their changes replicate to clients ([Properties and attributes](https://create.roblox.com/docs/studio/properties), [Setting attributes](https://create.roblox.com/docs/scripting/attributes)).

**Proposal:** keep gameplay tags in plain data. An NPC, item, Path, or tree must still have tags when it has no visible model, and a replicated engine tag would expose hidden information. Following [04 §3.3 and §3.6](04-roblox-camera-controls-streaming.md), the Roblox adapter may put one generic CollectionService tag on interactable models and an attribute containing the world-object ID on a model. Those are links to data, never separate sources of gameplay tags.

### Resolution rules

For each entity, resolve tags in this order:
1. Read the definition's type tags and the tags derived from its typed fields.
2. Add explicitly inherited tags. A recipe takes the Use and Material tags of its output; an NPC takes its current job's tags; a perk may take tags from its source.
3. Add generated and acquired instance tags, then remove only those instance tags named by an explicit later removal rule.
4. Add derived instance tags for current age, affinity, actual cell biome, and active status effects.
5. Apply implicit defaults, such as `rarity.common`, only if no value for that family exists.

Deduplicate the result. **Inheritance is one step between definitions.** The source contributes its own authored and derived type tags, not tags it inherited from somewhere else. No content may remove a definition tag.

**Biomes.** On creature and world-object definitions, move allowed spawning biomes from `tags` into `spawn_biomes`. These remain IDs from the same Biome family. Generation reads `spawn_biomes`. A placed object's effective `biome.*` comes only from its current cell. Cells, regions, and places keep their own biome tags. Inventory items do not acquire biomes from their holders.

**Temporary tags.** Derive them from existing status, wound, and area records. Store an area effect once on the cell or area and look it up through the entity's current cell. Ending the source removes the derived tag. Never copy temporary tags into `tg`. Pause stops simulation time, and there is no offline progress (decisions 5 and 7).

**Businesses, colonies, mounts, and other regions** reuse these rules when built. Their additional tags are deferred, without fixing an order (decision 40).

## 2. Query language — proposal

Keep the query form in 45 §4.1: `all`, `any`, and `none`, plus one level of `oneOf`. An empty or missing clause passes. Reject a query that has no terms at all. Every query names one entity type, either in its own `entity` field or through the calling rule. With `oneOf`, at least one contained query must match; if the outer query also has clauses, those clauses must match too.

**Nested extension.** Allow an entry inside `all`, `any`, or `none` to be either a tag string or another query object. A nested object inside `none` must evaluate to false for the parent to pass. Limit depth to **2 nested levels**, **16 tag terms**, and **4 alternatives** in `oneOf`. The first loop retains existing flat queries; the same evaluator can support deeper queries later. Nested objects must be nonempty and cannot contain `entity`, weights, or `oneOf`.

**Weights.** An optional `prefer` list contains entries with `when`, a query, and `weight`, an integer from −5 to 5. Allow at most 4 entries. Weights only rank entities that already match, and each matching weight is added once. Do not add weights to automatic crafting selection, which keeps 45 §4.2's order, or to Class scoring, which reads only each Class's listed query.

Examples:

~~~json
{ "entity": "Item", "all": ["mat.wood", "use.raw"], "none": ["trait.mana_dense"] }
~~~

Automatic crafting finds ordinary raw wood. Traited wood still needs manual selection.

~~~json
{ "entity": "Creature",
  "all": ["kind.beast",
          { "any": ["eco.prey", { "all": ["eco.predator", "bond.tameable"] }] }],
  "none": ["bond.carrier"] }
~~~

This matches beasts that are prey, or tameable predators, excluding carriers.

~~~json
{ "entity": "Ability",
  "any": ["form.bow", "form.hunt", "role.support"],
  "prefer": [
    { "when": { "all": ["form.bow"] }, "weight": 2 },
    { "when": { "all": ["form.hunt"] }, "weight": 1 }
  ] }
~~~

A matching ability with both bow and hunt scores 3; one with only support scores 0. This illustrates companion selection and does not change Path canon.

**Determinism.** Compile queries at content load. Sort unweighted results by definition ID, then instance ID, as in 45. Sort weighted results by descending score, then use the same tie-break. Compare IDs by ascending ASCII byte order. Each entity appears once. A query draws no random numbers; a caller that needs a random choice uses its existing saved seeded stream.

**Errors.** Reject unknown keys, wrong types, unknown or retired tags, duplicate terms in one clause, unavailable reserved tags, tags that cannot occur on the requested entity type, and queries over the limits. Reject a query that requires a tag in `all` and also excludes it in `none`, or whose every positive alternative appears in `none`. At runtime an invalid query returns an error and **no entities**; it never becomes a match-all query and consumes nothing. A valid query with no matches returns an empty successful list. Client errors do not reveal hidden entity data.

Queries never change decision 44: a connected direct-control strike always hits. Tag bonuses keep the existing +50% additive and ×1.25 multiplier caps recorded in 45 §4.1 and [34](34-stats-combat-formulas-balance.md).

## 3. Registry tooling and validation — proposal

**Process.** Use `tools/check-tags`, already named in spec §5.1, to compare a proposed registry with the previous content version. The tool reports added, relabelled, retired, and remapped tags, plus every affected definition, query, and filter. Ordinary additions within a family need normal review. New families need owner approval.

| Change | Procedure |
| --- | --- |
| Add | Search existing IDs, labels, and synonyms first. Write the definition, visibility, carriers, and at least one consumer. Add the tag with the content that first uses it |
| Relabel | Change only the display label or description. The ID stays the same |
| Rename an ID | Not allowed after release. If a different meaning is needed, add a new tag and retire the old one |
| Deprecate | Add `deprecated_in`, name a replacement if any, and warn on existing uses. Block new uses and retire the tag after migration |
| Review | Check resolved tags for each affected entity type, player wording on phone and Xbox, Class-scoring differences, and crafting loops |

**Automatic validation**
- **Unknown IDs:** every tag in definitions, `spawn_biomes`, queries, and saves must resolve to a registry ID or a permitted save alias. New content cannot use aliases from older documents.
- **Duplicate IDs:** reject duplicates and any reuse of a retired ID. Compare against the previous version so deleting an ID also fails.
- **Near-duplicates:** normalize case, underscores, and a trailing plural `s` as a review aid. A collision with another tag's synonym or alias fails. An edit distance of 1 between names of at least 5 characters raises a warning that a reviewer must resolve.
- **Cycles:** reject cycles in inheritance, replacement aliases, and any later filter groups. Reject inheritance chains longer than one step.
- **Exclusive and conflicting tags:** apply each family's counts to resolved tags. A tree has exactly one of `age.young`, `age.old`, and `age.ancient`; a person has one human age. Reject two actual biomes on one cell. Reject authoring a derived tag separately from its typed field. Keep `use.food` with `use.meal` allowed, because they describe different facts.
- **Entity types:** check family carriers and tag carriers, required families, and whether the tag can be authored, derived, inherited, or acquired.
- **Unused tags:** every active tag needs a live rule or a named filter implemented on a screen. Check that the consumer exists and refers to the tag. A reserved tag may list a planned consumer but cannot be used by first-loop content. Retired tags are exempt.
- **Other checks:** visibility fields, transfer rules, the two-entry instance limit, reachable recipe inputs, and the crafting-loop checks in [35](35-items-crafting-recipe-catalog.md) and 45 §4.2.

## 4. Save-size impact — estimates

Use 1 KB = 1,000 bytes and compact uncompressed JSON, as in [41 §5](41-data-schemas-save-format.md). Type, inherited, derived, and unchanged seeded tags add **0 bytes**. Append to an existing nonempty object:

- An added `tg` field containing `trait.mana_dense` is **26 bytes**.
- The field overhead is 8 bytes. Each ID adds 2 quote bytes, and a comma separates two IDs. At the maximum allowed ID length of 32 characters: one tag = 8 + 34 = **42 bytes**; two tags = 8 + 34 + 1 + 34 = **77 bytes**.
- A later `tg_off` removal field for one maximum-length ID is 12 + 34 = **46 bytes**.
- Keep 45's allowance of **60 bytes** per tagged record for the first loop. This covers the actual 26-byte mana-dense entry. If splitting creates a separate stack, the rest of that new stack belongs to the inventory budget; measure whole records at S7.

| Scenario | Calculation | Added size | Resulting estimate |
| --- | --- | --- | --- |
| New world, all trees unchanged | 0 saved instance tags | 0 KB | Unchanged baseline |
| First loop, 200 mana-dense units in one stack | 1 × 26 bytes | 0.026 KB | 159.026 KB |
| First loop, 200 separate tagged stacks, current IDs | 200 × 26 bytes | 5.2 KB | 159 + 5.2 = **164.2 KB** |
| First loop, existing planning allowance | 200 × 60 bytes | **12 KB** | 159 + 12 = **171 KB**, under the spec's 200 KB target |
| Doc 41 first loop plus the same allowance | 88.1 + 12 KB | 12 KB | **100.1 KB** |
| Doc 41 middle stage | 389.5 + 12 KB | 12 KB | **401.5 KB**; split the save because it exceeds 400 KB |
| Doc 41 later kingdom | 1,558 + 12 KB | 12 KB | **1,570 KB** |
| Stress case: middle stage, one two-tag record in each of 500 changed cells | 500 × 77 bytes | 38.5 KB | **428 KB** |
| Stress case: kingdom, one two-tag record in each of 2,000 changed cells | 2,000 × 77 bytes | 154 KB | **1,712 KB**, under the 2 MB kingdom budget in 41 |

The stress cases are illustrative, not expected workloads. The doc 41 middle stage is already only 10.5 KB below the 400 KB inline threshold, so measure it before release.

**World setup (decision 42).** Spec §3.1 limits the first loop to 1 region, Valewood. Population scales 0.75×, 1.0×, and 1.5× give 35, 40, or 51 starting people, with a hard cap of 80 living NPCs. Creature density is capped at 1.5× and visible wild creatures at 8. The spec's 171 KB estimate already uses the 80-NPC cap. Higher gathering yield, up to 2.0×, does not raise the limit of 200 mana-dense units. NPC age, affinity, and jobs are derived and add no tag bytes. If a later build gave every one of 80 NPCs and 8 visible wild creatures two maximum-length tags, that would add (80 + 8) × 77 = **6,776 bytes**. Visible creatures are not a limit on all creatures, so this example is not a world-wide maximum. The documents read define no numeric world-setup caps for later regions; doc 41's middle and kingdom scenarios are planning estimates. Set later caps before enabling larger worlds.

**Three slots (decision 13).** At the 12 KB first-loop allowance:
- 3 current worlds: 3 × 12 = **36 KB**.
- 3 current worlds plus 3 backups: 6 × 12 = **72 KB**.
- Those copies plus 3 migration backups: 9 × 12 = **108 KB**.
- Three current first-loop worlds total 3 × 171 = **513 KB**; with backups, **1,026 KB**.

Keep the limit of 200 mana-dense units and two saved instance changes per record. Later, store shared anomaly effects on the area. Never save caches.

**Quest inconsistency.** Doc 45 §8.11 says a stolen cargo loss gains `errand.threat` on that instance, while spec §3.21 says only `trait.mana_dense` on wood is stored in the first loop. Derive `errand.threat` from the saved cause of the cargo loss, preserving the definition of that cause in the event record. This adds no saved tag.

## 5. Performance budgets

### Sourced limits — verified
- A DataStore value can hold **4,194,304** characters per key ([Roblox limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits)). The project uses smaller budgets.
- Lower-end mobile devices have severe memory limitations. Roblox recommends testing on baseline hardware and notes that Studio emulation is not accurate for memory ([Design for performance](https://create.roblox.com/docs/performance-optimization/design)). Roblox also advises disconnecting event connections to avoid leaks ([Improving performance](https://create.roblox.com/docs/performance-optimization/improve)).
- [42 §5](42-technical-prototypes-performance-budget.md) proposes 30 FPS and a 1,000 MB initial memory ceiling for a low-end Android phone, and 60 FPS and 2,000 MB for Xbox. Spec §5.4 puts tag work inside the calling system's budget and sets resolving one object's effective tags below **0.05 ms**.

### Proposed targets
| Work | Low-end Android phone or its server | Xbox |
| --- | --- | --- |
| Additional tag memory: registry, indexes, caches | ≤ 1 MB server and ≤ 0.5 MB client | ≤ 1 MB server and ≤ 1 MB client |
| Build registry and definition index at load | ≤ 30 ms | ≤ 30 ms |
| Resolve one object's effective tags | < 0.05 ms | < 0.05 ms |
| AI tag queries, 95th percentile | ≤ 0.3 ms per frame, inside the 3 ms AI budget | Same server target |
| Tag work while building a cell | ≤ 0.2 ms per frame, inside the 2 ms cell-building budget | Same server target |
| Other simulation and off-screen tag queries | ≤ 0.2 ms per frame, inside the 1 ms other-simulation budget | Same server target |
| Client inventory or inspection filter | ≤ 1 ms per frame | ≤ 0.5 ms per frame |

These subdivide existing budgets; they do not add time. If exceeded, reduce caches, split work across frames, or measure a hybrid bitset before changing saved data.

**Indexes.** Build one index from tag to definition IDs at load. Keep a runtime index per loaded cell for changed or frequently queried instances; find ordinary trees through their definition. For inventories, scan the holder's own item list. Start a query with the smallest indexed set named in `all`, or the union of an `any` clause, then check the remaining conditions.

**Caching.** Precompute definition-level tags once and doc 50's element interaction chart once. Cache instance results lazily. Discard a cached result when its entity, job, cell, status, or area changes, using reverse links from cells and areas to dependents. Client filter results also depend on the player's knowledge revision. Limit the client result cache to **32** entries and evict the least recently used. Eviction affects only speed.

**Streaming and off-screen work.** Follow 04 and [12 §2](12-npc-party-ai-offscreen-simulation.md): a 3×3 window of full cells, an outer ring within 5×5 for reduced simulation, and abstract simulation outside. Roblox streams instances in and out on clients ([Instance streaming](https://create.roblox.com/docs/workspace/streaming)). On cell load, reconstruct data from seed plus delta and create caches when needed. On unload, retain saved deltas and discard visual links and caches. Clear adapter links before reusing pooled models. Moving an entity updates its old and new cell indexes. Abstract actors use the same resolver when a scheduled event is due; never scan all unloaded trees each frame. Discard rebuildable caches first on low memory.

**Server authority.** Verified: Roblox requires the server to validate every piece of data sent by a client ([client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary)). Proposal: the client sends an intent, such as a filter ID or crafting choice. The server checks the entity, world, ownership, tags, and limits under spec §5.2, including **20** remote commands per second. It sends only tags that player knows. Counts, sorting, search, and weighted order use the same filtered view.

## 6. Versioning and migration — proposal

Follow [41 §6](41-data-schemas-save-format.md): read without writing, reject newer or incompatible saves, create a protected backup, migrate in memory, validate everything, and commit a new generation. Use the existing `content` version for the registry. Adding `tg_off` later requires a one-step save-schema migration.

| Change | Save and content behavior |
| --- | --- |
| Add a tag or change a label | Old saves need no rewrite for a label or an unused new tag. New generated properties apply to new worlds, or through an explicit migration that preserves existing worlds |
| Replace an ID or merge tags | Keep retired IDs and aliases to replacements. Rewrite saved IDs, authored content, and queries. Deduplicate tags after merging without merging physical items or losing quantities |
| Split a tag | Provide a mapping by entity type or definition. If a saved record cannot be classified, stop loading and preserve the original |
| Deprecate | Continue reading the same ID while its behavior remains; block new content uses |
| Retire without replacement | Only with owner approval and an explicit migration. Preserve affected physical items and record removed information if the migration cannot otherwise express it |
| Unknown tag | Refuse to load, explain the problem, and leave the original untouched |

**Verified comparison:** Protocol Buffers reserves deleted field numbers and names to prevent reuse ([Protocol Buffers](https://protobuf.dev/programming-guides/proto3/)). Keep released retired tag IDs permanently for the same reason.

Resolve alias chains during migration and reject cycles. Running the same migration twice must produce the same result. Keep generator versions so an old world's untouched trees retain their seeded ages and traits.

## 7. Engine portability — proposal

Follow [02](02-portability-architecture.md) and spec §5.1:
- **Core:** `shared/data/tags` holds the registry; `shared/core` resolves and queries tags after the session passes in the registry; `shared/schema` validates data; `shared/save` handles `tg`, optional `tg_off`, and aliases. Use JSON-compatible data only.
- **Export:** generate output with sorted keys through `tools/export-json`. Another engine uses the same IDs, query semantics, element chart, and migrations.
- **Roblox adapter only:** ModuleScript placement, generic CollectionService tags, model attributes, replication, rendering, UI input, DataStore writes, and MicroProfiler labels. A ModuleScript gives the client and server separate returned references ([Roblox modules](https://create.roblox.com/docs/scripting/module)). Keep server-only assignments in `ServerStorage`, which clients cannot access ([ServerStorage](https://create.roblox.com/docs/reference/engine/classes/ServerStorage)). Roblox `table.freeze` is shallow, so the adapter freezes nested registry tables as well ([table](https://create.roblox.com/docs/reference/engine/libraries/table)). Core rules must not depend on freezing.

The older example in 02 §4 uses loose tags `combat` and `bow`. New exports should use `role.combat` and `form.bow`.

## 8. Documentation-only test plan — proposal

No tests or prototypes accompany this report. Run future checks offline and on real devices under 42 §4, including at the S7 checkpoint (decision 47).

| Area | Cases | Pass condition |
| --- | --- | --- |
| Validation | Introduce an unknown tag, duplicate ID, reused retired ID, near-duplicate, inheritance or element-component cycle, two tree ages, disallowed carrier, and unused tag | Each invalid case fails with the responsible ID; the valid registry passes |
| Queries and elements | Run every example in §2; empty clauses; invalid queries; nested exclusions; weighted ties; doc 50's direct and inherited element interactions | Results equal expected sets; invalid queries consume nothing |
| Inheritance | Change an NPC job; age a character; move an object; craft from tagged wood; remove a later acquired trait | Only expected tags change; no type tag disappears |
| Save round-trip | Save and load a new world, split mana-dense stacks, a regrown tree, and an unloaded cell | Same effective tags, quantities, and stacks; untouched trees save no tags |
| Migration | Load fixtures for every transition in §6, including old element IDs, unknown tags, and interrupted migration | Valid cases migrate once; invalid cases leave the original save unchanged |
| Determinism | Insert entities and tags in different orders and repeat with the same seed | Identical ordered results and identical saved JSON |
| Size and performance | Use the 80-NPC and 1.5× creature-density caps, 200 split trait stacks, and later stress cases | Within §4 and §5; three runs of at least three minutes on Android and Xbox, as in 42 |
| Streaming | Repeatedly cross cell boundaries and reuse pooled models | No leftover tags; memory returns within 42's limit |
| Visibility | Inspect an NPC before and after familiarity and a mana-dense tree before and after Observation; search, filter, sort, and count | Hidden tags, counts, and ordering reveal nothing before discovery |
| Progression | Recheck Class offers, the eight canon Paths, one innate Magical Aptitude, and direct-control hits | No change to [01](01-unified-path-system.md) or decision 44 |

## 9. Recommended final structure of doc 45 — proposal

Keep doc 45's current section order so existing references remain useful. Update §2 with resolution and biome rules, §3.4 with the elements below, §4.1 with nested and weighted queries, §5 with removal rules, and §6 with the fields below. Point to this document for performance and tests.

### Registry fields

Combine the fields in 45 §6 and spec §5.1 into one row:

| Field | Meaning |
| --- | --- |
| `id` | Permanent tag ID |
| `family` | Registered family prefix; equals the first part of `id` |
| `label_key` | Localization key for the displayed name |
| `description_key` | Localization key for a short player explanation; required for public and discoverable tags |
| `definition` | Author-facing definition |
| `carriers` | Exact list of entity types allowed to carry the tag |
| `source` | List of allowed sources from type, derived, inherited, and instance |
| `derived_from` | Optional typed field or derivation |
| `visibility` | `public`, `discoverable`, or `internal` |
| `reveal` | Required for discoverable tags: existing knowledge rule, such as Observation or familiarity |
| `consumers` | Rule IDs or `filter:<screen>` identifiers |
| `availability` | `active`, `reserved`, or `retired` |
| `transferable` | Boolean; only the named harvesting rule transfers the trait |
| `since` | Content version that introduced the tag |
| `deprecated_in` | Optional content version when new uses became discouraged |
| `replaced_by` | Optional replacement ID for a retired tag |
| `element_tier` | Element tags only: `base`, `advanced`, or `rare` |
| `components` | Advanced element tags only: two component element IDs used by the interaction chart |

Keep family-level carrier rules, counts, and exclusive groups once in a family table, with `schemaVersion` on the registry as 02 §4 requires. Keep aliases and search synonyms in separate maps within the same master registry. A particular entity can be more restrictive than the tag's default visibility: an NPC's element stays hidden until known even if the same element is visible on a known skill.

**ID naming.** Keep `<family>.<name>`, with one dot, lowercase ASCII, and at most 32 characters. Start the name with a letter; disallow repeated or trailing underscores. Do not reuse content prefixes or the `persona.` prefix. Changing a display label never changes the ID.

**Formats.** A definition has `tags`, a list of full tag IDs without duplicates, and optional `spawn_biomes` for creatures and world objects. A saved record has optional `tg`, a sorted list of acquired or changed instance IDs. Later, optional `tg_off` records removal of a seed-generated instance tag. Allow at most **2 entries combined** across those lists, omit both when empty, and reject overlap between them. Neither list may name a type tag.

### Element family from doc 50

Use **doc 50**, `50-elemental-taxonomy.md`, in the version published alongside this report on **2026-12-28**. It remains a proposal pending owner sign-off.

| Tier | Tags | Stage |
| --- | --- | --- |
| Base | `elem.fire`, `elem.water`, `elem.earth`, `elem.air` | First loop |
| Base | `elem.kinetic` | Deferred |
| Advanced | `elem.ice` (Water, Air), `elem.lightning` (Fire, Air), `elem.steam` (Fire, Water), `elem.nature` (Earth, Water), `elem.metal` (Earth, Fire), `elem.sound` (Kinetic, Air), `elem.light`, `elem.darkness` | Deferred |
| Rare | `elem.mind`, `elem.space`, `elem.time`, `elem.life`, `elem.death`, `elem.gravity` | Deferred |

This gives **19** usable element tags. Removing the four rejected element tags before release changes 45 from 170 tags to **185**: **146** first loop and **39** later. If the rejected IDs are retained as retired tombstones, exclude those four from usable counts.

Store doc 50's strength, resistance, and surface-reaction tables as separate plain interaction data keyed by element IDs. Components affect interactions only; they do not add component tags to an entity. Validate that every component exists, that components do not cycle, and that no pair is both strong and resistant.

An ability, item, creature, or location carries at most one element. A character's element derives from its existing saved `affinity` field. Later, save at most one specialization and one learned element in optional fields, each a stable element ID; derive their tags as well. This keeps exactly one innate Magical Aptitude. Estimate these later fields separately from `tg`: each would add at most its key overhead plus 34 bytes for a quoted maximum-length element ID. Do not copy character elements into `tg`.

Migrate any existing test save by mapping the four old element IDs and their corresponding affinity IDs one to one, following doc 50 §5: warmth and fire to Fire, water and soothing to Water, stone and protection to Earth, and air and pushing to Air. Rewrite content and audio references in the same change. Read old IDs only during migration, write only new IDs, and never assign a retired ID a different meaning. Preserve each character's aptitudes, skills, and items.

### Examples

**A Path**, from 45 §8.1:
~~~json
{ "id": "path.bow.basic", "tags": ["disc.martial", "role.combat", "form.bow", "form.ranged"] }
~~~
No Path tags are copied into the character save. Warmth Flick, similarly, is a skill whose type tags include `elem.fire`.

**An item:**
~~~json
{ "id": "item.wood", "tags": ["use.raw", "mat.wood", "rarity.common"] }
~~~
An illustrative saved stack harvested from a mana-dense tree, showing only the relevant fields:
~~~json
{ "def": "item.wood", "qty": 1, "tg": ["trait.mana_dense"] }
~~~

**A pre-generated tree**, using 45 §7:
~~~json
{ "id": "node.tree", "tags": ["origin.nature", "feat.tree", "mat.wood", "rarity.common"],
  "spawn_biomes": ["biome.forest", "biome.ancient_forest"], "yields": "item.wood" }
~~~
The oak at cell (11, 5), node 3, gets `age.old` and `trait.mana_dense` from the seed and `biome.forest` from its cell. Before it is touched, it has no save delta. Harvesting its first unit writes the item stack above and the normal cell charge delta. After 7 days the felled tree returns to its seed-defined state. Authored data may omit the implicit common rarity.

### Resolving differences among docs 46–48 and 50

| Topic | Difference | Resolution |
| --- | --- | --- |
| Elements | 46–48 refer generally to 45's existing Element family; 50 replaces its contents | Use doc 50's 19 plain-named elements |
| Complexity of elements | 46 suggests a few elements; 50 proposes 19 | Enable only four in the first loop and show a selected row of the chart later |
| Grouping | 46 allows named filter groups; all reports otherwise favor flat tags | Keep gameplay tags flat. Element components serve only the interaction chart. Add interface-only filter groups later if needed |
| Tools | 46 suggests adding `use.tool`; 48 asks for a rule that specific tools carry it | Add a validation rule. Existing stone knife, axe, pick, hammer, and fishing rod already carry both |
| Visibility | 47 recommends Unknown; 46 leaves Unknown versus fully hidden open | Show a fixed **Unknown** marker for inspectable categories the player can learn, without revealing the number of hidden tags. Never show internal tags |
| Inheritance | 46 limits inheritance to one step; 45 sets no depth | Use one step between definitions; read location and status separately |
| Removal | 47 and 48 need removal of later acquired anomaly traits | Keep type tags permanent. Remove acquired traits from `tg`; use later `tg_off` only for seeded traits |
| New tags | 47 and 48 propose additional traits and families | Add none of those in the first loop; add them only when their content is approved |
| Rarity display | 48 avoids showing common rarity; 46 and 47 keep distinct labels | Keep the tag for rules, hide `rarity.common` on compact cards, and label other values **Item rarity** |

Update spec §3.3, §3.11, §3.13, §3.21, §4.8, §5.1, and §5.3 together with these changes.

## 10. Open questions for the owner

1. Approve the final registry fields, including visibility and player descriptions, for the first loop?
2. Adopt doc 50's element list, subject to the owner's choices in that report, and retire the four rejected element IDs before release?
3. Separate allowed spawning biomes from the actual biome of each placed object before building?
4. Keep first-loop trees at their seeded ages and restore that state when they regrow?
5. Approve later removal of instance traits and the additional `tg_off` save field?
6. Show a fixed Unknown marker, or hide undiscovered categories completely?
7. Keep the proposed save and performance targets, to be confirmed at the S7 review?
