# Testing System Lands

The current build always contains the latest milestone. Sections for later milestones are at the end of this file; where they replace earlier behaviour, the later section applies. The build label, performance readout and recording rules below apply to every milestone.

# S0 foundation

This is the S0 milestone from `docs/design/first-loop-spec.md` section 6.1: a project skeleton and an empty place. Nothing here is gameplay.

S0 passes when a person joins the place, sees a build label that includes the tag count, and records baseline memory and FPS, on an Android phone with touch and on Xbox with a controller.

## 1. Automated checks (desktop, before device testing)

Install the tools listed in `rokit.toml` with `rokit install`, then from the repo root run:

```
bash tools/run-checks.sh
```

It runs StyLua, Selene, the shared-code boundary check, the tag registry check, the Lune tests under `tests/`, and a Rojo build. Every step should pass. The same checks run on every pull request (`.github/workflows/ci.yml`).

To build the place file:

```
rojo build roblox/places/default.project.json --output system-lands-s0.rbxl
```

## 2. Open the place

Every push to `main` runs `.github/workflows/publish.yml`, which checks and builds the place and publishes it to the private test experience. It can also be run by hand from the Actions tab. It needs the repository secret `ROBLOX_API_KEY` (Place Publishing, write) and the repository variables `SL_UNIVERSE_ID` and `SL_PLACE_ID`; until all three are set it skips publishing with a notice. You can also open the built file in Roblox Studio on a desktop.

In Studio you can also use the device emulator (Test tab) to preview phone screen sizes, but the acceptance run must be on a real Android phone and a real Xbox.

## 3. What you should see

- A flat patch of tiles. Each tile is 4 studs wide. The brown border marks one 32 x 32 tile cell.
- A tan cube beside the spawn, one tile wide and one tile tall (4 x 4 x 4 studs), with a sign: "1 tile = 4 studs".
- Top left: the build label, for example `S0 foundation | tags: 188 (149 active, 39 reserved)`.
- Top right: a performance readout that updates every 5 seconds: FPS, p95 frame time, worst frame, frames over 100 ms, client memory, and session average FPS.
- From S1 on, the default Roblox character is replaced by three party members with custom cameras and controls (see S1 below).

## 4. Android phone (touch)

1. Join the place from the Roblox app on the phone, in landscape.
2. Check the build label is readable and shows `tags: 188 (149 active, 39 reserved)`.
3. Check the tile patch, the border and the 4-stud marker are visible and the character stands on the tiles without falling through.
4. Walk around with the thumbstick for about 3 minutes.
5. Record from the readout: FPS, p95 frame, worst frame, frames over 100 ms, and client memory. Note the phone model and RAM.
6. Repeat the 3-minute run two more times (3 runs in all). Write down the median and the worst result.
7. Target for a low-end Android phone: at least 30 FPS, p95 at or below 33.33 ms, no more than 1 frame over 100 ms per minute, client memory around 1,000 MB or less (to be recalibrated after S0).
8. Leave and rejoin once. Check the label appears again and nothing errors.

## 5. Xbox (controller)

1. Join the place on the Xbox with a controller.
2. Do the same checks as steps 2 to 6 above, moving with the left stick.
3. Check the label and readout are readable from the couch on the TV.
4. Target for Xbox: at least 60 FPS, p95 at or below 16.67 ms, no more than 1 frame over 100 ms per minute, client memory around 2,000 MB or less (to be recalibrated after S0).

## 6. Record

For each run note: build label, device model, OS, network type, graphics setting, FPS, p95 frame time, worst frame, frames over 100 ms, client memory, and anything odd. A crash fails the milestone. Report phone and Xbox results separately; do not average them.

## Known limits of this spike

- No gameplay, NPCs, saves, custom camera or custom controls yet.
- The tile patch is a scale reference only, not generated world content.
- The performance readout is a helper for recording baselines. It does not replace Roblox's own MicroProfiler or Developer Console memory view.

# S1 cameras, orders and pause (B008–B015)

You start in third person with three party members on a 32 x 32 tile area with a crossroads and a grey wall. The counter under the clock shows the view and how many switches you have made. Orders given while paused queue up (up to 4 per member) and show as numbered dashed lines. Only Move, Follow and Hold work in S1; other orders arrive with combat and stealth. Until S3 adds pathfinding, a move order that crosses the wall is skipped with a notice.

