# system-lands-rbx: Roblox Technical Research

**Scope.** Two tracks for the *System Lands (RBX)* proving ground: a single-player LitRPG where the player commands a party of up to about 6 from a high, isometric-style overhead camera and can zoom into first- or third-person direct control of one character. Targets are Android touch and Xbox gamepad, with PC later. The world streams in cells of 32×32 tiles.

**How this was verified.** API names, enum values, and limits were checked against the official Roblox Creator Documentation source (the public `Roblox/creator-docs` repository, commit `c8bbcdb`, dated 2026-12-26) and against Roblox DevForum posts, fetched live on 2026-12-28. Anything that is a design recommendation rather than a documented engine fact is marked **(recommendation)** or **(starting value to tune)**. Roblox does not publish official part-count, draw-call, or RAM budgets for Android, so this report gives no invented budgets. It gives measurement methods instead.

**Assumption to confirm.** The design docs say a cell is 32×32 tiles but do not give a tile size in studs. The stud figures below assume **4 studs per tile**, so one cell is **128 × 128 studs** and a 3×3 window is **384 × 384 studs**. Scale them if the tile size differs.

---

## 1. Executive Summary

**Track 1 (camera and controls).** Run one custom camera rig on `Enum.CameraType.Scriptable`, updated from `RunService:BindToRenderStep` at `Enum.RenderPriority.Camera.Value + 1`. Drive it with a single scalar, `zoomT` (0 = overhead, 1 = direct control), that blends camera distance, pitch, field of view, and the look-at target. Use frame-rate-independent exponential smoothing. Do not use orthographic projection: the docs say it is a Studio beta and published games can't use it yet, so get the isometric look from a high pitch plus a narrower FOV. Turn off default character movement with `StarterPlayer.DevTouchMovementMode = Enum.DevTouchMovementMode.Scriptable` and `DevComputerMovementMode = Enum.DevComputerMovementMode.Scriptable`, and hide the touch thumbstick and jump button with `GuiService.TouchControlsEnabled = false`. Route all input through one input router with a context per camera mode. On Xbox overhead mode, use a custom ground reticle moved by the left stick, not the Gamepad Virtual Cursor, which is built for UI. Keep the player's `Player.Character` as the party leader and never swap `Player.Character` to possess someone. Possession only changes which party rig receives movement input.

**Track 2 (streaming and party AI).** Keep `StreamingEnabled` on with Roblox's recommended settings. The game's own cell system is the **server-side data and simulation** layer (tile data, settlement state, off-screen party tasks). It should not try to replace engine streaming for visuals. Because the overhead camera can pan away from the character, give the player a server-created, anchored focus part and point `Player.ReplicationFocus` at it, then move that part to follow the camera's ground focus. For 6 party members, **keep ordinary `Humanoid` rigs**. The server owns them, unused states are disabled, and animations play on the client. A custom client-rendered crowd system is built for hundreds of NPCs and is over-engineering for 6. Path the party on a **custom 2D tile grid with A\*** built from the cell data, not `PathfindingService`, because the grid is already the game's source of truth, it works for unloaded cells, and it keeps the simulation portable. Use `PathfindingService` only if later content needs 3D navigation the grid can't express.

### Recommended architecture table

| Area | Choice | Why (verified basis) |
| --- | --- | --- |
| Camera type | `Enum.CameraType.Scriptable`, one rig for all modes | `Scriptable` means "No default behavior. Used when developers need to script custom behavior." |
| Camera update slot | `BindToRenderStep(name, Enum.RenderPriority.Camera.Value + 1, fn)` | Default camera controls run at priority 200 (`Camera`). Bindings at the same priority run in random order, so bind one step later. |
| Projection | Perspective. High pitch plus narrower FOV for the overhead look | Orthographic is a Studio beta; "published games can't use it yet." |
| Mode blending | One `zoomT` scalar, exponential smoothing `1 - exp(-k*dt)` | Frame-rate independent, and it avoids pops between modes. |
| Default movement | `DevTouchMovementMode`/`DevComputerMovementMode` = `Scriptable` | `Scriptable`: the character "will not respond to default controls." |
| Touch controls UI | `GuiService.TouchControlsEnabled = false` in overhead mode | It enables or disables "touch controls and touch control display UI." |
| Discrete actions | `ContextActionService:BindActionAtPriority`, or Input Action System contexts | Priority ordering; contexts can be enabled or disabled per mode. |
| Touch gestures | `UserInputService` `TouchTapInWorld`, `TouchPan`, `TouchPinch`, plus your own tap/drag/long-press classifier | Gesture events exist. `gameProcessedEvent` on pan/pinch is unreliable unless UI gesture handlers exist. |
| Xbox overhead cursor | Custom ground reticle on the left stick; right stick pans | The Virtual Cursor is "a mouse-emulation cursor for gamepad input, used for interaction with game user interface (UI)." |
| Possession | Keep `Player.Character` = leader. Change the "controlled rig" pointer | Avoids respawn and camera-subject churn. The default controls are already off. |
| Streaming | `StreamingEnabled`, `ModelStreamingBehavior.Improved`, `StreamingIntegrityMode.PauseOutsideLoadedArea`, `StreamOutBehavior.Opportunistic`, Min 64, Target 1024 | Roblox's recommended values in the streaming techniques guide. |
| Overhead pan streaming | Server-created anchored part as `Player.ReplicationFocus`, moved to the camera ground focus | Streaming defaults to the character's `PrimaryPart`. A community package solves the scriptable-camera case with a focus part. |
| Cell system | Server data model (compact Luau tables / `buffer`), 3×3 active window, abstract sim for unloaded cells | Portability goal in the repo's architecture doc. Instances are only a view. |
| Party rigs (6) | `Humanoid` + `Animator`, server network ownership, unused states disabled | Humanoids are costly per unit, but 6 is small. Docs advise disabling unused states and pooling. |
| Pathfinding | Custom tile-grid A* (+ local steering), `PathfindingService` as fallback | `Path:ComputeAsync` yields. Limits are 3,000 studs and 20,000 nodes. Streaming can block paths. |
| Replication of orders | Reliable `RemoteEvent` for orders and state changes; `UnreliableRemoteEvent` only for ephemeral visuals | Unreliable events drop payloads over 1000 bytes and are unordered. |

