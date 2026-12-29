# 24 — Onboarding complex systems on phone and Xbox

**Target file:** `docs/research/24-onboarding-phone-xbox.md`
**Scope:** System Lands (RBX) only.
**Status:** Research and proposals. Not canon; requires lead review and owner approval.

This report covers when and how to teach each system. Controls, planning screens, notifications, and progression pacing remain in [06](06-camera-controls-ux.md), [10](10-topdown-pause-planning-ux.md), [16](16-great-system-ui-titles-quests.md), and [07](07-progression-pacing-economy.md).

**Verified facts** carry source links and were read on 2026-12-28. Everything proposed for System Lands is a **proposal**, including timings. Reference games are inspiration only.

## 1. Reference comparison — verified facts

| Game | Observed design | Lesson for System Lands (opinion) |
| --- | --- | --- |
| *Wartales* | Players choose a starting origin that sets the initial group and resources. Camping supports resting, cooking, crafting, and storage; the Compendium records progression collected through play. | Start simply and introduce camp and other systems when the player first needs them. |
| *RimWorld* | A guided tutorial teaches the interface, setting up a starter base, and defending against a first raid. The Learning Helper shows lessons when relevant, marks them learned after the player acts, and remains searchable. | Combine a short guided opening with contextual lessons that can be read again. |
| *The Battle of Polytopia* | New players automatically enter Boot Camp, a mode for learning the rules. It can also be started again separately. | Let players learn inside a real game, with a way to revisit the lessons. |
| *Northgard* | The story mode's chapters teach basic mechanics while introducing the world. | Spread teaching across story moments instead of explaining everything at once. |
| *Clash of Clans* | A villager character guides the player through building and attacking. Upgrading the Town Hall makes additional buildings and troops available. | Use an in-world character to teach, and reveal later features in stages. |

