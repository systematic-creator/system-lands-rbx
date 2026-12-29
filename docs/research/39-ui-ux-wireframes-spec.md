# 39 — UI and UX wireframes specification

> **Decision 62 (owner, 2026-12-28):** Perception (stat ID `PERCEPTION`) is the 12th core stat. Where this document lists 11 stats or derives awareness or Observation checks from WIS, [vision §5](../vision.md#5-decisions--owner-2026-12-28) and the [first-loop spec §3.4](../design/first-loop-spec.md#34-character-stats-proficiencies-and-skills) now govern: the 12 stats are STR, DEX, CON, WIS, INT, END, CHA, VITALITY, AGILITY, REFLEX, WILLPOWER and PERCEPTION, and a person's Perception = K(PERCEPTION) + Observation − 1.

**Target file:** `docs/research/39-ui-ux-wireframes-spec.md`
**Scope:** System Lands (RBX) only.
**Status:** **This entire report is a proposal pending owner sign-off.** Every new name, rule, layout, and number below is a tunable proposal. Owner decisions in [vision §5](../vision.md#5-decisions--owner-2026-12-28) and the Path canon in [01](01-unified-path-system.md) take precedence.

**Boundary.** Camera feel remains in [04](04-roblox-camera-controls-streaming.md) and [06](06-camera-controls-ux.md), top-down planning in [10](10-topdown-pause-planning-ux.md), notifications and quest delivery in [16](16-great-system-ui-titles-quests.md), onboarding in [24](24-onboarding-phone-xbox.md), and accessibility options in doc [43](43-accessibility-and-controls.md). This report builds on the [atlas](31-frontier-continent-region-atlas.md), [lore bible](32-lore-bible-history-timeline.md), [magic](33-runes-rituals-magic-system.md), [combat](34-stats-combat-formulas-balance.md), [items](35-items-crafting-recipe-catalog.md), and [economy](36-economy-and-trade.md), and on the [cultures](37-cultures-clans-houses-naming.md) (37) and [Valewood content](38-valewood-first-loop-quest-content-catalog.md) (38) proposals.

## 1. Reference comparison — verified facts

Sources read on 2026-12-28.

| Reference | Verified fact | Opinion: use in System Lands |
| --- | --- | --- |
| *Genshin Impact* | A Shortcut Wheel opens other areas without opening the main menu and can use four or eight directions ([Shortcut Wheel](https://genshin-impact.fandom.com/wiki/Shortcut_Wheel)) | Offer a small optional shortcut wheel, while keeping every screen reachable through the main menu |
| *Diablo IV* | Inventory, skills, and map are separate interface areas; inventory groups items into category tabs and shows currencies ([Interface](https://www.gamepressure.com/diablo-iv/interface/z0109a5)). Xbox controls include an Action Wheel and a character panel shortcut ([Xbox controls](https://seekingtech.com/xbox-elite-wireless-controller-series-2-settings-for-diablo-iv/)) | Use category filters for carried items and stable shortcuts for common screens |
| *Divinity: Original Sin 2* | On console, holding the right trigger gives quick access to the inventory or character screen; holding another button opens a circular tool for examining objects ([Kotaku](https://kotaku.com/divinity-original-sin-2-isnt-quite-the-same-on-console-1828725785)). Characters have individual journals and previous dialogues can be reread ([Interface](https://www.gamepressure.com/originalsinii/interface/z491a9)) | Keep each character's information separate and let players reread dialogue |
| *Wartales* | Combat is turn-based; each unit gets one movement and one action per turn ([Combat](https://game.wiki/wartales/combat)). Camp allows the warband to rest and manage companions ([Camping](https://game.wiki/wartales/camping)) | Show party condition and orders clearly, but label System Lands orders as real-time or paused plans |
| Roblox | Interactive UI is recommended to use `CoreUISafeInsets`, clear of top-bar controls and cutouts ([On-screen UI containers](https://create.roblox.com/docs/ui/on-screen-containers)). Scale values are percentages of the parent; offset values are pixels ([Position and size](https://create.roblox.com/docs/ui/position-and-size)). Size modifiers constrain minimum and maximum sizes ([Size modifiers](https://create.roblox.com/docs/ui/size-modifiers)) | Size panels relatively, preserve minimum touch sizes, and keep all controls inside safe areas |
| Roblox console guidance | Players sit typically 8–10 feet away. Keep UI in TV-safe areas, reach every interactive element with four directions, select, and back, and adapt button icons to the device ([Console guidelines](https://create.roblox.com/docs/production/publishing/console-guidelines)). A confirms and B cancels general UI selections ([Gamepad input](https://create.roblox.com/docs/input/gamepad)) | Make every action reachable without gestures or a virtual cursor |

## 2. Shared navigation map — proposal

Keep the five System tabs from [16 §2](16-great-system-ui-titles-quests.md#2-status-window-q1--proposal). Phone designs use landscape. Xbox designs use two panels inside the TV-safe area.

~~~text
World: first-person / third-person / top-down
  System --> Status ---> Stats | Growth | Carrying --> Inventory
         --> Paths ----> Active | Dormant | Completed --> Path details
         --> Journal --> Quests | Leads | People | Runes | Families
         --> Map ------> Region overview | Local map | Marker details
         --> Messages -> All | Quests | Party | Growth | World
  Select character ----> Inspect | Talk
  Select creature -----> Compact card --> Full card, if tamed
  Talk ----------------> Dialogue --> Recruitment | Trade --> return to dialogue
  Select storage ------> Transfer
  New world -----------> World setup: Story | Standard | Hardcore | Advanced --> Generate
  Pause menu ----------> World rules (rule settings only)
~~~

- Inventory and equipment open from **Status → Carrying**; a direct Inventory button may also appear on the phone HUD. Do not add a sixth System tab.
- Closing a linked screen returns to the previous screen and restores its selection. Use one navigation stack.
- Opening menus does not itself pause. Provide a separate **Pause to read** control in solo play under doc 27. In a private server with several human players, do not pause for everyone until the owner decides who controls pause.
- Build panels from standard Roblox UI elements, with calm framed surfaces and the earthy palette roles in [08](08-valewood-art-direction.md). Do not use custom asset IDs.
- **World setup (decision 42):** before a world is generated, show Story, Standard and Hardcore presets and an Advanced tab of sliders, in the style of *ARK* and *Conan Exiles*. Mark structural settings (world seed, region count, NPC population scale, starting region) as locked after creation, in words as well as visually. Sliders that affect performance or save size stop at their hard caps and say why. After creation, the pause menu's World rules screen shows only rule settings that can change mid-game, such as XP, gathering, damage, raid frequency, the storyteller, player aging and permadeath. Start with a small set of settings. Use the shared touch-target, text and controller rules above.

## 3. Status menus (Q1) — proposal

### Player status

~~~text
PHONE
[< Back]  Status     Paths   Journal   Map   Messages
[(You) (Tavi) (Marn)]                 [Pause to read]
Lost Wanderer   Displayed title   Race Level   Hunter
Health [====]  Fatigue [==]  Mana [===]  Satiety [===]
[Stats] [Growth] [Carrying]
STR    5       DEX        5       CON     5
WIS    5       INT        5       END     5
Remaining stats appear when scrolling
Pending rewards (1)                         [Info]

XBOX                                      LT / RT: character
^ System tabs: Status   Paths   Journal   Map   Messages
LB [Stats]  Growth  Carrying                                  RB
Lost Wanderer | Displayed title | Race Level | Hunter
Health [====] Fatigue [==] Mana [===] Satiety [===]
+---------------------------+--------------------------+
|  > STR 5   DEX 5   CON 5   | Active Paths             |
|   remaining eight stats | Proficiencies            |
|   Selected stat details   | Titles / Family          |
+---------------------------+--------------------------+
A Details   B Back   Y Carrying
~~~

- Show all **11** stats in canonical order: STR, DEX, CON, WIS, INT, END, CHA, VITALITY, AGILITY, REFLEX, WILLPOWER. Selecting a stat shows base, allocated, Path, and equipment or temporary modifiers.
- Show injuries beside condition, with a label explaining that medicine can heal lasting injuries. Add a Family link within Growth that opens the Journal's family records, preserving the five main tabs.
- On Xbox, bumpers switch Status subviews and Y opens Carrying. On phone, tap the named subview.

### Another NPC

~~~text
PHONE
[< Back] Tomas Orrel — Farmer — Orrel farm
Knowledge: Seen
[Overview] [Paths] [Abilities] [Life and ties] [Join]
Visible occupation: Farmer
Condition: Seems healthy
Paths: Talk with this person to learn more.
[Talk]

XBOX
+--------------------------+-----------------------------+
| > Overview               | Tomas Orrel                 |
|   Paths                  | Farmer — Orrel farm         |
|   Abilities and gear     | Knowledge: Seen             |
|   Life and ties          | Visible equipment           |
|   Join                   | Current public activity     |
+--------------------------+-----------------------------+
| [Talk]                                             |
A Open   B Back   LB/RB Change tab   Y Talk
~~~

Use the five tabs and four knowledge levels in [27 §2](27-npc-lives-status-recruitment.md#2-npc-status-menu-on-phone-and-xbox-q1--proposal): **Seen → Met → Familiar → Trusted or joined**. Label unavailable information **Unknown**, **Not yet shared**, or **Rumored**. Revealing a new detail adds a small **New** label without moving existing rows. Distant records say **Last known**. During combat, show only a compact summary.

### Creature cards

~~~text
PHONE: compact card at the upper edge, centre of screen clear
[Greyroot hound] Predator | Wary | Seems healthy
Observed warning: crouches before circling
[Feed] [Close]

XBOX: compact card on the right edge
Greyroot hound — Predator
Wary | Seems healthy | Food: Not yet observed
B Close

PHONE: tamed creature, opened from the party bar
[< Back] Name — Species — Travelling with party
Health [====]   Condition: Healthy   Hunger: Fed
Bond: Trusting       Current order: Follow
[Follow] [Hold] [Guard] [Retreat] [Carry]
Injuries and carried goods
[Release]

XBOX: tamed creature
+--------------------------+-----------------------------+
| > Follow                 | Name — Species              |
|   Hold                   | Health, hunger, injuries    |
|   Guard                  | Bond and learned commands   |
|   Retreat                | Carried goods and owner     |
|   Release                |                             |
+--------------------------+-----------------------------+
A Select   B Back
~~~

Every creature has a compact card; tamed creatures have the fuller card under decision 24. Show only learned orders from [28](28-creatures-ecosystems-taming.md). Release asks for confirmation. Opening a compact card never steals gameplay input; the Xbox player closes it with B only after deliberately entering the inspection view.

## 4. Path tree and details (Q2) — proposal

~~~text
PHONE
[< Back] Paths                         Rewards (1)
[Active] [Dormant] [Completed]
Class: Hunter — Basic — Tier I — Insight [==]
Shared 1: Path of the Bow — Basic — Tier II
Shared 2: Empty     Shared 3: Empty
Shared 4: Empty
Profession: Locked — requires Profession Path Tier 3

PHONE: Path details
[< Back] Path of the Bow — General — Basic
I done -- II current -- III -- IV -- V
Steps: current / next Tier
Next reward: description      [Info]
[Actions that advance this Path]
[Unequip]

XBOX
LB [Active]  Dormant  Completed                         RB
+-----------------------+---------------------------------+
| > Class: Hunter       | Hunter — Basic Class            |
|   Shared 1: Bow       | I current -- II -- III -- IV -- V|
|   Shared 2: Empty     | Insight to next Tier: value      |
|   Shared 3: Empty     | Insight reserve: value           |
|   Shared 4: Empty     | Rewards for selected Tier        |
|   Profession: Locked  | Pending and banked rewards       |
+-----------------------+---------------------------------+
A Details   B Back   LT/RT Character   X Rewards
~~~

- Show **4** shared slots initially and up to **6** as they unlock. The dedicated Class slot remains separate. The dedicated Profession slot unlocks when the character reaches Tier 3 on, or completes, a Profession Path in a shared slot. Always show the requirement for the locked slot.
- Class Paths display **Insight only**; other Paths display **steps**. Offer available new Paths from a button labeled **Available Paths**, with at most **3** options per choice.
- Draw a simple horizontal sequence, not a dense branching web: **5 Tiers** for Basic, Advanced, and rare Elite Class Paths; **3 Tiers** for standard Elite Paths. Mark completed, current, and future Tiers with words and distinct shapes.
- Unequipping shows the exact unfinished progress that would be lost under [01 §5](01-unified-path-system.md#5-dormant-paths), the **10-minute** swap cooldown, and whether combat prevents the change. The confirmation focuses **Cancel**.
- Show equipped skills, starting with **4** skill slots, as a lower section of Path details or Growth. Pending and banked rewards remain available without interrupting play.

## 5. Party orders (Q3) — proposal

~~~text
PHONE: top-down, unpaused
Running — automatic | Tracked objective       [Pause] [System]
                    world view
[Creature card on edge]
[(You) (Tavi) (Marn) (All)]       [Orders] [Inspect]
[Direct control]                  [Move] [Hold] [Follow]

XBOX: top-down, unpaused
Running — automatic                           [System prompt]
                    world view
                 + ground reticle
[(You) Defend  (Tavi) Following  (Marn) Working]
LB/RB Select member   A Move/interact   X Orders   B Cancel

PHONE: top-down, paused
Paused — plans run after Resume              [Resume] [System]
                 ghost route 1 ---> 2 ---> 3
[(You) (Tavi) (Marn) (All)]       [Add action] [Inspect]
[Undo] [Clear plan] [Queue: 1 Move, 2 Hold]

XBOX: top-down, paused
Paused — plans run after Resume
                    + ground reticle
                 ghost route 1 ---> 2
Selected: Tavi    Queue: 1 Move > 2 Hold
LB/RB Select   A Add waypoint   X Actions   Y Edit   B Undo
Right stick Camera   Triggers Zoom   Pause button Resume

PHONE: first-person and third-person
Self Health [===]  Tracked objective         [Pause] [System]
Small party portraits                       [Notice]
                    reticle
                 [Talk] [Inspect]
[Movement stick]                [Attack] [Defend/Avoid]
[Command view]                  [Skill 1] [Skill 2]
                                [Skill 3] [Skill 4] [Orders]

XBOX: first-person and third-person
Self Health [===]   Tracked objective
Small party portraits
                    reticle
                 A Interact   Y Inspect
Party order strip, only while Orders is open:
Selected companion > Follow / Hold / Guard / Attack target
~~~

- Follow the layouts and controls in [06](06-camera-controls-ux.md) and [10](10-topdown-pause-planning-ux.md). Switching views never pauses by itself (decision 5). The banner always states **Running** or **Paused**.
- While unpaused, a confirmed order executes immediately. Characters without a plan act automatically according to their roles. While paused, orders become ghost previews and begin only after Resume.
- In direct control, phone **Orders** opens a compact strip at the side: choose one companion or all, then choose an order. On Xbox, open the same strip through the order control and mark the time state. Closing the strip returns control to the character.
- Provide visible phone buttons for actions that also use long-press. Tapping the HUD never sends a movement order into the world.
- Keep the centre clear in first person. In third person, avoid covering the controlled character. Switching views preserves positions and existing plans.
- Controller mappings are inherited proposals; final gameplay bindings remain with doc 06. If a button has different meanings in different views, show the current meaning in the footer.

## 6. Inventory and transfers (Q4) — proposal

~~~text
PHONE: inventory
[< Back] (You) (Tavi) (Marn)
You — Load current/capacity — Tallies: 10
[Items] [Equipment] [Find in party]
[All] [Food] [Materials] [Gear]
Wood x4             4.00
Bandage x2          0.40    Reserved: 1
Stone knife         0.50
> Selected: Stone knife                  [Info]
[Equip] [Give] [Drop]

PHONE: transfer
[< Back] Give: You --> Tavi
Selected item: Wood
Quantity: [-] 2 [+]       [All]
Your load after: value     Tavi's load after: value
[Cancel]                              [Confirm transfer]

XBOX: inventory and equipment
You — Inventory                              LT / RT: character
+---------------------------+-----------------------------+
| You — Load current/cap    | > Wood x4                   |
| Tallies: 10               |   Bandage x2 — 1 reserved   |
| Main hand: Stone knife    |   Stone knife               |
| Off hand: Empty           |                             |
| Body: Fiber wrap          | Selected item details       |
| Outer clothing: Empty     | Weight, quality, durability |
+---------------------------+-----------------------------+
A Actions   B Back   X Equipment/Items   Y Give   LT/RT Character

XBOX: character or storage transfer
+---------------------------+-----------------------------+
| FROM: Storage at Asterisk | TO: You                     |
| Load current/capacity     | Load current/capacity       |
| > Wood x4                 | Your items                  |
+---------------------------+-----------------------------+
Quantity [-] 2 [+]   Resulting loads: source / destination
A Select   X Switch side   Y Review transfer   B Cancel
~~~

- Use the four equipment slots from doc 35: **main hand, off hand, body, and outer clothing**. Show a bow or staff as occupying both hands.
- Each character and container has separate goods and tallies. A party-wide search lists the holder beside every result and does not create a shared inventory.
- Transfers require adjacency. If the recipient is too far away, disable confirmation and show **Move closer** with an optional **Walk over** action. Walk over moves the giver to the recipient, following doc 26, and then asks for confirmation; confirmation stays disabled while they are apart. Show reserved items separately; reserved inputs cannot be transferred until released.
- Show the resulting weight before confirming. Include equipped items in the load under doc 35. Show the resulting load state from [26](26-mounts-caravans-travel-logistics.md). Warn if the recipient would be Overloaded; if the recipient would be Too heavy, above **125%** of capacity, disable the transfer and explain why.
- Storage owned by someone else shows **Owned by** and marks unauthorized taking as theft under [13](13-banditry-crime-notoriety.md). Confirming drops asks for confirmation; cancelling changes nothing.
- Selecting items and using buttons never requires dragging.

## 7. Map and raid warnings (Q5) — proposal

~~~text
PHONE
[< Back] Valewood — Region     [Regions] [Filters] [Centre]
+--------------------------------------------------+
|                 fog                              |
|   [Clearing] ---- [Fenrahollow] ---- [Asterisk]   |
|        fog          (rumored area)       ^ You   |
+--------------------------------------------------+
[-] [+]   Selected: Bellroot Cistern — Rumored
Heard from Tavi Orrel. Approximate area.
[Add marker] [Track lead]

XBOX
+--------------------------------------+------------------+
| Regions: Valewood, known neighbours  | Selected marker  |
|                                      | Asterisk         |
|          [You] ---- [Asterisk]       | Explored         |
|               fog                    | Guild Outpost    |
+--------------------------------------+------------------+
Left stick Cursor   Right stick Pan   LT/RT Zoom
A Inspect   B Back   X Add marker   Y Regions/Filters

PHONE AND XBOX: raid warning detail — deferred until colonies exist
! Raid warning — settlement name — time remaining
Estimated journey: value     Current defense: Hold inside
[Show route] [Change defense preset] [Leave to governor]
Defense presets: [Hold inside] [Negotiate] [Evacuate]
~~~

- Offer **Regions**, showing the nine regions of the atlas only to the extent known, and **Local map**. Undiscovered terrain stays blank. Use the discovery states in [17 §4](17-exploration-ruins-dungeons-discoveries.md#4-discovery-and-fog-of-war-states-q3--proposal): undiscovered, rumored, seen from afar, and explored.
- Use distinct marker shapes plus labels for party, settlements, rumored areas, ruins, quest leads, personal markers, and warnings. Rumors show approximate areas.
- The first loop shows no fast-travel action. Selecting a marker centres the map or tracks a lead; it never moves the party.
- A later raid warning appears before the raid under decisions 11 and 26. Its marker persists until resolved, and the warning uses the choices from [30](30-colony-defense-walls-garrisons-sieges.md). Acknowledging the warning does not remove the marker.
- On Xbox, the map has two focus areas: the map and its side panel. Choosing **Inspect** moves focus to the side panel; B returns to the map.

## 8. Dialogue, recruitment, and trading (Q6) — proposal

~~~text
PHONE: dialogue
                 speaker remains visible
+--------------------------------------------------+
| Tavi Orrel                           [History]   |
| I dropped my notebook near the stream.           |
| [1. I'll look for it.]                           |
| [2. What was in it?]                             |
| [3. Goodbye.]                       [Inspect]    |
+--------------------------------------------------+

XBOX: dialogue
                 speaker remains visible
+--------------------------------------------------+
| Tavi Orrel                                       |
| I dropped my notebook near the stream.           |
| > I'll look for it.                              |
|   What was in it?                                |
|   Goodbye.                                       |
+--------------------------------------------------+
A Choose   B Leave   X Inspect   Y History

PHONE AND XBOX: recruitment
Phone: portrait and name above details; Xbox: details left panel,
price and party space right panel.
Tavi Orrel — Permanent companion
Personality and visible trait      Other traits: Unknown
Condition: Returned notebook       Cost: None
Food needs: stated                 Party space: available
[Decline]                 [Review invitation]
After review: [Cancel] [Swap member] [Invite]

PHONE: trade
[< Back] Trader name       [Buy] [Sell]
Buyer/carrier: (You)       Your tallies | Their tallies
Trader's goods: Bandage — price       Your goods: Wood
Selected: Bandage   [-] 1 [+]
Total: value   Carrier load after: value
[Cancel]                              [Confirm trade]

XBOX: trade
+---------------------------+-----------------------------+
| Trader's goods            | Your goods                  |
| > Bandage — price         | Wood x4                     |
| Trader's tallies          | Your tallies                |
+---------------------------+-----------------------------+
Selected transaction | Carrier | Total | Resulting load
A Select/Review   B Cancel   X Switch Buy/Sell   Y Change carrier
~~~

- Show at most **3** dialogue choices at a time, with additional topics placed on another page if needed. Label unavailable choices with a reason or hide them consistently.
- Mark Gareth Ashwood **Temporary teammate** throughout the tutorial. His Join options show that permanent recruitment requires Home Again.
- If the party is full, recruitment offers swap, wait, or decline under [15](15-companions-recruitment-relationships.md). Never recruit automatically.
- Trade follows doc 36: show the total, the character carrying the goods, and the resulting load. If the quote changes, require a new confirmation. A trade either transfers all agreed goods and money or changes nothing.
- Barter uses the same panels with the offered and requested goods listed before confirmation.

## 9. Shared consistency rules (Q7) — proposal

| Topic | Phone | Xbox |
| --- | --- | --- |
| Header | **Back** at upper left, title beside it, character selector below if relevant | Same header; B returns one level |
| Navigation | Tap tabs; show tab names and allow scrolling of the tab strip with visible controls | Bumpers change the innermost tab set. If the screen has no inner tabs, bumpers change the main System tabs |
| Switching main tabs | Tap one of the five System tabs | Move focus upward to the main System tab bar; left/right selects a main tab. B or down returns to content |
| Characters | Tap a portrait | LT and RT switch party characters in Status, Paths, and Inventory |
| Primary action | Lower right of the panel | A opens or confirms; footer shows the action |
| Cancel | Lower left, separated from the primary action | B cancels or goes back |
| Details | Separate **Info** button beside the selected item | Focused item details appear in the right panel |
| Scrolling | Vertical scrolling; every scrollable area also has a selectable end control | Focus movement scrolls the selected item into view |

- **Focus order:** start on the first relevant content row or the previously selected row. Move top to bottom and left to right. Keep focus inside an open confirmation until it closes. Restore the previous row afterward.
- **Tab consistency:** doc 16 and doc 01 both assign bumpers to tabs. Inner tabs take priority so that Paths retains the behavior in [01 §10](01-unified-path-system.md#10-phone-and-xbox-ui-rules). The separate way to reach the main tab bar avoids changing both levels with one press. Outside menus, in command view, bumpers select party members (docs 06 and 10). Controller prompts always show what the bumpers currently do.
- **Sizes:** use at least **48dp** for phone touch targets, as in doc 06, with at least **8dp** between adjacent buttons. Keep destructive actions separated from frequently used actions.
- **Scaling:** use relative panel sizes with minimum and maximum constraints. If text does not fit, wrap it or scroll; do not shrink it below the chosen text size. Keep interactive elements inside safe areas.
- **Text:** propose body text of **16** logical pixels on phone and a larger equivalent on Xbox, adjusted in testing. Write short labels and full sentences for consequences. Never communicate state by color alone.
- **Input changes:** when the player switches between touch and controller, change prompts immediately and preserve the selected item.
- **Confirmations:** dropping valuable items, unequipping a Path, abandoning a quest, releasing a creature, and completing a costly trade require confirmation. Focus **Cancel** first.
- **Unavailable actions:** keep the control visible when useful, mark it unavailable in words, and give the reason.
- Show a persistent time-state label whenever a menu is open during pause.

### First-loop cut list
The first loop includes all player, NPC, creature, Path, party, inventory, map, dialogue, recruitment, and trade screens described above. Defer colony raid controls until colonies exist, business and settlement management, paid carriage controls, and an optional custom shortcut wheel. Mounted-combat controls are included from the start (decision 16) and are built in a separate mounted phase after on-foot party combat is solid; they need not block the first playable.

## 10. Open questions for the owner
1. Should Inventory remain under Status → Carrying, or become a separate System tab?
2. Should opening a full menu automatically pause solo play, or retain the separate Pause to read control?
3. Is the proposed separation between inner tabs and main System tabs comfortable on Xbox?
4. Should a compact shortcut wheel be included in the first loop?