---

## 2. Track 1: Overhead-to-3rd/1st-Person Camera and Controls

### 2.1 Camera fundamentals (verified)

- `Workspace.CurrentCamera` is the local camera. Set `Camera.CameraType = Enum.CameraType.Scriptable` to take full control. `Enum.CameraType` values are `Fixed`, `Attach`, `Watch`, `Track`, `Follow`, `Custom` (the default core-script mode), `Scriptable`, and `Orbital`.
- `Camera.FieldOfView` ranges from 1 to 120 degrees, and the default is 70.
- When the camera is `Scriptable`, **update `Camera.Focus` every frame**, because "certain visuals are more detailed depending on how close they are to the focus point."
- `Camera.CameraSubject` takes a `Humanoid` or a `BasePart`. It cannot be set to `nil`; trying reverts it to the previous value. A Scriptable rig doesn't need it, but restore it to the possessed rig's `Humanoid` when you hand control back to `Custom`.
- `Camera.ProjectionType = Enum.ProjectionType.Orthographic` gives a true isometric look, but the docs say it is a Studio beta (**File > Beta Features > Orthographic Camera**) and "published games can't use it yet." **(recommendation)** Use perspective.
- `RunService:BindToRenderStep(name, priority, fn)` is client-only and passes `deltaTime`. Lower priority numbers run first. "If two bindings have the same priority, the engine will randomly pick one to run first." The default scripts run Player Input at 100 and Camera Controls at 200. `Enum.RenderPriority`: `First` 0, `Input` 100, `Camera` 200, `Character` 300, `Last` 2000. Always pass `.Value`.
- `StarterPlayer.CameraMinZoomDistance` / `CameraMaxZoomDistance` and `Player.CameraMode` (`Classic`, `LockFirstPerson`) only govern the **default** camera. `LockFirstPerson` hides the character's parts except equipped tools. Once the rig is Scriptable these settings stop mattering, but they matter again if you ever return to `Custom`.

### 2.2 One rig, one zoom scalar (recommendation)

Keep a camera state:

```lua
-- Client camera rig (illustrative)
local state = {
    focus = Vector3.zero,   -- ground point the camera looks at
    yaw = math.rad(45),     -- overhead yaw (isometric-style diagonal)
    zoomT = 0,              -- 0 = overhead command, 1 = direct control
    directPitch = math.rad(-12),
    mode = "Overhead",      -- Overhead | Transition | ThirdPerson | FirstPerson
    possessed = nil,        -- party rig currently under direct control
}
```

Define the endpoints as functions of `zoomT`:

| Parameter | Overhead (`zoomT = 0`) | Third person (`zoomT ≈ 0.85`) | First person (`zoomT = 1`) |
| --- | --- | --- | --- |
| Distance from focus | far, e.g. 90–140 studs (tune) | 10–16 studs (tune) | ~0 (at head) |
| Pitch | steep, e.g. −55° to −65° (tune) | −10° to −20° | player look pitch |
| FOV | narrower, e.g. 40–50, for a flatter isometric feel (tune) | default ~70 | default ~70 |
| Focus point | pan target, or party centroid when following | possessed rig root, plus height offset | possessed rig head |

Each frame, at `RenderPriority.Camera.Value + 1`:

1. Read the input router's camera intents (pan, zoom delta, rotate, look).
2. Move `zoomT` toward its target. Use a critically damped spring, or exponential smoothing: `zoomT += (target - zoomT) * (1 - math.exp(-k * dt))`. The exponential form is frame-rate independent. A plain `Lerp(a, b, 0.1)` per frame is not, and it changes speed with frame rate.
3. Smooth `focus`, `yaw`, and distance the same way.
4. Build the `CFrame`: `CFrame.new(focus) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0) * CFrame.new(0, 0, distance)`.
5. In third person, cast a ray from the focus back toward the camera (`Workspace:Raycast`) and pull the camera in if something blocks it. The default Poppercam only runs for the default camera.
6. Write `camera.CFrame` and `camera.Focus = CFrame.new(focus)`.
7. Fade the possessed rig's parts locally (`LocalTransparencyModifier`) as `zoomT` approaches 1, so first person doesn't show the inside of the head. **(recommendation)**

**Transition triggers.** Use an explicit button (recommended for predictability on touch and gamepad) and optionally a zoom threshold. Keep yaw continuous through the transition so the player doesn't lose orientation. On returning to overhead, set the overhead focus to the possessed rig's position.

### 2.3 Default PlayerModule pitfalls

