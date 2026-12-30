# System Lands: Game Design Outline (v1)

**Scope:** System Lands (RBX) only.
**Status:** A combined outline of the owner's vision and decisions 1–75 in [docs/vision.md](vision.md), the original *System Lands: New Frontier* lore, and the pre-build research in [docs/research/](research/). It adds no new canon. Anything taken from a research report stays a **proposal** until the owner signs it off. Where this outline and [docs/vision.md](vision.md) differ, the vision wins.

This outline puts the whole design in one place. Follow the links for the detail.

## At a glance

- **Genre.** Freedom-first, region-based, open-world 3D LitRPG fantasy.
- **Platform.** Roblox, mobile and Xbox first, PC later. System data and rules stay engine-agnostic for a possible later port ([02 — Portability architecture](research/02-portability-architecture.md)).
- **Audience.** 13+, alcohol-free.
- **Look.** Low-poly stylized art. Characters share the standard R15 rig, animated in code until uploaded animations exist (decision 69). Our own Blender meshes, uploaded to the owner's account, replace primitives over time, and primitives remain the fallback (decision 70). See the [asset pipeline](design/asset-pipeline.md).
- **Freedom.** The player chooses how to live: adventurer, bandit, craftsperson, merchant, or leader of a settlement that grows into a kingdom. These are examples, not limits.
- **World.** The original *System Lands: New Frontier* lore, set on the frontier continent (outsiders call it "rediscovered").

## 1. Premise and lore

- **Setting.** A rediscovered frontier continent, populated by small settlements, Guild expeditions, refugees, factions and native peoples. Other continents and ocean travel come later as expansions (see §2). Proposed: "rediscovered" is the outsiders' term for the continent, since native peoples already live there, and native dialogue can challenge it ([32](research/32-lore-bible-history-timeline.md)). Some native communities partly descend from Concord survivors, and others never had Concord ties; no culture is defined only by that descent (decision 29).
- **The Lost Concord.** A lost civilization that mastered the complementary arts of Runes and Rituals, helped by widespread education and unusually broad magical aptitude. It was specialized rather than advanced in everything.
- **The Threshold Trial.** The Concord attempted a continent-scale Threshold Trial that used the land itself as a runic ritual structure for large-scale teleportation. It failed catastrophically and left corruption, glitches and anomalies across the continent. Threshold Trials test readiness for what lies beyond the current stage, including possible settlement-tier gates. They act as gates only where the current design already names one and add no new Path or character locks (proposed wording).
- **The Great System.** Inhabitants know that status screens, stats, proficiencies, skills, classes and professions exist. It measures capability, not morality or legitimacy. Its nature and purpose stay a mystery: no creator or purpose is canon unless the owner approves one.
- **The player: the Lost Wanderer.** A Concord-era person displaced forward in time by the failed Trial, who wakes with amnesia at the **Awakening Clearing** in Valewood. Character creation: free visual customization, all 12 stats start at 5 with 10 free points, 3 innate-trait rerolls, and exactly one guaranteed innate Magical Aptitude.
- **Opening.**
  1. Wake at the Awakening Clearing; learn gathering, primitive crafting, Observation and System recognition without forcing the player's choices.
  2. Rescue **Gareth Ashwood**, a hunter held captive, a survivor of a razed village. The village is **Fenrahollow**, burned by a splinter band of Red Gulch Barkcutters after its residents refused a toll (decision 36).
  3. Travel to the **ruined village**, where carriage-wheel tracks and footprints lead east.
  4. Follow the tracks to **Asterisk**, a newly founded Adventurers' Guild Outpost still under construction. The **Asterisk Survey Guild** is a separate partner guild that shares this outpost and has its own standing (decision 28).
  - Gareth is a temporary teammate in the tutorial and joins permanently only after his personal quest, **Home Again**, is fulfilled. The opening is a skippable guided tutorial (decision 17).
- Sources: [05 — Original System Lands audit](research/05-original-system-lands-audit.md), [24 — Onboarding on phone and Xbox](research/24-onboarding-phone-xbox.md).

