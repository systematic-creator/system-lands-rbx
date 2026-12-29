# 09 — Small-party adventuring core loop and party management on phone and Xbox

**Target file:** `docs/research/09-party-adventuring-core-loop.md`
**Scope:** System Lands (RBX) only. Research and design documentation only.
**Status:** Findings and proposals for lead review. Nothing here is canon until the owner signs off.

**How to read this report.** **Verified facts** carry source links. **Opinion / proposal** is our reading. The starting party size and the loop are **proposals**.

**Boundary.** Camera feel, switching between overhead and direct control, and general selection controls are covered by the camera and controls UX research (`docs/research/06-camera-controls-ux.md`). Progression pacing is covered by `docs/research/07-progression-pacing-economy.md`, and art direction by `docs/research/08-valewood-art-direction.md`. This report covers the adventuring loop and day-to-day party management only, and refers to those documents where needed.

**Canon respected.** Combat is real-time with tactical pause; world positions carry into combat with no free repositioning at the start of a fight. Gareth Ashwood is a temporary teammate in the tutorial and permanently joins only after his personal quest. Solo / private-server only at first; the first loop is small-party adventuring ([vision](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/vision.md)). Paths v1 canon: Solo and Party Paths are General Paths tagged by playstyle; Solo and Party Paths share grade curves and reward budgets ([01](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/01-unified-path-system.md)).

---

## 1. One-page proposed first adventuring loop (PROPOSAL)

