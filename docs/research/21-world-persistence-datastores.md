# 21 — Persistence and DataStore save design for solo and private-server worlds

**Target file:** `docs/research/21-world-persistence-datastores.md`
**Scope:** System Lands (RBX) only.
**Status:** Research and proposals. Not canon; requires lead review and owner approval.

This report defines persistence beyond the brief save guidance in [02 — Portability architecture](02-portability-architecture.md), [11 — Region and world streaming](11-region-world-streaming.md), and [12 — NPC and off-screen simulation](12-npc-party-ai-offscreen-simulation.md). It also covers the colonies described in [19](19-colony-campsite-to-kingdom.md) without changing streaming or NPC simulation.

**Verified facts** carry source links and were read on 2026-12-28. **Proposals** and **estimates** are labeled separately. Reference games are inspiration only.

## 1. Documented Roblox limits and behavior (Q1) — verified facts

| Item | Documented limit or behavior | Source |
| --- | --- | --- |
| Names | Data store name, key name, and scope: **50 characters** each | [Limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits#data-limits) |
| Value size | **4,194,304 characters per key**. The best-practices page also describes this as a 4 MB object limit | [Limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits#data-limits), [Best practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices) |
| User metadata | Key name 50 characters; value 250 characters; total metadata size no more than **300 characters** | [Limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits#metadata-limits) |
| Per-key throughput | **25 MB per minute read**, **4 MB per minute write**, across all servers, measured over the last 60 seconds | [Limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits#throughput-limits) |
| Experience request limits | Standard data stores, requests per minute: read **300 + 40 × concurrent users**; write **300 + 20 × concurrent users**; list **300 + 2 × concurrent users**; remove **300 + 40 × concurrent users**. Game servers and Open Cloud share these budgets | [Limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits#access-limits) |
| Default server limits | Standard data stores, requests per minute: read, write, and remove **60 + 40 × players in server**; list **5 + 2 × players in server**. Creators can configure server limits | [Limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits#server-limits) |
| Request queues | Each throttling queue holds **30 requests**; further requests can be dropped | [Limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits#limits) |
| Total storage | **500 MB + 1 MB × lifetime users**. Counts compressed size of the latest version of each key. Superseded versions and deleted keys do not count, with an exception for data stores deleted through Open Cloud during their 30-day deletion period | [Limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits#storage-limits) |
| Versions | Standard data stores keep the first write to each key in each UTC hour as a version; later writes in that hour overwrite previous data. Superseded versions expire after **30 days**; the latest version never expires | [Versioning](https://create.roblox.com/docs/cloud-services/data-stores/versioning-listing-and-caching#versioning) |
| Cache | `GetAsync()` caches locally for **4 seconds** by default. Use uncached reads to verify a write whose result is uncertain | [Caching](https://create.roblox.com/docs/cloud-services/data-stores/versioning-listing-and-caching#caching) |
| Shutdown | The server waits **30 seconds** for `BindToClose()` callbacks before shutting down | [DataModel](https://create.roblox.com/docs/reference/engine/classes/DataModel#BindToClose) |
| Memory stores | Temporary data expires after up to **45 days** | [Choosing cloud services](https://create.roblox.com/docs/cloud-services/data-stores-vs-memory-stores) |

Other verified behavior:
- Data stores are shared across places and servers of a game and are accessible only from server scripts. [Data stores](https://create.roblox.com/docs/cloud-services/data-stores)
- `UpdateAsync()` rereads the key and retries its callback if another server changed the value. Returning nil cancels the write. It consumes both read and write budgets. Its callback must preserve existing user IDs and metadata if they should remain. [GlobalDataStore](https://create.roblox.com/docs/reference/engine/classes/GlobalDataStore#UpdateAsync), [Limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits#access-limits)
- Writes across different keys are not atomic. Roblox recommends one key per player when practical, splitting only when needed, using few data stores, and keeping automatic compression by not pre-compressing data. [Best practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices), [Limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits#storage-limits)
- Data stores support plain data and buffers. Strings must be valid UTF-8; do not store non-finite numbers. `HttpService:JSONEncode()` turns an empty table into an empty JSON array, and cyclic tables cause an error. These differences matter when empty inventories or collections are loaded. [Serialization](https://create.roblox.com/docs/cloud-services/data-stores/versioning-listing-and-caching#serialization), [HttpService](https://create.roblox.com/docs/reference/engine/classes/HttpService#JSONEncode), [Buffers](https://create.roblox.com/docs/reference/engine/libraries/buffer)
- Roblox's sample saves every **180 seconds** by default and recommends saving periodically, on leaving, on shutdown, and at critical checkpoints. It warns against replacing real data with fallback defaults after a failed load. [Player data](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing), [Best practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices)

**Not stated in the official pages consulted:** no fixed maximum number of data stores or keys was found; the best-practices page only notes a display threshold above 100 data stores in the manager. No built-in cross-key transaction was found. The private-server pages consulted do not specify what happens to game data if a private server's owner changes or its subscription ends.

Use DataStores for worlds. Memory stores may optionally hold temporary presence notices, but never the only copy of a world.

## 2. Reference games — verified facts

| Game | Save behavior |
| --- | --- |
| *RimWorld* | Players make named manual saves alongside numbered autosaves. The load list marks saves from a different version. Older saves may still work but can cause gameplay issues. |
| *Kenshi* | Continue opens the last save; Load Game lists saved files. Importing a save can help after installing mods or updating the game. |
| *Wartales* | The game has quick saves and manual saves. One troubleshooting guide reports that quick saving could overwrite a manual save, and player discussion describes location-triggered autosaves. |
| *Minecraft* | A seed generates the world. The Anvil format saves chunks in region files; previously generated terrain can differ from newly generated terrain when generation changes between versions. |

Sources: [RimWorld Save file](https://rimworldwiki.com/wiki/Save_file), [Kenshi Main Menu](https://kenshi.wiki/main-menu),  [Wartales troubleshooting](https://www.gamepressure.com/newsroom/potential-recovery-method-for-disappearing-save-in-wartales/z56618), [Wartales player discussion](https://steamcommunity.com/app/1527950/discussions/0/4032475816297509520/), [Minecraft seed](https://minecraft.fandom.com/wiki/Seed_(level_generation)), [Minecraft Anvil format](https://minecraft.wiki/w/Anvil_file_format).

**Opinion:** keep separate worlds simple for phone and Xbox, automate backups, and prevent automatic saves from overwriting a saved world the player intentionally protects.

## 3. Ownership and keys (Q2) — proposal

- A **world** has its own stable ID and belongs to the user who created it. Store that owner's numeric UserId, not a display name.
- Use two standard data stores: `SL_PlayerIndex` and `SL_Worlds`. Use separate stores for testing.
- Player index key: `User_<UserId>`. It lists that user's world IDs and small summaries: world name, last saved time, region, and party size.
- Show **3 world slots** from the start (decision 13). A slot is a separate world, not a manual snapshot.
- World root key: `w_<worldId>`. Use a 20-character world ID. A split section key is `w_<worldId>_<section>_<attempt>`, for example `w_0123456789abcdefghij_r01_3f9a21`. Check every generated key against the 50-character limit.
- Create a world by first recording a pending world ID in the player index, then writing the world root, then marking the index entry ready. If interrupted, the next session checks that same ID and finishes creation only if a confirmed read shows the root is missing. Never replace an existing world.

**Private servers:** Roblox's `PrivateServerId` remains consistent across instances of the same private server, while `JobId` identifies one running instance. `PrivateServerOwnerId` identifies the owner of a player-created private server and is 0 for standard or reserved servers. [DataModel](https://create.roblox.com/docs/reference/engine/classes/DataModel#PrivateServerId)

**Proposed private-server rules:**
- The host opens one of their own worlds in a private server. Do not use `PrivateServerId` as the world's identity, because the private server may end.
- If the host leaves or the private server closes, save and release the world. Visitors return to their own world selection.
- A different private-server owner does not automatically gain ownership of an existing world. Require an explicit, confirmed transfer by the world owner if transfers are added.
- **Visitors:** defer shared control for the first loop. Later, the owner may invite visitors; each visitor should have a separate character saved within that world. Whether visitors may move items, edit buildings, or pause remains an owner decision.
- Do not export characters or items between worlds initially, because that creates duplication risk.
- Free solo play must not depend on purchasing a private server. Roblox private servers can be free or charge a monthly Robux fee; the proposal is to use free private servers. [Private servers](https://create.roblox.com/docs/production/monetization/private-servers)
- Associate stored records with the relevant UserIds and use predictable key patterns so account-deletion requests can remove them. [Right to be forgotten](https://create.roblox.com/docs/cloud-services/data-stores/right-to-be-forgotten)

## 4. Engine-agnostic save structure (Q3) — proposal

| Section | Save | Do not save |
| --- | --- | --- |
| Header | World ID, owner and access list, save schema version, content version, world generator version, topology version, world seed, generation, simulation time, and the world's setup settings: the chosen preset, locked structural settings (world seed, region count, NPC population scale, starting region) and current rule settings (decision 42) | Engine instance references |
| Characters | Stable character IDs, position, stats, Health, Fatigue, satiety, wounds, relationships, equipment, current role; for every NPC and character, the seed and changed life history behind its individual status menu, including household and life circumstances | Rigs, animations, camera state |
| Titles and orders | Earned titles, companion defeat and recovery state, and saved unstarted troop orders | Visual effects of titles |
| Paths and skills | Active, Dormant, and Completed Paths in their slots for the player and NPCs (generated NPC history can be stored as a seed plus deltas); current steps; awarded one-time rewards; pending rewards; swap cooldowns; proficiencies and skills | Copies of Path definitions |
| Inventories and items | Each item stack's type, quantity, location, and relevant properties such as freshness or stolen status; containers, ground piles, carts, and caravan cargo | Aggregate UI views, redundant copies of the same item |
| Businesses and colonies | Buildings, stations, bills, committed work cycles, schedules, residents, housing, settlements, governors, supply routes | Rendered building parts; rebuildable caches |
| World deltas and discovery | Changed cells: harvested nodes, cleared obstacles, opened doors, defeated unique enemies, generated site loot; discovery by cell | Unchanged terrain, decorations, generated geometry |
| Quests, crime, factions | Quest states and reserved rewards, recorded crimes and who knows about them, notoriety and pending rumors, faction relations, territory, treaties | Derived map highlights |
| Randomness and events | State of each named seeded RNG stream, scheduled persistent events, event cooldowns | Presentation-only random effects |

Save every committed item transfer as part of one consistent snapshot. Store positions as region, local cell, tile, and plain numeric offsets. Use stable string IDs throughout ([02 §1.1](02-portability-architecture.md#11-inherited-system-lands-invariants)).

**World setup settings (decision 42).** Save the setup settings with the world, not with user preferences. Rule settings changed mid-game are written in the next consistent snapshot. Structural settings are locked at creation and are not changed by later loads or migrations. Settings that scale NPC count, creature density or settlement limits are clamped to hard caps sized for phone, Xbox and the save budget, both when the world is created and when a save is loaded.

Keep a root envelope from the first version: it contains either an inline world payload or a manifest listing section keys. Later sections can be added as empty collections through migration.

## 5. Size budgets (Q4) — estimates

All figures here are **estimates**, using 1 KB = 1,000 bytes of uncompressed JSON. They are planning assumptions, not measurements.

Assumed record sizes:
- Playable or important character: **3 KB**, including Paths, skills, and about 20 item stacks.
- Other individual NPC or resident: **1.5 KB**, including inventory and schedule.
- Changed cell: **200 bytes**.
- Settlement: **40 KB**, including buildings, storage, and several businesses, excluding residents.
- Global state: **10 KB** initially and **40 KB** for a kingdom, including quests, crime, factions, and RNG.
- Caravan in transit: **1.5 KB**.

| World | Estimated calculation | Estimated payload | Proposed budget |
| --- | --- | --- | --- |
| First small-party world | 3 × 3 KB party + 20 × 1.5 KB NPCs + 100 × 200 bytes cells + 10 KB global = 9 + 30 + 20 + 10 | **69 KB** | **200 KB** |
| One colony | Party and NPCs as above 39 KB + 30 residents × 1.5 KB = 45 KB + 1 settlement 40 KB + 500 cells × 200 bytes = 100 KB + 20 KB global | **244 KB** | **500 KB** |
| Kingdom with 6 settlements | Party 9 KB + 20 important NPCs × 1.5 KB = 30 KB + 180 residents × 1.5 KB = 270 KB + 6 × 40 KB settlements = 240 KB + 2,000 cells × 200 bytes = 400 KB + 20 caravans × 1.5 KB = 30 KB + 40 KB global | **1,019 KB** | **2 MB** |

Every NPC and character has its own LitRPG status menu and simulated life ([vision §5, owner decision 10](../vision.md#5-decisions--owner-2026-12-28)). The estimates above do not separately measure each NPC's generated life history and Paths. Store that history as a seed plus the changes that occur during play, and measure the added size before finalizing these budgets.

The estimates exclude discovery bitmaps because compact discovery data should be small relative to changed cells, but measure it in testing. For example, 10,000 cells stored as two-character text values would add about 20 KB before JSON overhead.

**Splitting:** keep a small world inline while its serialized payload is below **400 KB**. Split into logical sections when it exceeds that, or earlier if a write frequently approaches the per-key throughput limit. Split by core party state, individual regions, or groups of settlements. Target **no more than 500 KB per section**. If discovery or world deltas grow, split a region into groups of cells.

**Compression:** do not pre-compress saves, following Roblox's guidance. Prefer shorter repeated records and omit regenerated data. Consider binary buffers for discovery only if measurements show a need; keep the core representation portable.

## 6. Autosave and loading (Q5, part of Q6) — proposal

| Trigger | Proposed behavior |
| --- | --- |
| World creation | Save the initial world before enabling play |
| Periodic | Every **3 minutes** of real time, with a staggered start. Save changed data; if unchanged, refresh only the session lock when it needs renewal |
| Major events | After recruitment, Path changes, completing a quest, founding or transferring a settlement, launching an expedition, and ending combat |
| Rest and travel | After resting or crossing into another region, as already suggested in [11](11-region-world-streaming.md) |
| Tactical pause | Switching to top-down does not pause the game; only pressing pause does ([vision §5](../vision.md#5-decisions--owner-2026-12-28)). Pausing itself does not immediately write. It is a consistent point at which a pending save may run |
| Save and quit | Player-facing **Save and quit** button; show completion before returning to the menu |
| Player leaves or disconnects | Save when the owner leaves; save visitor state as well if visitors are added |
| Server shutdown | Stop simulation at a safe boundary, save the latest snapshot, and release the lock through `BindToClose()`, within Roblox's 30-second window |

Coalesce routine event saves: wait up to **15 seconds** and write one latest snapshot. Only one save for a world runs at a time. If another request arrives during a save, queue one later snapshot.

On loading, resume at the saved simulation time. Businesses and other world activity do not advance while the player is offline ([vision §5](../vision.md#5-decisions--owner-2026-12-28)).

Capture snapshots between simulation steps, after all parts of a transfer finish. If the captured snapshot is taken while the game continues running, mark only that snapshot's changes as saved.

**Request estimate:** an inline save is one `UpdateAsync()`, counting as one read and one write. One world saving every 3 minutes makes 20 periodic saves per hour. A 244 KB save uses far less than 4 MB of write throughput per minute. A split kingdom saving only changed sections avoids rewriting the entire world.

If the server request budget is low, delay routine saves and retain capacity for leaving and shutdown. Show a small saving indicator and a non-blocking warning after repeated failures. Do not interrupt combat with a modal.

## 7. Locking and failure recovery (Q6) — proposal

Roblox warns that loading the same data on two servers can cause data loss and item duplication, and describes session locking through atomic updates. [Session locking](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing#session-locking)

**Acquire a lock**
1. Use `UpdateAsync()` on the world root to check and set a lock containing the server's `JobId`, a unique session token, and an expiry time.
2. Proposed lease: **10 minutes**, renewed every **3 minutes**. Another server cannot load a world with a valid lock.
3. If the previous server crashed, let the player wait and retry. Taking an expired lock increments a session counter. Every later root write checks both the session token and counter, preventing an old server from publishing data.
4. Only a confirmed missing root for a newly created world may initialize new data. A failed read never creates a default world.

**Split-save commit**
1. Capture one snapshot and assign the next generation.
2. Write each changed section to a **new key** that includes the session counter, generation, and attempt number. Record the pending generation and keys in the root before writing sections, keeping a list so abandoned writes can be cleaned up. Never overwrite a published section. A server whose lock expired can therefore write only to its own keys.
3. Each section records world ID, section ID, generation, and a checksum.
4. After every required section write succeeds, update the root with `UpdateAsync()`. Check the lock and expected previous generation, then switch the manifest to the new generation. This single root update commits the whole world.
5. If a section fails, the current manifest remains unchanged. Retry with tracked keys or abandon the uncommitted sections.
6. If the final root update returns an error, read the root without cache. If it already contains the new generation, treat the save as committed; otherwise retry only while still holding the lock.

Unchanged sections remain referenced by the new manifest. Include the whole world in loading: read all referenced sections and validate them before starting play. Never start with a partial world.

**Retries:** retry transient failures with exponential backoff, jitter, and a proposed limit of 4 attempts. Keep retries ordered per world. Do not retry invalid data errors. Retry jitter is for network scheduling only and must not consume simulation RNG.

**Lock loss:** if another session owns the world, stop writing and tell the player the session ended. Do not overwrite the new owner's data.

**Backups and recovery**
- Retain the current and previous complete generations through the root manifest.
- Before migration, write a separate protected backup for that world.
- Roblox's automatic versions provide additional recovery, but different keys may have versions from different times. Restore a complete root manifest and only the section contents matching its recorded generations and checksums.
- Restore the **entire world** as a new committed generation after owner confirmation. Never restore one character's inventory independently, because an item could then exist both there and elsewhere.
- Clean up unreferenced sections only after a new commit and after confirming they are not referenced by current, previous, or protected backup manifests.
- Defer player-facing rollback to older snapshots in the first loop; keep recovery available to the owner later.

## 8. Migration plan (Q7) — proposal

1. **Inspect:** read the root and all sections without writing. Compare save schema, content, generator, and topology versions.
2. **No change:** load normally.
3. **Supported change:** preserve the original as a protected backup, then apply ordered migration steps to an in-memory copy. Validate the result as a whole.
4. **Content changes:** use explicit aliases for renamed stable IDs. If an item or Path is removed, provide a defined replacement or retain it in a stored recovery record. Never silently delete items or awarded Path progress.
5. **Terrain changes:** retain the saved generator version where possible. If topology changes, apply an explicit relocation map to characters, structures, storage, dropped items, stations, tasks, and queues. Check connectivity and that every item still has exactly one location.
6. **Commit:** publish the migrated world as a new generation while keeping the pre-migration backup until at least one later successful save. Roblox also recommends a data store snapshot before publishing storage changes; the lead performs any such operational step. [Versioning](https://create.roblox.com/docs/cloud-services/data-stores/versioning-listing-and-caching#snapshots)
7. **Refuse incompatible saves:** if the save is newer than the running game, or a required migration is missing or fails, release any lock without changing the world data. Show a clear message such as "This world needs a newer version of the game" or "This world could not be updated. Your saved world has not been changed." Offer retry, another world, or an available confirmed backup.

For a refused load, avoid changing even the lock if possible: inspect the root first with an uncached read. If compatibility can only be determined after acquiring the lock, release the lock and restore the previous lock state without altering payload or version fields.

After a successful load, rebuild runtime reservations and caches from saved committed work. Uncommitted reservations are released or recreated according to the saved job state; completed cycles are never repeated. Clarification, following [41](41-data-schemas-save-format.md): committed job and quest claims are saved as authoritative data, derived runtime reservations are rebuilt from them on load, and uncommitted claims are released.

## 9. Adapter boundary (Q8) — proposal

- The core produces and consumes plain data through the existing `Storage` port ([02 §3.3](02-portability-architecture.md#33-ports-the-core-may-need-from-the-outside)). Migrations live in the core's save module and can run offline.
- Define collections in the schema so the serializer knows whether an empty value is a list or a map. Normalize empty collections on load.
- The Roblox adapter handles DataStore names, UserIds, locks, retries, request budgets, and splitting. It receives plain snapshots and returns results such as saved, locked, incompatible, or temporarily unavailable.
- Future engines can implement the same port for file or cloud storage. Do not put Roblox buffers into the core format; use them, if ever needed, only in the adapter.
- All client requests pass through the server. This design requires no additional external API access.

## 10. Minimum first Valewood loop — proposal

| First loop | Deferred |
| --- | --- |
| All three world slots visible from the start, with no transfer of characters or items between worlds (decision 13) | Copying worlds and transferring ownership |
| Player index and one inline world root with the same envelope used by split saves | Enabling split writes, unless size testing requires them |
| Save characters, Paths, NPC life seeds and changes, inventories, discovery, cell deltas, quests, Gareth's tutorial state, and RNG | Business and colony records, added later as empty sections |
| Session lock, autosave, leave and shutdown saves, safe failure handling | Visitor participation |
| Previous complete backup, migration checks, and graceful refusal | Player-initiated rollback interface |
| Phone and Xbox: **Continue**, **Worlds**, **Save and quit**, and a small save indicator | Cross-world characters or trading |

For the inline form, keep the latest complete snapshot in the root. Periodically, for example every third periodic save, copy the last committed snapshot from the root into one separate backup key before writing the new snapshot. Replace a backup only with a validated committed snapshot. If the server stops between these writes, the root still contains either the previous or the new complete world. The root and backup are separate keys, so both count toward storage.

Give the first-loop loader the ability to read either inline or split envelopes, so later colony saves require adding sections rather than replacing the save system.

## Sources

- [Roblox: Data stores](https://create.roblox.com/docs/cloud-services/data-stores)
- [Roblox: Data store error codes and limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits)
- [Roblox: Data store versioning, listing, and caching](https://create.roblox.com/docs/cloud-services/data-stores/versioning-listing-and-caching)
- [Roblox: Data store best practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices)
- [Roblox: Player data and purchasing](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing)
- [Roblox: Choosing cloud services](https://create.roblox.com/docs/cloud-services/data-stores-vs-memory-stores)
- [Roblox: GlobalDataStore](https://create.roblox.com/docs/reference/engine/classes/GlobalDataStore)
- [Roblox: DataModel](https://create.roblox.com/docs/reference/engine/classes/DataModel)
- [Roblox: HttpService](https://create.roblox.com/docs/reference/engine/classes/HttpService)
- [Roblox: Buffers](https://create.roblox.com/docs/reference/engine/libraries/buffer)
- [Roblox: Right to be forgotten](https://create.roblox.com/docs/cloud-services/data-stores/right-to-be-forgotten)