## 2. The continent

**Structure.** World → Region → Local Cell → Tile. Cells are square, 32×32 tiles. Macro geography is fixed; cell content is semi-procedural and constrained by neighbouring regions. Regions connect by roads, rivers, bridges and fords, marked in the world by terrain changes and landmarks rather than loading screens. See [11 — Region structure and streaming](research/11-region-world-streaming.md).

**Soft danger gates.** Regions use soft gates based on danger and terrain, not hard locks (decision 9). Territory ownership does not lock regions either.

**Time and climate.** All regions share one clock and calendar (decision 25). Each region maps the shared date to its own climate profile: temperate, cold, marsh or dry. See [29 — Seasons, weather and day/night](research/29-seasons-weather-day-night.md). The 56-day year and its four 14-day seasons run from the first loop.

**Known places and factions.**

| Place | What it is | Faction |
| --- | --- | --- |
| **Valewood** | Starter coastal forest region; the Awakening Clearing, the ruined village and Asterisk. Ancient Forest is a rare forest variant found in pockets, not a separate region. | **Asterisk Survey Guild**, **Valewood Hearth Council** |
| **Red Gulch** (northern Valewood) | Bandit country | **Red Gulch Barkcutters**, outlaws who collect tolls and take cargo |
| **Southern merchant towns** | Trade towns south of Valewood | **Southmere Compact**, a league of merchant towns |
| **Hollenreach** | Realm neighbouring Valewood to the east, competing with Southmere over a border ford | **March of Hollenreach** |

The **Lantern Keepers**, a small guild that studies Lost Concord ruins, can appear later through exploration. Factions above come from the proposals in [22 — Factions, diplomacy and territory](research/22-factions-diplomacy-territory.md).

**Proposed biomes, pending the region atlas.** The original lore names climate types and says volcanic terrain is relatively uncommon, but it does not name further regions. The following are **proposed, pending the region atlas**:
- cold highlands
- marshes
- dry badlands
- rare volcanic land

**Anomaly zones and Concord ruins.** Anomalies vary in size. Some are temporary and clear on their own; others persist or expand if neglected. Even after an anomaly closes, changed plants, creatures or resources can keep a place interesting. Concord ruins and dungeons are where Lost Concord history is pieced together. See [17 — Exploration, ruins and dungeons](research/17-exploration-ruins-dungeons-discoveries.md). Proposed definitions of corruption, glitches and anomalies are in [32](research/32-lore-bible-history-timeline.md).

**Later expansions.** Other continents, ocean travel, and the longer arc toward worlds and dimensions are deferred.

## 3. The player and the System

