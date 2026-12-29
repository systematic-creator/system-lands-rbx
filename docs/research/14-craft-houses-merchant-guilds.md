# 14 — Craft houses and merchant guilds with scheduled work and automation

**Target file:** `docs/research/14-craft-houses-merchant-guilds.md`
**Scope:** System Lands (RBX) only. Businesses inside a settlement. Settlement growth stages and kingdom governance are out of scope.
**Status:** Later play style. Research and proposals only; not canon until the lead reviews it and the owner approves it. The first loop remains adventuring with a small party.

Reference games are inspiration only. Facts were read on 2026-12-28. Community wikis can lag behind current game versions. Every design for System Lands is a **proposal**. This report does not set prices or economy curves.

## 1. Comparison — verified facts

| Game | How the business or production starts | Automation and work | Lesson for System Lands (opinion) |
| --- | --- | --- | --- |
| *RimWorld* | Colonists do work at workstations according to assigned work types. | Standard mode assigns work types; manual mode uses priorities 1 (highest) to 4, with left-to-right order for ties. Bills make a set number, maintain a quantity, or repeat forever. Stockpiles and allowed areas control storage and movement. | Use priority, bill modes, and designated storage, but simplify them for phone and Xbox. |
| *Romestead* | Recruited citizens live in a town and work at assigned buildings. | Citizens need food and sleep. A later logistics building connects building outputs to inputs, either repeatedly or on request, and unlocks repeatable work orders. | Start with simple assignments and introduce connections later. |
| *Kenshi* | Buy an available building in a town, where town guards provide protection, or build an outpost outside, which may face taxes and hostile visits. | Jobs are an ordered list; characters move to the next job if one cannot be done. Weapon smithing improves by crafting. Shop counters let NPCs buy items if the building is public. | Offer a low-risk foothold in NPC towns and require actual work for training. |
| *RuneScape: Dragonwilds* | Gather raw materials, process them, then craft finished goods. | Separate crafting and processing stations; improvements can upgrade a station. Jagex later split metal crafting across specialized benches because one bench held too many recipes. | Show chains clearly and group recipes by station. |
| *Mount & Blade II: Bannerlord* | Buy town workshops, trade personally, or start a caravan with a companion. | Workshops depend on local supply and demand. Caravans earn profit automatically and make their leader unavailable for other uses. | Tie business income to real local supply and make delegation cost a person. |

