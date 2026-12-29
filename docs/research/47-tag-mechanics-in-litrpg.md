# 47 — Tag-like mechanics in LitRPG and progression fantasy

**Target file:** `docs/research/47-tag-mechanics-in-litrpg.md`
**Scope:** System Lands (RBX) only.
**Status:** **This entire report is a proposal pending owner sign-off.** Every new name, tag, rule, and number in it is a **proposal** pending owner sign-off.

**Versions read.** Main of system-lands-rbx at `efc353d`, including the merged audit 44 and its resolution log 44a. The open PR #14 branch `design/first-loop-spec` at `b35fb4c` supplied the vision, outline, [first-loop spec](https://github.com/systematic-creator/system-lands-rbx/blob/b35fb4ca92c24d86470802dea160c8f027613e50/docs/design/first-loop-spec.md), and the draft registry [45](https://github.com/systematic-creator/system-lands-rbx/blob/b35fb4ca92c24d86470802dea160c8f027613e50/docs/research/45-universal-tag-registry.md). That branch now records owner decisions 1–47 in vision §5. Sections below marked **verified** summarize external sources; all other design statements are **proposals**.

## 1. Survey of fiction — verified facts

These works are inspiration only. Most classifications come from fan or community wikis, which are linked where used. Categories not covered by the cited sources are **unknown** for this report. No protected names from these works are proposed as System Lands content.

