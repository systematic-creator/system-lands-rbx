# 43 — Accessibility and controls

**Target file:** `docs/research/43-accessibility-and-controls.md`
**Scope:** System Lands (RBX) only.
**Status:** **This entire report is a proposal pending owner sign-off.** Every new name, rule, and number below is a tunable proposal. Owner decisions in [vision §5](../vision.md#5-decisions--owner-2026-12-28) take precedence.

**Boundary.** Core controls remain in [04](04-roblox-camera-controls-streaming.md) and [06](06-camera-controls-ux.md), onboarding in [24](24-onboarding-phone-xbox.md), and screen layout in doc [39](39-ui-ux-wireframes-spec.md). This report extends the accessibility settings already proposed in [24 §5](24-onboarding-phone-xbox.md#5-accessibility-and-helper-settings-q5--proposal) and the audio settings in doc [40](40-audio-music-direction.md).

## 1. Reference comparison — verified facts

Sources read on 2026-12-28.

| Reference | Verified fact | Opinion: use in System Lands |
| --- | --- | --- |
| Xbox Accessibility Guidelines | Players should be able to enlarge text up to **200%** of the minimum font size. Console text should be at least **26 px at 1080p** ([XAG 101](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/101)). Standard important text needs at least **4.5:1** contrast ([XAG 102](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/102)) | Offer four text sizes and scrolling layouts that preserve every action |
| Xbox input, color, and motion guidance | Xbox recommends alternatives to holding buttons, additional cues beyond color for important information, and ways to disable camera shake and motion blur ([XAG 107](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107), [XAG 103](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/103), [XAG 117](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/117)) | Combine remapping, toggle options, redundant visual cues, and separate motion controls |
| Game Accessibility Guidelines | Basic guidance includes large touch controls, remapping, readable text, and ensuring essential information is not conveyed only by sound ([Basic](https://gameaccessibilityguidelines.com/basic/)). Intermediate guidance adds that gestures should not be required and supports separate volume controls ([Intermediate](https://gameaccessibilityguidelines.com/intermediate/)) | Provide a button alternative for every gesture |
| *The Last of Us Part II* | Offers vision, hearing, and motor presets; control remapping; hold-to-toggle options; text-to-speech; high-contrast display; and audio cues ([PlayStation Blog](https://blog.playstation.com/2020/06/09/the-last-of-us-part-ii-accessibility-features-detailed/)) | Offer optional presets while allowing each setting to change independently |
| Roblox | Roblox exposes player preferences for text size and reduced motion through `GuiService.PreferredTextSize` and `GuiService.ReducedMotionEnabled`. Text with `TextScaled` enabled does not follow the text-size preference ([Accessibility](https://create.roblox.com/docs/production/publishing/accessibility)) | Use platform preferences as initial values and avoid shrinking text automatically |

## 2. Control remapping (Q1) — proposal

Keep separate profiles for **touch** and **controller**. Within each profile, group actions by context: **first and third person**, **top-down**, **paused planning**, and **menus**, with mounted actions included in the mounted-combat phase. Mounted combat is included from the start and built after on-foot party combat under decision 16.

### Controller
- Select an action, choose **Change**, and press the desired button. Show the old and new assignments before applying.
- If the button is already used in the same context, offer **Swap**, **Cancel**, or choose another button. Allow the same button to perform different actions in different contexts only when the context is clear.
- Offer default, left-handed, and one custom profile. Also allow swapping the movement and camera sticks.
- Actions that currently require two buttons, such as both bumpers to select the whole party, also receive a single-button option and a selectable command in the order strip.
- Keep controller menu navigation usable even after gameplay remapping. A confirms and B goes back in menus by default, as in doc 39.
- Do not reassign buttons controlled by Roblox or the Xbox system.

### Touch
- Offer **Standard** and **Mirrored** layouts; mirroring swaps the movement and action sides.
- In **Edit touch layout**, drag a control to another position inside the safe area. Include directional **Move** buttons as an alternative to dragging.
- Allow control sizes of **100%, 125%, and 150%**, never below the **48dp** minimum from doc 06, and opacity from **50% to 100%**.
- Prevent overlapping controls and placement over Roblox's top-bar controls. Show a warning and keep the last valid position if a move is invalid.
- Every long-press, pinch, or swipe has a visible button alternative. For example, **Actions** opens the selected object's menu, and map zoom has **+** and **−** buttons.

### Hold and toggle
- Provide individual **Hold / Toggle** choices for sprint, guard, crouch, and aiming where those actions exist.
- Offer **Press and confirm** instead of holding to gather, craft, or complete other sustained interactions. Destructive actions still require confirmation.
- No required action needs repeated rapid tapping.
- Toggling ends when the player toggles again, changes the controlled character, or the action becomes impossible. Releasing or cancelling must not issue a second command unintentionally.

### Restore defaults
Offer **Restore this section**, **Restore touch controls**, **Restore controller controls**, and **Restore all settings**. Each asks for confirmation with **Cancel** focused first. Restoring controls changes neither world saves nor other settings unless the player chooses to restore everything. Prompt icons update immediately when mappings change.

## 3. Text size and contrast (Q2) — proposal

| Option | Proposed values | Default |
| --- | --- | --- |
| Text size | Follow Roblox, **100%, 125%, 150%, 200%** | Follow Roblox |
| Font | Plain built-in sans-serif font; no decorative font for essential text | Built-in sans-serif |
| Contrast | Standard; High contrast with opaque dark panels, white text, and strong borders | Standard |
| HUD background | **60%, 80%, 100%** opacity | **80%** |
| Caption size | Same as text size, or one step larger | Same as text size |

- Use at least **16** logical pixels for default phone body text, consistent with doc 39, and at least **26 px at 1080p** on Xbox. Scale Xbox text with display resolution and verify readability on a television.
- If the player chooses an explicit size, do not multiply it again by the Roblox preference without explaining the result. When **Follow Roblox** is selected, use the platform value directly.
- At large sizes, wrap text, switch multi-column panels to a scrolling single column on phones, and keep action buttons reachable. Never truncate essential instructions.
- Maintain at least **4.5:1** contrast for normal text and **3:1** for large text. Check text over both bright and dark parts of the world.
- Use sentence case. Avoid long passages in all capitals or italics. Give focused controller elements a thick double outline as well as a color change.

## 4. Colorblind options and other cues (Q3) — proposal

Offer **Off**, **Red-green** with subtype choices for protanopia and deuteranopia, and **Blue-yellow** for tritanopia, alongside a preview containing party, enemy, danger, item, and map markers. Prefer changing marker palettes over applying a full-screen filter. Test each palette on both devices. The following cues remain active in every mode.

| Information | Non-color cue |
| --- | --- |
| Party and selected character | Ring around the character, portrait number, and a double ring for selection |
| Factions | Distinct banner emblem and faction name: Survey Guild star, Hearth Council hearth symbol, Barkcutters split-axe mark, and separate emblems for other factions |
| Danger and attacks | Directional arrows, hatched danger areas, and different outlines for line, circle, and cone attacks; sound and optional haptics |
| Items | Distinct silhouettes for materials, food, tools, and weapons; ownership label before taking an owned item |
| Map | Different marker shapes and labels: circle for settlement, triangle for ruin, diamond for quest, square for personal marker, exclamation mark for warning |
| Health, injuries, and conditions | Labeled bars, icons, and words |
| Planned and active routes | Dashed route while planned, solid route after resume, numbered waypoints |

## 5. Motion settings (Q4) — proposal

| Setting | Proposed options | Default |
| --- | --- | --- |
| Camera shake | **0%, 25%, 50%, 100%** | **50%** |
| Head bob and weapon sway | On or off | Off |
| Motion blur | Do not add intentional motion blur; disable it if introduced | Off |
| Flashing and lightning | Reduced effects; never use rapid repeated flashes | Reduced |
| Dynamic field-of-view changes | On or off | Off |
| Field of view | Separate first-person and third-person offsets, proposed **−10 to +10 degrees** in steps of **5**, within tested camera limits | **0** |
| View transition | Short smooth transition or immediate cut | Short smooth transition |
| Camera sensitivity | Separate horizontal and vertical sliders; separate touch and controller values | Middle |
| Invert camera | Horizontal and vertical, separately | Off |
| Camera assistance | Optional gentle recentering behind the character in third person | Off |
| UI animation | Full or reduced | Follow Roblox |

- A single **Reduce motion** control sets camera shake to **0**, disables bob and dynamic field-of-view changes, uses immediate view cuts, and reduces UI animation. The player can still adjust individual settings afterward.
- Anomalies such as the Repeating Glade retain a steady visible boundary when reduced motion is enabled.
- Nothing about these settings changes camera position automatically to teach a lesson, and switching views never pauses by itself.

## 6. Difficulty and assists (Q5) — proposal

| Assist | Proposed options | Default |
| --- | --- | --- |
| Auto-pause when combat starts | On or off | Off, except optional auto-pause during the opening's first fights |
| Auto-pause when a companion is downed | On or off | Off |
| Auto-pause when a new enemy is detected | On or off | Off |
| Timing assistance | Standard, **1.5×**, or **2×** duration for optional timed interactions | Standard |
| Targeting and interaction | Manual or assisted selection of the nearest valid target, with buttons to cycle targets | Assisted |
| Captions | Off, Important, All meaningful sounds | Important |
| Dialogue text | Show all dialogue as text; manual advance by default | On |
| Narration | Optional reading of focused menus, dialogue, and important notices, if supported by the platform | Off |
| Haptics | Off or adjustable separately for phone and controller | Off |
| Notifications | Standard or fewer nonessential notices | Standard |
| Hunger | Keep the independent option proposed in doc 18, subject to owner approval | Use existing world rules |

- Decision 17 allows optional auto-pause in the first fights. Auto-pause is separate from changing camera views. Doc 10 also proposes default auto-pause for certain events during combat; unify these into the settings above.
- Auto-pause applies in solo play. In a private server with several human players, do not let one player's setting pause everyone until the owner decides who controls pause.
- Extending timing may lengthen the existing warning before an enemy attack, if the owner approves combat timing assistance. Keep warning shapes and damage unchanged. Do not require quick reactions for dialogue.
- Assists do not reduce rewards, change Path rules, or alter Gareth Ashwood's recruitment requirement. Keep storyteller setting—Calm, Standard, or Eventful—separate from accessibility settings.
- Captions follow doc 40, with speaker names and direction where relevant.

## 7. Settings storage and first launch (Q6) — proposal

### Storage
- Store preferences separately from the three world save slots, in a player-specific record such as `Prefs_<UserId>` within an existing player data store. Include a settings schema version.
- Load preferences when the player joins and apply them to every world. Switching worlds, deleting a world, or restoring a world backup does not change preferences.
- Save after the player leaves a settings section, coalescing rapid changes. Apply changes immediately on the device.
- If preferences fail to load, use safe defaults for that session and show a notice. Do not overwrite the unreadable stored record unless the player explicitly saves new settings.
- Tutorial progress remains saved with each world under doc 24. If a different visitor joins a private server, use that visitor's own preferences.
- Hunger and other options that change world rules remain world settings.

### First launch and access
On first launch, show a short **Comfort and accessibility** screen before character creation. Offer **Continue with current settings**, **Larger text**, **Reduce motion**, **Motor assists**, and **Open all settings**. The player can use several options together. Make this screen itself readable and controllable by touch and controller.

Later, put **Settings → Accessibility** on the main menu, world-selection screen, and in-world pause menu, always in the same position. Opening settings during solo play offers to pause; closing them restores the previous pause state.

### Settings layout

~~~text
PHONE
[< Back] Accessibility                       [Preview]
[Controls] [Text and color] [Motion] [Audio and captions] [Assists]
Text size                         [Follow Roblox >]
Contrast                          [Standard >]
Caption size                      [Same as text >]
Colorblind palette                [Off >]
-----------------------------------------------
Preview: party ring, danger area, caption
[Restore this section]                  [Done]

XBOX
LB   Controls   Text and color   Motion   Audio and captions   Assists   RB
+--------------------------------+----------------------------------+
| > Text size       Follow Roblox | Preview                          |
|   Contrast        Standard      | Sample dialogue and caption      |
|   Caption size    Same as text  | Party and danger markers         |
|   Colorblind      Off           |                                  |
+--------------------------------+----------------------------------+
A Change   B Back   X Restore this section   Y Done
~~~

### First-loop scope
Include the settings above in the first loop, except custom controller profiles and optional narration, which can follow later. If custom profiles are deferred, still allow saving one remapped controller layout per player. Add mounted control actions when mounted combat is built.

### Open questions for the owner
1. Should captions be enabled by default, as proposed in doc 40?
2. Should auto-pause at the start of combat remain enabled after the opening, unless the player turns it off?
3. Should timing assistance extend enemy attack warnings, and should hunger be independently switchable?
4. Should narration be included in the first loop or added later?
5. Should preferences sync across all devices used by the same player, as proposed here?