- **Paths** are the progression layer: Class Paths, Profession Paths, and General, Solo and Party Paths, with proficiencies as the underlying action-growth tracks. There is no generic character level. See [01 — Unified Path System (v1 canon)](research/01-unified-path-system.md).
- **Everyday Profession Paths** such as farming and trading exist alongside adventuring Paths (decision 23).
- **Proficiencies.** Three new proficiencies are added: Inscription for rune carving, Mining (split from Stoneworking) and Fishing (split from Bushcraft) (decision 38).
- **Leadership.** The player gets Leadership 1 once, when Gareth temporarily joins or at the first permanent recruit, whichever comes first. An Outpost appointment remains another source (decision 32).
- **Party size.** In the first loop the party holds up to 3 people plus 1 creature in the shared slot (decision 46).
- **Tags.** Everything in the game, from Paths and items to creatures, quests and individual trees, is categorized with tags from one shared registry. Tags drive rules or filters, and type tags are stored once per definition (decision 43). See [45 — Universal tag registry](research/45-universal-tag-registry.md).
- **Elements.** Elements use plain names. The invented affinity names from the earlier magic research are rejected (decision 48). The owner approved the 19 elements in [50 — Elemental taxonomy](research/50-elemental-taxonomy.md): 5 base, 8 advanced and 6 rare, with no separate Concord element and with that document's safety limits (decision 49). The first loop uses only Fire, Water, Earth and Air (decision 50) and four element interactions (decision 52). Each character with a Magical Aptitude has one specific innate element; later, a character may gain one specialization after Runecaster and learn one additional element (decision 51).
- **Codex.** The first slice includes a codex as a sixth System menu tab (Status, Paths, Journal, Map, Messages, Codex), holding lessons, bestiary, glossary, lore and learned knowledge. The game menu's Field Guide entry opens it. It saves a small optional block per world, bestiary entries unlock through an Observation check, lore paragraphs reveal one condition at a time, and gradual discovery still applies (decisions 71–75). See [52 — Codex: extend the Field Guide](research/52-codex-field-guide.md).
- **Tag discovery and mana-dense wood.** Where tags can still be learned, one "Unknown" marker hints that there is more to learn (decision 55). Rare mana-dense wood is in the first loop: it is worth 1.5× and extends Camp Ward to 8 minutes (decision 54).
- **Elite tiers.** Standard Elite Paths have 3 tiers; rare Elite Paths have 5 tiers.
- **Titles** all grant small, situational bonuses (decision 6). See [16 — Great System UI, titles and quests](research/16-great-system-ui-titles-quests.md).
- **Views.** First-person and third-person give direct control of one character. Top-down is for commanding the party. Switching to top-down does not pause by itself; the game pauses only when the player presses pause (decision 5), and while paused the player plans the party's moves. Combat is real-time with tactical pause. See [06 — Camera and controls UX](research/06-camera-controls-ux.md), [10 — Top-down pause planning](research/10-topdown-pause-planning-ux.md) and [20 — Party tactical combat](research/20-party-tactical-combat.md). Proposed: auto-pause assists are off by default, except the optional auto-pause in the opening's first fights (decision 17).
- **Hits.** A strike that connects while the player directly controls a character always hits. The hit roll applies only to automatic or AI party fighting (decision 44).
- **Stealth.** The game has sightlines and vision cones, ambushing and being ambushed, a notice meter that brings NPCs to investigate, and non-lethal takedowns. Core stealth is in the first loop and the rest comes later (decision 56). Quiet movement grows through a new Stealth proficiency and the entry tiers of a dedicated stealth Profession Path, weighted to Agility with Dexterity secondary (decision 57). The S7 slice holds the stealth rescue and an optional road-ambush test (decision 58), and Calm uses a minor roadside warning with one Barkcutter (decision 59). Knocked-out adults can be carried in the first loop (decision 60). Each observer's sight range scales with its Perception (decision 61). Perception is the 12th core stat, PERCEPTION, and a person's Perception = K(PERCEPTION) + Observation − 1; it also drives noticing road-ambush warning signs, other Observation checks and spotting hidden things, while Wisdom keeps healing, Mana regeneration, resistances and reading tracks (decision 62). See [51 — Stealth, sightlines, ambushes, detection and non-lethal takedowns](research/51-stealth-ambush-detection.md).
- **Sessions.** Solo / private-server only at first (decision 1). Three world save slots per player; characters and items never move between worlds (decision 13).
- **World setup.** Before a world is generated, a world setup screen in the style of *ARK* and *Conan Exiles* offers Story, Standard and Hardcore presets plus an Advanced tab of sliders (decision 42). Rule settings can be changed mid-game: XP, gathering, damage, raid frequency, the storyteller (decision 14), player aging on or off (decision 41) and permadeath. Structural settings are locked at creation: world seed, region count, NPC population scale and starting region. Scales that affect performance or save size, such as NPC count, creature density and settlement limits, have hard caps sized for phone, Xbox and the save budget. The game starts with a small set of settings and adds more over time.
- **Player aging.** The player character ages at half the NPC rate, 1 life-year every 14 in-game days, about 170 hours of play from young adult to old age. On death from old age, play continues as an heir from the player's family line (decision 27). A world setting can turn player aging off (decision 41).

## 4. The living world