## Android phone (touch)

1. Walk with the left stick and drag elsewhere to turn the camera. Check that walking on the road is faster than on grass and that the two allies follow.
2. Tap **Orders → 1st / 3rd person**, then **View**, then **View** again. Repeat until the counter reaches 20. Nobody should jump to a new place and each switch should finish within half a second.
3. In top-down, tap the ground to move the selected member. Check the clock keeps running. Drag to pan, pinch or use **Zoom**, and tap **Rotate**.
4. Tap **Pause**. Confirm the clock and all members stay frozen for 60 seconds.
5. While paused, tap two or three ground spots for one member, tap **Undo** once, then tap **Resume**. The member should follow the remaining plan.
6. Pause again, give an order, then tap **View**. Time should resume in direct control.
7. Use **Orders** to try Follow, Hold, Change speed and Reset camera. Tap **All** in top-down to order the whole party.
8. Compare a member with the tan 4-stud block and note whether 4 studs per tile feels right. Record FPS and memory.

## Xbox (controller)

1. Left stick moves, right stick turns the camera. D-pad left toggles sprint and D-pad right changes speed.
2. Alternate the View button and clicking the right stick until the counter reaches 20. Positions must not change.
3. In top-down, move the white cursor with the left stick and press A to order a move. Pan with the right stick, zoom with LT/RT and rotate with D-pad left/right.
4. Press D-pad down to pause and confirm everything stays frozen for 60 seconds.
5. While paused, place several moves with A, undo one with B, switch members with LB/RB (both together selects all), then resume with D-pad down.
6. Open Orders with X in top-down or RT in direct control. Choose with D-pad up/down and A.
7. Check the 4-stud scale from the couch and record FPS and memory.

# S2 saves and items (B016–B022)

The game now opens on a Worlds menu with three slots. Saves use Roblox DataStores, so test in the published private place. In an unpublished Studio session saves are temporary. The game autosaves every 3 minutes. Interrupted saves (10 cases) and cross-world transfers are covered by the automated tests in `tests/roblox/storage_spec.luau` and `tests/shared/inventory_spec.luau`.

## Android phone (touch)

1. Create a world in slot 1. Tap **System → Pack**, then **Test: add wood + mana-dense wood**. Check that plain wood and mana-dense wood are separate rows.
2. Tap a row and give one item to another member. Tap **Menu → Save now** and look for "Saved" with a size.
3. Walk somewhere, then **Menu → Save and quit**.
4. Create worlds in slots 2 and 3. Check each starts with only the starting kit and 10 tallies.
5. Reopen slot 1. Position, clock, items and the separate mana-dense stack should be as you left them. Repeat **Save and quit → Continue** several times (20 cycles are also run automatically).
6. Leave the experience without saving through the menu, rejoin and continue. Recent progress should be there.
7. Open slot 3 and choose **Delete**. **Cancel** is first. Cancel once, then delete.

## Xbox (controller)

1. Use D-pad up/down, A to choose and B to go back in the Worlds menu.
2. In a world, tap D-pad up (under half a second) to open the System menu.
3. Repeat steps 1–7 above with the controller. Check that the delete confirmation starts on **Cancel**.

# S3 streaming (B023–B029)

Worlds now open in a streamed 20 x 12 cell Valewood with coarse geography (the detailed layout comes in M3). Create a new world for this test. You start on the road in cell [2_6]. A roofed hut stands to the north-east, two oaks to the north-west and a lookout post with a yellow flag to the south-west. The S1 test area and its 4-stud block are no longer used. Interacting harvests a whole node at once; this is a stand-in until gathering arrives in M2. Trees on the opening route are always young, so walk one cell north into [2_5] to see varied tree ages.

## Android phone (touch)

1. Walk east along the road until the cell changes to [3_6], then back. Cross 10 times in each view (third person, first person, and top-down with move orders). Ground should always be there ahead of you.
2. Walk through the hut door. The roof should hide and the label should read "Indoors". In top-down, order a member inside from outside to check pathfinding.
3. In top-down, pan as far as you can. The explored count must not change.
4. Use the lookout. The seen count should rise.
5. Go north into [2_5] and harvest a tree. Note its age. Save and quit, continue, and check the stump is still there with the same age.
6. Walk east for about a minute and record FPS, frames over 100 ms and memory.