- **ControlModule.** The community pattern `require(player.PlayerScripts:WaitForChild("PlayerModule")):GetControls()` then `Controls:Disable()` / `Enable()` works, but DevForum threads report side effects. `Disable()` hides the mobile thumbstick GUI. One 2025 thread reports controls not working after re-enabling when other code interfered. `PlayerModule` is a copied core script, not a documented API contract. **(recommendation)** Prefer the documented movement-mode properties below.
- **Movement modes.** `Enum.DevTouchMovementMode.Scriptable`: "The player's character will not respond to default controls; any character movement must be defined in custom scripts." `Enum.DevComputerMovementMode.Scriptable`: "Disables all default controls and allows you to script your own control scheme." `Player.DevTouchMovementMode` "cannot be set using a LocalScript (it must be set on the server)", so set the defaults on `StarterPlayer` in Studio.
- **Touch thumbstick and jump button.** `GuiService.TouchControlsEnabled` is "Used to enable and disable touch controls and touch control display UI. Defaults to `true`." Turn it off in overhead mode so the DynamicThumbstick and jump button don't sit over the command UI or eat pans. Turn it back on only if direct mode uses the default thumbstick. **(recommendation)** In direct mode, use your own left-side virtual stick, or the default one, and feed it into `Humanoid:Move`.
- **Full replacement.** The docs describe an override path: enable `Workspace.PlayerScriptsUseInputActionSystem`, then set `StarterPlayer.CreateDefaultPlayerModule = false`, then add your own camera and control scripts. That is the cleanest option if the default scripts keep fighting the rig. It is a bigger commitment, so try Scriptable movement modes first.
- **Occlusion.** `StarterPlayer.DevCameraOcclusionMode` offers `Zoom` (pulls the camera in when the character is hidden) and `Invisicam` (makes the occluding object semi-transparent). Both belong to the default camera. A Scriptable rig must handle occlusion itself (see step 5 above). The default first-person transparency behavior likewise doesn't apply to a Scriptable camera.
- **CameraModule and zoom limits.** `CameraMinZoomDistance` / `CameraMaxZoomDistance` don't constrain a Scriptable camera, so clamp distance yourself.

### 2.4 Input: ContextActionService vs UserInputService

**ContextActionService (verified).**
- `BindAction(actionName, fn, createTouchButton, ...inputs)`. Bind "when a player enters the context" and call `UnbindAction` with the same name when leaving it.
- Bindings act as a stack: the most recently bound handler runs first. If it returns `Enum.ContextActionResult.Pass`, the next one runs. Returning `nil` or `Sink` sinks the input.
- `BindActionAtPriority(..., priorityLevel, ...)` overrides stack order, and higher priority is considered first.
- If an in-progress input is unbound or overridden, the handler receives `Enum.UserInputState.Cancel`. Handle `Cancel` so held actions (for example, a held pan) don't stick after a mode switch.
- **Touch buttons: "A maximum of 7 touch buttons can be created through BindAction()."** They live in `ContextActionGui` > `ContextButtonFrame`. Customize them with `GetButton`, `SetPosition`, `SetImage`, and `SetTitle`.

**Input Action System (verified).** `InputContext` groups actions and has `Enabled`, `Priority`, and `Sink`. A sinking context blocks its bound keys from reaching lower-priority contexts, including the default `PlayerScripts` contexts if its priority is high enough. Bindings can target gamepad, keyboard, or touch, and touch can use `InputBinding.UIButton`. This maps neatly onto Overhead / Direct / Menu contexts. **(recommendation)** Either CAS or IAS is fine. Pick one and keep mode switching as "enable this context, disable the other."

**UserInputService (verified).**
- `TouchTapInWorld(position, processedByUI)` fires for a tap "in the 3D world rather than on a GuiObject."
- `TouchPan(touchPositions, totalTranslation, velocity, state, gameProcessedEvent)` fires when at least one finger drags.
- `TouchPinch(touchPositions, scale, velocity, state, gameProcessedEvent)`.
- For pan and pinch, `gameProcessedEvent` is `true` **only** when an `Active` GuiObject under the gesture and a connected GuiObject gesture event in the same ScreenGui sank it. It "can be `false` even when a button is under the gesture." **Don't rely on it alone.** Also check whether the touch began over UI, for example with `PlayerGui:GetGuiObjectsAtPosition`.
- `MouseBehavior` (`Default`, `LockCenter`, `LockCurrentPosition`) matters for PC later, not for touch or Xbox.
- Picking: `Camera:ScreenPointToRay(x, y)` accounts for the GUI inset. `Camera:ViewportPointToRay` does not account for the CoreUISafeInsets inset. Match the ray function to the coordinate space of the input position, then `Workspace:Raycast`.

**Gesture disambiguation on Android (recommendation).** Classify raw touches yourself with `InputBegan`/`InputChanged`/`InputEnded` for `Enum.UserInputType.Touch`:

| Gesture | Rule (starting values to tune) | Overhead action |
| --- | --- | --- |
| Tap | One finger, released within ~0.25 s, moved less than ~12 px | Tap a party member selects. Tap ground or a target issues a move or interact order to the selection. |
| Long press | One finger held ~0.4 s without moving | Context order or info (for example, queue an order, or inspect). |
| Drag-pan | One finger moved past the drag threshold | Pan the camera. |
| Pinch | Two fingers | Zoom. Crossing a zoom-in threshold can start the transition to direct control. |
| Two-finger drag / twist | Two fingers moving together / rotating | Optional rotate, or pan without zoom. |

