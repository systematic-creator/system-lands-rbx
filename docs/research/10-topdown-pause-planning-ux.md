# 10 — Top-down paused troop-planning UX for solo and private servers

**Target file:** `docs/research/10-topdown-pause-planning-ux.md`
**Scope:** System Lands (RBX) only. Research and design documentation only.
**Status:** A short UX specification with proposals for lead review. Nothing here is canon until the owner signs off.

**How to read this report.** **Verified facts** carry source links. **Opinion / proposal** is our specification proposal.

**Boundary.** Camera feel, switching between overhead and direct control, general selection controls, and a brief survey of pausing are covered by the camera and controls UX research (`docs/research/06-camera-controls-ux.md`). This report covers only the dedicated paused top-down planning mode, from entering pause through resuming.

**Canon respected.** Combat is real-time with tactical pause. In top-down view, paused play is for planning troop movement; unpaused with no plan, troops act automatically. World positions carry into combat, with no free repositioning at the start of a fight. The game is solo / private-server only at first, which allows planning to truly pause. Who controls the pause if a private server has more than one human player is an open question ([vision](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/vision.md); [01](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/01-unified-path-system.md)).

---

## 1. Wartales: what it does, and what transfers

**Verified facts**
- Wartales combat is turn-based and tactical, on a grid. Combat alternates between player and enemy turns; within a side's turn, units act by Initiative; each unit gets one movement and one action per turn ([Wartales Wiki: Combat](https://game.wiki/wartales/combat)).
- Before combat begins, the player can reposition units within the available deployment slots; some encounters restrict deployment or limit how many units start in combat ([Wartales Wiki: Combat Mechanics](https://wartales.fandom.com/wiki/Combat_Mechanics)).
- On the world map, the troop travels, and travelling affects Fatigue; the map records discovered and completed locations and is covered by fog of war until revealed ([Wartales Wiki: Exploration](https://wartales.fandom.com/wiki/Exploration)).

**Opinion / proposal**
- Wartales does **not** pause real-time combat, because its combat is turn-based. Its planning happens because turns wait for the player, and because deployment lets the player arrange units before a fight.
- **Transfers:** reading the battlefield from above, choosing which unit acts, seeing movement reach and destinations before committing, and planning positions.
- **Does not transfer:** deployment repositioning. System Lands carries world positions into combat with no free repositioning, so our planning must never move units while paused.
- **Does not transfer:** alternating turns and per-turn action limits. Our combat stays real-time after resume.

Reference points for real-time with pause: Dragon Age: Inquisition's tactical camera pauses the action so the player can assign orders, and holding a trigger advances time ([Codex: Tactical Camera](https://dragonage.fandom.com/wiki/Codex_entry:_Tactical_Camera)); Pillars of Eternity console radial menus pause automatically while open ([Pillars Wiki: Controls](https://pillarsofeternity.fandom.com/wiki/Controls)).

---

## 2. Pause → plan → resume flow

### 2.1 What the player can do while paused (proposal)

- Select one member, several members, or the whole party.
- Set a destination, or draw a route with waypoints.
- Queue actions at waypoints or at the end of a route (gather, haul, interact, attack target, hold, use skill).
- Reorder or cancel queued orders for a member.
- Undo the last planning change; clear all plans for the selection.
- Pan, zoom, and inspect units and targets without changing time.

Nothing moves while paused. Plans are shown as previews only.

### 2.2 Phone (touch) flow (proposal)

1. **Enter pause:** tap the Pause button (top corner, inside safe insets). Switching to top-down never pauses, and there is no setting for it (decision 5 in [vision §5](../vision.md#5-decisions--owner-2026-12-28)).
2. **Confirm paused state:** a "Paused — planning" banner appears; the world stops.
3. **Select:** tap a party member, or tap portraits in the party bar; tap "All" to select the party.
4. **Plan move:** tap a destination to set it; tap further points to add waypoints. Drag an existing waypoint to adjust it.
5. **Queue action:** long-press a target or waypoint to open a small action menu (move, gather, attack, interact, hold).
6. **Edit:** tap an order marker to select it; use Reorder, Delete, or Undo buttons on a bottom bar.
7. **Review:** each selected member shows a numbered route line with action icons.
8. **Resume:** tap Resume (same place as Pause). A short countdown (proposal: optional) lets the player get ready.
9. **Watch or intervene:** pause again at any time.

Gesture rule: one-finger drag on empty ground pans; taps place or select; waypoint drags start only on a waypoint handle, so panning never moves a plan.

### 2.3 Xbox controller flow (proposal)

1. **Enter pause:** press the Pause/plan button (for example Menu or a dedicated button; final mapping to be decided).
2. **Select:** bumpers cycle members; both bumpers select all; hold both bumpers and aim the reticle to pick one member. This applies only while no System menu is open; controller prompts show the bumpers' current action.
3. **Plan move:** move the ground reticle with the left stick; press A to set a destination; press A again on further points to add waypoints.
4. **Queue action:** press X on a target or waypoint to open the action radial.
5. **Edit:** press Y on an order marker to open edit options (reorder, delete); press B to undo the last change or cancel the current placement.
6. **Camera:** right stick pans; triggers zoom.
7. **Resume:** press the same Pause/plan button.

---

## 3. Previewing routes, destinations, and conflicts

**Opinion / proposal**
- **Route lines:** one coloured line per member, matching the member's portrait colour; numbered markers at waypoints.
- **Destinations:** a ring at the final destination with the member's portrait icon.
- **Action icons:** small icons on waypoints for queued actions.
- **Conflicts:** if two members' destinations are the same tile or their routes cross into a reserved spot, mark both destinations with a warning outline and a small icon; do not block the plan, because the resolver can adjust on resume.
- **Unreachable plans:** if a destination cannot be reached, show the route as dashed and mark the nearest reachable tile.
- **Enemy danger:** show enemy threat ranges as faint areas only while paused, if known to the party.
- **Phone:** keep lines thin but high contrast; show details for the selected member only, and faint lines for others, to avoid clutter.
- **TV:** use thicker lines and larger markers readable from a couch; show member names or portrait icons on destinations.

---

## 4. Automatic behaviour and interruptions (proposal)

**Recommended automatic-behaviour rule set**
1. **Resume with a plan:** each member follows its planned route and queued actions in order.
2. **Resume without a plan:** members follow their current role: follow the leader, hold, continue an assigned job, or defend themselves.
3. **Plan runs out:** the member falls back to its role behaviour; it does not start new risky actions on its own.
4. **Plan invalid** (target gone, path blocked): skip to the next queued order if still valid; otherwise fall back to role behaviour and show a small notice on the portrait.
5. **Interrupted by danger:** if a member is attacked, it defends itself or follows its role; its remaining plan is kept but paused for that member.
6. **Auto-pause option:** optional automatic pause when a party member is downed, a plan finishes, or a new enemy appears. Off by default in both exploration and combat. The exception is the optional auto-pause in the opening's first fights (decision 17). See [43 §6](43-accessibility-and-controls.md).
7. **Direct control:** switching to direct control of one character resumes real time; other members continue plans or roles.

---

## 5. Making clear that planned moves happen only after resuming

**Verified facts**
- World positions carry into combat; there is no free repositioning at the start of a fight ([05](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md)).

**Opinion / proposal**
- While paused, show planned routes as **ghost previews**: translucent path lines and ghost markers at destinations, while the characters stay where they are.
- Label the banner "Paused — plans run after Resume".
- On Resume, ghost markers become solid as members start moving.
- Never show a deployment phase or allow dragging characters while paused.
- If a fight starts while paused in planning, the fight begins from current positions when resumed.

---

## 6. Roblox pause constraints

**Verified facts**
- `RunService:Pause()` "pauses the experience's simulation if it is running, suspending physics and scripts," but it has **Plugin** security, so it is for Studio plugins, not game scripts ([RunService:Pause](https://create.roblox.com/docs/reference/engine/classes/RunService)).
- `AnimationTrack:AdjustSpeed()` with speed `0` pauses an animation ([AnimationTrack](https://create.roblox.com/docs/reference/engine/classes/AnimationTrack)).
- `ParticleEmitter.TimeScale` of `0` freezes the particle effect in time ([ParticleEmitter](https://create.roblox.com/docs/reference/engine/classes/ParticleEmitter)).
- `Workspace.DistributedGameTime` is the time the game has been running; on the server it is how long the server has been running ([Workspace](https://create.roblox.com/docs/reference/engine/classes/Workspace)).
- Streaming integrity: with `PauseOutsideLoadedArea`, the game pauses if a player moves into an area not yet streamed; `Player.GameplayPaused` reports that state ([Instance streaming](https://create.roblox.com/docs/workspace/streaming)). This is a streaming pause, not a gameplay planning pause.
- Dragonwilds added a pause in solo mode; its PlayStation listing says pausing works "(offline play only)" ([HowToVideoGame summary](https://howtovideogame.com/runescape-dragonwilds-solo-offline/)).

**Opinion / proposal — what the game must stop itself**
Because `RunService:Pause()` is not available to game scripts, implement a **game pause** controlled by the simulation layer:

| System | Pause approach (proposal) |
| --- | --- |
| Simulation clock | Advance the core simulation only with unpaused delta time; hunger, Fatigue, jobs, and day cycle use this clock |
| NPC and party AI | Skip AI decisions and order execution while paused |
| Movement | Stop issuing movement; hold Humanoids in place (for example zero move direction) |
| Physics | Anchor or hold moving physics objects the game controls; avoid relying on engine-wide physics pause |
| Animations | `AdjustSpeed(0)` on playing tracks; restore previous speed on resume |
| Particles and effects | Set `TimeScale` to 0 while paused; restore on resume |
| Projectiles | Prefer simulation-driven projectiles that stop with the clock; avoid physics-driven projectiles for gameplay |
| Cooldowns and timers | Measure with simulation time, not wall-clock time |
| Camera and UI | Keep running so the player can pan, zoom, and plan |
| Streaming | Keep streaming active so panning while paused still loads the world |

Also distinguish the planning pause from the streaming pause in UI text.

---

## 7. More than one human player in a private server (proposals, none decided)

| Option | How it works | Pros | Cons |
| --- | --- | --- | --- |
| A. No true pause with multiple players | Planning slows time or uses per-player planning without stopping the world | No one blocks others | Loses true pause |
| B. Host controls pause | Only the private-server owner can pause and resume | Simple authority | Other players wait without control |
| C. Anyone pauses, anyone resumes | Any player can toggle pause | Flexible | Conflicts and griefing |
| D. Anyone pauses, all must agree to resume | Pause by any; resume needs all players ready | Fair | Slow; one idle player blocks |
| E. Vote to pause | Pause starts if a majority agrees within a short time | Democratic | Slow in combat |
| F. Per-player planning overlay | Each player plans their own units while the world continues or slows | No blocking | Not a true pause |

Trade-off summary: for the first release the game is solo / private-server only, so a single player pause is enough. Multi-human rules can be decided later.

---

## 8. Open questions

- ~~Does entering top-down always pause?~~ Resolved by decision 5: switching to top-down does not pause.
- Should Resume have a countdown?
- Which automatic behaviours are allowed when a plan runs out?
- ~~Should auto-pause triggers be on by default?~~ Proposed resolution: off by default, except the optional auto-pause in the opening's first fights (§4).
- How are plans shown for members outside the current view?
- Multi-human pause rules, if private servers later allow more than one human player.

---

## 9. Sources

- System Lands (RBX) vision: https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/vision.md
- System Lands (RBX) 01 — Unified Path System: https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/01-unified-path-system.md
- System Lands (RBX) 05 — Original System Lands audit: https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md
- Wartales Wiki, Combat: https://game.wiki/wartales/combat
- Wartales Wiki, Combat Mechanics: https://wartales.fandom.com/wiki/Combat_Mechanics
- Wartales Wiki, Exploration: https://wartales.fandom.com/wiki/Exploration
- Dragon Age Wiki, Codex entry: Tactical Camera: https://dragonage.fandom.com/wiki/Codex_entry:_Tactical_Camera
- Pillars of Eternity Wiki, Controls: https://pillarsofeternity.fandom.com/wiki/Controls
- Roblox Creator Docs, RunService: https://create.roblox.com/docs/reference/engine/classes/RunService
- Roblox Creator Docs, AnimationTrack: https://create.roblox.com/docs/reference/engine/classes/AnimationTrack
- Roblox Creator Docs, ParticleEmitter: https://create.roblox.com/docs/reference/engine/classes/ParticleEmitter
- Roblox Creator Docs, Workspace: https://create.roblox.com/docs/reference/engine/classes/Workspace
- Roblox Creator Docs, Instance streaming: https://create.roblox.com/docs/workspace/streaming
- RuneScape Dragonwilds solo play summary: https://howtovideogame.com/runescape-dragonwilds-solo-offline/
