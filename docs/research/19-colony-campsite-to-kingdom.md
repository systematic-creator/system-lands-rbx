# 19 — Colony growth from campsite to kingdom with vassal settlements

**Target file:** `docs/research/19-colony-campsite-to-kingdom.md`
**Scope:** System Lands (RBX) only. This is a later play style.
**Status:** Research and proposals. Not canon; requires lead review and owner approval.

This report proposes the settlement stages and multi-settlement management left open in [vision §8](../vision.md#8-open-questions). It builds on the existing research proposals for NPC simulation, craft houses, merchant caravans, and raids. Craft-house scheduling and individual trade routes remain in those designs. See [12 — NPC and off-screen simulation](12-npc-party-ai-offscreen-simulation.md), [13 — Banditry and notoriety](13-banditry-crime-notoriety.md), [14 — Craft houses and merchant guilds](14-craft-houses-merchant-guilds.md), and [16 — Great System UI](16-great-system-ui-titles-quests.md) for those existing designs.

**Verified facts** carry source links and were read on 2026-12-28. Community wikis and guides may lag behind current game versions. Everything proposed for System Lands is a **proposal**, including all new values. Reference games are inspiration only.

## 1. Reference comparison — verified facts

| Game | What it does | Lesson for System Lands (opinion) |
| --- | --- | --- |
| *Kenshi* | Players prospect for resources and consider nearby territory before founding an outpost. Local factions may send visitors to collect payments; refusing can bring an attack. Hostile factions raid bases, and walls reduce damage from attackers. | Show resources and territorial claims before founding. Let factions make demands before they attack. |
| *RimWorld* | Opportunities to gain colonists depend partly on current population and time since the last arrival. Mood reflects needs such as food, shelter, and rest; colonists with low mood for long enough may leave. Alerts appear in a dedicated corner of the interface. | Pace arrivals and use a small, consistent alert list. |
| *Manor Lords* | Homes upgrade through three levels as market supplies and amenities improve. Settlement levels depend on the number and level of homes. Regions have different resources and exchange goods through transport between regions. | Tie settlement growth to supplied housing, and let each settlement specialize. |
| *Mount & Blade II: Bannerlord* | Founding a kingdom requires an independent clan of sufficient standing and a town or castle. Governors help administer fiefs; a governor of the same culture as the fief improves loyalty. | Give governors a personal connection to their settlement, and make kingdom founding a deliberate event. |
| *Romestead* | Survivors found while exploring camps, outposts, and ruins can become citizens. A citizen needs a free place in a building, and citizens leave if they lack food or a place to sleep. | Connect exploration directly to settlement growth. |

Sources: [Kenshi Guide to Building an Outpost](https://kenshi.wiki/guide-to-building-an-outpost), [RimWorld Population Intent](https://rimworldwiki.com/wiki/PopulationIntent), [RimWorld Mood](https://rimworldwiki.com/wiki/Mood), [RimWorld User interface](https://rimworldwiki.com/wiki/User_interface), [Gamer Guides on Manor Lords homes](https://www.gamerguides.com/manor-lords/guide/basics/buildings/upgrading-burgage-plot-levels), [Eurogamer on Manor Lords settlement levels](https://www.eurogamer.net/manor-lords-how-to-raise-settlement-level-9431), [TheGamer on Manor Lords regional trade](https://www.thegamer.com/manor-lords-how-to-trade-exchange-resources-regions/), [Bannerlord kingdom guide](https://gamerofpassion.com/bannerlord-create-kingdom/), [Bannerlord loyalty guide](https://www.slythergames.com/2025/12/19/mount-blade-2-bannerlord-how-to-increase-loyalty/) , [Romestead Citizens](https://romestead.wiki.gg/wiki/Citizens).

## 2. Settlement stages and building tiers (Q1, Q2) — proposal

**Inherited starting sequence:** temporary campsite, Primitive Shelter, Permanent Outpost, and Village tier. Prototype construction baselines are Primitive Shelter (4 wood, 2 fiber) and Permanent Outpost (6 wood, 4 stone, 4 fiber). Expeditions unlock when a temporary campsite becomes a permanent Outpost ([05](05-original-system-lands-audit.md)). Speeds above 5× remain locked until Village tier. The first loop offers Pause, 1×, 2×, and 5×; the prototype's 10× speed is for testing only.

The conditions and later stages below are proposals. Population ranges are planning limits, not a requirement to reach the maximum.

| Stage | Building tier and required buildings | Resources held or delivered | Residents | New decisions |
| --- | --- | --- | --- | --- |
| **Temporary campsite** (existing) | Tier 0: travelling camp and fire | Carried supplies | Travelling party only | Where to rest; whether to stay |
| **Primitive Shelter** (existing) | Tier 1: Primitive Shelter, 4 wood + 2 fiber | Basic wood and fiber | 1–2 sleeping places | Whether to improve shelter; where to leave supplies |
| **Permanent Outpost** (existing) | Tier 1: Permanent Outpost, 6 wood + 4 stone + 4 fiber; build a storage crate separately with its own materials | Enough food for the arriving residents' first 2 days | 2–5 | Who lives here; gather or build first; launch expeditions |
| **Village** (existing tier) | Tier 2 timber: 3 houses, food store, one food-producing garden or gathering store, one workshop | 3 days of food; a small stock of wood and stone for repairs | At least 6; comfortable limit about 12 | Housing versus workshops; which goods to make; appoint a steward |
| **Town** (new) | Tier 2 and 3: meeting hall, larger storehouse, 2 different workshops, improved wall or watchtower | 5 days of food; established supply of stone and timber | At least 15; comfortable limit about 30 | District layout; trade agreements; whether to found a second settlement |
| **Stronghold or regional seat** (new) | Tier 3 stone and timber: fortified hall, barracks or guard post, quarter for visitors, road depot | 5 days of local food and one working supply route | At least 25; comfortable limit about 40 | Appoint governors; set supply priorities; organize regional defense |
| **Kingdom** (new) | Capital at least Town, preferably regional seat; a council hall | Reserve supplies at the capital; a recorded agreement with each vassal | Capital plus at least 2 subordinate settlements | Kingdom-wide policies; tribute level; protection and diplomacy |

**Building tiers:** Tier 0 is portable camp equipment. Tier 1 uses rough timber, fiber, and loose stone. Tier 2 uses prepared timber and fitted frames. Tier 3 uses stone foundations and reinforced walls. Tier 4, deferred, adds large civic buildings and fortifications. Upgrading an existing house keeps its materials and adds only the new ones.

**Pace:** the player chooses when to advance. Show a checklist and require the listed conditions to hold for 2 simulation days before Village and later upgrades, except the first shelter and Outpost. Do not require a stage change to use existing buildings. If a settlement later loses people or buildings, do not immediately demote it: mark it **Strained**, stop new arrivals and expansion, and let the player repair it.

All construction uses physical hauled materials. Reservations prevent two jobs from claiming the same unit. Cancelling a job releases claims and keeps moved items; committed work does not refund consumed inputs ([02 §1.1](02-portability-architecture.md#11-inherited-system-lands-invariants)). Walls and buildings must preserve walkable connectivity or provide gates and passages.

## 3. Population (Q3) — proposal

**Arrival:** residents come from people met during adventures, travellers who hear that a settlement has space, rescued people seeking safety, or existing residents' invitations. Show a request with the person's background and useful skills. Accepting is the player's choice; an optional **Open settlement** policy lets a governor accept suitable arrivals automatically within set limits.

Growth requires all of the following:
- a free sleeping place, reserved for the newcomer;
- at least 3 days of food in local food storage for current residents plus the newcomer;
- resident satisfaction of **Content** or better;
- no active raid at that settlement.

Limit ordinary arrivals to one person or one small group every few simulation days. Later, relatives of existing residents may also arrive, under the same limits.

**Daily life:** residents work, rest, eat, and have free time using the existing scheduling proposals. Food comes from individual inventories or designated local storage. Each character eats physical food; no thirst is tracked. Distant settlements use the same accounting through abstract simulation.

**Satisfaction:** use three readable states: **Content**, **Uneasy**, **Unhappy**. Show the main causes: food shortage, no bed, overwork, damage from a raid, unsafe surroundings, or excessive tribute. Resolve causes to recover.
- **Content:** normal work; arrivals allowed.
- **Uneasy:** arrivals stop; residents complain and request a fix.
- **Unhappy:** work slows slightly. After 3 simulation days without improvement, a resident gives notice and leaves after another day, carrying their own belongings.

Do not make residents leave without warning. A former resident travels to a known settlement and can return later if conditions improve.

## 4. Second settlements and vassals (Q4) — proposal

**Gaining another settlement:**
1. **Found:** at Town stage, send an expedition with supplies to a discovered site. Check nearby faction claims. If the land is claimed, negotiate permission, pay an agreed amount, or accept the faction's objection.
2. **Invite or protect:** an existing hamlet asks for help or protection after the player completes a request. It joins voluntarily under a written agreement.
3. **Restore:** rebuild an abandoned settlement with physical materials and invite residents.
4. **Negotiate surrender:** after a conflict, a settlement may agree to become a vassal. This is optional and subject to faction consequences.
5. **Integrate:** a willing settlement can later become directly governed by the capital. Direct control should remain rare so the player does not manage every building.

**Capital and vassal relationship:**
- Each vassal has one **governor**, a named character who stays at that settlement. Appointing a travelling companion removes that companion from the travelling party but does not change their Paths. Leadership remains a grant-only proficiency; an appointment grants access only under the existing rules.
- If no governor is appointed, a local caretaker maintains basic food, rest, and repairs and starts no new projects.
- **Governor directives:** choose one priority: **Balanced**, **Grow food**, **Build**, **Trade**, or **Defend**. Give the governor autonomy over routine jobs within that priority.
- **Tribute:** a periodic shipment of physical goods, such as surplus food or timber. Default to **Light**, proposed as 10% of surplus above the vassal's own 3-day reserve. Offer **None**, **Light**, and **Heavy** (proposed 25%). Tribute never takes food below the local reserve.
- **Supply lines:** physical carts or carriers travel over known roads. Each route names source, destination, goods, retained reserve, and frequency. Cargo remains recorded while in transit. A blocked route stops and reports the problem.
- **Loyalty:** **Loyal**, **Questioning**, **Restless**, **Breaking away**. Separate resident satisfaction from vassal loyalty. Loyalty improves through protection, aid, fair tribute, and a governor accepted by local people. It falls through heavy tribute, ignored raid requests, broken promises, and known crimes against that settlement.
- **Rebellion:** Restless vassals send a specific demand. If ignored for several days, they announce that they will break away and give the player time to negotiate, send aid, reduce tribute, or replace the governor. Breaking away makes the settlement neutral or independent by default; armed rebellion is a separate, later outcome and requires additional causes.

## 5. Colony defense overview (Q5) — proposal

- No raids on a temporary campsite merely because the player rests there. Give a new Permanent Outpost a safe period of several simulation days.
- Later threats come from actual groups: hungry wildlife, bandits, or a faction whose territory contains the settlement. Show the cause when the settlement knows it.
- Every colony raid warns the player first (decision 11 in [vision §5](../vision.md#5-decisions--owner-2026-12-28)). Give at least one simulation day when scouts or messengers detect the threat in time; if they detect it late, still give a shorter warning. Show approximate direction, size, and demand, if any. Every warning lets the player pick a defense preset remotely (decision 26).
- **Responses:** negotiate or pay, improve defenses, assign guards, call residents indoors, escort a relief group, or evacuate residents with portable supplies.
- **Defenses:** fences, gates, watch platforms, and a shelter. Build them from Roblox primitives. Guards use the same real-time combat and tactical pause as other fights.
- **Player absent:** the governor follows a preset: **Hold inside**, **Negotiate**, or **Evacuate**. If the player does not return, the raid resolves off-screen (decision 11). Do not resolve an important character's fate through an unapproved abstract battle. Prefer a bounded outcome: raiders take a limited amount of stored goods and damage some buildings, while residents shelter or escape. The player may travel back to defend in person.
- If the player is present, residents who are not guards move to shelter. Do not force every resident to fight.

**Damage and loss:**
- Buildings become **Damaged** or **Ruined**. A damaged building works at reduced capacity; a ruined building stops working until rebuilt. Some materials remain in the ruin and can be reused.
- Stolen goods move to the raiders and may be recovered. Destroyed goods are recorded as destroyed.
- A lost settlement can be **Occupied** or **Abandoned**. Survivors move to another friendly settlement or a nearby refuge, carrying what they can.
- Recovery options include retaking or negotiating for an occupied site, returning survivors, and sending relief materials. If the capital falls, the player can choose another surviving settlement as temporary capital.
- If every settlement is lost, the player can still adventure and later rebuild. Completed character Path progress is never removed by losing a settlement.
- No offline raids occur, consistent with the owner's decision that there is no offline progress ([vision §5, owner decision 7](../vision.md#5-decisions--owner-2026-12-28)).

## 6. Phone and Xbox management UI (Q6) — proposal

**Overview:** open **Settlements** from the System menu once the first permanent settlement exists.
- One settlement: show a single card with residents and free beds, food in days, satisfaction, current construction, and alerts.
- Several settlements: show a scrollable list or a map switch. Sort settlements needing attention first. Each row has a name, stage, food days, satisfaction, and one alert. Use filters **All**, **Needs attention**, and region filters later.
- Kingdom: add a top summary of warnings and supply routes. Do not show individual resident schedules on this screen.

**Phone flow:** tap a settlement row → open **Overview** → switch among **Residents**, **Buildings**, **Supplies**, and **Routes** → tap one item for details → use a large back button to return. Placement uses a translucent preview with **Place** and **Cancel** buttons. Keep touch targets at the sizes recommended in [06](06-camera-controls-ux.md).

**Xbox flow:** D-pad or left stick moves focus; **A** opens or confirms; **B** returns one level; bumpers switch tabs within a settlement; triggers switch between previous and next settlements. In placement mode, the left stick moves the preview, bumpers rotate it, A places, and B cancels. When entering placement mode, change the on-screen button hints so the temporary meaning of the bumpers is clear.

**Alerts:** show only three levels.
1. **Urgent:** raid approaching, starvation, rebellion deadline. Persistent until addressed.
2. **Needs attention:** low food, missing housing, blocked supply route, no governor. Group repeated alerts from the same settlement.
3. **Information:** new resident, completed building, arrived shipment. Add to a summary.

Tapping or confirming an alert opens the relevant settlement and item. Alerts never interrupt direct-control combat with a modal. When returning from an adventure, show one summary.

**Delegation:** each settlement has the same directive choices. A **Copy settings** action can apply a directive to another settlement after confirmation. Governors handle routine work; new construction beyond a reserve, changing tribute, and accepting a war always require the player's confirmation.

## 7. Connection to adventuring (Q7) — proposal

Founding a settlement remains optional. A player who never founds one can still adventure, trade, and progress through Paths. Creating a colony adds options and never removes direct control, party command, or solo travel.

Expeditions unlock after a temporary campsite becomes a permanent Outpost. Expedition setup selects:
1. **Leader**, within that leader's Leadership party cap.
2. **Participants**.
3. **Stay-behind roster**, showing which essential jobs would be left uncovered.
4. **Supplies**, physically packed from settlement storage into each traveller's inventory.
5. **Destination**, chosen from known locations or rumored areas.

Show warnings if taking a healer or builder leaves the settlement without one, but allow the player to proceed. Returning travellers unload only through physical transfers.

Adventuring supplies the colony through discovered resources, recruited residents, recovered Lost Concord knowledge, and agreements with other settlements. The colony supports adventuring with beds, repairs, stored supplies, and requests to investigate nearby problems. Allow the player to abandon a settlement deliberately: residents are relocated or released, and stored goods must be hauled away or left as recorded world items.

## 8. Profession Paths (Q8) — proposal

- Settlement stages unlock through buildings, resources, and residents. Do not require the player personally to hold a particular Profession Path; a resident with the needed skills can do the work.
- **Path of the Builder:** steps come from successful construction labour. Hauling does not count. Cancelled or failed work gives no practice. Existing rewards such as **Braced Frame**, **Material Sense**, **Site Planner**, and **Master Joiner** apply as written in [01 §11.6](01-unified-path-system.md#116-profession--path-of-the-builder-basic-profession-path-construction).
- **Path of the Bushcraft** supports gathering and camp work. Other professions, such as Carpenter or Cook, can help settlements specialize once their Profession Paths are approved.
- Each resident earns their own progress from successful actions only while the relevant Path is active. Off-screen work follows the same rules.
- Profession Paths start in shared slots. A character unlocks the dedicated Profession Path slot by reaching Tier 3 of, or completing, a Profession Path in a shared slot. Basic, Advanced, and rare Elite Class Paths have 5 Tiers; standard Elite Paths have 3.
- Assigning a resident to settlement work never unequips a Path. Unequipping would make it Dormant and lose unfinished current-Tier steps.
- Appointments, settlement upgrades, and tribute grant no automatic Path steps. There is no generic character level.

## 9. First colony addition and later-release cut list — proposal

**First addition after the small-party adventuring loop:** allow an optional Permanent Outpost in Valewood, preceded by the Primitive Shelter. Include storage, up to a few residents recruited through exploration, basic food and bed needs, simple repairs, and expedition setup. The first release itself remains small-party adventuring.

| Release step | Include |
| --- | --- |
| First adventuring loop | Travelling camps only |
| First colony addition | Primitive Shelter, Permanent Outpost, storage, a small resident group, expedition setup |
| Following colony addition | Village, food production, workshops, steward, warned small raids |
| Later release | Town, second settlement, governors, supply routes |
| Final deferred stage | Regional seats, kingdom, multiple vassals, tribute, diplomacy, rebellion, large-scale defense |

All buildings use Roblox primitives. Colonies and their benefits require no Robux.

## Sources

- [Kenshi Wiki: Guide to Building an Outpost](https://kenshi.wiki/guide-to-building-an-outpost)
- [RimWorld Wiki: PopulationIntent](https://rimworldwiki.com/wiki/PopulationIntent)
- [RimWorld Wiki: Mood](https://rimworldwiki.com/wiki/Mood)
- [RimWorld Wiki: User interface](https://rimworldwiki.com/wiki/User_interface)
- [Gamer Guides: Upgrading Burgage Plot Levels](https://www.gamerguides.com/manor-lords/guide/basics/buildings/upgrading-burgage-plot-levels)
- [Eurogamer: Manor Lords settlement levels](https://www.eurogamer.net/manor-lords-how-to-raise-settlement-level-9431)
- [TheGamer: How to Trade Between Regions in Manor Lords](https://www.thegamer.com/manor-lords-how-to-trade-exchange-resources-regions/)
- [Gamer of Passion: How to Start a Kingdom in Bannerlord](https://gamerofpassion.com/bannerlord-create-kingdom/)
- [Slyther Games: Bannerlord How to Increase Loyalty](https://www.slythergames.com/2025/12/19/mount-blade-2-bannerlord-how-to-increase-loyalty/)
- [Romestead Wiki: Citizens](https://romestead.wiki.gg/wiki/Citizens)