Never let a drag that started as a pan also fire a tap on release. Suppress tap when the movement exceeded the threshold.

### 2.5 Xbox gamepad specifics

- **Common schema (docs).** `ButtonA` accepts or selects, and is also used for jump. `ButtonB` cancels or goes back. `Thumbstick1` moves the character. `Thumbstick2` moves the camera. `ButtonL2`/`ButtonR2` are primary actions. `ButtonL1`, `ButtonR1`, `ButtonX`, and `ButtonY` are secondary actions such as targeting, inventory, or minimap.
- **Virtual Cursor.** `GamepadService:EnableGamepadCursor(guiObject?)` and `DisableGamepadCursor()`. `GamepadService.GamepadCursorEnabled` is read-only. The announcement describes it as a mouse-emulation cursor "used for interaction with game user interface (UI)." Passing an invalid or hidden GuiObject falls back to the default position with a warning. **(recommendation)** Use it for menus such as Paths, inventory, and settlement panels. For overhead world selection, use a **custom ground reticle**: the left stick moves a reticle on the ground plane, the right stick pans, `ButtonA` selects or confirms, and `ButtonB` cancels. That keeps world targeting predictable and independent of UI cursor behavior.
- **GUI navigation.** `GuiService.SelectedObject` is the GuiObject focused by the GUI navigator, and it "may reset to nil if the object is off screen." `GuiService.GuiNavigationEnabled` toggles default controller GUI navigation. Set `SelectedObject` when opening a panel so the gamepad has a starting focus. Clear it or disable navigation while the world reticle is active, so stick input doesn't jump between HUD buttons.
- **Polling.** `UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1)` returns the current `InputObject`s for the gamepad. Use it to read stick positions every frame for smooth panning.
- **Deadzones.** Roblox doesn't document a built-in deadzone API for custom stick handling, so apply a radial deadzone yourself. A community deadzone module uses 0.15 as its example. Treat that as a starting value to tune.
- **Detection.** Use `UserInputService.PreferredInput`, or `GamepadEnabled` with `GamepadConnected`/`GamepadDisconnected`, to swap button prompts when a controller connects to a phone.
- **Haptics.** `HapticEffect` supports Xbox gamepads and many phones. Use it for order confirmation.
- **Safe area.** Use `ScreenGui.ScreenInsets`. `CoreUISafeInsets` (the default) is recommended for interactive UI. A Dec 2025 DevForum bug report says `TopbarSafeInsets` is sized incorrectly on consoles, so avoid that setting on Xbox. The "5% title-safe margin" in the brief is a general console convention. I did not find it stated in Roblox docs, so treat it as a design guideline and keep HUD elements inside the safe insets plus a margin.
- **Testing.** Use the Studio Controller Emulator and Device Emulator.

### 2.6 Android touch ergonomics

- Make hit targets at least 44 px, as the brief asks. This is a general mobile design guideline, not a Roblox-documented limit. Prefer larger targets for primary orders.
- Put frequent actions in the bottom corners within thumb reach, and keep the party bar along one edge.
- Respect notches and the top bar with `ScreenInsets = CoreUISafeInsets`.
- Landscape is the default orientation (`ScreenOrientation.LandscapeSensor`).

### 2.7 Possession handoff (recommendation)

1. `Player.Character` stays the party leader for the whole session. `Player.Character` is writable, but swapping it triggers character lifecycle events and camera-subject changes, so don't use it for possession.
2. The input router holds `controlledRig`. In direct mode, the left stick (or your virtual stick) produces a camera-relative direction that is sent to `controlledRig.Humanoid:Move(direction, false)`, or to the server if movement is server-authoritative.
3. Switching the possessed member is a UI or button action (for example, `ButtonL1`/`ButtonR1` to cycle, or tapping a portrait). The camera's follow target changes to the new rig and blends over a short time. The old rig returns to AI or "hold" behavior.
4. Entering overhead releases direct control. The possessed rig goes back to party AI, or holds position, per design.
5. Since this is single-player, the server can own all party rigs (`SetNetworkOwner(nil)`). Direct-control input then goes client → server as a movement intent. If input latency feels bad on Android, test giving the possessed rig client ownership while possessed.

### 2.8 Track 1 architecture

```
InputRouter (client)
 ├─ detects device via PreferredInput
 ├─ context = Overhead | Direct | Menu   (CAS priorities or IAS InputContexts)
 └─ emits intents: Select, Order, Pan, Zoom, Rotate, Look, Move, PossessNext, ToggleMode, Cancel
CameraRig (client, Scriptable, bound at Camera.Value + 1)
 ├─ state: focus, yaw, pitch, distance, zoomT, mode
 └─ reads intents, smooths, writes CFrame/Focus/FOV
ModeController
 └─ owns transitions, toggles TouchControlsEnabled, swaps contexts, updates streaming focus target
PossessionController
 └─ controlledRig pointer, routes Move intents, returns rigs to AI
```

---

## 3. Track 2: Cell/Chunk Streaming and 6-Character AI Party Performance

### 3.1 Instance streaming facts (verified)

