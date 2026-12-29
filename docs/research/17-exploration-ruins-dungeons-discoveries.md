# 17 — Exploration: ruins, dungeons, landmarks, fog of war, and hidden discoveries

**Target file:** `docs/research/17-exploration-ruins-dungeons-discoveries.md`
**Scope:** System Lands (RBX) only.
**Status:** Research and proposals. Not canon; requires lead review and owner approval.

This report defines the player's discovery experience. Region structure, streaming, and the technical storage of maps and fog remain in [11 — Region and world streaming](11-region-world-streaming.md). Art readability remains in [08 — Valewood art direction](08-valewood-art-direction.md). Quest delivery is separate; this report uses discoveries only as examples.

**Verified facts** carry source links and were read on 2026-12-28. Everything proposed for System Lands is a **proposal**, including all spacing and timing values. Reference games are inspiration only.

## 1. Reference comparison — verified facts

| Game | Discovery and maps | Places and clues | Rewards and persistence |
| --- | --- | --- | --- |
| *RuneScape: Dragonwilds* | Vaults appear on the map only after they are discovered. | Dragonkin vaults contain traps, levers, hidden pathways, and guardians. Lore scraps scattered across the continent tell parts of its history. | Vaults hold recipe blueprints and other rewards. Ordinary world chests respawn after five in-game days. Buried treasure is found under disturbed ground and needs a spade. |
| *Valheim* | Terrain is revealed around the player. The map shows less distance than the player can sometimes see directly. Players can place named markers and share maps through a cartography table. | Entering a biome announces its name. Biomes differ in appearance, creatures, and resources. Burial chambers have recognizable entrances; certain runic signs reveal distant locations. | Burial chamber contents include materials needed for later crafting. Enemies slain in burial chambers do not respawn. Resting near a fire helps recovery. |
| *The Legend of Zelda: Breath of the Wild* | Climbing and activating towers gives a detailed map of the surrounding area. | Developers used hills and mountains to give a choice between climbing and going around, and to hide and gradually reveal sights. Shrines can often be spotted from a distance. | Small hidden collectibles reward noticing details. Shrines are short optional puzzle challenges with a reward at the end. |