## Xbox (controller)

1. Repeat the steps above. A interacts in direct control. In top-down, use **X → Leader: interact**.
2. Check that canopies between the camera and your character fade.

# S4 combat and AI (B030–B037, B117, B118, B136)

Open **Orders → Test fights** to start a fight. The first fight hands out test weapons: knives for the first two members, a shield for the second and a bow for the third. Enemies appear about 11 tiles ahead, facing away. Vision cones on the ground show their sight (in top-down, or while sneaking). Walk around in front of them, or attack, to start the fight. The starting point stands in for a camp, and there is no natural healing yet, so use **Test fights → Heal party**.

## Android phone (touch)

1. Start **Lone hound**. Walk into its sight and watch the "?" meter fill. Step out of sight while it reads Investigating: it should walk to where it last saw you, look around and go back.
2. Tap **Attack** to strike. Hold it for a heavy attack. Direct strikes that reach should never show "Miss".
3. When an orange or red shape appears on the ground, tap **Dodge** or hold **Block**.
4. Start **Hound pack** or **Barkcutters** (3 against 4) and win. Barkcutters surrender instead of falling.
5. In a fight, choose **Test fights → Down an ally**. Walk next to them and tap **Interact** to revive, or let the other ally do it.
6. Harvest a tree, then choose **Test fights → Wipe party**. You should wake at the start with 30% health. Walk back and recover your pack.
7. In top-down, pause, tap an enemy to order an attack, then resume. Ordered attacks can miss. Try **Orders → Companion behavior**, **Retreat** and **Revive**.
8. Save and quit during a fight. After continuing, the fight is still on and enemies wait 2 seconds.
9. Turn on **Test fights → Stress crowd**, fight a pack, and record FPS and memory. The banner outside combat shows full + reduced rigs (at most 24 + 24).

## Xbox (controller)

1. Repeat the steps above. X attacks (hold for heavy), B dodges, holding RT blocks during combat and A revives. Open **Orders** with RT outside combat.
2. In top-down, put the cursor on an enemy or a downed ally and press A.
3. Check that telegraphs, health bars and the off-screen "!" markers are readable from the couch.

# Decisions 63 and 64: Xbox game menu and combat speed

Decision 63: on Xbox, holding D-pad up for about 0.5 seconds opens the game menu, because Roblox reserves the Menu button. A tap on D-pad up still opens the pack. Decision 64: when combat starts, time drops to 1x, and the player may raise the speed again during the fight.

## Xbox (controller)

1. In a world, in third person, tap D-pad up and let go quickly. the System menu should open. Close it with B.
2. Hold D-pad up for about a second. The game menu should open once, while the button is still held, and the System menu should not open when you let go. Try **Save now** and **Save and quit** from it, then reopen the world.
3. Repeat steps 1 and 2 in top-down view.
4. Open **Orders**, then press D-pad up. The selection should move up, and holding D-pad up should not open the game menu. Close Orders. Do the same inside the System menu.
5. Hold D-pad up for about a quarter of a second and release. Only the System menu should open.
6. Set the speed to 5x with D-pad right (or **Orders → Change speed** in top-down). Start **Orders → Test fights → Hound pack** and start the fight. The banner should drop to 1x when "Combat!" appears.
7. During the fight, change speed to 2x and then 5x. The speed should change and the fight should run faster. Pause with D-pad down and resume; play continues at the speed you chose.
8. Pause before a fight starts, then start one. The game should stay paused, and resuming should return to 1x.

## Android phone (touch)

1. Set the speed to 5x, start a test fight, and check that the banner drops to 1x when combat starts.
2. During the fight, use **Orders → Change speed** to raise it to 2x and 5x. The fight should speed up.

# Foundation hardening and smoke checklist

This pass hardens S0–S4. It adds no gameplay. `tests/smoke/smoke_spec.luau` runs the real server and client scripts together in a stand-in engine, and `tests/roblox/hardening_spec.luau` covers the recovery rules. Neither replaces a device run.

