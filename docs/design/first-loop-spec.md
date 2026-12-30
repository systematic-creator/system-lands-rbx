# System Lands: First-Loop Design Spec

**Status:** Spec signed off by owner 2026-12-29. Building may proceed in the order given in §6.
**Scope:** The first playable loop of System Lands (RBX): the Valewood opening and small-party adventuring on foot.

## Reading guide

A short summary for reading on a phone. This spec was signed off on 2026-12-29.

**The loop.** You wake in Valewood as the Lost Wanderer, with no memory. A skippable 15–20 minute opening takes you from rescuing Gareth, through Fenrahollow, to the Asterisk outpost. After that, each outing is: prepare, travel, explore, gather, fight, sneak, ambush or avoid, haul your goods home, rest, then trade, craft and turn in quests. See [goals and scope](#1-goals-and-scope), [the loops](#2-the-loops) and [the opening](#37-opening-and-guidance).

**The systems.**
- **World and saves:** play solo, choose presets and rules before creating a world, and keep up to 3 separate worlds. [World setup](#31-session-mode-and-world-setup), [time and weather](#32-time-seasons-and-weather), [exploration](#33-world-movement-and-discovery), [saves](#317-saves).
- **Growth:** practice actions to grow Paths; there is no generic character level. There are 12 core stats, including Perception, which decides how well you and others notice things. [Character](#34-character-stats-proficiencies-and-skills), [Paths](#35-paths-and-classes), [quests](#36-titles-notices-and-quests).
- **Party and combat:** up to 3 people and 1 creature. Fight in first or third person, or command from above and pause to plan. Companions you aren't controlling follow a behavior preset and up to two rules, and can keep a work list and schedule at settlements. [Party and cameras](#38-party-cameras-and-commands), [companion autonomy](#323-companion-autonomy), [combat](#310-on-foot-combat), [creatures](#316-creatures).
- **Stealth:** watch enemy vision cones from above and keep their notice meter low. Pause to plan an ambush, watch for Barkcutter ambushes on the road, and knock hostile people out instead of fighting, and carry a knocked-out person away. Quiet movement grows a new Stealth proficiency and the first two tiers of a stealth Profession Path. [Stealth](#322-stealth-ambushes-and-knockouts).
- **Magic:** you are born with one element. This loop has Fire, Water, Earth and Air, with four simple interactions, plus Runes and Rituals. [Magic](#311-magic).
- **Survival and trade:** manage hunger, fatigue and injuries; gather, craft, and trade with tallies or barter. [Survival](#312-survival-camp-and-injuries), [crafting](#313-gathering-crafting-and-building), [economy](#314-economy).
- **Living world:** NPCs have jobs, families and ages; you can recruit them, form a family and, much later, continue as an heir. [NPCs and families](#39-npc-lives-recruitment-and-families), [factions and crime](#315-factions-storyteller-and-basic-crime).
- **Tags and interface:** everything has tags from one shared list, discovered gradually. Controls are built for phone and Xbox. [Tags](#321-tags), [controls](#318-controls-and-ui), [accessibility](#319-accessibility), [presentation](#320-presentation-and-audio).
- **Codex:** a sixth System menu tab holds lessons, bestiary, glossary, lore and learned knowledge, inside the first slice. [Codex](#324-codex).
- **More detail:** [content list](#4-content) and [technical setup](#5-technical-architecture).

**The milestones.**
- **S0–S6:** small tests of setup, cameras, saves, world streaming, combat and detection, interface and off-screen NPC lives.
- **M1–M3:** progression, survival and crafting, then the opening with stealth, ambush planning and knockouts.
- **S7:** a playable slice, with the stealth rescue, an optional road-ambush test and the Codex tab (D71). The build stops here so you can playtest on Android and Xbox.
- **M4–M9:** trade, factions and road ambushes, families, creatures and magic, the rest of the content, polish, and the finished loop.
- **F1:** mounted combat, after the first loop.

See [milestones](#61-milestones), [build backlog](#62-build-backlog), [risks](#71-risks), [testing defaults](#72-open-questions-and-testing-defaults) and [decision cross-check](#8-decision-cross-check).

## 0. How to read this spec

**Precedence.** Owner decisions 1–75 in [vision §5](../vision.md) win, then the signed-off [Path canon](../research/01-unified-path-system.md) and the invariants in doc 02 §1.1, then this spec (signed off 2026-12-29), then the [outline](../outline.md) and research docs. Resolutions come from the [audit](../research/44-cross-document-consistency-audit.md) and its [resolution log](../research/44a-audit-resolutions.md).

**Notation.**
- **D12** means owner decision 12. **R45** is the [universal tag registry](../research/45-universal-tag-registry.md). **R18** means research doc 18. **R46–R49** are the tag research reports and **R50** is the [elemental taxonomy](../research/50-elemental-taxonomy.md). **R51** is the [stealth research](../research/51-stealth-ambush-detection.md). **R52** is the [codex research](../research/52-codex-field-guide.md), whose proposals the owner settled in D71–D75. **A11** or **C06** means an audit entry.
- Every number is a **tunable default** stored in a data table, unless it is tagged **[fixed]**. Fixed values come from an owner decision, signed-off canon, or an invariant, and builders must not tune them.
- **(new)** marks a value or rule this spec sets because no source gave one. Signing off this spec adopts those, along with the research values it selects.
- Time is simulation time at 1× unless marked real time. Distance is in tiles (1 tile = 4 studs).
- Round to the nearest whole number with halves upward unless a rule says otherwise.
- Anything a source doc leaves for later, or that this spec does not include, is out of scope. Section 1.5 lists the exclusions.

**Content rules.** 13+ and alcohol-free. Injuries, harm and hunting are non-graphic. Romance is non-explicit. Use original names. Characters use the R15 rig (D69). Build the world from our own uploaded meshes, with Roblox primitives as the fallback, and built-in UI (D70, §3.20). Leave audio and other asset IDs blank until a reviewed asset is chosen. Nothing in this loop is sold for Robux.

## 1. Goals and scope

### 1.1 Player fantasy
You are the Lost Wanderer, a person from the age of the Lost Concord thrown forward in time by the failed continent-scale Threshold Trial. You wake in Valewood with no memory. The Great System records what you do and rewards practice with Paths. Alone at first, you help a captured hunter, earn the trust of a few companions, and choose how to live among ruins, farms and a half-built Guild Outpost. The people around you have families, jobs and histories of their own.

### 1.2 Goals
1. Prove that three camera views and real-time combat with tactical pause work well on a phone and on Xbox.
2. Make small-party adventuring satisfying: prepare, travel, explore, fight, sneak, ambush or avoid, haul, rest, return.
3. Show visible Path growth in every session.
4. Show a living world at small scale: inspectable NPCs, families, three factions, trade and world events.
5. Lay foundations (core simulation, shared tags, saves, lineage, rider and mount fields) that later play styles extend without rewriting.

### 1.3 Session lengths
| Span | Target at 1× |
| --- | --- |
| Short outing (one errand or fight) | 5–10 minutes (new) |
| First session, Awakening Clearing to Asterisk | 15–20 minutes (R24) |
| Typical session | 20–40 minutes, one or two days (new) |
| Home Again complete, normal pace | 2–3 hours (new) |
| First Class Tier I (20 Insight) | about 1.5–3 hours (new) |
| All authored content | 5–8 hours (new) |
| Sandbox play after that | Open-ended |

### 1.4 Success criteria
The loop is complete when all of these hold on both an Android phone and Xbox:
1. A new player reaches Asterisk in about 15–20 minutes and can recruit a first permanent companion within 30 minutes.
2. Testers can plan while paused, switch views, hand over an item, and explain how Paths grow and why Gareth is temporary (R24 §6).
3. Every authored quest works solo and without any particular affinity, and every authored fight has a non-combat alternative.
4. Home Again can be finished with either ending. Three hostile encounters across two or three party members are winnable.
5. A scripted long run gains Class Tier I, unlocks the Profession slot, and gains 8–12 USP after about four completed Basic Paths.
6. Saves survive 20 save-and-load cycles and 10 interrupted saves, with no lost or duplicated items or tallies.
7. The performance and save budgets in §5 hold during a 15-minute session.
8. Every content definition passes tag validation, and every requirement in the decision cross-check (§8) passes.
9. A player can sneak past, knock out, carry or ambush a hostile person and can spot or withstand a road ambush, using only touch or only a controller (§3.22).

### 1.5 Scope
**In:** one human player per world on a solo or private server (D1); Valewood only; the skippable opening (D17); a party of 1–3 people plus 1 creature in the shared slot (D46); on-foot combat, where a connected strike under direct control always hits (D44); core stealth with sightlines, a notice meter, ambushes both ways and knockouts (D56), a Stealth proficiency and the entry tiers of a stealth Profession Path (D57), carrying knocked-out hostile adults (D60), and sight range scaled by each observer's Perception (D61), which is the 12th core stat, PERCEPTION (D62); the shared tag registry (D43); basic magic with the plain-named elements Fire, Water, Earth and Air only (D48–D51), and four element interactions (D52); Basic Paths and Basic Class Paths; gathering, crafting and light construction; light survival and lasting injuries; tallies and barter; three factions and basic theft; NPC lives, births, aging and families; creatures with simple taming; day, night, seasons and light weather; discovery and one short vault; world setup; three save slots; touch and controller input; accessibility basics; the codex as a sixth System menu tab, with its small optional save block (D71–D75, §3.24).

**Immediately next:** F1, the mounted phase, built after the first loop is finished (D16, D45, A33, A34) and described in §6.

**Out of the first loop:**
- Banditry as a play style, caravan and settlement raids, assault on peaceful NPCs, lethal killing of people, bounties, trials, jail and playing a companion while jailed (D18), fences, disguises.
- Later stealth (D56, R51): lethal takedowns, knocking out peaceful NPCs and the assault and killing penalties that go with them, hiding knocked-out people in dedicated hide spots, disguises, height bonuses, quiet clothing, traps and other distractions, rain muffling noise, mounted ambushes (after F1), ambushing caravans as a player crime and ambushes in other regions, wider rumor networks, and Tiers III–V of the stealth Profession Path (D57).
- Craft houses, merchant guilds, the Asterisk rental business and its storage, hiring and automation (D33).
- Colonies, the Permanent Outpost structure, expeditions, colony raids and remote defense (D11, D26), parties above 3.
- Other regions, the Barkcutter stronghold, Threshold Trial sites, ocean travel and other continents.
- Paid carriages and any fast travel (D15), carts and bought pack animals.
- Permadeath (D4 calls it later) and the raid-frequency setting. Their slots are reserved in world settings.
- Advanced, Adept, Elite and rare Paths; gear tiers 2–4, forging and quality grades; salvage; preserved food; Poisoned and Shaken.
- Generated quests other than The Missing Cart; the events and sites marked deferred in §4.
- Modifier Runes, land and structure Runes, surface reactions other than the three in §3.11, advanced magic, the Runecaster, Waymarker and Runewright Paths.
- The other 15 elements and every elemental strength, weakness and reaction not listed in §3.11; specializations and learned elements (D49–D52, R50); nested and weighted tag queries, removal of seeded traits and later traits (R47–R49).
- Visitor play, co-op and a PC-specific control pass; crossbows; jumping and fall damage; weather-based travel penalties, storms, snow, seasonal crop effects and festivals.
- Noble houses, succession disputes, diplomacy, wars, indirect standing and faction recruitment.
- Skill merges and evolutions beyond the two canon examples; custom controller profile lists and narration.

The order of post-loop play styles stays open (D40). Only the mounted phase is placed next, because D16 and D45 fix that.

## 2. The loops

### 2.1 Minute to minute
Move → notice something (node, tracks, person, creature, landmark) → act (gather, observe, talk, attack, sneak, ambush, avoid) → receive feedback (item, practice, Path steps, map marker) → choose the next thing. Something noticeable appears every 30–60 seconds of walking and a minor point of interest every 2–3 minutes (R17).

### 2.2 One outing or session (R09)
1. **Prepare** at camp or a settlement: food, medicine, tools, load, stances.
2. **Travel** on foot along a road or through the woods.
3. **Explore** and uncover cells and sites.
4. **Gather or face an encounter**, fighting, sneaking past, ambushing or avoiding it, using direct control or commands.
5. **Haul**: choose what each person carries.
6. **Rest** at a camp or bed.
7. **Return**: hand in quests, craft, trade, heal, claim Path rewards.
8. **Choose** the next lead.

### 2.3 Across sessions
- Grow from one character to a party of three, with optional tamed creature.
- Follow the Home Again arc and recruit Gareth for good, or ignore it and keep adventuring.
- Finish Basic Paths to earn Insight, a Class and the Profession slot.
- Improve gear from hand-made to workbench-made.
- Build standing with factions and a household, join or found a house, form a family.
- Watch seasons turn and NPCs age. Over very long play, hand on to an heir (D41).

### 2.4 New world start flow
Comfort and accessibility screen (first launch only) → save slot → world setup (§3.1) → character creation (§3.4; D68 keeps it right after world setup) → offer Skip opening guidance → save the new world → wake at the Awakening Clearing at 07:00 on Spring 1, Year 1, in third person.

Starting kit: 10 tallies, 6 berries, 1 bandage and a fiber wrap (berries, bandage and wrap are new). The unowned item at the clearing is a bundle of 2 wood and 1 stone. An unowned trail cache on the road before Fenrahollow holds a simple bow and 10 arrows, so archers can start before Asterisk (new).

## 3. Systems

### 3.1 Session mode and world setup
*Sources: D1, D4, D12, D14, D41, D42; R39 §2, R41 §4, R43 §6; A11.*

**Rules.**
- One human plays each world. The Roblox place allows one player per server. Control of pause with several humans is moot in this loop.
- Flow: pick a preset, optionally open Advanced, then Generate. Editing any value labels the world Custom.
- Rule settings can be changed mid-game from the game menu → World rules, outside combat. Structural settings are locked after creation and shown with the word "Locked".
- Every value is validated on the server at creation, on change and on load. Values beyond a cap are clamped, and the UI says why.
- Difficulty never removes lasting injuries (D12), never grants Insight directly, and never bypasses Home Again or other quest rules.

**Rule settings (changeable):**
| ID | Setting | Story | Standard | Hardcore | Range |
| --- | --- | --- | --- | --- | --- |
| `rule.growth` | Experience gain (Path steps, proficiency and skill practice) | 1.25× | 1.0× | 0.75× | 0.5–2.0×, step 0.25 |
| `rule.gather` | Gathering yield | 1.5× | 1.0× | 0.75× | 0.5–2.0×, step 0.25 |
| `rule.damage_taken` | Damage taken by the party | 0.75× | 1.0× | 1.25× | 0.5–1.5×, step 0.25 |
| `rule.injury` | Injury severity | Relaxed | Standard | Harsh | Relaxed, Standard, Harsh |
| `rule.hunger` | Hunger rate | 0.75× | 1.0× | 1.25× | 0.5–1.5×, step 0.25 |
| `rule.storyteller` | Storyteller | Calm | Standard | Eventful | Calm, Standard, Eventful [fixed] |
| `rule.player_aging` | Player aging | On | On | On | On or Off [fixed] |
| `rule.creature_density` | Creature density | 1.0× | 1.0× | 1.25× | 0.5–1.5×; hard cap 1.5× |

All numeric preset values and ranges are new.
- Growth and gathering use fractional accumulators: add `amount × scale` to a per-track remainder and pay out whole units. Gathering yield changes the items produced; each action still uses one node charge.
- Damage taken multiplies the final damage to party members and the tamed creature before rounding.
- Injury severity: Relaxed halves the lasting-injury chance and its penalties (R34, A11). Harsh (new) multiplies the chance by 1.5. Penalties stay unchanged. Lasting injuries exist in every setting.
- Creature density scales habitat capacity. Visible wild creatures never exceed 8. Enemy budgets in §3.10 do not change.
- Reserved for later, shown as unavailable: `rule.permadeath` (fixed Off, D4) and `rule.raid_frequency` (no colonies).

**Structural settings (locked):**
| ID | Setting | Default | Allowed in this loop |
| --- | --- | --- | --- |
| `setup.seed` | World seed | Random 1–999999 | Any integer 1–999999 |
| `setup.population` | NPC population scale | 1.0× | 0.75×, 1.0×, 1.5×; hard cap 1.5× |
| `setup.region_count` | Region count | 1 | 1 only |
| `setup.start_region` | Starting region | `region.valewood` | Valewood only |

At 1.0× the world starts with 40 living people, 18 of them authored (§4.3). The scale applies to the 22 generated people: 17, 22 or 33, for totals of 35, 40 or 51. Later growth by birth or arrival stops at a hard cap of 80 living NPCs. Settlement limit is fixed at the two settlements in §4.2; player settlements are capped at 0.

**Data:** `header.settings` {version, preset, rules, structure}. **UI:** preset cards, Advanced tab, World rules. **Depends on:** saves.

### 3.2 Time, seasons and weather
*Sources: D7, D25, D64; R29; C06, A38.*

**Rules and numbers.**
- Day = 1,200 s [fixed]. Hour = 50 s. Season = 14 days, year = 56 days [fixed]. Order: Spring, Summer, Autumn, Winter. A new year starts the day after Winter 14.
- Phases: Dawn 05–06, Day 06–19, Dusk 19–20, Night 20–05, identical in every season.
- Speeds: Pause, 1×, 2×, 5× (C06). 10× exists only in test builds. When combat starts, time drops to 1×; the player may then raise the speed again during the fight (D64). Combat does not lock the speed.
- Pause freezes the clock, movement, cooldowns, statuses, AI and all simulation tiers. Nothing advances offline (D7).
- Weather is chosen per 6-hour period starting 00, 06, 12, 18. Weights (Clear / Cloudy / Rain / Fog), with R29's Storm and Snow folded into Cloudy:
  - Spring 35/25/25/15. Summer 45/35/15/5. Autumn 25/35/25/15. Winter 30/55/5/10.
- Fog is allowed only in the 00:00 and 06:00 periods; otherwise it becomes Cloudy. Weather stays Clear until the player starts `quest.vw.tracks`, or for the first 3 hours if they avoid the opening, whichever is later. Changes blend over 20 s. A fight keeps the modifiers it started with.
- The forecast shows the next period exactly. The current and next two periods are stored.
- Night or fog cuts detection and witness range by 25%, using only the strongest reduction, except near a light. A lit lamp, fire or torch covers 4 tiles (new). Each observer's range also scales with its Perception (D61). §3.22 holds the full detection rules. Telegraphs stay fully visible.
- Rain is visual. Some residents take cover and Fernback deer shelter.
- Seasonal presentation after spring: summer lush green, autumn amber canopy, winter pale ground and bare canopy. No snow weather.
- Sleep advances the same simulation to the next 06:00. It is offered outside combat between 18:00 and 05:00 (new window); the first camp also allows it in daytime, advancing 6 hours. and takes at most 10 real seconds while processing all scheduled events (new). Other waiting options are deferred.

**Data:** `clock` (elapsed seconds), `weather` (table version, three periods). **UI:** compact "Spring 3, Year 1 — Dusk" indicator with next weather. **Depends on:** core clock.

### 3.3 World, movement and discovery
*Sources: D9, D15; R05, R11, R17, R26, R31; C01, C04, C08–C10.*

**Rules and numbers.**
- World → Region → Local Cell → Tile. Cells are 32×32 tiles [fixed]. 1 tile = 4 studs, a default to check in S1 and S3 (§7.2).
- Macro geography and authored sites are fixed. The seed varies decorative scatter, minor node placement and generated people.
- Terrain: `OPEN_GROUND`, `BLOCKED_OBSTACLE`, `ROAD_OPEN`, `WATER_BLOCKED`, `FORD_OPEN`. Walk speed is 3 tiles/s (new); sprint is 1.4× and adds 1 Fatigue per 10 s (new). Off-road and ford costs are 1.35, so speed there is 1/1.35. A* allows diagonals without corner cutting. Fords use the 24-tile slab.
- Every walkable tile connects orthogonally to its cell's main area. Movement checks `is_traversable`. Tasks target a free tile next to a blocked object.
- Speed multiplier = AGI × terrain × Fatigue × load × wound. A group moves at its slowest member's speed. Party members split off individually may cross cells (C09) up to 3 cells from the leader (new); beyond that, ask the player to regroup. Sneak speed is 0.5× and noise is in §3.22.
- Danger: Low across Valewood, Moderate in the Red Gulch fringe and the Ancient Forest pocket, which apply R34's 1.2× Health and 1.1× damage. There are no locks inside the region (D9). Roads at the map edge continue into terrain that this build has not made; the player sees "The road to [region] is not open in this version" and stops there. This is a build boundary, not a design gate.
- Every fallen tree across a road is clearable (C04), takes 4 actions and gives 4 wood.
- Discovery states per cell: Undiscovered, Rumored, Seen from afar, Explored. Entering a cell explores it. Cleared sites change their icon. The party shares one map. Panning never reveals cells. A lookout marks cells within 2 cells as Seen from afar (new).
- Site loot is created once and persists. Solved mechanisms stay solved.
- Checks (R34): K(stat) + proficiency level − 1 ≥ difficulty 0, 5 or 10. The one exception is the 4-tile road ambush check at difficulty 2 (D66). Observation checks, including spotting hidden things and road-ambush warning signs, use PERCEPTION (D62): K(PERCEPTION) + Observation − 1. Tracking checks for reading tracks keep WIS. Results are deterministic. No required step depends on a check.
- Load (R26, R35): C = 30. Capacity = max(20, 30 + 2 × K(STR)). Light ≤ 75% (100% speed); Heavy ≤ 100% (85%, +50% travel Fatigue); Overloaded ≤ 125% (60%, no sprint); above 125% refuse the pickup. Equipped gear counts. Stacks hold 20, arrows 50, durable gear 1. Ground piles hold 4 stacks [fixed]. Tallies weigh nothing.
- Each cell has one biome. Creature and node definitions list where generation may place them in `spawn_biomes`; hand-placed ones keep their authored spots. A placed creature or object carries only the biome of the cell it is in (R45 §2, R49 §1).

Obstacle definitions carry `blocks_sight` and brush patches `soft_cover` (§3.22).

**Data:** region discovery array, cell deltas (nodes, removed objects, site state, structures, ground piles). **UI:** Map tab, carry bar. **Depends on:** core, saves.

### 3.4 Character, stats, proficiencies and skills
*Sources: D23, D32, D38, D46, D57, D62; R01 §7–9 [canon], R05, R34 §2.*

**Stats.** IDs in order, prefixed `stat.`: `STR`, `DEX`, `CON`, `WIS`, `INT`, `END`, `CHA`, `VITALITY`, `AGILITY`, `REFLEX`, `WILLPOWER`, `PERCEPTION` [fixed]. There are 12 core stats (D62) [fixed]; PERCEPTION is appended after the 11 canon stats so their order and IDs stay as they are. Effective = Base + Allocated + Path bonus + modifiers. Path bonus is capped at +5 per stat; overflow becomes 1 USP. Modifiers for one stat are clamped to −3..+3. K(x) = x − 5 up to 15, then 10 + (x − 15) / 2, with x at least 1.

**Creation.** Simple appearance choices; all 12 stats start at 5, plus 10 free points, with at most 5 in one stat (new cap); one innate trait with 3 rerolls; one innate Magical Aptitude (§3.11). Three one-tap spreads are offered: Fighter (+3 STR, +3 DEX, +2 VIT, +2 CON), Caster (+5 INT, +5 WIS), Scout (+3 AGI, +3 DEX, +2 REF, +2 PER). Unspent free points stay as free points.

**Creation screen (D68).** Creation is built in two steps. Name, appearance and stats come now; the innate trait and Magical Aptitude are added after M1. The screen follows world setup and comes before the opening. It is meant to be finished in under a minute on touch and Xbox. The player picks a name, then a few looks for the character figure (the R15 rig, D69): skin tone, hair or headwear shape, hair colour, top and bottom outfit colours, and a build preset. Looks never affect play. Randomize rolls new looks and stats, and Use defaults starts at once with the default character, whose 10 points stay unspent. Until the full setup screen (B107) arrives, world setup is a choice of the three presets.

**Point budget (D62).** The free points stay at 10 and the per-stat cap at 5, so adding PERCEPTION adds no points to spend. A new character's starting total rises from 65 to 70 only because the new stat starts at 5 like the others (12 × 5 + 10). Named people likewise start at 5 in PERCEPTION and keep their 6 allocated points (§4.3). No innate trait, Magical Aptitude or Race Level changes a stat, and this loop has no race choice or stat growth from use, so none of them touches PERCEPTION. USP and Path stat rewards may go to PERCEPTION like any other stat, within the +5 Path-bonus cap per stat.

**What each stat does.** STR, DEX, CON, INT, END, CHA, VITALITY, AGILITY, REFLEX and WILLPOWER keep the roles in R34 §2. **PERCEPTION (D62)** governs noticing:
- an observer's sight range and seen-fill rate, through Perception = K(PERCEPTION) + Observation − 1 (§3.22);
- noticing road-ambush warning signs and every other Observation check: K(PERCEPTION) + Observation − 1 ≥ difficulty (§3.3);
- spotting hidden things: hidden enemies, through the party's notice meter, and less obvious properties such as `trait.mana_dense`, through Observation (§3.21, §3.22).

**WIS after D62.** Wisdom no longer feeds awareness, Observation checks or road-ambush checks. It keeps the strength of healing (for example Dawn Thread, §4.8), the start of Mana regeneration (§3.11), resistance to burning and poison, and reading tracks with Tracking. The Caster spread keeps its +5 WIS; the Scout spread's +2 WIS moves to +2 PERCEPTION, because the Scout is the noticing build.

Innate traits (new; social only, no stat effect; the `persona.` prefix keeps them apart from `trait.` tags): `persona.patient`, `persona.bold`, `persona.observant`, `persona.genial`. Each unlocks one optional dialogue line in some conversations.

**Growth from use.** R01 leaves strain growth unresolved. This loop gives no stat growth from use.

**Proficiencies.** Levels 1–10. Learned by first successful use, except Leadership (grant-only). Practice to the next level from level L = 15 × L (new), so level 3 needs 45 total and level 4 needs 90, before the Bushcraft and Construction Tier IV gates at 100 steps. Each successful event gives 1 practice, using the same throttle and Trivial rule as Paths. Quiet movement grows the **Stealth** proficiency, added by D57; Tracking stays for reading tracks (§3.22). Ranks: Novice 1–2, Apprentice 3–5, Journeyman 6–8, Expert 9–10.
IDs use `prof.*`: `swords`, `daggers`, `axes`, `spears`, `hammers`, `bows`, `staves`, `shields`, `tracking`, `beast_dismantle`, `loot` (opening an unowned cache or site container, once), `leadership`, `observation`, `bushcraft`, `carpentry`, `construction`, `leatherworking`, `stoneworking`, `herbalism`, `cooking`, `tailoring`, `smithing` (registered, unused here), `inscription`, `mining`, `fishing`, `stealth`.

**Race Level (default to check in testing, §7.2).** Essence stays folded into Race Level [fixed]. Race Level = 1 + floor(sum of proficiency levels gained above 1 ÷ 10). It is displayed only and gives no rewards in this loop.

**Leadership.** Leadership 1 is granted exactly once, at the earlier of Gareth joining temporarily or the first permanent recruit (D32) [fixed]. The grant is applied in the same transaction as that recruitment. No further Leadership is gained here. The first-loop party cap is 3 people including the leader, plus 1 creature in the shared slot (D46) [fixed]. The schema keeps later caps (4 at 3–4, 5 at 5–7, 6 at 8+) and the Outpost appointment source.

**Skills.** 4 slots [fixed]; Minor and Lesser cost 1, Greater 2. Level caps 10/15/20. Practice to the next skill level = 5 × current level successful uses (new). Each level above 1 adds +2% to that skill's numeric effect (new). Passives with no scalable number do not scale. Outside combat the player can change equipped skills. Grants with no free slot stay known. Before the player confirms a merge or evolution, the screen previews the tags of the resulting skill (R45 §4.3, R47 §4).

Work speed: +2% per proficiency level above 1, up to 18%. Additive bonuses of one kind cap at +50%. Only one multiplier per kind applies, at most ×1.25.

**Data:** stat parts, unspent points, trait, proficiencies, skills, facets, Leadership grant flag. **UI:** creation screen, Status → Stats and Growth. **Depends on:** saves.

### 3.5 Paths and Classes
*Sources: D23, D43, D57; R01 [canon], R07, R45 §4.3.*

**Rules (all from R01 unless marked).**
- 4 shared slots + 1 Class slot at System recognition, which happens on waking [fixed]. Class Paths use only the Class slot.
- +1 shared slot on completing a Basic Class Path. The dedicated Profession slot unlocks on reaching Tier III of a Profession Path in a shared slot. Profession Paths may still use shared slots afterward (new choice for this open default).
- Steps accrue only to equipped Paths, once per successful event. Weights ×0, ×1, ×2, ×3. Ordinary actions are Routine. Trivial: the practice dummy and re-examining a finished site. Nothing else in Valewood is far below a first-loop character. Challenging: an enemy costing 2 budget, a cargo recovery by bargaining or fighting, a check of difficulty 5. Dangerous is unused in this loop. One action may feed several Paths. Throttle: 3 paid repeats per action and target per 60 s.
- Basic thresholds 10/30/60/100/150 steps. Basic Class Path 20/40/60/80/100 Insight. Insight: 2 per Basic Tier, +4 on completion, once ever. Insight with no Class equipped goes to reserve. Class overflow is kept for the next Class in the chain.
- A gated Tier holds its progress at the threshold until the proficiency gate is met.
- Unequipping drops only current-Tier progress. A changed slot is locked for 10 minutes of unpaused play, except filling an empty slot or finishing a Path. Swaps only outside combat. Completed Paths free their slot. Rewards are one-time and permanent. Choices and Seeds can wait; at most 3 options.
- Class offer after unlocking 2 Paths. Score per candidate = Σ (1 if unlocked + 2 if completed) × affinity. Affinity is 2 when the Path matches any tag in the Class's scoring query (§4.7) and 1 otherwise, so both classes are always offered.
- Stealth adds optional step sources to three existing Paths, and the stealth Profession Path **Path of the Quiet Step** (§3.22, §4.7), whose Tiers I and II are in this loop (D57).
- Unlocks, step sources and perks refer to actions and targets through tag queries where a group is meant (D43). This changes how the rules are written, not what they allow. No first-loop Path requires a Discipline or element.
- Companions have their own Paths and the player manages them. Only the performer earns.
- Advanced, Adept and rare follow-on Paths are not built. The offer is saved and shown greyed out as "Not available in this version". At Class Tier V the choice shows +1 Skill Slot and the named high-tier reward in §4.7, with the rare Path shown unavailable.
- Insight supply: 12 non-Class Basic Paths × 14 = 168 Insight, plus 4 from Tiers I and II of the Path of the Quiet Step (D57), 172 in all, enough for one full Basic Class Path. The six canon Paths alone give 84, which is why six more are added.

**Data:** slots, progress, dormant and completed lists, unlocked list, unlock counters, Insight reserve, granted, pending and banked rewards, saved future offers, slot lock times. **UI:** Paths tab with tag filters, showing tags each Path shares with the equipped Class. **Depends on:** character system, tags.

### 3.6 Titles, notices and quests
*Sources: D6, D8; R16, R38; A10, A27.*

- One displayed title per character. Its bonus applies only while displayed (new reading of R16) and counts inside the perk caps. Titles give no Insight or steps. Achievements give recognition only.
- Notices: four priorities from R16 §3. One important or normal notice at a time; normal notices last 4 s. Messages keep 200 entries and are not required in saves beyond 50.
- Quest states: Lead, Offered, Active, Completed, Declined, Abandoned, Failed. Track 1, pin 2. Declined or abandoned authored quests can be taken again. Objectives done early count. No authored quest has a timer.
- Accepting reserves the reward from the payer. Each payer starts with enough stock and tallies for its authored rewards. Authored quests offer themselves regardless. If a generated quest's payer cannot cover it, it is not offered.
- Generated quests: only `template.vw.missing_cart` (A27), tied to a real `event.vw.cargo_loss`. One per event, and not at a site used by any of the last 3 generated quests. Expires after 2 days (new).
- Quest items (`use.relic`) cannot be sold, dropped or consumed. If a carrier leaves the party, hand them to the leader when adjacent.
- The completion flag is set when `quest.vw.asterisk` and `quest.vw.home_again` are done and two other authored side quests are done. It shows a summary and play continues.

**Data:** titles, achievements, quest state map, generated bindings, reservations. **UI:** Journal, notices. **Depends on:** economy, NPCs.

### 3.7 Opening and guidance
*Sources: D3, D5, D17, D32, D36; R24, R38 §2; A26, A42.*

- Order: Awakening Clearing → captors' camp → Fenrahollow → first camp → eastern tracks → Asterisk. Steps are in §4.6.
- Skip opening guidance is offered at the start and in the game menu. It removes prompts only: tips are hidden, and the goal line with its direction and distance stays visible (D67).
- The combat lesson starts at the first real fight. That first fight cannot cause a serious wound (it becomes a Sore leg) or a lasting injury. If no fight has happened by Asterisk, the guard Alis Merret offers an optional practice lesson at a training post. The lesson earns no steps.
- At the captors' camp a skippable stealth lesson shows sneaking, soft cover, the notice meter and a distraction. Knockout and ambush planning are offered as optional prompts.
- At the start of each of the first 2 fights, offer auto-pause once (new count). The player may accept, decline, or turn the offer off. All other auto-pause defaults to Off.
- Lessons never move the camera and never pause by themselves. An action done early marks its lesson learned. The Field Guide keeps every lesson; from D72 it is the Lessons section of the Codex tab (§3.24).
- If the player reaches Asterisk without rescuing Gareth, Gareth waits at the camp and a resident gives his location.
- The party may briefly hold 3 during the opening (leader, Gareth, Tavi).

**Data:** guidance flag, learned lessons, fight count, Gareth state. **UI:** prompt strip, Field Guide (opens the Codex tab, D72). **Depends on:** quests, party.

### 3.8 Party, cameras and commands
*Sources: D3, D5, D17, D44, D46; R06, R09, R10, R15, R20, R39; C05, A29, A31, A42.*

- The active party holds at most 3 people, leader included, and 1 creature in the shared slot (D46) [fixed].
- Views: first person, third person, top-down. Switching takes at most 0.5 s, preserves positions, queues and cooldowns, and never pauses [fixed D5]. Held attack input must be released after a switch.
- Top-down: perspective view showing 16 tiles across by default, 9–26 with zoom; rotation in 90° steps with reset. Panning is limited to 24 tiles from the nearest party member (new).
- Tactical pause works in every view. Orders given while paused show as dashed previews and start on resume. Queue up to 4 orders per member (new). Returning to direct control resumes time; the controlled member's unstarted orders are kept for later.
- Orders: Move, Attack, Follow, Hold, Interact, Revive, Skill, Retreat, and the stealth orders Sneak, Distract, Knock out and Ambush (§3.22).
- Stances: Balanced (default), Guard, Keep distance, Hold, Passive. Since D65 the behavior presets in §3.23 replace stances; old saves map onto them. Travel roles: Follow, Forage (gathers known unowned `origin.nature` nodes within 6 tiles, skipping `age.ancient`, nodes that need a tool the member lacks, and the mana-dense unit of a tree), Guard.
- When a plan ends, the member returns to its stance or role. An invalid order is skipped with a portrait notice. A member under attack defends itself and resumes its plan afterward.
- Chase leash is 8 tiles from the leader or held point (new). Companions never attack neutrals, commit crimes or spend the last medicine on a minor wound by themselves.
- Companion AI priority follows R20 §5: escape area attacks, revive, protect, current order, choose target, attack, return.
- A follower stuck for 5 s repaths. Stuck for 15 s outside combat and off screen, it rejoins beside the leader (new). During combat it only repaths.
- A full party offers Swap, Wait here, or Decline. Dismissed companions keep their belongings and walk home. A companion left at a settlement or camp keeps loyalty and progress and eats carried or assigned food.
- Loyalty 0–100, shown in words: Distrustful <25, Wary <45, Steady <70, Warm <90, Devoted. Starts at 50, or 60 after a rescue. Reviving or finishing their request +5; no food for half a day −5; witnessing the player's theft −10 (−5 unless Protective). At Distrustful, two warnings on separate rests precede departure. Keep 3 memories, and at most one camp conversation per rest. Two shared victories make two companions Friends.

**Data:** party roster, reserve roster, stances, roles, queues, loyalty, memories. **UI:** party bar, order strip, party sheet. **Depends on:** character, world.

### 3.9 NPC lives, recruitment and families
*Sources: D10, D19–D23, D27, D35, D41; R27, R37, R41 §7; A05, A06, A37.*

**Lives.**
- Every person has a full status record (D10) [fixed]. Authored people use fixed data. Generated people are built from independent seeded streams when first met, inspected, fought or affected, after saved lineage and pending changes are applied.
- Daily routine by job: 06 wake, 08–17 work, 17–20 social, 21–06 home. Guards rotate in two shifts. Talk is possible at any hour; merchants trade only 06–20, and their counter shows "Closed until 06:00".
- Off-screen adults earn 2 steps per worked day on their main Profession Path, up to Tier III (new).
- Life checks every 5 days per person (within R27's 3–7). 10% chance of one event: job loss, new job, minor injury, or loss of home by mishap. No household gets two harmful events within 14 days.
- Generated backgrounds draw only from §4.7 Paths, with personality and two traits from the R15 §3 lists.

**Inspection (D19).**
| Level | Reached by | Shows |
| --- | --- | --- |
| Seen | Looking | Description or name, visible job or insignia, visible gear, condition word, one public Path |
| Met | First conversation | Name, job, home, basic Paths, personality, public family |
| Familiar | 2 familiarity points | Path history, proficiencies, traits, concerns, recruitment reasons |
| Trusted | 6 points, or joining the party | Full Paths, stats (all 12, including PERCEPTION), skills, ties |

Familiarity points (new): one meaningful conversation per day +1, finishing their request +2, a trade of 20+ tallies once per day +1. Hostile people show only Seen.

**Recruitment (D10, D20, D21).**
- Score = up to two strongest anchors (−1 or −2 each) + up to two strongest motives (+1 or +2) + one modifier (−1..+1). ≤ −1 Unwilling, 0–1 Open, ≥ 2 Eager. Show up to three reasons.
- Blocks: under 18, essential duty marked in §4.3, known betrayal, Hostile faction. Authored overrides in §4.3 win. Generated adults get 1 anchor and 1 motive from their situation plus up to 1 modifier from traits; generated hires are Open.
- Routes: Hire (20 tallies once), Persuade (pick the response that addresses a known concern; retry after that concern changes or after 1 day), Rescue, Help, Settle debt (Rian's authored debt only), Reformed, Personal quest. Eager people accept an invitation with no check. Only the player invites.
- Short expedition: the person travels for up to 1 day, then returns home.
- Harm by the player: in this loop, secretly spoiling an owned harvest store or stealing stock from a household. The cause is recorded. While undiscovered it adds a +2 motive. Discovery chance is 10% at once and 5% each following day for 14 days, never 0 (new). On discovery the NPC refuses or leaves for good, stands Hostile to the player, and reports theft notoriety. Harm never bypasses Home Again. No quest requires it.
- A knockout interrupts a routine until the person wakes. A spared Barkcutter uses the Reformed route (§3.22).

**Aging (D22, D35, D41).**
- NPCs: +1 life-year per 7 days [fixed]. Player character: +1 per 14 days [fixed]. Age is computed from a stored age and anchor day, and stages update on the 7-day tick.
- Stages: Child 0–17, Adult 18–49, Elder 50+. Children cannot fight, be recruited, be targeted, or form partnerships.
- The Lost Wanderer begins at 24. For the controlled character, peaceful passing from old age comes at 60, after 168 hours, which matches the "about 170 hours" in D41; these ages are defaults to check in testing (§7.2). NPCs pass at a seeded age of 60–72 (new). Warnings appear for the player at 56 and 59.
- Turning player aging off freezes the age. Turning it back on resumes from that age.
- NPCs pass only after their authored role has an understudy (§4.3). Ordinary NPC death happens only by old age in this loop, shown as a notice.
- Elder stage gives no stat penalty.

**Families (D27).** All wording is non-explicit.
- Partnership and parenthood: adults aged 21 or older on both sides, not close kin (parent, sibling, child), one partnership each, mutual agreement. A proposal to an NPC needs Trusted familiarity and, for companions, Warm loyalty. They may accept, wait or decline. Either may end it.
- Births: each eligible household is checked every 14 days with a 10% chance if both adults are 21–44, the household has food and fewer than 6 members, and population is under cap. For the player's household the event is offered, and happens only if both agree. A lone adult may adopt a child in the care of the Hearth Council, at most once every 28 days.
- Inheritance: debts from the estate, spouse, children equally, parents, siblings, household dependents. Movable goods go to recorded storage until collected. A guardian holds a child's share. If nobody remains, goods go to the local settlement.
- Groups: households of 1–6, clans and common houses. Group standing uses the faction bands and shows Unknown until met. Half of a known deed, rounded toward zero, passes to the tied faction, once per deed. This group-to-faction spillover is the only indirect change in this loop.
- Joining a group: Friendly standing and one request or invitation. Founding a common house: after reaching Asterisk, the founder plus one willing adult, a name picked from generated options or a filtered name, and a succession custom (Council choice or Designated line). Joining changes no Leadership or Paths.
- A group elects a new adult head on the next day after a vacancy, by its custom.

**Succession of the player (D41).** The controlled character's passing waits until outside combat. Then:
1. The player picks among adult heirs in the family line: children (adopted included), then other adult kin.
2. If none, an adult spouse or an adult member of the player's house.
3. If none exists, a generated adult named as a ward of the household arrives through the Hearth Council (new fallback), so the world is never lost.
The heir keeps their own stats, Paths and inventory, inherits the estate and the Leadership grant, and keeps whatever Magical Aptitude they were born with (R33 gives one in five NPCs an aptitude); without one they can still use universal Runes and Rituals. Map, journal, companions, house and faction standing carry over. The old character remains in the lineage. Ages of other kin keep the NPC clock.

**Data:** character deltas, lineage, households, groups, partnerships, property, life events (5 minor recent, 2 if distant, 8 major), pending deltas, knowledge. **UI:** Inspect panel with Overview, Paths, Abilities, Life, Join; Journal → People and Families; succession screen. **Depends on:** character, time, paths.

### 3.10 On-foot combat
*Sources: D4, D5, D16, D37, D44–D46, D52, D64; R20, R34; C07, A20.*

**Formulas (R34).**
- Max Health = round(50 + 8 × (5 + K(VIT)) + 2 × (5 + K(CON))). Ratio is kept when the maximum changes.
- Raw = base × action × (1 + 0.03 × K(stat)) × (1 + additive bonuses). Armor A by type: Cut 100%, Pierce 90%, Blunt 80%, Heat and Flow 75%. Reduction = min(0.6, A / (A + 40)). Combined with defensive bonuses ≤ 75%.
- Final = raw × crit × (1 − reduction) × (1 − block) × `rule.damage_taken` where applicable; minimum 1. Shields absorb first. Total Armor ≤ 40. First-loop Fire damage to a target on Wet ground or protected by active Earth magic uses the single 20% defensive bonus in §3.11 (D52; R34 §3), at most −20% in total from those two effects.
- **Direct hits (D44)** [fixed]. When the player directly controls a character in first or third person and starts a strike that connects, it always hits. This covers light, heavy and bow attacks and aimed skills or spells, including with assisted targeting. A strike connects when, at impact, the server finds the target inside the action's range and arc (90° for melee, new) with line of sight for ranged attacks, and the target is not inside a successful dodge window. Nothing is rolled to hit. Blocks, armor, shields, critical rolls and status chances still apply.
- **Rolled hits.** Every attack resolved by AI uses the R34 roll: companions and tamed creatures, any member carrying out orders or a stance in top-down view, and enemies (this spec reads D44's automatic and AI fighting as all AI-resolved attacks). The mode is fixed when the action starts. A strike the AI began stays rolled even if the player takes control midway.
- Hit % (rolled hits only) = clamp(50, 95, 85 + 1.5 × (K(DEX) − K(REF)) + min(9, proficiency − 1) + 5 flank + 10 ambush opener). Spells replace proficiency with clamp(0, 9, 0.5 × K(INT)).
- Crit % = clamp(0, 20, 5 + 0.5 × K(DEX)); ×1.5 damage. So that accuracy bonuses, including the canon Keen Quarry, keep value under direct control, each +1 hit from a skill or perk adds 0.5 crit points to direct hits instead, inside the same cap of 20 (new). The proficiency, flank and ambush terms are not converted.
- Frontal block (120° arc, new) 50%, shield 70%. Side and rear attacks are flanks: +15% and unblockable. An ambush opener's +20% replaces that +15% (§3.22).
- Move ×clamp(0.9, 1.1, 1 + 0.01 × K(AGI)). Dodge window clamp(0.20, 0.35, 0.25 + 0.01 × K(REF)) s, dodge distance 2 tiles, cooldown 1.5 s (new). Combat Fatigue ×clamp(0.8, 1.2, 1 − 0.02 × K(END)). Support duration ×clamp(0.9, 1.2, 1 + 0.02 × K(CHA)).
- Heavy hit interrupts an interruptible wind-up if K(STR) ≥ target K(CON) − 3.

| Action | Factor | Cycle | Fatigue | Range |
| --- | --- | --- | --- | --- |
| Light melee | 1.0 | 1.0 s | 1 | 1.5 tiles (stake 2) |
| Heavy melee | 1.5 | 1.8 s | 2 | same |
| Bow | 1.0 | 1.4 s | 1 | 10 tiles, line of sight, 1 arrow |
| Spell | 1.0 | §3.11 | §3.11 | 8 tiles |

Ranges and the bow Fatigue are new. Unarmed base 4 Blunt. STR governs stake, axe, hammer, staff strikes and unarmed; DEX governs knife and bow; INT governs spells. Half of fired arrows, rounded down, drop where they landed.

**Statuses.** Chance = clamp(5, 80, listed − 2 × K(CON)). Only on unblocked hits. No stacking; at most 3. Cut 20%, 1 per second for 4 s, cannot go below 1 Health. Slowed 50%, −25% speed for 3 s. Stunned 25%, 0.8 s, then 4 s immunity. All clear when combat ends or on downing. All three are `cond.body`, which selects CON, and `cond.bane`, so they share the cap of 3.

**Encounters.**
- Fights start from current positions. Enemies detect through the shared notice meter in §3.22 (8 tiles by day, 6 at night or in fog) and leave after 16 tiles from their anchor or 8 s without contact (new). Telegraph ≥ 0.6 s, heavy about 1 s; one heavy attack per target at a time.
- Budget by party size: 1 → 2, 2 → 3, 3 → 4. Add 0.5 only if the tamed creature is a fighter set to Guard (D37). Chosen from existing creatures before combat and never raised mid-fight. Active limit: 3 people, 1 creature, 4 enemies.
- Hostile people surrender at 25% Health (new) and leave once released. Nobody dies from combat in this loop. A surrendered captor or scavenger may be let go; robbing them is not offered.
- A character is downed at 0 Health. An adjacent ally revives in 2 s at 25% Health. Downed members of a winning side wake at 10% (new) with a serious wound.
- Whole party down: wake at the last camp or shelter at 30% Health and +20 Fatigue (new). Unequipped materials and trade goods (`use.raw`, `use.part`, `use.goods`) stay in a recoverable pack at the site. Gear, quest items, medicine, food and tallies stay carried (new split). The pack never expires.

**Time speed (D64).** When combat starts, time drops to 1×. During the fight the player may raise it to 2× or 5×, or pause, as usual. A fight that starts while paused stays paused, and resuming returns to 1×.

**Data:** encounter state, cooldowns, statuses, pack location. **UI:** health bars, telegraphs, edge indicators, skill buttons. **Depends on:** character, party, world.

### 3.11 Magic
*Sources: D30, D38, D43, D48–D52, D54; R33, R34 §3, R50.*

- Elements have plain names (D48) [fixed]. The approved chart has 19 elements: 5 base, 8 advanced and 6 rare, with no Concord element and with the safety limits in R50 §2 (D49) [fixed]. Only Fire, Water, Earth and Air are available in this loop (D50) [fixed]. Under D51 [fixed], one innate affinity grants one specific element and is equally likely (25% each): `affinity.fire` (Fire), `affinity.water` (Water), `affinity.earth` (Earth), `affinity.air` (Air). Trait rerolls never change it. The player may pick one at creation instead. NPCs have a 20% chance. It is revealed on examining the practice stone, on the first fight, or on reaching Fenrahollow.
- Mana = min(120, 30 + 3 × INT), or 15 without an aptitude. Regeneration starts after max(1.5, 3 − 0.1 × (WIS − 5)) s: 0.5/s in combat, 1.5/s outside, 3/s resting; halved at Fatigue ≥ 90. Companions hold 12 Mana in reserve.
- Minor cast: 8 Mana, 1 Fatigue, 0.6 s, 4 s cooldown. Effects are in §4.8. Healing magic never removes wounds.
- Each affinity gives the character the matching `elem.*` tag, derived and never saved separately. Harmful Fire deals Heat and harmful Water, Earth or Air deals Flow. Only the four interactions below exist in this loop (D52). Ordinary creatures and materials carry no element. Kinetic and all advanced and rare elements stay reserved in R45 §3.4. Families pass on no guaranteed element.
- Later worlds, after this loop (D51) [fixed]: a new character's innate element is 80% base, 15% advanced and 5% rare, equal within each tier. After completing Runecaster, a character may choose one specialization, an advanced element that contains its innate element, and may also learn one other element (R50 §4). Existing characters keep their innate element when new content arrives.
**Element interactions (D52).** This loop has exactly four. No required quest depends on them, and every starting element can still finish Valewood. Values marked (new) are additions of this spec.

- **Preparing a tile (new).** During combat, a connected Fire cast on a dry walkable tile leaves that tile **Burning** for **3 s**. A connected Water cast, damaging or healing, on a dry walkable tile leaves it **Wet** for **6 s**. Every `FORD_OPEN` tile is naturally Wet. Rain stays visual (§3.2).
- **Burning (new).** Burning deals **1 Heat damage per second**, 3 ticks, to every character or creature standing on that tile, on either side. Ticks ignore armor and cannot lower Health below 1. Burning does not spread.
- **Casting at a tile (new).** Fire, Water and Air casts at a character affect that character as before and then the tile under it. A missed, dodged or blocked cast changes no tile. The same three skills may instead be cast directly at a walkable tile within **8 tiles**, at the normal cost of **8 Mana, 1 Fatigue, 0.6 s and a 4 s cooldown**; a tile cast deals no direct damage, healing or push. Earth remains defensive here: it changes no tile and creates no surface, and an active Earth protection effect reduces incoming Fire damage (interaction 4).

| # | Interaction | Exact effect | Tags |
| --- | --- | --- | --- |
| 1 | **Fire + Wet → Steam** | Steam covers **1 tile** for **3 s**, replacing Wet. It blocks line of sight for party and enemy detection, crime witnesses (§3.22), bows and harmful spells, on both sides, if the line enters or crosses that tile; this includes an attacker or target standing in it. Movement, melee, healing and protective spells still work. Steam deals **0** damage. When it ends, the tile is dry, or Wet again if it is a ford | Incoming `elem.fire`; existing `cond.wet` with `elem.water`; result `cond.steam` |
| 2 | **Air clears Steam** | Air removes the Steam from **1 tile immediately (0 s)**. Sight returns at once | Incoming `elem.air`; existing `cond.steam` |
| 3 | **Water douses fire** | Water puts out Burning on **1 tile immediately (0 s)**, before any remaining Burning ticks. The tile becomes dry, or Wet if it is a ford | Incoming `elem.water`; existing `cond.burning` with `elem.fire` |
| 4 | **Fire resistance** | **Resisted:** damaging Fire against a target standing on Wet deals **20% less** damage. **Earth smothers Fire:** a target protected by an Earth shield, such as Root Shield or another Earth protection effect, takes **20% less** Fire damage while the shield lasts. Use the tile as it was just before this cast changes it, and the protection active at impact. In the first loop, these reductions do not stack beyond **−20%** in total; apply the reduction once even if Wet ground and one or more Earth shields all apply. Every other damage stays neutral | Incoming `elem.fire` + `dmg.heat` against `cond.wet` + `elem.water`, or against an active protective effect on the target carrying `elem.earth` + `role.defense`, such as Root Shield (`form.ward`, `status.shielded`). The character's own affinity does not count |

- **Damage calculation.** For a resisted Fire hit, apply one **20%** defensive bonus under R34 §3 and combine it with the existing reduction: `1 − (1 − reduction) × (1 − 0.20)`, capped at **75%**. The Wet-ground and Earth-shield reductions together never exceed **−20%** in the first loop. Then finish the normal §3.10 calculation. If that Fire hit depletes the Earth shield, the whole hit still gets the reduction; later hits do not. No first-loop element interaction increases damage. Healing, Root Shield absorption and Burning ticks are unchanged.
- **Resolution order.** Resolve the hit and its direct damage first, then change the tile. At most **one** surface reaction occurs per cast, and no reaction chains into another. Recasting Water on temporary Wet refreshes 6 s; recasting Fire on Burning refreshes 3 s. Any combination not listed leaves the surface unchanged.
- **Aiming through Steam.** Air may be aimed directly at a Steam tile to clear it, or at a character standing in that tile; in the latter case Air clears the Steam and does not push or interrupt that character. Air cannot pass through a different Steam tile to reach it.
- **Limits.** One surface effect per tile. At most **12** temporary surface effects in the active area; creating a 13th removes the oldest with a visible fade. Surfaces never change terrain or movement paths. Existing campfires, torches and lamps are unchanged. AI uses the same rules when its normal casts land, but only player orders cast directly at a tile.
- **Lifetime.** Pause freezes all timers. Clear every temporary surface when combat ends, when its cell unloads, and on saving or loading; nothing about them is saved. Surface tags are derived from the surface record (R45 §8.12), never stored in `tg` and never copied to the character standing there.
- **Direct control (D44)** [fixed]. If the line of sight is clear and the strike connects, it hits. Steam only removes line of sight before impact; interaction 4 changes damage only.
- **Before combat (new).** Tile casts also work outside combat, so Steam can cover a sneak. There, Fire on Wet still makes Steam and Water on a dry tile leaves Wet for 6 s, but Fire on a dry tile leaves no Burning. A tile cast outside combat makes 4 tiles of noise and does not alert by itself. Sound passes through Steam. Surfaces made before combat remain if combat starts and otherwise expire on their timers.

**Telegraphs for element interactions (new).** Before casting, the skill button or selected order shows the preview below for the current target. The tile also gets an outline for the full **0.6 s** cast. After impact, a label shows for **2 s** with a matching caption. Each active surface shows its own icon and name in all three camera views; the selected one also shows the seconds left. Never use color alone. With Reduce motion, use still patterns and a steady outline; nothing flashes rapidly.

| # | Phone (touch) | Xbox (controller) |
| --- | --- | --- |
| 1 | Wet tile: ripple pattern and droplet **Wet** label. When Fire targets it, the Fire skill shows **Fire → Steam, 3 s**, and a dashed outline marks the tile. Steam is a white cloud labelled **Steam — blocks sight** with a crossed-eye icon; a blocked bow or spell shows **Blocked by Steam**. Open Pause and tap the tile to read its description | Same tile patterns, labels and outline in all views. When Fire targets Wet, the skill prompt and target card show **Fire → Steam, 3 s**; a blocked bow or spell shows **Blocked by Steam**. Use tile aiming and press **Y** to inspect a tile |
| 2 | When Air targets Steam, the Air skill shows **Air → Clear Steam** with a wind arrow across the outlined tile. The cloud then splits apart, leaving **Cleared** | The skill prompt and target card show **Air → Clear Steam**, with the same wind arrow, outline and **Cleared** result |
| 3 | Burning tile: small flames inside a jagged outline, labelled **Burning — 1/s**. When Water targets it, the Water skill shows **Water → Douse**. It ends in a splash labelled **Doused** | Same flames, jagged outline and **Burning — 1/s** label. The skill prompt and target card show **Water → Douse**; the result reads **Doused** |
| 4 | While active, a target protected by Earth shows a shield icon labelled **Earth — smothers Fire**. Beside the Fire skill: **Resisted ↓ −20%**, with **Wet**, **Earth shield**, or **Wet + Earth shield** naming the cause. After the hit, **Resisted ↓ −20%** appears with the damage number. Show one −20% label only when both apply | Same shield icon and **Earth — smothers Fire** label on the protected target. Beside the skill prompt and on the target card: **Resisted ↓ −20%**, with **Wet**, **Earth shield**, or **Wet + Earth shield** naming the cause. After the hit, **Resisted ↓ −20%** appears with the damage number. Show one −20% label only when both apply. The label ends when the Earth protection ends |

**Tile aiming (new controls).** Normal targeted casts need no new control.
- **Phone:** in combat or while sneaking, tap **Tile aim**, a button of at least 48 dp beside the skill buttons, then tap a tile to preview it. Tap a Fire, Water or Air skill to cast there. Tap **Tile aim** again to cancel.
- **Xbox, direct:** click the left stick to turn on tile aiming; the left stick moves a tile cursor. Hold **LT** and press the skill button to cast. **Y** inspects the tile. **B** or another left-stick click cancels. The binding is remappable.
- **Xbox, top-down:** move the cursor to the tile and choose **X** → **Skill**. This also queues the cast during a tactical pause.

- Runes: learn by studying 3 s or reading a tablet. `rune.keeping` (universal): inscribed on armor or a shield (`use.armor`, `use.shield`), blocks 4 damage of the next hit taken (new). `rune.reading` (universal): inscribed on a tool (`use.tool`), shows magical traces within 6 tiles for 10 s (new). Learning either also teaches both Rituals (new). Sources: Alderwen Teaching Court, Bellroot Cistern and Tavi's lessons.
- Inscription: outside combat, 6 s, 6 Mana, 2 Fatigue, 1 stone; one Rune per item; 5 activations; 5 s cooldown. Earns Inscription practice.
- Rituals, outside combat, 1 lead and up to 2 helpers within 3 tiles; 3 Fatigue each; Mana split evenly, remainder on the lead; two helpers give −25% time.
  - `ritual.camp_ward`: 15 s, 10 Mana, 1 wood, 1 fiber. For 5 minutes warns of hostiles within 4 tiles and prevents one camp interruption. If the player chooses one `trait.mana_dense` wood for it, the ward lasts 8 minutes (D54) [fixed].
  - `ritual.settling_circle`: 20 s, 12 Mana, 2 stone. Calms the Repeating Glade.
  - Ordinary materials for Runes, Rituals and campfires are chosen as in §3.13.
  - Materials, Mana and Fatigue are spent when it starts with no refund; cancelling before the start keeps them (D30) [fixed].

**Data:** affinity, revealed flag, Mana, known Runes and Rituals, per-item Rune and charges, active ward. **UI:** Mana bar, Journal → Runes, ritual preview. **Depends on:** combat, crafting.

### 3.12 Survival, camp and injuries
*Sources: D4, D12, D31, D53; R18, R34 §6; A11, A12, C13.*

**Hunger.** Satiety 0–100, falling 100 per day. Auto-eat below 60 outside combat, using own food, then a handover from an ally within 6 tiles, then camp food. Hungry < 50: travel Fatigue +25%. Starving < 15: no natural healing, sleep leaves at least 25 Fatigue. Nobody dies of hunger. No thirst [fixed]. A cooked meal gives Well Fed (−15% travel Fatigue) until the next sleep. Food is Stale after 3 days (75% value, rounded down) and Spoiled after 5.

**Fatigue.** +1 per 30 s walking on road, ×1.25 off-road. Tired 50–74: −5% speed. Weary 75–89: −15% speed, +25% recovery time on heavy attacks and dodges. Exhausted 90+: −25% speed, no sprint, heavy attack or dodge.
Short rest: 20 s, −10 Fatigue, +10% Health, once per 2 minutes. Sleep with bedroll −60; sheltered after a cooked meal −80; without bedroll −40 (new); bed clears all. Sleep heals clamp(40, 70, 50 + 2 × K(VIT))% Health.

**Camp.** 3×3 free tiles outside combat, not on owned land. Fire costs 1 wood. Safety Quiet, Exposed or Dangerous. Interruption chance per night 0%, 10%, 30% (new), only where hostile creatures live within 1 cell, at most once, never in the protected first camp. One action packs camp.

**Wounds.** At most one ordinary wound and one lasting injury.
| ID | Trigger | Effect | Recovery |
| --- | --- | --- | --- |
| `wound.bruise` | End fight ≤ 50% Health | None | 1 rest |
| `wound.sore_leg` / `wound.sore_arm` | End fight < 25%, or revived | −10% speed / +10% attack time (5% after 1 bandage); 50/50 which | 0.5 day treated, 1 day untreated |
| `wound.serious` | End fight downed | No sprint, +20% attack and gather time; untreated also −10% speed | Treated (1 bandage + 1 poultice) 2 sleeps; untreated 3 |
| `injury.lasting_arm` | After a serious wound | −2 STR, −2 DEX | See below |
| `injury.lasting_leg` | After a serious wound | −2 AGI, −2 REF | See below |

- Lasting chance % = clamp(10, 25, 20 − K(CON)) × severity scale (0.5, 1, 1.5). One roll per character per encounter, 50/50 arm or leg. Never in the first fight.
- A lasting injury has 4 points (new model that keeps R34's numbers). Penalty per stat = −0.5 × points. Relaxed halves that.
  - Medicine: 1 bandage + 1 poultice sets points to at most 2 and marks it treated. Each later sleep removes 1, fully healed after 2 sleeps.
  - Healer visit: 10 tallies, removes 1 point, once per character per day. Four visits fully clear it (D31, D53) [fixed]: 40 tallies over at least 4 different days. Medicine is faster, healing it after 2 sleeps.
  - Brace: while worn, halves the current penalty. It removes no points. One brace per character, worn outside the gear slots.
- K accepts fractional stats. Treatment takes 3 s and consumes items on completion.

**Data:** satiety, Fatigue, Well Fed, wound, injury points, treated flag, brace, camp and last shelter. **UI:** food-days indicator, camp panel. **Depends on:** time, items, combat.

### 3.13 Gathering, crafting and building
*Sources: D33, D38, D43; R05, R35, R45 §4.2; A17, A18, A21.*

- One gather action yields 1 item and uses 1 charge: 4 s by hand, 3 s with the right tier 1 tool. Contents in §4.5.
- Plants regain 2 charges per day while no party member is in that cell. A felled tree returns after 7 days with the same seeded age and trait. Trees do not age during play in this loop and keep their seeded age after regrowth (R49 §9; default to check in testing, §7.2). Stone deposits do not regrow (R35); renewable shore stones and merchants keep stone available. Fallen roadside trees from events do not return by themselves.
- Recipe inputs for raw materials and components are tag queries (R45 §4.2), so "any wood" means `all: [mat.wood, use.raw]`. Lists of tools and stations work the same way. With today's items this accepts exactly what the named inputs in §4.5 accept. Units come from the lowest value first. Each physical unit is still reserved and consumed once. Thick hide supplies 2 hide units, and surplus from that item is lost after a warning.
- Standing trees have one age each, chosen from the world seed (new): `age.old` on 20% of ordinary trees and 80% in and beside the Old Grove, `age.ancient` on half the trees in the Ancient Forest pocket, otherwise `age.young`. Trees on the opening route are all young and none is mana-dense. Old trees hold 8 charges and their actions take 1 s longer. Ancient trees cannot be gathered; each can be observed once for Observation practice and Trailwise steps.
- Rare mana-dense wood stays in this loop (D54). 2% of trees off the opening route are `trait.mana_dense`, 15% in the Ancient Forest pocket (new). Observing or gathering reveals the age and trait. The first unit taken in each growth cycle keeps `trait.mana_dense` and has 1.5× base value (D54). If the tree is ancient, one fallen branch with the trait can be picked up every 7 days. No trait wood appears while 200 such units exist in the world, whatever the gathering setting. Normal recipes, fuel and Rituals skip trait wood unless the player selects it. It stacks separately.
- Stations: hands, campfire, camp workbench, and the Asterisk workbench free of charge (D33) [fixed]. Work time 3 s by hand, 5 s at a station, 20 s for a structure (new). The hammer cuts structure and repair building time by 25% (new).
- Reserve inputs, station and output space before starting. Consume and produce once on completion. Cancelling earlier releases everything. Weight lost in crafting is logged as waste.
- Known from the start: sharpened stone, lashings, stone knife, bandage. Others appear when the character first carries an input, except recipes taught by Paths. Fishing nets 1 raw fish per 6 s at marked spots holding 6 charges.
- Durability 40. Lose 1 per gather, landed hit, or hit on armor or shield. At 0 the item is worn: half damage and armor, hand speed. Self repair uses 1 unit of the main material for +50%.
- Primitive Shelter and storage crate may be built only on unowned land away from roads, up to 3 of each per world (new). Neither founds anything. A crate holds 20 stacks and 120 weight (new). A shelter counts as sheltered camp. Odd jobs at Asterisk's construction yard give unlimited repeatable Construction work: one 5 s task, up to 20 per day, with no pay (new).
- Fishing, farming and trade actions feed the everyday Paths in §4.7. At the Orrel farm, after `quest.vw.farm`, up to 10 field tasks per day, 5 s each with no pay except the Seedwise perk (new).

**Data:** known recipes, active jobs and reservations, node deltas, structures. **UI:** crafting list with Can make first, tag filters and a preview of chosen inputs. **Depends on:** world, character.

### 3.14 Economy
*Sources: D7, D34, D39, D43; R36; A22.*

- Tallies are whole and non-negative, each amount in one purse, cash box or treasury.
- Market value = base × condition × market factor. Condition = 0.5 + 0.5 × durability fraction; stale food 0.5. Spoiled food and quest items cannot be sold. Any `trait.mana_dense` unit counts at 1.5× base value.
- Market factor = clamp(0.7, 1.5, stock × regional × seasonal). Stock = clamp(0.75, 1.4, 1 + 0.4 × (1 − stock / target)), recomputed per unit. Regional 0.9 for wood, fiber, berries and hide. Autumn −10% berries; winter +15% on `use.food` and +10% rain cape.
- Buy at 120%, sell at 70%. Unfriendly 130/60, Friendly 117/73, Trusted 115/75, Hostile refuses. One bargain per merchant per day succeeds at CHA ≥ 6 for 0.5 points × K(CHA). Total favorable adjustment ≤ 5. Notoriety 10–29 adds 10 points and caps sales at 50 per day; 30+ refuses.
- Round the total once: purchases up, sales down. Quotes hold 10 s. Barter uses the same two prices and settles the difference in tallies.
- Merchants keep 20% of morning cash. Each morning they buy up to their targets from the named producer, paying 80% of base (new) from their own cash. Off-screen producers add goods to their own stores each morning as recorded production.

| Merchant | Cash | Stock targets | Accepts |
| --- | --- | --- | --- |
| `npc.brenna_hollis` general trader, Asterisk | 200 | wood 20, stone 10, fiber 20, berries 20, fish 6, hide 4, arrow 20, knife 2, bow 1, shield 1, axe 1, rod 1, bedroll 2 | any sellable |
| `npc.corin_osk` healer, Asterisk | 120 | herb 10, bandage 8, poultice 6, brace 2 | `mat.herb` or `use.medicine` (herbs, medicine) |
| `npc.yara_mossel` herbalist, Mossel Rest | 80 | herb 8, bandage 4, poultice 4 | `mat.herb` or `use.medicine` (herbs, medicine) |

Starting treasuries (new): Survey Guild 300, Hearth Council 200, Orrel farm 60. Authored cash rewards total at most 60, plus generated ones. The caravan cash box holds 150.

**Sources and sinks.**
- Inflow [fixed cap 20]: each morning Asterisk and Mossel Rest each receive up to 20 new tallies, only as much as their treasury is below its starting amount, logged as outside trade. Treasuries top up their merchants to 50% of starting cash each morning.
- Services: bed 5 per person, NPC repair 3 plus material, healer visit 10. Half of each service fee, rounded up, leaves the economy as a recorded sink for upkeep and outside supplies; the rest goes to the provider (new).
- Fines: 1 fine unit = 5 tallies [fixed]. 10%, rounded down, is retired; the rest goes to the faction.
- Settlement upkeep: above its starting treasury, a treasury retires 25% of the excess each day, rounded up (new).
- A ledger records every creation and removal. One transaction ID per trade. The Asterisk workbench has no fee.

**Data:** purses, stocks, ledger totals, bargain days, recent transaction IDs. **UI:** two-sided trade screen. **Depends on:** crafting, factions.

### 3.15 Factions, storyteller and basic crime
*Sources: D8, D14, D21, D28, D36, D39; R13, R22, R23, R25, R38 §5.*

| ID | Faction | Start | Emblem |
| --- | --- | --- | --- |
| `faction.survey_guild` | Asterisk Survey Guild, separate partner guild at Asterisk (D28) | 0 | star |
| `faction.hearth_council` | Valewood Hearth Council | 0 | hearth |
| `faction.barkcutters` | Red Gulch Barkcutters | −20 | split axe |

The Adventurers' Guild owns Asterisk and is background only; it has no standing track here. Southmere and Hollenreach appear only in dialogue.
- Bands: Hostile ≤ −50, Unfriendly ≤ −15, Neutral ≤ 14, Friendly ≤ 49, Trusted ≥ 50. Small deed ±2, quest +6. Gains capped at +10 per faction per day. Where an authored outcome helps two factions, each change is direct.

**Storyteller.** Starts after `quest.vw.asterisk`, or after reaching Asterisk without guidance. Checks every 5 minutes. At most 1 major and 2 minor events nearby.
| Setting | Minimum gap | Chance of an event per check (new) | Hostile weight on `errand.threat` (new) |
| --- | --- | --- | --- |
| Calm | 8 min | 35% | 0.5× |
| Standard | 5 min | 50% | 1× |
| Eventful | 5 min | 75% | 1.5× |
10 minutes between major threats; same type not twice in one place within a day; none in the first 3 minutes after loading, in the protected camp, or at the Home Again finale. No new major threat while a solo character or two members are seriously wounded. Hounds, toll and road ambush never overlap. Ignored events end after 1 day.

**Caravan.** One cart runs Asterisk ↔ Mossel Rest each day, driven by `npc.esi_merret`, carrying up to 20 goods. The shipment holds 6 cargo units (wood or berries) taken from the sender's stores.

**Basic crime.** Only theft of marked owned items and the harvest spoiling in §3.9. Confirming shows "This belongs to X".
- Witnesses follow §3.22: an NPC who has the actor in its 120° cone within that witness's sight range (8 tiles, or 6 at night or in fog, at average Perception; D61). A witness reports in 60 s (new) to their faction, and only a report that identifies the actor counts. Notoriety per faction 0–100, +5 per reported theft, −5 standing. Unreported acts add nothing. Companions count as witnesses only if Protective and then object instead of reporting.
- Penalty: minor theft (value < 20) = return goods + 10 tallies, or a warning the first time if returned at once. Major theft or spoiling = 20 tallies + replacement value. Service alternative with no money (D39): 1 or 2 tasks of delivering 4 wood. Stolen goods keep provenance; merchants refuse reported ones. Settling a case removes 5 notoriety; otherwise −1 per 2 quiet days (new).
- Refusing to settle leaves the case open and the faction's merchants apply the restrictions above. No pursuit or arrest.

**Data:** standing, daily gains, notoriety, crimes, event instances, cooldowns. **UI:** faction list under Journal → People, event notices. **Depends on:** NPCs, economy.

### 3.16 Creatures
*Sources: D16, D24, D37, D43, D46; R28; A14, A30, A34.*

- Four habitats (§4.2) hold counts and update daily. Generated creatures are placed only in cells whose biome is in their species' `spawn_biomes` list; placed authored creatures keep their authored spots. +1 per species per day below capacity. At most 8 wild creatures are visible. A touched creature gets its own ID. Drops appear once.
- Compact card for every creature: species, role, state, condition word, observed behavior, food if known, and Perception as a word with its PERCEPTION stat value: **Dull** (1), **Ordinary** (5), **Sharp** (7) or **Keen** (9) (D61, D62, §4.4).
- One shared slot for a travelling tamed creature or, from F1, a bought mount (D37) [fixed]. It is separate from the Leadership cap (D46).
- Taming here covers `bond.tameable` creatures, the Fernback deer and the Greyroot hound. Diet is a query: `mat.produce` for deer, `mat.meat` for hounds, never `use.meal`. Approach by walking slowly, not sprinting. Offer food from the inventory: 2 successes for a deer and 3 for a hound, at least 60 s apart. A hound accepts only when it is alone, has not attacked, and the offering is placed from 4 tiles away. Sprint or combat ends the attempt. Other species show "Cannot be tamed".
- Orders: Follow, Hold, Retreat, Sneak. Greyroot hounds hear twice as far. Hound (`bond.brawler`) also Guard and an Ambush attack. Deer (`bond.carrier`) also Carry (15 weight, new). Bond 0–3 shown as Wary, Trusting, Loyal, Devoted; +1 per day fed (new). Eats 40 Food Value a day; unfed, it will not Carry or Guard.
- Full card: name, species, Health, hunger, bond, injuries, orders, carried goods, owner. A defeated tamed creature recovers like a companion and may take a lasting injury. Release outside combat returns carried goods. To swap, release the current one; stabling comes later.

**Data:** habitat counts, creature records, slot, rider and mount fields (empty until F1). **UI:** compact and full cards. **Depends on:** combat, party, world.

### 3.17 Saves
*Sources: D7, D13; R21, R41; A35, A36.*

- Three independent slots [fixed]. No character, item, tally or progress moves between worlds.
- Stores `SL_PlayerIndex` (key `User_<UserId>`) and `SL_Worlds` (keys `w_<id>`, `w_<id>_backup`, `w_<id>_premig`). World IDs are 20 characters.
- Write inline only; read both inline and split envelopes. Split writes are deferred to the later build that needs them (§5.3). Autosave every 3 real minutes. Event saves (recruit, Path Tier, quest done, combat end, rest, succession) coalesce for 15 s. Also Save and quit, leaving, and shutdown. Active stealth state is saved (§5.3). Refresh the backup every third autosave.
- Session lock lease 10 minutes, renewed every 3, checked on every write. A failed read never creates a world. Replacing a world builds the new one first and then swaps the slot. Deleting asks for confirmation and is final after it.
- Load validates everything before writing, resolving retired tag IDs through the alias table. Incompatible saves are refused untouched.
- Each world may hold a small optional `codex` block for codex facts that are not already saved (D73, §3.24, §5.3). It ships in the slice and is omitted when empty.

**Data:** §5.3. **UI:** Continue, Worlds, Save and quit, save indicator. **Depends on:** core.

### 3.18 Controls and UI
*Sources: D43, D63; R01 §10, R06, R39, R45 §4.4; A31, A32.*

The System menu has six tabs: Status, Paths, Journal, Map, Messages, Codex (D72) [fixed]. Crafting opens from Inventory or a station; the game menu holds World rules, Settings, Field Guide and Save and quit. The Field Guide entry opens the Codex tab (§3.24). Opening a menu does not pause; a Pause to read control is offered. Inventory, crafting, Paths, Journal, Map and People offer a Filter button with tag chips: up to 8 chips per screen, chosen from the families that screen uses. Chips within a family widen the list and chips across families narrow it. Details show an entry's tags as labelled chips. Selecting a chip shows its player description. Compact cards show up to three tags and hide `rarity.common`; other rarities are labelled by context, such as **Item rarity**. Filters, sorting, search and counts use only known tags (R45 §4.4–§4.5).

Tile aiming for element interactions is described in §3.11, and stealth controls in §3.22. Default bindings (new where R06 and R39 leave them open). Buttons reserved by the platform are never bound. Because Class rewards can add slots beyond 4, LT + D-pad left/right pages to a second set of skills.
| Action | Touch | Controller, direct | Controller, top-down |
| --- | --- | --- | --- |
| Move / cursor | Left stick / tap | Left stick | Left stick |
| Camera | Drag | Right stick | Right stick; LT/RT zoom |
| Interact / confirm / move order | Context button | A | A |
| Dodge / cancel | Dodge button | B | B (undo while paused) |
| Attack (hold for heavy) | Attack | X | X opens Orders |
| Block in combat / Orders outside combat | Block / Orders | Hold RT | X opens Orders |
| Skills 1–4 | Four buttons | Hold LT + A/B/X/Y | In Orders |
| Inspect | Inspect | Y | Y |
| Switch member | Portrait | LB / RB | LB / RB, both = all |
| Tactical pause | Pause | D-pad down | D-pad down |
| Switch view | View button | View button | View button |
| System menu / pack | System | D-pad up (tap) | D-pad up (tap) |
| Speed / rotate | Speed button | D-pad right speed, left sprint toggle | D-pad left/right rotate; speed in Orders |
| Game menu | Menu | Hold D-pad up about 0.5 s (D63) | Hold D-pad up about 0.5 s (D63) |
| First / third person | Zoom button | Click right stick | — |
| Sneak | Sneak button | Hold RT + X outside combat | Click right stick |
| Tile aim | Tile aim button | Click left stick | X → Skill |


On Xbox, holding D-pad up for about 0.5 seconds opens the game menu, because Roblox reserves the Menu button; a tap on D-pad up still opens the pack (D63). While a menu, the Orders list or the pack is open, D-pad up only moves the selection. The pack is the Pack / Save panel in the current build.

Menus: A confirm, B back, bumpers change the innermost tabs, LT/RT change character. Touch targets ≥ 48dp with 8dp spacing. Handovers need adjacency; Walk over closes the distance and then asks to confirm. Destructive confirmations focus Cancel. Phone layout is landscape. Keyboard and mouse get only a basic developer mapping.

**Companion setup (D65).** Opened from Orders → Companion behavior, or from the game menu. It is a list screen with no dragging and no new button binding: tap on phone, or D-pad and A on Xbox, with B to go back. One row switches member. The field page lists the five presets and two rule slots; choosing a slot opens the list of rules. The settlement page shows one row per job, and each press cycles its priority through 1, 2, 3, 4 and Off. The schedule is shown in six 4-hour blocks, and each press cycles Work, Free and Sleep. Ready-made schedules fill the day in one press. Every value is written as text, never shown by color alone.

**Data:** UI state is client-only except bindings in preferences. **Depends on:** each system it shows.

### 3.19 Accessibility
*Sources: D17; R43; A42.*

- Controls: one remapped controller layout with swap on conflict, swap sticks, mirrored touch layout, button size 100/125/150%, opacity 50–100%, hold or toggle for sprint, block and sneak, a Vision cones setting and shaped notice icons (§3.22), press-to-start for held interactions, and a button alternative for every gesture.
- Text: Follow Roblox or 100–200%; minimum 16 px phone and 26 px at 1080p; 4.5:1 contrast, 3:1 for large text; high-contrast mode.
- Color: red-green and blue-yellow palettes. Every cue also has shape, label or icon (R43 §4).
- Motion: shake 0/25/50/100% (default 50), bob off, no motion blur, no rapid flashing, field-of-view offset −10..+10, cut transitions, invert, and one Reduce motion switch.
- Assists, all off by default except the opening offer: auto-pause on combat start, on downed ally, on new enemy. Assisted targeting on by default. Captions default to Important. Dialogue is text and advances manually. Assists never change rewards.
- Stored in `Prefs_<UserId>` inside `SL_PlayerIndex`, separate from worlds. Offered on first launch.

**Depends on:** UI, storage.

### 3.20 Presentation and audio
*Sources: D69, D70; R05 §5, R08, R40; C11.*

Priority: characters, interactions, nodes and structures, routes, terrain, decoration. Decorations never imitate usable objects. Road, bridge, ford and deep water look distinct. Audio cues are named by stable keys from R40, such as `aud.magic.fire`, with blank asset IDs; a missing sound is silent and its caption still shows. Limits: 16 sounds on phone, 32 on Xbox. Separate music, effects and ambience volume. Suspicion, investigation, alarm, knockout and ambush have their own keys, `aud.stealth.*` (new). Brush used as soft cover and ambush signs look distinct from decoration.

**Rig and look (D69).** The player, companions, NPCs and humanoid foes share the standard R15 layout: 15 body parts joined by 15 Motor6D joints under a root part. Beasts keep their own shapes. The look is low-poly and stylized, using flat colours, Roblox PBR materials or SurfaceAppearance, Future lighting, and outlines and post effects tuned for phones. Character creation looks (§3.4) recolour and scale this rig.

**Animation (D69).** Full attack and skill animations come eventually. Until uploaded animations exist, clips (idle, walk, attack, skill, dodge, knockout, carry) are keyframe tables in shared data that drive the Motor6D joints on the client. Gameplay asks for a clip by name. If the manifest holds an uploaded Animation for that name, it plays instead, with no gameplay change. Timing, hits and positions stay in the core, and clips freeze on pause.

**Meshes (D70).** Meshes are made by us in Blender or taken from verified CC0 libraries, with source and license recorded for each, and uploaded to the owner's Roblox account through Open Cloud. Only IDs returned by an upload go into the single manifest `shared/data/assets.luau`. Each mesh use has a primitive fallback, used when the ID is blank or the mesh fails to load. The owner reviews a preview sheet before a batch is uploaded. Style, budgets, naming and moderation are in [asset-pipeline.md](asset-pipeline.md).

### 3.21 Tags
*Sources: D19, D29, D43, D48–D52, D54, D55; R01 §8.3 and §11, R07, R41, R45, R46–R50.*

Every kind of content in §4 carries tags from one master registry (D43) [fixed]. R45 holds the full list, the matching rules and governance. Of its 188 tags in 22 families, 149 are active here and 39 are reserved for later, 15 of them elements.

- **One registry.** Every tag ID used anywhere must exist in `shared/data/tags`. No rule or definition invents its own. IDs are never renamed or reused.
- **Purpose.** Each tag drives a rule or a named filter. Purely decorative scenery is not tagged.
- **Effective tags** are resolved in order from the type tags on the definition and tags derived from typed fields (damage, danger, kind); inherited tags (a recipe from its output, an NPC from its job); generated and acquired instance tags; tags derived from current state (affinity, human age, the cell's biome, an event's cause); and implicit defaults.
- **Inheritance** goes one step only. The source passes on its own type tags and nothing it inherited.
- **Biomes.** `spawn_biomes` says where a creature or object may spawn. Its Biome tag is the biome where it actually is.
- **Queries** are `{all, any, none}` with at most one level of `oneOf`. An entity counts once, and results come back in stable ID order. An invalid query matches nothing.
- **Stored instance tags** are limited to 2 per record. In this loop only `trait.mana_dense` on wood is ever stored. `errand.threat` on a robbed cargo is derived from the event's saved cause.
- **Consumers:** Class scoring and step sources (§3.5), damage types and status limits (§3.10), Rune targets, affinity gating and element interactions (§3.11), recipe inputs, tools, stations and trees (§3.13), prices and merchants (§3.14), event weights (§3.15), diets, taming and orders (§3.16), light, cover and ambush sites (§3.22), stat spreads and understudies (§4.3), and filters (§3.18).
- **Visibility.** Every tag is `public`, `discoverable` or `internal`, and each visible tag has a player description (R45 §3).
- **Gradual discovery.** Clients receive only tags for facts the player knows (R45 §4.5). A tree's trait appears on Observation or gathering; an Observation check for a less obvious property uses K(PERCEPTION) + Observation − 1 (D62). An NPC's job tags follow the inspection levels in §3.9, and their element stays hidden until their affinity is known. Each inspected entry with learnable hidden tags shows one **Unknown** marker with the hint "There is more to learn about this.", never a hidden name or count (D55) [fixed]. It disappears when every learnable tag is known; internal tags and secrets never trigger it. Filters, sorting and counts use the same view.
- **Excluded subjects.** No tag describes morality, ancestry or the nature of the Great System.
- **Limits.** Tags add no progression by themselves. No required quest step or first-loop Path depends on an element or a rare trait.
- Proficiencies, factions, groups, Runes, Rituals, stations and statuses carry the tags listed in R45 §8.
- Stealth adds no new tag IDs. The Stealth proficiency and the Path of the Quiet Step (D57) are assigned existing tags in R45 §8. Sneaking, notice states, knockouts and carrying are typed state. Basic stealth actions reuse `role.stealth` and other existing tags (§4.8); `civic.outlaw` never decides lawfulness by itself.

- **Codex (D71–D75).** The Codex tab shows learned tags under Learned Knowledge and follows the same gradual discovery: the server sends only known facts, with the one **Unknown** marker (§3.24).

**Data:** registry, alias table, per-definition `tags` and `spawn_biomes`, optional saved `tg`. **UI:** filter chips and labelled chips with descriptions on details. **Depends on:** core.

### 3.22 Stealth, ambushes and knockouts
*Sources: D4, D5, D14, D20, D21, D44, D46, D47, D50, D52, D55, D56, D57, D58, D59, D60, D61, D62; R13, R17, R20, R23, R27, R29, R34, R43, R51.*

D56 [fixed] puts stealth in the game: sightlines, ambushing and being ambushed, a notice meter, and non-lethal takedowns. D57–D62 [fixed] add a Stealth proficiency and the entry tiers of a stealth Profession Path, confirm the S7 stealth scope and the Calm road-ambush warning, add carrying knocked-out adults, scale each observer's sight range by its Perception, and make Perception the 12th core stat. This section is the first-loop core from R51, changed where D57, D60, D61 and D62 differ from it (§8). Deferred parts are in §1.5. Every number is tunable. No stealth encounter needs an element, a check, or a companion, and no world setting is added.

**Detection.** The server applies the same rules to the party, enemies and other NPCs.
- **Sight:** a **120°** cone in front of the character's facing, never the camera's. At average Perception, range is **8 tiles** by day, dawn and dusk, and **6 tiles** at night or in fog. Each observer's range scales with its Perception (D61, below). Alerted or Searching observers add 2 tiles after that scaling (10, or 7.5, at average Perception), within the 12-tile cap.
- **Perception (D61, D62).** Perception is the 12th core stat, `stat.PERCEPTION` (§3.4). A person's Perception is **Perception = K(PERCEPTION) + Observation − 1**; an unlearned Observation counts as 1, so PERCEPTION 5 with Observation 1 gives 0, the average. This replaces the D61 reading from WIS. A creature uses its PERCEPTION stat from its definition (§4.4), with no Observation added: Perception = K(PERCEPTION), so Dull 1 gives −4, Ordinary 5 gives 0, Sharp 7 gives +2 and Keen 9 gives +4, the same values as before.
  - Perception factor = clamp(0.75, 1.25, 1 + 0.025 × Perception). Each point changes range by 2.5%, so ±10 reaches the ±25% bounds.
  - Range = min(**12**, base × Perception factor + alert bonus). Base is 8 by day, dawn and dusk, or 6 at night or in fog unless the target is lit. Alert bonus is 2 for an Alerted or Searching observer, otherwise 0.
  - Examples: Perception 0 gives 8 by day and 6 at night; +4 gives 8.8 and 6.6; +10 or more gives 10 and 7.5; −4 gives 7.2 and 5.4; −10 or less gives 6 and 4.5. An Alerted observer at +10 reaches 12 by day, the cap, and 9.5 at night.
  - Perception scales cone reach and, through the existing skill multiplier below, the seen fill rate. It does not change the 120° angle, close awareness (1.5 tiles), soft cover (2 tiles), hearing, or the road-ambush Observation checks, which use the checker's own Perception separately (below).
- Characters more than 2 tiles apart vertically cannot see each other.
- **Close awareness:** within 1.5 tiles, an observer notices a target in any direction with a clear line. A sneaking or still target inside the rear 120° is exempt, which allows an approach from behind.
- **Solid blockers:** standing trees, rocks, walls, closed doors and other obstacles whose definition sets `blocks_sight`. Low fences and fallen road trees do not block sight; nor do water, fords or characters. A line through the shared corner of two blocking tiles is blocked.
- **Soft cover:** authored brush patches whose tiles set `soft_cover`. While sneaking or still inside one, a character is seen only from 2 tiles or less. Walking or sprinting gives no concealment, and soft cover never blocks arrows. The patch outline shows while sneaking.
- **Light:** a target within 4 tiles of a lit lamp, fire or carried torch (`use.light`), with no solid blocker between, is seen at the observer's full daytime range, after Perception scaling, even at night or in fog. Turning a carried torch off or on takes 0.5 s.
- **Rain** changes nothing here.

| Movement | Speed before §3.3 modifiers | Seen fill | Noise radius | Heard fill per s |
| --- | --- | --- | --- | --- |
| Still | 0 | ×0.5 | 0 | 0 |
| Sneak | 0.5× (1.5 tiles/s); no Fatigue | ×0.6 | 1.5 tiles | 20 |
| Walk | 3 tiles/s | ×1.0 | 4 tiles | 30 |
| Sprint (ends sneaking) | 1.4× (4.2 tiles/s) | ×1.5 | 8 tiles | 60 |

- A character carrying a person makes the noise of walking, or of sneaking if sneaking, and cannot sprint (Carrying, below).
- **Stealth and noise (D57).** While sneaking, noise radius = max(**0.75**, 1.5 − 0.05 × (Stealth − 1) − 0.025 × (0.7 × K(AGILITY) + 0.3 × K(DEX))) tiles, before the road, terrain and load changes below. At Stealth 1 with average stats it is 1.5; at Stealth 10 it is 1.05. Walking and sprinting noise does not change with Stealth.
- Walking and sprinting noise is +1 tile on road and −1 off-road or in soft cover. A Heavy or Overloaded character adds 1 tile to any movement noise. Noise is heard in all directions, at half radius through a solid blocker. Bow shots and harmful spells make 8 tiles of noise.
- Greyroot hounds, wild or tamed, hear at twice the radius.
- **Distract:** toss a pebble up to 6 tiles. It uses no item, takes 1 s and has an 8 s cooldown for the whole party. Listeners within 6 tiles go up to 60 if their meter is lower.

**Steam and Air (D52).** Unchanged from §3.11. Fire on Wet makes Steam on 1 tile for 3 s. Any sight line that starts in, ends in or crosses it is blocked for both sides, including close awareness and crime witnesses. Sound and movement pass through. Air clears 1 Steam tile immediately. While sight is blocked an observer keeps only the last known position, and the meter follows its normal decay. When Steam ends, the meter carries on from its current value; returning sight neither resets nor fills it. Combat telegraphs stay visible. Element resistance does not affect sight or sound: Wet ground and an Earth shield each cut Fire damage by 20%, at most −20% together, and no element interaction adds damage.

**Notice meter.** Each observer keeps a 0–100 meter for up to 4 opposing targets.
- Seen fill per second = (20 + 60 × (1 − distance ÷ range)) × movement × skill.
- Skill = clamp(0.70, 1.30, 1 + 0.03 × (awareness − concealment)). Awareness is the observer's Perception (D61, D62): K(PERCEPTION) + Observation − 1 for a person, or K(PERCEPTION) for a creature. Concealment = **0.7 × K(AGILITY) + 0.3 × K(DEX)** + Stealth − 1 while sneaking or still, otherwise 0 (D57). An unlearned proficiency counts as 1. Agility therefore counts for 70% of the stat part and Dexterity for 30%.
- **Net detection (D57, D61).** Seen fill per second = (20 + 60 × (1 − distance ÷ range)) × movement × skill, with range and skill as above. Both multipliers are clamped, so neither side runs away: range stays between 75% and 125% of base and at most 12 tiles, and skill stays between ×0.70 and ×1.30. Stealth never shrinks the observer's range; it only slows the fill and, while sneaking, the noise.
- Examples at 4 tiles by day, with Perception 0 and Stealth 1 unless stated: walking fills in 2 s and sneaking in about 3.3 s. Against a Perception +10 observer, range is 10, so the same 4 tiles fills faster: walking about 1.8 s and sneaking about 3.0 s. A sneaking target with Stealth 5 and AGILITY 8, DEX 6 (concealment 0.7 × 3 + 0.3 × 1 + 4 = 6.4) against Perception 0 gives skill 0.81, so sneaking fills in about 4.1 s. The best case for the target, skill 0.70, takes about 4.8 s; the worst, skill 1.30, about 2.6 s.
- Sight and sound in one tick use only the larger increase. Sound alone stops at 80 unless it is an attack.
- At 4 of 8 tiles, with equal skills, sprinting fills the meter in about 1.3 s.

| State | Enters at | Behavior | Leaves |
| --- | --- | --- | --- |
| Unaware | 0 | Keeps its routine. 1–19 shows only a faint arc | 20 → Suspicious |
| Suspicious | **20** | Stops 1 s, faces the last known position, then carries on | 60 → Investigating; 0 → Unaware |
| Investigating | **60** | Walks to the last known position and looks around for 3 s. For a noise, 1 of a pair or 2 of a group of 3–4 go; the rest turn to watch | 100 → Alerted. After looking, 10 s without reaching the spot, or 16 tiles from its anchor → Calm-down |
| Alerted | **100** or being attacked | Combat starts from current positions and the alert is shared. Stays at 100 while in contact | 3 s without seeing or hearing the target → Searching |
| Searching | Lost contact, or an ally's call | Meter 80. Checks up to 2 points within 3 tiles of the last known position | Refills to 100 → Alerted. After 5 s (8 s total without contact) or 16 tiles from its anchor → Calm-down |
| Calm-down | 40 | Walks back to its routine or patrol and falls 10 per s to 0 in 4 s | New evidence raises the meter; 60 → Investigating again |

- Below 60, decay starts 2 s after the last evidence, at 10 per s. Investigating holds at 60 or above until it ends.
- An attack, or a knockout attempt its target sees, sets that target's meter to 100.
- Calm-down ends the fight, so the escape limits of §3.10 (8 s, 16 tiles) still hold.
- **Peaceful NPCs** ignore ordinary walking and footsteps. Sneaking in view builds their meter: they look at 20, a guard questions you or a resident steps back at 60, and at 100 a guard challenges you or a resident moves away. Sneaking alone is never a crime and adds no notoriety. Crimes are covered under Witnesses.
- **Creatures** use the same meter. Deer flee at 100. Mossbell gives its warning first. A slow approach to tame a deer, or to feed a lone calm hound, does not fill its meter (new, keeps §3.16 working); sprinting does.
- **Party as observers:** at 20 the player gets a general direction toward a hidden enemy, at 60 an approximate area, and at 100 it is revealed to the whole party. Hidden enemies are not marked or sent to the client, even when the top-down camera pans over them.

**Shared alerts.** Suspicion and investigation stay with the one observer. On becoming Alerted, an NPC starts a 1 s call shown as a labelled ring; stopping the NPC during the call prevents it. Allies of the same group within 8 tiles (4 through blockers) learn the last known position. One that cannot see the target searches from meter 80 and calls onward only after becoming Alerted itself. Party companions exchange calls with the same delay and radius, although the player sees an enemy as soon as any member reveals it. At most 4 enemies engage (§3.10); others wait outside the fight.

**Witnesses, notoriety and justice.**
- A witness is any conscious NPC with the actor inside its cone and range, on a clear line, when the act happens. Close awareness counts as sight.
- The witness identifies the actor within half its range, or if they have Met (§3.9). Otherwise it has only a description. Only an identified report adds notoriety (§3.15). Hearing a crime draws an investigation and identifies no one.
- The report reaches the faction 60 s later. If that witness is ever knocked out, its timer pauses until it wakes; other reports are unaffected. Finding evidence without knowing who did it opens an unknown-culprit case worth 0 notoriety. Alert calls are not crime reports, and each faction counts an act once. The penalty and service alternatives of §3.15 apply, with no pursuit or arrest.
- Knocking out or ambushing a Barkcutter who is guarding a captive, holding stolen cargo, setting an ambush, demanding a toll or attacking is lawful and adds no notoriety. `civic.outlaw` alone never makes a target lawful; someone who has withdrawn is not a valid target. The prompt shows **Hostile — no crime**.
- An Alerted NPC who identified someone remembers the encounter for 1 day and starts at 20 on meeting them again. A knockout never supplies the hidden motive of D21, which stays limited to §3.9.

**Setting an ambush.**
1. Press Pause in any view. Changing view never pauses (D5).
2. Queue Sneak moves to cover, then choose **Ambush** and give each member an **Attack** or **Knock out** on a known target. Up to 3 people and 1 hound take part; only one knockout per target. Each order uses one of the 4 queue slots (§3.8).
3. Pick **All in position** (default) or **On my signal**, and check each route, range, line of sight and expected bonus.
4. On resume, members move and hold. All in position starts everyone in the same step, 0.2 s after the last is ready. On my signal waits for **Start ambush**, with a reminder after 30 s.

- If a target has moved out of reach, that member adjusts up to 2 tiles. If still unreachable under All in position, the plan cancels with **Target moved** and everyone stays hidden; under On my signal only that member holds.
- If any enemy of the target group becomes Alerted first, the plan cancels with **Ambush discovered** and members defend themselves. Suspicion alone does not cancel it. The game pauses for this only with an auto-pause assist on (§3.19).
- Simultaneous openers resolve from one snapshot taken before anyone is alerted. Extra attacks on a target that surrenders or is knocked out are dropped without spending an arrow.
- Solo players use the same plan. Under direct control, a strike without pausing also counts if the target group is not Alerted and the player is sneaking or unseen.

**Opener bonus.** Each enemy can take it once per encounter, from the single opening step.
- **+20%** additive damage. From the side or rear, use the larger of this and the +15% flank bonus, never both; the attack is still unblockable. The +50% additive cap holds.
- Rolled hits gain +10 hit inside the 50–95% clamp. Direct strikes always connect under D44 and get no crit conversion from this bonus.
- The target's first attack is delayed 0.5 s and keeps its full telegraph.
- The same enemy can be ambushed again only 60 s after returning to Unaware. Barkcutters get the same bonus when they ambush the player.

**Barkcutter road ambushes.** `event.vw.road_ambush` (§4.6) places existing generated outlaws (§4.3) at one of the ambush sites in §4.2, at least 20 tiles from the party and out of sight.
- Two physical signs lie 16 and 8 tiles before the site on each approach: scattered cart goods and a split-axe marker or cut branches. Any player can examine them. They never appear without an ambush.
- The first time the nearest member comes within each distance, every conscious person checks K(PERCEPTION) + Observation − 1 (D62). At night or in fog, a member needs a clear line to a sign.

| Distance | Difficulty | Success |
| --- | --- | --- |
| 12 tiles | 10 | Spots every Barkcutter and one safe way out |
| 8 tiles | 5 | Spots every Barkcutter |
| 4 tiles | 2 (D66) | A last-moment glimpse. That member is braced, so the opener against them gets no bonus, and the warning grows from 1.5 s to 2.5 s (new; see §8) |

- Checks happen once per event. A successful companion calls it out. A tamed hound warns at 8 tiles without revealing positions.
- **Spotted early (12 or 8 tiles):** go around, leave, counter-ambush, or tell the caravan driver, wherever she is before the event ends, for +2 Hearth Council standing (new). The Barkcutters let a retreating party go. Coming within 3 tiles, they step out and offer: pay 5 tallies, talk (Hard Persuade), or fight.
- **Not spotted early:** at 4 tiles they spring out with a directional arrow, a caption and **Ambush!**, 1.5 s before attacking. The player may pause in that window.

| Storyteller | Event | Barkcutters | Cooldown after it ends |
| --- | --- | --- | --- |
| Calm | Minor roadside warning. One Barkcutter in plain view offers turn back or talk (Easy, new). No attack unless the player attacks | 1 | 40 min |
| Standard | Major | up to 2 | 20 min |
| Eventful | Major | up to the encounter budget | 15 min |

One road ambush at a time, never alongside hounds or a toll, and never in a settlement, a protected camp or the opening. All limits in §3.15 apply and the cooldown survives reloading. Outlaws use only those free of an active quest or event; if fewer are free, the group is smaller, and with none free the event is skipped (new).

**Knockout.** The only takedown in this loop.
- **Needs:** sneaking, within 1 tile and inside the rear 120° of a target, at most 0.5 tile apart vertically, nothing solid between. The target is Unaware, Suspicious, Investigating or in Calm-down and cannot see the attacker. Against Alerted or Searching targets, fight until they surrender.
- **Takes** 1.2 s and 2 Fatigue, needs no weapon and always succeeds if completed. Damage, moving, or the target turning to see the attacker interrupts it, making 4 tiles of noise and alerting the target. Cancelling in the first 0.4 s is silent.
- **Lasts 60 s** and removes no Health. It ends early if an ally spends 2 s waking them or if they take damage. Sleep skips past it. On waking they investigate their surroundings at 60 and cannot be knocked out for 30 s.
- **Presentation:** a brief hold from behind around the shoulders, after which both lower and the target rests on the ground. It is bloodless and non-graphic, with no strikes and no close-ups. A **Knocked out** label shows the time left. Reduce motion replaces the hold with a short fade.
- **Valid targets:** adult active hostiles whose definition allows it. Never children, peaceful people, party members, surrendered, downed or already knocked-out people, creatures, or anyone holding an essential quest role. Toren Kestil holds such a role and is excluded. Companions knock out only on an order. Enemies never knock out the party this way.
- A knocked-out person stays where they fall unless someone carries them (Carrying, below). Soft cover hides them beyond 2 tiles. An ally who finds one wakes them.
- A knocked-out person counts as defeated for that fight's outcome and gives no loot. Waking with no active allies left, they offer **Talk**, **Let go** or **Leave**, then withdraw like released captives.
- **Spared:** a generated Barkcutter knocked out and let go can be recruited by the Reformed route when they meet again awake: offer them honest work. Being spared gives a +1 recruitment modifier in place of their existing one, never above +1. The usual score and blocks apply, and Toren's route is unchanged.

**Carrying (D60).** Any adult the player can knock out can be carried. In this loop that means hostile adults who allow knockouts, and it widens on its own if knockouts of peaceful NPCs are added later. Carrying is bloodless: there is no harming, dropping from height or other lethal action.
- **Pick up:** stand within 1 tile of a knocked-out person, at most 0.5 tile apart vertically, with nothing solid between. It takes 1 s, works while sneaking and makes no extra noise. One person at a time per carrier. Companions carry only on an order.
- **Move:** the carrier moves at **1.5 tiles/s** before terrain, load and wound modifiers, the same as sneak speed and half of walking. No sprint. No attacking, harmful spells, knockouts, distractions, gathering or other interactions while carrying. Sneaking is allowed and keeps sneak noise. The carried person adds no inventory weight.
- **Set down:** one action on a free adjacent tile, taking 0.5 s. The carrier also sets the person down if the carrier is downed, starts a dodge, enters dialogue or trade, or if the person wakes.
- **Hiding:** there are no dedicated hide spots in this loop, so hiding stays deferred. Setting someone down inside an existing soft-cover patch uses the normal rule: observers see them only from 2 tiles or less.
- **Waking:** the normal 60 s timer keeps running while carried, with no pause or extension. Carrying does not wake them. If they take damage they wake, as usual. On waking they are set down where they are, investigate at 60 and cannot be knocked out for 30 s.
- **Outcomes:** carrying never counts as harm, adds no notoriety and never removes a witness's knowledge. A carried person still counts as defeated for that fight. Moving a spared Barkcutter does not change the Reformed route.
- **Save:** the carrier's record stores who they carry, and the knockout timer is already saved.

**Growth (D57).** Sneak, Distract, Ambush, Knock out, Pick up and Set down are basic actions for every character and use no skill slot. Quiet movement grows the new **Stealth** proficiency (`prof.stealth`), not Tracking, and feeds the stealth Profession Path **Path of the Quiet Step** as well as three existing Paths.
- **Stealth practice:** 1 practice, once per encounter and hostile group, for each of: sneaking within an unaware hostile observer's sight range and leaving it without that observer reaching Suspicious; slipping past a hostile group to safety without alerting it; a successful ambush opener; a successful knockout; and avoiding detection in a road ambush, meaning the event ends, by going around, leaving or winning unseen, without any party member being detected by its Barkcutters. The usual throttle of 3 paid repeats per action and target per 60 s applies. Toggling sneak, carrying and setting down earn nothing by themselves. The member who first spots a road ambush early still earns 1 Observation practice. Tracking no longer earns practice from stealth.
- **What Stealth scales:** concealment in the skill multiplier, +1 per level above 1, and sneak noise radius, −0.05 tile per level above 1 down to 0.75 (both above). It does not change an observer's range.
- **Path of the Quiet Step** (`path.quiet_step.basic`, Profession): offered after the first Stealth practice. Steps at ×1 for each paid Stealth practice event while it is equipped. This loop includes **Tier I** at 10 steps, minor perk Soft Tread: sneak noise −0.25 tile, within the 0.75 floor; and **Tier II** at 30 steps, +1 AGILITY. At 60 steps progress holds, and the Path shows "Further tiers are not available in this version". Tiers III–V, completion and any follow-on are deferred. Because Tier III is out of reach here, this Path cannot unlock the dedicated Profession slot in this loop; other Profession Paths still can. Its 2 reached tiers give 4 Insight.
- Path steps at ×1 (§4.7): Trailwise for the first unnoticed passage past each hostile group; Lone Hunt for an opener or knockout with no ally within 12 tiles, in place of that hit's normal step; Shieldmates for a knockout or distraction that assists another member's ambush. Unlocks, tags and rewards are unchanged.

**Controls.** All are remappable, and no existing binding is removed.
| Action | Phone | Xbox, direct | Xbox, top-down |
| --- | --- | --- | --- |
| Sneak on or off | **Sneak** button by Orders | Hold RT + X outside combat (new); else in Orders | Click right stick (new); or X → Sneak |
| Sneak whole party | Orders → All → Sneak | Orders → All | LB + RB, X → Sneak |
| Knock out | Context **Knock out**; one tap runs it | A on the prompt | X → Knock out, A on target |
| Distract | Orders → Distract, tap tile | Orders → Distract, aim, A | X → Distract, A |
| Plan ambush | Pause → Orders → Ambush; tap member, tap target | D-pad down, X → Ambush; LB/RB member, Y target, A assign | Same |
| Start ambush | **Start ambush** button | Orders → Start ambush | X → Start ambush |
| Cancel | Cancel button | B | B |
| Torch on or off | Orders → Light | Orders → Light | X → Light |
| Pick up | Context **Pick up** beside a knocked-out person | A on the prompt | X → Pick up, A on target |
| Set down | Context **Set down** while carrying | A | X → Set down |

While paused in direct control, X opens Orders. Each character keeps their own sneak state; followers copy the leader unless given their own order. While sneaking behind a valid target, Knock out replaces Interact, which stays in Orders. Beside a knocked-out person, Pick up takes the context button; while carrying, Set down does, and the Orders entries stay available. Members waiting in an ambush or sneaking do not Forage or engage on their own (new).

**Display.**
- First person: an exposure label under the reticle (**Hidden**, **Being noticed**, **Detected**), meters over known watchers, edge arrows, and one cone for the selected watcher while sneaking or inspecting.
- Third person: the same, with cones for up to 2 nearby known watchers while sneaking.
- Top-down: up to **4** vision cones on phone and **6** on Xbox, taking the selected watcher, then the highest meters, then the nearest. Sneak routes are dashed and ambush lines join each member to a target.
- Cones are cut from the same grid the server uses. A short ring shows a noise someone can hear, and **Checking here** marks an investigation spot. **In light**, **In darkness** and **Soft cover** appear while sneaking. The **Vision cones** setting is Off, Selected or Automatic (default) and never changes detection.

**Accessibility.** Every state has its own icon and a written name: Unaware an empty ring, Suspicious a half-open eye, Investigating a diamond with **?**, Alerted an open eye with **!**, Searching a magnifier, Calm-down a downward chevron. The ring fills and color only adds to this. Sneak toggles by default or can be held. Knock out and ambush planning need no hold or gesture. Markers have 3:1 contrast; §3.19 sizes apply. Calls and ambush warnings are captioned. Reduce motion swaps pulses for steady outlines and stepped meters. Attack warnings draw above stealth overlays.

**Performance.** Targets inside the §5.4 budgets.
| Observers | Update rate |
| --- | --- |
| Engaged, or within 16 tiles of the party | 5 Hz, up to 4 targets |
| Over 16 to 32 tiles | 2 Hz, up to 4 targets |
| Beyond 32 tiles, or in the Reduced or Abstract tier | No sight checks |
- Server detection ≤ **0.5 ms** per frame inside the 3 ms AI budget; its tag lookups count toward the 0.3 ms tag limit. At most 4 observers and 16 pairs per server frame. Expected load is 84 updates per second of 240 available.
- Test distance and height, then cone, then walk the tile grid. Raycasts are only for blockers the grid cannot hold. Footsteps merge into one noise per mover every 0.2 s. Two non-party NPCs check each other only during an event within 16 tiles of the party. Attacks always test sight at impact.
- Client cones ≤ 0.3 ms per frame, 12 rays each, rebuilt at up to 5 Hz on phone and 10 Hz on Xbox, at most 2 rebuilds per frame, with no added lights. Meters are sent at up to 5 Hz for known watchers only.
- **Downgrade:** after 1 s over budget, show 2 cones and drop distant observers to 1 Hz; after 2 s more, drop idle peaceful observers to 2.5 Hz. Restore a level after 5 s under 2.5 ms of AI. Ranges, fill rates and witness rules never change, and both sides of an encounter keep equal rates. Perception scaling (D61) is part of the rules, not a downgrade step.
- **Per-observer values (D61)** are cheap: each observer's Perception factor is computed once and recomputed only when its PERCEPTION, Observation or creature definition changes, and each sneaking target's concealment is cached the same way. Each pair then costs one multiply for range, the same as a fixed range. The §3.1 population and creature caps stay as they are.

**Data:** active meters, pending calls, ambush plans, knockout timers, who carries whom, encounter memory, ambush cooldown, paid practice (§5.3). **UI:** exposure label, meters, cones, ambush planner, Pick up and Set down, carrying label. **Depends on:** world, time, party, combat, crime.

### 3.23 Companion autonomy
*Sources: D65, D5, D46; R20 §5.*

A party member the player is not directly controlling acts on its own. This includes every member in top-down view. Direct orders and ambush plans always come first. The limits in §3.8 still hold: companions never attack neutrals or commit crimes by themselves. Values below are new defaults to check in testing.

**Field presets.** Each member has one. Presets act only on enemies already in the fight.

| Preset | Behavior |
| --- | --- |
| Aggressive (default) | Fights the nearest enemy within 12 tiles of the leader. Revives a downed ally only when no enemy is within 3 tiles of it |
| Defensive | Stays within 4 tiles of the leader, goes for whoever targets the leader, and blocks incoming strikes |
| Support | Revives first, heals any ally under 50% Health, then fights within 6 tiles |
| Cautious | Keeps distance, fights within 6 tiles, and falls back below 40% Health |
| Stealthy | Sneaks whenever an unaware hostile is within 16 tiles outside combat. In a fight, attacks only enemies within 8 tiles that are busy with someone else or that hit it |

**Priority rules.** Up to 2 per member, checked in order before the preset and after reviving. A rule that cannot act is skipped.
- Heal any ally under 40% Health. Heal self under 30% Health.
- Attack the leader's target. Attack the weakest enemy. Attack whoever is attacking an ally.
- Fall back when under 25% Health.

Healing uses one bandage carried by the healer and restores 25% of maximum Health, at most once every 8 s per healer. Survival (M2) may replace this effect. A companion never uses the party's last bandage on someone above 25% Health.

**Settlement work.** Applies to an uncontrolled member inside a settlement (`place.settlement`) outside combat, once the player turns it on for that member. It covers existing settlements only and adds no colony (D11, D26).
- Jobs: Gather, Craft, Cook, Guard, Train, Rest. Each is ranked 1 (first) to 4, or Off. The member takes the best-ranked job that has work available; ties go in the order listed.
- Schedule: 24 hourly slots of Work, Free or Sleep over the 20-minute day. The default is Work 08–17, Free 06–08 and 17–22, Sleep 22–06. Guard duty may run in any Work slot.
- Work uses the same gathering, crafting, cooking, rest and NPC schedule systems as the rest of the game. Until those are connected, the setup is saved and the screen says the work is not active yet.

**Data:** preset, rules, work ranks, schedule and whether settlement work is on, per member. **UI:** Companion behavior screen (§3.18). **Depends on:** party, combat; for settlement work also NPC lives, survival and crafting.

### 3.24 Codex
*Sources: D43, D55, D63, D67, D71–D75; R24 §4, R45 §4.5, R52.*

**Addendum to the signed-off spec (owner, 2026-12-29).** D71 adds the codex to the first vertical slice, which amends the scope signed off on 2026-12-29. The rest of the signed-off spec is unchanged.

- **Timing (D71)** [fixed]. The codex is built inside the first vertical slice now, not after it. It ships in S7 with the Lessons, Bestiary, Glossary, Lore and Learned Knowledge sections.
- **Placement (D72)** [fixed]. The codex is the sixth System menu tab: Status, Paths, Journal, Map, Messages, Codex. The Field Guide content moves into it. The game menu keeps its Field Guide entry, and that entry opens the Codex tab, on Lessons. Opening it does not pause; Pause to read stays available. People stay in Journal → People, quests in Journal → Quests and Runes in Journal → Runes; the codex may link to known records but does not copy them.
- **Sections.** Lessons: every existing lesson in the existing groups (Controls, Adventuring, Party, World), with reopening and pinning, under unchanged rules (D67). Bestiary: one entry per creature species the player has unlocked, with the lone hound on the Greyroot hound page, plus a general entry for hostile groups met. Glossary: plain explanations of game terms. Lore: short pages about sites, recovered writing and events. Learned Knowledge: tags and facts the player has discovered, grouped by existing tag family. A fact is written once; the Glossary points to the Learned Knowledge entry instead of repeating it. No new tags are created for the codex (D43).
- **Bestiary unlock (D74).** A bestiary entry unlocks through an Observation skill check, in the spec's existing Observation formula style (§3.3, D62): **K(PERCEPTION) + Observation − 1 ≥ difficulty**, deterministic, with an unlearned Observation counted as 1. The check runs on the server when the player inspects a creature that is visible to them, or when an existing Observation action targets it. It never runs from an unseen sound, a companion acting off-screen or a hidden enemy. Success unlocks the entry's first stage: the name and public tags. Failure unlocks nothing; because the check is deterministic, it is checked again only after that character's PERCEPTION or Observation rises. No kill is needed. Further paragraphs (food, taming, behaviour) appear only when their own existing fact is learned, such as learning a creature's food or taming it. Difficulty is 0 for every species (new), so a starting character passes and a failed check means low PERCEPTION; tune it in testing.
- **Lore reveal (D75).** Each lore paragraph has its own condition and is revealed only when that condition is met: a site paragraph when the location is Explored (Rumored or Seen from afar does not count), a reading paragraph when the writing is read, and a story paragraph when the player has heard that history through the existing story. Entering a location never reveals its whole lore page. Fenrahollow's history appears only after the story tells it. All lore is optional.
- **Glossary and Learned Knowledge.** A few basic control and menu terms show from the start. Other terms appear when the player first meets the lesson, screen or fact that introduces them. Learned Knowledge lists only tags and facts already known, and only for the subjects on which they were learned.
- **Gradual discovery (D55).** The server builds the codex for that world and sends only unlocked entries and paragraphs. Filters, counts, links, sorting and search use the same view. Each entry's detail view shows at most one **Unknown** marker with the hint "There is more to learn about this." Undiscovered species, sites and quests, internal tags, hidden counts and anything from another world never appear. A request for an unavailable entry returns the same empty result as a nonexistent one.
- **Saving (D73).** A small optional block per world, `codex`, holds only facts that existing saves do not already keep: creature unlock bits, lore reads that cannot be derived later, and learned-knowledge IDs not already persisted. Lessons, quests, map discovery and known tags are reused, not copied. R52 proposed adding the block after the slice; because D71 puts the codex in the slice, the block ships in the slice too (lead resolution, 2026-12-29). It is omitted when empty, so older saves load, and an older world is filled by deriving what its saved lessons, explored sites, completed quests and inventories show. Changes go through the existing autosaves and event saves. The codex stays within one world (§3.17). Entry text, filters and unread markers are not saved.
- **Phone and Xbox (R52 §8, proposals).** Phone: a scrollable strip of the five sections, Filter, and a list of up to 8 rows per page; a row opens a full-width detail view. Xbox: list on the left, details on the right, inside the TV-safe area. LB and RB change the innermost tabs, which are the codex sections while it is open; A opens, B goes back. Touch targets ≥ 48dp, text up to 200%, and new content is marked with a word such as **New**, never color alone. Filter chips follow §3.18.
- **Budget (R52 §7, proposals).** The Valewood example block is 502 bytes, and the block is capped at 8 KB per world. Opening targets at most 150 ms, inside the 0.3 s menu target, and at most 0.5 MB of extra phone memory.

**Data:** optional world `codex` block (§5.3), existing `player.lessons`, discovery, quests and known tags. **UI:** Codex tab, game menu Field Guide entry. **Depends on:** guidance and Field Guide (B074), Observation checks (B137), saves, tags, menus.

## 4. Content

### 4.1 ID rules
IDs are lowercase (stat IDs keep the R02 form), stable and never reused. Save retirement aliases if one is replaced. Authored IDs from R38 are kept. Generated instances use `<kind>.gen_<counter>`.

**Tag notation.** `role: combat, defense` means the registry IDs `role.combat` and `role.defense`. Anything without a Rarity tag here is `rarity.common`. R45 §8 repeats these assignments, and this spec wins if the two differ. `spawn_biomes: forest, gully` lists where a creature or world object may spawn (`biome.forest`, `biome.gully`). It is not a tag on the individual, which takes the biome of its current cell.

### 4.2 Locations
`region.valewood` is 20 × 12 cells (default to check in testing, §7.2), x east from 0 to 19, y south from 0 to 11. The sea lies along x = 0. Crossing the map east–west on road takes about 3.5 minutes. The main track runs west to east near y = 6. Region tags: `climate: temperate`; `biome: forest, coast`; `danger: low`. Each cell has one Biome tag, which is `biome.forest` except where the coast, waterways, farmland, gullies, clearings and the sites below say otherwise.

| ID | Name | Cell | Notes | Tags |
| --- | --- | --- | --- | --- |
| `loc.vw.clearing` | Awakening Clearing | (2, 6) | Start, practice stone, starter nodes | `place: wilds`; `biome: meadow`; `origin: nature`; `danger: low` |
| `loc.vw.captors` | Captors' camp | (4, 6) | One patrolling captor, Gareth, two soft-cover patches | `place: campsite`; `biome: forest`; `danger: low` |
| `site.vw.fenrahollow` | Fenrahollow | (7, 5) | Ruins, woodshed, well | `place: ruin`; `biome: meadow`; `origin: built`; `danger: low` |
| `loc.vw.overlook` | Fenrahollow overlook | (6, 5) | Lookout 1 | `place: lookout`; `biome: meadow`; `danger: low` |
| `loc.vw.first_camp` | First camp | (8, 6) | Protected camp with fire | `place: campsite`; `biome: meadow`; `danger: low` |
| `loc.vw.junction` | Track junction | (10, 6) | Tavi; fallen tree on main track at (11, 6) | `place: roadside`; `biome: forest`; `danger: low` |
| `loc.vw.root_stream` | Hollow root stream | (10, 7) | Notebook; ford downstream at (9, 8) | `place: wilds`; `biome: riverbank`; `origin: nature`; `danger: low` |
| `loc.vw.orrel_farm` | Orrel farm | (13, 7) | Owned fields, 3 Hearth sheep | `place: holdings`; `biome: farmland`; `origin: built`; `danger: low` |
| `loc.vw.mossel_rest` | Mossel Rest | (13, 4) | Settlement, Hearth Council | `place: settlement`; `biome: forest`; `danger: low` |
| `loc.vw.reedbank` | Reedbank grounds | (12, 3) | Iven Alder's clan grounds (not a settlement) | `place: holdings`; `biome: forest`; `danger: low` |
| `loc.vw.asterisk` | Asterisk | (16, 6) | Settlement: workbench, beds, construction yard, notices | `place: settlement`; `biome: meadow`; `origin: built`; `danger: low` |
| `loc.vw.side_road` | Asterisk side road | (16, 8) | Marn Vey's fallen tree | `place: roadside`; `biome: forest`; `danger: low` |
| `loc.vw.old_grove` | Old Grove | (14, 3) | Timber dispute | `place: wilds`; `biome: forest`; `origin: nature`; `danger: low` |
| `loc.vw.gulch_fringe` | Gulch fringe | (8–11, 1) | Edge of Red Gulch; stronghold out of scope | `place: wilds`; `biome: gully`; `origin: nature`; `danger: moderate` |
| `site.vw.teaching_court` | Alderwen Teaching Court | (5, 3) | Dial cabinet: 2 herbs, 1 bandage, Keeping Rune | `place: ruin`; `biome: forest`; `origin: concord`; `danger: low` |
| `site.vw.coast_post` | Tideglass Survey Post | (1, 4) | Counterweight: simple bow, 5 arrows | `place: ruin`; `biome: coast`; `origin: concord`; `danger: low` |
| `site.vw.bellroot` | Bellroot Cistern | (12, 9) | 5-room vault per R17 §7; 2 bandages, 3 fiber, lore tablet, Reading Rune | `place: vault, ruin`; `biome: forest`; `origin: concord`; `danger: moderate` |
| `loc.vw.ridge` | Cistern ridge | (12, 8) | Lookout 2 | `place: lookout`; `biome: gully`; `danger: low` |
| `site.vw.leaves` | Repeating Glade | (1, 8) | Harmless anomaly | `place: anomaly`; `biome: forest`; `danger: low` |
| `loc.vw.ancient_pocket` | Deepbough Hollow | (12–13, 10–11) | The Ancient Forest pocket of §3.3, placed and named here (new). No quest needs it | `place: wilds`; `biome: ancient_forest`; `origin: nature`; `danger: moderate` |

Minor sites: `site.vw.waymark_1..3` at (3, 6), (9, 6), (15, 6); `site.vw.cache_1..4` at (4, 8), (8, 9), (15, 10), (18, 4), each 2 of one material and 1 bandage; `site.vw.story_1..2` at (11, 5), (17, 7). Exits east (19, 6), south (14, 11), north (10, 0). The Broken Stone Line is deferred; the cistern only gives its rumor toward the northeast.

Minor sites: waymarks `place: roadside`; `biome: forest`; `danger: low`; caches and story sites `place: wilds`; `biome: forest`; `danger: low`.

**Stealth sites (new).** Road ambushes use four roadside sites: the Asterisk side road and the three waymarks. An ambush yields to an event already at that site and waits until Marn's fallen tree is cleared. The track junction is left out because Tavi waits there. Each has two soft-cover patches and free escape routes off the road. Authored brush patches are walkable tiles flagged `soft_cover` on the cell; they are not harvest nodes, so gathering cannot remove cover.

Habitats (capacity deer / hounds / Mossbell): `habitat.vw.west` x 1–6: 6/2/0 (`biome: forest, meadow, coast`). `habitat.vw.north` y 0–3, x 7–12: 4/6/0 (`biome: gully, forest`). `habitat.vw.middle` x 7–13, y 5–11: 8/2/1 (`biome: forest, riverbank, ancient_forest`). `habitat.vw.east` x 14–19, y 2–10: 6/3/0 (`biome: forest, meadow`). The Mossbell lives at the cistern approach and warns before attacking.

### 4.3 People
Ages and kits are new. Every recruit has Health and stats from the same formulas. All named non-children are adults of 22 or more.
| ID | Name | Age | Role, base | Group | Joining | Job and tags |
| --- | --- | --- | --- | --- | --- | --- |
| `npc.gareth_ashwood` | Gareth Ashwood | 27 | Hunter; bow, 20 arrows; Bow Tier II | House Ashwood | Temporary, then only after Home Again | `job.hunter`: `disc: martial`; `role: combat, gathering`; `form: hunt, bow, track` |
| `npc.lessa_ashwood` | Lessa Ashwood | 31 | Refuge organizer, Mossel Rest | House Ashwood head | Duty block | `job.organizer`: `role: management, social`; `civic: speaker` |
| `npc.tavi_orrel` | Tavi Orrel | 22 | Collector, junction; staff; Trailwise Tier I; Curious, Hearth-minded | Orrel cousin | Open, free after `quest.vw.tavi` | `job.collector`: `role: exploration, gathering`; `form: observe` |
| `npc.marn_vey` | Marn Vey | 34 | Ex-guard, side road; stake and shield; Shieldmates Tier II; Steady, Protective | none | After `quest.vw.road`: 20 tallies or persuade | `job.veteran`: `disc: martial`; `role: combat, defense` |
| `npc.sava_assel` | Sava Assel | 22 | Apprentice, Asterisk; hammer; Builder Tier I; Curious | lodger | Open, persuade; automatic success after `quest.vw.shelves` | `job.builder`: `role: production`; `form: build` |
| `npc.toren_kestil` | Toren Kestil | 26 | Former Barkcutter; axe; Close Guard Tier I | ex-Kestil | After `quest.vw.reformed` | `job.drifter`: `disc: martial`; `role: combat`; `form: melee` |
| `npc.rian_assel` | Rian Assel | 40 | Trader on the road; Trading Tier II; 25-tally debt to Brenna | Sava's uncle | Eager after debt paid; refuses if you robbed him | `job.trader`: `role: social`; `form: trade` |
| `npc.yara_mossel` | Yara Mossel | 25 | Herbalist; Herbal Tier II | House Mossel | Short expedition after `quest.vw.herbs` | `job.herbalist`: `disc: spiritual`; `role: support, gathering`; `form: treat`; `civic: vendor` |
| `npc.pell_durn` | Pell Durn | 36 | Builder, Asterisk | House Durn head | Duty block for 14 days, then by score | `job.builder`: `role: production`; `form: build` |
| `npc.onessa_durn` | Onessa Durn | 33 | Survey coordinator | House Durn | Duty block | `job.coordinator`: `role: management, exploration` |
| `npc.alis_merret` | Alis Merret | 30 | Guard, offers practice and settles cases | Merret household | Duty block | `job.guard`: `disc: martial`; `role: defense`; `civic: officer` |
| `npc.esi_merret` | Esi Merret | 32 | Caravan driver (given an ID here) | Alis's spouse | By score | `job.driver`: `role: social`; `form: trade` |
| `npc.tomas_orrel` | Tomas Orrel | 38 | Farmer | Orrel household | Anchors −2, −2 | `job.farmer`: `role: production, gathering`; `form: farm` |
| `npc.edda_orrel` | Edda Orrel | 37 | Seed keeper | Orrel household | Anchors −2, −2; short guiding trip | `job.farmer`: `role: production, gathering`; `form: farm` |
| `npc.halen_mossel` | Halen Mossel | 46 | Council speaker | House Mossel head | Duty block | `job.speaker`: `role: social, management`; `civic: speaker` |
| `npc.iven_alder` | Iven Alder | 44 | Clan speaker | Reedbank Circle head | Duty block | `job.speaker`: `role: social, management`; `civic: speaker` |
| `npc.brenna_hollis` | Brenna Hollis | 35 | General trader (new) | Hollis household | −2 anchor | `job.merchant`: `role: social`; `civic: vendor`; `form: trade` |
| `npc.corin_osk` | Corin Osk | 41 | Healer (new) | Osk household | −2 anchor | `job.healer`: `role: support`; `form: treat`; `civic: healer, vendor` |

Named people start at 5 in every stat, PERCEPTION included, plus 6 allocated points: +3 in two stats that fit their work. Check job tags in this order: `role.combat` or `role.defense` gives STR or DEX and VIT; `form.trade` gives CHA and WIS; otherwise WIS and END. Every person also has `kind.person` and the Age tag for their life stage. Anyone without a listed Path has one matching Path at Tier I, or Tier II if over 35. Those without a listed weapon carry a stone knife.

Generated: the captor and the second scavenger use `tpl.npc.barkcutter` (`job.outlaw`: `disc: martial`; `role: combat`; `civic: outlaw`), and `tpl.npc.hire` is a generated hire at Asterisk (`job.hire`: `disc: martial`; `role: combat`). The travelling trader uses `job.merchant`. Other generated adults use `job.villager` (`role: noncombat, production`) or one of farmer, builder, herbalist, collector and trader. Seven generated adults fill fixed roles: four outlaws (one is the captor, one the scavenger; once freed from a quest or event, any of the four can join a road ambush), two hires and the travelling trader. The rest form households in Asterisk (40%) and Mossel Rest (60%), about three adults aged 20–50 for each child aged 2–15. Names come from the Eldenrow, Tamsen and Orrin rows of R37 §7, skipping authored full names.

Groups: `house.ashwood`, `house.durn` (tied to the Survey Guild), `house.mossel` (Hearth Council), `clan.reedbank` (Hearth Council). Eldenrow dialogue presents its own customs first and may question the word "rediscovered". Dialogue allows that some families recall Concord ancestry and others have none (D29); this spec assigns no fixed ancestry to the whole Eldenrow culture.

If a service holder is away or has died, their understudy, the next adult of the settlement nearest in job (most shared Role, Form and Civic tags, then lowest ID), fills that service the next morning. The understudy keeps the same stock and can run any open side quest of that role. For Home Again, Halen or the acting Council head stands in for Lessa; if Gareth dies of old age before joining, the arc ends.

### 4.4 Creatures and foes
| ID | Name | Health | Armor | REF/CON | Attack | Budget | Drops | Tags |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `creature.fernback_deer` | Fernback deer | 30 | 0 | 8/5 | Flees. Food: 2 berries | — | hide, raw meat | `kind: beast`; `eco: prey`; `bond: tameable, carrier`; `spawn_biomes: forest, meadow, riverbank` |
| `creature.greyroot_hound` | Greyroot hound | 40 | 0 | 7/5 | Harrier, Cut 8 every 1.6 s, Cut status. Food: raw meat | 1 | hide, fang | `kind: beast`; `eco: predator`; `bond: tameable, brawler`; `dmg: cut`; `spawn_biomes: forest, gully` |
| `creature.greyroot_hound_weak` | Lone hound (opening) | 25 | 0 | 5/5 | Cut 5 every 2 s | 1 | hide | `kind: beast`; `eco: predator`; `dmg: cut`; `spawn_biomes: forest` |
| `creature.mossbell` | Mossbell | 110 | 10 | 3/8 | Charger, Blunt 16 heavy every 4 s up to 5 tiles, Stunned; Blunt 8 light every 2.5 s otherwise | 2 | thick hide, shed horn | `kind: beast`; `eco: sentinel`; `dmg: blunt`; `spawn_biomes: forest`; `rarity: rare` |
| `creature.hearth_sheep` | Hearth sheep | 25 | 0 | 5/5 | Owned, cannot be attacked | — | none | `kind: beast`; `eco: domestic`; `spawn_biomes: farmland` |
| `tpl.npc.barkcutter` | Barkcutter captor or scavenger | 70 | 4 | 5/5 | Brute: axe Cut 8, heavy every 5 s; one in three carries a bow (Pierce 6) | 1 | none | `kind: person`; `disc: martial`; `role: combat`; `form: melee`; `civic: outlaw` |

Values not in R34 §8 are new. Other stats are 5. A tamed hound fights with the same numbers. A Barkcutter's damage tag comes from the weapon carried. Defeated animals are gathered with one 3 s Beast Dismantle action.

Stealth fields (typed, not tags): both hound definitions set `hearing = 2`; all others 1. Only `tpl.npc.barkcutter` sets `can_knock_out`. Creatures cannot be knocked out.

PERCEPTION (the stat, D62), shown on the compact card as a band word with its stat value: Fernback deer PERCEPTION 9 (Keen); Greyroot hound 7 (Sharp); lone hound and Mossbell 5 (Ordinary); Hearth sheep 1 (Dull). A creature's Perception for detection is K(PERCEPTION), which gives +4, +2, 0, 0 and −4 as under D61. Barkcutters and other people use their own PERCEPTION stat and Observation: Perception = K(PERCEPTION) + Observation − 1 (§3.22).
### 4.5 Items, nodes and recipes
Item IDs are `item.<key>` and recipe IDs `recipe.<key>`. One output unless noted. Self repair uses 1 unit of raw material matching the gear's Material tag: stone for the knife, axe and pick; fiber for the fiber wrap and rain cape; hide for the bedroll; otherwise wood, including the hide vest.

| Key | Item | Weight | Value | Use | Item tags |
| --- | --- | --- | --- | --- | --- |
| `berries` | Berries | 0.05 | 2 | Food 10 | `use: food`; `mat: produce` |
| `fiber` | Fiber | 0.1 | 3 | Material | `use: raw`; `mat: fiber` |
| `wood` | Wood | 1 | 4 | Material | `use: raw`; `mat: wood` |
| `stone` | Stone | 1.5 | 4 | Material | `use: raw`; `mat: stone` |
| `field_herb` | Field herb | 0.05 | 4 | Material | `use: raw`; `mat: herb` |
| `hide` | Hide | 0.8 | 8 | Material | `use: raw`; `mat: hide` |
| `raw_meat` | Raw meat | 0.4 | 6 | Food 30, cook first | `use: food`; `mat: meat` |
| `raw_fish` | Raw fish | 0.4 | 6 | Food 25, cook first | `use: food`; `mat: catch` |
| `fang` | Hound fang | 0.1 | 6 | Trade good | `use: goods`; `rarity: uncommon` |
| `thick_hide` | Thick hide | 1.6 | 12 | Counts as 2 hide in recipes | `use: raw`; `mat: hide`; `rarity: rare` |
| `shed_horn` | Shed horn | 1 | 12 | Trade good | `use: goods`; `rarity: rare` |

| Key | Item | Weight | Value | Use | Inputs | Station | Proficiency |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `sharpened_stone` | Sharpened stone | 1 | 5 | Component | 1 stone | Hands | stoneworking |
| `lashings` | Lashings | 0.2 | 7 | Component | 2 fiber | Hands | bushcraft |
| `stone_knife` | Stone knife | 0.5 | 20 | Cut 10, daggers; cutting tool | 1 sharpened stone + 1 lashings + 1 wood | Hands | stoneworking |
| `wooden_stake` | Wooden stake | 0.8 | 13 | Pierce 10, spears | 2 wood + 1 fiber | Bench | carpentry |
| `camp_workbench` | Camp workbench | 3 | 20 | Portable station | 3 wood + 2 fiber | Hands | construction |
| `leather` | Leather | 1.2 | 18 | Component | 2 hide | Bench | leatherworking |
| `stone_axe` | Stone axe | 2 | 24 | Cut 9, axes; wood tool | 1 sharpened stone + 1 lashings + 2 wood | Bench | stoneworking |
| `stone_pick` | Stone pick | 2 | 24 | Stone tool | 1 sharpened stone + 1 lashings + 2 wood | Bench | stoneworking |
| `wooden_hammer` | Wooden hammer | 1.5 | 18 | Blunt 8, hammers; building tool | 2 wood + 1 lashings | Bench | carpentry |
| `simple_bow` | Simple bow | 1.2 | 20 | Pierce 9, bows, two hands | 2 wood + 2 fiber | Bench | carpentry |
| `arrow` | Arrow | 0.05 | 2 | Ammunition | 1 wood + 1 sharpened stone → 5 | Hands | carpentry |
| `wooden_shield` | Wooden shield | 2.5 | 23 | Off hand, Armor 4 | 3 wood + 1 lashings | Bench | carpentry |
| `walking_staff` | Walking staff | 1.5 | 13 | Blunt 8, two hands | 2 wood + 1 fiber | Hands | carpentry |
| `hide_vest` | Hide vest | 2 | 45 | Body, Armor 6 | 2 leather + 1 fiber | Bench | leatherworking |
| `fiber_wrap` | Fiber wrap | 0.4 | 14 | Body, Armor 2 | 4 fiber | Hands | tailoring |
| `rain_cape` | Fiber rain cape | 0.5 | 18 | Outer, −50% extra off-road Fatigue in rain | 3 fiber + 1 lashings | Hands | tailoring |
| `bandage` | Bandage | 0.2 | 7 | Treatment | 2 fiber | Hands | bushcraft |
| `herbal_poultice` | Herbal poultice | 0.25 | 12 | Treatment | 1 bandage + 1 field herb | Hands | herbalism |
| `brace` | Brace | 0.8 | 12 | Worn for an injury | 1 wood + 2 fiber | Hands | carpentry |
| `bedroll` | Bedroll set | 1.1 | 25 | Covers the whole party; reusable | 1 hide + 3 fiber | Hands | tailoring |
| `fishing_rod` | Fishing rod | 0.8 | 13 | Fishing tool | 1 wood + 2 fiber | Hands | fishing |
| `torch` | Torch | 0.5 | 9 | Light for 180 s | 1 wood + 1 fiber | Hands | bushcraft |
| `teaching_tablet` | Teaching tablet | 0.5 | 5 | Holds one known Rune | 1 wood | Hands | inscription |

Values for fang, thick hide, shed horn, tablet and the missing R36 prices, and missing weights, are new. Stations `station.hands`, `station.campfire`, `station.camp_workbench`, `station.asterisk_workbench`; Bench means any station tagged `use.bench` and Fire any tagged `use.fire`. Inputs written as wood, stone, fiber, hide, leather, lashings, field herb, berries, meat and fish are tag queries for that Material with `use.raw` (components with `use.part`, food with `use.food` and not `use.meal`). Sharpened stone and bandage are fixed inputs. Recipe tags are listed after the tables.

| Recipe or structure | Inputs → output | Where | Proficiency | Tags |
| --- | --- | --- | --- | --- |
| `recipe.bark_cordage` | 2 wood → 2 lashings (needs Bushcraft Path Tier II) | Hands | bushcraft | `role: production` |
| `recipe.roast_meat` | 1 raw meat + 2 berries → `item.meal_meat`, Food 50, weight 0.5, value 12 | Fire | cooking | `role: production` |
| `recipe.roast_fish` | 1 raw fish + 2 berries → `item.meal_fish`, Food 45, weight 0.5, value 12 | Fire | cooking | `role: production` |
| `recipe.roast_berries` | 6 berries → `item.meal_berries`, Food 60, weight 0.3, value 13 | Fire | cooking | `role: production` |
| `struct.storage_crate` | 4 wood + 2 lashings | In place | construction | `role: production`; `form: build`; `origin: built`; `use: storage`; `mat: wood` |
| `struct.primitive_shelter` | 4 wood + 2 fiber | In place | construction | `role: production`; `form: build`; `origin: built`; `use: shelter`; `mat: wood` |

Meals keep ingredient Food Value. That is 29 entries. Meal item tags: all `use: food, meal`, plus `mat: meat`, `mat: catch` and `mat: produce`.

Recipe tags for the 23 recipes above (each recipe also inherits its output's Use and Material tags):
| Recipe | Tags |
| --- | --- |
| `recipe.sharpened_stone` | `role: production` |
| `recipe.lashings` | `role: production` |
| `recipe.stone_knife` | `disc: martial`; `role: production` |
| `recipe.wooden_stake` | `disc: martial`; `role: production` |
| `recipe.camp_workbench` | `role: production`; `form: build` |
| `recipe.leather` | `role: production` |
| `recipe.stone_axe` | `disc: martial`; `role: production, gathering` |
| `recipe.stone_pick` | `role: production, gathering` |
| `recipe.wooden_hammer` | `role: production`; `form: build` |
| `recipe.simple_bow` | `disc: martial`; `role: production`; `form: bow` |
| `recipe.arrow` | `disc: martial`; `role: production`; `form: bow` |
| `recipe.wooden_shield` | `disc: martial`; `role: production, defense` |
| `recipe.walking_staff` | `disc: martial`; `role: production` |
| `recipe.hide_vest` | `role: production, defense` |
| `recipe.fiber_wrap` | `role: production, defense` |
| `recipe.rain_cape` | `role: production` |
| `recipe.bandage` | `role: production, support`; `form: treat` |
| `recipe.herbal_poultice` | `disc: spiritual`; `role: production, support`; `form: treat` |
| `recipe.brace` | `role: production, support`; `form: treat` |
| `recipe.bedroll` | `role: production` |
| `recipe.fishing_rod` | `role: production, gathering` |
| `recipe.torch` | `role: production` |
| `recipe.teaching_tablet` | `disc: arcane`; `role: production`; `form: inscribe` |

Quest items, unsellable, 0.2 weight: `item.tavi_notebook`, `item.carved_whistle`, `item.record_box`, `item.seed_jar`, `item.cistern_tablet`, `item.builders_request`. All are `use: relic`, and the cistern tablet adds `origin: concord`. Toren's returned axe is an `item.stone_axe` owned by Tomas.

| Node | Item | Charges | Faster with | Practice by hand / with tool | Tags |
| --- | --- | --- | --- | --- | --- |
| `node.berry_bush` | berries | 8 | — | bushcraft | `origin: nature`; `feat: plant`; `mat: produce`; `spawn_biomes: meadow, forest` |
| `node.fiber_plant` | fiber | 8 | knife | bushcraft | `origin: nature`; `feat: plant`; `mat: fiber`; `spawn_biomes: riverbank, meadow` |
| `node.field_herb` | field herb | 4 | — | herbalism | `origin: nature`; `feat: plant`; `mat: herb`; `spawn_biomes: riverbank, meadow`; `rarity: uncommon` |
| `node.tree` (oak) | wood | 6 | axe | bushcraft / axes | `origin: nature`; `feat: tree`; `mat: wood`; `spawn_biomes: forest, ancient_forest` |
| `node.tree_alder` (alder) | wood | 6 | axe | bushcraft / axes | `origin: nature`; `feat: tree`; `mat: wood`; `spawn_biomes: riverbank, coast` |
| `node.fallen_tree` | wood | 4 | axe | bushcraft / axes | `origin: nature`; `feat: blockade`; `mat: wood` |
| `node.stone_deposit` | stone | 6 | pick | bushcraft / mining | `origin: nature`; `feat: rock`; `mat: stone`; `spawn_biomes: gully, forest` |
| `node.shore_stones` | stone | 3, regains 2 a day (new) | pick | bushcraft / mining | `origin: nature`; `feat: rock`; `mat: stone`; `spawn_biomes: coast` |
| `node.fishing_spot` | raw fish | 6, regains 2 a day | rod required | fishing | `origin: nature`; `feat: shoal`; `mat: catch`; `spawn_biomes: riverbank, coast` |

At least 3 of each common node lie on the opening route, and at least 40 stone deposits exist across the map. `node.tree` is an oak and the alder variant (new) grows by water; both behave alike and count as the same common node. Standing trees also hold an Age tag and sometimes `trait.mana_dense` (§3.13).

| Other world object | Tags |
| --- | --- |
| `obj.vw.practice_stone` | `origin: concord`; `feat: device`; `mat: stone`; `disc: arcane` |
| `obj.vw.dial_cabinet` | `origin: concord`; `feat: device` |
| `obj.vw.counterweight` | `origin: concord`; `feat: device` |
| `obj.vw.basin_device` | `origin: concord`; `feat: device` |
| `obj.vw.waymark` | `origin: built`; `feat: marker`; `mat: stone` |
| `obj.vw.cache` | `origin: built`; `feat: cache` |
These `obj.` IDs are new names for objects already described above.

### 4.6 Quests and events
Taken from R38. Story: a splinter band of Red Gulch Barkcutters burned Fenrahollow after residents refused a toll (D36). Pay and exact amounts not in R38 are new. Person checks use Persuade: the response tied to what the player has learned always works; otherwise K(CHA) ≥ 0 for Easy or ≥ 5 for Hard, and a failed check leaves the other options open.

| ID | Title | Needs | Steps and choices | Result | Tags |
| --- | --- | --- | --- | --- | --- |
| `quest.vw.wake` | A Strange Morning | Start | Take the bundle; walk east. Optional gather, craft, practice stone | — | `errand: main`; `role: exploration` |
| `quest.vw.rescue` | The Hunter's Trail | Reach the tracks | Use §3.22: sneak in through two cover patches while the captor patrols (a 10 s gap every 30 s), distract, knock out or ambush the captor; or pay 5 tallies; or fight. Gareth follows once untied. Untie Gareth; hand him any item | Gareth temporary; Leadership 1 | `errand: main, parley`; `role: stealth, support, combat` |
| `quest.vw.village` | Through Fenrahollow | Arrive | Survey from the overlook; find tracks. Optional lone hound | — | `errand: main`; `role: exploration` |
| `quest.vw.camp` | The First Camp | Leave village | Eat, treat or make a bandage, rest. Saves | Protected shelter | `errand: main`; `role: support` |
| `quest.vw.tracks` | Tracks to the East | Examine tracks | Main track (clear tree) or side path | — | `errand: main`; `role: exploration` |
| `quest.vw.asterisk` | Asterisk under Construction | Reach Asterisk | Talk to any resident; return items from Gareth | Gareth waits at Asterisk; events begin | `errand: main, parley`; `role: social` |
| `quest.vw.home_news` | News of the Survivors | Gareth rescued and Asterisk reached | Ask Tomas or Esi, or read the notice | Locates Mossel Rest | `errand: main, parley`; `role: social` |
| `quest.vw.home_sister` | Mossel Rest | home_news | Meet Lessa | Carved whistle | `errand: main, parley`; `role: social` |
| `quest.vw.home_relics` | What Fenrahollow Held | home_sister | Show Toren the whistle, give 3 bandages, or fight him and one scavenger | Record box, seed jar | `errand: main, retrieve`; `role: support, social, combat` |
| `quest.vw.home_again` | Home Again | home_relics | Deliver box to Lessa; choose rebuild Fenrahollow or settle at Mossel Rest; deliver 4 wood either way | Gareth offers to join; title; +6 Hearth Council | `errand: main, supply`; `role: support, production` |
| `quest.vw.tavi` | Tavi's Lost Notes | Meet Tavi | Fetch notebook | Tavi offers to join | `errand: side, retrieve`; `role: exploration` |
| `quest.vw.shelves` | Shelves for the Outpost | Meet Pell | 4 wood + 2 fiber | Stone axe; +2 Survey Guild | `errand: side, supply`; `role: production, gathering` |
| `quest.vw.road` | The Fallen Tree | Meet Marn | Clear tree; hound optional | Marn recruitable | `errand: side`; `role: support` |
| `quest.vw.herbs` | Remedies for the Refugees | Meet Yara | 3 herbs | 2 poultices or 15 tallies | `errand: side, supply`; `role: gathering, support` |
| `quest.vw.farm` | The Orrel Fence | Visit farm | Mend fence or add a deer gate; 2 wood + 1 fiber | 8 berries, cache rumor, field tasks | `errand: side, supply`; `role: production` |
| `quest.vw.timber` | Timber from the Old Grove | Notice or Iven | Gather 4 wood at the Old Grove, where two fallen trees lie, and deliver 4 wood; or carry the builders' request to Iven | 20 tallies; +6 Survey Guild and Hearth Council | `errand: side, supply, parley`; `role: gathering, social` |
| `quest.vw.cistern` | Water under the Roots | Rumor from Tavi or discovery | Read the basin device, report to Onessa | 25 tallies; +6 Survey Guild; ruin rumor | `errand: side`; `role: exploration` |
| `quest.vw.reformed` | Returning the Tools | home_relics, or, if the arc is left alone for 7 days after `quest.vw.asterisk`, meet Toren at Mossel Rest. In that case a second scavenger replaces him at the woodshed | Walk with Toren to return Tomas's axe; speak for him or let him speak | Toren offers to join; +2 Hearth Council | `errand: side, parley`; `role: social` |
| `quest.vw.leaves` | The Repeated Leaves | Visit glade | Observe, then leave it or cast Settling Circle | Journal entry | `errand: side`; `role: exploration` |
| `template.vw.missing_cart` | The Missing Cart | `event.vw.cargo_loss` | Recover cargo from ground, bargain for half of it, or fight 1–2 outlaws | floor(20 × returned share) tallies | `errand: generated, retrieve, parley`; `role: social, combat` |

Persuasion prompts: Marn wants assurance the party retreats from hopeless fights; Sava wants to see more than the outpost. The right response is learned at Familiar, or from another resident's hint.

| Event ID | Kind | Cause | What happens | Calm / Standard / Eventful | Tags |
| --- | --- | --- | --- | --- | --- |
| `event.vw.cargo_loss` | Minor (major if theft) | Caravan en route | Breaks down or is robbed at one of 5 road points | Breakdown only / either / either | `errand: mishap, retrieve` |
| `event.vw.road_tree` | Minor | Rain in the last day | Tree blocks a road for up to 1 day | All | `errand: mishap`; `role: gathering` |
| `event.vw.rescue` | Minor | Any time away from towns | A generated adult living nearby is stranded and needs a bandage or an escort home | All | `errand: mishap, encounter`; `role: support` |
| `event.vw.trader` | Minor | Any | One travelling trader, created with the world holding 60 tallies and 10 mixed goods, sets up for 10 minutes | All | `errand: encounter`; `role: social` |
| `event.vw.hounds` | Major (minor on Calm) | Habitat has hounds | Hounds near a farm or road; hunt, drive off, or warn | 1 / 2 / 3 hounds | `errand: threat`; `role: combat` |
| `event.vw.toll` | Major | Caravan en route | Two of the generated outlaws demand 10 tallies; pay, talk them down (Hard), take another road, or fight | Caravan detours / full / full | `errand: threat, parley`; `role: social, combat` |
| `event.vw.road_ambush` | Major (minor on Calm) | Free generated outlaws and the party travelling toward an ambush site | Barkcutters hide by the road with warning signs (§3.22); avoid, pay 5, talk, counter-ambush or fight | 1 in view, 40 min / up to 2, 20 min / up to budget, 15 min | `errand: threat, parley` |

A robbed cargo also counts as `errand.threat`, derived from the `cause` saved on the event and never stored as a tag. Deferred from R38: shortage, gathering and anomaly events, the five other templates, Broken Stone Line. Helping the stranded traveller makes them Open for 3 days. Warning about a road ambush gives +2 Hearth Council standing. Warning about hounds gives +2 standing with the nearest faction.

### 4.7 Paths
The eight canon Paths keep every rule in R01 §11. Only their step sources and unquantified perks are filled in here (new).
| ID | Path | Step source and filled-in values | Tags |
| --- | --- | --- | --- |
| `path.bow.basic` | Path of the Bow | Each bow hit on a valid target | `disc: martial`; `role: combat`; `form: bow, ranged` |
| `path.trailwise.basic` | Path of the Trailwise | Explore a cell; first Observe on each node, track, clue or creature species per cell; first unnoticed passage past each hostile group. Wayfinder −20% Fatigue on roads | `role: noncombat, exploration`; `form: observe, track` |
| `path.bushcraft.basic` | Path of the Bushcraft (Profession) | Gather plant or wood, campcraft and hand bushcraft recipes. Herbal Pocket +10% herb yield; Dry Store +2 days | `role: noncombat, gathering` |
| `path.builder.basic` | Path of the Builder (Profession) | Build structures or the workbench, fence and yard work; each 5 s of building is one step. Braced Frame is recorded now and takes effect when structures can be damaged | `role: noncombat, production`; `form: build` |
| `path.lone_hunt.basic` | Path of the Lone Hunt | Hits, defeats, ambush openers and knockouts with no ally within 12 tiles | `disc: martial`; `role: combat`; `form: hunt, solo` |
| `path.shieldmates.basic` | Path of the Shieldmates | Assists, protects, revives, and knockouts or distractions that assist an ally's ambush | `disc: martial`; `role: combat, defense`; `form: party` |
| `path.hunter.class` | Hunter | Scores from any of `form: bow, track, hunt`; `role: stealth`. High-tier reward: Deepened Mark | `disc: martial`; `role: combat, stealth`; `form: bow, track, hunt` |
| `path.warden.class` | Warden | Scores from any of `role: defense`; `form: party, build`. High-tier reward: Deepened Brace | `disc: martial`; `role: combat, defense`; `form: ward, party, build` |

Six further Basic Profession and General Paths (new) support D23, melee fighters and the Insight supply. Each follows R01's budget: two +1 stats, two minor perks, 2 USP and a completion perk.
| ID | Path | Unlock; steps | I | II | III | IV | V perk | Tags |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `path.close_guard.basic` | Path of the Close Guard (General) | 10 melee hits; melee hits and blocks | −5% Fatigue from blocking | +1 STR | Heavy Swing skill | +1 VIT | Firm Footing: +10% damage with heavy attacks | `disc: martial`; `role: combat, defense`; `form: melee` |
| `path.fieldkeeper.basic` | Path of the Fieldkeeper (Profession) | 3 field tasks; field tasks | +5% field task speed | +1 END | Seedwise: +1 berry per 5 tasks | +1 CON, needs Bushcraft 3 | Good Rows: berries you gather or earn last +2 days | `role: noncombat, production, gathering`; `form: farm` |
| `path.trader.basic` | Path of the Trader (Profession) | 3 trades of 10+; each transaction of 10+ | +1 point bargain | +1 CHA | Packer's Knot: +2 capacity | +1 WIS | Fair Terms: quotes shown for 1 more day in journal and +1 bargain point | `role: noncombat, social, management`; `form: trade` |
| `path.herbal.basic` | Path of the Herbal Hand (Profession) | Gather 3 herbs and treat 1 wound; either | +5% herb yield | +1 WIS | Steady Hands: treat in 2 s | +1 WIL, needs Herbalism 3 | Gentle Care: +10% Health after any treatment | `disc: spiritual`; `role: noncombat, support, gathering`; `form: treat` |
| `path.angler.basic` | Path of the Angler (Profession) | Craft a rod and catch 1 fish; catches | +5% catch | +1 DEX | Quick Line: +10% fishing speed | +1 REF, needs Fishing 3 | Deep Pool: +10% catch | `role: noncombat, gathering` |
| `path.crafter.basic` | Path of the Benchwright (Profession) | Make 3 bench items; bench recipes | +5% bench speed | +1 DEX | Spare Peg: 10% chance to get 1 fiber back | +1 INT, needs Carpentry 3 | True Edge: items you craft have +10 durability | `role: noncombat, production`; `form: build` |

The stealth Profession Path (D57). Only its entry tiers are in this loop.
| ID | Path | Unlock; steps | I | II | III–V | Tags |
| --- | --- | --- | --- | --- | --- | --- |
| `path.quiet_step.basic` | Path of the Quiet Step (Profession) | First Stealth practice; each paid Stealth practice event (§3.22) | Soft Tread: sneak noise −0.25 tile, floor 0.75 | +1 AGILITY | Deferred; progress holds at 60 steps | `role: noncombat, stealth` |

Field tasks practise Bushcraft. Trade steps count once per merchant per direction in 60 s, and an item bought from a merchant earns nothing when sold back that day. Bargain points stay inside the 5-point cap. Extra items from Seedwise and Spare Peg are recorded bonus outputs. No follow-on is built for these six.

### 4.8 Skills
Cooldown and numeric effects not given in R01 or R34 are new. Hit bonuses follow §3.10 under direct control. Skills not marked cost 3 Fatigue.
| ID | Skill | Grade | Effect | Tags |
| --- | --- | --- | --- | --- |
| `skill.aimed_shot` | Aimed Shot | Minor | Bow shot ×1.5, +10 hit, 6 s cooldown | `disc: martial`; `role: combat`; `form: bow, ranged`; `dmg: pierce` |
| `skill.foragers_eye` | Forager's Eye | Minor | Reveals nodes within 12 tiles for 10 s, 30 s cooldown | `role: noncombat, gathering, exploration`; `form: observe` |
| `skill.self_reliant` | Self-Reliant | Minor | Passive: 1 Health per 5 s resting out of combat alone | `role: noncombat, support`; `form: solo` |
| `skill.cover_ally` | Cover Ally | Minor | Take the next hit on an adjacent ally within 4 s, 10 s cooldown | `disc: martial`; `role: defense, support`; `form: party` |
| `skill.heavy_swing` | Heavy Swing | Minor | Melee ×1.6, interrupts as if K(STR) were 2 higher, 8 s cooldown | `disc: martial`; `role: combat`; `form: melee` |
| `skill.hunters_mark` | Hunter's Mark | Lesser | Mark one enemy for 10 s: allies +5 hit against it, 12 s cooldown | `disc: martial`; `role: support`; `form: bow, track` |
| `skill.snare_trap` | Snare Trap | Minor | Place on a tile; first enemy takes a Slowed roll, 15 s cooldown | `disc: martial`; `role: combat, stealth`; `form: trap, control` |
| `skill.brace` | Brace | Lesser | 20% defensive bonus for 4 s, 12 s cooldown | `disc: martial`; `role: defense` |
| `skill.rally_call` | Rally Call | Minor | Allies within 4 tiles −10 Fatigue and +5 hit for 6 s, 20 s cooldown | `disc: martial`; `role: support`; `form: party` |
| `skill.warmth_flick` | Warmth Flick | Minor | Heat 12 at range; lights a fire outside combat | `disc: arcane`; `role: combat`; `form: ranged`; `elem: fire`; `dmg: heat` |
| `skill.dawn_thread` | Dawn Thread | Minor | Flow 8 at range, or heal 10 + K(WIS) + 0.5 × K(INT) | `disc: arcane, spiritual`; `role: combat, support`; `form: ranged`; `elem: water`; `dmg: flow` |
| `skill.root_shield` | Root Shield | Minor | Absorb 12 + K(INT) for 6 s on self or adjacent ally; while active, Fire damage −20% (§3.11, D52) | `disc: arcane`; `role: defense, support`; `form: ward`; `elem: earth` |
| `skill.side_gust` | Side Gust | Minor | Push one enemy 1 tile and interrupt a normal wind-up; not Mossbell | `disc: arcane`; `role: combat`; `form: ranged, control`; `elem: air` |

Canon examples: `skill.longshot` (range 14), `skill.snap_shot` (0.7 s cycle), `skill.covering_shot` (also interrupts an enemy attacking an ally) evolve from Aimed Shot. Merge `skill.keen_quarry` combines both inputs and gives +10 hit against `kind.beast`. `skill.hunters_mark_deep` lasts 15 s; `skill.brace_deep` gives 25%. These are Deepened Mark and Deepened Brace. The four elemental skills also create and trigger the element interactions in §3.11 (D52). Skill levels scale damage, healing and absorption only. Evolved and deepened skills inherit their source's tags one step and show them before confirmation, except Covering Shot (`disc: martial`; `role: combat, support`; `form: bow, ranged, control`; `dmg: pierce`) and Keen Quarry (`disc: martial`; `role: combat, exploration`; `form: bow, observe`; `dmg: pierce`).

Basic stealth actions (§3.22) use no slot and have no level. An ambush attack also takes the `form` tags of the attack used.

| ID | Basic action | Tags |
| --- | --- | --- |
| `action.sneak` | Sneak | `role: stealth, noncombat`; `form: track` |
| `action.distract` | Distract | `role: stealth, noncombat` |
| `action.ambush` | Ambush | `disc: martial`; `role: combat, stealth` |
| `action.knock_out` | Knock out | `disc: martial`; `role: stealth`; `form: control` |
| `action.pick_up` | Pick up | `role: stealth, noncombat` |
| `action.set_down` | Set down | `role: stealth, noncombat` |

### 4.9 Titles
| ID | Title | Earned by | Bonus | Tags |
| --- | --- | --- | --- | --- |
| `title.road_finder` | Road Finder | Visit all 3 waymarks | −3% road Fatigue | `role: exploration` |
| `title.mender_of_asterisk` | Mender of Asterisk | `quest.vw.shelves` | +3% building speed | `role: production`; `form: build` |
| `title.walked_alone` | Walked Alone | Finish `quest.vw.cistern` solo | +2% damage while alone | `role: combat`; `form: solo` |
| `title.hound_turner` | Hound Turner | Defeat or drive off 10 hounds | +3% damage against Greyroot hounds | `role: combat`; `form: hunt` |
| `title.homebringer` | Homebringer | `quest.vw.home_again` | +5% support duration | `role: support`; `form: party` |
| `title.trail_cook` | Trail Cook | Cook 10 meals | Cooked meals last +1 day | `role: production` |

Achievements without effect: `ach.first_steps`, `ach.first_companion`, `ach.first_class`, `ach.full_party`, `ach.first_tame`. Achievements are records about play and sit outside the tagged entity types (R45 §1.1).

### 4.10 S7 stealth tests (D47, D56, D58)
Test-only setups for the review checkpoint. They use §3.22 and are not offered in the finished game.
| ID | Setup | What to try |
| --- | --- | --- |
| `test.s7.stealth_rescue` | Part of the normal slice: `quest.vw.rescue` at the captors' camp | Sneak, use cover, raise and lose suspicion, distract, knock out, carry and set down the knocked-out captor, plan a solo ambush, and see Stealth practice and the Path of the Quiet Step offer |
| `test.s7.road_ambush` | Optional separate scenario beside a waymark after Gareth joins, on Standard, with 2 Barkcutters and a choice of starting Observation 1 or 6 | Spot the ambush with Gareth's help or be caught by it, then fight or escape |
| `test.s7.party_ambush` | Same scenario, with 2 unaware Barkcutters ahead | Plan a paused ambush with two people |

## 5. Technical architecture

### 5.1 Modules (R02)
Pure `--!strict` Luau in `shared/` with no engine APIs. Inputs are commands, outputs are events, time and seeded RNG are injected. Dependencies run `roblox → shared/api → shared/system, shared/sim → shared/data, shared/schema`.
```
shared/api/      session, commands, events
shared/core/     rng, ids, fixed_step, scheduler, tune, tags, tagquery, tagstore
shared/system/   tagrules, stats, proficiencies, skills, paths, rewards, classes, titles, quests
shared/sim/      time, world, placement, movement, inventory, party, ai, combat, magic, survival,
                 orders, follow, stream, weather, settings, assists, guidance, mechanisms,
                 work, economy, factions, crime, storyteller, people, family, recruit, creatures,
                 stealth/
shared/data/     tags, biomes, tuning, stats, proficiencies, skills, paths/, titles, items, recipes, nodes,
                 creatures, objects, jobs, people, groups, factions, quests, events, magic, settings, cells/
shared/schema/   content, tag and save validators
shared/save/     serialize, migrate, envelope, tagalias
roblox/server/   host, replication, storage, cellhost, authority
roblox/client/   camera/, input/, ui/, render/, audio/
roblox/shared/   remotes and message types
roblox/places/   Rojo project
tests/shared/    Lune tests        tests/roblox/  adapter tests
tools/           check-boundaries, check-tags, export-json, sim-runner
```
`shared/core` is a new folder for helpers that `system` and `sim` may use. A name may be one file or a folder of files, as the backlog shows.

**Content and tag schema (D43, R45).** Every definition in a tagged content table has `tags: [tag ID]`, and creatures and world objects add `spawn_biomes: [biome tag ID]`. Rules that select groups hold a query `{all?, any?, none?}` or `{oneOf: [query]}` instead of ad hoc lists. A recipe input is `{item, n}` or `{match, n}`, and an item may set `units`. A registry row is `{id, family, label_key, description_key, definition, carriers, source, consumers, visibility, reveal?, availability, transferable, since, derived_from?, deprecated_in?, replaced_by?, element_tier?, components?}` (R45 §6). `shared/core` cannot load data, so the session passes the registry in at start-up to build an immutable index. Derived and inherited tags are resolved then. `tools/check-tags` runs in CI and rejects unknown, misused, unused, deleted or duplicate tags, queries that nothing satisfies, inheritance deeper than one step, and missing visibility or descriptions.

**Tag runtime (R49 §1, §5).** Gameplay tags are stable string IDs held in plain Luau sets `{[tagId] = true}` in `shared/core`, with an index from tag to definitions and cached instance results that are dropped when the entity, job, cell or status changes. Tags exist whether or not an entity has a model. The adapter may use one generic CollectionService tag to mark interactable models and one attribute holding the entity ID. These only link a model to its data, are cleared before a pooled model is reused, and never hold gameplay tags. Bitsets wait unless measurements require them.

### 5.2 Runtime and streaming (R04, R11, R12)
- The server owns one session. Fixed step 10 Hz for combat and movement; slower work goes through one event scheduler. The client sends commands and predicts only its own movement.
- One Roblox place. Keep engine streaming on. A server-side cell host builds and recycles cell content. An anchored focus part under the camera is the `ReplicationFocus`.
- Custom scriptable camera; default movement controls off; never swap `Player.Character` to possess another member.
- Positions are authoritative in the core, pathed by A* on the tile grid. Rigs follow them. On pause, anchor rigs and stop animations. Client rigs use the R15 layout and are pooled (D69).
- Simulation tiers: **Full** in the 3×3 cells around each party anchor (10 Hz for party and combat, 5 Hz others); **Reduced** in the 5×5 ring (1–2 Hz); **Abstract** outside, on scheduled events. Caps: 24 full and 24 reduced rigs including the party. Priority: party, engaged enemies, interacting NPCs, civilians, ambient. Actors in combat or conversation are pinned.
- Generate at most 2 NPCs per frame. Never more than 10 distant life checks per second. Send only what the player may know.
- Remote commands are type-checked, range-checked and rate-limited to 20 per second.
- Tag replication follows §3.21: the server sends each client only known tags. No gameplay tag is stored in replicated engine tags or attributes.
- Detection runs on the 10 Hz step at the staggered rates in §3.22. Hidden enemies and unknown watchers' cones are not replicated.

### 5.3 Save schema v1 (subset of R41)
```
root: { schema=1, content, gen_world, gen_npc, topology, world_id, owner, lock, generation, payload }
header:   { seed, sim_seconds, next_id, settings }
rng:      { combat, storyteller, weather, life, loot }
player:   { controlled_id, leadership_granted, aging_anchor, guidance, lessons, flags }
characters: { [id] = { kind, pos, cell, state, cond{hp,fat,mana,sat}, stats /* 12 incl. PERCEPTION */, usp,
              prof, skills, paths, titles, wound, injury, affinity, runes,
              job, home, recruit, loyalty, know, trait, look?, tg? } }
lineages: { [id] = { p1, p2, adopt, age0, day0, died } }
households, groups, unions, property, debts
inventories: { [id] = { holder, tallies, items[] } }   // items: def, qty, owner, dur, fresh, rune, stolen, tg?
reservations, life_events, pending_life, cohorts
regions.valewood: { discovery, cells{ [key] = deltas }, weather, habitats }
creatures{ [id] = { species, pos, hp, bond, order, inv, rider, tg? } }, party{ members, reserve, slot_creature, orders, auto? }
quests, factions, crimes, events, storyteller, economy{ ledger, tx }   // events keep cause
stealth{ watchers[]{obs, tgt, meter, st, last, t}, calls[], plan?, sneak[], ko{ [id]={t, imm} },
         carry{ [carrier]=carried }, met[], spared[], paid[], ambush{cooldown, known} }   // omitted when empty
businesses={}, colonies={}, migration_recovery={}
codex?{ b{ [species] = bits }, l{ lore_id... }, k{ knowledge_id... } }   // D73, omitted when empty
```
`look` (D68) holds the chosen appearance IDs for the player's character. A missing value keeps the plain figure. Unspent creation points are saved in `usp`.

`party.auto` (D65) is `{ [id] = { preset, rules[] (at most 2), work?{ [job] = 1–4 }, day? (24 letters W, F, S), on? } }`. A missing entry means Aggressive with no rules and settlement work off. An old `party.stances` entry maps Guard and Hold to Defensive, Keep distance and Passive to Cautious, and Balanced to Aggressive.

Player age uses a stored accumulated age plus the day counting resumed. `stats` holds the 12 core stats (D62). A record with no PERCEPTION entry loads it at 5, the starting value, so saves written before D62 still load. Committed claims are saved; other reservations are rebuilt. Tombstones mark removed generated things.

`tg` is an optional sorted list of at most 2 instance tag IDs, omitted when empty (R45 §5). The schema also allows it on cell deltas, though this loop writes it only on item stacks. `affinity` holds one of the IDs in §3.11. Type, derived and seed-generated tags are never written. The load step applies registry aliases before validation. Stacks with different `tg` stay apart.

`stealth` holds only active records and at most 4 KB. When full, the oldest one-day encounter memories go first and no new idle watchers are added; knockouts, plans and cooldowns stay. `met` keeps at most 8 memories and `paid` the last 32 rewarded stealth events. `carry` holds at most one entry per carrier, a few dozen bytes in all, inside the same 4 KB. The road ambush itself is an entry in `events`. Missing means empty, so older test saves still load. Visibility, cones, noises and Steam are not saved. After loading, restored enemies wait 2 s before a new attack.

`codex` (D73) is an optional world-level block that holds only codex facts not already saved elsewhere (§3.24): `b` maps a creature ID to bits for its bestiary unlock and learned facts, `l` lists lore IDs that cannot be derived later, and `k` lists learned-knowledge IDs the knowledge system does not already persist. It ships in the slice. Missing means empty, so older saves load and are filled by derivation. The Valewood example is 502 bytes, and the block is capped at 8 KB (new). It adds about 0.5 KB to the 176.5 KB estimate, about 177.0 KB, below the 200 KB hard target.

**Budget** (1 KB = 1,000 bytes). Estimate at the 80-NPC cap: 3 × 3 = 9, 20 × 1.5 = 30, 60 × 0.5 = 30, 150 cells × 0.2 = 30, global 15, 240 lineage × 0.15 = 36, 30 groups × 0.3 = 9, 200 tagged records × 0.06 = 12, stealth 4, PERCEPTION about 1.5 (D62: one more stat entry of about 18 bytes on each of up to about 80 character records), total 176.5 KB (lineage assumes short IDs; R41 measured 156 bytes). Hard target 200 KB. Keep detailed NPCs to 20 by demoting the least relevant, and lineage records to 240 by summarizing ancestors nobody living, known or tied to a quest refers to. Above 200 KB, prune optional history, never items or progress, and log an alert. Inline writes stay safe below 400 KB. The real mana-dense entry is 26 bytes, so 200 separate stacks add 5.2 KB (168.2 KB total); the 12 KB allowance is the planning figure from R49 §4.

**Later save sizes (R41 §5, R49 §4).** Adding the same 12 KB takes R41's middle stage, a larger Valewood with neighboring regions, from 389.5 KB to **401.5 KB**, over the 400 KB inline limit. That stage therefore writes in R41's split layout instead of trimming history: core state 51 KB (party 9, global 20, events 10, tags 12), lineage and population 250.5 KB (NPCs 170, lineage 62.5, groups 18), and regional cells 100 KB, each under the 500 KB section target and published through one root commit. The build that first allows worlds of that size must add split writes and measure them. This loop stays under 200 KB and needs only the existing reader for split envelopes.

### 5.4 Performance budget (R42)
The default targets are a low-end Android phone (2–3 GB) at 30 FPS and Xbox at 60 FPS, to check in testing (§7.2).

| Measure | Low-end Android (2–3 GB) | Xbox |
| --- | --- | --- |
| Frame rate | ≥ 30 FPS, p95 ≤ 33.33 ms | ≥ 60 FPS, p95 ≤ 16.67 ms |
| Frames over 100 ms | ≤ 1 per minute | same |
| Client memory | 1,000 MB, recalibrate after S0 | 2,000 MB, recalibrate |
| Memory after repeated routes | within 10% | same |
| First load / load from menu | ≤ 15 s / ≤ 10 s | ≤ 10 s / ≤ 7 s |
| Scene | < 1,000 draw calls, < 1M triangles | measured |
| Sounds | 16 | 32 |

Server: p95 frame ≤ 16.67 ms; AI and pathing 3 ms (hard 4) including 0.25 ms life events; 1 ms rig recycling; 2 ms cell building; 1 ms other simulation; memory under 50%. Camera switch ≤ 0.5 s, menu open ≤ 0.3 s, 95% of paths start within 0.5 s. Measure 3 runs of at least 3 minutes each. Tag lookups come out of the budget of the system that calls them (R49 §5): tag memory ≤ 1 MB server and ≤ 0.5 MB phone client (1 MB Xbox); index build ≤ 30 ms; one object's effective tags < 0.05 ms; per frame ≤ 0.3 ms of the AI budget, ≤ 0.2 ms of cell building and ≤ 0.2 ms of other simulation; client filtering ≤ 1 ms on phone and ≤ 0.5 ms on Xbox. Meshes and textures also follow the per-asset budgets in [asset-pipeline.md](asset-pipeline.md) (D70). Confirm at S7. Detection takes ≤ 0.5 ms of the AI budget and vision cones ≤ 0.3 ms on the client (§3.22). Per-observer Perception (D61) adds no measurable cost: each factor is cached and recomputed only when its inputs change.

## 6. Milestones and build backlog

S1–S8 are the R42 spikes. S0 adds setup. Each spike is boxed at 3–5 working days. Every acceptance test below is run by a person on an Android phone using touch and on Xbox using a controller, after automated tests pass. A crash, duplicated item or lost save fails the milestone. Long-duration tests use a test-only time skip. S5 uses prototype data where the full system comes later, and world settings use their Standard defaults until M8.

### 6.1 Milestones
| # | Milestone | After | Acceptance on phone and Xbox |
| --- | --- | --- | --- |
| S0 | Project skeleton and empty place | Sign-off | Join the place and see a build label that includes the tag count; record baseline memory and FPS. |
| S1 | Cameras, orders, pause (R42 S1) | S0 | 20 view switches keep positions; top-down keeps running; 60 s pause freezes all; plans start on resume. Check 4-stud tiles. |
| S2 | Saves and items (R42 S2) | S0 | 3 worlds, 20 save/load cycles, 10 interrupted saves, no cross-world transfer; an item with an instance tag survives and stacks apart. |
| S3 | Streaming (R42 S3) | S1, S2 | Cross boundaries 10 times per view; harvested node persists; tree age matches after reload; enter an interior. |
| S4 | On-foot combat and AI (R42 S4) | S3 | Win a 3-on-4 fight within budget at 24 + 24 rigs; revive and recover from a wipe. A connected direct strike always hits and ordered attacks roll. Sight reaches 8 tiles by day and 6 in the dark; a partial meter investigates and an attack alerts. |
| S5 | UI shell (R42 S5) | S4 | Testers inspect, view a Path, transfer, order while paused, filter by tag and trade; 5 of 6 unaided. Prototype sneak control, meter and cones are readable. |
| S6 | Off-screen life (R42 S6) | S2, S4 | Run 100–1,000 abstract people at 5× within budget; a birth and an inheritance happen once across reload; nothing moves offline. At 80 people the save fits 200 KB. |
| M1 | Progression core | S5 | Earn steps, equip and bench Paths, collect Insight, gain a Class, unlock the Profession slot. A stealth event earns Stealth practice, and the Path of the Quiet Step is offered. |
| M2 | Survival and crafting | S4, S5 | Gather, craft a bow, cook, sleep, and heal a lasting injury by medicine and by four healer visits. |
| M3 | World and opening | M1, M2, S6 | Play clearing → Asterisk with guidance and again without; Leadership 1 arrives once. Rescue Gareth by sneaking, knockout or a planned ambush; carry and set down the knocked-out captor; sight range follows each observer's Perception; detection stays within 0.5 ms. Set a companion's preset and two rules and see them used in a fight; set work ranks and a schedule, which survive reload (D65). Create a character with a name, looks and stats and see them kept after reload (D68). |
| S7 | Integrated slice (R42 S7) | M3 | Opening, one recruit, one camp, save and reload; inspect and filter by tag, seeing one **Unknown** marker; slip past the captor and run the optional road-ambush test (§4.10); reload during a knockout or while carrying; a companion follows its work ranks and schedule at a settlement (D65); open the Codex tab from the System menu and from the game menu's Field Guide entry, unlock a bestiary entry with a successful Observation check, see only known facts with one **Unknown** marker, and keep codex progress across save and reload (D71–D75); 15 minutes within budget. **Owner checkpoint (D47).** |
| M4 | Trade, factions, events | S7 and owner approval | Buy, barter, commit and settle a theft, raise standing, finish one Missing Cart. Unseen theft goes unreported; spot and escape a road ambush on each storyteller setting. |
| M5 | People and families | S7 and owner approval | Befriend an NPC, help or secretly harm one, found a house, and reach heir succession. Recruit a spared outlaw. |
| M6 | Creatures, magic, time | S7 and owner approval | Tame a deer, see both cards, cast with each of the four elements, trigger all four element interactions with readable previews, cancel and interrupt a Ritual, create an 8-minute Camp Ward with mana-dense wood, watch weather and a season change. Steam hides both sides and Air restores sight; a hound hears twice as far. |
| M7 | Content complete | M4–M6 | Finish Home Again both ways, all side quests and the cistern. Every hostile encounter works with any element. |
| M8 | Setup, accessibility, polish | M7 | Create all three presets, change a rule mid-game, play at 200% text with remapped controls. Notice states read without color or sound. |
| M9 | Loop complete | M8 | All of §1.4 passes in the R24 playtest with 3 new players per device. Stealth rules hold at maximum population and creature density. |
| F1 | Mounted phase (R42 S8) | M9 (D45) | Buy a mount into the shared slot; three riders mount, move, charge, pause, dismount in all views; reload keeps state. Uses R26 speeds (1.5× road, 1.25× open) and R34's +20% charge. Needs its own short spec, including how mounts for two companions fit the single shared slot. |

**S7 review checkpoint (D47)** [fixed]. After S7's acceptance tests pass, the build stops. The owner playtests the slice on an Android phone and on Xbox. Builders hand over the playable slice, the measured performance and save sizes, and a short list of known problems. No M4–M9 work starts until the owner approves going ahead. The owner may instead ask for fixes and another playtest, or for cuts in the order given in §7.1.

### 6.2 Build backlog
Each item touches 2–3 files. Paths are relative: `sys/` = shared/system, `sim/` = shared/sim, `data/` = shared/data, `srv/` = roblox/server, `cli/` = roblox/client, `ui/` = roblox/client/ui, `t/` = tests/shared. The `.luau` extension is implied. Each milestone's last wiring item connects its modules to the session host.
| ID | Milestone | Work | Files |
| --- | --- | --- | --- |
| B001 | S0 | Repo tooling and boundary check | `rokit.toml`, `selene.toml`, `tools/check-boundaries/main` |
| B002 | S0 | RNG, IDs, fixed step | `shared/core/rng`, `shared/core/ids`, `t/core_spec` |
| B003 | S0 | Tuning table and scheduler | `shared/core/tune`, `shared/core/scheduler`, `t/scheduler_spec` |
| B004 | S0 | Tag sets, effective tags, one-step inheritance and queries | `shared/core/tags`, `shared/core/tagquery`, `t/tags_spec` |
| B005 | S0 | Tag registry with visibility, descriptions, elements and validator | `data/tags`, `shared/schema/tags`, `tools/check-tags/main` |
| B006 | S0 | Session, commands, events | `shared/api/session`, `shared/api/commands`, `shared/api/events` |
| B007 | S0 | Place, host, remotes | `roblox/places/default.project.json`, `srv/host`, `roblox/shared/remotes` |
| B008 | S1 | Clock and movement | `sim/time`, `sim/movement`, `t/movement_spec` |
| B009 | S1 | Order queue and follower | `sim/orders`, `sim/follow`, `t/orders_spec` |
| B010 | S1 | Camera rig and blend | `cli/camera/rig`, `cli/camera/blend` |
| B011 | S1 | Input router and bindings | `cli/input/router`, `cli/input/bindings` |
| B012 | S1 | Touch HUD prototype | `cli/input/touch`, `ui/hud_proto` |
| B013 | S1 | Controller reticle | `cli/input/gamepad`, `cli/input/reticle` |
| B014 | S1 | Rig sync and pause freeze | `srv/rigsync`, `cli/render/rigs` |
| B015 | S1 | S1 test area and wiring | `srv/test_s1`, `cli/main`, `ui/time_banner` |
| B016 | S2 | Inventory and ledger | `sim/inventory`, `sim/ledger`, `t/inventory_spec` |
| B017 | S2 | Save serializer and validator | `shared/save/serialize`, `shared/schema/save`, `t/save_spec` |
| B018 | S2 | Instance tags, stacking and aliases | `shared/core/tagstore`, `shared/save/tagalias`, `t/tagstore_spec` |
| B019 | S2 | Envelope and migration | `shared/save/envelope`, `shared/save/migrate`, `t/migrate_spec` |
| B020 | S2 | DataStore adapter and lock | `srv/storage`, `srv/lock`, `tests/roblox/storage_spec` |
| B021 | S2 | Slots index and autosave | `srv/slots`, `srv/autosave`, `tests/roblox/slots_spec` |
| B022 | S2 | Slot menu and wiring | `ui/slots`, `ui/save_indicator`, `srv/wiring_saves` |
| B023 | S3 | Cell model and generator | `sim/world`, `sim/worldgen`, `t/world_spec` |
| B024 | S3 | Spawn biomes, cell biome and generated tree tags | `sim/placement`, `data/biomes`, `t/placement_spec` |
| B025 | S3 | Grid A* pathing | `sim/pathing`, `sim/pathqueue`, `t/pathing_spec` |
| B026 | S3 | Cell streaming lifecycle | `sim/stream`, `srv/cellhost`, `t/stream_spec` |
| B027 | S3 | Terrain and prop rendering | `srv/terrain`, `srv/props`, `cli/render/occlusion` |
| B028 | S3 | Discovery and deltas | `sim/discovery`, `sim/deltas`, `t/discovery_spec` |
| B029 | S3 | Interior test and wiring | `data/cells/test_interior`, `srv/wiring_world` |
| B030 | S4 | Stats and derived values, including PERCEPTION as the 12th stat (D62) | `sys/stats`, `data/stats`, `t/stats_spec` |
| B031 | S4 | Damage, direct-hit and rolled-hit formulas | `sim/combat/formula`, `sim/combat/status`, `t/formula_spec` |
| B032 | S4 | Actions, encounters, downing | `sim/combat/actions`, `sim/combat/encounter`, `t/encounter_spec` |
| B033 | S4 | Stances and companion AI | `sim/ai/companion`, `sim/ai/targeting`, `t/companion_spec` |
| B034 | S4 | Enemy AI and telegraphs | `sim/ai/enemy`, `cli/render/telegraph`, `t/enemy_spec` |
| B035 | S4 | Simulation tiers and caps | `sim/tiers`, `srv/rigpool`, `t/tiers_spec` |
| B036 | S4 | Replication and prediction | `srv/replicate`, `cli/predict`, `srv/authority` |
| B117 | S4 | Sight cones, blockers, cover and light | `sim/stealth/sight`, `t/sight_spec` |
| B118 | S4 | Notice meter, investigation and calm-down | `sim/stealth/notice`, `sim/ai/enemy`, `t/notice_spec` |
| B037 | S4 | Combat HUD and S4 wiring | `ui/combat_hud`, `data/creatures`, `srv/wiring_combat` |
| B038 | S5 | Navigation stack and widgets | `ui/nav`, `ui/widgets`, `ui/theme` |
| B039 | S5 | Status and inspect prototypes | `ui/status`, `ui/inspect` |
| B040 | S5 | Inventory and transfer panel | `ui/inventory`, `ui/transfer` |
| B041 | S5 | Tag chips, descriptions and filter panel | `ui/tagchips`, `ui/tagfilter` |
| B042 | S5 | Party bar and order strip | `ui/partybar`, `ui/orderstrip` |
| B043 | S5 | Dialogue frame and map frame | `ui/dialogue`, `ui/map` |
| B119 | S5 | Sneak input, notice meter and vision cones | `cli/render/cones`, `ui/stealth`, `cli/input/bindings` |
| B044 | S5 | Paths frame and S5 wiring | `ui/paths`, `cli/wiring_ui` |
| B045 | S6 | Abstract travel and schedules | `sim/abstract`, `data/schedules`, `t/abstract_spec` |
| B046 | S6 | Lineage and age clocks | `sim/family/lineage`, `sim/family/aging`, `t/lineage_spec` |
| B047 | S6 | Births, passing, inheritance | `sim/family/life`, `sim/family/inherit`, `t/life_spec` |
| B048 | S6 | Household generation | `sim/people/generate`, `data/names`, `t/generate_spec` |
| B049 | S6 | Cohorts and pending changes | `sim/people/cohorts`, `sim/people/events`, `t/cohorts_spec` |
| B050 | S6 | S6 stress and save size | `t/s6_stress_spec`, `srv/wiring_life` |
| B051 | M1 | Proficiencies and action events | `sys/proficiencies`, `data/proficiencies`, `t/prof_spec` |
| B052 | M1 | Path steps, slots, dormancy | `sys/paths`, `sys/slots`, `t/paths_spec` |
| B053 | M1 | Tag-based prerequisites and step sources | `sys/tagrules`, `t/tagrules_spec` |
| B054 | M1 | Rewards, perks, caps | `sys/rewards`, `sys/perks`, `t/rewards_spec` |
| B055 | M1 | Insight and Class offers | `sys/classes`, `sys/insight`, `t/classes_spec` |
| B056 | M1 | Skills, facets, merges and merge tag preview | `sys/skills`, `sys/evolve`, `t/skills_spec` |
| B057 | M1 | Leadership, titles, Race Level | `sys/leadership`, `sys/titles`, `t/titles_spec` |
| B058 | M1 | Canon Path data | `data/paths/general`, `data/paths/profession`, `data/paths/class` |
| B059 | M1 | Added Paths, skills, titles data | `data/paths/everyday`, `data/skills`, `data/titles` |
| B060 | M1 | Content validation and wiring | `shared/schema/content`, `t/content_spec`, `srv/wiring_progress` |
| B061 | M2 | Items, nodes, recipes data | `data/items`, `data/nodes`, `data/recipes` |
| B062 | M2 | Gathering and regrowth | `sim/work/gather`, `sim/work/regrow`, `t/gather_spec` |
| B063 | M2 | Recipe inputs by tag and tree traits | `sim/work/inputs`, `sim/work/traits`, `t/inputs_spec` |
| B064 | M2 | Crafting, repair, jobs | `sim/work/craft`, `sim/work/jobs`, `t/craft_spec` |
| B065 | M2 | Structures and field tasks | `sim/work/build`, `sim/work/chores`, `t/build_spec` |
| B066 | M2 | Hunger and Fatigue | `sim/survival/needs`, `sim/survival/food`, `t/needs_spec` |
| B067 | M2 | Wounds and injuries | `sim/survival/injury`, `data/injuries`, `t/injury_spec` |
| B068 | M2 | Camp, rest, wipe pack | `sim/survival/camp`, `sim/survival/defeat`, `t/camp_spec` |
| B069 | M2 | Craft and camp UI, wiring | `ui/crafting`, `ui/camp`, `srv/wiring_survival` |
| B070 | M3 | Valewood layout data | `data/cells/region`, `data/cells/roads`, `data/cells/sites` |
| B071 | M3 | Opening site templates | `data/cells/opening`, `data/cells/asterisk` |
| B072 | M3 | Quest engine | `sys/quests`, `sim/quests_bind`, `t/quests_spec` |
| B073 | M3 | Opening quests and dialogue | `data/quests/opening`, `data/dialogue/opening` |
| B074 | M3 | Guidance and Field Guide | `sim/guidance`, `ui/guide`, `t/guidance_spec` |
| B075 | M3 | Recruitment basics and roster | `sim/recruit/core`, `sim/party`, `t/party_spec` |
| B076 | M3 | Authored people data | `data/people`, `data/groups` |
| B120 | M3 | Sneaking, noise and distraction | `sim/stealth/noise`, `sim/movement`, `t/noise_spec` |
| B121 | M3 | Knockouts | `sim/stealth/knockout`, `data/actions`, `t/knockout_spec` |
| B122 | M3 | Ambush plans, triggers and opener bonus | `sim/stealth/ambush`, `sim/combat/formula`, `t/ambush_spec` |
| B123 | M3 | Shared alerts and detection scheduling | `sim/stealth/alerts`, `sim/stealth/schedule`, `t/alerts_spec` |
| B124 | M3 | Ambush planner | `ui/ambush`, `ui/orderstrip` |
| B125 | M3 | Road ambush checks and opening stealth lesson | `sim/stealth/road_ambush`, `data/quests/rescue`, `t/road_ambush_spec` |
| B126 | M3 | Stealth save records | `sim/stealth/save`, `shared/schema/save`, `t/stealth_save_spec` |
| B130 | M1 | Stealth proficiency, practice events and noise scaling | `sys/proficiencies`, `data/proficiencies`, `t/stealth_prof_spec` |
| B131 | M1 | Path of the Quiet Step, Tiers I–II, with the Tier III hold | `data/paths/profession`, `sys/paths`, `t/quiet_step_spec` |
| B077 | M3 | Character creation: name, appearance and stats (D68) | `sys/creation`, `ui/creation`, `srv/wiring_opening` |
| B132 | M3 | Perception-scaled sight range and creature PERCEPTION band on the compact card | `sim/stealth/sight`, `data/creatures`, `ui/creaturecard` |
| B133 | M3 | Carrying and setting down knocked-out people | `sim/stealth/carry`, `sim/movement`, `t/carry_spec` |
| B134 | M3 | Carry controls, prompts and carrying label | `ui/stealth`, `cli/input/bindings` |
| B135 | M3 | Carry save field and reload while carrying | `sim/stealth/save`, `shared/schema/save`, `t/stealth_save_spec` |
| B136 | S4 | PERCEPTION as the 12th stat: creation with 10 free points, Scout spread +2 PERCEPTION, Status and Trusted inspect showing 12 stats, save default of 5 for a missing PERCEPTION (D62) | `sys/stats`, `ui/status`, `shared/save/migrate` |
| B137 | M3 | Observation and road-ambush checks read PERCEPTION instead of WIS; creature PERCEPTION stat values (D62) | `sim/stealth/road_ambush`, `data/creatures`, `t/road_ambush_spec` |
| B078 | S7 | Slice scenario and checks | `t/slice_spec`, `srv/perf_probe` |
| B127 | S7 | S7 stealth scenarios | `data/test_stealth`, `srv/test_stealth` |
| B079 | M4 | Prices and trade | `sim/economy/price`, `sim/economy/trade`, `t/trade_spec` |
| B080 | M4 | Merchants, inflow, sinks | `sim/economy/market`, `sim/economy/flow`, `data/merchants` |
| B081 | M4 | Caravan | `sim/economy/caravan`, `sim/economy/producers`, `t/flow_spec` |
| B082 | M4 | Factions and standing | `sim/factions`, `data/factions`, `t/factions_spec` |
| B083 | M4 | Theft, witnesses, cases | `sim/crime`, `ui/case`, `t/crime_spec` |
| B084 | M4 | Storyteller, events and derived threat tag | `sim/storyteller`, `data/events`, `t/storyteller_spec` |
| B085 | M4 | Missing Cart template | `sim/quests_gen`, `data/quests/templates`, `t/gen_quest_spec` |
| B128 | M4 | Witness rule and random road ambushes | `sim/stealth/witness`, `sim/storyteller`, `t/witness_spec` |
| B086 | M4 | Trade UI, notices, wiring | `ui/trade`, `ui/notices`, `srv/wiring_society` |
| B087 | M5 | Familiarity, inspection data and known-tag view | `sim/people/knowledge`, `srv/inspect_dto`, `t/knowledge_spec` |
| B088 | M5 | Willingness and routes | `sim/recruit/score`, `sim/recruit/routes`, `t/recruit_spec` |
| B089 | M5 | Covert harm and discovery | `sim/people/harm`, `t/harm_spec` |
| B090 | M5 | Loyalty and camp talk | `sim/recruit/loyalty`, `data/dialogue/camp`, `t/loyalty_spec` |
| B091 | M5 | Partnership, adoption, houses | `sim/family/player`, `sim/family/groups`, `t/groups_spec` |
| B092 | M5 | Succession | `sim/family/succession`, `ui/succession`, `t/succession_spec` |
| B129 | M5 | Spared outlaws and encounter memory | `sim/stealth/memory`, `t/memory_spec` |
| B093 | M5 | Families, join UI, wiring | `ui/families`, `ui/join`, `srv/wiring_people` |
| B094 | M6 | Habitats and wildlife | `sim/creatures/habitat`, `sim/creatures/wild`, `t/habitat_spec` |
| B095 | M6 | Taming and shared slot | `sim/creatures/tame`, `ui/creaturecard`, `t/tame_spec` |
| B096 | M6 | Mana, elements and casting | `sim/magic/mana`, `sim/magic/cast`, `data/magic` |
| B097 | M6 | Runes and Rituals | `sim/magic/runes`, `sim/magic/ritual`, `t/magic_spec` |
| B098 | M6 | Weather and lighting | `sim/weather`, `cli/render/sky`, `t/weather_spec` |
| B115 | M6 | Element reactions, Fire resistance from Wet ground and Earth protection capped at −20%, and surface limits (§3.11, D52) | `sim/magic/reactions`, `data/reactions`, `t/reactions_spec` |
| B116 | M6 | Reaction previews, Earth protection previews, surface rendering and tile aiming for phone and Xbox | `ui/reactions`, `cli/render/surfaces` |
| B099 | M6 | Season visuals, reactions and wildlife wiring | `cli/render/seasons`, `ui/clock`, `srv/wiring_wild` |
| B100 | M7 | Home Again content | `data/quests/home`, `data/dialogue/home`, `t/home_spec` |
| B101 | M7 | Side quests part 1 | `data/quests/side_a`, `data/dialogue/side_a` |
| B102 | M7 | Side quests part 2 | `data/quests/side_b`, `data/dialogue/side_b`, `t/side_spec` |
| B103 | M7 | Settlements and farm layout | `data/cells/mossel`, `data/cells/farm` |
| B104 | M7 | Ruins, mechanisms, cistern | `data/cells/ruins`, `data/cells/cistern`, `sim/mechanisms` |
| B105 | M7 | Journal, ambient dialogue, completion | `ui/journal`, `data/dialogue/ambient`, `srv/wiring_content` |
| B106 | M8 | World settings rules | `sim/settings`, `data/settings`, `t/settings_spec` |
| B107 | M8 | Setup and rules screens | `ui/setup`, `ui/worldrules` |
| B108 | M8 | Preferences and remap | `srv/prefs`, `cli/input/remap`, `ui/settings` |
| B109 | M8 | Text, color, motion options | `ui/a11y_text`, `ui/a11y_color`, `cli/camera/comfort` |
| B110 | M8 | Assists and captions | `sim/assists`, `ui/captions` |
| B111 | M8 | Audio keys | `data/audio`, `cli/audio/player` |
| B112 | M8 | Art pass for rigs and props (D69, D70) | `cli/render/shapes`, `data/visuals`, `srv/wiring_polish` |
| B113 | M9 | Full-loop and balance runs | `t/loop_spec`, `tools/sim-runner/balance` |
| B114 | M9 | Cross-check suite | `t/decisions_spec`, `tools/sim-runner/main` |
| B138 | M3 | Field behavior presets and priority rules (D65) | `data/autonomy`, `sim/ai/autonomy`, `t/autonomy_spec` |
| B139 | M3 | Companion behavior screen, commands and save fields (D65) | `ui/behavior`, `shared/api/autonomy`, `shared/schema/save` |
| B140 | M3 | Settlement work ranks and day schedule: data model and interface (D65) | `sim/work/routine`, `t/routine_spec` |
| B141 | S7 | Run settlement work through the S6 schedules and M2 jobs (D65) | `sim/work/autojobs`, `srv/wiring_autonomy`, `t/autojobs_spec` |
| B142 | M3 | Innate trait and Magical Aptitude in character creation, after M1 (D68) | `sys/creation`, `ui/creation`, `t/creation_traits_spec` |
| B143 | M3 | R15 rig with creation looks (D69) | `core/rigdef`, `cli/render/r15`, `cli/render/rigs` |
| B144 | M3 | Code-driven joint animation (D69) | `data/clips`, `core/anim`, `cli/render/telegraph` |
| B145 | M3 | Asset manifest, Blender generators and upload workflow (D70) | `data/assets`, `tools/assets`, `.github/workflows/upload-assets` |
| B146 | S7 | Load approved meshes with primitive fallbacks, after owner review (D70) | `srv/assets`, `srv/props`, `cli/render/r15` |
| B147 | S7 | Codex knowledge: Observation-check bestiary unlocks, lore paragraph conditions, glossary and learned knowledge, server view of known facts, optional `codex` save block (D71, D73–D75) | `sim/codex`, `data/codex`, `shared/schema/save`, `t/codex_spec` |
| B148 | S7 | Codex tab as the sixth System menu tab, game menu Field Guide entry opens it, Lessons moved in (D72) | `ui/codex`, `ui/guide`, `cli/wiring_ui` |

Total: 148 items, 7 of them for tags, 21 for stealth or Perception, 4 for companion autonomy, 4 for rigs and meshes and 2 for the codex (D71–D75). B115 onward keep their IDs and sit with their milestone. F1 is split later in its own spec.

### 6.3 Integration contracts
M3 systems built ahead of M1 and M2 connect to them through `shared/api/contracts.luau`. The providers, events and defaults are listed in [integration-contracts.md](integration-contracts.md), together with the stand-ins used by the authored opening.

## 7. Risks and open questions

### 7.1 Risks
| Risk | Mitigation |
| --- | --- |
| Scope: 148 items is a large first loop | Gate after S4 and the owner review checkpoint at S7 (D47). If cuts are needed, trim in this order while keeping each decision covered: spare events, the sixth added Path, hound taming, ruins down to one, generated hires. |
| Phone performance with three views | R42 fallbacks; lower ambient rigs first; owner approves any lower target. |
| Pausing physics-driven characters | Core owns positions; rigs only follow. Proven in S1. |
| Lineage and history grow without limit | Caps in §3.1 and §5.3; S6 measures. |
| Little content is seen in the long tail (heir at ~170 h) | Automated long-run tests; nothing in the first sessions depends on it. |
| Authored people age out | Understudies and role succession. |
| Class Tier I feels late | Tune step sources and gather density in M9; thresholds stay as canon defaults unless the owner agrees. |
| XP slider and step exploits | Throttle, Trivial rule, one-time rewards, repeat limits on trades and chores. |
| Inflation or runaway tallies | Finite merchant cash, capped inflow, sinks, simulated 100-day economy test. |
| Rewarding covert harm at 13+ | Property only, offscreen, guaranteed discovery risk, no quest requires it. |
| Player-entered house names | Platform text filtering, with generated names as fallback. |
| No testers or no Xbox at hand | Automated checks continue, but a device gate stays open. Plan access before S1. |
| Missing audio | Blank keys are silent; captions and visuals carry the information. |
| Mesh missing, rejected or slow to load (D70) | Primitive fallback for every use; owner preview before upload. |
| R15 rigs and meshes cost too much on phones (D69, D70) | Pooled rigs, slower animation for distant rigs, per-asset budgets; measure on a device. |
| Tag sprawl or surprise substitutions | Registry governance in R45 §6, CI checks, a preview of chosen inputs. |
| A hidden tag leaks through a filter or an engine tag | Gameplay tags stay in server data; only known tags are sent. Tested with B087. |
| Element reactions clutter a phone screen | Only four interactions and at most 12 temporary surfaces; check readability and frame rate at M6. |
| Direct control outclasses ordered fighting | Compare clear times and damage taken between modes in S4 and M9, and bring any large gap to the owner. D44 itself is fixed. |
| Knockouts and ambushes trivialize fights | Needs an unaware target from behind; 30 s immunity; one opener per enemy inside the +50% cap. Compare approaches in S7 and M9. |
| Stealth is too hard alone or on a phone | Gradual meter, optional routes, one-tap actions and at most 4 cones. The owner judges it at S7. |
| Detection costs too much at high population | Per-frame caps and downgrade steps in §3.22; stress test at M3, S7 and M9. |
| Sight is shorter than bow range | Ranged ambushes on visible enemies still work; check fairness in S4. Hidden enemies beyond sight stay hidden. |
| Only four outlaws exist for road ambushes | Groups shrink to the free outlaws; measure event frequency in M9. |

### 7.2 Open questions and testing defaults
No open questions remain from the previous list. The earlier answers are decisions 49–55, and core stealth is decision 56, in [vision §5](../vision.md#5-decisions--owner-2026-12-28). The spec as a whole was signed off by the owner on 2026-12-29.

The owner answered the four questions from R51 §10 on 2026-12-28, recorded as decisions 57–60, and added decisions 61 and 62:
- Quiet movement grows a new Stealth proficiency and the entry tiers (I and II) of a dedicated stealth Profession Path, with Agility primary and Dexterity secondary (D57).
- S7 holds the stealth rescue and an optional road-ambush test (D58).
- Calm replaces road ambushes with a minor roadside warning with one Barkcutter (D59).
- Carrying knocked-out people is in the first loop, for any adult the player can knock out (D60).
- Each observer's sight range scales with its Perception (D61).
- Perception is the 12th core stat, PERCEPTION (D62).

Still open for later phases: whether lethal takedowns and knockouts of peaceful NPCs are ever added. Nothing in this loop depends on the answer.

The following defaults were taken and will be checked and tuned in testing. They are not separate owner decisions.

| Default | Value | Where checked |
| --- | --- | --- |
| World scale | 4 studs per tile; Valewood is 20 × 12 cells | §3.3, §4.2; S1, S3 |
| Player lifespan | Starts at 24 and passes at 60, after 168 hours of play | §3.9; M5, M9 |
| Race Level | Shown, with no rewards | §3.4; M1, S7 |
| Devices and frame rate | Android phone at 30 FPS and Xbox at 60 FPS | §5.4; every milestone |
| Tree ages | Trees keep their seeded age, including after regrowth | §3.13; S3 |
| Stealth tuning | Sight, meter rates, +20% opener, ambush checks of 10/5/0 and a 60 s knockout | §3.22; S4, S7, M9 |
| Stealth growth and carrying | 70/30 Agility/Dexterity weighting, −0.05 tile sneak noise per Stealth level, 0.75-tile floor, and carrying at 1.5 tiles/s | §3.22; M1, M3, S7 |
| Perception scaling | 2.5% range per Perception point, ±25% bounds and a 12-tile cap | §3.22; S4, S7, M9 |
| Perception stat values | Creature bands Dull 1, Ordinary 5, Sharp 7, Keen 9; 10 free points at creation unchanged | §3.4, §4.4; S4, M3 |

## 8. Decision cross-check
| D | Where | D | Where |
| --- | --- | --- | --- |
| 1 | §3.1 | 25 | §3.2 |
| 2 | §1, §2 | 26 | §1.5 (colonies out) |
| 3 | §3.7, §4.3 | 27 | §3.9 |
| 4 | §3.1, §3.10, §3.22 | 28 | §3.15 |
| 5 | §3.8, §3.22 | 29 | §3.21, §4.3 |
| 6 | §3.6, §4.9 | 30 | §3.11 |
| 7 | §3.2, §3.17 | 31 | §3.12 |
| 8 | §3.6 | 32 | §3.4 |
| 9 | §3.3 | 33 | §3.13 |
| 10 | §3.9 | 34 | §3.14 |
| 11 | §1.5 (colonies out) | 35 | §3.9 |
| 12 | §3.12 | 36 | §4.6 |
| 13 | §3.17 | 37 | §3.16 |
| 14 | §3.15, §3.22 | 38 | §3.4 |
| 15 | §1.5, §3.3 | 39 | §3.15 |
| 16 | §1.5, §6.1 F1 | 40 | §1.5 |
| 17 | §3.7 | 41 | §3.9 |
| 18 | §1.5 (jail out) | 42 | §3.1 |
| 19 | §3.9, §3.21 | 43 | §3.21, §4, §5 |
| 20 | §3.9, §4.3, §4.6, §3.22 | 44 | §3.10, §3.22 |
| 21 | §3.9, §3.22 | 45 | §1.5, §6.1 F1 |
| 22 | §3.9 | 46 | §3.4, §3.8, §3.16, §3.22 |
| 23 | §4.7 | 47 | §6.1, §7.1, §4.10 |
| 24 | §3.16 | 48 | §1.5, §3.11, §3.21, §4.8 |
| 49 | §3.11, §3.21 | 53 | §3.12 |
| 50 | §1.5, §3.11, §4.8 | 54 | §3.11, §3.13, §3.14 |
| 51 | §1.5, §3.11 | 55 | §3.21, §6.1 S7, §3.22 |
| 52 | §1.5, §3.11, §4.8, §6, §3.22 | 56 | §1.5, §3.22, §4.6, §4.10, §6 |
| 57 | §1.5, §3.4, §3.5, §3.21, §3.22, §4.7, §6.1 M1 | 60 | §1.5, §3.22, §5.3, §6.1 M3 |
| 58 | §4.10, §6.1 S7 | 61 | §3.2, §3.15, §3.16, §3.22, §4.4, §5.4 |
| 59 | §3.22, §4.6 | 62 | §1.5, §3.3, §3.4, §3.9, §3.16, §3.21, §3.22, §4.3, §4.4, §5.3, §6.2 |
| 63 | §3.18 | 64 | §3.2, §3.10 |
| 65 | §3.8, §3.18, §3.23, §5.3, §6 | 66 | §3.3, §3.22 |
| 67 | §3.7 | 68 | §2.4, §3.4, §5.3, §6 |
| 69 | §0, §3.4, §3.20, §5.2, §6.2, §7.1 | 70 | §0, §3.20, §5.4, §6.2, §7.1 |
| 71 | §1.5, §3.24, §6.1 S7, §6.2 | 72 | §3.7, §3.18, §3.24, §6.2 |
| 73 | §3.17, §3.24, §5.3, §6.2 | 74 | §3.3, §3.24, §6.2 |
| 75 | §3.24 | | |

Conflicts found while writing and how they were settled:
- **Class Insight.** The six canon non-Class Paths yield at most 84 of 100 Insight, so six Basic Paths were added.
- **Taming.** R28 §7 put taming after the loop. Simple taming is included so D24 and D37 are present.
- **Permadeath.** D42 lists it and D4 calls it later. It is reserved and Off.
- **Basic crime.** R13 and R25 defer it. A minimal theft and fine path is included so D21 and D39 work.
- **Roads and weather.** R38 says a tree falls in a storm; with no storms here it follows rain. R35's rain cape now reduces off-road Fatigue in rain.
- **Merchants.** R36 wants an Asterisk herbalist that R38 lacks, so Brenna Hollis and Corin Osk were added, plus an ID for Esi Merret.
- **Time speed and recruitment retry.** C06 gives 5× from the start. Persuasion retries follow the newer R27 (1 day).
- **Tags.** R01's example tags and this spec's earlier loose Path tags map to R45. Class scoring reads an explicit query, so broader new tags add no matches. Trailwise now scores for Hunter through `form.track`.
- **Hit rolls.** R34 §4 uses one roll for every mode; D44 overrides it. Enemy attacks are resolved by AI and keep the roll. In direct control, hit bonuses become half as many crit points.
- **Mounted timing.** R42 S8 allowed F1 straight after S7. D45 places it after M9.
- **Ancient Forest.** §3.3 referred to a pocket that §4.2 did not place, so Deepbough Hollow now places it.
- **Three riders in F1.** Whether companions can ride while D37 gives one shared slot stays with the F1 spec. D46 sets only the first-loop cap.
- **Elements.** D48 rejects the invented affinity names. The four starting elements map one to one onto the existing skills' roles: Fire, Water, Earth and Air. D49–D51 approve R50's chart, the four starting elements and Magical Aptitude. D52 adds four element interactions; the Steam surface uses `cond.steam`, so the deferred Steam element stays unused.
- **Tag storage.** R45 once stored `errand.threat` on one kind of event, against the rule that only mana-dense wood stores a tag. It is now derived (R49).
- **Per-object tags.** D43 keeps per-instance tags such as a tree's age or mana-dense per object. They are held per object at runtime; while they equal what the seed generates, leaving them out of the save loses nothing.
- **Mid-stage save.** R41's middle stage reaches 401.5 KB with tags and moves to the split layout (§5.3).

- **Healing and magic.** D53 lets four healer visits clear a lasting injury, extending D12 and D31. Healing magic still removes no wounds or injuries.
- **Steam and sight.** Steam blocks line of sight for ranged attacks only. A directly controlled strike that still connects always hits (D44).
- **Witness range.** R13 uses 12 tiles and the earlier §3.15 used 8 with no cone. All first-loop witnesses use the cone and range in §3.22 (R51).
- **Elements and stealth.** R51's Steam and Air rules match D52. R51 predates the revised damage pair and left damage open; §3.11 governs.
- **Last-moment ambush check.** R51 gave the 4-tile check difficulty 0 and let success call off the ambush. Every starting character passes difficulty 0, so nobody could be ambushed, against D56. The check now only braces that member.
- **Sneak button.** R51 put Sneak on the left-stick click, which §3.11 uses for tile aiming, so Sneak moved (§3.22).
- **Soft cover.** R51 tied cover to `feat.plant`, which marks harvest nodes. Cover is an authored tile flag here.

- **Quiet movement and Tracking.** R51 reused Tracking and added no Path. D57 adds the Stealth proficiency and the Path of the Quiet Step, so Tracking returns to reading tracks only.
- **Partial Path.** D57 limits the first loop to the Path's entry tiers. Tiers I and II follow the Basic reward curve, and progress holds at the Tier III threshold, as gated Tiers already do (§3.5). The Path cannot reach Tier III here, so it cannot unlock the dedicated Profession slot in this loop.
- **Carrying.** R51 deferred carrying. D60 adds it for any adult the player can knock out, which in this loop means hostile adults. Dedicated hide spots stay deferred; existing soft cover still hides a person set down in it.
- **Perception.** D61 asks for each observer's Perception. It was first read from the awareness value, K(WIS) + Observation − 1, with a typed `perception` value for creatures. Range and fill are both clamped, so Perception and Stealth cannot stack without limit.
- **Perception stat.** D62 makes Perception the 12th core stat and replaces that derived value with K(PERCEPTION) + Observation − 1. This adds a stat to the 11 stats of the signed-off Path canon (R01 §7.1, "No new stats") and of the original audit; the owner decision wins, and the canon stat order and IDs are kept, with PERCEPTION appended. The research reports still say 11 stats and are read as superseded on this point. Creature bands keep their detection values by mapping Dull, Ordinary, Sharp and Keen to PERCEPTION 1, 5, 7 and 9, since a creature adds no Observation. Moving Observation checks from WIS to PERCEPTION leaves WIS with healing, Mana regeneration, burning and poison resistance, and Tracking. The free-point budget stays at 10, so no character gains points to spend.

Rechecked against D1–D62 after adding decision 62. No remaining conflict was found.

- **Xbox game menu.** The earlier table put the game menu on the Menu button, which Roblox reserves on Xbox. D63 moves it to holding D-pad up; a tap keeps opening the pack, which the build already binds to D-pad up.
- **Time speed in combat.** The earlier §3.2 said combat forces 1×, and S4 refused speeds above 1× during a fight. D64 keeps the drop to 1× when combat starts but lets the player raise the speed again during the fight.

- **Companion autonomy.** D65's five presets overlap the S4 stances in §3.8, so presets replace them. The 12-tile Aggressive reach is wider than the 8-tile chase leash; the other presets stay within it. Settlement work applies only to party members in existing settlements, so colonies stay out of scope (D11, D26).

Rechecked against D1–D65 after adding decision 65. No remaining conflict was found.

- **Ambush check difficulty.** §3.3 allows only difficulties 0, 5 and 10. D66 makes the 4-tile check an exception at 2. A character with base Perception and no Observation now fails it; the Scout spread's +2 PERCEPTION passes. Success still only braces that member.
- **Skipping guidance.** D67 confirms that skipping removes prompts only and states that the goal line stays.
- **Creation before M1.** D68 splits B077 so name, appearance and stats ship before M1. The innate trait moves to B142 after M1. The Magical Aptitude (D51) is not part of the first step and is grouped with the trait in B142. The point budget and the order of the start flow are unchanged.

Rechecked against D1–D68 after adding decisions 66–68. No remaining conflict was found.

- **Primitives only.** §0 required Roblox primitives, and several research reports (such as R15, R17, R19, R20 and R23) assume them. D70 replaces that rule for System Lands. Primitives stay as the fallback. The research reports are left as written, and this spec wins over them. The rule against invented asset IDs and the ban on Robux are unchanged.
- **Rig versus core authority.** §5.2 keeps positions in the core and freezes rigs on pause. D69's R15 rig is presentation only: it has no gameplay physics, never becomes `Player.Character`, and its clips stop on pause. Swapping in an uploaded animation cannot change hit timing.
- **Art pass timing.** B112 placed art at M8. D69 and D70 bring the rig, code animation and pipeline forward (B143–B145). Meshes enter the game only after the owner reviews them (B146), and B112 remains the later polish pass.
- **Phone budget.** An R15 rig has more parts than the old block figure. Rigs are pooled, distant rigs animate less often, and per-asset budgets sit inside the §5.4 limits. D68's creation choices and saved look IDs are unchanged.

Rechecked against D1–D70 after adding decisions 69–70. No remaining conflict was found.

- **Codex timing.** R52 and the signed-off scope put the extended Field Guide after S7. D71 moves the codex into the first slice, so §1.5, §3.24, the S7 row and B147–B148 add it. The S7 owner checkpoint (D47) is unchanged and now covers the codex.
- **Codex placement.** R52 and R16 describe five System tabs and a Field Guide in the game menu. D72 adds the sixth tab, Codex, and keeps the game menu's Field Guide entry as a shortcut that opens it, so lessons stay where onboarding taught them.
- **Codex save timing.** D73 chose a small optional block per world, which R52 placed after the slice. Because the codex now ships in the slice, the block ships in the slice too (lead resolution). R45 §4.5 says gradual discovery saves nothing extra; the block stores only facts that existing saves do not keep, and builders check the implementation before adding a field that already exists.
- **Bestiary unlock.** R52 recommended first sight or inspection. D74 requires an Observation check, which uses the §3.3 formula. Its difficulty is a new default of 0.
- **Lore reveal.** D75 matches R52's recommendation: each paragraph follows its own condition, so visiting a site does not reveal story lore early.
- **Sixth tab on a controller.** §3.18 lets bumpers change the innermost tabs, so six tabs need no new binding. D63's hold on D-pad up is unchanged.

Rechecked against D1–D75 after adding decisions 71–75. No remaining conflict was found.