- **NPC status and lives.** Every NPC and character has its own LitRPG status menu and a simulated life, outlined by the Paths they have taken and completed (decision 10). On first inspection the player sees basic status; more of an NPC's Paths and history are revealed as the player gets to know them (decision 19).
- **Births and aging.** NPCs are born and age from the start (decision 22). Births and aging run in coarse, low-cost ticks, especially for off-screen NPCs. NPCs age 1 life-year every 7 in-game days on a separate life clock; the 56-day calendar year stays (decision 35).
- **Family lines, clans and houses.** Part of the game from the start (decision 27). NPCs and the player can form families and households, and lineage is tracked across generations in compact records. Clans and houses, from common households to noble houses, act as social and political groups with names, heads, standing and ties to factions. The player can join or found a clan or house. Romance and marriage stay non-explicit and suitable for 13+.
- **Recruitment.** The player starts solo and recruits a first companion early (decision 3). In most viable cases NPCs can be recruited in varying ways, depending on their circumstances (decision 10).
  - Reformed bandits can be recruited (decision 20).
  - Harm the player secretly causes can make an NPC easier to recruit, as long as the NPC never finds out. There is always a chance of discovery, and discovery has lasting consequences (hostility, notoriety, a broken relationship), with no graphic depiction (decision 21).
  - See [15 — Companions and recruitment](research/15-companions-recruitment-relationships.md) and [27 — NPC lives, status and recruitment](research/27-npc-lives-status-recruitment.md).
- **Defeat and injuries.** Companion defeat is recoverable by default (decision 4). Lasting injuries always exist, but medicine can heal them (decision 12). Lasting injuries can be fully healed by medicine; four healer visits fully clear them, medicine clears them faster, and braces lessen their penalty (decisions 31 and 53).
- **Money and crafting.** The currency is tallies, alongside barter, with a steady capped inflow of new tallies (up to 20 per settlement per day) balanced by tally sinks such as upkeep, fees and repairs (decision 34). One fine unit equals 5 tallies, and non-money penalties stay (decision 39). The Asterisk workbench is free for basic personal crafting in the first loop; the rental business comes later (decision 33). Ritual materials are consumed once a Ritual starts, with no refund if it is interrupted; cancelling before the start keeps them (decision 30). See [36 — Economy and trade](research/36-economy-and-trade.md) and [33 — Runes, Rituals and magic](research/33-runes-rituals-magic-system.md).
- **Factions** remember what the player does and respond through standing. See [22 — Factions, diplomacy and territory](research/22-factions-diplomacy-territory.md).
- **Storyteller.** Patterned event pacing with Calm, Standard and Eventful settings (decision 14). Authored stories are mixed with quests generated from real world events (decision 8). See [23 — Living world and storyteller](research/23-living-world-storyteller-events.md).
- **Creatures.** Every creature has a compact status card; tamed creatures get a fuller card (decision 24). One shared slot covers any travelling tamed creature or bought mount, and only fighting creatures add to encounter difficulty (decision 37). See [28 — Creatures, ecosystems and taming](research/28-creatures-ecosystems-taming.md).
- **Seasons.** A day lasts 20 real minutes and a year is 56 days, with four seasons of 14 days each (decision 25). Weather changes with the seasons and the region's climate.
- **Simulation cost.** Distant NPCs and families are simulated abstractly, and histories are generated from seeds when first needed. See [12 — NPC and off-screen simulation](research/12-npc-party-ai-offscreen-simulation.md) and [21 — World persistence](research/21-world-persistence-datastores.md).

## 5. Play styles

Progression adds options rather than replacing earlier ones, and founding a settlement stays optional.