Sources: [Dragonwilds: Dragonkin Vault](https://dragonwilds.runescape.wiki/w/Dragonkin_Vault), [Dragonwilds: Lore Scraps](https://dragonwilds.runescape.wiki/w/Lore_scraps), [Dragonwilds: Chest](https://dragonwilds.runescape.wiki/w/Chest), [Valheim: Map](https://valheim.weirdgloop.org/w/Map), [Valheim: Biomes](https://valheim.weirdgloop.org/w/Biomes), [Valheim: Burial Chambers](https://valheim.weirdgloop.org/w/Burial_Chambers), [Valheim: Resting](https://valheim.weirdgloop.org/w/Resting), [Zelda Wiki: Sheikah Tower](https://zeldawiki.wiki/wiki/Sheikah_Tower), [Kotaku on Breath of the Wild's design](https://kotaku.com/breath-of-the-wilds-biggest-design-secret-lots-of-tria-1819113140), [Eurogamer on Breath of the Wild shrines](https://www.eurogamer.net/zelda-breath-of-the-wild-shrines-locations-maps-shrine-orbs-heart-containers-pieces-4857), [Zelda Wiki: Korok Seed](https://zeldawiki.wiki/wiki/Korok_Seed).

**Opinion:** Valheim's wiki describes its burial chambers as sometimes confusing. System Lands should give interiors clearer landmarks and allow easy retreat.

## 2. Catalog of discovery types (Q1, Q6) — proposal

Place content by **travel time**, because tile size and movement speed are not yet fixed ([11 §7](11-region-world-streaming.md#7-tile-size-options-and-travel-time)). Proposed targets: something noticeable every **30–60 seconds** of walking, a minor point of interest every **2–3 minutes**, and a major site every **8–12 minutes**. Leave some quiet stretches between them.

| Type | Player experience | Solo and party | Availability |
| --- | --- | --- | --- |
| **Waymark** | A broken stone post, old bridge, or tall tree used to orient and recognize a place | Works alone; companions may comment | First loop |
| **Lookout** | A hill or watch platform that reveals surrounding terrain | Works alone | First loop |
| **Hidden cache** | A small find behind a clue: a hollow stump, loose stones, or disturbed soil | Works alone; any member can find it | First loop |
| **Roadside story** | An abandoned camp or fallen cart with a short physical note and a few items | Works alone | First loop |
| **Concord ruin** | A small surface ruin of the Lost Concord with one simple mechanism | One character can solve every mechanism; a party may use alternatives | First loop |
| **Short Concord vault** | An interior of 4–6 rooms, about 10–15 minutes, with exploration, one puzzle, and an optional fight | Solo route always exists | First loop: one vault |
| **Larger dungeon** | Several levels or connected wings | More choices for splitting a party | Deferred |
| **Occupied stronghold** | A site whose controlling faction changes | Negotiation, stealth, or combat | Deferred |
| **Threshold Trial site** | A site connected to Threshold Trials | Follow existing progression canon | Deferred; do not add new gating rules |

Never require two characters to stand on separate switches at once. If a party can open a side passage together, give a solo player another slower or less direct way to reach the same room.

**Anomalies:** follow the definitions in [32 §5](32-lore-bible-history-timeline.md), within the limits of [outline §2](../outline.md#2-the-continent). Corruption is a lasting alteration, a glitch is a short interruption or repetition, and an anomaly is an area where such effects concentrate. Anomalies can be temporary, persistent, or expanding. An anomaly may sit at or near a ruin or vault; it does not change the vault layout in §3.

## 3. Ruins and dungeon construction (Q2) — proposal

- **Hand-build** the opening sites, major landmarks, the entrance and final room of each important dungeon, and anything tied to the main story.
- **Use seeded layouts** for side rooms and repeated minor ruins. Combine a small library of hand-made room pieces, built from Roblox primitives, using the world seed and a stable site ID. Save changes as deltas rather than saving every regenerated piece.
- Check every generated layout for connectivity, a return route to the exit, and access without companions. Respect per-cell walkable connectivity rules in [02 §1.1](02-portability-architecture.md#11-inherited-system-lands-invariants).
- Keep the first interiors **in the same place and world**, beneath or inside the visible ruin, consistent with the one-place recommendation in 11. Entering should not require a separate loading screen. Use a short passage that gives the interior time to appear, but do not move characters away from their actual positions.
- If an interior is placed in a separate area of the same place, treat entry and exit as a recorded transition and carry every party member's position and inventory through it. Prefer physically connected interiors first.
- Give each vault at least one exit that opens from inside after progress, so the player can retreat.

| View | Considerations |
| --- | --- |
| First-person | Use door frames, floor patterns, and light to guide movement. Keep corridors wide enough for companions to pass. |
| Third-person | Avoid sudden camera collision with low ceilings; use the existing camera handling for blocked views in 06. |
| Top-down | Fade or remove the roof and near walls of the current room only for the viewing client. Show only rooms the party has seen. Keep one floor visible at a time. |

In all three views, combat starts from current world positions.

## 4. Discovery and fog-of-war states (Q3) — proposal

These are player-facing descriptions that extend the stored discovery states in 11 §6.

| State | How it is reached | What the player sees in the world | What the map shows |
| --- | --- | --- | --- |
| **Undiscovered** | Default | Nothing beyond normal sight; a distant physical landmark may still be visible from explored ground | Blank fog; camera panning cannot reveal it |
| **Rumored** | Hear a rumor, read a note, or obtain a map | No change to terrain visibility | An approximate marked area with a short description and source; no exact hidden contents |
| **Seen from afar** | Lookout, or clear line of sight to a tall landmark | The landmark's silhouette and nearby terrain only | Terrain outline or landmark icon; residents, enemies, and loot remain unknown |
| **Visited / explored** | A party member enters the cell | Current visible surroundings | Terrain, paths, and discovered points of interest |
| **Remembered** | Leave an explored cell | Not currently visible | The last known layout, with enemies and changing contents shown as last seen or omitted |
| **Cleared or changed** | Resolve a site | Visible changes, such as an opened door | A changed site icon once the party knows about it |

Preview cells show **terrain only**. Seeing a landmark from afar does not start simulating its distant NPCs for the player's benefit and does not reveal hidden caches.

**Sharing:**
- Members travelling together share discoveries immediately as one party map.
- For the first loop, use one shared party map for all companions under the player's control. Delayed sharing between split groups can be considered later.
- **Purchased or found maps** are physical items. Reading one adds rumored areas or a terrain outline; it does not mark every secret. The map remains an item unless it is consumed by a declared rule. Prefer keeping it usable.
- **Lookouts** reveal terrain in nearby cells within line of sight, as seen from afar. They do not reveal interiors or hidden caches.
- Solo players receive the same information by observing for themselves.

## 5. Clues, Tracking, and Observation (Q4) — proposal

Every hidden find has at least **one clue that any player can notice**, and proficiency makes clues easier to notice or interpret.

| Clue | Anyone sees | With higher Tracking or Observation |
| --- | --- | --- |
| Footprints, broken branches, dragged marks | Visible when close | **Tracking** extends the range and shows the direction of travel |
| Unusual stonework, mismatched wall, glint, or airflow | Visible shape or sound nearby | **Observation** highlights the detail from farther away or explains what it means |
| Repeated sound or birds leaving a tree | Audible cue with a visual equivalent | Either proficiency can indicate the general direction |
| Note or inscription | Readable text and a partial hint | Observation connects it to a nearby location |

- Award proficiency practice only for successful meaningful actions, such as identifying a new trace or finding a hidden place, under [01](01-unified-path-system.md). Scanning the same spot repeatedly gives nothing.
- In a party, check each nearby member separately; the member who notices something can say one short line. Limit these comments so they do not become constant.
- Do not put hidden finds on the map before discovery. After discovery, mark larger sites automatically; small caches can remain unmarked once collected.
- Hidden rewards should be modest and varied: supplies, a lore fragment, a shortcut, or an optional tool. Do not hide anything required to finish the main opening behind a secret without providing another route.
- Avoid false clues that use the same shapes as real clues. Follow 08's rule that interaction affordances remain readable.

## 6. After clearing a place (Q5) — proposal

- **Persist:** opened doors, solved mechanisms, removed traps, defeated named occupants, remaining loot, and items dropped by the player. Store these as deltas against the seed.
- **Loot:** generated once, when the site is first created or first entered, and recorded thereafter. Taking an item moves it from the container to a specific character's inventory. Leaving it keeps it in the container.
- **Partial visits:** if the player leaves items because of carry limits, those items remain. A small map detail can say "items left here."
- **Repopulation:** hand-built story sites and unique rewards do not reset. For minor sites, new occupants may arrive later only through a world event, such as a travelling group moving in during simulation time. Do not repopulate while the player is present or nearby.
- **New occupants** bring their own supplies. They do not refill previously emptied unique containers.
- **Faction occupation (deferred):** a faction can settle a cleared ruin by sending actual members and materials. The site icon changes only when the player sees or hears of the change.
- **Return visits:** offer a shortcut, a changed conversation, or a new clue, rather than identical repeated loot.
- If seasonal or natural regrowth is added later, it needs its own explicit rules and must not duplicate items.

## 7. Example: the Bellroot Cistern — proposal

An original short Lost Concord vault in Valewood, off the eastern tracks between the ruined village and **Asterisk**.

1. **Approach:** from a ridge, the player sees three curved stone ribs above the trees. A narrow trail of pale gravel leads down to them. The ridge lookout reveals the surrounding forest outline.
2. **Entrance:** a sunken arch with roots across it. The main door is stuck; a side gap lets any character crawl or walk through. A party member with Observation may notice old water marks pointing toward the side gap sooner.
3. **Settling hall:** a wide room with a dry channel across the floor. Light enters through a broken ceiling. Two exits: east to the filter room and west to a collapsed store.
4. **Filter room:** one lever diverts a small flow. The lever, channel, and far gate are visible together in top-down view. In first-person and third-person views, flowing water and sound show where the water goes. A solved lever stays solved.
5. **Collapsed store:** optional fight or avoidance. A few hostile creatures guard a crate containing bandages or simple crafting materials. The player can wait, go around through the channel, or fight.
6. **Hidden alcove:** a hollow-sounding wall panel and a line of carved circles. Any player who examines the wall can open it; Observation points it out from across the room. Inside is a physical lore tablet.
7. **Lower basin:** a small Concord device records that the cistern once supplied nearby farms. Reading it gives the player a rumored location for another ruin. It is not a Threshold Trial.
8. **Exit:** opening the inner gate creates a direct return to the entrance. The player can retreat to the entrance at any earlier point as well.

On return, the water remains diverted, the devices remain read, and any uncollected items remain. All structures can be built from simple Roblox blocks, cylinders, and wedges. Discoveries require no Robux.

## 8. Phone and Xbox discovery controls — proposal

**Phone**
- Use a small optional compass or landmark direction indicator rather than a permanent large minimap; the full map opens from the System menu.
- On the map, pinch to zoom and drag to pan within known areas. Tapping a known marker shows its description. Long-press a known area to add a personal marker.
- Pair sound cues with a visual cue and optional haptics. Keep clue text short.

**Xbox**
- Open the map from the System menu. Left stick or D-pad moves across the map, triggers zoom, A inspects a marker, and B closes.
- Cycle between known markers with bumpers only if this does not conflict with existing controls inside that menu.
- Show an interaction prompt when the reticle or character faces a clue. Do not snap the camera toward every clue.
- Keep map labels readable on a television and distinguish states by patterns as well as color.

## 9. First-loop cut list — proposal

A compact first Valewood could contain **3 waymarks, 2 lookouts, 4 hidden caches, 2 roadside stories, 2 surface Concord ruins, and 1 short vault**. Reuse room pieces, clues, and materials across these sites.

| First loop | Deferred |
| --- | --- |
| The content set above | Larger multi-level dungeons |
| Shared party discovery map | Delayed sharing between split groups |
| Rumored, seen-from-afar, and explored states | Purchased map trade across many regions |
| Basic Tracking and Observation clues | Faction occupation and repopulation events |
| Persistent cleared sites | Repeatable dungeon resets, if ever approved |
| Phone and Xbox map reading | Additional regions with new discovery types |

## Sources

- [RuneScape: Dragonwilds Wiki: Dragonkin Vault](https://dragonwilds.runescape.wiki/w/Dragonkin_Vault)
- [RuneScape: Dragonwilds Wiki: Lore Scraps](https://dragonwilds.runescape.wiki/w/Lore_scraps)
- [RuneScape: Dragonwilds Wiki: Chest](https://dragonwilds.runescape.wiki/w/Chest)
- [Valheim Wiki: Map](https://valheim.weirdgloop.org/w/Map)
- [Valheim Wiki: Biomes](https://valheim.weirdgloop.org/w/Biomes)
- [Valheim Wiki: Burial Chambers](https://valheim.weirdgloop.org/w/Burial_Chambers)
- [Valheim Wiki: Resting](https://valheim.weirdgloop.org/w/Resting)
- [Zelda Wiki: Sheikah Tower](https://zeldawiki.wiki/wiki/Sheikah_Tower)
- [Kotaku: Breath of the Wild's Biggest Design Secret](https://kotaku.com/breath-of-the-wilds-biggest-design-secret-lots-of-tria-1819113140)
- [Eurogamer: Breath of the Wild shrine locations](https://www.eurogamer.net/zelda-breath-of-the-wild-shrines-locations-maps-shrine-orbs-heart-containers-pieces-4857)
- [Zelda Wiki: Korok Seed](https://zeldawiki.wiki/wiki/Korok_Seed)