Sources: [Wartales Destinies](https://game.wiki/wartales/destinies), [Wartales Camping](https://game.wiki/wartales/camping), [Wartales Compendium](https://game.wiki/wartales/compendium), [RimWorld Basics](https://rimworldwiki.com/wiki/Basics), [RimWorld Learning helper](https://rimworldwiki.com/wiki/Learning_helper), [Polytopia Game Modes](https://polytopia.fandom.com/wiki/Game_Modes), [Northgard Story Mode](https://northgard.fandom.com/wiki/Story_Mode), [Clash of Clans Villager](https://clashofclans.fandom.com/wiki/Villager), [Clash of Clans Town Hall](https://clash-of-clans.1337wiki.com/town-hall/).

The Wartales sources consulted describe its starting choices and later systems, but do not establish a separate help encyclopedia or a fixed schedule for opening tooltips.

**Official Roblox guidance:** teach essential controls and the core loop, and get players into enjoyable play quickly. Use contextual tutorials when a feature becomes relevant, visual highlights in the world, and delayed hints only for players who appear stuck. [Onboarding](https://create.roblox.com/docs/production/game-design/onboarding), [Onboarding techniques](https://create.roblox.com/docs/production/game-design/onboarding-techniques). Roblox's progression example uses generic character levels; System Lands should instead show growth through its existing Paths.

## 2. First session (Q1, Q2) — proposal

Aim for about **15–20 minutes**, with no penalty for taking longer or stopping. Start immediately as the solo Lost Wanderer. Keep creation choices minimal and allow guidance settings to change at any time.

| Step | Place and action | What the player learns |
| --- | --- | --- |
| 1. Wake | Awakening Clearing. Start in third-person view. Pick up an unowned item and follow a visible landmark. | Move, look, and interact. The Great System gives one short message explaining the eastern direction. |
| 2. Find Gareth | Examine signs along the way, then rescue Gareth Ashwood. | Interacting with tracks and objects; reading footprints without relying only on arrows. |
| 3. Travel together | Gareth joins temporarily. Hand him an item, then let him follow. | Each character has a separate inventory. Gareth is a temporary teammate; his permanent recruitment requires his personal quest later. |
| 4. Village encounter | At the ruined village, meet one weak enemy that can be seen beforehand. Fight in direct control, or avoid it. | Attack, defend or avoid, and read a telegraphed attack. |
| 5. Command view | Before a second small encounter, offer the top-down view while the game continues running. Give one simple order. Then separately pause, plan a move, and resume. | Top-down command and pause are different controls. |
| 6. Recover | After the village encounter, eat or hand over food, treat a wound, and rest at the first camp. | Food, wounds, and resting. A defeated companion can recover. |
| 7. Follow the tracks east | Gather an optional resource and choose between the main track and a nearby side path. | Paths grow through actions. Show the first Path notice after it occurs. |
| 8. Reach Asterisk | Speak to a resident at the Guild Outpost and choose among a few optional offers. | The core adventure loop, different ways to play, and Save and quit. |

Save at the first camp and show how to quit and continue. Explain that the world and businesses stop while the player is offline ([vision §5](../vision.md#5-decisions--owner-2026-12-28)). A permanent first companion appears early through the recruitment rules in [15](15-companions-recruitment-relationships.md), preferably by Asterisk; the player may also continue alone.

Start the guided combat lesson at the first actual fight. This is usually the village encounter, but it can be an optional fight with Gareth's captor ([38 §2](38-valewood-first-loop-quest-content-catalog.md)). The opening order stays the same. If the player avoids combat, keep offering an optional practice lesson later.

**Teaching views:**
1. **Direct control:** begin in third person. Introduce first person as an optional choice after the player reaches Gareth, or when the player switches to it themselves.
2. **Top-down:** first show it before combat, at a safe spot overlooking the ruined village's approach. Let the player select Gareth and order him to move. Then resume and show that, without a plan, party members act automatically.
3. **Paused planning:** use a separate prompt: "Press Pause to stop time and plan." Switching to top-down does not pause the game ([vision §5](../vision.md#5-decisions--owner-2026-12-28)). Ask the player to give one order, show that it has not started, and then let them resume.
4. Return to direct control during the same encounter to show that characters keep their positions. The player may finish with either view.

Never change the player's camera automatically to teach a lesson. If the player already performs an action before its lesson, mark that lesson learned.

## 3. Later just-in-time lessons (Q3) — proposal

| System | Show when | Short lesson |
| --- | --- | --- |
| Great System and Paths | First Path progress or first optional quest | Explain that successful actions advance Paths, and where to read quests. Include this small piece in the first loop |
| Carrying items | First time a character is nearly full | Hand items to an adjacent companion or leave something behind |
| Companions and NPC lives | First time the player inspects any NPC or character | Explain that every NPC and character has their own LitRPG status menu and simulated life, outlined by the Paths they have taken and completed; most NPCs can be recruited in different ways, but only if their situation allows it ([vision §5](../vision.md#5-decisions--owner-2026-12-28)). Each recruit keeps their own belongings |
| Relationships | First comment or disagreement from a companion | Show where to view that relationship |
| Survival | First time a character becomes hungry after the tutorial, or first serious wound | Show the relevant food or treatment action |
| Exploration | First ruin | Explain map markers; undiscovered areas stay hidden |
| Crime | First time the player focuses on owned property and opens an action that would be theft, once crime is enabled | Mark the action as taking owned goods and explain that witnesses can spread word. Do not force a crime lesson |
| Factions | First standing change under [22](22-factions-diplomacy-territory.md) | Show which faction changed and why |
| Crafting and trade | First visit to a workbench or merchant stall | Show one simple action; teach businesses and schedules only when the player opens those later features |
| Colony | Player considers founding a settlement, once colonies exist | Teach a temporary camp first, then later settlement stages as they become relevant |
| Leadership and larger parties | Player gains room for more party members | Offer a refresher on selecting several members |

Do not require founding a settlement to continue adventuring or to receive any essential lesson. Show the possible ways to play briefly at Asterisk, and mark unavailable ones only if useful; do not fill the screen with locked buttons. When a later feature ships, introduce it to returning players through one optional message.

## 4. Phone and Xbox tooltip patterns (Q4) — proposal

Roblox recommends prompts that change with the player's input device. Console players sit farther from the screen, and all interactive elements need basic controller navigation. [Cross-platform development](https://create.roblox.com/docs/projects/cross-platform), [Console guidelines](https://create.roblox.com/docs/production/publishing/console-guidelines).

Use one small card with a short title, one sentence, and the control to use. Show **one tip at a time**, below critical alerts in the priority order of [16](16-great-system-ui-titles-quests.md). Highlight the relevant object or button with an outline and an icon.

| Input | Pattern |
| --- | --- |
| **Phone** | Point to the visible control and use tap wording. Place the card away from movement and camera controls. For item details, a small **Info** button opens a panel without also using or transferring the item; long-press is optional because it already opens orders in some views |
| **Xbox** | Show the current controller icon. Selected items display a separate details panel beside the list. Every detail must be available through directional selection. Keep tips inside the TV-safe area |

**Dismissing:**
- Close an action tip automatically when the player completes that action.
- Informational tips have a **Got it** button on phone. On Xbox, provide a visible dismiss option; use a separate help button so dismissing a tip does not also attack or change the selection. Informational tips can fade after **8 seconds**, but action tips remain until completed or dismissed and do not block play.
- During combat, hold nonessential tips until afterward. A lesson-specific combat tip may appear as a small edge indicator.
- Reading an optional details panel pauses solo play only if the player chooses to pause; do not add hidden pause rules. Multi-human private servers retain the unresolved pause question in [vision §8](../vision.md#8-open-questions).

**Repeating and finding again:**
- Add a **Field Guide** to the plain help menu. Store every encountered lesson there, grouped into Controls, Adventuring, Party, and World. Allow reopening a lesson and pinning it as a reminder.
- If a player has not completed a lesson after first dismissing it, show one further hint only if they appear stuck, proposed as **30 seconds** without progress on that task.
- Offer **Skip opening guidance** at the start and in the pause menu. Skipping keeps the rescue and story available and leaves the Field Guide accessible.
- Save learned and skipped lessons with the world. A new world can offer reduced guidance based on earlier play, but the player decides.

## 5. Accessibility and helper settings (Q5) — proposal

Roblox recommends respecting text-size and reduced-motion preferences and using symbols as well as color. [Accessibility guidelines](https://create.roblox.com/docs/production/publishing/accessibility).

- **Guidance level:** Guided, Standard, or Minimal. Changing it never changes rewards.
- **Experience choice:** offer New to this game or Experienced before starting; both use the same world and freedoms.
- Larger text, subtitles for spoken or meaningful audio cues, symbols alongside colors, reduced camera motion, and optional haptics.
- Replace hold actions with press-and-confirm for players who prefer it. Keep confirmations for destructive actions.
- Optional combat assistance: offer auto-pause at the start of a fight as an accessibility setting. Make this clearly separate from switching views.
- All help is free. No paid skips, daily login requirements, countdown offers to return, or penalties for leaving a lesson unfinished.

## 6. Playtest checklist (Q6) — proposal

Run this after the first loop is playable. Proposed sample: **3 new players on a real Android phone and 3 on Xbox**, plus 1 experienced player testing skip. Use participants aged 13 or older with appropriate consent. These are planning numbers, not measured requirements.

- [ ] Give no verbal instructions. Ask the player to play from the Awakening Clearing to Asterisk.
- [ ] Record time to first action, time to reach Asterisk, pauses of more than 30 seconds, repeated failed inputs, and dismissed tips.
- [ ] Before the top-down lesson, ask what the view button does. After switching, check whether the player understands that time is still running.
- [ ] Check that the player can direct a companion, pause, plan, resume, and return to direct control.
- [ ] Check that the player knows each character carries their own items.
- [ ] Check that the player understands Gareth's temporary role.
- [ ] Ask how a Path improves and name two things they could do next at Asterisk.
- [ ] On phone, check tips in landscape, with large text, while using both thumbs.
- [ ] On Xbox, check readability from normal sofa distance and reach every help control.
- [ ] Save and quit midway, then check that learned lessons do not repeat.
- [ ] Test skipping, reopening the Field Guide, and switching connected input devices.
- [ ] At the end, ask which tips were useful, annoying, or missing.

**Proposed success targets:** at least 5 of the 6 new players reach Asterisk and complete a paused plan without help. Fix any tip that causes several players to stop or misunderstand a control, then repeat that section.

**First-loop scope:** build the opening sequence, combat and view lessons, basic inventory and survival lessons, and the Field Guide. Defer lessons for systems that are not yet available.