Sources: [RimWorld Work](https://rimworldwiki.com/wiki/Work), [RimWorld Bill](https://rimworldwiki.com/wiki/Bills), [RimWorld Zone/Area](https://rimworldwiki.com/wiki/Zone), [Romestead Citizens](https://romestead.wiki.gg/wiki/Citizens), [Romestead Logistics Tent](https://romestead.wiki.gg/wiki/Logistics_Tent), [Kenshi town buildings](https://kenshi.wiki/player-owned-buildings-in-town), [Kenshi outpost guide](https://kenshi.wiki/guide-to-building-an-outpost), [Kenshi Jobs](https://kenshi.fandom.com/wiki/Jobs), [Kenshi Weapon Smith](https://kenshi.wiki/weapon-smith), [Kenshi Shop Counter](https://kenshi.wiki/shop-counter), [Dragonwilds Workstations](https://dragonwilds.runescape.wiki/w/Crafting), [Jagex crafting station changes](https://dragonwilds.runescape.com/news/umbral-crafting-overhaul), [Bannerlord Workshop](https://mountandblade.fandom.com/wiki/Workshop), [Rock Paper Shotgun on Bannerlord trade](https://www.rockpapershotgun.com/mount-and-blade-2-bannerlord-trade-guide-caravan-tips-to-earn-gold).

Further verified details used below:
- RimWorld stock targets can pause when satisfied and resume at a lower quantity. Items on the floor may not count as stock. RimWorld's day is divided into hours that can be set to work, sleep, recreation, or anything. [Bill](https://rimworldwiki.com/wiki/Bills), [RimWorld Access: Schedule](https://rimworldaccess.com/colony/schedule/)
- Dragonwilds furnaces turn ores into bars using charcoal obtained from a kiln. A loom improvement adds capacity to a nearby loom. [Furnace](https://dragonwilds.runescape.wiki/w/Furnace), [Loom Harness](https://dragonwilds.runescape.wiki/w/Loom_Harness)
- Bannerlord caravans give trade tips about where to buy goods cheaply and sell them at a profit; local prices change as stock rises and falls. [Rock Paper Shotgun](https://www.rockpapershotgun.com/mount-and-blade-2-bannerlord-trade-guide-caravan-tips-to-earn-gold)
- Wartales travel posts store items locally rather than making them available everywhere; a similar local-storage rule fits System Lands. [Pro Game Guides](https://progameguides.com/wartales/wartales-travel-post-guide/)

## 2. Complete loops — proposal

Both loops should let a player play entirely without combat or alternate between business and adventuring. Founding a settlement is not required.

### Craft house
1. **Start alone:** the player gathers or buys inputs and makes goods by hand or at a rented workstation.
2. **Fill a first order:** sell at a counter or complete a local customer's order, then use the proceeds to buy more inputs.
3. **Secure premises:** rent a room or stall and place a workstation and two storage containers, one for inputs and one for finished goods.
4. **Hire help:** hire one worker and assign a simple role. Add gatherers, crafters, and haulers as orders grow.
5. **Specialize:** connect stages, such as gathering raw material → processing → finished goods. Upgrade a station to unlock more recipes.
6. **Add a manager (deferred):** a manager creates routine bills within limits set by the player: allowed recipes, stock targets, and a spending limit. The player keeps unusual commissions and quality work.
7. **Repeat:** review output, blocked jobs, wages, and food, then expand or change products.

### Merchant guild
1. **Start alone:** inspect a local market, buy goods that are plentiful, carry them to another settlement, and sell there.
2. **Return trip:** bring back goods needed at home, or barter items.
3. **Open a trading post:** keep a counter and storage in one settlement; customers buy only what is physically there.
4. **Hire staff:** a clerk runs the counter; carriers handle local deliveries.
5. **Create a route (deferred):** assign a leader and carriers, load actual cargo and food, and choose stops and trade rules.
6. **Add a manager (deferred):** manage several routes within spending limits and reserve rules.

Link the two businesses through physical deliveries: a merchant can buy from the player's craft house or collect goods the craft house sets aside for sale. Unusual orders from customers can become craft-house bills.

Currency should be whatever currency System Lands (RBX) approves. Barter is available from the start. Do not use the legacy workbook's currency or prices.

## 3. NPC town versus player settlement — proposal

| Topic | NPC town | Player settlement |
| --- | --- | --- |
| Premises | Rent first; buy later if the town sells the building | Build with the player's own materials |
| Permits | Town permit, possibly limited to certain trades | The player sets its own rules within any outside jurisdiction |
| Wages | Hire available town workers; agree wages and whether food is included | Employ residents or hired workers; supply food and housing or pay wages |
| Costs to authority | Recurring rent; market fee or tax paid to the town treasury | No town rent; the player bears upkeep and any agreed outside tax |
| Local demand | Existing customers and competing shops | Fewer customers at first; depends on residents and visiting traders |
| Faction relations | Poor relations can block permits or raise fees; good relations improve access | Business depends on relations with the towns and traders it deals with |
| Protection and services | Existing town services and market | The business relies on what the settlement provides |
| Leaving | End a lease or close; collect remaining goods from that location | Dismantle or repurpose buildings; recover only materials allowed by building rules |

Rents, wages, and taxes are transfers between recorded accounts. If money runs short, pause the business and notify the player before removing premises or losing workers. Do not confiscate or delete stored goods when a town changes control; move ownership disputes into a recoverable process.

## 4. Scheduling and automation — proposal

### Work selection
At each decision point, a worker checks, in order:
1. Immediate danger.
2. Urgent hunger.
3. A direct manual order.
4. The current daily schedule block.
5. Automated work by priority.

Use the prototype priorities **1–4**, with 1 highest, plus **Off**. Within one priority, use a fixed category order, proposed as: cooking and food → crafting → construction → gathering → hauling → selling. Break remaining ties by distance, then stable ID. Show this order in the UI. Add no hidden dynamic bonuses.

A worker stays on the current job until it finishes a cycle, unless hunger becomes urgent or the player intervenes. This avoids constant switching.

### Daily schedules
Default to three large blocks: **Work**, **Rest**, and **Free**. Advanced editing can divide the day into hours. Workers eat when hungry during any block except immediate danger. Prototype hunger baseline: auto-eat below 60 satiety; no thirst. Food comes from the worker's own inventory or designated food storage.

### Bills
| Mode | Behavior |
| --- | --- |
| Make a number | Complete a fixed count, then stop |
| Maintain stock | Start below a lower threshold and stop at an upper threshold |
| Repeat | Keep working while inputs and output space exist; requires confirming an advanced option |

Bills sit on a workstation and run from top to bottom, skipping blocked bills. Each bill names allowed input storage, output storage, and optionally a worker. Count stock only in the designated storage locations **plus** outputs already reserved by active jobs, so two stations do not overproduce. Show loose ground items separately and offer to collect them.

### Storage and allowed areas
Each storage area has a name, accepted item categories, capacity, and a simple fill order. Allowed areas restrict where a worker gathers and hauls. Default: one input area, one output area, one food area, and a nearby gathering area.

### Manual overrides
- **Do this now:** interrupts at the next safe point; the default is after the current committed cycle. **Stop now** cancels immediately under the cancellation rules below.
- **Take direct control:** the character suspends its job and becomes manual.
- On completion of a one-time manual order, return automatically to automation and re-evaluate the current schedule.
- After direct control, show **Return to schedule**. Until the player chooses it, the character stays under manual control.
- A manual order never silently changes saved priorities or bills.

## 5. Material flow and failure cases — proposal

Flow: **resource node or purchased stock → gatherer's inventory → input storage → crafter's inventory or workstation input slot → output → hauler's inventory → finished-goods storage → counter or caravan.**

A single worker can perform several steps and keep holding the item. Every movement records source, destination, quantity, and carrier. The UI may show totals, but tapping a total lists the individual holders and locations.

Before starting a cycle, reserve all required inputs, the workstation, and output capacity together. If any reservation fails, reserve nothing and try another job.

| Situation | Result |
| --- | --- |
| Two workers want the same material | The first authoritative reservation wins, ordered by priority and then stable ID. The other worker chooses another source or waits. |
| Job cancelled before committing | Release reservations. Items already moved stay where they are and become available for hauling. |
| Job cancelled after committing | Consumed inputs are not refunded. Anything created by the committed cycle must be recorded as an unfinished item or recorded loss, consistently; prefer letting the current committed cycle finish. |
| Inputs run out | Pause that bill with "Missing: fiber". The worker tries other eligible work. Recheck when relevant stock arrives. |
| Storage fills | Stop starting new cycles before committing inputs. If output already exists, place it in a ground pile (at most 4 distinct stacks, overflow by deterministic search) and pause the station. |
| Worker becomes hungry | Eat accessible food; if none, continue only as existing hunger rules allow and raise an alert. |
| Worker leaves, dies, or is reassigned | Release uncommitted reservations; carried items remain with that worker or become recorded drops. |

## 6. Trade routes and caravans — proposal

- **Price information:** each market has actual stock and spending funds. Show the player the prices they last learned, with the time learned. Visiting, or receiving a message from one's own caravan, refreshes that information.
- **Prices:** a market's price responds qualitatively to available stock, local demand, transport difficulty, and relations. Leave formulas and curves to balance work.
- **Route definition:** ordered stops, cargo to load, items to buy, minimum sale price, maximum purchase price, reserve funds, food carried, and what to do if blocked.
- **Loading:** carriers physically load a cart or their inventories. Unloading happens on arrival. A sale swaps goods and currency between the two parties.
- **Risks:** bandit attacks, blocked roads, tolls, lost time, spoiled food where applicable, and arriving after another trader has filled demand.
- **Trade-offs:** a short road is faster but may have tolls or patrols; a safer route takes longer. More guards reduce cargo capacity or add wages. A larger cargo ties up more stock.
- **Stolen or lost cargo:** goods move to the thief, the ground, or a recorded destruction. They are not recreated.
- If a destination refuses the sale, the caravan follows its fallback: wait, try the next listed stop, or return. Notify the player once, without pausing combat.

## 7. Profession Paths and proficiencies — proposal

Follow [01 — Unified Path System](01-unified-path-system.md): only successful authoritative work events award practice, once per event rather than per output item. Active Paths gain steps with the existing difficulty weights and repetition throttle. Cancelled or failed work gives none. Hauling gives no construction practice.

- The character who performs the work receives the practice. The player's own work uses the same rules as a worker's.
- Hauling remains unrewarded for construction. If a separate hauling-related proficiency is ever proposed, it needs owner approval.
- Trading can unlock a proposed Trader **Profession Path** through viable combined activities, such as observing markets and completing trades. Trader is only a candidate from the legacy profession roster.
- Each character keeps the normal slots: 4 shared slots growing to 6, plus 1 Class slot. The dedicated Profession Path slot unlocks on reaching Tier 3 of, or completing, a Profession Path in a shared slot.
- **Keep automation from dominating:** automated work can earn progress, but repeated simple recipes become Trivial and earn 0 steps. Higher-tier proof and challenging commissions require the character to do varied or complex work, which the player can choose to perform or assign individually. Do not give automated workers extra multipliers.
- Apply the same progression rules on-screen and off-screen. Ownership of a business grants no practice by itself.
- A fully non-combat player must still gain useful progress. Profession Path Tier completions already provide Insight to an active Class Path.

## 8. Phone and Xbox UI — proposal

**Defaults for new players:** offer templates such as **Woodworker**, **Cook**, and **Stall keeper**. A template fills priorities, a standard day schedule, and one maintain-stock bill. Show each worker's current action and, if blocked, one plain reason. Hide hourly schedules and advanced filters behind **Advanced**.

### Phone flow
1. Open **Businesses** from the menu → choose a business. Show a vertical list of cards: workers, bills, storage, and alerts.
2. Tap **Add bill** → choose recipe → choose **Make** or **Keep stock** → adjust quantity with large + and − buttons → confirm.
3. Tap a worker → see only enabled jobs as a short list → use up/down controls or priority buttons to change order. Toggle other jobs on from **Add job**.
4. Tap a schedule preset → optionally expand into blocks. Drag boundaries between blocks, or tap a block to edit it.
5. Create storage by selecting an existing container. For a tile area, tap two opposite corners and confirm; this avoids requiring precise painting.
6. Override: tap worker → **Do this now** or **Return to schedule**.
7. Keep the main screen usable in landscape. Offer undo after deleting a bill.

### Xbox flow
1. Open **Businesses** → use bumpers to switch between **Workers**, **Bills**, **Storage**, and **Routes**.
2. D-pad or left stick moves focus. A selects; B goes back.
3. On a worker, left/right changes the focused job's priority; show the current value as text.
4. On a bill, A opens it; X suspends or resumes; Y opens additional actions such as copy, move, or delete.
5. Edit schedules by selecting a start and end hour, then choosing an activity for the whole range.
6. For storage areas, place the first and second corners with a grid cursor, then confirm.
7. Show controller prompts at the bottom of the screen and keep text readable from a couch.

These controls match the controller conventions in [01 §10](01-unified-path-system.md#10-phone-and-xbox-ui-rules).

## 9. Away, paused, and logged off — proposal

| State | Behavior |
| --- | --- |
| Player away adventuring | Businesses continue during active play using off-screen simulation. Same materials, recipes, and work rules apply. Show a short return summary of completed work and problems. |
| Tactical pause | All businesses, workers, hunger, and caravans stop. The player may edit bills and priorities; changes apply on resume. |
| Logged off | **Default: stop.** Save the current state and resume from it on the next session. |

**Optional offline progression, for owner decision only:** if enabled later, allow a capped period, proposed as one in-game day per absence, and restrict it to safe crafting from already stored inputs. No offline combat, caravan risk, or new purchases. The player chooses whether to enable it. Proposed offline work would give no progression, or reduced progression only if the owner approves a rule that stays consistent with v1. Do not include offline progression in the first business release.

## 10. Smallest addition and cut list — proposal

**Smallest deferred addition after the first Valewood loop:** rent a small workbench at **Asterisk**, the Guild Outpost, or another suitable Valewood location. The player can work there alone or hire one worker. Include one workstation, input and output storage, the prototype lashings, stone knife, and wooden stake recipes, **Make a number** and **Keep stock** bills, and role templates. A neighboring merchant buys finished goods through barter or the approved currency, which is the first step toward trade. This does not require founding a settlement.

| Deferred beyond the smallest addition |
| --- |
| Buying premises and multiple businesses |
| Hourly schedules and custom allowed areas |
| Managers with spending authority |
| Automated trade routes and caravans |
| Multiple craft-house chains and station upgrades beyond one |
| New Profession Paths, such as Trader |
| Offline progression |

## Sources

- [RimWorld Wiki: Work](https://rimworldwiki.com/wiki/Work)
- [RimWorld Wiki: Bill](https://rimworldwiki.com/wiki/Bills)
- [RimWorld Wiki: Zone/Area](https://rimworldwiki.com/wiki/Zone)
- [RimWorld Access: Schedule](https://rimworldaccess.com/colony/schedule/)
- [Romestead Wiki: Citizens](https://romestead.wiki.gg/wiki/Citizens)
- [Romestead Wiki: Logistics Tent](https://romestead.wiki.gg/wiki/Logistics_Tent)
- [Kenshi Wiki: Player-Owned Buildings in Town](https://kenshi.wiki/player-owned-buildings-in-town)
- [Kenshi Wiki: Guide to Building an Outpost](https://kenshi.wiki/guide-to-building-an-outpost)
- [Kenshi Wiki (Fandom): Jobs](https://kenshi.fandom.com/wiki/Jobs)
- [Kenshi Wiki: Weapon Smith](https://kenshi.wiki/weapon-smith)
- [Kenshi Wiki: Shop Counter](https://kenshi.wiki/shop-counter)
- [RuneScape: Dragonwilds Wiki: Workstations](https://dragonwilds.runescape.wiki/w/Crafting)
- [RuneScape: Dragonwilds Wiki: Furnace](https://dragonwilds.runescape.wiki/w/Furnace)
- [RuneScape: Dragonwilds Wiki: Loom Harness](https://dragonwilds.runescape.wiki/w/Loom_Harness)
- [Jagex: Crafting Stations Are Changing!](https://dragonwilds.runescape.com/news/umbral-crafting-overhaul)
- [Mount & Blade Wiki: Workshop](https://mountandblade.fandom.com/wiki/Workshop)
- [Rock Paper Shotgun: Bannerlord trading](https://www.rockpapershotgun.com/mount-and-blade-2-bannerlord-trade-guide-caravan-tips-to-earn-gold)
- [Pro Game Guides: Wartales Travel Post](https://progameguides.com/wartales/wartales-travel-post-guide/)