What changed:
- Storage calls retry up to 3 times. Every world gets a backup when it is first opened. A damaged, missing or unloadable save offers its backup. Saves from a newer version are still refused untouched.
- An error in one system is caught and logged. A red **Errors** button appears at the bottom of the screen. **Game menu → Dev console** shows the same log.
- The first player on a server keeps it. Any connected controller works, and held inputs are released when a controller disconnects or the Roblox menu opens.
- The performance readout shows memory against its budget (1,000 MB phone, 2,000 MB Xbox).

## Smoke checklist (about 5 minutes per device)

1. Join. The Worlds menu appears within 15 seconds on a phone or 10 on Xbox.
2. Create or continue a world. Ground, party and HUD appear.
3. Walk for 10 seconds and stop. The character stops with you.
4. Switch through all three views.
5. Pause, give a move order in top-down, and resume.
6. Start **Orders → Test fights → Lone hound** and fight briefly.
7. Open **Game menu → Dev console** (phone: **Menu**; Xbox: hold D-pad up). It should say "no errors". If it doesn't, photograph it.
8. Check memory is under budget.
9. Save and quit, then continue.
10. Leave the experience and rejoin straight away. The world should open without a "open in another session" message.

## Android phone (touch)

- Drag the stick and lift your finger outside it. Movement stops.
- Switch to another app mid-walk and come back. Nothing keeps moving.
- If you have a Bluetooth controller, connect it and press a button. Touching the screen brings the touch buttons back.

## Xbox (controller)

- Hold the left stick, open the Roblox menu and close it. The character is not still walking.
- Turn the controller off and on again. Controls come back.
- Confirm the View button switches views.

## Keyboard (optional)

WASD moves, I opens the System menu, Y inspects, C sneaks, M opens the game menu, Q/E switch tabs, and W/S or the arrow keys, Enter and Backspace work inside menus.

# S5 interface shell (B038–B044, B119, B136)

The System menu has six tabs: Status, Pack, Paths, Journal, Map and Messages. Opening it does not pause the game. Paths, growth, quests and the two people near the start are sample content for now, and what you tell those people is forgotten on reload. The game menu holds World rules, Settings, Field Guide, Save now and Save and quit. On the phone, **Change speed** and **1st / 3rd person** are now inside **Orders**, and one **Zoom** button steps in and then back out.

## Android phone (touch)

1. Tap **System**. Check that Status lists 12 stats including Perception, that **(switch)** changes member and that **Show growth** lists proficiencies. Try **Pause to read**.
2. In **Pack**, add test wood, tap a row and give some to another member. Tap a tag to read its description.
3. In **Paths**, open a Path. Use **Filter** and check that the list narrows.
4. Look at **Journal**, **Map** (only discovered cells are drawn) and **Messages**.
5. Tap **Inspect** and choose the Young collector. Most tabs should be locked.
6. Walk up to the Young collector and tap **Interact**. Ask about them, then about the notebook, promise to look and choose "Count on me." Inspect again: they should be Trusted and show 12 stats.
7. Talk to the Trader, buy something and sell something. The stall is open 06:00–20:00.
8. In top-down, pause and queue a few orders. The strip under the location shows the plan.
9. Start **Orders → Test fights → Lone hound**. In top-down its vision cone should show and stop at walls. In third person, tap **Sneak**: you move slower, the cone appears and a label shows Hidden, Being noticed or Detected. Each notice state has its own mark and name.
10. In **Menu → Settings**, change **Vision cones** to Selected and Off.
11. Check that no buttons overlap and that all text is readable.

## Xbox (controller)

1. Tap D-pad up to open the System menu. LB/RB or D-pad left/right change tabs, LT/RT change member, Y pauses and resumes, A chooses and B goes back.
2. Press Y in the world to inspect.
3. Repeat steps 1–10 above.
4. In third person, hold RT and press X to sneak. Letting go of RT alone opens Orders. In top-down, click the right stick to sneak. While paused in third person, X opens Orders.
5. Hold D-pad up and open World rules, Settings and Field Guide. Check that long lists scroll with the selection.

# M3 stealth (B120–B124, B126, B132–B135)

