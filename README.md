# System Lands (RBX)

**System Lands (RBX)** is a freedom-first, region-based, open-world 3D LitRPG fantasy game. It is solo / private-server only at first, with an isometric-style overhead party-command view that zooms into 3D first- or third-person direct control, built on Roblox for mobile and Xbox first, with PC later.

Paths are the encompassing progression layer, with Class Paths and Profession Paths as categories alongside General, Solo, and Party Paths. The System data and rules are designed to be engine-agnostic so the game can be ported to another engine later.

## Status: building (M3 world and opening)

**The v1 Path System canon was signed off by the owner on 2026-12-28** ([01 — Unified Path System](docs/research/01-unified-path-system.md)). Values marked as tunable defaults remain open for balancing. This repository holds the design and research, plus the game code built from the signed-off first-loop spec. **Built so far: S0–S5 (B001–B044, B117–B119, B136), a hardening pass on saves, remotes, input, error isolation and performance, M3 stealth (B120–B124, B126, B132–B135), the M3 world, quests, people and recruitment (B070–B073, B075, B076), companion behavior presets with settlement work setup (B138–B140), the stealth rescue with road ambush checks (B125, B137), and opening guidance (B074).** New worlds start the authored opening. Paths and proficiencies stay sample data until M1 is connected. See [TESTING.md](TESTING.md). Anything marked as a proposal needs owner sign-off before it becomes canon.

## Game vision

| Document | Contents |
| --- | --- |
| [docs/outline.md](docs/outline.md) | Game design outline (v1): premise and Lost Concord lore, the frontier continent and its regions, the player and the System, the living world, play styles, and build order, with links to the vision and research docs. |
| [docs/vision.md](docs/vision.md) | Owner's long-term vision (2026-12-28): world and references, camera views and top-down paused planning, adventuring, banditry, non-combat businesses, and colonies growing into kingdoms; solo / private-server decision, small-party adventuring as the first loop, the later owner decisions including universal tags and plain element names, and known risks. |
| [docs/design/first-loop-spec.md](docs/design/first-loop-spec.md) | Build-ready spec for the first playable loop: systems with numbers, tagged content IDs, architecture, milestones and build backlog (**spec signed off by owner 2026-12-29**). |
| [docs/design/asset-pipeline.md](docs/design/asset-pipeline.md) | Art style, phone budgets, naming, the asset manifest, uploads, moderation and the primitive fallback rule (decisions 69–70). |

## Pre-build research

