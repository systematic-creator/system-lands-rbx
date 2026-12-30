# System Lands (RBX) — Game Vision

**Status:** Owner vision and decisions recorded 2026-12-28. This document describes the long-term direction for System Lands (RBX) only. It extends the signed-off [v1 Path System canon](research/01-unified-path-system.md) without changing it. Items marked as proposals, risks, or open questions are not new canon and need owner sign-off before they become canon. **Spec signed off by owner 2026-12-29** ([first-loop design spec](design/first-loop-spec.md)).

## Current priority (updated 2026-12-29)

This section says what comes first right now. If an older plan elsewhere in the docs disagrees with it, this section wins.

- **Now:** finish the first vertical slice (S7). The slice now includes the Codex tab and its small save block (decisions 71–75, recorded in the [first-loop spec §3.24](design/first-loop-spec.md#324-codex)).
- **Next:** the S6, M1 and M2 builder listings OT-391 to OT-397, then OT-409 to OT-413.
- **In progress:** the custom mesh pipeline on the R15 rig (decisions 69 and 70, recorded in [the asset pipeline](design/asset-pipeline.md)).
- **Deferred:** lethal takedowns.
- **Platforms:** phone and Xbox come first.

## 1. Overview

**System Lands (RBX)** is a region-based, open-world, 3D LitRPG fantasy game built on a freedom-first design. Players can choose how they want to live in the world: as adventurers, bandits, craftspeople, merchants, or leaders who grow a settlement into a kingdom. These are examples; the player's freedom is not limited to them.

The game is built on Roblox for mobile and Xbox first, with PC later. Its System data and rules remain engine-agnostic for a possible later port ([02 — Portability architecture](research/02-portability-architecture.md)). Its world follows the existing World → Region → Local Cell → Tile structure, starting in Valewood ([05 — Original System Lands audit](research/05-original-system-lands-audit.md)).

## 2. References

Main references for this vision: *Wartales*, *Romestead*, *Kenshi*, and *RuneScape: Dragonwilds*, with *RimWorld* as the reference for automating work through scheduling.

These join the references already recorded in this repository ([03 — External research agent briefs](research/03-external-agent-briefs.md)):

- **Camera, command, and control:** *SpellForce 3*, *Mount & Blade II: Bannerlord*, *Dragon Age: Origins / Inquisition*, *Pillars of Eternity*, and *Black & White*.
- **LitRPG and progression:** *Gifted*, *Path of the Weaponmaster*, *Randidly Ghosthound*, *Infinite Realm*, *The New World*, *Path to Transcendence*, *Unlimited Power: The Arcane Path*, *Defiance of the Fall*, *He Who Fights with Monsters*, and *Path of Exile*.
- **Art readability:** *Monument Valley* and *The Legend of Zelda*.

All references are inspiration only. System Lands uses its own world, characters, and rules.

## 3. Camera views

The game offers **first-person**, **third-person**, and **top-down** views of the same 3D world.

| View | Gameplay |
| --- | --- |
| First-person | Direct control of one character. |
| Third-person | Direct control of one character. |
| Top-down | A different style of gameplay: commanding troops. |

In the top-down view:

- **Paused:** the player plans troop movement, similar to *Wartales*.
- **Unpaused, with no plan:** troops act automatically.

This builds on the signed-off combat model: real-time with tactical pause, where 3D overhead command zooms into first- or third-person direct control. World positions carry into combat, with no free repositioning at the start of a fight.

## 4. Ways to play

| Play style | What the player can do |
| --- | --- |
| **Adventuring** | Adventure solo with one character, manage a party of various sizes, or build a guild in the mid-to-late game. |
| **Banditry** | Commit crimes and raid caravans or settlements. Notoriety grows when, and only if, word of the crime spreads. The player then faces consequences from the applicable factions or forces. |
| **Non-combat** | Build, manage, and operate craft houses or merchant guilds in NPC settlements or in the player's own settlements. The player can run them directly or automate them with *RimWorld*-like scheduling. |
| **Colony management** | Build, manage, and grow the player's own settlement, starting from a campsite and growing into a kingdom with multiple settlements under the player. |

These play styles correspond to the existing perspectives of Direct Control, Party Command, and Settlement Management. Progression adds options rather than replacing earlier play styles, and founding a settlement remains optional.

## 5. Decisions — Owner (2026-12-28)

Decisions 3–9 were made after the first research batches (docs/research/06–17).

| # | Topic | Decision |
| --- | --- | --- |
| 1 | Session mode | **The whole game is solo / private-server only at first.** This allows top-down planning to truly pause the game. |
| 2 | First loop | **The first loop to build is adventuring with a small party.** |
| 3 | Starting party | **The player starts solo and recruits a first companion early**, then grows the party. |
| 4 | Companion defeat | **Defeat is recoverable** by default. Permadeath may come later as an optional world setting. |
| 5 | Top-down pause | **Switching to top-down view does not pause on its own**; the game pauses only when the player presses pause. |
| 6 | Titles | **All titles grant small bonuses.** Keep them small and situational (for example, a bonus against one creature type) so players don't grind titles for raw power. |
| 7 | Offline businesses | **Businesses stop while the player is offline.** There is no offline progress. |
| 8 | Quest delivery | **Authored stories are mixed with quests generated from real world events.** |
| 9 | Region gating | **Regions use soft gates** (danger and terrain), not hard locks. |
| 10 | NPC lives and recruitment | **Every NPC and character has its own LitRPG status menu and a simulated life**, which can be outlined by the Paths they have taken and completed. **In most cases where it is viable, NPCs can be recruited in varying ways.** Recruitment depends on the NPC's circumstances. For example, a farmer will not leave his wife, house, and steady job to become an adventurer, but if his wife is killed or his situation changes, he may become interested in being recruited. See [27 — NPC lives, status menus, and recruitment](research/27-npc-lives-status-recruitment.md) for research proposals. |
| 11 | Colony raids while away | **The player gets a warning first, then the raid resolves off-screen** if they don't return. |
| 12 | Lasting injuries | **Lasting injuries always exist, but medicine can heal them.** |
| 13 | World saves | **Three world save slots per player.** Characters and items never move between worlds. |
| 14 | Storyteller | **Patterned event pacing with Calm, Standard and Eventful settings.** |
| 15 | Fast travel | **No fast travel at first; paid carriages come later.** |
| 16 | Mounted combat | **Mounted combat is included from the start.** It is built after on-foot party combat is solid, so it doesn't block the first playable. |
| 17 | Tutorial | **Skippable guided opening, with optional auto-pause in the first fights.** |
| 18 | Jailed leader | **If the leader is jailed, the player can switch to a free companion.** |
| 19 | NPC inspection | **NPC inspection shows basic status first.** More of their Paths and history are revealed as the player gets to know them. |
| 20 | Reformed bandits | **Reformed bandits can be recruited.** |
| 21 | Secretly caused harm | **Harm the player secretly causes can make an NPC easier to recruit**, as long as the NPC never finds out. Design note: there is always a chance of discovery, and discovery has lasting consequences (hostility, notoriety, a broken relationship). Keep presentation suitable for a 13+ audience, with no graphic depiction. |
| 22 | NPC births and aging | **NPCs are born and age from the start.** Design note: simulate births and aging in coarse, low-cost ticks, especially for off-screen NPCs. |
| 23 | Everyday Profession Paths | **Everyday Profession Paths such as farming and trading exist alongside adventuring Paths.** |
| 24 | Creature status | **Every creature has a compact status card.** Tamed creatures get a fuller card. |
| 25 | Time | **A day lasts 20 real minutes and a year is 56 days**, with four seasons of 14 days each. This supersedes the earlier proposed 28-day year with four 7-day seasons. |
| 26 | Remote colony defense | **From a raid warning, the player can remotely pick a colony defense preset.** |
| 27 | Families, clans and houses | **Family lines, clans and houses are part of the game from the start.** NPCs and the player can form families and households, and lineage is tracked across generations. Clans and houses, from common households up to noble houses, act as social and political groups with names, heads, standing and ties to factions. The player can join or found a clan or house. This overrides the original New Frontier audit, which deferred romance, marriage, children and bloodlines. Design note: keep any romance or marriage content non-explicit and suitable for a 13+ audience. Store lineage compactly and simulate off-screen families in coarse ticks, in line with decision 22. |
| 28 | Asterisk guilds | **The Asterisk Survey Guild is a separate partner guild** that shares the Adventurers' Guild outpost at Asterisk, and it has its own faction standing. |
| 29 | Concord descendants | **Some native communities partly descend from Concord survivors, and others never had Concord ties.** No culture is defined only by that descent. |
| 30 | Interrupted Rituals | **Ritual materials are consumed once a Ritual starts**, with no refund if it is interrupted. Cancelling before the Ritual starts keeps the materials. |
| 31 | Healing lasting injuries | **Lasting injuries can be fully healed by medicine. Repeated healer visits also reduce them, and braces lessen their penalty.** Lasting injuries still always exist (decision 12). |
| 32 | Leadership grant | **The player gets Leadership 1 once, when Gareth temporarily joins or at the first permanent recruit, whichever comes first.** An Outpost appointment remains another source of Leadership. |
| 33 | Asterisk workbench | **The player can use the Asterisk workbench for free basic personal crafting in the first loop.** The rental business (storage, hiring, automation) comes later. |
| 34 | Currency | **The currency is tallies, alongside barter, with a steady capped inflow of new tallies** (the cap in [36 — Economy and trade](research/36-economy-and-trade.md) of up to 20 tallies per settlement per day). Pair the inflow with tally sinks such as upkeep, fees and repairs to limit inflation. |
| 35 | NPC aging rate | **NPCs age 1 life-year every 7 in-game days**, on a separate life clock. The 56-day calendar year (decision 25) stays. |
| 36 | Gareth's village | **A splinter band of Red Gulch Barkcutters burned Gareth's village, Fenrahollow, after its residents refused a toll.** |
| 37 | Creature and mount slot | **One shared slot covers any travelling tamed creature or bought mount.** Only fighting creatures add to encounter difficulty. |
| 38 | New proficiencies | **Add three new proficiencies: Inscription** (rune carving), **Mining** (split from Stoneworking) and **Fishing** (split from Bushcraft). |
| 39 | Fines | **One fine unit equals 5 tallies**, and non-money penalties stay. |
| 40 | Build order after the first loop | **The build order after the first loop stays open** until the first-loop plan is done. It remains listed in §8. |
| 41 | Player character aging | **The player character ages at half the NPC rate: 1 life-year every 14 in-game days**, about 170 hours of play from young adult to old age. On death from old age, play continues as an heir from the player's family line (decision 27). A world setting can turn player aging off. |
| 42 | World setup screen | **Before a world is generated, a world setup screen in the style of *ARK* and *Conan Exiles* offers Story, Standard and Hardcore presets plus an Advanced tab of sliders.** Rule settings can be changed mid-game: XP, gathering, damage, raid frequency, the storyteller (decision 14), player aging on or off (decision 41), and permadeath. Structural settings are locked when the world is created: world seed, region count, NPC population scale and starting region. Every scale that affects performance or save size (NPC count, creature density, settlement limits) has hard caps sized for phone, Xbox and the save budget in [41 — Data schemas and save format](research/41-data-schemas-save-format.md). Start with a small set of settings and add more over time. |
| 43 | Universal tag system | **Everything in the game is categorized with tags.** This includes Paths, classes, professions, skills, items, materials, recipes, creatures, NPCs, structures, world objects such as pre-generated trees and rocks, biomes, regions, quests and status effects. There is one master tag registry, grouped into families, with stable IDs, and new tags are added only through it. Every tag must drive at least one rule (such as prerequisites, synergies, crafting inputs, spawning, AI preferences, damage or resistances) or support filtering and search. Decorative-only tags are not allowed. Type tags are stored once on the definition; only per-instance tags, such as a tree's age or mana-dense, are kept per object. See [45 — Universal tag registry](research/45-universal-tag-registry.md). |
| 44 | Direct-control hits | **When the player directly controls a character and the strike connects, it always hits.** The hit roll in [34 — Stats and combat formulas](research/34-stats-combat-formulas-balance.md) applies only to automatic or AI party fighting. |
| 45 | Mounted combat timing | **Mounted combat (phase F1) is built after the first loop is finished.** This sets the timing left open by decision 16. |
| 46 | First-loop party cap | **In the first loop the party holds at most 3 people plus 1 creature in the shared slot** (decision 37). |
| 47 | S7 review checkpoint | **The build pauses for a review checkpoint at the integrated playable slice (S7).** The owner playtests it on Android and Xbox before milestones M4–M9 proceed. |
| 48 | Plain element names | **Elements use plain names; the invented [doc 33](research/33-runes-rituals-magic-system.md) affinity names are rejected (2026-12-28).** The element list and its tiers come from [doc 50](research/50-elemental-taxonomy.md); the chart was approved in decision 49. |
| 49 | Element chart | **The element chart in [doc 50](research/50-elemental-taxonomy.md) is approved as proposed: 19 plain-named elements, 5 base (Fire, Water, Earth, Air, Kinetic), 8 advanced (Ice, Lightning, Steam, Nature, Metal, Sound, Light, Darkness) and 6 rare (Mind, Space, Time, Life, Death, Gravity).** There is no separate Concord element. The safety limits hold: Light and Darkness carry no moral meaning; Mind cannot control people or change recruitment; Space creates no long-distance teleport or fast travel; Time affects only a local action and cannot rewind saves, pause the game or change the calendar; Life follows the injury rules; Death is non-graphic. No element grants complete immunity. |
| 50 | First-loop elements | **The first loop uses only Fire, Water, Earth and Air.** The other 15 elements come later. |
| 51 | Magical Aptitude | **Magical Aptitude follows [doc 50 §4](research/50-elemental-taxonomy.md): each character with an aptitude has one specific innate element.** In the first loop Fire, Water, Earth and Air are 25% each, and the player may optionally choose one at creation. Later worlds with the full list use 80% base, 15% advanced and 5% rare, equally within each tier. Later, a character may gain one specialization into an advanced element containing its innate element after completing Runecaster, and may learn one additional element. Existing characters are never rerolled. |
| 52 | First-loop element interactions | **A few element interactions are in the first loop (2026-12-28).** The [first-loop spec §3.11](design/first-loop-spec.md#311-magic) defines four, using only the first-loop elements: Fire on a wet tile makes steam for 3 seconds that blocks sight; Air clears steam immediately; Water douses burning immediately; and two resistances to Fire damage (damage pair revised by the owner on 2026-12-28): Fire deals 20% less damage to a target on wet ground, and Earth smothers Fire, so a target protected by an Earth shield (Root Shield or another Earth protection effect) takes 20% less Fire damage while the shield lasts. In the first loop, these reductions do not stack beyond −20% in total. All other strengths, resistances and surface reactions stay deferred. |
| 53 | Healer visits and lasting injuries | **Four healer visits fully clear a lasting injury.** Medicine still clears it faster. This settles the question left by decision 31. |
| 54 | Mana-dense wood | **Rare mana-dense wood stays in the first loop.** It is worth 1.5× the base value of ordinary wood and extends Camp Ward from 5 to 8 minutes. |
| 55 | Undiscovered tags | **Where tags can still be learned, show one "Unknown" marker hinting that there is more to learn.** It reveals no hidden tag name or count. |
| 56 | Stealth | **Stealth is in the game: sightlines/vision cones, ambushing and being ambushed, a notice meter where NPCs investigate as it rises, and non-lethal takedowns** (owner, 2026-12-28). Core stealth is in the first loop per [doc 51](research/51-stealth-ambush-detection.md); the rest is phased later. |
| 57 | Quiet movement growth | **Quiet movement improves through a new Stealth proficiency and a dedicated stealth Profession Path, both available now** (owner, 2026-12-28; doc 51 §10 question 1, options B and D). The Stealth proficiency joins Inscription, Mining and Fishing (decision 38). Agility is the primary stat and Dexterity a lesser secondary factor. To limit first-loop scope, the first loop includes only the Path's entry tiers, Tiers I and II; its deeper tiers are deferred. The [first-loop spec §3.22](design/first-loop-spec.md#322-stealth-ambushes-and-knockouts) sets the practice sources, the scaling and a 70/30 Agility/Dexterity weighting. This replaces doc 51's proposal to reuse Tracking for quiet movement. |
| 58 | S7 stealth scope | **The S7 playable slice includes the opening stealth rescue and the optional road-ambush test** (owner, 2026-12-28; doc 51 §10 question 2, option A). This confirms the first-loop spec. |
| 59 | Calm road ambushes | **On Calm, a road ambush is a minor roadside warning with one Barkcutter** (owner, 2026-12-28; doc 51 §10 question 3, option A). This confirms the first-loop spec. |
| 60 | Carrying knocked-out people | **Carrying knocked-out people is in the first loop, for any adult the player can knock out** (owner, 2026-12-28; doc 51 §10 question 4, option C). In the first loop knockouts work only on hostile adults, so in practice this means hostiles; it expands automatically if knockouts of peaceful NPCs are added later. Carrying stays simple: pick up, move at reduced speed with no sprint or combat, and set down. The carried person wakes on the normal 60-second timer. No lethal actions. Hiding carried people in dedicated hide spots stays deferred. |
| 61 | Observer Perception | **How far NPCs and enemies detect depends on each observer's Perception** (owner, 2026-12-28). An observer's Perception was first read from its awareness value, K(WIS) + Observation − 1; decision 62 replaces that with the Perception stat, so Perception = K(PERCEPTION) + Observation − 1. At average Perception the sight cone reaches 8 tiles by day and 6 at night or in fog; it scales by up to about ±25% across the Perception range and never passes a maximum reach. Creatures show a Perception value on their compact card. The [first-loop spec §3.22](design/first-loop-spec.md#322-stealth-ambushes-and-knockouts) gives the numbers and the net detection formula. |
| 62 | Perception stat | **Perception is the 12th core stat, with stat ID PERCEPTION** (owner, 2026-12-28). It replaces the derived Perception of decision 61, so a person's Perception = K(PERCEPTION) + Observation − 1, and Observation stays a proficiency. Decision 61's limits stay: sight range changes by up to ±25% and never passes 12 tiles, and the seen-fill multiplier stays between 0.70 and 1.30. Perception also drives noticing road-ambush warning signs and other Observation checks, and spotting hidden things. On the creature compact card, the Dull, Ordinary, Sharp and Keen bands become values of PERCEPTION. Wisdom keeps healing, Mana regeneration, resistance to burning and poison, and reading tracks. The [first-loop spec §3.4](design/first-loop-spec.md#34-character-stats-proficiencies-and-skills) and [§3.22](design/first-loop-spec.md#322-stealth-ambushes-and-knockouts) give the details. This adds one stat to the 11 stats of the signed-off Path canon. |
| 63 | Xbox game menu button | **On Xbox, holding D-pad up for about 0.5 seconds opens the game menu, because Roblox reserves the Menu button** (owner, 2026-12-29). A tap on D-pad up still opens the pack. While a menu or the pack is open, D-pad up keeps moving the selection and never opens the game menu. The [first-loop spec §3.18](design/first-loop-spec.md#318-controls-and-ui) gives the bindings. |
| 64 | Time speed in combat | **When combat starts, time drops to 1×; the player may then raise the speed again during the fight** (owner, 2026-12-29). Combat no longer locks time at 1×. The [first-loop spec §3.2](design/first-loop-spec.md#32-time-seasons-and-weather) and [§3.10](design/first-loop-spec.md#310-on-foot-combat) give the rule. |
| 65 | Companion autonomy | **Party members the player is not controlling act on their own** (owner, 2026-12-29). In the field, each gets a behavior preset (Aggressive, Defensive, Support, Cautious or Stealthy) and up to 2 priority rules, such as healing any ally under 40% Health or attacking the leader's target. At settlements, an uncontrolled member follows a work-priority list that ranks jobs such as gather, craft, cook, guard, train and rest from 1 to 4, and a day schedule of work, free time and sleep across the 20-minute day. The setup screens must work well on phone and Xbox. The [first-loop spec §3.23](design/first-loop-spec.md#323-companion-autonomy) gives the rules. |
| 66 | Last-moment ambush check | **The 4-tile road ambush awareness check is difficulty 2 instead of 0** (owner, 2026-12-29), so ordinary characters can be caught off guard. |
| 67 | Skipping guidance | **Skip guidance hides tips only** (owner, 2026-12-29). The goal line, its direction and its distance stay visible. |
| 68 | Character creation | **Character creation is built now with stats and appearance, and traits come later, after progression (M1)** (owner, 2026-12-29). The screen comes right after world settings in the new-world flow and before the opening. Customisation stays slight and quick: a name, a few appearance picks on the character figure, first blocks and now the R15 rig of decision 69 (skin tone, hair or headwear shape and colour, outfit colours, a build preset) and the stat allocation. Randomize and Use defaults let players jump straight in, and creation should take under a minute on touch and Xbox. |
| 69 | Character rig and animation | **Every character uses the standard R15 rig layout with a low-poly stylized look** (owner, 2026-12-29). This covers the player, companions and NPCs, and humanoid enemies where sensible. The look comes from flat colours, Roblox PBR materials or SurfaceAppearance, Future lighting, and outlines and post effects tuned for phones. Full attack and skill animations come eventually. Until uploaded animations exist, attacks, skills, idle, walk, knockout and carry are animated in code by driving the R15 Motor6D joints from keyframe tables in shared data. A clip can later be swapped for an uploaded Animation asset with no gameplay change. See the [asset pipeline](design/asset-pipeline.md). |
| 70 | Our own meshes | **The "primitives only" rule is dropped for System Lands** (owner, 2026-12-29). We use our own meshes, made in Blender and uploaded to the owner's Roblox account through Open Cloud, so every asset ID is real and never invented. Asset IDs live in one manifest, `shared/data/assets.luau`. Every use of a mesh has a primitive fallback for when its ID is missing, so the game always runs. The owner reviews a preview of each batch before it is uploaded. The same day the owner added verified CC0 libraries, such as Quaternius and Kenney, as sources, with source, author, license, link and edits recorded for every asset. See the [asset pipeline](design/asset-pipeline.md). |
| 71 | Codex timing | **The codex is built inside the first vertical slice now, not after it** (owner, 2026-12-29). This amends the signed-off first-loop spec scope: the codex, with Lessons, Bestiary, Glossary, Lore and Learned Knowledge, ships in S7. See [research 52](research/52-codex-field-guide.md) and the [first-loop spec §3.24](design/first-loop-spec.md#324-codex). |
| 72 | Codex placement | **The codex is a sixth System menu tab** (owner, 2026-12-29). The System menu becomes Status, Paths, Journal, Map, Messages, Codex. The Field Guide content (lessons, bestiary, glossary, lore and learned knowledge) moves into the Codex tab, and the game menu's Field Guide entry opens the Codex tab. |
| 73 | Codex saving | **Codex knowledge is saved in a small optional block per world, only for facts not already saved** (owner, 2026-12-29). Research 52 proposed adding this block after the slice. Because decision 71 puts the codex in the slice, the save block ships in the slice too (lead resolution, 2026-12-29). The block is optional and omitted when empty, so older saves still load. |
| 74 | Bestiary unlock | **A bestiary entry unlocks through an Observation skill check** (owner, 2026-12-29), using the spec's existing Observation formula, K(PERCEPTION) + Observation − 1 ≥ difficulty. Gradual discovery still applies: the server sends only known facts, with one **Unknown** marker. |
| 75 | Lore reveal | **Each lore paragraph is revealed only when its own site, reading or story condition is met** (owner, 2026-12-29). Entering a location does not reveal its whole lore page, and lore that a character tells is not revealed before the story tells it. |

### Defaults to check in testing

These first-loop defaults were taken for the design; they are not separate owner decisions. Check and tune them in testing:
- **World scale:** 4 studs per tile, and Valewood is 20 × 12 cells.
- **Player lifespan:** the player starts at 24 and passes at 60, after 168 hours of play.
- **Race Level:** shown, with no rewards.
- **Devices and frame rate:** Android phone at 30 FPS and Xbox at 60 FPS.
- **Tree ages:** trees keep their seeded age, including after regrowth.
- **Stealth:** an 8-tile, 120° sight cone (6 tiles at night or in fog) at average Perception, notice thresholds of 20/60/100, a +20% ambush opener, a bloodless 60-second knockout, and carrying a knocked-out person at 1.5 tiles/s.

## 6. Relationship to existing canon

- Character progression stays on the [v1 Path System](research/01-unified-path-system.md). Paths cover Class, Profession, General, Solo, and Party progression, with proficiencies as the underlying action-growth tracks. There is no generic character level.
- **Rare Elite Class Paths have 5 Tiers; standard Elite Paths have 3 Tiers.** The dedicated Profession Path slot unlocks on completing, or reaching Tier 3 on, a Profession Path in a shared slot.
- Gareth Ashwood remains a temporary teammate in the tutorial and permanently joins only after his personal quest is fulfilled. The first adventuring loop should respect this rule.
- Construction, crafting, scheduling, and settlement growth must preserve the inherited invariants in [02 §1.1](research/02-portability-architecture.md#11-inherited-system-lands-invariants), including physical material accounting, individual inventories, stable string IDs, and seed-plus-delta saves.
- Leadership limits party size in the inherited design. The Leadership caps listed in [05 §3](research/05-original-system-lands-audit.md#3-runtime-registry-prototype-baselines) are prototype baselines, not final values.

## 7. Known risks

| Risk | Concern | Planned response |
| --- | --- | --- |
| **NPC count and pathfinding on Roblox servers** | A kingdom with several settlements, full of scheduled NPCs, can exceed what Roblox server NPC counts and pathfinding can support. | Plan for **off-screen / abstract simulation** of distant NPCs and settlements, showing full detail only near the player. This extends the off-chunk abstract simulation described in [04 — Roblox technical research](research/04-roblox-camera-controls-streaming.md) and must still preserve physical material accounting. |
| **Cost of simulating every NPC life** | Fully simulating every NPC's life is too heavy for Roblox phones and exceeds DataStore limits. | Generate each NPC's history and Paths from a seed when the player first meets or inspects that NPC. Keep detailed updates only for NPCs near the player or relevant to the player. Give distant NPCs occasional abstract life events (death, job loss, marriage, raids) that can change whether they can be recruited. Use the tiered simulation in [12 — NPC and party AI off-screen simulation](research/12-npc-party-ai-offscreen-simulation.md), building on [15 — Companions, recruitment, and relationships](research/15-companions-recruitment-relationships.md). This is a technical proposal, not a separate owner decision. |
| **Phone and Xbox performance** | A large open world, three camera views, top-down troop controls, and busy settlements put pressure on memory, frame rate, and readability, especially on phones. | Design and verify the controls and performance on real phones and Xbox, not only in headless tests. |
| **Overall scope** | The full vision combines adventuring, crime, businesses, and colonies growing into kingdoms, which is far more than one first release can deliver. | **Ship one loop first:** adventuring with a small party. Add the other play styles afterward. |

## 8. Open questions

These have not been decided by the owner:

- How party size grows after the first loop toward larger parties and a guild. Decision 46 caps the first loop at 3 people plus 1 creature.
- How far automatic troop actions go, and what happens when a planned set of orders ends or the situation changes.
- Who controls the pause if a private server has more than one human player.
- How crime witnesses and rumors spread, and how notoriety, factions, and consequences are represented.
- Whether later phases add lethal takedowns or knockouts of peaceful NPCs ([doc 51](research/51-stealth-ambush-detection.md)). Carrying knocked-out people is in the first loop (decision 60).
- The intermediate stages between a campsite and a kingdom, and how multiple settlements under one kingdom are managed.
- The order in which banditry, non-combat businesses, and colony management are added after the first loop. Decision 40 keeps this open until the first-loop plan is done.