Use **Orders → Test fights → Lone guard** or **Guard pair**. The guards start facing away. Knockouts are non-lethal. Stealth practice is recorded but gives no growth until progression is connected.

## Android phone (touch)

1. Start **Lone guard**. Walk up behind the guard without sneaking: within about 4 tiles they should hear you.
2. Start it again and tap **Sneak**. Come up behind the guard and tap **Knock out**. After about a second the guard lies down with a 60 s "Knocked out" label.
3. Tap **Pick up**. You move slowly and a "Carrying" label counts down. Attack is refused. **Save and quit**, continue, and check you are still carrying. Tap **Set down**.
4. Wait for the guard to wake. Tap **Talk**, then **Let go**.
5. Start **Guard pair**. In top-down choose **Orders → Distract** and tap near them. One walks over and the other turns to look.
6. Knock one out where the other can see them. The other should come and wake them.
7. Pause, choose **Orders → Ambush**, give a member an order and read the range and bonus. Choose **Set ambush** and resume. Try **On my signal** with the **Start ambush** button.
8. Attack a guard from behind: "Ambush opener!" shows. With a pair, an alerted guard calls the other after 1 s.
9. Inspect a hound: the card shows "Perception: Sharp (7)" and its sight range.

## Xbox (controller)

1. Repeat the steps above. A runs Knock out, Pick up and Set down. B cancels a knockout.
2. RT (X in top-down) opens Orders for Distract, Ambush and Start ambush. In top-down, aim a distraction with the stick and press A.
3. In the ambush planner, D-pad moves, A chooses and B goes back.

# M3 world, quests and people (B070–B073, B075, B076)

Start a **new world**. Older saves keep the test world. The tracked goal and its direction show at the bottom of the screen.

## Android phone (touch)

1. You wake alone in the Awakening Clearing. Walk to the bundle and tap **Interact**.
2. Follow the road east and examine the tracks at the waymark. Go north into the captors' camp (see the stealth rescue below), talk to Gareth and untie him. "Leadership 1" shows.
3. Open **System → Pack** and give Gareth one item.
4. Take the trail cache on the road, turn north to the overlook, use it, then examine the tracks in Fenrahollow. A lone hound waits to the south.
5. At the first camp use the fire to eat, treat and rest.
6. At the junction take Tavi's quest, fetch the notebook to the south and invite Tavi.
7. Clear the fallen tree or walk around it. At Asterisk talk to a resident, then open **Journal → Show people**, talk to Gareth and part ways.
8. Read the notices and follow the Home Again quests. Trade with Brenna.
9. Open a quest in the Journal to track or pin it. **Save and quit** and continue: quests and party remain.

## Xbox (controller)

1. Repeat the steps above. A interacts and chooses, B goes back.
2. Tap D-pad up for the System menu and use LB/RB to reach the Journal.

# M3 companion behavior (B138–B140)

Presets replace the old stances. Use a world with at least two party members. Settlement work can be set up and saved, but companions do not carry it out yet (B141).

## Android phone (touch)

1. Tap **Orders → Companion behavior**. The same screen is in **Menu**. Tap the name row to switch member.
2. Choose **Defensive**, then **Rule 1 → Attack the leader's target** and **Rule 2 → Fall back under 25%**.
3. Start **Orders → Test fights → Hound pack**. The companion should stay close until you attack, then go for your target.
4. Give a companion two bandages and choose **Support**. In a fight, "bandages" shows when someone drops below half Health.
5. Choose **Stealthy** and walk near an unaware enemy. The companion should sneak, and stand up again when you leave.
6. Open the **Settlement** tab. Turn work on, tap a job to cycle its priority, tap a time block and try a ready-made schedule.
7. **Save and quit** and continue. All choices remain.

## Xbox (controller)

1. Open the screen with RT → **Companion behavior**, or hold D-pad up for the game menu.
2. D-pad moves, A chooses, B goes back, LB/RB change tab and LT/RT change member. Repeat the steps above.

# M3 stealth rescue and road ambush (B125, B137)

Start a new world. Random road ambushes arrive in M4; until then use the test entries.

## Android phone (touch)