- **Adventuring.** Solo, with a small party, or later with a guild. Quests, exploration, Concord ruins and dungeons. Mounted combat is included from the start but built after on-foot party combat is solid (decision 16), once the first loop is finished (decision 45). No fast travel at first; paid carriages come later (decision 15). See [09 — Party adventuring core loop](research/09-party-adventuring-core-loop.md), [17 — Exploration](research/17-exploration-ruins-dungeons-discoveries.md), [18 — Light survival and camping](research/18-light-survival-camping-wounds.md) and [26 — Mounts, caravans and travel](research/26-mounts-caravans-travel-logistics.md).
- **Banditry and justice.** Crimes and raids on caravans or settlements. Notoriety grows only if word of the crime spreads. Guards, fines, hearings and jail follow; if the leader is jailed, the player can switch to a free companion (decision 18). See [13 — Banditry, crime and notoriety](research/13-banditry-crime-notoriety.md) and [25 — Law, justice, guards and trials](research/25-law-justice-guards-trials.md).
- **Craft houses and merchant guilds.** Businesses in NPC settlements or the player's own, run directly or automated with *RimWorld*-like scheduling. Businesses stop while the player is offline (decision 7). See [14 — Craft houses and merchant guilds](research/14-craft-houses-merchant-guilds.md).
- **Colonies.** From a campsite to a village, a town, and eventually a kingdom with several settlements. Proposed stages are in [19 — Colony growth](research/19-colony-campsite-to-kingdom.md).
  - Defense: walls, garrisons and raids. The player gets a warning before a raid, then it resolves off-screen if they don't return (decision 11).
  - From a raid warning, the player can remotely pick a colony defense preset (decision 26).
  - See [30 — Colony defense](research/30-colony-defense-walls-garrisons-sieges.md).

## 6. Build order

The detailed plan for the first step is the [first-loop design spec](design/first-loop-spec.md), which the owner signed off on 2026-12-29. Partway through, the owner playtests the integrated slice (S7) on Android and Xbox before the remaining milestones proceed (decision 47).

1. **Valewood opening and small-party adventuring.** The first loop to build (decision 2): the Lost Wanderer opening through Asterisk, plus adventuring with a small party of up to 3 people and 1 creature (decision 46), with core stealth (decisions 56–61). Mounted combat follows once this loop is finished (decision 45).
2. **Banditry and businesses.** Banditry and justice, then craft houses and merchant guilds.
3. **Colonies.** Campsite to kingdom, with defense.
4. **More regions.** The rest of the frontier continent, using the region atlas once it is approved.
5. **Other continents.** Ocean travel and other continents, as expansions.