**Starting party (proposal):** the Lost Wanderer plus **1 companion** at the start (2 characters), growing to **3** during the Valewood opening, within the inherited Leadership caps (prototype baseline: leader only without Leadership; 3 at Leadership 1–2). Owner decision 32 grants the player Leadership 1 once, when Gareth temporarily joins or at the first permanent recruit, whichever comes first; an Outpost appointment remains another source ([vision §5](../vision.md#5-decisions--owner-2026-12-28)). See section 4.

| Step | What the player does | What the party does | What pulls the player onward |
| --- | --- | --- | --- |
| 1. **Prepare** | At camp or settlement: check food, tools, carry space; assign roles (forager, hauler, guard) on one party sheet | Companions auto-eat and rest if idle | Low supplies, a contract or rumour, a discovered location |
| 2. **Travel** | Move the party along roads; in top-down, plan a route while paused or let the party follow | Follow the leader in formation; avoid blocked tiles | New cells and landmarks appear on the map |
| 3. **Explore** | Discover cells, identify resource nodes, find ruins and points of interest | Companions point out nearby nodes by role | Fog of discovery clears; map markers |
| 4. **Gather / encounter** | Gather, clear a fallen tree, or fight; switch to direct control for a key moment or command from top-down | Carry out orders; fight by role | Resources, loot, story beats |
| 5. **Loot and haul** | Decide what to carry; drop or stash the rest | Each companion carries in their own inventory up to capacity | Full packs push the party home |
| 6. **Rest** | Camp or return to shelter; eat; recover Health and Fatigue | Rest, eat, recover | Day cycle and hunger |
| 7. **Return and turn in** | Deliver goods, build, craft, complete a quest step, review Path progress | Unload to storage (physical transfer) | Rewards, new Path Tiers, new leads |
| 8. **Next adventure** | Choose the next destination | — | Unfinished quests, discovered but unexplored markers, supply needs, companion quests |

**Why the player starts another one (proposal):** visible unfinished goals on the map (discovered but not completed locations), supply pressure (food, materials for building), Path progress that is close to the next Tier, and companion or story hooks such as Gareth's personal quest later.

---

## 2. Comparison table: party sizes and management UX

| Game | Party size facts | Recruitment | Supplies and carrying | Rest / recovery | Defeat handling |
| --- | --- | --- | --- | --- | --- |
| **Wartales** | Warband grows over time; wages scale with warband size | Unique companions recruited through quests, regional choices, or special requirements; prisoners can be recruited | Companions, pack animals, equipment contribute to a carrying limit; exceeding it restricts travel | Camp rest resets Fatigue, pays wages, consumes 1 food per companion per day | Not established from sources consulted |
| **Kenshi** | Faction at most 30 (animals count); single squad at most 20 | Hire in bars, unique characters, freeing slaves, healing people, and others | Food eaten by characters; medical supplies | Beds speed healing | Downed characters can be "Dying" and need first aid; unconscious characters may recover on a timer |
| **Romestead** | Co-op for 1 to 8 people (players, not companions) | Not a companion-party game in sources consulted | Food and production buildings | Not established | Not established |
| **RuneScape: Dragonwilds** | Solo or with up to 4 friends (players) | Not a companion-party game | Survival needs | Solo mode can pause | Gravestone on death (Hard mode allows one gravestone) |
| **Pillars of Eternity** | Party-based CRPG | Companions join through the story | Camping supplies consumed when resting outdoors | Rest restores Health and removes injuries; takes 8 hours | Not established here |

**Opinion / proposal:** Wartales and Kenshi are the closest references for leading a growing group with supplies and rest. Romestead and Dragonwilds are mainly co-op survival games where "party" means human players, so they inform settlement and survival loops more than companion management.

---

## 3. Answers to the research questions

### Q1. Repeatable steps of one adventure, and what starts the next

**Verified facts**
- Wartales: travelling consumes time and affects the troop's Fatigue; running also contributes; an exhausted troop moves more slowly; resting in camp restores Fatigue ([Wartales Wiki: Exploration](https://wartales.fandom.com/wiki/Exploration)).
- Wartales: resting resets Fatigue for all companions, pays wages based on warband size, and consumes food (1 per companion per day, modified by bonuses); injuries can be healed at the Gurney ([Wartales Wiki: Camping](https://game.wiki/wartales/camping)).
- Wartales: the world map records discovered and completed locations; undiscovered areas are obscured by fog of war; regional scenario progress is separate from location discovery ([Exploration](https://wartales.fandom.com/wiki/Exploration)).
- Wartales locations provide services, resources, encounters, contracts, and recruitment, for example settlements where the troop can buy supplies, accept contracts, and recruit companions ([Exploration](https://wartales.fandom.com/wiki/Exploration)).
- Pillars of Eternity: resting restores Health and Endurance and removes injuries and fatigue; the party can rest only at safe locations and not during combat; outdoor rest consumes camping supplies ([Pillars Wiki: Rest](https://pillarsofeternity.fandom.com/wiki/Rest)).
- System Lands prototype baselines: hunger satiety 0–100, 100 Food Value per day, 1,200 simulation seconds per day; Health and Fatigue are separate ([05](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md)).

**Opinion / proposal**
- The loop in section 1 follows the common pattern: prepare → travel → explore → gather or fight → haul → rest → return → next goal.
- Pressure to go out again comes from needs (food, building materials) and from curiosity (map markers). Pressure to come back comes from carry limits, hunger, Fatigue, and injuries.
- Keep each outing short enough for a phone session: one clear goal, a return, and a visible reward.

### Q2. Introducing and recruiting companions; solo and party both viable

**Verified facts**
- Wartales: unique recruitable companions, some only through specific quests, regional scenario decisions, or special requirements ([Wartales Wiki: Companions](https://wartales.fandom.com/wiki/Companions)); prisoners can be kept, delivered, or recruited ([Wartales Wiki: Prisoners](https://game.wiki/wartales/prisoners)).
- Kenshi: recruits can be hired in bars, and there are unique characters and other recruitment routes; faction size at most 30 ([Kenshi.zone: Recruitment & Squads](https://kenshi.zone/en/recruitment-squad)).
- System Lands: Gareth joins as a temporary teammate in the tutorial and permanently only after his personal quest; founding a settlement is optional ([05](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md)).
- v1: Solo and Party Paths use the same grade curves and reward budgets ([01 §9](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/01-unified-path-system.md)).
- Dragonwilds is fully playable solo ([HowToVideoGame summary](https://howtovideogame.com/runescape-dragonwilds-solo-offline/)).

**Opinion / proposal**
- Introduce companions through **story moments**, starting with Gareth as the temporary tutorial teammate, so the player learns party commands before owning a party.
- After the tutorial, let the player recruit one permanent companion in Valewood through a small quest, then more later.
- Keep solo viable: solo players get Solo Path progress and face encounters tuned for fewer characters; party players get Party Path progress. Neither should be required.
- Do not use prisoner recruitment in the first loop; it belongs with later banditry content if at all.

### Q3. Starting party size on phone and Xbox

**Verified facts**
- Inherited prototype baseline: Leadership party cap is leader only without Leadership; 3 at levels 1–2, 4 at 3–4, 5 at 5–7, 6 at 8+; these are prototype baselines, not final canon ([05 §3](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md); [vision §6](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/vision.md)).
- The vision lists the initial size of the small party, and how it grows toward larger parties and a guild, as an open question ([vision §8](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/vision.md)).
- Kenshi allows large factions (30) split into squads of up to 20 ([Kenshi.zone](https://kenshi.zone/en/recruitment-squad)).
- The legacy workbook's "4 starting companions" is superseded ([05 §6](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md)).

**Opinion / proposal — recommended starting size: 2 characters (the Lost Wanderer + 1 companion), growing to 3 in the Valewood opening.**
- **Why 2:** on a phone, a party bar with 2–3 portraits stays large enough to tap; each companion adds an inventory, a role, and orders to track. Two characters teach selection, follow, and roles without overload.
- **Why grow to 3:** three characters allow simple roles (front, ranged, support) and Party Path actions such as assists, while staying within the prototype Leadership 1–2 cap of 3.
- **Later growth:** 4–6 through Leadership as in the prototype baseline, shown as a scrollable or two-row party bar. A mid-to-late guild can hold more characters than travel together, split into an adventuring party and a stay-behind roster, as the inherited expedition setup already separates participants and stay-behind roster ([05 §1](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md)).
- This is a proposal; the owner decides.

### Q4. Managing roles, follow/hold, inventories, capacity, and supplies

**Verified facts**
- Characters keep individual inventories; the UI may show an aggregate view, but there is no shared or teleporting inventory; materials are physical and must be hauled ([02 §1.1](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/02-portability-architecture.md)).
- Carry capacity limits items; item weights range from berries 0.05 to stone 1.50 ([05 §3](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md)).
- Wartales: exceeding the carrying limit restricts travel ([Exploration](https://wartales.fandom.com/wiki/Exploration)).

**Opinion / proposal — one "Party" sheet with tabs, not many screens**
- **Party sheet tabs:** Overview (portraits, Health, Fatigue, hunger, role, follow/hold state), Inventory (one column per character, aggregate totals at top), Supplies (food, tools, carry load per character).
- **Roles:** a small fixed set for the first loop: Follow leader, Gather, Haul, Guard/Hold. Set per companion from the Overview tab.
- **Follow / hold:** a per-companion toggle and a party-wide "Hold all / Follow all".
- **Transfers:** moving an item between characters requires them to be adjacent; show this as a simple "hand over" action, keeping physical accounting.

**Phone flow (proposal)**
1. Tap a portrait in the party bar to select that companion.
2. Tap the portrait again, or a "Party" button, to open the Party sheet on that companion.
3. Swipe between tabs; tap a role chip to change role; tap the follow/hold toggle.
4. In Inventory, tap an item, then tap the destination character or ground; confirm.
5. Close with a single back button; the game returns to the previous view.

**Xbox flow (proposal)**
1. Bumpers cycle the selected companion.
2. A dedicated button opens the Party sheet.
3. Triggers switch tabs; D-pad or left stick moves between items and chips; A confirms; B backs out.
4. Hold A on an item to start a transfer, then choose the destination.
5. A quick radial on a held button offers Follow, Hold, Gather, Haul for the selected companion without opening the sheet.

### Q5. Companion behaviour during direct control

**Verified facts**
- Vision: when unpaused with no plan, troops act automatically ([vision §3](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/vision.md)). The vision lists how far automatic troop actions go, and what happens when a plan ends or the situation changes, as open questions ([vision §8](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/vision.md)).
- Roblox: `Humanoid:MoveTo()` times out after 8 seconds if the goal is not reached ([04 §3.4](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/04-roblox-camera-controls-streaming.md)).
- Audit: tasks must approach a reachable tile beside a blocked object, not the blocked object's own tile ([05 §4](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md)).

**Opinion / proposal**
- **Default in direct control:** companions follow the controlled character in a loose formation, keeping a short distance, and defend themselves and nearby allies.
- **Role behaviour:** a Gather-role companion may keep working on a nearby assigned node if the player stays close; otherwise it follows.
- **Hold:** a held companion stays put and defends its spot until told to follow.
- **Separated or stuck:** if a companion cannot reach the leader for a short time, it repaths; if still stuck, it moves to the nearest reachable tile toward the leader; if far away or unreachable, show a portrait warning and offer "regroup" (teleport only if out of sight and out of combat, as a proposal to review).
- **Leash:** companions do not chase enemies far from the controlled character unless ordered.

### Q6. Defeat of a companion or the whole party

**Verified facts**
- Kenshi: a "Dying" character cannot get up alone and dies if not treated in time; an unconscious character has a countdown and may get up when it ends if injuries are not deep ([Kenshi.zone: Medical](https://kenshi.zone/en/medical)).
- Wartales: injuries can be healed at the camp Gurney ([Camping](https://game.wiki/wartales/camping)).
- Pillars of Eternity: rest removes injuries ([Rest](https://pillarsofeternity.fandom.com/wiki/Rest)).

**Opinion / proposal**
- **Companion downed:** the companion falls and can be revived by an adjacent ally (this is already a Party Path assist action in v1's Path of the Shieldmates). If not revived by the end of the fight, the companion is **wounded**, not dead: it recovers at camp with reduced Health.
- **Whole party defeated:** the party wakes at the last camp or shelter with some lost Fatigue recovery and a recoverable dropped pack at the defeat site (proposal). No permanent loss of companions or Path progress in the first loop.
- **Fairness:** show danger before fights (enemy markers, threat hints), allow retreat, and autosave at camps and before major encounters.
- Permanent death, capture, or ransom should be deferred and decided separately.

### Q7. Feeding signed-off Paths into the first loop

**Verified facts**
- The 8 starter Valewood Paths include Path of the Bow, Path of the Trailwise, Hunter and Warden Class Paths, Path of the Bushcraft, Path of the Builder, Path of the Lone Hunt (Solo), and Path of the Shieldmates (Party) ([01 §11](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/01-unified-path-system.md)).
- Path of the Lone Hunt unlocks by defeating 3 enemies while no ally is within 12 tiles; Path of the Shieldmates unlocks by assisting an ally 5 times ([01 §11.7–11.8](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/01-unified-path-system.md)).
- Path of the Trailwise unlocks by discovering 3 cells or identifying 10 resource nodes ([01 §11.2](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/01-unified-path-system.md)).

**Opinion / proposal**
- Map loop steps to existing Paths without changing them: exploration feeds Trailwise; gathering feeds Bushcraft; building feeds Builder; fighting feeds Bow and combat Class Paths.
- Let the loop naturally offer both playstyles: solo scouting moments feed Lone Hunt; revives and assists in party fights feed Shieldmates.
- Show Path progress on the return step, so each outing ends with visible progress.

### Q8. First playable version vs deferred

**Proposal — in the first playable Valewood version**
- Starting party of 2, growing to 3.
- Prepare, travel, explore, gather, simple combat, haul, rest, return.
- Party sheet with Overview, Inventory, Supplies.
- Follow / hold and four roles.
- Companion downed and revive; party defeat returns to camp.
- Hunger and food; individual inventories and carry capacity.
- Starter Paths as signed off.
- Gareth as temporary tutorial teammate.

**Proposal — deferred**
- Larger parties (4–6) and guild rosters.
- Settlements beyond a basic camp, expeditions, colony growth.
- Banditry, notoriety, prisoners.
- Craft houses, merchant guilds, scheduling automation.
- Permanent death or capture.
- Multiple regions beyond Valewood.
- More than one human player in a private server.

---

## 4. Recommended starting party size (proposal summary)

| Stage | Party size (proposal) | Basis |
| --- | --- | --- |
| Tutorial | 2 (Lost Wanderer + temporary Gareth) | Gareth is a temporary tutorial teammate (canon) |
| Start of free play | 1–2 | Solo remains viable; first recruit through a small quest |
| Valewood opening | Up to 3 | Prototype Leadership 1–2 cap of 3 |
| Later | 4–6 | Prototype Leadership caps; guild roster separate from travelling party |

---

## 5. Risks

- Too many companions early overwhelms phone UI and AI readability.
- Too few companions makes Party Paths hard to progress.
- Inventory management across individual inventories can become tedious; the aggregate view must not imply shared storage.
- Companion AI getting stuck in forests or near blocked objects.
- Defeat rules that feel unfair on phones if fights start without warning.
- Scope creep from settlement and guild features into the first loop.

---

## 6. Sources

- System Lands (RBX) vision: https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/vision.md
- System Lands (RBX) 01 — Unified Path System: https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/01-unified-path-system.md
- System Lands (RBX) 02 — Portability architecture: https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/02-portability-architecture.md
- System Lands (RBX) 04 — Roblox technical research: https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/04-roblox-camera-controls-streaming.md
- System Lands (RBX) 05 — Original System Lands audit: https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md
- Wartales Wiki, Exploration: https://wartales.fandom.com/wiki/Exploration
- Wartales Wiki, Camping: https://game.wiki/wartales/camping
- Wartales Wiki, Companions: https://wartales.fandom.com/wiki/Companions
- Wartales Wiki, Prisoners: https://game.wiki/wartales/prisoners
- Kenshi.zone, Recruitment & Squads: https://kenshi.zone/en/recruitment-squad
- Kenshi.zone, Medical: https://kenshi.zone/en/medical
- Romestead guide hub: https://www.gamebrief.net/blog/romestead-complete-guide-hub
- RuneScape Dragonwilds solo play summary: https://howtovideogame.com/runescape-dragonwilds-solo-offline/
- Pillars of Eternity Wiki, Rest: https://pillarsofeternity.fandom.com/wiki/Rest
