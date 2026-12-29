# 11 — Region structure and streaming for a Roblox open world

**Target file:** `docs/research/11-region-world-streaming.md`
**Scope:** System Lands (RBX) only. Research and design documentation only.
**Status:** Findings and proposals for lead review. Nothing here is canon until the owner signs off.

**How to read this report.** **Verified facts** carry source links. **Opinion / proposal** is our reading. Tile size and region sizes are presented as **options**, not fixed values.

**Boundary.** This report starts from the cell and camera-streaming findings in [04 — Roblox technical research](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/04-roblox-camera-controls-streaming.md) and does not repeat them: engine streaming settings, the replication-focus fix for the overhead camera, the server-side 3×3 cell lifecycle, and party AI budgets. Art direction and readability belong to the Valewood art direction research, and camera feel to the camera and controls UX research. NPC and party AI budgets are mentioned only where they affect region streaming.

---

## 1. Summary (proposal)

- Keep **one Roblox place** for the first version and for later regions, and use engine instance streaming plus the game's own server-side cell lifecycle from 04. Separate places add loading screens and break the sense of a continuous world.
- Keep the existing **World → Region → Local Cell → Tile** structure. A region is a rectangle of 32×32-tile cells with metadata: biome, neighbours, entry roads, settlements, discovery state.
- Regions connect through **continuous roads**, rivers and bridges, and landmarks. Boundaries are marked in the world (terrain change, signs, landmarks), not by loading screens.
- Saves stay **seed plus deltas**, split by region and cell so that only changed cells are stored.
- Tile size affects region size and travel time; section 7 gives options.

---

## 2. How the reference games organize regions

