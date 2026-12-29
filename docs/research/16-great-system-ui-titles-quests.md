# 16 — The Great System: status windows, notifications, titles, and quest delivery

> **Decision 62 (owner, 2026-12-28):** Perception (stat ID `PERCEPTION`) is the 12th core stat. Where this document lists 11 stats or derives awareness or Observation checks from WIS, [vision §5](../vision.md#5-decisions--owner-2026-12-28) and the [first-loop spec §3.4](../design/first-loop-spec.md#34-character-stats-proficiencies-and-skills) now govern: the 12 stats are STR, DEX, CON, WIS, INT, END, CHA, VITALITY, AGILITY, REFLEX, WILLPOWER and PERCEPTION, and a person's Perception = K(PERCEPTION) + Observation − 1.

**Target file:** `docs/research/16-great-system-ui-titles-quests.md`
**Scope:** System Lands (RBX) only.
**Status:** Research and proposals. Not canon; requires lead review and owner approval.

This report covers how the Great System presents information. It does not change progression in [01 — Unified Path System](01-unified-path-system.md) or pacing in [07 — Progression pacing and economy](07-progression-pacing-economy.md). Camera and party commands remain as in [06 — Camera and controls UX](06-camera-controls-ux.md).

**Verified facts** carry source links and were read on 2026-12-28. Everything proposed for System Lands is a **proposal**, including all numeric values. Reference works are inspiration only.

## 1. Reference comparison — verified facts

| Reference | What it does | Lesson for System Lands (opinion) |
| --- | --- | --- |
| *Solo Leveling* | The System appears anywhere as a blue holographic screen, visible only to its user. It reports attributes, abilities, and items, and can warn of danger. It issues daily, main, and urgent quests, often with time limits and severe penalties. | Borrow the sense of a brief in-world message that appears on its own. Do not copy its appearance, wording, daily penalties, or level structure. |
| LitRPG genre | Characters recognize and use game rules such as attributes, classes, quests, and skills. Numerical character sheets and updates are common. | Treat most System information as something the character knows in-world, and keep player-only conveniences visually distinct. |
| *The Elder Scrolls V: Skyrim* | The journal lists quests on the left and the selected objective on the right. Activating a quest adds targets to the compass and map. Small objectives sit under Miscellaneous. Radiant quests combine locations, enemy types, and rewards. | Separate authored stories from short repeatable tasks, and keep the journal readable. |
| *Wartales* | Contract providers show available contracts with objectives, difficulty, and rewards. Accepted contracts can be cancelled. Quest types include regional stories, side quests, personal requests from mercenaries, and contracts. | Give limited, varied offers and let the player cancel without blocking the story. |

Sources: [CBR on Solo Leveling's System](https://www.cbr.com/solo-leveling-system-explained/), [Solo Leveling Wiki: System](https://solo-leveling.fandom.com/wiki/System), [Solo Leveling Wiki: Quests](https://solo-leveling.fandom.com/wiki/Quests), [Wikipedia: LitRPG](https://en.wikipedia.org/wiki/LitRPG), [Skyrim Wiki: Quest Journal](https://skyrim.fandom.com/wiki/Quest_Journal), [UESP: Radiant quests](https://en.uesp.net/wiki/Skyrim:Radiant_Quests), [Wartales Wiki: Contracts](https://wartales.fandom.com/wiki/Contracts), [Wartales Wiki: Quests](https://game.wiki/wartales/quests).

Additional verified details:
- Solo Leveling's System was deliberately designed as a video game interface so its user could understand it. [Solo Leveling Wiki: System](https://solo-leveling.fandom.com/wiki/System)
- Skyrim bounty letters can be obtained from innkeepers or stewards. A bounty may send the player to a location already marked Cleared and immediately respawn its monsters. [UESP: Bounty quests](https://en.uesp.net/wiki/Skyrim:Bounty_Quests) Critics and players often describe Skyrim's radiant quests as repetitive. [TheGamer](https://www.thegamer.com/elder-scrolls-skyrim-best-radiant-quests/)
- Wartales contract lists show a limited number of offers, with a base limit of 3 simultaneously accepted contracts per board. [Contracts](https://wartales.fandom.com/wiki/Contracts), [Exploration](https://wartales.fandom.com/wiki/Exploration) Wartales also displays the warband's Suspicion on the world map interface. [Crime and Suspicion](https://wartales.fandom.com/wiki/Crime_and_Suspicion)
- One LitRPG writing guide advises keeping the System's voice consistent and avoiding a notice for every small action. [WriteIDE](https://writeide.com/blog/ways-to-show-a-litrpg-status-screen), [IlorisNovel](https://www.ilorisnovel.com/articles/how-to-write-a-litrpg-status-screen)

## 2. Status window (Q1) — proposal

Open one **System** menu with five tabs: **Status**, **Paths**, **Journal**, **Map**, and **Messages**. Titles are reached from Status. The **Paths** tab opens the existing Paths screen unchanged, including its Active, Dormant, and Completed tabs ([01 §10](01-unified-path-system.md#10-phone-and-xbox-ui-rules)).

The Status tab, from top to bottom:
1. **Character selector:** a row of party portraits. The controlled character is selected first.
2. **Identity:** character name, displayed title if any, Race Level, and active Class Path. Do not show a generic character level.
3. **Condition:** labeled bars with current and maximum values for **Health**, **Fatigue**, **Mana**, and hunger satiety. Keep Mana in the same position for every character so switching between party members does not move other information.
4. **Three subviews:** **Stats**, **Growth**, and **Carrying**. Show one at a time on a phone; on a wide screen, show Stats and Growth together.
   - **Stats:** all 11 stats in canonical order: STR, DEX, CON, WIS, INT, END, CHA, VITALITY, AGILITY, REFLEX, WILLPOWER. Show the full name alongside each abbreviation when space allows, and always on selection. Never merge DEX, AGILITY, and REFLEX. Selecting a stat shows its base, allocated, Path, and equipment or temporary modifiers.
   - **Growth:** active Paths as a short summary linking to the Paths screen, then proficiencies grouped into weapon and utility/production, with presentation ranks Novice, Apprentice, Journeyman, Expert.
   - **Carrying:** that character's individual inventory and load. An aggregate party view may exist, labeled by holder.
5. **Footer:** unspent stat points and pending rewards, only when present.

Companion status shows what the player can reasonably know. Settings, control hints, and accessibility options are player-only menus and use a plain style. Great System windows use a distinct but original frame made from simple UI elements, and a calm, concise voice, for example: "Observation recorded. New location: Reedwatch Steps."

## 3. Notifications (Q2) — proposal

| Priority | Examples | Presentation | Direct control and combat | Paused top-down planning |
| --- | --- | --- | --- | --- |
| **1 Critical** | Downed companion, starving, imminent danger, quest about to fail because of an active timer | Persistent banner or portrait alert until resolved or acknowledged | Show at the edge immediately; never take control away or open a modal | Show immediately and highlight the affected character |
| **2 Important** | New System quest, quest completed or failed, Path offered, Path Tier completed, companion wants to leave | Medium notice, queued | Queue reward and choice pop-ups until out of combat or in command view, as required by 01 §10 | Show as non-blocking notices; choices can wait until the player opens them |
| **3 Normal** | New discovery, quest step updated, new rumor | Short side notice, about 4 seconds | Show briefly at the edge | Show in a side list |
| **4 Minor** | Items gathered, single proficiency practice, routine Path steps | Log only, or a small counter beside the action | No pop-up | Summarize in the log |

Rules:
- Show **one** important or normal notice at a time, in priority order, then by arrival. Critical alerts can coexist as small indicators.
- Group repeated messages from one action: "Gathered: Wood ×4, Fiber ×2." Group Path progress into one summary after combat or at rest.
- If a newer message replaces an older one about the same quest, keep only the newest visible notice.
- Every message goes into **Messages**, with filters for All, Quests, Party, Growth, and World. Keep the latest 200 entries; retain unresolved critical items regardless of that limit.
- Use different shapes and labels as well as color. Offer reduced motion and separate sound volume.
- Opening the System menu does not create a separate pause rule; menu behavior follows the existing pause design. Tactical pause continues to freeze the world.
- In a private server, messages belong to the relevant player. Never let one player's notice pause another player unless the owner has decided who controls pause, which is still open ([vision §8](../vision.md#8-open-questions)).

## 4. Titles and achievements (Q3) — proposal

- **Achievements** are permanent records of a completed deed. Each unlocks once and records the date in simulation time.
- **Titles** are Great System recognitions that a character can display, distinct from ordinary recognition-only achievements. Allow one displayed title per character, or none.
- From the first loop, **every title grants a small situational bonus** (decision 6 in [vision §5](../vision.md#5-decisions--owner-2026-12-28)), for example against one creature type. Titles also show a line under the name, some NPC greetings, and a journal entry.
- Title bonuses count toward existing perk caps ([33 §8](33-runes-rituals-magic-system.md), [34 §3](34-stats-combat-formulas-balance.md)). They grant no Insight or Path steps and cannot bypass Path limits. Ordinary achievements give recognition only.
- Do not add a generic level or an achievement score that gates content.
- Reward different play styles with separate categories: exploration, craft and trade, cooperation, solo travel, and, later, crime.
- Examples: **Road Finder** (discover a set of Valewood locations), **Mender of Asterisk** (deliver materials for the Guild Outpost), **Walked Alone** (complete an authored outing solo), and, later, **Shadow on the East Road** (complete a known criminal deed).
- A criminal title is recorded privately when the deed occurs, but NPCs use it only after word of the crime spreads to them. Displaying a criminal title publicly is the player's choice and should show a warning.
- Achievements for crimes must not reveal an unreported crime to NPCs.
- All titles are earned in play. No Robux titles or purchases.

## 5. Quest delivery (Q4, Q5) — proposal

**Recommended mix: hybrid.** Use authored quests for the opening, Gareth Ashwood's **Home Again**, other companion stories, and major Lost Concord discoveries. Add authored templates filled with real world data from real world events (decision 8) for shorter local tasks: one template in the first loop and more afterward. Do not generate fully random storylines.

A procedural template must define:
- **Need:** a real shortage, missing person, blocked path, or threat recorded in the world. If no valid need exists, offer nothing.
- **Bindings:** stable string IDs for the giver, target people, location, and materials.
- **Reward source:** a physical reward held by the giver or settlement, reserved when the player accepts. Practice still comes only from successful actions under Path rules.
- **Approaches:** at least two where practical, such as gather or buy, fight or avoid, return or replace.
- **Repetition limits:** exclude templates and locations used in the last 3 procedural quests, and do not offer two quests about the same need. Change the text and participants according to the actual situation.
- **World changes:** recheck bindings when the quest is offered, accepted, and updated. If an item was already recovered, count that progress. If a giver dies or leaves, redirect to another named person or close the quest fairly and release reserved rewards.
- **Exclusivity:** two quests cannot promise the same unique item or reward.

| Source | How the player receives it |
| --- | --- |
| Great System | A short offer appears at a meaningful moment, such as reaching a new place. Accepting is optional unless it is the opening tutorial step. |
| NPC | Dialogue ends with **Accept**, **Ask later**, or **Decline**. Show objective, known risk, and reward first. |
| Guild or settlement notice | Read a physical notice board; only notices whose information has reached that settlement appear. |
| Rumor | A traveller or resident mentions it. Save it under **Leads**, with the source and an approximate area. |
| Spreading information | A quest becomes available only when news reaches the giver. If the underlying situation is already resolved, the notice changes or disappears. |

Lifecycle: **Lead → Offered → Active → Completed**, or **Declined**, **Abandoned**, or **Failed**.
- Nothing is accepted automatically except recording a lead. Declining has no penalty.
- The player can track **one** main quest on screen and pin up to **two** others in the journal. Untracked quests remain active.
- Abandoning asks for confirmation, states consequences, and releases reserved rewards. Items already carried remain where they are.
- Failure happens only for a stated deadline or an irreparable world change. Most quests have no timer. Any timer uses simulation time and stops during tactical pause.
- If the player completes an objective before accepting, allow the NPC to recognize it and offer a fitting response.
- Gareth's personal quest cannot be replaced by a procedural quest and cannot be skipped; he becomes permanent only after it is fulfilled.

### Example A — authored hybrid: "Shelves for the Outpost"
- **Giver:** a builder at Asterisk. **Need:** the builder's stored materials are short.
- **Offer:** the builder asks for 4 wood and 2 fiber, handed over physically by any party member.
- **Tracking:** the journal shows how many each member carries and where the nearest known fiber and wood are.
- **Alternatives:** gather the materials or trade for them.
- **World change:** if another worker already delivered the needed materials, the builder thanks the player and closes the offer, or changes to a second recorded shortage if one exists.
- **Reward:** the builder hands over a physical tool from their own storage, shown when the quest is offered.

### Example B — procedural later: "The Missing Cart"
This is the one generated template built in the first loop.
- **Trigger:** a real caravan loses cargo during travel, and news reaches a settlement.
- **Notice:** the settlement board names the driver, the road where the cart was last seen, and the known cargo.
- **Objective:** find the cart using the reported area and return surviving cargo to its owner.
- **Branches:** recover cargo from the ground, bargain with whoever took it, or fight.
- **Resolution:** returned items move into the owner's inventory. If some cargo was destroyed, partial return completes a reduced version. If another character already returned everything, the journal records that the cart was recovered.
- **Reward:** reserved goods or currency from the caravan owner's own funds.

## 6. Layout and navigation (Q6) — proposal

**Phone touch**
- Put a single **System** button in a top corner, with a small unread badge. Use at least the touch-target sizes recommended in 06. Build the interface from standard Roblox UI elements without custom asset IDs.
- **First-person and third-person:** keep the centre clear. Put the tracked objective on the upper left or below the top edge, and notices on the opposite upper side, away from the movement stick and action buttons.
- **Top-down:** show the tracked objective as a collapsible line; put notices along one side so the party and planned routes remain visible. Tapping a notice never issues a movement order.
- In the full menu, use a single column. Tap a tab, tap a row to open details, and use a visible back button. Place Accept and Decline at the bottom of an offer, separated to prevent mis-taps.

**Xbox controller**
- Open the System menu with a dedicated button that does not conflict with the command toggle in 06. Show the current prompt on screen.
- D-pad or left stick moves focus; **A** confirms; **B** goes back; bumpers switch tabs, consistent with 01 §10. Use triggers to switch characters inside Status. In menus, bumpers change the innermost tab set first, following [39 §9](39-ui-ux-wireframes-spec.md).
- Restore focus to the same row when returning from details.
- **First-person and third-person:** keep notices within the safe area for televisions, at the upper edges.
- **Top-down:** the same notices appear without moving controller focus away from the tactical view. A prompt can open Messages if the player chooses.
- Abandoning a quest or choosing a costly option requires a confirmation, with Cancel focused first.

## 7. First-loop cut list — proposal

| First loop | Deferred |
| --- | --- |
| Status window with all 11 stats, condition, Paths summary, and proficiencies | Broader sets of titles for later regions and play styles |
| Four notification priorities, grouping, and Messages log | Procedural quests beyond the one simple template built first, The Missing Cart ([38 §4](38-valewood-first-loop-quest-content-catalog.md)) |
| Opening authored quests, Gareth's personal quest, and a few NPC offers | Guild notice boards across regions |
| Leads from one or two rumors | Criminal titles, until crime is added |
| A small set of titles with small situational bonuses, plus recognition-only achievements | Multiple tracked objectives and custom journal notes |
| Phone and Xbox navigation | Private-server message sharing |

## Sources

- [CBR: The "System" In Solo Leveling, Explained](https://www.cbr.com/solo-leveling-system-explained/)
- [Solo Leveling Wiki: System](https://solo-leveling.fandom.com/wiki/System)
- [Solo Leveling Wiki: Quests](https://solo-leveling.fandom.com/wiki/Quests)
- [Wikipedia: LitRPG](https://en.wikipedia.org/wiki/LitRPG)
- [WriteIDE: LitRPG Status Screen](https://writeide.com/blog/ways-to-show-a-litrpg-status-screen)
- [IlorisNovel: How to Write a LitRPG Status Screen](https://www.ilorisnovel.com/articles/how-to-write-a-litrpg-status-screen)
- [Skyrim Wiki: Quest Journal](https://skyrim.fandom.com/wiki/Quest_Journal)
- [UESP: Skyrim Radiant Quests](https://en.uesp.net/wiki/Skyrim:Radiant_Quests)
- [UESP: Skyrim Bounty Quests](https://en.uesp.net/wiki/Skyrim:Bounty_Quests)
- [TheGamer: The Best Radiant Quests in Skyrim](https://www.thegamer.com/elder-scrolls-skyrim-best-radiant-quests/)
- [Wartales Wiki: Contracts](https://wartales.fandom.com/wiki/Contracts)
- [Wartales Wiki: Quests](https://game.wiki/wartales/quests)
- [Wartales Wiki: Exploration](https://wartales.fandom.com/wiki/Exploration)
- [Wartales Wiki: Crime and Suspicion](https://wartales.fandom.com/wiki/Crime_and_Suspicion)
