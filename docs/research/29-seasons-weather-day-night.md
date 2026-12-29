# 29 — Seasons, weather, and day/night gameplay

**Target file:** `docs/research/29-seasons-weather-day-night.md`
**Scope:** System Lands (RBX) only.
**Status:** Research and proposals. Not canon; requires lead review and owner approval.

This report defines a shared calendar, a small set of weather states, and the information other systems read from them. The starting point is a small adventuring party. Lighting and sky art direction remain with [08](08-valewood-art-direction.md), basic survival with [18](18-light-survival-camping-wounds.md), and off-screen simulation with [12](12-npc-party-ai-offscreen-simulation.md).

**Verified facts** carry source links and were read on 2026-12-28. All System Lands changes and tuning values below are **proposals**. Reference games are inspiration only.

## 1. Reference comparison — verified facts

| Game | Observed design | Lesson for System Lands (opinion) |
| --- | --- | --- |
| *Wartales* | Time passes unless the game is paused, and there is a day/night cycle. Travelling consumes time and affects Fatigue. Roads, forests, snow, and other environments affect travel, and different environments show different contextual camping gear. Resting at camp resets Fatigue and consumes food: 1 per companion per day, before modifiers ([GamesCreed review](https://www.gamescreed.com/reviews/wartales-pc-review/), [Wartales Exploration](https://wartales.fandom.com/wiki/Exploration), [Wartales Camping](https://game.wiki/wartales/camping)). | Tie time to the party's travel and resting decisions. Let regional landscapes change travel conditions without adding a separate survival meter. |
| *RimWorld* | A year lasts 60 days, divided into four periods of 15 days. These periods occur everywhere at once, while local seasons differ by hemisphere ([RimWorld Time](https://rimworldwiki.com/wiki/Time)). Growing periods depend on latitude and biome and are shown when selecting a growing zone ([RimWorld Growing](https://rimworldwiki.com/wiki/Growing)). Weather depends on biome and time of year and is displayed at the edge of the screen. Rain extinguishes outdoor fires; fog and rain reduce shooting accuracy ([RimWorld Weather](https://rimworldwiki.com/wiki/Weather)). Cold snaps temporarily lower temperature and threaten colonists with hypothermia ([RimWorld Events Guide](https://rimworldwiki.com/wiki/Events_Guide)). | Use one worldwide date with regional expression. Keep its harsher temperature and crop failure systems out of the first loop. |
| *Valheim* | A full cycle lasts 30 minutes: 21 minutes of day and 9 of night. Sleeping in a bed skips the night until shortly before a new day. Hostile creatures spawn more frequently at night in each biome. Rain affects uncovered players and objects; roofs stop rain. Each biome has its own weather probabilities, and some biomes have distinctive persistent conditions ([Valheim Environment](https://valheim.wiki/w/Environment)). | Give daylight most of the cycle, make shelter visibly useful, and use regional weather. Do not copy damage to structures from ordinary rain. |

The Wartales sources checked describe terrain such as snow and swamp, but do not document a seasonal calendar or a weather forecast comparable to the one proposed here.

## 2. Proposed calendar (Q1)

**A day lasts 1,200 simulation seconds (20 minutes)**, chosen by the owner ([vision §5, decision 25](../vision.md#5-decisions--owner-2026-12-28)), matching the prototype day ([05](05-original-system-lands-audit.md)). It is shorter than Valheim's 30-minute cycle, so a short session can still see more than one part of the day. One game hour lasts **50 seconds at 1×**. At 2× a day takes 10 minutes; at 5× it takes 4 minutes.

Use four seasons of **14 days**, for a **56-day year**, chosen by the owner ([vision §5, decision 25](../vision.md#5-decisions--owner-2026-12-28)). This is shorter than RimWorld's 60-day year. A player who sleeps through nights will see seasons change sooner.

| Season | Days of year | Temperate Valewood character |
| --- | --- | --- |
| **Spring** (starting season) | 1–14 | New leaves, regular rain, normal crop growth |
| **Summer** | 15–28 | More clear weather, occasional storms, normal crop growth |
| **Autumn** | 29–42 | Colored leaves and more rain and fog, normal crop growth |
| **Winter** | 43–56 | Snow possible; outdoor crops grow more slowly but do not die solely because of the season |

At uninterrupted 1×, one season takes **280 minutes** (4 hours 40 minutes) and a year takes **1,120 minutes** (18 hours 40 minutes). At 5×, a season takes 56 minutes. The shared 56-day calendar and all four seasons exist from the start (decision 25). When the calendar passes spring, show simple seasonal changes. Elaborate festivals, crop effects, snow, storms, and most extra seasonal audio come later.

| Phase | Game time | Real time at 1× |
| --- | --- | --- |
| Dawn | 05:00–06:00 | 50 seconds |
| Day | 06:00–19:00 | 10 minutes 50 seconds |
| Dusk | 19:00–20:00 | 50 seconds |
| Night | 20:00–05:00 | 7 minutes 30 seconds |

Start a new game at **07:00** on Spring 1, giving the opening a clear daylight period. Keep these phase boundaries the same in every season at first.

**All regions share one date and clock**, displayed as "Spring 3, Year 1 — Dusk". Each region maps that date to its own climate profile: temperate, cold, marsh, or dry. A cold region can snow while Valewood has rain. NPCs still read the same time for work, travel, meals, and sleep, supporting the simulated life of every NPC ([vision §5](../vision.md#5-decisions--owner-2026-12-28)). A global clock also keeps caravans, factions, and split parties consistent.

## 3. Weather selection, transitions, and forecasts (Q2)

Six states: **Clear**, **Cloudy**, **Rain**, **Fog**, **Storm**, and **Snow**. Valewood's first version uses the first four.

- **Regions are independent.** Each region has one weather state at a time, so it can rain in one region and remain clear in another. One state per region avoids simulating weather for every Local Cell. Ruins and interiors may override their own presentation without changing regional weather.
- **Selection:** divide each day into four periods of 6 game hours (5 real minutes at 1×), beginning at 00:00, 06:00, 12:00, and 18:00. Choose each period from a weighted table for the region's climate and season.

Proposed temperate weights, as percentages:

| Season | Clear | Cloudy | Rain | Fog | Storm | Snow |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Spring | 35 | 20 | 25 | 15 | 5 | 0 |
| Summer | 45 | 20 | 15 | 5 | 15 | 0 |
| Autumn | 25 | 25 | 25 | 15 | 10 | 0 |
| Winter | 30 | 25 | 5 | 10 | 0 | 30 |

- **First-version adjustment:** in the first version, add the unused Storm and Snow weights in each row to Cloudy.
- **Restrictions:** keep fog only in the periods starting at 00:00 and 06:00; otherwise use Cloudy. Never allow two consecutive Storm periods; replace the second with Rain. Keep the opening tutorial clear until the player reaches the eastern road toward Asterisk, then start the normal cycle at the next period.
- **Transitions:** blend visuals over **20 simulation seconds**, scaled with game speed. Apply the new gameplay state at the period boundary, except during combat: an ongoing fight keeps the modifiers present when it began and adopts the current state afterward. Crossing a regional border blends the visuals over the same duration.
- **Determinism and saves:** derive a separate deterministic weather RNG stream for each region from the world seed and the region's stable string ID, using only saved seeded RNG ([02 §1.1](02-portability-architecture.md#11-inherited-system-lands-invariants)). Keep the current and next two periods selected for each active region. Save those periods and the weather-table version alongside simulation time. Generate distant regions' weather only when needed. Opening a forecast never rerolls it. When content versions change, retain already selected periods and apply new tables only afterward.
- **Forecast:** everyone sees the current weather and the next period, with a phrase such as "Rain expected at 12:00". The Great System gives a dependable forecast for the current region. Later, an innkeeper or guild board can provide the next two periods for a known region. Residents who mention weather must match the saved forecast.
- **Events:** the living-world system in [23](23-living-world-storyteller-events.md) may request unusual weather later. Record that override as a saved delta and announce it before the overridden period is shown in a forecast. Do not silently change a forecast the player has already been shown.

## 4. Weather and time effects (Q3) — proposal

The simulation publishes a read-only environmental state: day, season, phase, region, weather, and whether a character is sheltered. Other systems use their own rules to respond.

| Condition | Visibility and combat | Travel | Gathering and crops | Creatures and NPCs | Crime witnesses | Stage |
| --- | --- | --- | --- | --- | --- | --- |
| **Day / Clear** | Normal | Normal | Normal | Most residents work; diurnal prey active | Normal recognition | First |
| **Dawn / Dusk** | Mostly normal; warn that night is approaching at dusk | Normal | Normal | Residents head to work or home | Normal | First |
| **Night** | Shorten creature detection moderately; keep attack warnings fully visible | No speed penalty; lights mark roads and settlements | Optional night-gathering plants later | Some predators become active; most residents return home | Shorten recognition distance under [13](13-banditry-crime-notoriety.md), except near lit areas | First |
| **Cloudy** | Normal | Normal | Normal | Normal | Normal | First |
| **Rain** | Same detection as clear at first; later slightly shorten long-range detection | Later: off-road travel **10% slower**; roads unchanged | Later: rain slightly improves crop growth | Some prey and residents seek nearby cover | Later: rain slightly reduces hearing range | First visual and NPC response; other effects later |
| **Fog** | Shorten detection; combat silhouettes and warnings remain clear | No additional movement penalty; show nearby road markers | Normal | Prey are harder to spot | Shorten recognition distance | First |
| **Storm** | As rain; lightning is visual only | Later: off-road travel **20% slower**; roads **5% slower** | No additional crop effect | Most animals and residents seek shelter | Later: reduce hearing range | Later |
| **Snow** | Slightly reduced distant visibility | Later: off-road travel **10% slower**; roads unchanged | Winter crop growth later | Some animals change forage areas; residents spend more time indoors | Normal by day; snow can show tracks later | Later |
| **Season change** | None by itself | Only through weather | Changes optional wild plants; modifies later crop growth | Seasonal routines and optional festivals | None | Simple visual changes first; other effects later |

When several conditions reduce the same detection distance, apply only the strongest reduction. Proposed reduction for night or fog: **25%**. A witness near a lamp or fire uses normal recognition distance. Notoriety still grows **when, and only if, word of the crime spreads**. Travel penalties combine with the transport rules in [26](26-mounts-caravans-travel-logistics.md).

**Include first:** day/night schedules, readable night and fog detection, and NPCs seeking nearby cover in rain. These make the world feel alive without adding chores.

**Deferred or excluded:** do not add wetness, hypothermia, or temperature meters, and do not require seasonal clothing. Thirst remains out of scope. Exclude weather damage to buildings, random lightning damage, and crops dying because the player missed a season. Bad weather and seasonal terrain act as soft gates that increase danger or slow travel, never as hard locks on a region ([vision §5](../vision.md#5-decisions--owner-2026-12-28)). Weather never permanently closes a route. No essential quest item is available only during one weather state or season.

Food, camping, and Fatigue remain as described in [18](18-light-survival-camping-wounds.md). A sheltered camp can later give a small comfort message in rain without changing required supplies. Environment changes add no progression tracks and leave [01](01-unified-path-system.md) unchanged: Rare Elite Class Paths retain 5 Tiers, standard Elite Paths retain 3, and the dedicated Profession Path slot keeps its existing unlock rule.

## 5. Sleeping, waiting, pausing, and private servers (Q4) — proposal

- **Sleep:** use the existing camp choices, **Short rest** and **Sleep until morning** ([18](18-light-survival-camping-wounds.md)). Sleep ends at the next **06:00**. Also allow sleeping at an inn or another permitted bed.
- **Wait:** offer **Wait until next weather period**, **Wait until dusk**, or **Wait until morning**, only outside combat and away from known nearby threats. Waiting gives no sleep recovery.
- **Fast speeds:** offer Pause, 1×, and 2× initially, then 5×, following the prototype options in [05](05-original-system-lands-audit.md). Speeds above 5× remain locked until Village tier.
- Process elapsed time through the same simulation, including hunger, healing, crafting reservations, travel, NPC schedules, and weather. Update distant areas through the scheduled events in [12](12-npc-party-ai-offscreen-simulation.md). Hostile approach or combat returns time to 1×. Pausing during sleep or waiting freezes it.
- **Pause:** pressing pause freezes the clock, weather, and transitions in any view. Switching to top-down view does not pause by itself ([vision §5](../vision.md#5-decisions--owner-2026-12-28); [10](10-topdown-pause-planning-ux.md)).
- **Offline:** save simulation time and weather when leaving. Resume at the same state with no offline progress ([21](21-world-persistence-datastores.md); [vision §5](../vision.md#5-decisions--owner-2026-12-28)). Each of the player's three world save slots keeps its own calendar and weather.
- **Private server with several humans:** use one server-owned clock. Recommend that the host controls pause and game speed, while sleeping, waiting, or time-skipping carriage travel begins only after every connected human player confirms, consistent with the carriage proposal in [26](26-mounts-caravans-travel-logistics.md). If a player disconnects during confirmation, cancel the request and ask again. This multi-player rule needs owner approval.

## 6. Roblox presentation (Q5)

**Verified features**

- **Lighting:** `Lighting.ClockTime` represents time from 0 through 24 and stays linked to `TimeOfDay`. `Ambient` and `OutdoorAmbient` control ambient color ([Global lighting](https://create.roblox.com/docs/environment/lighting)).
- **Atmosphere and clouds:** an `Atmosphere` under `Lighting` controls density, haze, and color; `StartDistance` sets where atmospheric fog begins ([Atmospheric effects](https://create.roblox.com/docs/environment/atmosphere)). `Clouds` render when parented to `Terrain`, and `Workspace.GlobalWind` affects terrain grass and dynamic clouds ([Dynamic clouds](https://create.roblox.com/docs/environment/clouds), [Global wind](https://create.roblox.com/docs/environment/global-wind)).
- **Particles:** `ParticleEmitter.Rate` sets emissions per second. Roblox documents a maximum of 400 particles per second for a single emitter, or 100 on mobile, and warns that large particles cost more because of fill rate ([Particle emitters](https://create.roblox.com/docs/effects/particle-emitters)). The pause design already documents freezing particles with `TimeScale` ([10](10-topdown-pause-planning-ux.md)).
- **Performance:** Roblox automatically scales rendering quality by device. Shadow casting is expensive; Roblox disables shadows below quality level 4 and recommends disabling unneeded shadows ([Design for performance](https://create.roblox.com/docs/performance-optimization/design), [Improve performance](https://create.roblox.com/docs/performance-optimization/improve)).
- **Highlights and local effects:** `Highlight` adds an outline and overlay to objects ([Highlighting objects](https://create.roblox.com/docs/effects/highlighting)). Post-processing attached to the camera affects only that player ([Post-processing effects](https://create.roblox.com/docs/environment/post-processing-effects)).

**Proposed implementation notes**

- The server owns simulation time and weather. Each client derives lighting, atmosphere, clouds, and nearby precipitation from that state for its current location, allowing players in different regions to see appropriate weather. Use built-in particle defaults or simple primitive shapes; no paid effects or new asset IDs are needed.
- Keep night blue and bright enough to distinguish paths, characters, and interactable objects. Use a few glowing primitive lanterns at roads and settlements, following [08](08-valewood-art-direction.md).
- **First-person and third-person:** keep nearby ground clear of fog and place rain or snow around the camera. Suppress precipitation particles inside sheltered areas.
- **Top-down:** keep the entire visible planning area readable. Use lighter fog than in ground-level views so fog does not conceal planned routes, known enemies, or attack warnings. Visual changes never reveal hidden enemies. Preview cells still show terrain only.
- Use distinct shapes and outlines for attack warnings in all views, with selective highlights only for nearby important targets. Do not rely on shadows to distinguish characters.
- **Low-quality option:** offer **Weather effects: Auto / Low**. Auto reads `UserGameSettings.SavedQualityLevel`, the graphics quality level set by the client ([UserGameSettings](https://create.roblox.com/docs/reference/engine/classes/UserGameSettings)). Low reduces particle rate and particle size, disables decorative post-processing, and turns off shadows on lantern lights. Keep the same gameplay state at every quality level.
- Offer a **Reduce flashes** setting, enabled by default, that replaces lightning flashes with a slight sky change. Reduce decorative motion when `GuiService.ReducedMotionEnabled` is enabled ([GuiService](https://create.roblox.com/docs/reference/engine/classes/GuiService)); this property is documented as hidden, so retain the game's own setting as well. Test all three views on lower-end phones and Xbox before fixing final budgets.

## 7. Phone and Xbox indicators (Q6) — proposal

- Show one compact Great System indicator near the edge of the HUD: a sun or moon icon, the phase name, and a weather icon plus a short label, such as **Dusk · Rain**. Include text so the meaning does not depend on color.
- At the start of dusk, show a single brief notice: **Night soon**. Show another only when a forecast indicates a storm. Pair notices with an optional sound.
- **Phone:** tap the indicator to open a small panel with the date, season, current effects, and forecast. Tap outside it to close. Viewing the forecast does not pause the game; the normal pause button remains available.
- **Xbox:** place the same panel in the existing Great System menu. Let the D-pad move between entries, **A** open details, and **B** close. Avoid adding a new dedicated controller button.
- Later, mark the current weather beside each known region on the map. Do not reveal information about undiscovered areas.

## 8. Staged cut list — proposal

| Stage | Include |
| --- | --- |
| **1. First Valewood loop** | Shared 20-minute day and saved 56-day calendar with four 14-day seasons; simple seasonal visual changes once spring ends; four daily phases; Clear, Cloudy, Rain, and light Fog; next-period forecast; NPC day/night responses; night and fog recognition changes; sleeping and pausing; compact phone and Xbox indicator |
| **2. First expansion** | Additional waiting choices; independent weather in more regions; modest rain effects on off-road travel; sheltered-camp presentation |
| **3. Seasonal detail and colonies** | Richer seasonal visuals, optional plants, elaborate festivals, and crop growth; snow and storms |
| **4. Later or leave out** | Unusual weather events through the living-world system; detailed temperature survival remains out of scope |

If the first version must be smaller, keep day and night with clear weather, then add rain, fog, and simple seasonal changes. Keep the shared four-season calendar regardless.

**Owner decisions needed:** approve exact forecasts and the private-server time-control rule. The 20-minute day and 56-day year are settled ([vision §5, decision 25](../vision.md#5-decisions--owner-2026-12-28)).