**Verified facts**
- **Wartales:** the world is divided into distinct regions, each with its own level range, factions, quests, and resources; regions are loosely ordered by difficulty, and new warbands begin in Tiltren County before venturing into neighbouring territories ([Wartales Wiki: Regions](https://game.wiki/wartales/regions)). The world map records discovered and completed locations; undiscovered areas are obscured by fog of war; terrain affects sight distance, with forest cover restricting visibility and elevation influencing the revealed area ([Wartales Wiki: Exploration](https://wartales.fandom.com/wiki/Exploration)).
- **Kenshi:** the continent is divided into 69 named regions, with towns, villages, and ruins scattered across them; the whole map is open from the start. A region decides which squads roam, the weather, and ore availability; world states can change a region's squads ([Kenshi.zone: Locations](https://kenshi.zone/en/locations)). Map items mark settlements or ruins on the world map ([Kenshi.zone: Maps](https://kenshi.zone/en/item-maps)).
- **RuneScape: Dragonwilds:** regions were added over updates; each region has a power level, and some later regions are reached through quests or gates, for example passing gates after defeating a boss. The in-game map shows only what has been discovered; the rest stays under grey fog. Lodestones serve as travel points ([Space-Node map guide](https://space-node.net/blog/dragonwilds-map-guide-2026)).
- **Romestead:** four biomes in Early Access, ordered by progression; the Desert is entered by breaking a Satyr barricade; gear decides when players move on ([Romestead guide hub](https://www.gamebrief.net/blog/romestead-complete-guide-hub)).

**Opinion / proposal**
- Common pattern: regions are **named areas with their own identity and difficulty**, connected by travel on foot, with **discovery shown on a map** and fog for the unknown.
- Gates exist in some references (barricades, quest gates). For a freedom-first game, prefer **soft gates** (danger, terrain, roadblocks such as the clearable fallen tree) over hard locks, unless the owner decides otherwise.
- System Lands already has roads continuous across cells and a discovery model where preview cells show terrain only ([05](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md)).

---

## 3. Proposed multi-region world structure (proposal)

| Level | Contents | Persistence |
| --- | --- | --- |
| **World** | World seed, list of regions, region graph (neighbours and connections), global time | Seed, global state |
| **Region** | Region ID (stable string), biome, cell rectangle (origin and size in cells), neighbours, entry and exit roads, NPC settlements, allowed player settlement sites, discovery state | Region metadata + discovery deltas |
| **Local Cell** | 32×32 tiles: terrain, walkability, resource nodes, structures, dropped items, jobs | Cell deltas only if changed |
| **Tile** | Terrain type, traversability inputs | Generated from seed unless changed |

**First version (proposal)**
- One region: **Valewood**, with its existing opening route (Awakening Clearing, ruined village, tracks east toward the Guild Outpost).
- Region edges in Valewood show the direction of later regions (roads leading out, landmarks), but later regions are not built yet.

**Later regions (proposal)**
- Add regions adjacent to existing ones, connected by roads that continue across the boundary.
- Reserve cells for NPC settlements and for optional player settlements; store settlement ownership and growth stage in region data so a kingdom with multiple settlements can be represented later.
- Keep stable string IDs for regions, cells, settlements, and structures ([02 §1.1](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/02-portability-architecture.md)).

---

## 4. One place vs separate places

**Verified facts**
- Roblox supports places up to 100 MB; very few places reach this limit ([Place size limit](https://create.roblox.com/docs/projects/place-files)).
- `TeleportService:TeleportAsync()` teleports users between places; users see the standard Roblox loading screen while the new place loads; secure data such as inventory must be kept through data stores or memory stores; teleport data is visible to the client and unencrypted ([Teleport between places](https://create.roblox.com/docs/projects/teleport)).
- Teleports can only happen between places in the same experience, and can fail, so they should be wrapped in protected calls ([Teleport between places](https://create.roblox.com/docs/projects/teleport)).
- Design for performance notes that breaking large places into multiple places can reduce initial join times but adds join times when teleporting, and memory benefits vary depending on streaming ([Design for performance](https://create.roblox.com/docs/performance-optimization/design)).
- Instance streaming selectively loads and unloads parts of the data model and is the highest-impact mechanism for client memory ([Improve performance](https://create.roblox.com/docs/performance-optimization/improve)).

| Option | Server and memory | Loading | Continuous world | Complexity |
| --- | --- | --- | --- | --- |
| **One place, streaming + cell lifecycle** | Server holds world data; instances created per active window | No loading screen between regions | Yes | One world model; must manage memory |
| **Separate places per region** | Each place holds fewer instances | Loading screen at each boundary; teleport failures possible | No, broken by loading | Save handoff between places; duplicated setup |
| **Hybrid** (main world place + separate places for special interiors or raids) | Special areas isolated | Loading only for special areas | Mostly | Moderate |

**Opinion / proposal:** use **one place** for regions. Consider separate places only for special enclosed areas later, if measurement shows memory problems that streaming cannot solve.

---

## 5. Crossing a region boundary

**Verified facts**
- Streaming follows replication foci; extra foci cost server work; `Player:RequestStreamAroundAsync()` prefetches an area, with a temporary effect and no guarantee ([04 §3.1](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/04-roblox-camera-controls-streaming.md); [Streaming techniques](https://create.roblox.com/docs/workspace/streaming/techniques)).
- Predictive streaming is opt-in and can reduce streaming pauses and visual pop-in ([Instance streaming](https://create.roblox.com/docs/workspace/streaming)).
- With `PauseOutsideLoadedArea`, the game pauses if a player moves into an area not yet streamed to them ([Instance streaming](https://create.roblox.com/docs/workspace/streaming)).
- 04 recommends a server-created focus part that follows the overhead camera's ground focus, a 3×3 active cell window, staggered instantiation, and writing deltas back when a cell leaves the window ([04 §3.2–3.3](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/04-roblox-camera-controls-streaming.md)).

**Traversal flow (proposal)**
1. **Approach:** when the party comes within a set distance of a region boundary, the server loads the neighbouring region's edge cells' **data** (generated from seed plus deltas).
2. **Prefetch:** instantiate the edge cells in staggered batches ahead of the party; optionally request streaming around the boundary ahead of travel.
3. **Cross:** the active window shifts across the boundary as usual; region metadata (name banner, music, ambience) changes without stopping play.
4. **Leave behind:** cells of the old region leaving the window write deltas and are unloaded or pooled.
5. **Top-down view:** because the overhead camera can look ahead toward the boundary, prefetch in the camera's look direction as well as the party's movement direction, using the camera focus from 04.
6. **Ground-level view:** prefetch along the direction of travel and along roads leading out.
7. **Fallback:** if content is not ready, rely on streaming integrity pause rather than showing holes, and log it for testing.

---

## 6. Discovery, maps, fog, persistent changes, and saves

**Verified facts**
- Data stores: data store name, key name, and scope are limited to 50 characters each; a key value is limited to 4,194,304 characters; per-key throughput is 25 MB per minute read and 4 MB per minute write; total storage limit is 500 MB + 1 MB × lifetime users ([Data store limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits)).
- Saves store the world seed and persistent deltas; terrain or topology changes must explicitly migrate affected state; refuse incompatible saves gracefully ([02 §1.1](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/02-portability-architecture.md)).
- Preview cells show terrain only; camera panning must not reveal undiscovered cells ([05 §4](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md)).
- References: Wartales and Dragonwilds maps hide undiscovered areas with fog ([Exploration](https://wartales.fandom.com/wiki/Exploration); [Space-Node](https://space-node.net/blog/dragonwilds-map-guide-2026)).

**Opinion / proposal**
- **Discovery state:** store per cell a small state (undiscovered, seen as terrain preview, explored), packed into compact arrays per region.
- **Map:** a region map showing discovered cells, known roads, settlements, and markers; fog over undiscovered cells.
- **Persistent changes:** record deltas per cell (harvested nodes, cleared roadblocks, built structures, dropped items, settlement changes).
- **Save layout:** one save index (version, seed, party state, region list) plus one entry per region or group of cells, so saves stay well under the per-key limit as regions grow. Keep content/schema version separate from save version.
- **Save timing:** save on rest, on return to camp, on region crossing, and periodically; batch writes to respect throughput.
- **Migration:** if region layout changes, migrate affected cells and entities explicitly.

---

## 7. Tile-size options and travel time

**Verified facts**
- 04 assumes **4 studs per tile** as an assumption to confirm: one cell is 128 × 128 studs and a 3×3 window is 384 × 384 studs ([04](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/04-roblox-camera-controls-streaming.md)).
- Roblox terrain is made of voxels that are 4×4×4 stud regions ([Terrain](https://create.roblox.com/docs/parts/terrain)).
- The audit gives no Roblox stud size ([05 §4](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md)).
- The legacy 5×5 Valewood is superseded ([05 §6](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md)).

| Option | Studs per tile | Cell size | Terrain voxel relation | Effect (proposal) |
| --- | --- | --- | --- | --- |
| A | 4 | 128 studs | One tile equals one voxel width | Baseline from 04; characters need readable scale |
| B | 2 | 64 studs | Two tiles per voxel width | Smaller world, shorter travel, less terrain detail per tile |
| C | 8 | 256 studs | Two voxels per tile width | Larger spaces, longer travel, more streaming distance |

**Opinion / proposal**
- Travel time across a region depends on tile size × tiles across × movement speed. Measure walking time across a cell on the baseline devices for each option.
- Check character height relative to tile size so characters read well from overhead.
- Do not fix a value here; decide after a scale test.

---

## 8. Risks

- Memory growth as more regions' data and deltas accumulate.
- Pop-in or streaming pauses at boundaries, especially in top-down view looking ahead.
- Save size growth across many regions if deltas are not compact.
- Region boundary seams in terrain or roads.
- Discovery rules conflicting with camera panning.
- Tile-size choice affecting both readability and performance.

---

## 9. Device test checklist

Test on a real low-end Android phone and an Xbox; the Studio Performance Simulator does not simulate CPU or GPU speed ([04](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/04-roblox-camera-controls-streaming.md)).

- [ ] Walk across a region boundary in third person: record frame-time spikes and any streaming pause.
- [ ] Cross the boundary in top-down view, panning ahead: check pop-in.
- [ ] Cross back and forth several times: check memory returns to baseline (Developer Console memory categories).
- [ ] Pause planning in top-down near a boundary: confirm streaming continues and plans preview correctly.
- [ ] Measure instance count and draw calls in the 3×3 window at the boundary.
- [ ] Save and reload after changing both regions: confirm deltas restore.
- [ ] Check save size after exploring several regions.
- [ ] Measure travel time across one cell and across the region for each tile-size option.
- [ ] Check discovery fog does not reveal undiscovered cells when panning.

---

## 10. Sources

- System Lands (RBX) vision: https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/vision.md
- System Lands (RBX) 02 — Portability architecture: https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/02-portability-architecture.md
- System Lands (RBX) 04 — Roblox technical research: https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/04-roblox-camera-controls-streaming.md
- System Lands (RBX) 05 — Original System Lands audit: https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md
- Wartales Wiki, Regions: https://game.wiki/wartales/regions
- Wartales Wiki, Exploration: https://wartales.fandom.com/wiki/Exploration
- Kenshi.zone, Locations: https://kenshi.zone/en/locations
- Kenshi.zone, Maps: https://kenshi.zone/en/item-maps
- Space-Node, RuneScape Dragonwilds map guide: https://space-node.net/blog/dragonwilds-map-guide-2026
- Romestead guide hub: https://www.gamebrief.net/blog/romestead-complete-guide-hub
- Roblox Creator Docs, Place files: https://create.roblox.com/docs/projects/place-files
- Roblox Creator Docs, Teleport between places: https://create.roblox.com/docs/projects/teleport
- Roblox Creator Docs, Design for performance: https://create.roblox.com/docs/performance-optimization/design
- Roblox Creator Docs, Improve performance: https://create.roblox.com/docs/performance-optimization/improve
- Roblox Creator Docs, Instance streaming: https://create.roblox.com/docs/workspace/streaming
- Roblox Creator Docs, Streaming techniques: https://create.roblox.com/docs/workspace/streaming/techniques
- Roblox Creator Docs, Data store error codes and limits: https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits
- Roblox Creator Docs, Terrain: https://create.roblox.com/docs/parts/terrain
