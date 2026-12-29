# 06 — Party-command + direct-control UX and camera feel

**Target file:** `docs/research/06-camera-controls-ux.md`
**Scope:** System Lands (RBX) only. Research only; no game code.
**Status:** Findings and proposals for lead review. Nothing here is canon until the owner signs off.

**How to read this report.** Each section separates **Verified facts** (each with a source link) from **Opinion / proposal** (our reading and suggestions). Where a source did not answer a question, the report says so instead of guessing. No transition durations, pitch angles, or zoom ranges are stated as facts unless a source gives them.

**Inputs from the repository.** [Game vision](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/vision.md) (first-person, third-person, and top-down views of one 3D world; top-down paused planning; unpaused troops act automatically; solo / private-server only at first), [04 — Roblox technical research](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/04-roblox-camera-controls-streaming.md) (engine-side camera rig, input routing, streaming), and [05 — Original System Lands audit](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md) (camera and readability lessons). This report covers the **player-facing UX and feel**; it builds on 04 rather than repeating its engine details.

---

## 1. Summary

- The reference games switch modes in three broad ways: a **dedicated button** that jumps to a tactical/command camera (Dragon Age: Inquisition), a **toggle into a follow/direct-control camera** (SpellForce 3 and its community third-person mod), and **no mode switch at all**, where the commander stays in direct control and gives orders through menus (Mount & Blade II: Bannerlord). Kenshi, Pillars of Eternity, RimWorld, and Wartales stay in an overhead view and command from there.
- **None of the sources consulted publish how long a mode transition takes.** Orientation is the part players notice: a SpellForce 3 mod thread reports camera rotation reversing between top view and third-person view, and a Wartales player complains about the camera moving on its own to the next character.
- On controllers, the successful ports replace the mouse cursor with a **reticle or highlight circle** plus **cycling selection** (bumpers) and **radial menus**, and they often **pause while a radial menu is open** (Pillars of Eternity console). RimWorld Console Edition uses a large circle in the middle of the screen and assigns UI sections to shoulder buttons.
- Pause is a core planning tool in the tactical references (Dragon Age, Pillars, Kenshi). The vision's decision that the game is solo / private-server only at first makes a true pause possible.

---

## 2. Comparison per game

### 2.1 Comparison table

| Game | Command view vs direct control | How the switch happens | Selection and orders | Pause / time control | Controller / touch notes |
| --- | --- | --- | --- | --- | --- |
| **Kenshi** | Overhead squad command; no native direct-control mode found in the controls list | Not applicable (single view) | Left-click selects; Shift adds; drag box selects; number keys select; right-click ground moves; hold right-click opens an action menu | Space pauses; F2/F3/F4 set normal, 2×, 5× speed | PC keyboard and mouse; no controller scheme documented on the page consulted |
| **SpellForce 3** | Isometric RPG/RTS view plus a "follower camera"; earlier series entries had native third-person direct control | Toggle follow camera (a mod thread maps "Toggle follow camera"); community mod converts follower camera into third-person direct control | Party and units selected and ordered in the RTS view | Not established from sources consulted | Mod users report rotation direction reversing between views |
| **Mount & Blade II: Bannerlord** | Direct control of the player character (first/third person) while commanding formations | No separate command camera in the base game; R switches first/third person | Number keys select formations, 0 selects all; F-key order menus; some orders place a banner on the ground | Not established | Orders are menu-driven, which suits a controller better than free cursor dragging |
| **Dragon Age: Origins** | PC can play overhead; console ports lack the overhead tactical view | PC overhead option; console is direct third-person style | F1–F4 select members; console bumpers switch members, both bumpers select all; radial menu | PC space pauses; console radial wheel pauses to pick abilities | Console review: radial wheel is "no substitution" for PC tactical control |
| **Dragon Age: Inquisition** | Third-person direct control plus top-down tactical camera | Button: T on PC, Back on Xbox; exit with T or by scrolling back in | Switch control between party members; issue move/attack orders to a spot or enemy; cycle targets | Tactical camera pauses; hold RT (Xbox) advances time; Ctrl pauses on PC | Xbox: left stick scans battlefield, right stick cycles targets |
| **Pillars of Eternity** | Isometric party command | Single view | Click to move; drag box selects; console: reticle moved by left stick that snaps to nearest character; LB/RB cycle, both select all | Pause; slow mode and fast mode on D-pad; radial menus pause automatically | Console adds two radial menus (12 actions across both triggers) |
| **RimWorld** (console) | Overhead colony view, indirect control | Single view | Large circle in screen centre highlights things; UI in corners opened by holding shoulder buttons | Pause and speed controls (standard for the game) | Reviewer: radial menus and layered UI slow some tasks; console UI bolder and more legible than PC |
| **Wartales** | Overhead exploration and turn-based tactical combat | Single view; combat is turn-based planning | Select companion, then target or destination | Turn-based, so planning happens between actions | Player complaints about camera rotation and auto camera moves |
| **Black & White** | God view with an on-screen hand | Zoom from ground level out to the sky | Direct manipulation with the hand; gesture-cast miracles | Not established | Mouse-driven; console versions were cancelled |