This order after the first loop is **provisional**. Decision 40 keeps the build order after the first loop open until the first-loop plan is done, and it is still listed as an open question in [vision §8](vision.md#8-open-questions).

## 7. Overrides of the original design

- **Decision 22** (NPCs are born and age from the start) and **decision 27** (family lines, clans and houses from the start) override the original audit, which deferred full generational life simulation, romance, marriage, children and bloodlines. The owner's decisions are canon.
- Decision 25 replaces the earlier proposed 28-day year with the 56-day year.
- Decision 44 replaces the hit roll for connected strikes under direct control.
- Decision 62 adds Perception (PERCEPTION) as the 12th core stat, extending the 11 stats of the original design and the signed-off Path canon.
- Decision 70 replaces the "Roblox primitives only" guidance in several research reports. Those reports are kept as written; primitives are now the fallback.
- The original audit flags a story conflict over whether Gareth becomes a permanent companion. The vision settles it: he is temporary in the tutorial and joins permanently only after **Home Again**.

The applied cross-document corrections, including those from owner decisions 28–41, are listed in the [audit resolution log](research/44a-audit-resolutions.md).

## 8. Where each owner decision appears

| # | Topic | Outline section |
| --- | --- | --- |
| 1 | Solo / private-server only at first | §3 |
| 2 | First loop: small-party adventuring | §6 |
| 3 | Start solo, recruit a first companion early | §4 |
| 4 | Defeat is recoverable by default | §4 |
| 5 | Top-down does not pause by itself | §3 |
| 6 | Titles grant small bonuses | §3 |
| 7 | Businesses stop while offline | §5 |
| 8 | Authored stories mixed with generated quests | §4 |
| 9 | Soft region gates | §2 |
| 10 | NPC status menus, simulated lives, recruitment | §4 |
| 11 | Raid warning, then off-screen resolution | §5 |
| 12 | Lasting injuries, healable with medicine | §4 |
| 13 | Three world save slots | §3 |
| 14 | Storyteller with Calm, Standard, Eventful | §4 |
| 15 | No fast travel at first | §5 |
| 16 | Mounted combat from the start, built later | §5 |
| 17 | Skippable guided opening | §1 |
| 18 | Switch to a free companion if the leader is jailed | §5 |
| 19 | Basic status on first inspection | §4 |
| 20 | Reformed bandits can be recruited | §4 |
| 21 | Secretly caused harm, with a chance of discovery | §4 |
| 22 | Births and aging from the start | §4, §7 |
| 23 | Everyday Profession Paths | §3 |
| 24 | Compact creature cards, fuller for tamed creatures | §4 |
| 25 | 20-minute day, 56-day year | §2, §4 |
| 26 | Remote defense preset from a raid warning | §5 |
| 27 | Family lines, clans and houses from the start | §4, §7 |
| 28 | Survey Guild is a separate partner guild sharing Asterisk | §1 |
| 29 | Some native communities partly descend from Concord survivors | §1 |
| 30 | Ritual materials consumed at start, no refund if interrupted | §4 |
| 31 | Lasting injuries healed by medicine; healer visits and braces help | §4 |
| 32 | Leadership 1 when Gareth joins or at the first permanent recruit | §3 |
| 33 | Free basic crafting at the Asterisk workbench | §4 |
| 34 | Tallies plus barter, with capped inflow and sinks | §4 |
| 35 | NPCs age 1 life-year every 7 in-game days | §4 |
| 36 | A splinter Barkcutter band burned Fenrahollow | §1 |
| 37 | One shared slot for a travelling creature or mount | §4 |
| 38 | Inscription, Mining and Fishing proficiencies | §3 |
| 39 | One fine unit equals 5 tallies | §4 |
| 40 | Build order after the first loop stays open | §6 |
| 41 | Player ages at half the NPC rate; heir continues; world setting | §3 |
| 42 | World setup screen with presets and an Advanced tab | §3 |
| 43 | Universal tag system with one registry | §3 |
| 44 | Connected direct-control strikes always hit | §3 |
| 45 | Mounted combat after the first loop | §5, §6 |
| 46 | First-loop party: 3 people plus 1 creature | §3, §6 |
| 47 | Owner review checkpoint at the S7 slice | §6 |
| 48 | Plain element names | §3 |
| 49 | Approved 19-element chart and safety limits | §3 |
| 50 | First-loop elements: Fire, Water, Earth, Air | §3 |
| 51 | One specific innate element; later specialization and learning | §3 |
| 52 | Four element interactions in the first loop | §3 |
| 53 | Four healer visits clear a lasting injury | §4 |
| 54 | Rare mana-dense wood in the first loop | §3 |
| 55 | One Unknown marker for undiscovered tags | §3 |
| 56 | Stealth, with the core in the first loop | §3, §6 |
| 57 | New Stealth proficiency and stealth Profession Path; Agility primary, Dexterity secondary | §3, §6 |
| 58 | S7 slice: stealth rescue plus optional road-ambush test | §6 |
| 59 | Calm: minor roadside warning with one Barkcutter | §3 |
| 60 | Carrying knocked-out adults in the first loop | §3 |
| 61 | Observer sight range scales with Perception | §3 |
| 62 | Perception is the 12th core stat (PERCEPTION) | §1, §3, §7 |
| 69 | R15 rig, low-poly stylized look, code-driven animation first | At a glance |
| 70 | Our own uploaded meshes, with primitive fallbacks | At a glance, §7 |
| 71 | Codex built inside the first vertical slice | §3, §6 |
| 72 | Codex as a sixth System menu tab | §3 |
| 73 | Small optional codex save block per world, in the slice | §3 |
| 74 | Bestiary entry unlocks through an Observation check | §3 |
| 75 | Lore paragraphs reveal one condition at a time | §3 |

Full wording: [vision §5](vision.md#5-decisions--owner-2026-12-28).
