# 02 — Engine-Agnostic Portability Architecture (proposal)

> **Decision 62 (owner, 2026-12-28):** Perception (stat ID `PERCEPTION`) is the 12th core stat. Where this document lists 11 stats or derives awareness or Observation checks from WIS, [vision §5](../vision.md#5-decisions--owner-2026-12-28) and the [first-loop spec §3.4](../design/first-loop-spec.md#34-character-stats-proficiencies-and-skills) now govern: the 12 stats are STR, DEX, CON, WIS, INT, END, CHA, VITALITY, AGILITY, REFLEX, WILLPOWER and PERCEPTION, and a person's Perception = K(PERCEPTION) + Observation − 1.

**Status:** Pre-build research proposal for owner sign-off. No game code exists yet. This document defines where code *will* live so the Roblox build can later be ported to Godot or Unity by swapping adapters and presentation, not by rewriting the System.

**Goal:** Roblox is the proving ground (Android, Xbox, and PC play from day one). If the game proves fun, the design, data, and simulation should carry over to a standalone engine with as little rework as possible.

---

## 1. Principles

1. **Pure core.** All System rules (Paths, slots, Dormant, rewards, stats, proficiencies, skills, evolutions, merges), content schemas, and simulation logic (party orders, gathering, hauling, crafting, construction, cell streaming decisions, saves as data) live in `shared/system/` and `shared/sim/`.
2. **Zero engine imports in the core.** Core modules never call `game`, `workspace`, `script`, `Instance`, `Vector3`, `CFrame`, `task`, `tick`, `os`, `Random` from Roblox, services, or any Roblox datatype. They use plain Luau tables, numbers, strings, and booleans.
3. **Explicit inputs and outputs.** The core is driven by **commands** (for example `EquipPath`, `RecordAction`, `ChooseReward`) and returns **events** (for example `PathTierCompleted`, `RewardGranted`). It never reaches out to UI, sound, or storage.
4. **Time and randomness are injected.** The core receives `now` and a seeded random generator from the caller, so results are deterministic and testable.
5. **Data is plain and mirrorable.** Content (Paths, rewards, skills, recipes, stats, cell templates) is Luau tables that map 1:1 to JSON. A JSON mirror can be generated for other engines.
6. **Adapters at the edges.** `roblox/` translates engine input into commands, renders events, and handles DataStores, camera, UI, and replication.
7. **Enforced, not promised.** CI checks that core files contain no forbidden engine references, and the core test suite runs offline in Lune.

---

### 1.1 Inherited System Lands Invariants

Carried over from the original System Lands (see [05 — Original System Lands audit](05-original-system-lands-audit.md)). These apply in the engine-agnostic core on every engine.

- **Physical material accounting.** Every material consumed, produced, moved, dropped, or saved has a real **source** and **destination**. Reservations and claims stop two workers or jobs from taking the same unit. Cancelling a job releases its claims and keeps items already moved; committed cycles do not refund consumed inputs. Characters keep individual inventories: the UI may show an aggregate view, but there is **no shared or teleporting inventory**. An ordinary ground pile holds at most **4 distinct stacks**; overflow goes to nearby tiles through a deterministic search.
- **Stable string IDs.** Persistent content and entities use stable string IDs, never array indices or engine instance identity.
- **Seed-plus-delta saves.** Save the world seed and persistent deltas; regenerate terrain instead of storing every tile or any art. Keep content/schema version separate from save version. Terrain or topology changes must explicitly relocate or migrate all affected state (characters, structures, storage, dropped items, workstations, tasks, and queues). Refuse an incompatible save gracefully with a clear reason, leave the original save untouched, and never partially load it. Rebuild runtime reservations and caches on load.
- **`is_walkable` vs. `is_traversable`.** `is_walkable` is the terrain question (could a character ever stand here?), used by world generation and its invariants. `is_traversable` is the runtime question (can a character stand here now, given dynamic obstructions?), used by movement, reservations, path destinations, and item placement. A blocking world object does not change the underlying terrain.
- **Per-cell orthogonal walkable connectivity.** Every walkable tile in a cell connects to that cell's main walkable component through orthogonal neighbors. A detour through a neighboring cell, or a diagonal-only link, does not satisfy this.
- **Deterministic seeded RNG.** Simulation randomness uses only seeded RNG streams whose state is saved. Never use unseeded randomness in the simulation.

**Signed-off canon affecting the core (2026-12-28):** combat is **real-time with tactical pause**. Proficiencies remain the underlying tracks, and Professions are folded into **Profession Paths**, unlocked by viable activities that often combine several proficiencies. **Essence** is folded into **Race Level**; **Insight** remains separate Class Path progress. See [01 — Unified Path System](01-unified-path-system.md).

**Note on reservations (proposed clarification).** Clarification, following [41](41-data-schemas-save-format.md): committed job and quest claims are saved as authoritative data, derived runtime reservations are rebuilt from them on load, and uncommitted claims are released.

## 2. Proposed repository structure

```
system-lands-rbx/
├─ README.md
├─ docs/
│  ├─ research/                 # pre-build research (this folder)
│  │  ├─ 01-unified-path-system.md
│  │  ├─ 02-portability-architecture.md
│  │  └─ 03-external-agent-briefs.md
│  ├─ DESIGN_BIBLE.md           # after sign-off: merged System Lands + Path design
│  ├─ DECISIONS.md              # owner decisions, dated
│  └─ PORTING.md                # porting checklist (section 6)
├─ shared/                      # ENGINE-AGNOSTIC. Pure Luau, --!strict.
│  ├─ system/                   # the Great System rules
│  │  ├─ stats/                 # 11 stat ids, stat parts, USP allocation
│  │  ├─ proficiencies/         # proficiency registry, acquisition policy, progress
│  │  ├─ skills/                # skill defs, levels, grades, slots, evolutions, merges
│  │  ├─ paths/                 # Path defs, slots, steps, Tiers, Dormant, Insight, rewards
│  │  ├─ classes/               # class records, Class Path offers and weighting
│  │  ├─ professions/           # Profession Paths and their activity unlocks
│  │  └─ rewards/               # reward granting, choices, banking, caps
│  ├─ sim/                      # simulation logic
│  │  ├─ party/                 # roster, orders, formations, follower behaviour rules
│  │  ├─ world/                 # World → Region → Cell → Tile model, streaming decisions
│  │  ├─ work/                  # gathering, hauling, storage, crafting, construction
│  │  ├─ survival/              # hunger, food value, Fatigue rules
│  │  ├─ combat/                # combat rules (real-time with tactical pause)
│  │  └─ time/                  # simulation clock as plain numbers
│  ├─ data/                     # content tables (Luau) — source of truth
│  │  ├─ stats.luau
│  │  ├─ proficiencies.luau
│  │  ├─ skills.luau
│  │  ├─ paths/                 # one file per Path category
│  │  ├─ classes.luau
│  │  ├─ professions.luau
│  │  ├─ recipes.luau
│  │  ├─ merges.luau
│  │  └─ cells/                 # cell templates, region layout
│  ├─ schema/                   # validators for data tables and save data
│  ├─ save/                     # save format, versioning, migrations (plain tables)
│  └─ api/                      # the only entry points: commands in, events out
│     ├─ commands.luau
│     ├─ events.luau
│     └─ session.luau           # holds simulation state; step(commands, now) -> events
├─ roblox/                      # ROBLOX ADAPTERS AND PRESENTATION
│  ├─ server/                   # session host, DataStore adapter, authority checks
│  ├─ client/
│  │  ├─ camera/                # overhead command ↔ 3rd/1st-person zoom
│  │  ├─ input/                 # touch, gamepad, keyboard/mouse → commands
│  │  ├─ ui/                    # HUD, Paths screen, party panels
│  │  ├─ render/                # world/cell rendering, characters, effects
│  │  └─ audio/
│  ├─ shared/                   # remotes, replication DTOs
│  └─ places/                   # Rojo project files
├─ tools/
│  ├─ export-json/              # writes shared/data as JSON mirror (Lune)
│  ├─ check-boundaries/         # fails if shared/ references engine APIs
│  └─ sim-runner/               # runs scripted command sequences headless (Lune)
├─ tests/
│  ├─ shared/                   # core tests, run in Lune
│  └─ roblox/                   # adapter tests
├─ data-mirror/                 # generated JSON (build output, or committed for ports)
├─ rokit.toml
├─ selene.toml
└─ stylua.toml
```

Dependency direction (allowed arrows only):

```
roblox/*  ──►  shared/api  ──►  shared/system, shared/sim  ──►  shared/data, shared/schema
tools/*   ──►  shared/*
```

`shared/` never imports from `roblox/`.

---

## 3. Module boundary contract

### 3.1 Commands (examples)

| Command | Payload (plain data) |
| --- | --- |
| `RecordAction` | `{ characterId, actionId, targetId, difficulty, alliesNearby, now }` |
| `EquipPath` | `{ characterId, pathId, slot }` |
| `UnequipPath` | `{ characterId, pathId }` |
| `ChooseReward` | `{ characterId, rewardId, optionIndex }` |
| `ClaimBankedReward` | `{ characterId, rewardId }` |
| `AllocateStatPoint` | `{ characterId, statId }` |
| `IssuePartyOrder` | `{ characterIds, order, target }` |

### 3.2 Events (examples)

| Event | Payload |
| --- | --- |
| `PathStepsGained` | `{ characterId, pathId, steps, tier, tierSteps }` |
| `PathTierCompleted` | `{ characterId, pathId, tier, rewards }` |
| `RewardPending` | `{ characterId, rewardId, options }` |
| `PathWentDormant` | `{ characterId, pathId, keptTier }` |
| `ClassPathOffered` | `{ characterId, options }` |
| `SkillEvolved` | `{ characterId, fromSkill, toSkill }` |

### 3.3 Ports the core may need from the outside

The core defines small interfaces; each engine supplies implementations:

| Port | Roblox implementation | Future engine |
| --- | --- | --- |
| `Clock` | passes server time in as `now` | engine time |
| `Rng` | seeded pure-Luau generator held in state | same generator, ported |
| `Storage` | DataStore adapter saves `session:serialize()` | file/cloud save |
| `Log` | optional sink | optional sink |

---

## 4. Data format and JSON mirror

- Content tables use only JSON-compatible values: objects with string keys, arrays, strings, finite numbers, booleans. No functions, no cyclic tables, no engine datatypes.
- Stable string ids (`path.bow.basic`, `skill.aimed_shot`, `stat.DEX`).
- Every table carries `schemaVersion`.
- `tools/export-json` writes `data-mirror/**.json` with sorted keys for stable diffs.
- Save data is also plain tables with `saveVersion` and migrations in `shared/save/`, so a port can read old Roblox saves after export.

Example Path row (illustrative, not final):

```json
{
  "id": "path.bow.basic",
  "name": "Path of the Bow",
  "category": "general",
  "tags": ["combat", "bow"],
  "grade": "basic",
  "tierSteps": [10, 30, 60, 100, 150],
  "unlock": { "action": "bow_hit", "count": 10 },
  "tiers": [
    { "tier": 1, "rewards": [{ "type": "perk", "id": "perk.bow_draw_speed", "value": 0.05 }] },
    { "tier": 2, "rewards": [{ "type": "stat", "stat": "DEX", "value": 1 }] }
  ]
}
```

---

## 5. Boundary enforcement

1. **Static check:** `tools/check-boundaries` scans `shared/` for forbidden identifiers (`game`, `workspace`, `Instance`, `Vector3`, `CFrame`, `Color3`, `Enum`, `task.`, `tick(`, `Random.new`, `script`, `require` paths into `roblox/`). Any hit fails CI.
2. **Offline tests:** `tests/shared` runs under Lune with no Roblox runtime. If a core module secretly needs Roblox, the tests fail.
3. **Determinism test:** the same command script and seed produce identical event logs and serialized state across runs.
4. **Schema validation:** all data tables and saves validate against `shared/schema`.
5. **JSON round-trip:** export to JSON and re-import gives identical tables.

Luau note for ports: keep to syntax that translates cleanly (typed tables, no reliance on Roblox-specific library extensions). Record any Luau-only feature used in `docs/PORTING.md`.

---

## 6. Porting checklist (Roblox → Godot or Unity)

**Carries over with little or no change**
- [ ] Design bible, Path/Class/Profession spec, balance numbers, reward tables.
- [ ] All content data via the JSON mirror (stats, proficiencies, skills, Paths, classes, professions, recipes, merges, cell templates).
- [ ] Save format and migrations (after exporting saves).
- [ ] Test scenarios and expected event logs from `tools/sim-runner` (golden logs to verify the port).

**Translate (logic same, language changes)**
- [ ] `shared/system` Luau → GDScript/C# (or run Luau via an embedded runtime if acceptable).
- [ ] `shared/sim` Luau → target language.
- [ ] Seeded RNG reproduced exactly, or golden logs regenerated and re-balanced.

**Rebuild (engine-specific)**
- [ ] Camera: overhead command view, zoom transition, 3rd/1st-person control.
- [ ] Input mapping for touch, gamepad (Xbox), keyboard/mouse.
- [ ] UI screens and controller focus navigation.
- [ ] 3D world rendering, lighting, characters, animation, VFX. Roblox primitives are placeholders, so art is rebuilt or re-authored.
- [ ] Audio playback.
- [ ] Cell streaming implementation (the streaming *decisions* stay in `shared/sim/world`).
- [ ] Save storage, accounts, platform packaging (Android, Xbox, PC).
- [ ] Physics/collision and navigation, matched to the core's tile model.

**Verify**
- [ ] Ported core passes the same test scenarios and golden logs.
- [ ] Data mirror loads with no manual edits.
- [ ] Playtest on phone and controller.

---

## 7. Single-player note

The game is single-player with AI companions. Even so, keep simulation authority in one session object (`shared/api/session`) and treat the Roblox client as presentation. This keeps the core independent of Roblox replication and makes a later port, or optional co-op, simpler.

---

## 8. Decisions for owner sign-off

1. Folder layout above (`shared/` pure core, `roblox/` adapters).
2. Commit the generated JSON mirror, or generate it only in CI and at port time?
3. Strict boundary check in CI from the first code commit.