1. Walk north from the road toward the captors' camp. Lesson prompts appear above the goal. They never pause the game, and the Field Guide keeps them.
2. Sneak into the brush south of the patrol path. The captor walks a 30 s round and waits 10 s at the west end. Cross then and untie Gareth.
3. In another world, try **Orders → Distract**, a knockout from behind, or **Orders → Ambush**.
4. The sign south of the camp offers paying 5 tallies or fighting. A captor who surrenders flees.
5. With Gareth in the party, choose **Orders → Test fights → Road ambush (Observation 6)** and walk east. Examine the scattered goods. Gareth calls out the Barkcutters.
6. Walk closer and choose to pay, talk or fight. Or go to Esi in Asterisk and warn her.
7. Choose **Road ambush (Observation 1)** and walk in. "Ambush!" shows with a direction before they attack. With ordinary Perception nobody braces (the last check needs 2), so the warning is 1.5 s. You can pause during the warning, then fight or run.

## Xbox (controller)

1. Repeat the steps above. The first prompt names RT + X. A examines signs and chooses.
2. D-pad down pauses during the ambush warning.

# M3 guidance and Field Guide (B074)

## Android phone (touch)

1. Start a new world. A tip above the goal explains moving and offers skipping. Tips never pause or move the camera.
2. Walk and take the bundle. The next tip follows. Anything you already did is skipped.
3. Start a fight. A fighting tip and an auto-pause offer appear. Answer in **Orders**: accept, not now, or never ask. The offer comes only in the first two fights.
4. After the first fight, a downed companion has only a sore leg.
5. **Menu → Skip guidance** hides tips only. The goal line, its direction and its distance stay, and quests carry on. **Menu → Field Guide** lists every lesson, marks learned ones and turns guidance and auto-pause on or off.
6. Save and reload. These choices remain.

## Xbox (controller)

1. Repeat the steps. Tips name controller buttons. RT opens Orders to skip; hold D-pad up for the game menu.
2. To answer the auto-pause offer in a fight, press D-pad down and then X.

# Playtest fixes (12/29 phone playtest)

The build label at the top left now reads "M3 opening". If it still says "S4 combat (hardened)", the place is an old server or the app has not reloaded.

## Android phone (touch)

1. The top-left build label and the top-right perf readout sit clear of the screen edge and rounded corners.
2. Load a world saved before M3. A notice says: "This world was made before the opening. Start a new world from the game menu to play it."
3. Tap **Menu**. The game menu lists **Start a new world (saves this one, opens the world list)**. It saves and shows the world list, where an empty slot says **New world**.
4. Start a fight with **Orders → Test fights → Hound pack**. Foe nameplates and health bars stack upward instead of piling up, and they no longer draw over the area label or party labels. Defeated labels fade out after about 3 seconds.
5. Party members stop at melee range instead of standing inside hounds. Defeated hounds sink and fade and do not push anyone.
6. In top-down, tap **All** and give each member a few move orders. Each member's path has its own color and is shifted slightly sideways, so the numbered waypoints stay readable. Select one member: the other members' paths dim.
7. Tap an unreachable spot. "Can't walk there" appears in its own slot below the area label and the order strip.
8. Watch the perf readout for 3 minutes. Note memory and the worst frame. The 1,000 MB figure is the spec's initial phone ceiling (spec 5.4, "recalibrate after S0"), and "(near)" means 85% of it.

## Xbox (controller)

1. Repeat the steps above with the controller. Hold D-pad up to open the game menu and choose **Start a new world**.
2. In top-down, press LB + RB to select All and check the paths.

# M3 character creation (B077)

New worlds now open **World settings** and then **Your character** before the opening. For the quickest start in any other test, choose **Standard** and then **Use defaults**.

## Android phone (touch)

1. Choose an empty slot. **World settings** lists Standard, Story and Hardcore. **Back** returns to the world list.
2. Choose one. **Your character** shows a preview of the figure. **Randomize** changes looks and stats.
3. Change the name with **-** and **+**, or tap **Type a name**. Change skin tone, hair or headwear and its colour, both outfit colours and the build. The preview follows.
4. On **Stats**, tap Fighter, Caster or Scout, or adjust any of the 12 stats. No stat takes more than 5 points and no more than 10 can be spent.
5. Tap **Start**. The figure in the world matches, and **System → Status** shows the name, stats and any unspent points.
6. Save and reload. Everything is kept. **Menu → World rules** shows the chosen preset.
7. In another slot, **Use defaults** starts at once as the Lost Wanderer with 10 unspent points.