### 2.2 Verified facts per game

**Kenshi** ([Kenshi Wiki: Controls](https://kenshi.wiki/controls))
- Camera: edge-of-screen mouse movement pans; holding the middle mouse button spins the camera; WASD or arrow keys move the camera; Q/E rotate; Home/End zoom in/out.
- Selection: left-click a character or portrait; Shift-click adds; drag a box to select; right-click or double left-click a portrait centres the camera on that character.
- Orders: right-click ground moves selected characters; holding right-click on a person opens an action menu (trade, attack, first aid, etc.).
- Time: Space pauses; F2 normal speed, F3 2×, F4 5×.
- The controls page lists no first- or third-person direct-control mode.

**SpellForce 3** ([Rock Paper Shotgun review](https://www.rockpapershotgun.com/spellforce-3-review); [SpellForce forum, 3rd person view mod](https://forum.spellforce.info/viewtopic.php?t=74); [Steam discussion on zoom](https://steamcommunity.com/app/311290/discussions/0/2549465882922026309/))
- The review describes the game as a mix of an isometric RPG and an RTS, fully 3D, "with a rotating camera that only sometimes struggles with the game's varied geography."
- A forum administrator describes a mod that "converts the 'follower camera' to a 3rd person view direct unit control of the selected unit/hero with WASD control like in the old SpellForce games," and says the earlier games had third-person direct control as a native feature while SpellForce 3 focused on multiplayer RTS with console support.
- A user in the same thread reports that switching from top view to the mod's third-person view reverses the camera rotation direction, and that the game "slowly tilts it back to 45°" so the camera looks at the ground.
- A Steam user posted contents of the game's camera configuration showing separate parameter sets for the normal camera and a "follow camera/direct control mode" (elevation, field of view, minimum and maximum distance, collision radius). This is a community post, not official documentation, and the posted values were edited by that user, so they are not quoted here as defaults.

**Mount & Blade II: Bannerlord** ([Rock Paper Shotgun troops guide](https://www.rockpapershotgun.com/mount-and-blade-2-bannerlord-troops-guide-how-to-raise-and-command-an-army); [Bannerlord battlefield controls guide](https://blink5.org/mountandblade-bannor-lords-2/battlefield-controls-ui-settings))
- The player moves their own character with WASD and gives formation orders with number keys plus F-key menus; "Move to Position" uses the mouse to place a banner.
- R switches first/third-person camera, separately from zoom.
- Formations are grouped by type (for example ranged vs mounted), and orders apply to the selected formation.

**Dragon Age: Origins** ([Dragon Age Wiki: Controls (Origins)](https://dragonage.fandom.com/wiki/Controls_(Origins)); [Critical Gamer console review](https://criticalgamer.co.uk/2009/11/16/dragon-age-origins-console-review/))
- PC: mouse wheel zooms; right-click drag rotates; space toggles pause; F1–F4 select party members; "=" selects all.
- Xbox 360: left stick moves the character, right stick moves the camera, bumpers switch party members, both bumpers select all, left trigger opens a radial menu.
- The console review says the PC version can be played overhead and paused to give orders, while "The console ports do not have this luxury," and calls the pausing radial wheel "no substitution."

**Dragon Age: Inquisition** ([Dragon Age Wiki: Controls (Inquisition)](https://dragonage.fandom.com/wiki/Controls_(Inquisition)); [Codex: Tactical Camera](https://dragonage.fandom.com/wiki/Codex_entry:_Tactical_Camera); [GamesRadar+ review](https://www.gamesradar.com/dragon-age-inquisition-review/))
- Tactical camera is toggled with T on PC and Back on Xbox; on PC it is exited with T "or scroll back in."
- In tactical camera on Xbox: left stick scans the battlefield, right stick cycles targets, the player switches control between party members and presses A to order a move or attack, and holding RT advances time.
- The review: from the bird's-eye view "the action is paused," and the player can "speed up and slow down time smoothly with the press of a button." It lists "Tactical camera doesn't always work as intended" among reasons to avoid, and says battles can spread wider than the screen shows, while tight spaces give the camera trouble around obstacles.
- The controls page notes that selecting party members with F1–F4 "in combat, this occasionally causes the game to unpause."

**Pillars of Eternity** ([Pillars of Eternity Wiki: Controls](https://pillarsofeternity.fandom.com/wiki/Controls))
- PC: click ground to move selected members; drag a box to select; middle-drag pans; wheel zooms; "Follow Selected" keeps the selected member centred until the camera is moved manually.
- Console: a reticle appears at screen centre in combat and moves with the left stick; holding interact highlights interactables and the reticle "snaps to the nearest character within view."
- Console selection: tap LB or RB to cycle members, press both to select all, or hold both and aim with the left stick to pick a specific member.
- Console: two radial menus on the triggers; "The game automatically pauses while either radial menu is open, and stays paused after an ability is selected." D-pad toggles slow mode and fast mode.

**RimWorld Console Edition** ([DualShockers review](https://www.dualshockers.com/rimworld-console-edition-review-ps4-xbox-one/))
- "Instead of using a mouse-like cursor, you have a large circle in the middle of the screen that you use to highlight things in the world, while the UI lives in the corners, with each corner assigned to a different shoulder button."
- The design goal quoted is being "never more than three button presses away from the screen you want."
- The reviewer found the UI smooth mostly, but some commands rely on stick presses, simultaneous presses, and touchpad presses, and the console UI is "much bolder and more legible" than PC.
- No official RimWorld mobile port was found in the sources consulted; mobile results were about streaming or unofficial builds, so mobile RimWorld is not assessed here.

**Wartales** ([Rock Paper Shotgun review](https://www.rockpapershotgun.com/wartales-review); [Steam discussion on controls](https://steamcommunity.com/app/1527950/discussions/0/553490771730250019/))
- Combat is turn-based tactical; the review mentions battle length as a former gripe.
- A player complains that the game tries to point the camera "VERY slowly" at the next character after a turn ends even after the player started moving the camera, and that camera rotation can stick. Another player replies that camera controls work fine for them and says they miss a clear indication of impassable terrain. These are individual player opinions.

**Black & White** ([Wikipedia: Black & White](https://en.wikipedia.org/wiki/Black_%26_White_%28video_game%29))
- The player interacts through "an animated, on-screen hand" used to throw objects, tap houses, and cast miracles; miracles can be cast by gestures with the hand.
- The interface was intended to be free of icons, buttons, and panels.
- Development notes say the design wanted "limitless flexibility" and the ability to zoom out to see the world from the sky, and that an earlier concept had the player possess a creature in first person.

### 2.3 Transition timing and orientation

**Verified facts**
- No source consulted states a transition duration for switching between command and direct-control views.
- Inquisition exits tactical camera by button or by scrolling back in ([codex](https://dragonage.fandom.com/wiki/Codex_entry:_Tactical_Camera)).
- SpellForce 3 keeps separate camera settings for its direct-control/follow mode (community config post, above), and mod users report rotation reversing between views ([forum](https://forum.spellforce.info/viewtopic.php?t=74)).

**Opinion / proposal**
- Because no reference publishes a duration, pick our own and test it on phones and Xbox. A starting range to try is roughly a third of a second to under a second, with an option to shorten or skip it. This is a proposal, not a sourced figure.
- Keep yaw continuous through the switch so "up-screen" does not flip, and never reverse rotation direction between modes.
- Keep the subject: entering direct control centres on the selected character; leaving it returns overhead centred on that same character.

---

## 3. Answers to the research questions

### Q1. How does each game switch between command view and direct control?

See the table in section 2. In short:
- **Button toggle:** Dragon Age: Inquisition (T / Back), with scroll-in as an alternate exit on PC.
- **Follow/direct camera toggle:** SpellForce 3 follower camera; third-person direct control restored by a community mod.
- **Zoom-linked exit:** Inquisition allows scrolling back in to leave tactical view.
- **No switch:** Bannerlord commands from within direct control through order menus; Kenshi, Pillars, RimWorld, Wartales command from overhead only.
- **Transition length:** not published in sources consulted.
- **Orientation:** keep yaw; watch for reversed rotation (SpellForce 3 mod thread) and unwanted auto-recentring (Wartales player report).

### Q2. Camera parameters that matter

**Verified facts**
- Kenshi supports rotation (Q/E, middle mouse), zoom (Home/End), and panning; players report the camera auto-adjusting height over terrain and buildings, which one player calls the only thing they hate about the camera ([Steam discussion](https://steamcommunity.com/app/233860/discussions/0/2650805212050183902/?ctp=2)).
- SpellForce 3's rotating camera "only sometimes struggles with the game's varied geography" ([RPS](https://www.rockpapershotgun.com/spellforce-3-review)).
- Inquisition's tactical camera struggles in tight spaces around obstacles and cannot always show a wide battle at once ([GamesRadar+](https://www.gamesradar.com/dragon-age-inquisition-review/)).
- The original System Lands audit records that the prototype phone view showed about 14–18 tiles across by default, 8–10 zoomed in, and 24–28 zoomed out, and that camera rotation was withdrawn because swapping sprite variants without turning the world misled players; in 3D, rotation must actually reproject the view ([05 §4](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md)).
- Roblox engine constraints for the rig (Scriptable camera, perspective only in published games, manual collision handling) are covered in [04](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/04-roblox-camera-controls-streaming.md).

**Opinion / proposal**
- **Pitch:** overhead around a steep isometric-style angle; third person near eye level behind the shoulder; first person free look. Exact angles are tuning values; the audit's tile-across figures are a better anchor for overhead zoom than any angle.
- **Zoom range overhead:** start from the audit's scale reference (about 8–10 tiles across zoomed in, 24–28 zoomed out) and check on a phone that party members stay readable at the far end.
- **Rotation:** allow stepped rotation (for example quarter turns) in overhead so the player can see behind buildings, but always rotate the real 3D view. Offer a "reset rotation" action.
- **Follow:** follow the selected character or party centroid by default, and break follow as soon as the player pans, as Pillars' "Follow Selected" does.
- **Terrain height:** do not let the overhead camera bob up and down with every hill; smooth terrain-following, since Kenshi players complain about auto height changes.
- **Collision near ground:** in third person, pull the camera in or fade occluders rather than letting it clip; fade tree canopies between camera and character in a forest like Valewood.
- **Indoors and ruins:** raise pitch or fade roofs/walls when the camera is blocked, because Inquisition's tactical camera struggled in tight spaces.

### Q3. Selection and orders

**Verified facts**
- Kenshi: click, Shift-click, drag box, portraits, number keys; right-click to move; hold right-click for an action menu ([Kenshi Wiki](https://kenshi.wiki/controls)).
- Pillars of Eternity console: cycle with bumpers, select all with both bumpers, aim-select by holding both bumpers; reticle snaps to nearest character ([wiki](https://pillarsofeternity.fandom.com/wiki/Controls)).
- Dragon Age: Origins console: bumpers switch members, both select all ([wiki](https://dragonage.fandom.com/wiki/Controls_(Origins))).
- Inquisition tactical camera: switch between party members and issue orders to a spot or enemy ([codex](https://dragonage.fandom.com/wiki/Codex_entry:_Tactical_Camera)).
- Bannerlord: select formation by number, then choose an order from a menu; some orders place a marker on the ground ([RPS](https://www.rockpapershotgun.com/mount-and-blade-2-bannerlord-troops-guide-how-to-raise-and-command-an-army)).
- The audit: a tap resolves against the cell under the finger, and an actor occupies 1 tile with a touch region of about 1.3–1.6 tiles ([05 §4](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md)).

**Opinion / proposal**
- **Party bar** along one screen edge with up to 6 portraits: tap a portrait to select, double-tap or long-press to centre the camera, and a "select all" button. This works the same on touch and controller (bumpers cycle portraits).
- **Tap rules on touch:** tap a party member selects; tap ground or a target with a selection issues the default order (move, gather, attack, interact) based on what was tapped; long-press opens a small context menu (queue order, inspect).
- **Drag box** is optional on touch because one-finger drag is also the pan gesture; prefer party bar plus "select all" on phones.
- **Order queue:** show queued orders as small numbered markers along the path so plans made while paused are visible. Long-press (touch) or a modifier button (controller) appends to the queue.
- **Controller:** cycle selection with bumpers; use a ground reticle that snaps to the nearest valid target, as Pillars does; confirm with A, cancel with B.

### Q4. Touch specifics

**Verified facts**
- Android accessibility guidance recommends touch targets of at least 48dp ([Android accessibility help](https://support.google.com/accessibility/android/answer/7101858?hl=en)).
- WCAG 2.2 target size (minimum) sets 24 by 24 CSS pixels, with a spacing exception ([W3C](https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html)).
- Roblox games default to landscape orientation, and a connected Bluetooth gamepad can become the primary input on a touch device ([Roblox mobile input](https://create.roblox.com/docs/input/mobile)).
- Roblox supports haptics on many phones ([Roblox mobile input](https://create.roblox.com/docs/input/mobile)).
- Gesture handling details (`TouchTapInWorld`, `TouchPan`, `TouchPinch`, unreliable `gameProcessedEvent`) are in [04 §2.4](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/04-roblox-camera-controls-streaming.md).

**Opinion / proposal**
- **One finger, three meanings:** tap = select/order, drag = pan, long-press = context. Use movement and time thresholds so a pan never ends as a tap.
- **Two fingers:** pinch = zoom; a deliberate pinch-in past the closest overhead zoom can offer the switch to direct control, but always also offer an explicit button.
- **Target sizes:** make party portraits and order buttons at least 48dp, larger for primary orders.
- **Thumb reach:** in landscape, put the party bar and the most frequent orders in the bottom corners; keep the centre of the screen clear for the world.
- **Mode button:** a single, always-visible "Direct control / Command" toggle near a bottom corner, so switching never depends on a gesture.
- **Direct control on touch:** left-side virtual stick for movement, right-side drag for look; a small button to return to command view.

### Q5. Controller specifics

**Verified facts**
- Pillars of Eternity console uses a reticle that snaps to the nearest character, bumper cycling, and radial menus that pause the game ([wiki](https://pillarsofeternity.fandom.com/wiki/Controls)).
- RimWorld Console Edition uses a large centre circle instead of a cursor and maps UI corners to shoulder buttons ([DualShockers](https://www.dualshockers.com/rimworld-console-edition-review-ps4-xbox-one/)).
- Inquisition Xbox: left stick scans in tactical camera, right stick cycles targets, Back toggles tactical camera ([wiki](https://dragonage.fandom.com/wiki/Controls_(Inquisition))).
- Dragon Age: Origins console lacked the overhead tactical view ([Critical Gamer](https://criticalgamer.co.uk/2009/11/16/dragon-age-origins-console-review/)).

**Opinion / proposal**
- **Overhead cursor model:** a ground reticle moved by the left stick, with snap to nearby party members, enemies, and interactables. Right stick pans; triggers or D-pad zoom.
- **Selection:** bumpers cycle party members; both bumpers select all. They do so only while no System menu is open; an open menu uses them for tabs. Controller prompts show the current action.
- **Radial menu:** one radial for orders (move, gather, haul, build, attack, hold, follow), opened with a held button; pause while it is open if the game is paused or in planning.
- **Button economy:** keep the same physical buttons for analogous actions across modes where possible: A confirms/interacts, B cancels/back, bumpers cycle party members, the view/menu button or a dedicated button toggles command vs direct. In direct control, the left stick moves the character and the right stick looks.
- **Prompts:** swap on-screen prompts when input type changes, since a gamepad can connect to a phone.

### Q6. Pausing or slowing time while giving orders

**Verified facts**
- Vision: in top-down, paused play is for planning troop movement; unpaused with no plan, troops act automatically; the game is solo / private-server only at first, which allows a true pause ([vision §3, §5](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/vision.md)).
- Combat is real-time with tactical pause (signed off) ([05](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md)).
- Kenshi: pause plus 2× and 5× speeds ([wiki](https://kenshi.wiki/controls)).
- Inquisition: tactical camera pauses, and holding a trigger advances time ([codex](https://dragonage.fandom.com/wiki/Codex_entry:_Tactical_Camera)); time can be sped up and slowed smoothly ([GamesRadar+](https://www.gamesradar.com/dragon-age-inquisition-review/)).
- Pillars of Eternity console: radial menus pause automatically and stay paused after selection; slow and fast modes exist ([wiki](https://pillarsofeternity.fandom.com/wiki/Controls)).
- The prototype offered Pause, 1×, 2×, 5×, 10×; canon locks speeds above 5× until Village tier ([05 §3](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md)).

**Opinion / proposal**
- **Pause is its own control.** Switching views never pauses, and there is no pause-on-entry option (decision 5 in [vision §5](../vision.md#5-decisions--owner-2026-12-28)). The player pauses with a separate control; while unpaused in top-down, troops without a plan act automatically.
- **Direct control runs in real time.** Switching to direct control unpauses, because first/third-person play is about acting, not planning.
- **Hold-to-advance:** while paused in command view, holding a button (touch: hold a "play" button) runs time briefly, echoing Inquisition's hold-to-advance.
- **Auto-pause options:** optional pause when a party member is attacked or finishes a queued plan, so unpaused automatic play does not run away from the player. Off by default, except the optional auto-pause in the opening's first fights ([43 §6](43-accessibility-and-controls.md)).
- Keep the pause state clearly visible (a paused banner or desaturated tint) so players never mistake paused planning for a frozen game.

### Q7. Common complaints

**Verified facts**
- Inquisition: tactical camera "doesn't always work as intended"; wide battles exceed the screen; tight spaces cause camera trouble ([GamesRadar+](https://www.gamesradar.com/dragon-age-inquisition-review/)); selecting party members can unpause combat ([wiki](https://dragonage.fandom.com/wiki/Controls_(Inquisition))).
- Dragon Age: Origins console: no overhead tactical view; radial wheel not a substitute ([Critical Gamer](https://criticalgamer.co.uk/2009/11/16/dragon-age-origins-console-review/)).
- Kenshi: camera control frustrating for some players; auto height adjustment disliked ([Steam](https://steamcommunity.com/app/233860/discussions/0/2650805212050183902/?ctp=2)).
- SpellForce 3: rotating camera sometimes struggles with geography ([RPS](https://www.rockpapershotgun.com/spellforce-3-review)); rotation direction reverses between views in the third-person mod ([forum](https://forum.spellforce.info/viewtopic.php?t=74)).
- Wartales: camera auto-moves to next character against player input; rotation sticking; unclear impassable terrain (player posts, [Steam](https://steamcommunity.com/app/1527950/discussions/0/553490771730250019/)).
- RimWorld Console Edition: layered menus and radial menus slow some tasks; some commands need stick clicks or simultaneous presses ([DualShockers](https://www.dualshockers.com/rimworld-console-edition-review-ps4-xbox-one/)).
- Pillars of Eternity PC: controller play through cursor emulation "can be slow and cumbersome" ([wiki](https://pillarsofeternity.fandom.com/wiki/Controls)).

**Opinion / proposal**
- The recurring themes are: camera moving on its own, camera fighting terrain and obstacles, inconsistent rotation, cursor emulation on controllers, and deep menu layers. Design against each explicitly (see pitfalls).

### Q8. Readability from overhead while looking good at ground level

**Verified facts**
- Inherited readability priority: characters > interaction affordances > resource nodes, structures, and roadblocks > traversability and routes > terrain boundaries > decoration; no decorative look-alikes of harvestable or blocking objects ([05 §5](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md)).
- A Wartales player says they miss a clear indication of impassable terrain ([Steam](https://steamcommunity.com/app/1527950/discussions/0/553490771730250019/)).
- Roblox `Highlight` can outline objects and show them through occluders with `AlwaysOnTop`; clients display at most 255 highlights ([Roblox highlighting](https://create.roblox.com/docs/effects/highlighting)).

**Opinion / proposal**
- Use **selection rings on the ground** for party members and targets; rings read from overhead and from third person.
- Fade or cut away **canopies** over the party in overhead view so characters stay visible; keep trunks and ground contact intact so the forest still looks like a forest at ground level.
- Show **order markers and queued paths** only in command view or while paused, to keep direct-control views clean.
- Mark impassable terrain and blocked routes explicitly in command view (the Wartales complaint).
- Detailed palette and silhouette guidance belongs in the Valewood art direction report.

---

## 4. UX recommendations for the overhead ↔ direct-control switch (proposal)

All items below are **proposals** for lead review and owner sign-off.

1. **Explicit mode toggle on both inputs.** Touch: a dedicated button in a bottom corner. Xbox: a dedicated button (for example View or a bumper chord only if nothing else needs it). Pinch-to-switch may be an optional extra, never the only way.
2. **One continuous camera move.** Blend distance, pitch, and field of view along one path from overhead to third person to first person, with frame-rate-independent smoothing (as proposed in 04). No cuts unless the player chooses "instant switch" in settings.
3. **Keep orientation.** Preserve yaw across the switch and keep rotation direction identical in every mode.
4. **Keep the subject.** Direct control starts on the currently selected party member; returning to overhead centres on the character just controlled.
5. **Pause on its own control.** Switching views never pauses; the player uses a separate pause control (decision 5). Hold-to-advance remains available while paused.
6. **Party bar everywhere.** Up to 6 portraits on one edge; tap or bumper-cycle to select; selecting a portrait in direct control switches the controlled character without changing camera mode.
7. **Reticle with snap on Xbox in command view.** Left stick moves the reticle, snap to valid targets, A confirms, B cancels; bumpers cycle members; both bumpers select all.
8. **Touch gesture split.** Tap selects/orders, drag pans, long-press opens context/queue, pinch zooms; a pan never resolves as a tap.
9. **Radial order menu.** One radial with a small set of orders, shared by touch (long-press) and Xbox (held button); pauses while open during planning.
10. **Visible plans.** Queued orders appear as numbered markers and path lines while paused, and clear when executed.
11. **No surprise camera motion.** Never auto-move the camera to another character without the player's input; offer "centre on selection" instead.
12. **Readable feedback.** Ground rings for selection, canopy fade over the party in overhead view, clear paused indicator, and haptic confirmation for orders on supported devices.

---

## 5. Pitfalls

- **Gesture collisions on touch:** pan vs drag-select vs order; pinch vs two-finger rotate. Classify gestures explicitly.
- **Cursor emulation on controller:** moving a mouse-like cursor with a stick is slow (Pillars PC note). Prefer reticle plus snap.
- **Losing the overhead view on console:** Dragon Age: Origins console dropped the tactical view; do not ship a controller version that cannot command the party.
- **Auto camera movement** that overrides the player (Wartales complaint) and **auto height changes** over terrain (Kenshi complaint).
- **Rotation reversal** between modes (SpellForce 3 mod thread).
- **Camera blocked** by trees, roofs, and ruins in third person and in tight tactical views (Inquisition review).
- **Unpausing by accident** when selecting party members (Inquisition controls note).
- **Menu depth on controller:** layered radial menus slow frequent actions (RimWorld console review). Keep frequent orders within one or two presses.
- **Canopy occlusion** hiding the party from overhead in a forest.
- **Mode switch during combat** that changes who is controlled or drops queued orders; define what happens to queued orders on each switch.
- **Streaming pop-in** when zooming out or panning overhead; covered technically in 04.

---

## 6. Open questions for the owner

- ~~Does entering top-down always pause?~~ Resolved by decision 5: switching to top-down does not pause.
- Is pinch-to-switch wanted on touch, or only the explicit button?
- ~~Should overhead rotation be free, stepped, or fixed?~~ Proposed resolution: stepped quarter turns of the real 3D view, plus reset rotation (see §3, Q2).
- What happens to a planned order queue when the player takes direct control mid-plan?

---

## 7. Sources

- System Lands (RBX) vision: https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/vision.md
- System Lands (RBX) 04 — Roblox technical research: https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/04-roblox-camera-controls-streaming.md
- System Lands (RBX) 05 — Original System Lands audit: https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md
- Kenshi Wiki, Controls: https://kenshi.wiki/controls
- Kenshi Steam discussion, Controlling Camera View: https://steamcommunity.com/app/233860/discussions/0/2650805212050183902/?ctp=2
- Rock Paper Shotgun, SpellForce 3 review: https://www.rockpapershotgun.com/spellforce-3-review
- SpellForce forum, 3rd person view mod: https://forum.spellforce.info/viewtopic.php?t=74
- Steam discussion, SpellForce 3 Reforced zoom: https://steamcommunity.com/app/311290/discussions/0/2549465882922026309/
- Rock Paper Shotgun, Bannerlord troops guide: https://www.rockpapershotgun.com/mount-and-blade-2-bannerlord-troops-guide-how-to-raise-and-command-an-army
- Bannerlord battlefield controls guide: https://blink5.org/mountandblade-bannor-lords-2/battlefield-controls-ui-settings
- Dragon Age Wiki, Controls (Origins): https://dragonage.fandom.com/wiki/Controls_(Origins)
- Critical Gamer, Dragon Age Origins console review: https://criticalgamer.co.uk/2009/11/16/dragon-age-origins-console-review/
- Dragon Age Wiki, Controls (Inquisition): https://dragonage.fandom.com/wiki/Controls_(Inquisition)
- Dragon Age Wiki, Codex entry: Tactical Camera: https://dragonage.fandom.com/wiki/Codex_entry:_Tactical_Camera
- GamesRadar+, Dragon Age: Inquisition review: https://www.gamesradar.com/dragon-age-inquisition-review/
- Pillars of Eternity Wiki, Controls: https://pillarsofeternity.fandom.com/wiki/Controls
- DualShockers, RimWorld Console Edition review: https://www.dualshockers.com/rimworld-console-edition-review-ps4-xbox-one/
- Rock Paper Shotgun, Wartales review: https://www.rockpapershotgun.com/wartales-review
- Wartales Steam discussion, controls: https://steamcommunity.com/app/1527950/discussions/0/553490771730250019/
- Wikipedia, Black & White (video game): https://en.wikipedia.org/wiki/Black_%26_White_%28video_game%29
- Android accessibility help, Touch target size: https://support.google.com/accessibility/android/answer/7101858?hl=en
- W3C, Understanding Target Size (Minimum): https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html
- Roblox Creator Docs, Mobile input: https://create.roblox.com/docs/input/mobile
- Roblox Creator Docs, Highlighting objects: https://create.roblox.com/docs/effects/highlighting