- `Workspace.StreamingEnabled` is on by default for new places and "cannot be set in a script." Streaming only applies to descendants of `Workspace`. `ReplicatedStorage` and `ServerStorage` content is not streamed.
- On join, the client gets Workspace instances **except** `BasePart`s, `Atomic`/`Persistent`/`PersistentPerPlayer` models, `Nonatomic` models when `ModelStreamingBehavior` is `Improved`, and their descendants. Those stream in later by distance.
- Stream-out starts with the regions farthest from the replication foci. Regions inside `StreamingMinRadius` never stream out. A streamed-out instance is parented to `nil`, so it isn't destroyed, but **local-only property changes can be lost** when it streams back. Client-created instances are exempt from stream-out unless parented under a server-created instance.
- **Properties (non-scriptable, set in Studio) and Roblox's recommendations:**
  - `ModelStreamingBehavior`: `Improved`.
  - `StreamingIntegrityMode`: `PauseOutsideLoadedArea`. The enum also has `Default`, `Disabled`, and `MinimumRadiusPause`.
  - `StreamingMinRadius`: default **64**.
  - `StreamingTargetRadius`: default **1024**. It should be larger than the min radius, because the gap is a buffer.
  - `StreamOutBehavior`: `Opportunistic`. The enum has `Default`, `LowMemory` (the default: stream out only under memory pressure), and `Opportunistic`.
- **Replication focus.** By default, streaming centers on the character's `PrimaryPart`. `Player.ReplicationFocus` sets a different part. `Player:AddReplicationFocus(part)` / `RemoveReplicationFocus(part)` add more foci and are **server-only**. Each focus uses the same min and target radii. Extra foci cost server work: "a single player with nine dynamically moving foci could generate server networking and streaming processing comparable to ten players." Too many foci also raise the risk of the OS killing the client for memory. Client physics simulation only happens in streamed areas.
- **Prefetch.** `Player:RequestStreamAroundAsync(position, timeOut?)` yields. Its effect is temporary, with no guarantee, and it is abandoned if the client is low on memory. The July 2025 DevForum announcement says prefetch requests are subject to garbage collection after about 5 seconds.
- **Model streaming modes.** `Enum.ModelStreamingMode`: `Default`, `Atomic`, `Persistent`, `PersistentPerPlayer`, `Nonatomic`. Atomic sends initial descendants together, but instances **added later** are not atomic. Persistent models never stream out and "permanently occupy memory," so minimize them. PersistentPerPlayer uses `Model:AddPersistentPlayer()`.
- **Script gotchas.** Direct indexing of unstreamed descendants errors. `FindFirstChild` returns nil. `RemoteEvent` signals and the instances they reference travel independently, so nil-check or `WaitForChild` with a timeout. `ChildAdded`/`ChildRemoved` and `CollectionService` tag signals also fire on stream in and out, so don't treat them as real spawns. Streamed-out instances return stale property values.
- **Frustum streaming.** `Player.FrustumStreaming` (`Default`, `Disabled`, `Automatic`, `Enabled`, server-set) adds streaming within the camera view beyond the normal radius. `Automatic` can activate when the camera is far from the replication focus. It increases streamed instances, memory, and possibly CPU.
- **Model LOD.** `Model.LevelOfDetail = Enum.ModelLevelOfDetail.SLIM` suits **static** models. SLIM doesn't support models modified at runtime or animated models, and SLIM avatars exclude NPCs. Keep model extents under about 64 cubic studs for best results.

### 3.2 The overhead-camera streaming problem (critical)

Streaming follows the replication focus, which is the character by default, **not the camera**. A community package, "Camera Replication Focus," describes the symptom: cutscenes and custom freecams "won't load nearby terrain and instances because of ReplicationFocus." Its fix: the server creates an anchored part, the client moves it to the camera, and the server unanchors it and gives the client network ownership so the client's moves replicate without remote spam.

**(recommendation) for system-lands-rbx:**
1. On the server, create one anchored, invisible, non-collidable, non-queryable part per player, for example `StreamFocus`. Set `player.ReplicationFocus = streamFocus`.
2. The client reports its overhead ground focus to the server at a low rate (for example, 4–5 Hz, throttled, and only when it moved more than a few studs) over an `UnreliableRemoteEvent`. The server clamps the reported position to a maximum distance from the party, as a sanity check and to limit streaming abuse, then moves `streamFocus`.
3. Alternatively, use the network-ownership approach from the community package so the client moves the part directly.
4. In direct mode, move `streamFocus` to the possessed rig, or set `ReplicationFocus = nil` to fall back to the character.
5. Don't add extra foci for each party member. One focus that follows the view is enough for a single-player party that stays together. Add a second focus only for a fixed settlement if the party travels far from it, and measure the cost.
6. With the assumed 4-stud tiles, a 3×3 cell window is 384 studs across, about 192 studs from center to edge, and about 272 studs to a corner. The default target radius of 1024 covers that easily. On low-memory Android the engine may keep less loaded, so test with the Performance Simulator.

### 3.3 Server-side cell lifecycle (recommendation)

Keep two layers apart:

- **Data layer (source of truth, server).** Per cell: a 32×32 tile array of terrain, walkability, and resource data, plus lists of placed structures, resource nodes, dropped items, and settlement jobs. Store it in compact Luau tables, or in `buffer`s for dense per-tile fields (`buffer.create`, `buffer.writeu8`, `buffer.readu8`, and so on). This matches the repo's portability goal that cell streaming decisions live in `shared/sim/world`.
- **Instance layer (view).** The Roblox models that represent loaded cells. Engine streaming decides what each client actually holds. The server decides which cells exist as instances.

