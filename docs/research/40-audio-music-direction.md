# 40 — Audio and music direction

**Target file:** `docs/research/40-audio-music-direction.md`
**Scope:** System Lands (RBX) only.
**Status:** **This entire report is a proposal pending owner sign-off.** Every new name, rule, and number below is a tunable proposal. Owner decisions in [vision §5](../vision.md#5-decisions--owner-2026-12-28) and the Path canon in [01](01-unified-path-system.md) take precedence.

**Boundary.** Visual art remains in [08](08-valewood-art-direction.md) and screen layout in doc [39](39-ui-ux-wireframes-spec.md). Regions follow the [atlas](31-frontier-continent-region-atlas.md); weather follows [29](29-seasons-weather-day-night.md). Playback audio does not itself create the noise events that NPCs detect under [13](13-banditry-crime-notoriety.md); those detection events remain part of the simulation.

## 1. Reference comparison — verified facts

Sources read on 2026-12-28.

| Reference | Verified fact | Opinion: use in System Lands |
| --- | --- | --- |
| Roblox Creator Store | The Creator Store provides free-to-use audio, including more than 100,000 professionally produced sound effects and music tracks from audio partners. In Studio, the creator copies an asset's ID with **Copy Asset ID** ([Audio assets](https://create.roblox.com/docs/audio/assets), [Creator Store](https://create.roblox.com/docs/production/creator-store)) | Select free audio only from this library and record IDs after listening |
| Roblox audio privacy | Uploaded audio is initially private. Restricted assets need permission for the game before they load at runtime. Archiving a private audio asset removes access across the platform ([Audio assets](https://create.roblox.com/docs/audio/assets), [Asset privacy](https://create.roblox.com/docs/projects/assets/privacy), [Roblox announcement](https://devforum.roblox.com/t/new-asset-privacy-and-permissions-features-for-audio-and-video/2725248)) | Avoid privately shared uploads and test every selected sound in the game |
| Roblox audio playback | Non-directional audio suits sounds independent of location; spatial audio comes from a position in the world and changes with distance ([Audio objects](https://create.roblox.com/docs/audio/objects)). Grouping sounds allows shared volume control ([Sound](https://create.roblox.com/docs/sound)) | Use non-directional music and menus, spatial effects in the world, and separate volume groups |
| *Valheim* | Its score attaches music to biomes, locations, and bosses. Players can choose ambient or continuous music ([Soundtrack overview](https://mgn.gg/valheim/soundtrack), [Music](https://valheim.fandom.com/wiki/Music)) | Give each region a recognizable sound and let players choose less frequent music |
| *The Legend of Zelda: Breath of the Wild* | Its soundtrack emphasizes piano and ambient sounds and frequently avoids conventional looping music ([Wikipedia](https://en.wikipedia.org/wiki/The_Legend_of_Zelda:_Breath_of_the_Wild), [Game Developer](https://www.gamedeveloper.com/audio/breaking-the-loop-a-look-at-the-cinematic-music-of-breath-of-the-wild)) | Leave quiet periods between exploration tracks |
| *Kenshi* | Its engine combines musical elements into new passages, supporting an indifferent atmosphere across different landscapes ([Soundtrack](https://kenshi.wiki/kenshi-original-soundtrack)) | Vary regional music without making every wilderness encounter dramatic |

## 2. Audio direction (Q1) — proposal

**Mood:** a living frontier that can feel welcoming near homes and uncertain in old places. Environmental sound is the constant layer. Music appears in short passages and becomes more present in settlements, important discoveries, and combat.

**Modern communities:** use warm, mostly acoustic music: wooden flute, plucked strings, bowed strings, hand drums, and soft percussion. Settlements add hammering, carts, voices without intelligible words, and campfires.
**Lost Concord:** use clear, evenly spaced tones resembling stone chimes, glass harmonica, or low sustained strings. Repeat a short original four-note motif at Concord devices when a suitable library sound provides it; do not require custom composition.
**Anomalies and glitches:** repeat or interrupt a nearby ambient sound and add a slightly unstable tone. Avoid harsh, piercing, or suddenly loud effects.
**The Great System:** use a small family of calm, precise tones. Its sound should remain mysterious and should not identify a creator or judge the player's morality.

All music is instrumental or uses indistinct wordless singing, so tracks do not introduce unwanted language or conflict with dialogue.

## 3. Categories and asset list (Q2, Q3) — proposal

Every Roblox asset ID below is intentionally **blank** for the lead to fill after verifying the asset on the Creator Store. No individual Creator Store asset was verified for this report. **First** means the first Valewood loop. **Mount phase** means built after on-foot party combat is solid, following decision 16. **Later** means deferred content. Loops must join smoothly when repeated.

| Stable key | Needed audio and Creator Store search terms | Availability | Roblox asset ID |
| --- | --- | --- | --- |
| `aud.amb.valewood` | Temperate forest wind, rustling leaves, distant birds | First | |
| `aud.amb.valewood_coast` | Gentle waves and coastal wind | First | |
| `aud.amb.ancient` | Quiet deep forest, low wind, sparse distant calls | First | |
| `aud.amb.southmere` | Open plains, estuary water, insects | Later | |
| `aud.amb.hollenreach` | Rolling farmland, hedgerow birds, distant livestock | Later | |
| `aud.amb.weylmere` | Marsh frogs, reeds, slow water | Later | |
| `aud.amb.veskarrow` | Cold highland wind, distant rockfall | Later | |
| `aud.amb.orvane` | Dry wind, blowing sand | Later | |
| `aud.amb.sennavar` | Wide grassland wind, shallow lake water | Later | |
| `aud.amb.kestrow` | Northern forest, icy wind, rocky surf | Later | |
| `aud.amb.merrowen` | Warm coast, seabirds, gentle surf | Later | |
| `aud.amb.spring` | Bright morning birds and flowing streams | First | |
| `aud.amb.summer` | Insects and fuller daytime bird calls | Later; reuse the existing Valewood ambience meanwhile | |
| `aud.amb.autumn` | Dry leaves and occasional distant birds | Later; reuse the existing Valewood ambience meanwhile | |
| `aud.amb.winter` | Muffled wind and very few birds | Later; reuse the existing Valewood ambience meanwhile | |
| `aud.amb.dawn`, `aud.amb.night` | Dawn birdsong; night insects and distant owl-like calls | First | |
| `aud.weather.rain` | Gentle rain loop; stop this layer in Clear and Cloudy weather | First | |
| `aud.weather.storm` | Heavy rain and distant, moderate thunder | Later | |
| `aud.weather.snow` | Soft snowy wind | Later | |
| `aud.amb.stream`, `aud.amb.cistern` | Flowing stream; underground drips and interior water flow | First | |
| `aud.amb.settlement` | Construction hammering, indistinct crowd murmur, carts | First | |
| `aud.amb.camp` | Small campfire crackle | First | |
| `aud.amb.anomaly` | Sustained unstable tone and repeated echo | First | |
| `aud.step.earth`, `aud.step.leaves`, `aud.step.stone`, `aud.step.wood`, `aud.step.water` | Three variations each of soft footsteps on dirt, leaves, stone, wood, and shallow water | First | |
| `aud.step.snow`, `aud.step.mud`, `aud.step.sand` | Footsteps on snow, wet marsh mud, and sand | Later | |
| `aud.act.gather`, `aud.act.craft` | Chopping wood, striking stone, pulling fiber, tying cord | First | |
| `aud.act.item` | Pick up object, hand over item, eat, bandage cloth | First | |
| `aud.act.rest` | Bedroll and settling beside a fire | First | |
| `aud.combat.warn_strike` | Short rising wooden or metallic warning before a melee attack | First | |
| `aud.combat.warn_charge` | Low growl and scraping steps before a charge | First | |
| `aud.combat.melee` | Cloth swing, wooden impact, shield block, dodge | First | |
| `aud.combat.ranged` | Bow release, arrow impact | First | |
| `aud.combat.down` | Soft fall and restrained effort; no graphic injury sounds | First | |
| `aud.magic.cinderwake` | Brief gentle flare of fire | First | |
| `aud.magic.merewake` | Short flowing water and droplets | First | |
| `aud.magic.loamwake` | Soft shifting stone and earth | First | |
| `aud.magic.galevane` | Short focused gust of air | First | |
| `aud.magic.rune`, `aud.magic.ritual` | Clear stone chime when casting a Rune; sustained tones during a Ritual | First | |
| `aud.creature.fernback` | Soft snort and quick rustle when fleeing | First | |
| `aud.creature.burrtail` | Sniffing and short chitter | First | |
| `aud.creature.greyroot` | Repeated bark, circling growl | First | |
| `aud.creature.mossbell` | Heavy stamp and deep resonant call | First, optional site | |
| `aud.creature.lanternwing` | Loud flutter of wings as a warning; quiet chirp when calm | First | |
| `aud.creature.sheep` | Gentle sheep bleat | First | |
| `aud.creature.tame` | Calm contented animal sound when bonding | First | |
| `aud.mount.move`, `aud.mount.combat` | Mounting and dismounting, hoof or animal steps on shared surfaces, mounted swing, mount down | Mount phase | |
| `aud.ui.move`, `aud.ui.confirm`, `aud.ui.back` | Soft wooden tick, warm confirmation, quieter closing tone | First | |
| `aud.ui.unavailable` | Dull muted tone; not a loud error buzzer | First | |
| `aud.ui.pause`, `aud.ui.resume` | Two related soft tones distinguishing pause from resume | First | |
| `aud.ui.order` | Short distinct tone for issuing or planning a party order | First | |
| `aud.system.notice` | Brief neutral tone for important System notices | First | |
| `aud.system.path` | Slightly longer ascending tone for Path progress or a new Path | First | |
| `aud.system.critical` | Two-part urgent tone for a downed companion or immediate danger | First | |
| `aud.system.raid` | Warning horn followed by the critical tone | Later, when colonies exist | |
| `aud.dialog.open`, `aud.dialog.choice` | Quiet page turn and short selection tone; dialogue remains written text without full voice acting | First | |
| `aud.dialog.trade`, `aud.dialog.recruit` | Clay tokens set down; warm tone when a companion joins | First | |
| `aud.music.menu` | Calm main-menu theme using wooden flute and strings | First | |
| `aud.music.explore_valewood` | Two or three sparse forest exploration passages | First | |
| `aud.music.settlement` | Warm settlement music; use a quieter passage at night | First | |
| `aud.music.combat` | Moderate-intensity combat music with drums and strings | First | |
| `aud.music.concord` | Sparse mysterious music for Concord ruins and Bellroot Cistern | First | |
| `aud.music.anomaly` | Gentle unstable ambient texture | First | |
| `aud.music.home` | Short warm passage for the Home Again reunion | First | |
| `aud.music.region` | One exploration set per later region, named by adding the region key | Later | |
| `aud.music.gathering` | Instrumental gathering music for festivals | Later | |

## 4. Adaptive music (Q4) — proposal

Choose one music state in this priority order:
1. **Main menu**, outside a loaded world.
2. **Combat**, starting immediately when combat begins with a crossfade of **1 second**.
3. **Authored story moment**, such as the Home Again reunion.
4. **Anomaly**, reducing the current music and fading in the anomaly texture over **2 seconds**.
5. **Concord ruin or cistern**.
6. **Settlement**.
7. **Exploration**.

- During exploration, play one passage, then leave **45–90 seconds** of ambience without music. Choose the next passage without repeating the previous one when another is available.
- Keep combat music for **5 seconds** after combat ends. If no new fight starts, crossfade over **3 seconds** to the appropriate state.
- For other transitions, crossfade over **3 seconds**. Require **3 seconds** inside a new region before changing regional music, to avoid switching back and forth at borders. The world itself continues during the transition.
- Tactical pause freezes world sound loops and effects. Lower music to half its current volume and filter it slightly; show the existing pause indicator. Resume restores normal sound. Switching to top-down alone does not pause the game and does not change the pause mix.
- At higher game speeds, do not raise the pitch of music or ambience. Reduce the frequency of repeated footsteps and effects.
- Ambience combines one regional or time-of-day bed, one weather layer when needed, and nearby positional sounds. Fog lowers distant bird and music volume slightly while leaving combat warnings unchanged.
- Mounted combat uses the same combat music, adding the dedicated mounted movement and attack sounds listed above.

## 5. Phone and Xbox settings (Q5) — proposal

| Group | Proposed default | Notes |
| --- | --- | --- |
| Master | 100% | Separate mute control |
| Music | 50% | Reduce further by half during conversations and important captions |
| Ambience | 60% | Regional, weather, and environmental loops |
| Effects | 80% | Footsteps, crafting, combat, creatures, magic |
| Interface and System | 70% | Menus, notifications, dialogue cues |

These are tunable design values, not measured device requirements.
- **Captions:** enable by default for important sounds, with options to turn them off or include ordinary ambience. Show at most **2** captions at once, for about **3 seconds**, with a direction word such as **left**, **right**, **behind**, or **ahead**. Examples: **[Greyroot hound barking — left]**, **[Mossbell preparing to charge — ahead]**, **[Companion downed]**. Keep captions away from movement controls and inside the Xbox TV-safe area.
- Every attack warning also remains visible, as in [20](20-party-tactical-combat.md). Offer optional Xbox vibration separately from audio.
- In first- and third-person views, listen from the controlled character. In top-down view, keep the listener near the controlled character or selected party center rather than high above the ground, and widen the audible range moderately so warnings remain clear.
- **Phone budget:** propose at most **16** simultaneous audible sounds, including music crossfades. Reserve **4** for music and essential warnings. Xbox can use **32**. Measure actual performance and adjust.
- Drop distant footsteps and background creature calls first. Never drop a current attack warning in favor of decoration. Aggregate many NPC footsteps into quiet settlement ambience.
- Load audio for the current region and the next nearby area; release sounds no longer needed. A missing or unavailable asset must leave the game playable, with its visual warning still shown.

## 6. Content rules, cut list, and questions (Q6) — proposal

Listen to every selected asset in full before recording its ID. Exclude lyrics or speech with explicit language, alcohol-related sounds or themes, drinking toasts, slurs, graphic injury sounds, and sudden frightening audio. Use gentle water or tea pouring for gatherings. Reject recognizable copied themes from other works. Record the Creator Store link, creator, date checked, and content check beside each filled ID.

| First Valewood loop | Mount phase | Later |
| --- | --- | --- |
| Entries marked **First**, including Valewood day and night, rain, six creature types, on-foot combat, magic, UI, and Concord sites | Mounting, riding, mounted attacks, and mount defeat | Other regions, later weather and seasonal ambience, colony raid warnings, businesses, and festivals |

The shared four-season calendar runs from the start. When simple seasonal changes appear after spring, keep using the first-loop ambience; most extra seasonal audio stays deferred.

### Open questions for the owner
1. Should exploration music default to intermittent passages or play continuously?
2. Should dialogue remain written text with short cues, or should a few story characters receive voice acting?
3. Should sound captions be enabled by default?
4. Are the proposed phone and Xbox audio limits suitable after testing on actual devices?
