# 52 — Codex: extend the Field Guide into a bestiary, glossary, lore journal and learned knowledge

**Target file:** `docs/research/52-codex-field-guide.md`
**Scope:** System Lands (RBX) only.
**Status:** **This entire report was a proposal pending owner sign-off.** The owner decided its five questions on 2026-12-29 (decisions 71–75 in [vision §5](../vision.md#5-decisions--owner-2026-12-28)): the codex is built inside the first slice now (71); it is a sixth System menu tab, and the game menu's Field Guide entry opens it (72); a small optional save block per world holds only facts not already saved, and it ships in the slice (73); a bestiary entry unlocks through an Observation skill check (74); each lore paragraph reveals only when its own condition is met (75). Where this report differs, the decisions and the [first-loop spec §3.24](../design/first-loop-spec.md#324-codex) win. The report is otherwise kept as written.

**Version read:** System Lands main commit `8cdd4b7295794b3741f845dade84bf1f2e161d5b` [1]. All new counts, sizes, thresholds and performance limits are proposals.

## Summary

- Keep the existing **Field Guide** in the game menu and give it five internal sections: **Lessons, Bestiary, Glossary, Lore and Learned Knowledge**.
- Leave the signed-off first vertical slice, **S7**, unchanged. Build the extension only after S7 and owner approval.
- Send the client only entries and paragraphs the player has learned. This applies to filters, counts, links and search as well.
- Save a small world-specific record for facts that existing saves do not clearly retain. An example covering Valewood is **502 bytes** as compact JSON.

## 1. What the docs say today

| Area | Current documentation |
| --- | --- |
| Priority | Finish S7 first; phone and Xbox come first [1] |
| Field Guide | Spec §3.7: the Field Guide keeps every lesson, and skipping guidance hides prompts only. R24 §4 groups lessons into Controls, Adventuring, Party and World, and allows reopening and pinning [2, 4] |
| Journal | Spec §3.9, §3.11 and R39 §2: Journal contains Quests, Leads, People, Runes and Families [2, 5] |
| Discovery | Spec §3.21 and R45 §4.5: clients receive only known tags. One **Unknown** marker indicates that more can be learned. R45 §4.5 lists a codex of hidden traits per species as optional later content [2, 3] |
| Menus | Spec §3.18: System menu has Status, Paths, Journal, Map and Messages; the game menu has World rules, Settings, Field Guide and Save and quit [2] |
| Saves | Spec §3.17 and §5.3: three independent worlds; lessons, map discovery and quests are saved separately for each world [2, 6] |

This report compares design documents; it does not assess the current playable build.

## 2. Reference comparison: verified facts

| Game | Verified fact | Lesson for System Lands (opinion) |
| --- | --- | --- |
| Red Dead Redemption 2 | Studying an animal adds it and information about it to the Compendium [9] | Let observation fill the bestiary without requiring a kill |
| Subnautica | The PDA Databank contains entries that become obtainable through scanning and other actions in play [10] | Use one place for nature notes and recovered records |
| Outer Wilds | The ship log stores discovered information, offers different ways to browse it, and marks unread additions [11] | Separate unread new text from the marker that says more can still be learned |

## 3. Structure

Keep the menu label **Field Guide**, which players already learn during onboarding. Open it on **Lessons** by default.

| Section | Contents | Key |
| --- | --- | --- |
| Lessons | Every existing lesson, in the existing groups: Controls, Adventuring, Party and World. Keep reopening and pinning | Existing lesson IDs in `player.lessons` |
| Bestiary | One entry per creature species, plus a general entry for hostile groups the player has met | Existing content IDs, such as `creature.fernback_deer` |
| Glossary | Plain explanations of game terms, such as Path, Observation, Bond and Inspection | New stable glossary IDs, or the existing registry tag ID when the term is a tag |
| Lore | Short pages about sites, recovered writing and events | New stable lore IDs linked to existing site, item or quest IDs |
| Learned Knowledge | Tags and general facts the player has discovered, with links to entries where that fact applies | Existing Decision 43 registry IDs, such as `trait.mana_dense` |

Each entry has short paragraphs, and each paragraph has its own visibility condition. A single fact is written once: if **Mana-dense** is explained under Learned Knowledge, the Glossary points to that same entry instead of repeating it.

People remain in **Journal → People**, quests in **Journal → Quests**, and Runes in **Journal → Runes**. The Field Guide may link to those known records but does not copy them. Reuse existing tags only; do not create tags merely to decorate codex entries, because Decision 43 requires every tag to drive a rule or a filter.

## 4. Gradual discovery

**Server view:** the server builds the Field Guide from that world's knowledge and sends only unlocked entries and unlocked paragraphs. Keep undiscovered lore, hidden descriptions and their unlock conditions on the server, consistent with spec §5.2 and R49's server/client boundary [2, 8]. A request for an unavailable entry returns the same empty result as a request for a nonexistent one.

| Section | What is shown |
| --- | --- |
| Lessons | Existing lessons under unchanged rules, including when the player skips opening guidance. The extension adds no lesson for a system before that system is available |
| Bestiary | Only species the player has encountered. First show the name and public tags. Food, taming details and other learned facts appear only after the existing rules reveal them |
| Glossary | A few basic control and menu terms from the start. Other terms appear when the player first encounters the corresponding lesson, screen or fact |
| Lore | Only pages whose site, item or quest condition is met. No list of missing pages |
| Learned Knowledge | Only tags and facts already known. Group them by existing tag family |

**Knowledge is specific to its subject.** Knowing a tag in one context does not reveal that tag everywhere. R49 §9 states that an NPC's element can remain hidden even when the same element is known from a skill [8]. Therefore a Learned Knowledge page lists only the individual subjects on which the player has learned that fact.

**Inspection levels:** carry over the four levels of spec §3.9 without changing them: **Seen**, **Met**, **Familiar** (2 points) and **Trusted** (6 points or joining the party). Hostile people still show only Seen. A general Barkcutter bestiary entry must not combine information from several individuals to reveal a particular person's job, home or other hidden details. Links to people lead to the Journal and show only what that person's current inspection level allows.

**Unknown marker:** show at most **one** Unknown marker in an entry's detail view, with the existing hint "There is more to learn about this." Use the server's existing single Boolean for this marker. Do not repeat it on list rows. It reveals neither the hidden fact nor how many facts remain. Internal tags and secrets never produce it.

**Never appears:** undiscovered species, sites or quests; internal tags; hidden tag counts or completion totals that include hidden content; location of undiscovered creatures; ownership disputes, stolen goods, secret harm or ancestry revealed through tags; explanations of the nature of the Great System; reserved later elements until the game itself makes them known; and anything from another world save. Hidden text must not affect sorting, filter options, counts, related links or notification contents.

## 5. Menu placement

**Keep the codex in the game menu as Field Guide.** On phone, open **Menu → Field Guide**. On Xbox, hold D-pad up for about 0.5 seconds to open the game menu, then choose **Field Guide**. No change is needed to the five System tabs or the game menu's four entries.

The five sections are internal to the Field Guide. This is an extension of that screen's contents, so it still waits until after S7.

Two optional shortcuts would make the codex easier to reach: a link from a creature or person inspection card, or a link from the Journal. These add links rather than a sixth tab, but they still change the signed-off interface if added early. List them as an owner question. A sixth System tab is not recommended.

Opening the Field Guide does not pause the game. Keep the existing **Pause to read** control for solo play.

## 6. Unlocks

| Entry | Proposed unlock | Existing data used |
| --- | --- | --- |
| Lesson | Unchanged: when the lesson is encountered or its action is done early | `player.lessons` |
| Bestiary, first stage | The player first sees or inspects a creature that is visible to them. Do not unlock from an unseen sound, a companion acting off-screen, or a hidden enemy | Existing sight and Inspect events; save a species flag the first time |
| Bestiary, further notes | The player observes the creature, learns its food through an existing action, fights it, or successfully feeds or tames it. Each paragraph follows only its own established fact | Existing Observation, feeding and taming events; save only whether that fact was learned if it is not already stored |
| Glossary term | A basic term from the start, or the first encountered lesson or known tag that introduces it | Lessons and known tags |
| Lore from a site | Enter the explored location. **Rumored** or **Seen from afar** does not unlock the page | `regions.valewood.discovery`, where it identifies that site |
| Lore from writing | Read existing writing, such as the Bellroot Cistern tablet `item.cistern_tablet` or Tavi's notebook `item.tavi_notebook` | Inventory and quest state, plus a saved read flag if the item is later handed over or lost |
| Lore from a quest | Complete a selected quest. Examples: The Repeated Leaves already gives a Journal entry; Home Again has two endings | Existing quest state |
| Learned Knowledge | The first time an existing rule reveals a tag: first look for a public tag on an encountered subject, Observation or gathering for a tree trait, familiarity for a person's tags, or learning a skill, Rune or recipe | Existing knowledge view from spec §3.21 and R45 §4.5 |

Do not add kill counts or require combat: players can avoid creatures, sneak past them or tame them. All lore pages are optional.

**Existing saves:** when the extension loads an older world, add whatever can be derived from saved lessons, explored sites, completed quests and current inventories. Do not invent past encounters. The player fills any missing creature entry by seeing that creature again.

**World and succession:** keep the codex within one world, because spec §3.17 forbids moving progress between worlds. Carry the Field Guide to the heir on succession, as the map and Journal already carry over (spec §3.9). Do not copy individual skills or Paths that the heir does not have.

## 7. Save size and performance

Reuse lessons, quests and map discovery. Add one optional world-level block, proposed as `codex`:
- `b`: creature ID to a small value whose bits record first sighting and learned facts.
- `l`: lore IDs that cannot be derived later, such as writing that was read and then handed over.
- `k`: learned-knowledge IDs only where the existing knowledge system does not already persist them.

A compact JSON example with 6 creature definitions, 8 lore pages and 12 learned tags is **502 bytes**: 160 for the creature map, 162 for lore and 164 for learned tags, plus the surrounding keys and punctuation. Adding it to the spec's **176.5 KB** planning estimate gives about **177.0 KB**, below its **200 KB** hard target.

A larger synthetic example with 50 creatures, 80 lore pages and 100 learned tags is **5,309 bytes**. Set a proposed cap of **8 KB** per world. Put the block in the core section of later split saves. Follow R41 §6 migration rules: an absent block means an older save and is filled by derivation; preserve retired ID aliases [6].

Do not save entry text, filter selections, last-opened pages or unread markers. Keep unread markers for the current session only. Write changes through existing autosaves and event saves; never trigger a separate DataStore write when the player opens an entry.

**Phone performance (proposed):** build the view when the Field Guide opens and cache it until the player's knowledge changes. Use pages of up to **8** rows on phone and reuse row elements. Target at most **150 ms** to open, within the spec's 0.3-second menu target, and at most **0.5 MB** of additional phone memory for codex text and views. Keep filtering within the existing **1 ms** phone filtering budget in spec §5.4, and use the client cache limit of **32** entries in R49 [2, 8]. Measure on a low-end Android phone and Xbox.

## 8. Phone and Xbox UI

- **Phone:** landscape layout. At the top, a scrollable strip shows the five named sections. Below it are **Filter** and a vertical list. Selecting a row opens a full-width detail view; **Back** returns to the same row.
- **Xbox:** list on the left and selected entry details on the right, inside the TV-safe area, following R39 [5].
- **Cards:** title, one short line and up to three known tags. Hide `rarity.common` on compact cards, as spec §3.18 requires. A word such as **New** marks unread content; use words or shapes, never color alone.
- **Filter chips:** the Filter button shows at most **8** chips per screen, taken only from known tags in the current section. Bestiary: creature kind, ecology and bond. Lore: place and origin. Learned Knowledge: existing tag families. Lessons keep their four groups. Chips in one family widen results; chips across families narrow them. Selecting a tag chip in a detail view shows its description, per spec §3.18.
- **Controller:** LB and RB change the Field Guide's internal sections. D-pad moves through sections, Filter, list and detail controls. A opens or activates; B goes back one level and restores the previous selection. Opening focuses the first relevant row or the previous row. Do not reassign platform-reserved buttons.
- **Touch and text:** at least **48dp** touch targets with **8dp** spacing; support 100%, 125% and 150% buttons and mirrored controls. Support text up to 200%, with minimum default text of 16 px on phone and 26 px at 1080p on Xbox. Wrap or scroll text instead of shrinking it. Give every scrolling area a selectable control at its end [2, 5, 7].
- Filtering works without typing. If no entry matches, show "No matching entries."

## 9. Writing load and samples

| Section | Initial Valewood entries | Planned words each | Words |
| --- | ---: | ---: | ---: |
| Lessons | 12 existing lessons reused where possible | 40 | 480, only if all need new text |
| Bestiary | 5: four animal species, with the lone hound sharing the Greyroot hound page, and one Barkcutter entry | 50 | 250 |
| Glossary | 20 | 20 | 400 |
| Lore | 8 | 60 | 480 |
| Learned Knowledge | 12 | 25 | 300 |
| **Total** | **57** | | **1,910** maximum; less with reused lessons |

The creature table in spec §4.4 has six definitions; combining the opening lone hound into the Greyroot hound entry reduces this to five entries. For each later region, propose at most **2 new creature entries, 3 lore pages and 4 other short entries**, about **380 words** at the same lengths. Write Valewood in two passes: existing creatures and basic terms first, then lore checked against the existing lore documents. Keep all writing suitable for 13+, without graphic detail or alcohol.

**Lessons:** reuse the existing tactical pause lesson. New sample wording: "**Pause:** Choose Pause to stop time and plan. Confirm your orders, then resume."

**Bestiary — Fernback deer:**
- First sight: "A deer of Valewood. It flees when danger comes near." Known tags: `kind.beast`, `eco.prey`.
- After learning its food: "It eats fruit and other crops."
- After learning it can be tamed: "Approach slowly. Running toward it spoils the attempt."

**Glossary — Observation:** "Observation helps you notice hidden things and less obvious details about what you inspect."

**Lore — Fenrahollow:** "The ruins stand around an old woodshed and a well. Residents remember that Barkcutters from Red Gulch burned the village after its people refused to pay a toll." This page should unlock only after the player has heard that history through the existing story, not merely by walking in.

**Learned Knowledge — Mana-dense wood:** "This wood is rich in mana and is worth more than ordinary wood. A Camp Ward made with it lasts 8 minutes instead of the usual 5."

## 10. First slice and later scope

**The recommended plan changes nothing in the signed-off first slice.** S7 keeps the current Field Guide, lessons, menus, saves and discovery rules. Only documentation and writing can be prepared beforehand, without changing the build.

After S7, submit the extension for owner approval. If sys_owner wants any of the following before S7, each needs a separate decision: adding the new sections to the Field Guide; adding saved codex data; recording new first-sight or reading events; or adding links from other menus. Questions 1 and 3–5 below cover these choices.

## 11. Conflicts found

1. **Field Guide location:** R24 §4 puts the Field Guide in a "plain help menu" and mentions a pause menu for skipping guidance. The signed-off spec §3.18 puts the Field Guide in the game menu. Follow the spec.
2. **Knowledge persistence:** R45 §4.5 says gradual discovery saves nothing extra, but spec §5.3 does not explicitly name a persistent record of every seen creature species or every observed tree trait. The codex therefore proposes a small optional record. Check the implementation before adding fields that already exist.
3. **Creature cards:** spec §3.16 shows compact-card information, including food "if known", but does not list every action that makes food known. Define that reveal condition before writing the dependent paragraph.
4. **Lore and visits:** Fenrahollow's history is story content. Automatically revealing it on arrival could reveal information before a character tells it. Use the story condition described in the sample.
5. **Save estimates:** R41 §5 estimates 88.1 KB for the first loop; R45 §5 gives 171 KB including allowances; spec §5.3 gives 176.5 KB. These are different planning versions. This proposal uses the signed-off spec's figure.
6. **Menus in older wireframes:** R39 §2 describes a pause menu containing World rules. The signed-off spec calls the menu holding World rules the game menu.
7. **Filter consumers:** R45 §6 requires every filter a tag lists as a consumer to refer to an implemented filter. Add Field Guide as a consumer only in the change that implements its filters, and do not create new tags for it.

## 12. Recommendations

| When | Recommendation |
| --- | --- |
| First slice, through S7 | Keep the existing Field Guide exactly as signed off |
| After S7, first | Confirm which knowledge is already saved; then add the four new sections inside the Field Guide with short Valewood entries |
| After S7, later | Add optional contextual links from inspection cards or the Journal if approved |
| Later regions | Add small batches of entries with each region |

## 13. Open questions for sys_owner

1. **When should the extended Field Guide be built?**
   - A. After S7 and a separate owner approval (recommended).
   - B. **Changes first-slice scope:** add only a small glossary and bestiary before S7.
   - C. **Changes first-slice scope:** add all four sections before S7.
   - D. Keep the Field Guide as lessons only.
2. **Where should the codex live?**
   - A. Keep it as Field Guide in the game menu (recommended).
   - B. **Changes menu layout:** also add links from inspection cards and the Journal.
   - C. **Changes menu layout:** move it into the Journal tab.
   - D. **Changes menu layout:** add a sixth System tab named Codex.
3. **How should missing knowledge be saved?**
   - A. After S7, add a small optional world-level block only for facts not already saved (recommended).
   - B. Show only knowledge already retained by existing saves, even if some entries disappear or remain incomplete.
   - C. **Changes first-slice scope:** add the block before S7.
   - D. Save one account-wide codex shared by all worlds, **changing the separation between worlds**.
4. **What should unlock a bestiary entry?**
   - A. First sight or inspection after S7, with no kill requirement (recommended).
   - B. Only deliberate inspection with Inspect.
   - C. Only a successful Observation check.
   - D. **Changes first-slice scope:** record first sightings during S7 for later use.
5. **How much should lore reveal?**
   - A. Reveal each lore paragraph only when its own site, reading or story condition is met (recommended).
   - B. Reveal a location's whole lore page when the player enters it.
   - C. Use only recovered writing and completed quests, with no pages from visiting sites.
   - D. **Changes first-slice scope:** include the lore journal during S7.

## Sources

1. System Lands vision — System Lands repository. <https://github.com/systematic-creator/system-lands-rbx/blob/8cdd4b7295794b3741f845dade84bf1f2e161d5b/docs/vision.md> (checked 2026-12-29).
2. System Lands first-loop spec — System Lands repository. <https://github.com/systematic-creator/system-lands-rbx/blob/8cdd4b7295794b3741f845dade84bf1f2e161d5b/docs/design/first-loop-spec.md> (checked 2026-12-29).
3. R45 — Universal tag registry. <https://github.com/systematic-creator/system-lands-rbx/blob/8cdd4b7295794b3741f845dade84bf1f2e161d5b/docs/research/45-universal-tag-registry.md> (checked 2026-12-29).
4. R24 — Onboarding on phone and Xbox. <https://github.com/systematic-creator/system-lands-rbx/blob/8cdd4b7295794b3741f845dade84bf1f2e161d5b/docs/research/24-onboarding-phone-xbox.md> (checked 2026-12-29).
5. R39 — UI and UX wireframes specification. <https://github.com/systematic-creator/system-lands-rbx/blob/8cdd4b7295794b3741f845dade84bf1f2e161d5b/docs/research/39-ui-ux-wireframes-spec.md> (checked 2026-12-29).
6. R41 — Data schemas and save format. <https://github.com/systematic-creator/system-lands-rbx/blob/8cdd4b7295794b3741f845dade84bf1f2e161d5b/docs/research/41-data-schemas-save-format.md> (checked 2026-12-29).
7. R43 — Accessibility and controls. <https://github.com/systematic-creator/system-lands-rbx/blob/8cdd4b7295794b3741f845dade84bf1f2e161d5b/docs/research/43-accessibility-and-controls.md> (checked 2026-12-29).
8. R49 — Tag system technical design on Roblox. <https://github.com/systematic-creator/system-lands-rbx/blob/8cdd4b7295794b3741f845dade84bf1f2e161d5b/docs/research/49-tag-system-technical-design-roblox.md> (checked 2026-12-29).
9. Red Dead Redemption 2 hunting guide — Polygon. <https://www.polygon.com/red-dead-redemption-2-guide/2018/10/30/18037936/hunting-animals-tracking-perfect-pelt-quality-gun-weapon-bait-lotion-binoculars-eagle-eye/> (checked 2026-12-29).
10. Databank — Subnautica Wiki. <https://wiki.subnautica.com/sn/Databank> (checked 2026-12-29).
11. Computer — Outer Wilds Wiki. <https://outerwilds.fandom.com/wiki/Computer> (checked 2026-12-29).

Checks skipped: the current playable build and its code, live play on phone and Xbox, performance and save measurements in Roblox, and a full review of every lore and creature document.
