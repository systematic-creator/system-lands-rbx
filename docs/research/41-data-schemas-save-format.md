# 41 — Data schemas and save format

> **Decision 62 (owner, 2026-12-28):** Perception (stat ID `PERCEPTION`) is the 12th core stat. Where this document lists 11 stats or derives awareness or Observation checks from WIS, [vision §5](../vision.md#5-decisions--owner-2026-12-28) and the [first-loop spec §3.4](../design/first-loop-spec.md#34-character-stats-proficiencies-and-skills) now govern: the 12 stats are STR, DEX, CON, WIS, INT, END, CHA, VITALITY, AGILITY, REFLEX, WILLPOWER and PERCEPTION, and a person's Perception = K(PERCEPTION) + Observation − 1.

**Target file:** `docs/research/41-data-schemas-save-format.md`
**Scope:** System Lands (RBX) only.
**Status:** **This entire report is a proposal pending owner sign-off.** Every new name, rule, field, and number below is a tunable proposal. Owner decisions in [vision §5](../vision.md#5-decisions--owner-2026-12-28) and the Path canon in [01](01-unified-path-system.md) take precedence.

**Boundary.** This report specifies the contents of the save envelope already proposed in [21](21-world-persistence-datastores.md). Save scheduling, session locks, and commit recovery remain as described there unless stated otherwise. Persistent data follows the invariants in [02 §1.1](02-portability-architecture.md#11-inherited-system-lands-invariants).

## 1. Reference comparison — verified facts

Sources read on 2026-12-28.

| Reference | Verified fact | Opinion: use in System Lands |
| --- | --- | --- |
| Roblox DataStores | A key value can hold **4,194,304** characters; data store names, key names, and scopes allow **50** characters. Per-key throughput is **25 MB per minute** for reads and **4 MB per minute** for writes ([Limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits)) | Keep most worlds in one root and split before approaching the limit |
| Roblox storage and requests | Total storage is **500 MB + 1 MB × lifetime users**, measured after automatic compression; Roblox advises against pre-compressing. Default server limits are **60 + 40 × players** reads and the same number of writes per minute ([Limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits)) | Use compact plain data, avoid redundant records, and coalesce saves |
| Roblox versions and transactions | Automatic versions retain the first write in each UTC hour; superseded versions expire after **30 days**. The latest version never expires. Writes across different keys are not atomic ([Versioning](https://create.roblox.com/docs/cloud-services/data-stores/versioning-listing-and-caching), [Best practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices)) | Keep application-managed backups and publish each complete world through one root update |
| *Dwarf Fortress* | Most population is treated abstractly, while historical figures retain explicit history, family relationships, and titles ([Historical figure](https://dwarffortresswiki.org/index.php/Historical_figure)) | Generate detailed NPC records when needed, but give every NPC a reconstructable status and life under decision 10 |
| *RimWorld* | Save files are XML containing the game state and record the game version; older versions may cause problems ([Save file](https://rimworldwiki.com/wiki/Save_file)) | Store explicit versions and migrate before starting play |
| Game save design article | Store a schema version in each save, upgrade through small migration steps, and recover from backups if a save is corrupt ([Game save system](https://ai-game.dev/blog/game-save-system)) | Use a chain of single-version migrations. Do not adopt that article's optional pre-compression, because Roblox recommends avoiding it |

## 2. Entity schemas (Q1) — proposal

All persistent IDs are lowercase stable strings. Definition IDs, such as `item.stone_knife` and `path.bow.basic`, refer to versioned content catalogs. Instance IDs identify objects inside one world. Preserve authored IDs such as `npc.gareth_ashwood` from doc 38. Allocate new instances from a saved per-world counter, for example `npc.new_000124`, and never reuse an ID.

Collections are explicit lists or maps under doc 21, so the loader can distinguish empty lists from empty maps. Omit optional fields whose value equals the generated baseline, except where a field must distinguish a deliberate removal; use a separate deletion list for that case.

| Record | Saved fields |
| --- | --- |
| **Character or NPC** | `id`, origin (authored or generated), generator version, position, optional identity changes, life status, condition, the **11** stats, injuries, current role, relationship changes, recruitment state, Path state, proficiency state, skill state, titles, and player-knowledge flags. Generated fields unchanged from baseline are omitted |
| **Profession, occupation, and routine** | Current job or employer ID, home household ID, current schedule exception, and next scheduled life check. Routine schedules themselves come from definitions |
| **Life event** | Event ID, simulation time, event type, participant IDs, cause, actual actor where relevant, location, consequences, and who knows about it. Store shared events once |
| **Lineage person** | Person ID, up to two birth-parent IDs or unknown, adoptive-parent links, birth age baseline or birth day, death day if any. Keep one record per person, including deceased ancestors needed for lineage |
| **Household** | ID, name or representative, member IDs, current representative, home property ID. A person belongs to one household at a time |
| **Clan or house** | ID, kind (common house, noble house, merchant house, or clan), name, head ID, heir if named, member IDs, faction ties, player standing, and succession history summary |
| **Marriage** | Marriage ID, two adult person IDs, start day, and end day if ended. Keep romance non-explicit |
| **Property** | Property ID, current owner ID, permitted users, and location. Inheritance records link to the event that transferred it |
| **Inventory** | Inventory ID, holder or location ID, item entries, tally amount if this holder carries currency |
| **Item entry** | Entry ID, item definition ID, quantity, owner ID, stolen-origin reference if any, quality, durability, freshness, and inscribed Rune. Durable gear and quest objects have unique instance IDs under [items](35-items-crafting-recipe-catalog.md) |
| **Reservation** | Reservation ID, item or resource reference, quantity, job or quest ID, and state. Save only committed claims needed to restore a job; rebuild derived runtime reservations under doc 02. Clarification: committed job and quest claims are authoritative; derived runtime reservations are rebuilt from them and uncommitted claims are released |
| **Path state** | One Class slot; **4 to 6** shared slots; dedicated Profession slot and its unlock state; Dormant Paths; Completed Paths; Insight reserve; awarded one-time rewards; pending and banked rewards; slot-change times |
| **Active Path entry** | Path definition ID, completed Tier, and progress in the current Tier. Class progress is **Insight**; other Paths use **steps**. Dormant entries retain completed Tiers only, as in doc 01 |
| **Proficiencies and skills** | Map of proficiency ID to level and practice progress; known skill IDs, grades, levels, and evolutions; equipped skill slots; unspent stat points; Race Level and Essence |
| **Region** | Region definition ID, generator version, discovery state, faction territory changes, settlement references, and changed cells |
| **Cell** | Region ID and integer cell coordinates; node changes, removed or moved objects, site states, and ground-inventory references. A cell remains **32 × 32** tiles as in the [outline](../outline.md#2-the-continent) |
| **Creature or mount** | Creature ID, species ID, position, condition, bond, orders, inventory reference if any, and rider or mount ID. Include rider and mount fields from the first schema so mounted combat can be built after on-foot combat under decision 16 |

- Store each character, important NPC, item entry, and lineage person **once**, in a world-wide collection. Regions and parties store references only. This avoids duplicating a companion or item when that character travels between regions.
- An item is physically held in exactly one inventory. Ownership and physical location are separate fields.
- Do not store a generic character level. Do not copy full Path, item, or recipe definitions into saves.
- Quest state includes Gareth Ashwood's temporary, separated, and permanently recruited states. Store the Home Again stage separately so loading cannot make him permanent early.

## 3. Seed-plus-delta saves (Q2) — proposal

~~~text
World payload
  header: versions, world ID, owner, world seed, simulation time, next ID counter
  rng: saved state of each named random stream
  characters: IDs -> generated flags and character deltas
  lineages, households, groups, marriages, properties
  inventories, reservations
  life_events, pending_life_deltas
  regions: region ID -> discovery and changed cells
  creatures, quests, factions, events, party orders
  businesses, colonies, migration_recovery
~~~

1. Load and validate the complete saved world.
2. Reconstruct the original content using the saved world seed and generator versions.
3. Create each generated NPC, household, and region baseline with the independent seed streams in [27 §3](27-npc-lives-status-recruitment.md#3-seeded-lazy-generation-q2--proposal).
4. Apply saved current-state deltas and changes to cells.
5. Restore committed jobs and claims, rebuild derived runtime reservations from them, release uncommitted claims, and then rebuild scenes and caches.

A delta replaces the saved field rather than replaying every past action. Use a tombstone for a removed generated object or a deceased person so regeneration cannot restore it. Once a site creates loot, save that it was initialized and save the remaining contents; entering again must not create the loot again.

Ungenerated NPCs remain represented by their settlement manifest, unless a life event has affected them. In that case save a pending life delta and apply it when generating the NPC. Keep old generator versions available for existing worlds, or migrate affected baselines explicitly. Births and aging still affect ungenerated NPCs through compact settlement records described below.

## 4. Three world save slots (Q3) — proposal

Use the stores `SL_PlayerIndex` and `SL_Worlds` from doc 21.

| Record | Proposed contents |
| --- | --- |
| Player index, key `User_<UserId>` | Index schema version; slots **1**, **2**, and **3**; last played slot; pending creation or deletion operation |
| Each slot entry | Empty, pending, ready, or deleting; world ID; world name; last saved real time; current region; save schema version |
| World root, key `w_<worldId>` | Header, session lock, current generation, either inline payload or split manifest, previous-generation references, and protected migration-backup reference |
| Backup, key `w_<worldId>_backup` | One previous validated complete snapshot or manifest |
| Migration backup | Separate protected copy, key `w_<worldId>_premig`, retained until the migrated world and at least one later save succeed |

- Decision 13 provides **three world save slots**. Propose showing all three from the start; doc 21 suggested that the first loop could show only one.
- Deleting or replacing a world requires confirmation naming that world. Create a replacement under a **new world ID**. Switch the slot only after the new world is ready, then remove the old world. If creation fails, retain the old world.
- Keep user preferences, such as audio settings, separate from world data. They must not contain characters, items, or progression.
- **World setup settings (decision 42):** store each world's preset, its locked structural settings (world seed, region count, NPC population scale, starting region) and its current rule settings in the world header. Rule settings can change mid-game; structural settings cannot. Any setting that scales NPC count, creature density or settlement limits is clamped to a hard cap sized for phone, Xbox and the save budget in §5, on creation and on load. Save a settings version so later additions get defaults through migration.
- The server checks the world ID on every load and on every referenced entity through its containing world. Reject transfers, imports, or joins carrying another world's character or item. Visiting another player's private server does not bring in the visitor's characters or items.
- Check that every generated key is at most **50 characters**. With a 20-character world ID, `w_<worldId>_premig` is 29 characters.

## 5. DataStore budget (Q4) — estimates to validate

Estimates use **1 KB = 1,000 bytes** of uncompressed JSON. They extend the planning assumptions in doc 21 and [27 §6](27-npc-lives-status-recruitment.md#6-save-and-simulation-budgets-q6--proposal). They are not measurements.

Added assumptions: **250 bytes** per lineage person, **300 bytes** per household, clan, or house, plus a separate allowance for shared life events. A serialized example with two long parent IDs was about **156 bytes**, leaving some room for adoption or additional links.

| Stage | Calculation | Estimated payload |
| --- | --- | --- |
| **First loop** | Doc 21 first world **69 KB** + 50 lineage people × 250 bytes = 12.5 KB + 12 groups × 300 bytes = 3.6 KB + 3 KB events | **88.1 KB** |
| **Larger Valewood and neighboring regions** | 3 party members × 3 KB = 9 KB + 80 detailed NPCs × 1.5 KB = 120 KB + 100 distant NPCs × 0.5 KB = 50 KB + 500 cells × 0.2 KB = 100 KB + 20 KB global + 250 lineage people × 250 bytes = 62.5 KB + 60 groups × 300 bytes = 18 KB + 10 KB events | **389.5 KB** |
| **Later kingdom** | 6 party members × 3 KB = 18 KB + 60 detailed NPCs × 1.5 KB = 90 KB + 600 distant NPCs × 0.5 KB = 300 KB + 400 affected ungenerated NPCs × 0.15 KB = 60 KB + 2,000 cells × 0.2 KB = 400 KB + 6 settlements × 40 KB = 240 KB + 20 caravans × 1.5 KB = 30 KB + 40 KB global + 1,200 lineage people × 250 bytes = 300 KB + 200 groups × 300 bytes = 60 KB + 20 KB events | **1,558 KB** |

- The first-loop estimate is about **2%** of the 4 MB key limit. The later kingdom is about **37%** of that limit and remains below doc 21's **2 MB** kingdom budget.
- Three first-loop worlds with one backup each total about **529 KB** before compression. Three later kingdoms with one backup each total about **9.3 MB**, or about **14 MB** if all three also have a migration backup. These are well below the total Roblox storage allowance for a single user, but actual storage depends on all users.
- Keep an inline payload below **400 KB**, as in doc 21. The middle estimate is close to this threshold; split it if measured data crosses the threshold.
- Split into core state, lineage and population, and regional sections. Target **500 KB** per section. Publish split sections through doc 21's single root commit, including items transferred across sections in the same committed generation.
- To reduce size, omit unchanged generated fields, store shared events once, shorten optional field names only after measuring, and summarize minor events under doc 27's history limits. Do not pre-compress saves. Never delete physical items, Path progress, or required family links to reduce size.
- A **500 KB** section written once per minute uses **12.5%** of the 4 MB per-minute write allowance. Coalesce routine saves as in doc 21.

## 6. Versioning and migration (Q5) — proposal

Store separate integer versions for the **save schema**, **content catalog**, **world generator**, **NPC generator**, and **topology**. The player index has its own version. Start the first released save schema at **1**. Each split section records the world ID, section ID, generation, schema version, and checksum.

Migration steps change exactly one schema version, such as **1 → 2**. All sections of one committed world use the same schema version. An unchanged section carried forward after a migration must be rewritten with the new version or read through a compatible decoder; prefer rewriting affected sections for simplicity.

| Example transition | Proposed migration |
| --- | --- |
| New initial world → version 1 | Write all required collections, including lineages, households, rider and mount fields, and empty business and colony collections |
| Version 1 → hypothetical version 2 | Add a new optional creature-training field with a defined default. Preserve every existing ID |
| Any later rename | Apply a saved alias table from retired IDs to replacement IDs across inventories, Paths, quests, and family links |
| Later colony content | Activate the existing empty colony collection and create new settlement records only when a settlement is founded |
| Generator or topology change | Preserve old generation or apply an explicit relocation map. Keep removed items in a recoverable migration record |

Loading procedure:
1. Read the complete committed world without writing.
2. Reject a newer schema or a missing migration. Never write a default world after a failed read.
3. Create a protected pre-migration backup.
4. Apply each migration in memory and validate the whole result: unique IDs, valid references, one location per item, valid Path slots, family links without ancestry cycles, and complete section checksums.
5. Commit the migrated world as a new generation. If any step fails, keep the original world and release the lock.

If a split save stops before its root commit, load the previous committed manifest. If the current root or a referenced section fails validation, offer the previous complete generation or protected backup. Restore an entire world only after owner confirmation; never restore one character or inventory separately.

## 7. Births, aging, and families (Q6) — proposal

- Births and aging exist from the start under decision 22. Owner decision 35 sets one life-year every **7 simulation days** for NPCs; save this family-clock rule as a versioned world rule so a later change does not silently alter ages. Under decision 41, the player character ages at half that rate, one life-year every **14 simulation days**, unless the world's player-aging setting is off; save that setting and the player's heir succession with the world.
- Save each person's **initial age** and the simulation day at which it was recorded, or their birth day. Calculate current age from saved simulation time at weekly family-clock ticks. Do not store a new record for every birthday.
- Group initial generated people into birth cohorts where their detailed records have not been generated. A settlement manifest stores cohort counts by approximate age and the household blueprints needed to reconstruct individuals.
- Process births as settlement-level checks. For a successful birth, allocate one stable person ID, save parent links and household membership, and record one birth event. Apply the event once even if two household members are simulated at different levels of detail.
- If an ungenerated person would be born, die, marry, or inherit, save the minimal lineage record and pending delta. Do not generate an entire detailed family tree.
- Store parent links on the child and rebuild lists of children when needed. Store household, clan, and house membership in one authoritative record and derive reverse lists.
- When a person dies, retain their compact lineage record, transfer property once, and remove expired routine and minor relationship data. Keep the ID reserved.
- An ancestor with no living descendants, no player knowledge, and no links to a house or quest may be summarized only after confirming that no surviving record refers to that ancestor. Prefer retaining compact ancestors unless size testing requires pruning.
- Pause and offline time do not advance births or aging. Family, house, and marriage records exist in the first loop; later business and colony records remain empty until those features are built.

### Open questions for the owner
1. ~~Should all three slots be visible from the start?~~ Resolved by decision 13: yes.
2. Should the save system support split writes during the first loop or only read both formats until splitting is needed?
3. Should every deceased ancestor's compact lineage record be retained indefinitely?
4. ~~Is the proposed family clock from doc 37 approved for saved worlds?~~ Resolved by decision 35: yes, one life-year every 7 simulation days for NPCs.
5. How long should a deleted world remain recoverable, if at all?