Lifecycle:
1. **Active window.** Keep a 3×3 window of cells instantiated around the party, and optionally a 5×5 ring of data loaded but not instantiated if memory allows.
2. **Load.** Build a cell's instances from templates in `ServerStorage` (clone) and its saved deltas. **Stagger instantiation across frames**, for example a fixed budget of instances or milliseconds per frame using `task.wait()`. The performance docs advise: "Chunk up complex instance trees like maps and load them in pieces to distribute the work replicating these across multiple frames." Parent the finished cell model to Workspace once, or in a few batches, to avoid partial states.
3. **Unload / hibernate.** When a cell leaves the window, write its deltas (harvested nodes, built structures, item piles) back to the data layer, then destroy its instances or return pooled props to a pool in `ServerStorage`. Pooling avoids repeated instantiation cost. The docs recommend pooling for frequently respawned NPC models.
4. **Off-chunk abstract simulation.** Party tasks and settlement jobs on unloaded cells advance on timers using the data layer: travel time from grid distance, gather time, haul capacity. When the cell is instantiated again, place rigs and props at the simulated state. Never depend on instances existing for simulation.
5. **Determinism.** Use seeded generation per cell coordinate so a cell rebuilds identically from its seed plus deltas.
6. **Model setup.** Make each cell's static terrain chunk and each building an `Atomic` model so client scripts see complete models. Avoid one giant container model per cell. The docs say to decompose container models. Keep Persistent models rare.

### 3.4 Six-character AI party performance

**Humanoid costs (verified).** "Although powerful, a Humanoid comes with a significant computation cost." Documented problems include leaving all `HumanoidStateType`s enabled on NPCs, frequently instantiating or respawning Humanoid or skinned models, using Humanoids where they aren't needed, and playing animations on many NPCs from the server. Documented mitigations: disable unused states with `Humanoid:SetStateEnabled()`, play NPC animations on the client, use `AnimationController` for static NPCs or a custom movement controller plus `AnimationController` for moving NPCs, pool NPC models, and spawn NPCs only when users are nearby.

Other Humanoid facts:
- `SetStateEnabled` changes "do not replicate" between server and client, so apply them on the side that simulates the rig.
- `Humanoid.EvaluateStateMachine = false` stops forces, sensors, collision changes, and automatic state transitions and replication. Animate still reacts to manually set states.
- `Humanoid:MoveTo()` **times out after 8 seconds** if the goal isn't reached, and `MoveToFinished` then returns `reached = false`. Re-issue `MoveTo` to reset the timeout, or drive movement with waypoints and `Humanoid:Move`.
- `Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None` hides default name and health displays, so you can draw your own party UI.