### He Who Fights with Monsters — Shirtaloon
Essences grant abilities. Bonding an essence awakens one of up to five abilities, and awakening stones unlock the rest. Essences have five rarity ranks, and the wiki states that a higher rarity does not make every lower essence inferior ([Essences](https://he-who-fights-with-monsters.fandom.com/wiki/Essences)). Three essences form a fourth, confluence essence; characters then progress through ranks beginning with Iron ([Ranks](https://he-who-fights-with-monsters.fandom.com/wiki/Ranks), [HobbyLark](https://hobbylark.com/comic-books/beginners-guide-to-the-world-of-he-who-fights-with-monsters)). Item, creature, and location categories were not verified.
- **Fit:** several independent categories can combine into a distinct result, similar to merging skills by tags in [01 §8.3](01-unified-path-system.md).

### Defiance of the Fall — J. F. Brink, also known as TheFirstDefier
The System grades classes; known classes are listed by grade and rarity ([Known Classes](https://defiance-of-the-fall.fandom.com/wiki/Known_Classes), [publisher](https://www.simonandschuster.com/books/Defiance-of-the-Fall-Book-1/J-F-Brink/Defiance-of-the-Fall/9781638493921)). Skills are gained at class levels and later upgraded ([Skills](https://defiance-of-the-fall.fandom.com/wiki/Skills)). Dao branches depend on affinity ([Dao](https://defiance-of-the-fall.fandom.com/wiki/Dao)). Titles record achievements and can grant attribute increases ([Titles](https://defiance-of-the-fall.fandom.com/wiki/Titles)).
- **Fit:** affinity as one input to available Paths. Avoid adopting its character grades and broad title bonuses.

### The Legend of Randidly Ghosthound — Noret Flood
The System gives people skills and classes ([series overview](https://progressionfantasy.co.uk/noret-flood-randidly-ghosthound/)). A class provides skills as the character levels ([Class](https://randidly-ghosthound.fandom.com/wiki/Class)). Skills can evolve or change rarity, which may reset or reduce their level ([Skill](https://randidly-ghosthound.fandom.com/wiki/Skill)). Skill Sets combine skills with similar images ([Skill Set](https://randidly-ghosthound.fandom.com/wiki/Skill_Set)), and Paths reward completion by improving or combining skills ([Path](https://randidly-ghosthound.fandom.com/wiki/Path)).
- **Fit:** grouping related skills into combinations. Do not remove completed progress when a skill changes.

### Infinite Realm: Monsters & Legends — Ivan Kal
The series combines classes and cultivation ([Royal Road](https://www.royalroad.com/fiction/27325/infinite-realm-monsters-legends)). A character's focus comes from class, cultivation, and skill systems. Classes have abilities that branch as they upgrade, and class rarity affects their power ([Focus](https://infinite-realm.fandom.com/wiki/Focus), [Class](https://infinite-realm.fandom.com/wiki/Class)). Skills evolve as understanding grows ([Skill](https://infinite-realm.fandom.com/wiki/Skill)). Titles can grant large attribute bonuses ([Zacharia Gardner](https://infinite-realm.fandom.com/wiki/Zacharia_Gardner)).
- **Fit:** parallel kinds of progression. Keep System Lands titles small and situational under decision 6.

### The New World — Monsoon117
An artificial intelligence called Schema imposes a system on Earth ([Royal Road](https://www.royalroad.com/fiction/12024/the-new-world)). A chapter excerpt shows skill choices in which one skill enhances other skills ([chapter 291](https://www.royalroad.com/fiction/12024/the-new-world/chapter/641450/291-a-sovereign)). Affinities, item categories, creatures, and locations remain unknown here.
- **Fit:** limited. Its known creator directly conflicts with keeping the Great System mysterious.

### The Wandering Inn — pirateaba
Classes describe a person's profession and are gained by performing related actions, such as running an inn. The classes belong to an underlying system called the Grand Design. Some classes carry a category tag; the wiki gives a religion category whose members are protected from Appraisal ([Classes](https://wiki.wanderinginn.com/Classes), [author interview](https://manatoastmedia.com/pirateaba-talks-the-wandering-inns-ending-anonymity-writing-process-and-more/)). Classes can change or consolidate.
- **Fit:** everyday occupations and adventuring share one progression framework, consistent with decision 23.

### Dungeon Crawler Carl — Matt Dinniman
Crawlers select a race and a class and descend through a dungeon run by a System AI, which gives information and sets difficulties. Achievements and audience popularity lead to rewards and sponsors ([Wikipedia](https://en.wikipedia.org/wiki/Dungeon_Crawler_Carl), [series explanation](https://crawlerscookbook.com/what-is-dcc/)). Rarity grades were not verified.
- **Fit:** clear System notices for achievements. Avoid a System that comments with a personality or judges behavior.

### Azarinth Healer — Rhaegar
The identification skill reports the archetype of a person's highest-level class. The wiki describes these archetypes as crude, sometimes placing a class in a poor-fitting category ([Classes](https://azarinth-healer.fandom.com/wiki/Classes), [publisher](https://www.simonandschuster.com/series/Azarinth-Healer)). Skills have rarity labels and later stages ([General Skills](https://azarinth-healer.fandom.com/wiki/General_Skills)).
- **Fit:** an initial inspection can show a broad category, but that category should be accurate even when incomplete.

### Cradle — Will Wight
This cultivation series has no single System screen in the sources read. Sacred artists refine vital aura into madra, which takes aspects. Paths combine aspects with techniques, and techniques fall into four basic categories ([Sacred Arts](https://wiki.abidanarchive.com/wiki/Sacred_Arts), [overview](https://booksofbrilliance.com/2026/12/08/cradle-sacred-arts-explained/)). At Copper, a sacred artist gains awareness of vital aura nearby ([Ranks](https://abidan-archives.fandom.com/wiki/Ranks)).
- **Fit:** separate what an ability is made of from what the ability does, as doc 45 separates Element from Form.

### Mother of Learning — Domagoj Kurmaić
Magic is practiced without a game-like System. Different fields require different kinds of mana shaping ([review](https://acxreviews.robennals.org/reviews/mother-of-learning), [author listing](https://www.fantasticfiction.com/k/domagoj-kurmaic/mother-of-learning-arc-1.htm)). Mana exists both within living beings and in the surrounding environment, and ambient mana becomes denser deeper in the Dungeon ([Magic](https://mother-of-learning.fandom.com/wiki/Magic), [Dungeon](https://mother-of-learning.fandom.com/wiki/Dungeon)).
- **Fit:** places themselves can carry a mana characteristic, as with mana-dense trees and anomalies.

## 2. Comparison

| Work | Main classifications verified | Change and combination | Discovery verified |
| --- | --- | --- | --- |
| He Who Fights with Monsters | Essences, essence rarity, ranks | Three essences form a confluence essence | Unknown in detail |
| Defiance of the Fall | Class grades, Dao, titles | Skills upgrade; Dao develops from affinity | Unknown |
| Randidly Ghosthound | Classes, skills, Paths | Skill evolution, rarity changes, Skill Sets | Status screens in wiki records; exact rules unknown |
| Infinite Realm | Classes, cultivation, skills, titles | Branching class abilities; skill evolution | Unknown |
| The New World | System imposed by an AI; skills | Skill enhancement choices | Unknown |
| The Wandering Inn | Classes as professions, Skills | Class changes and consolidation | Appraisal, which some classes resist |
| Dungeon Crawler Carl | Race, class, achievements | Choice of race and class | System AI messages |
| Azarinth Healer | Class archetypes, skill rarity | Skill stages and class evolution | Identify shows a broad archetype |
| Cradle | Madra aspects, Paths, technique types | Paths combine aspects and techniques | Sensing aura through advancement |
| Mother of Learning | Fields of magic, personal and ambient mana | Practice improves control of spells | Teaching and practice |

## 3. Discovery — comparison with System Lands

**Verified:** the sources show several ways of learning categories: direct System messages in *Dungeon Crawler Carl*, an identification skill that gives only a broad archetype in *Azarinth Healer*, Appraisal with protected exceptions in *The Wandering Inn*, sensing of aura in *Cradle*, and teaching and practice in *Mother of Learning*.

**Proposal:** System Lands should keep decision 19 and the rule in spec §3.21 that clients receive only tags for facts the player knows. First inspection shows basic information; familiarity reveals more NPC Paths and history. Treat the revealed information as accurate at every stage, unlike the mismatched archetypes described for *Azarinth Healer*.
- **First look:** show an object's plain category, such as Tree or Person, and its visible basic tags.
- **Observation:** reveal less obvious natural properties, such as a tree being mana-dense, through the existing Observation proficiency and Reading Rune.
- **Familiarity:** reveal an NPC's additional Paths, roles, and affinities over time.
- **Never revealed as tags:** ownership disputes, stolen goods, secret harm, and Concord ancestry. Doc 45 §1 already keeps such facts outside tags.
- Show **Unknown** rather than omitting a category silently when the player can reasonably learn more. Do not show a count that reveals hidden tags.

## 4. Evolution and combinations — proposal

**Verified patterns:** combining similar skills (*Randidly Ghosthound*), forming a new essence from several (*He Who Fights with Monsters*), branching class abilities (*Infinite Realm*), consolidating classes (*The Wandering Inn*), and skills changing rarity (*Randidly Ghosthound*).

**Opinion on readability:** systems are easier to read when each category answers one question and a combination retains recognizable parts of its inputs. *Cradle*'s separate aspects and technique types are a useful example. Systems become harder to read when levels, rarity, grades, and affinities all change independently, or when long status lists accumulate. Reader discussions about skipping long stat screens are anecdotal ([r/litrpg](https://www.reddit.com/r/litrpg/comments/1bxnx0a/how_many_statuses_is_too_many_statuses/)).

For System Lands:
1. Keep existing skill evolution and tag-based merges from 01 §8.2–§8.3. A merged skill should display its resulting tags before the player confirms.
2. Preserve completed Path Tiers and granted rewards, as 01 requires.
3. Offer no more than three options per choice, following the signed-off Path canon.
4. Do not add a rarity ladder for every kind of entity. Keep item rarity, Path grade, and skill grade under their existing names.

## 5. Fit with Great System lore — proposal

| Lore element | Fitting idea |
| --- | --- |
| Great System | Everyone sees the same plain categories. The System describes measured capabilities and never explains its own origin, judges morality, or legitimizes rulers. |
| Lost Concord and the Breaking | Concord ruins use `origin.concord`. Surviving records can show that Concord scholars used their own names for categories, without claiming they created the System. **Concord reading** is a proposed label for an optional historical annotation on a lore entry. |
| Runes and Rituals | Runes and Rituals use Discipline, Element, and Form tags. A Ritual consumes its materials once it starts, with no refund if interrupted (decision 30). |
| Anomalies | Use separate instance traits for objects changed by an anomaly. Name a proposed trait **Discordant** (`trait.discordant`), revealed by Observation, for later content. |
| Class, Profession, and other Paths | Everyday work and combat share Discipline and Role families, drawing on *The Wandering Inn*'s broad treatment of professions. Tags do not change Class advancement through Insight. |

## 6. What to avoid — proposal

- **Known creators or a personified System**, as in *The New World* and *Dungeon Crawler Carl*. The Great System remains a mystery.
- **Generic character levels or world grades**, moral judgments, and anything that treats the System's labels as proof of legitimacy.
- **Large permanent title bonuses**, which contradict decision 6.
- **Complete inspection of another person at first sight**, which contradicts decision 19.
- **Tags that encode bloodline power or ancestry.** Doc 45 §1 and decision 29 exclude this.
- **Losing skill levels or completed Tiers on evolution.**
- **Many parallel power systems**, such as classes, cultivation, and several essence slots at once. System Lands already has the signed-off Paths.
- **Graphic violence, profanity, slavery, or other content unsuitable for a 13+ audience.** *The New World*'s Royal Road page carries content warnings; use none of that presentation.

## 7. Proposed changes to doc 45 — proposal

| Doc 45 part | Action | Proposal and reason |
| --- | --- | --- |
| §3.1 Discipline and §3.4 Element | Keep the distinction; replace element names | *Cradle* supports separating the source of a practice from what an ability does. Use the expanded plain-named elements, such as Fire, Water, Earth, and Air. Each player still has exactly one innate Magical Aptitude. |
| §3.3 Form | Keep | Form describes the action, while Element describes its affinity. |
| §3.15 Rarity | Change display | Label displayed values by context, such as **Item rarity**, so they are not confused with Path grades or rare Elite Class Paths. |
| §3.16 Trait | Add later | Add `trait.discordant` for objects altered by anomalies. It would let cleansing Rituals and Observation find affected objects. Remove it when the anomaly clears. |
| §6 registry row | Add | Add visibility and a short player description, with reveal rules tied to Observation or familiarity. |
| §4.3 synergies and 01 §8.3 merges | Add | Require a preview of the tags on a merged or evolved skill. |
| §1 exclusions | Keep | Continue excluding morality, ancestry, and secret information from tags. |

**First loop:** use the existing Discipline, Role, Form, and Element families, basic visible tags on objects and creatures, and gradual reveal for NPC details. Defer `trait.discordant`, additional lore annotations, and any tag changes tied to item evolution. Later businesses, colonies, and regions should reuse these families.

## 8. Open questions for the owner

1. Should every tag that the player has not yet discovered appear as Unknown, or remain completely hidden until discovered?
2. Should the later Discordant trait be added for objects changed by anomalies?
3. Should historical Concord records use different in-world names for some categories, while the player's interface keeps one consistent set of labels?