## Xbox (controller)

1. A chooses a preset. D-pad up and down move, left and right change a value, LB and RB switch tabs, B goes back.
2. A on **Type a name** opens the on-screen keyboard.
3. Y starts from anywhere on the character screen. A on **Use defaults** starts at once.

# R15 rigs and animation (B143, B144)

The player, companions, villagers and humanoid foes now have jointed bodies. Beasts keep their old shapes. The build label reads "M3 R15 rigs".

## Android phone (touch)

1. In **Your character**, try each build and headwear. The preview shows arms and legs, and the figure in the world matches.
2. Walk. Legs and arms swing, and stop into a gentle idle when you stop.
3. In a test fight, attacks wind up and swing, and a dodge is a quick crouch.
4. Knock out and carry a guard. The body falls and lies down, then rests across your arms.
5. Pause mid-walk. Every pose freezes until you resume.
6. In first person your own body is hidden. Check the frame rate near a group of people.

## Xbox (controller)

1. Repeat the walk, fight, dodge and pause checks with the controller.

# S6 off-screen life, part 1 (B045, B049)

Abstract travel, daily schedules, cohorts and pending life changes are covered by the automated tests in `tests/shared/abstract_spec.luau` and `tests/shared/cohorts_spec.luau`, including save and reload of the reserved `cohorts`, `pending_life` and `life_events` keys.

### S6 families and households

Automated Lune tests cover age clocks, lineage, births, adoption, passing, inheritance, and seeded households across save and reload.

### S6 off-screen life (B050)

`lune run tests/shared/s6_stress_spec` ran three six-day simulations per population at 5×. The highest p95 life-hook times were 0.000182 ms/step for 100 people and 0.001673 ms/step for 1,000, below the 0.25 ms budget. The slowest individual step took 0.3942 ms. Distant checks peaked at 10 per real-time second using the test clock.

The 80-NPC fixture with 20 detailed NPCs and 240 lineage records encoded to 37,098 payload bytes and 43,601 bytes including the inline envelope (200,000-byte target). Tests also cover pause, offline reload, partially completed checks, and one birth and inheritance across reload. Phone and Xbox checks wait for the owner's playtest.

## Valewood Codex data

These are content reviews of `shared/data/codex.luau`. There is no playable Codex screen yet.

- Android phone (touch) — Scroll through the file and check that short entries read clearly. Check that the lone hound shares the Greyroot page.
- Xbox (controller) — Scroll through the file in a browser with the controller. Check that the ruins, Gareth's story and the marker inscription each have a separate condition.

## Wounds and lasting injuries

Automated tests cover the logic in `tests/shared/injury_spec.luau`. Device checks wait for a playtest with treatment UI.

- Android phone (touch) — Tap treatment, cancel before 3 seconds and check supplies. Complete treatment, then sleep twice and check recovery.
- Xbox (controller) — Select a lasting injury, equip a brace and check the halved penalty. Visit the healer twice in one day, then on three more days. Verify four charges totaling 40 tallies and full recovery.

## M1 progression logic

Automated tests cover proficiency growth, Stealth, Path steps, slots and tag rules. Device checks will come with the Paths and Status screens after S5.

## Rewards and perks

Logic only. Run device checks when the screens arrive.

- Android (touch) — Tap to defer a Choice and bank a Seed. Reload, verify at most three options each, then tap to claim each once. Reload and verify neither can pay again.
- Xbox (controller) — Use the D-pad and A to claim a PERCEPTION reward at +5. Verify +1 USP and unchanged PERCEPTION. Equip a title alongside matching perks and check the +50% and ×1.25 limits.

## Skills and evolution (B056)

Run `lune run tests/shared/skills_spec` for the rules. This change adds no UI.

- On an Android phone, use touch to load a character, move and attack. Check that existing play works and no new screen appears.
- On Xbox, repeat with the controller and check that play and focus still work with no new screen.
- Once connected, check on both devices that combat blocks equipment changes and that the tags shown before a merge or evolution match the confirmed skill.