**Evaluation for 6 members (recommendation).** Use **standard Humanoid rigs** for the 6 party members:
- Six Humanoids is a small count. The community crowd tutorial that motivated server-hitbox plus client-visual designs started from about 30 default server Humanoids causing lag, and it targets hundreds to thousands.
- Humanoids give walking, jumping, collisions, falling, and animation integration for free, which matters when the player takes direct control of one member.
- Tune them: disable unused states (`Climbing`, `Swimming`, `Seated`, and others the game doesn't use), set `SetNetworkOwner(nil)` on each rig's root so the server simulates them consistently, hide default nameplates, and keep rigs pooled rather than respawned.
- Play cosmetic animation on the client where practical.
- Revisit only if profiling on a low-end Android device shows `stepHumanoid` or `stepAnimation` dominating, or if the design grows to dozens of units (settlers, enemies). Then consider `AnimationController` plus a custom mover, or server logical units with client visuals.

`ControllerManager` "manages simulated motion control for its assigned RootPart" and can build a physics-based controller. The Character Controller Library is an opt-in replacement for Humanoid state machines. Neither is needed for 6 party members in a proving ground.

**Network ownership (verified).** The server owns anchored parts. By default the engine may assign unanchored parts near a player's character to that client. `SetNetworkOwner(nil)` makes the server the owner. Use it "conservatively" for gameplay-critical objects, since it "may result in jittery physics interactions for clients." Clients can't be trusted with owned parts, and `Touched` events depend on ownership.

### 3.5 Pathfinding and orders

**PathfindingService (verified).**
- `PathfindingService:CreatePath(agentParameters)` takes `AgentRadius` (default 2), `AgentHeight` (5), `AgentCanJump` (true), `AgentCanClimb` (false), `WaypointSpacing` (4), and `Costs`.
- `Path:ComputeAsync(start, finish)` **yields**. Check `path.Status` against `Enum.PathStatus` (`Success`, `ClosestNoPath`, `ClosestOutOfRange`, `FailStartNotEmpty`, `FailFinishNotEmpty`, `NoPath`).
- `Path.Blocked` fires when the path is blocked. Recompute only if the blocked waypoint is ahead of the agent.
- `PathfindingModifier` (label costs, `PassThrough`) and `PathfindingLink` (custom traversal) adjust routes.
- Limits: start-to-finish distance must not exceed **3,000 studs**, and a computation may exhaust a **20,000-node** budget.
- With streaming, paths can become blocked as content streams in. Compute paths on the server, which sees the whole world.

**Improved Navigation (verified, not usable yet).** A Dec 16, 2026 DevForum post opened Early Access for a rebuilt navigation system (`NavigationGenerator`, `NavigationPathFollower`). It is **Studio-only during Early Access**, experiences using it can't be published, and jump-link autogeneration is missing. Don't build on it now. Watch for the Studio Beta.

**Custom tile-grid A\* (recommendation).**
- Build a walkability and cost grid from the cell data layer: 32×32 tiles per cell, stitched across cells. Party members, jobs, and buildings already live on tiles.
- Run A* on the server for each order. For 6 agents on a grid of a few thousand tiles, plain A* is simple. Budget requests per frame (a small queue) so many simultaneous orders don't spike a frame.
- Cache paths and invalidate only the cells whose walkability changed, for example when a wall or building is placed. Only agents whose path crosses a changed cell need a repath. This avoids global rebuild surprises when the settlement changes.
- Movement: follow tile waypoints with `Humanoid:MoveTo` re-issued before the 8-second timeout, or `Humanoid:Move` toward the next waypoint each step. Add local separation so party members don't stack on one tile.
- **Stuck detection:** if a rig's position hasn't progressed toward its waypoint for N seconds, repath. If it fails again, pick an adjacent free tile or report the order as blocked.
- Unloaded cells: path over the data grid anyway, and simulate travel abstractly if the rig isn't instantiated.

**Task state machine and reservations (recommendation).**
- Per member: `Idle → MovingToTarget → Working (Gather/Build/Haul pickup) → MovingToDropoff → Depositing → Idle`, plus `Combat` and `DirectControlled`.
- **Reservations:** each resource node, build site slot, and storage slot has a reservation table keyed by member id, with a capacity. A member reserves before moving and releases on completion, cancel, death, or timeout. This prevents six members from targeting the same tree tile or the same build slot.
- Orders carry an id. New orders replace or queue by player choice. The server validates every order from the client.

### 3.6 Network, memory, and part budgets on Android

Verified facts:
- **Remote traffic.** Sending too much or too often through remotes costs CPU in packet processing. Send state when it changes, not every frame. Client-to-server `RemoteEvent` and `UnreliableRemoteEvent` calls share a limit of about **500 requests per second per client** per type.
- **UnreliableRemoteEvent.** It is unordered and unreliable, best for ephemeral or continuously changing data. "Events with payloads larger than 1000 bytes are dropped." Buffers are compressed, which makes payload size harder to predict.
- **Instance trees.** Creating or destroying large hierarchies at runtime is network intensive, so chunk them. Server-side `TweenService` replicates every frame, so tween on the client.
- **Physics.** Anchor static parts. Lower `MeshPart.CollisionFidelity` (`Box` is cheapest) for small or non-interactable meshes.
- **Collision.** Set `CanTouch = false` on parts that don't need `Touched`. Collision groups filter collisions.
- **Memory.** Instance streaming is "the highest impact mechanism" for client memory. A 1024×1024 texture uses four times the graphics memory of 512×512. Duplicate imported meshes waste memory and draw calls.
- **Rendering.** Draw calls have significant overhead. Identical meshes can batch. Disable shadows on lights where not needed.
- **Low-memory Android.** A Nov 2026 DevForum staff reply confirms that low-memory closures on **2–4 GB Android** devices are a real crash category that Roblox tracks, and that client memory savings are rolling out.
- **Testing.** The Studio **Performance Simulator** (Device Simulator > Performance) simulates a device's graphics quality level and memory tier, including 2–12 GB phones with Low/Mid/High background load. It does **not** simulate CPU or GPU speed, so also test on a real low-end Android phone and an Xbox.

Recommendations:
- `BasePart:SetNetworkOwner(nil)` on party rigs and moving gameplay objects the server controls.
- Put party rigs in a collision group that doesn't collide with other party rigs if crowding causes jitter. Test this.
- Decorative props: `CanCollide = false` where players can't reach them, `CanTouch = false`, `CanQuery = false` if never raycast, `CastShadow = false` on small props.
- Use `Attributes` for small per-instance metadata and `CollectionService` tags to find interactables. Keep bulk tile data in tables or buffers, not in instances or attributes.
- Send party orders as small reliable `RemoteEvent` messages. Use `UnreliableRemoteEvent` only for cosmetic updates, and keep payloads well under 1000 bytes.
- Record budgets from measurement: Developer Console memory categories (`LuaHeap`, `InstanceCount`), MicroProfiler scopes (`stepHumanoid`, `stepAnimation`, `ProcessPackets`), Render Stats (Shift+F2) for draw calls, and the streaming debug view.

---

## 4. Concrete Risks and Gotchas Checklist

**Camera and controls**
- [ ] Orthographic projection can't ship yet (Studio beta). Use perspective.
- [ ] Binding at exactly `Camera.Value` races the default camera in random order. Use `Camera.Value + 1`, or remove the default module.
- [ ] Update `Camera.Focus` every frame on a Scriptable camera.
- [ ] `Controls:Disable()` hides the mobile controls and has reported re-enable issues. Prefer `Scriptable` movement modes plus `GuiService.TouchControlsEnabled`.
- [ ] `Player.DevTouchMovementMode` can't be set from a LocalScript.
- [ ] Poppercam, Invisicam, and first-person transparency belong to the default camera. Reimplement occlusion and head fade.
- [ ] `TouchPan`/`TouchPinch` `gameProcessedEvent` can be false even over buttons. Check UI hits separately.
- [ ] Handle `Enum.UserInputState.Cancel` when unbinding actions on a mode switch.
- [ ] CAS allows at most 7 touch buttons.
- [ ] Don't use the Gamepad Virtual Cursor for world targeting. It is a UI cursor.
- [ ] `GuiService.SelectedObject` resets to nil if the object is off screen.
- [ ] Avoid `ScreenInsets.TopbarSafeInsets` on consoles (reported bug).
- [ ] Per-frame `Lerp` without `dt` changes speed with frame rate. Use exponential smoothing or a spring.
- [ ] Don't swap `Player.Character` to possess party members.

**Streaming and cells**
- [ ] Streaming follows the replication focus (the character by default), not the overhead camera. Use a focus part.
- [ ] Extra replication foci multiply server work and client memory.
- [ ] Prefetch is temporary (about 5 s before GC eligibility) and not guaranteed.
- [ ] Streamed-out instances are parented to nil, local changes can be lost, and property reads can be stale.
- [ ] Stream in/out fires ChildAdded/ChildRemoved and tag signals.
- [ ] RemoteEvents can arrive before the referenced instance exists.
- [ ] Instances added to an Atomic model after replication are not atomic.
- [ ] Persistent models never unload. Keep them rare.
- [ ] SLIM LOD doesn't support runtime-modified or animated models, and SLIM avatars exclude NPCs.
- [ ] Frustum streaming adds memory cost. Leave it off unless testing shows a need.
- [ ] `StreamingEnabled` and the streaming properties can't be set by script.
- [ ] Instantiate and destroy cells in staggered batches.

**Party AI**
- [ ] `Humanoid:MoveTo` gives up after 8 seconds.
- [ ] `SetStateEnabled` doesn't replicate across the network boundary.
- [ ] `Path:ComputeAsync` yields. Respect the 3,000-stud and 20,000-node limits, and handle `Path.Blocked`.
- [ ] Improved Navigation is Early Access and Studio-only.
- [ ] Reserve targets so party members don't collide on jobs.
- [ ] UnreliableRemoteEvent drops payloads over 1000 bytes.
- [ ] Client-to-server remote calls share about 500 per second per client.
- [ ] Test on 2–4 GB Android with the Performance Simulator and on real hardware.

---

## 5. Verified Sources and References

Official Creator Documentation (verified against `Roblox/creator-docs` commit `c8bbcdb`):
- Instance streaming: https://create.roblox.com/docs/workspace/streaming
- Streaming techniques and conversion: https://create.roblox.com/docs/workspace/streaming/techniques
- Frustum streaming: https://create.roblox.com/docs/workspace/streaming/frustum
- SLIM: https://create.roblox.com/docs/workspace/streaming/slim
- Customize the camera: https://create.roblox.com/docs/workspace/camera
- Gamepad input: https://create.roblox.com/docs/input/gamepad
- Mobile input: https://create.roblox.com/docs/input/mobile
- Input Action System: https://create.roblox.com/docs/input/input-action-system
- Character pathfinding: https://create.roblox.com/docs/characters/pathfinding
- Performance improvement: https://create.roblox.com/docs/performance-optimization/improve
- Network ownership: https://create.roblox.com/docs/physics/network-ownership
- Collisions and collision groups: https://create.roblox.com/docs/workspace/collisions
- On-screen UI containers (ScreenInsets): https://create.roblox.com/docs/ui/on-screen-containers
- Override default control scripts: https://create.roblox.com/docs/onboarding/developers
- Engine API reference: https://create.roblox.com/docs/reference/engine (classes Camera, Workspace, Player, RunService, ContextActionService, UserInputService, GamepadService, GuiService, Humanoid, Path, PathfindingService, UnreliableRemoteEvent, ControllerManager, AnimationController; enums RenderPriority, CameraType, StreamingIntegrityMode, StreamOutBehavior, ModelStreamingMode, DevTouchMovementMode, DevComputerMovementMode, PathStatus)

Roblox DevForum:
- Gamepad Virtual Cursor APIs: https://devforum.roblox.com/t/gamepad-virtual-cursor-apis/1798094
- Multiple Replication Foci: https://devforum.roblox.com/t/new-instance-streaming-feature-multiple-replication-foci/3848736
- Camera Replication Focus package: https://devforum.roblox.com/t/camera-replication-focus-a-package-for-streamingenabled-games-that-use-a-scriptable-camera/2653957
- Disable PlayerModule controls without removing the mobile GUI: https://devforum.roblox.com/t/disable-player-module-controls-without-removing-the-mobile-gui/2761351
- How to hide mobile controls (TouchControlsEnabled): https://devforum.roblox.com/t/how-to-hide-mobile-controls/3603927
- Gamepad Deadzone Filtering Module (community example, 0.15): https://devforum.roblox.com/t/gamepad-deadzone-filtering-module/675091
- ScreenGui TopbarSafeInsets incorrect on consoles: https://devforum.roblox.com/t/screenguiscreeninsets-topbarsafeinsets-is-incorrect-on-consoles/4111410
- Improved Navigation Early Access: https://devforum.roblox.com/t/early-access-improved-navigation-better-pathfinding-for-npcs-of-every-size/5035446
- Performance Simulator: https://devforum.roblox.com/t/test-graphics-and-memory-on-lower-end-devices-with-the-performance-simulator/4979313
- Increased crash rate on 2–4 GB Android: https://devforum.roblox.com/t/increased-crash-rate-2-4gb-android/4984023
- Simulating thousands of moving NPCs (community crowd architecture): https://devforum.roblox.com/t/simulating-thousands-of-moving-npcs-with-humanoidsphysics-performantly/4603494

Project context:
- `system-lands-rbx` README and `docs/research/02-portability-architecture.md`, `03-external-agent-briefs.md` (party of about 6, overhead ↔ first/third person, 32×32-tile cells, mobile and Xbox first).