| Document | Contents |
| --- | --- |
| [docs/research/01-unified-path-system.md](docs/research/01-unified-path-system.md) | Unified Path + Class + Profession System spec (**v1 Canon, owner signed off 2026-12-28**): slots, Dormant Paths, Tier rewards, stats and proficiencies, skill evolutions and merges, balance rules, and 8 starter Valewood Paths. |
| [docs/research/02-portability-architecture.md](docs/research/02-portability-architecture.md) | Engine-agnostic repository and module boundaries, inherited System Lands invariants, folder structure, data/JSON mirror, and porting checklist. |
| [docs/research/03-external-agent-briefs.md](docs/research/03-external-agent-briefs.md) | Three research briefs: camera/UX benchmarks, progression pacing and economy, and Valewood 3D art direction. |
| [docs/research/04-roblox-camera-controls-streaming.md](docs/research/04-roblox-camera-controls-streaming.md) | Roblox technical architecture for 3D overhead-to-3rd/1st-person camera, Android touch and Xbox gamepad controls, 3x3 cell streaming, and 6-character AI party performance. |
| [docs/research/05-original-system-lands-audit.md](docs/research/05-original-system-lands-audit.md) | Summary of the original System Lands audit: canon snapshot, resolved and remaining conflicts, prototype balance baselines, streaming and camera lessons, Valewood art readability, and legacy workbook policy. |
| [docs/research/06-camera-controls-ux.md](docs/research/06-camera-controls-ux.md) | Player-facing camera feel and party-command UX for phone and Xbox: view switching, selection, orders, paused planning, and readability (**proposal**). |
| [docs/research/07-progression-pacing-economy.md](docs/research/07-progression-pacing-economy.md) | LitRPG progression pacing, build diversity, Path swapping, and the relationship between Profession and combat progression (**proposal**). |
| [docs/research/08-valewood-art-direction.md](docs/research/08-valewood-art-direction.md) | Stylized low-poly Valewood art direction on Roblox: silhouettes, proposed palette, scale, performance, and readability checklist (**proposal**). |
| [docs/research/09-party-adventuring-core-loop.md](docs/research/09-party-adventuring-core-loop.md) | Small-party adventuring loop, companion recruitment and management, party sizes, and defeat rules for phone and Xbox (**proposal**). |
| [docs/research/10-topdown-pause-planning-ux.md](docs/research/10-topdown-pause-planning-ux.md) | Paused top-down troop planning on phone and Xbox, route previews, automatic behaviour after resuming, and Roblox pause constraints (**proposal**). |
| [docs/research/11-region-world-streaming.md](docs/research/11-region-world-streaming.md) | Continuous region structure, streaming across region boundaries, discovery and saves, tile-size options, and device test checklist (**proposal**). |
| [docs/research/12-npc-party-ai-offscreen-simulation.md](docs/research/12-npc-party-ai-offscreen-simulation.md) | Tiered NPC and party AI simulation, shared performance budgets, off-screen material accounting, and device benchmarks (**proposal**). |
| [docs/research/13-banditry-crime-notoriety.md](docs/research/13-banditry-crime-notoriety.md) | Banditry and faction-specific crimes, witnesses, spreading rumors and notoriety, raids, and consequences (**proposal**). |
| [docs/research/14-craft-houses-merchant-guilds.md](docs/research/14-craft-houses-merchant-guilds.md) | Craft houses and merchant guilds, worker scheduling and automation, material flow, and trade routes (**proposal**). |
| [docs/research/15-companions-recruitment-relationships.md](docs/research/15-companions-recruitment-relationships.md) | Companion recruitment, personalities and traits, relationships, departure, injuries, and defeat options (**proposal**). |
| [docs/research/16-great-system-ui-titles-quests.md](docs/research/16-great-system-ui-titles-quests.md) | Great System status windows, prioritized notifications, titles and achievements, and authored and template-based quests (**proposal**). |
| [docs/research/17-exploration-ruins-dungeons-discoveries.md](docs/research/17-exploration-ruins-dungeons-discoveries.md) | Exploration of ruins and dungeons, fog of war, hidden discoveries, persistent cleared sites, and map controls (**proposal**). |
| [docs/research/18-light-survival-camping-wounds.md](docs/research/18-light-survival-camping-wounds.md) | Light survival with food and cooking, fatigue, travelling camps, wounds and treatment, and phone and Xbox controls (**proposal**). |
| [docs/research/19-colony-campsite-to-kingdom.md](docs/research/19-colony-campsite-to-kingdom.md) | Settlement growth from campsite to kingdom, residents, governors and vassals, defense, and colony management (**proposal**). |
| [docs/research/20-party-tactical-combat.md](docs/research/20-party-tactical-combat.md) | Real-time party combat with tactical pause, switching between views, companion tactics, and enemy telegraphs (**proposal**). |
| [docs/research/21-world-persistence-datastores.md](docs/research/21-world-persistence-datastores.md) | World saves in Roblox DataStores, ownership and private-server access, size budgets, session locking, backups, and migrations (**proposal**). |
| [docs/research/22-factions-diplomacy-territory.md](docs/research/22-factions-diplomacy-territory.md) | Factions, territory control, reputation, diplomacy, war and peace, and faction map controls (**proposal**). |
| [docs/research/23-living-world-storyteller-events.md](docs/research/23-living-world-storyteller-events.md) | Travelling caravans and other groups, off-screen faction activity, world events, storyteller pacing, and spreading news (**proposal**). |
| [docs/research/24-onboarding-phone-xbox.md](docs/research/24-onboarding-phone-xbox.md) | First-session onboarding on phone and Xbox, just-in-time lessons, tooltip patterns, accessibility, and playtesting (**proposal**). |
| [docs/research/25-law-justice-guards-trials.md](docs/research/25-law-justice-guards-trials.md) | Guard responses, offenses, fines, hearings, jail, pardons, confiscated items, and lawful-play roles (**proposal**). |
| [docs/research/26-mounts-caravans-travel-logistics.md](docs/research/26-mounts-caravans-travel-logistics.md) | Carry limits, mounts, carts and wagons, player convoys, carriage services, and Roblox transport implementation (**proposal**). |
| [docs/research/27-npc-lives-status-recruitment.md](docs/research/27-npc-lives-status-recruitment.md) | NPC status menus, seeded life and Path histories, life events, and recruitment that depends on each NPC's circumstances (**proposal**). |
| [docs/research/28-creatures-ecosystems-taming.md](docs/research/28-creatures-ecosystems-taming.md) | Creature roles and habitats, Valewood wildlife, taming and bonding, and creatures in parties and colonies (**proposal**). |
| [docs/research/29-seasons-weather-day-night.md](docs/research/29-seasons-weather-day-night.md) | Shared calendar and seasons, regional weather and forecasts, day/night effects, and weather presentation on Roblox (**proposal**). |
| [docs/research/30-colony-defense-walls-garrisons-sieges.md](docs/research/30-colony-defense-walls-garrisons-sieges.md) | Colony walls and defenses, garrisons, raid warnings and waves, sieges, and off-screen raids when the player is away (**proposal**). |
| [docs/research/31-frontier-continent-region-atlas.md](docs/research/31-frontier-continent-region-atlas.md) | Nine-region atlas of the frontier continent, with biomes, clans and houses, resources, travel links, and ports (**proposal**). |
| [docs/research/32-lore-bible-history-timeline.md](docs/research/32-lore-bible-history-timeline.md) | Lost Concord history and timeline, the failed Threshold Trial, anomalies, beliefs about the Great System, and Lost Wanderer backstory hooks (**proposal**). |
| [docs/research/33-runes-rituals-magic-system.md](docs/research/33-runes-rituals-magic-system.md) | Magical affinities, Mana, Runes and Rituals, magical Paths, and phone and Xbox controls (**proposal**). |
| [docs/research/34-stats-combat-formulas-balance.md](docs/research/34-stats-combat-formulas-balance.md) | Stat, damage, hit, status effect, and injury formulas, with party scaling and worked combat examples (**proposal**). |
| [docs/research/35-items-crafting-recipe-catalog.md](docs/research/35-items-crafting-recipe-catalog.md) | Regional materials, tools, gear tiers, workstations, first-loop recipes, durability, and inventory (**proposal**). |
| [docs/research/36-economy-and-trade.md](docs/research/36-economy-and-trade.md) | Currency, prices, merchant behavior, regional supply and demand, caravan trade, and anti-exploit rules (**proposal**). |
| [docs/research/37-cultures-clans-houses-naming.md](docs/research/37-cultures-clans-houses-naming.md) | Regional cultures, households, clans and houses, inheritance and succession, marriage, and name generation (**proposal**). |
| [docs/research/38-valewood-first-loop-quest-content-catalog.md](docs/research/38-valewood-first-loop-quest-content-catalog.md) | Valewood opening quests, Gareth's Home Again arc, side quests, events, NPCs, and sites (**proposal**). |
| [docs/research/39-ui-ux-wireframes-spec.md](docs/research/39-ui-ux-wireframes-spec.md) | Phone and Xbox wireframes for status menus, Paths, party orders, inventory, map, and dialogue (**proposal**). |
| [docs/research/40-audio-music-direction.md](docs/research/40-audio-music-direction.md) | Audio and music direction, adaptive music, and an asset list with IDs left blank (**proposal**). |
| [docs/research/41-data-schemas-save-format.md](docs/research/41-data-schemas-save-format.md) | Entity schemas, seed-plus-delta saves, three world slots, storage budget, and lineage records (**proposal**). |
| [docs/research/42-technical-prototypes-performance-budget.md](docs/research/42-technical-prototypes-performance-budget.md) | Technical risk list, prototype plan with pass criteria, device testing, and performance budget (**proposal**). |
| [docs/research/43-accessibility-and-controls.md](docs/research/43-accessibility-and-controls.md) | Control remapping, text and contrast, colorblind cues, motion settings, and assists (**proposal**). |
| [docs/research/44-cross-document-consistency-audit.md](docs/research/44-cross-document-consistency-audit.md) | Cross-document conflict audit, proposed resolutions, owner questions, and terminology glossary (**proposal**). |
| [docs/research/44a-audit-resolutions.md](docs/research/44a-audit-resolutions.md) | Resolution log for the consistency audit, listing applied fixes and the owner decisions that resolved the remaining questions (**proposal**). |
| [docs/research/45-universal-tag-registry.md](docs/research/45-universal-tag-registry.md) | Master tag registry: 22 families and 188 tags, including 19 owner-approved plain-named elements, visibility, matching and recipe rules, saving, governance, and tags for first-loop content (under decisions 43 and 49–55; other details **proposed**). |
| [docs/research/46-tag-systems-in-games.md](docs/research/46-tag-systems-in-games.md) | Survey of tag, keyword, and category systems in games and engines, with lessons for the tag registry (**proposal**). |
| [docs/research/47-tag-mechanics-in-litrpg.md](docs/research/47-tag-mechanics-in-litrpg.md) | Tag-like mechanics in LitRPG and progression fantasy: discovery, skill evolution, lore fit, and what to avoid (**proposal**). |
| [docs/research/48-tag-coverage-and-usage-patterns.md](docs/research/48-tag-coverage-and-usage-patterns.md) | Catalog of taggable entity types and tag usage patterns, with first-loop and later priorities (**proposal**). |
| [docs/research/49-tag-system-technical-design-roblox.md](docs/research/49-tag-system-technical-design-roblox.md) | Technical design for tags on Roblox: data model, queries, validation, save size, and performance (**proposal**). |
| [docs/research/50-elemental-taxonomy.md](docs/research/50-elemental-taxonomy.md) | Nineteen plain-named elements in base, advanced, and rare tiers, interactions, and Magical Aptitude rules (chart and main rules **owner-approved** in decisions 49–52; remaining details **proposed**). |
| [docs/research/51-stealth-ambush-detection.md](docs/research/51-stealth-ambush-detection.md) | Stealth research: shared sight and hearing, notice meter and investigation, ambushes in both directions, and non-lethal takedowns (adopted in principle by decision 56; details **proposed**). |

## Background

The design builds on the earlier *System Lands: New Frontier* design (the Great System, 11 stats, action-based proficiencies, classes and professions, Valewood, cell-based world structure). Decision 62 adds Perception as the 12th core stat.
