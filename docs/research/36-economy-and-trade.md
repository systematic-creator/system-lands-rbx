# 36 — Economy and trade

**Target file:** `docs/research/36-economy-and-trade.md`
**Scope:** System Lands (RBX) only.
**Status:** **This entire report is a proposal pending owner sign-off.** Every new name, rule, currency, price, and number below is a tunable proposal. Owner decisions in [vision §5](../vision.md#5-decisions--owner-2026-12-28) take precedence.

**Boundary.** The [atlas](31-frontier-continent-region-atlas.md) (31), [lore bible](32-lore-bible-history-timeline.md) (32), [magic report](33-runes-rituals-magic-system.md) (33), [combat formulas](34-stats-combat-formulas-balance.md) (34), and [items and crafting catalog](35-items-crafting-recipe-catalog.md) (35) are used as research proposals. Item definitions refer to doc 35. Business management remains in [14](14-craft-houses-merchant-guilds.md), travel logistics in [26](26-mounts-caravans-travel-logistics.md), and caravan events in [23](23-living-world-storyteller-events.md).

## 1. Reference comparison — verified facts

Sources read on 2026-12-28.

| Reference | Verified fact | Opinion: use in System Lands |
| --- | --- | --- |
| *Mount & Blade II: Bannerlord* | Players profit by moving goods between places with different prices. Caravan traders share price information, and player-run caravans move goods between towns ([Rock Paper Shotgun](https://www.rockpapershotgun.com/mount-and-blade-2-bannerlord-trade-guide-caravan-tips-to-earn-gold)) | Make price information something the player learns from people and visits |
| *Kenshi* | Trade goods retain more value when sold than most items. Known stolen trade goods sell for less, and town values vary within limits ([Trade Goods](https://kenshi.wiki/trade-goods)) | Bound regional price differences and reduce the value of stolen goods |
| *Stardew Valley* | Crop and item quality changes sale value; selling to a merchant pays immediately ([Shipping](https://stardewvalleywiki.com/Shipping)) | Show quality and its price effect directly in the trade screen |
| *Old School RuneScape* | Shops have stock limits and restock over time. Its documented money or item sinks include equipment repairs and tolls ([Shops](https://oldschool.runescape.wiki/w/Shops), [Money sink](https://oldschool.runescape.wiki/w/Money_sink)) | Restock from physical deliveries; provide optional services that absorb money |
| *Recettear* | Customers bargain over displayed goods, and an unsuccessful bargain can make a customer leave ([Wikipedia](https://en.wikipedia.org/wiki/Recettear)) | Offer one simple optional bargain, without a lengthy negotiation |

## 2. Currency (Q1) — proposal

Owner decision 34 approves tallies as the currency, alongside barter. Propose one common currency, the **tally**, plural **tallies**: a small stamped clay token used by merchants across the frontier continent. In the fiction, several trading towns agreed to accept the same tokens; individual houses still keep their own trade seals. This is a new proposal and does not adopt the legacy workbook's silver currency or prices ([05 §6](05-original-system-lands-audit.md)).

- Store currency as a **nonnegative whole number** in each character's purse, merchant's cash box, caravan's cash box, or faction treasury. Use no decimal denominations.
- Tallies have **no carrying weight** for simplicity, but each amount still has a specific physical holder. Transfer them by handover or by an adjacent trade. A combined party display never creates a shared purse.
- **Barter** is available from the start, as in [14](14-craft-houses-merchant-guilds.md). Value the player's goods at the merchant's buying price and the merchant's goods at its selling price. Pay any difference in tallies or change the offered goods.
- The Lost Wanderer starts with **10 tallies**. Give the same amount regardless of starting stats.
- Create an initial recorded supply when a world is generated. Later, outside trade at regional border markets introduces a limited, steady amount: up to **20 tallies per settlement per simulation day**, recorded as incoming trade. Owner decision 34 approves this capped inflow and pairs it with tally sinks such as upkeep, fees, and repairs to limit inflation. This is an explicit source, not an invisible refill.
- Most spending transfers tallies to another holder. To limit accumulation, propose that **10%** of faction fines, rounded down, is retired as a recorded currency removal; the rest goes to the faction. Other services simply pay existing NPCs.
- Map each relative fine unit in [25 §3](25-law-justice-guards-trials.md#3-offenses-and-consequences-q3--proposal) to **5 tallies**. A caravan raid fine of 8 units is therefore **40 tallies**, plus return of goods. Keep the no-money alternatives.
- No currency can be bought with Robux, and no currency moves between world save slots.

## 3. Prices (Q2) — proposal

Base values below are in tallies per unit, for standard quality and full durability.

| Supply tier from doc 35 | Raw materials | Processed materials | Tools and weapons | Armor and clothing |
| --- | --- | --- | --- | --- |
| 1 | 2–12 | 5–20 | 13–35 | 12–60 |
| 2 | 3–18 | 10–40 | 35–70 | 50–120 |
| 3 | 4–24 | 15–60 | 70–110 | 110–200 |
| 4 | 5–40 | 25–100 | 110–170 | 180–320 |

The overlapping raw-material ranges allow a scarce common material, such as hide, to be worth more than an abundant later one.

| First-loop item | Base value | First-loop item | Base value |
| --- | --- | --- | --- |
| Berry | 2 | Sharpened stone | 5 |
| Fiber | 3 | Lashings | 7 |
| Wood | 4 | Bandage | 7 |
| Stone | 4 | Field herb | 4 |
| Hide | 8 | Herbal poultice | 12 |
| Raw meat | 6 | Stone knife | 20 |
| Raw fish | 6 | Wooden stake | 13 |
| Leather | 18 | Stone axe | 24 |
| Simple bow | 20 | Wooden shield | 23 |
| Arrow | 2 | Hide vest | 45 |
| Fiber wrap | 14 | Bedroll set | 25 |
| Iron ore (later tier) | 12 | Iron ingot (later tier) | 38 |

Set each new recipe's output value to at least the sum of its normal input values. Show the difference as payment for work. Unique lore tablets and quest records cannot be sold unless a quest explicitly allows it.

**Market value** = base value × quality × condition × market factor.

- **Quality:** Standard **1.00**, Fine **1.25**, Excellent **1.50**.
- **Condition:** for durable gear, **0.5 + 0.5 × current durability / maximum durability**. Repair before selling is allowed only with the normal physical repair cost.
- **Food:** stale food is worth **50%**; spoiled food cannot be sold as food.
- **Market factor:** see section 5.

| Season | Proposed adjustment |
| --- | --- |
| Spring | No additional adjustment |
| Summer | Salt **+10%**, reflecting demand for preserving food |
| Autumn | Grain, berries, and other fresh produce **−10%** |
| Winter | Food **+15%**; wool and warm outer clothing **+10%** |

These seasonal adjustments are small and predictable under the four seasons of decision 25. They never make essential goods unavailable by themselves.

**Transaction prices:** for a normal merchant, the player pays **120%** of market value and receives **70%** when selling. Calculate the whole transaction first, then round the player's payment **up** and the merchant's payment **down** to whole tallies. If selling a very small quantity would pay zero, show that result and suggest adding more units.

| Service | Proposed price |
| --- | --- |
| Rented bed for one night | 5 tallies |
| NPC repair service | 3 tallies plus the required physical repair material |
| Healer visit for a lasting injury | 10 tallies, plus medicine if the healer supplies it |
| Later carriage between adjacent discovered road stops | 8 tallies per human passenger |
| Later road toll | 2 tallies per travelling party; an alternative route remains available |

## 4. Merchant behavior (Q3) — proposal

Each merchant has its own stock, cash, preferred goods, and reserve stock. A general trader buys most ordinary goods; a herbalist buys herbs and medicine; a smith buys tools, metal, and weapons.

- **Buying from the player:** the merchant pays only from cash it holds. It keeps a daily cash reserve of **20%** of that morning's cash, but the player can still barter. It refuses goods above its storage limit or goods it does not trade in.
- **Selling to the player:** the merchant sells only items physically in its stock. Keep **2** bandages or a similar emergency reserve for local needs only if the merchant displays that reserve; reserve goods become unavailable rather than changing price secretly.
- **Restocking:** each simulation morning, a merchant checks stock against targets. It orders goods from local producers or incoming caravans and pays for them. Goods arrive only when physically delivered. The first-loop Asterisk merchant may receive up to one local delivery each morning from a named nearby producer.
- **Routine NPC consumption:** households can buy food and common goods from merchants using their own money. This frees storage and returns cash. Record these transfers in coarse daily updates for distant settlements.
- **Stolen goods:** preserve ownership and provenance ([13](13-banditry-crime-notoriety.md)). An ordinary merchant refuses an item if it knows, or has received a report, that the item is stolen. If the merchant does not know, it may buy the item; provenance remains, and the theft can still be discovered. An undiscovered theft does not itself increase notoriety.
- **Fences, deferred:** a fence knowingly buys stolen goods at **40%** of market value. Selling through a fence does not erase provenance.
- **Bargaining:** once per merchant per simulation day, the player may attempt one bargain on a single transaction. CHA contributes a favorable adjustment as below; do not add a separate random haggle that blocks essential purchases.

| Condition | Change to transaction |
| --- | --- |
| **Hostile** | Refuses ordinary trade; restitution and other existing resolutions remain possible |
| **Unfriendly** | Player pays 10 percentage points more and receives 10 less; restricted services remain under [22 §3](22-factions-diplomacy-territory.md#3-standing-and-reputation-q2--proposal) |
| **Neutral** | Normal 120% / 70% |
| **Friendly** | Player pays 3 percentage points less and receives 3 more |
| **Trusted** | Player pays 5 percentage points less and receives 5 more |
| **Known notoriety 10–29** | Adds 10 percentage points to the player's purchase price; limits each sale to that merchant to 50 tallies per day |
| **Known notoriety 30 or more** | Merchants of the affected faction refuse trade until the matter is resolved |

CHA adds **0.5 percentage point per point of K(CHA)** to a successful bargain, up to **5** points. Define the bargain as successful when the speaking character's CHA is at least **6**; otherwise leave the normal price. Combine all favorable standing and CHA adjustments and cap them at **5 percentage points**. Apply only the knowledge and standing rules for the faction concerned; a merchant in another region does not automatically know about a hidden crime.

Apply notoriety restrictions before completing a trade. Do not let a favorable standing erase a known bounty.

## 5. Regional supply and demand (Q4) — proposal

| Region | Produces a surplus | Needs imports |
| --- | --- | --- |
| Valewood | Wood, fiber, berries, hides | Salt, metal goods, some grain |
| Southmere | Grain, salt, flax, fish | Wood, iron goods |
| Hollenreach | Wool, grain, iron ore and iron goods | Wood, salt |
| Weylmere Fens | Reeds, clay, medicinal herbs | Wood, metal tools |
| Veskarrow Heights | Stone, copper and iron ore, wool | Grain and other food |
| Orvane Barrens | Salt, copper ore, ochre | Wood, fiber, food |
| Sennavar Plateau | Building stone, hardy grains, resonant fragments | Wood, herbs from elsewhere, metal goods |
| Kestrow Reach | Timber, resin, furs | Grain, clay goods |
| Merrowen Coast | Fish, shells, salt, dyes | Timber, wool, iron goods |

Calculate the market factor for each settlement and item:

1. **Stock factor** = **1 + 0.4 × (1 − current stock / target stock)**, limited to **0.75–1.40**.
2. **Regional factor** = **0.90** for a surplus region, **1.15** for a region that needs the good, otherwise **1.00**.
3. **Seasonal factor** = the adjustment in section 3.
4. **Market factor** = the product of these three, limited to **0.70–1.50**.

Update displayed quotes after each transaction and each morning. Lock a quote while the player reviews a confirmation, for up to **10 seconds** of simulation time; if stock changes, show the new quote and ask again.

**Example:** wood has base value **4**. In Valewood, with stock equal to target in spring, market factor = **0.90**. The player buys **10 wood** for 10 × 4 × 0.90 × 1.20 = **43.2**, rounded to **44**, and could sell **10 wood** there for 10 × 4 × 0.90 × 0.70 = **25.2**, rounded to **25**. In Hollenreach, suppose wood stock is half its target: stock factor = 1 + 0.4 × 0.5 = **1.20**; with the regional factor, 1.20 × 1.15 = **1.38**. Selling 10 wood there pays 10 × 4 × 1.38 × 0.70 = 38.64, rounded to **38**, before stock changes. That first purchase would not yet be profitable.

A stronger difference can produce a profit. If Valewood wood stock is abundant and its market factor is **0.70**, 10 wood cost 10 × 4 × 0.70 × 1.20 = **34** after rounding up. If Hollenreach is at the **1.50** maximum, the same 10 wood sell for 10 × 4 × 1.50 × 0.70 = **42**. These examples hold each starting quote constant for illustration. Under section 7, the actual price changes as stock changes, so the final profit is usually smaller.

**Shortages and surpluses:**
- Use doc 23's shortage trigger: food or an essential material remains below reserve for **1 simulation day**. A blocked road, the disputed Marrowbend Ford between Hollenreach and Southmere, a raid, or an expanding anomaly can delay deliveries.
- Prices rise through lost or delayed stock; do not add a second hidden event multiplier.
- Surplus occurs when harvests or repeated player sales raise stock above twice its target. The stock factor then reaches its lower limit.
- Settlements request aid or send workers to gather under doc 23. Caravans respond only to needs their owners know about.
- Show price reasons in short words: **Shortage**, **Local surplus**, **Winter demand**, or **Friendly standing**. Record last-known prices with their date, as in [14](14-craft-houses-merchant-guilds.md).

## 6. Caravan trade (Q5) — proposal

- A caravan loads existing goods into its own cart, pack animals, or wagon, respecting [26](26-mounts-caravans-travel-logistics.md). Drivers and escorts are existing NPCs. Cargo, cash, owner, and destination are recorded before departure.
- Use doc 23's morning checks to choose a route. The owner sends goods toward a known shortage and brings back useful goods or payment. Propose that a caravan departs only if expected sale value exceeds the goods' local value by **10%**, plus expected food and toll costs; a settlement aid delivery may ignore this profit test.
- **Trade:** the player can trade when adjacent to a stopped caravan. A moving caravan stops if the player requests trade and no danger is present. Use the origin settlement's last market factor for its selling prices, with the same margins. Caravans do not update to an unknown destination's prices before arriving.
- **Escort:** the issuer reserves payment from existing funds when the player accepts. Propose **15 tallies** for a local Valewood escort and **30** for a trip between neighboring regions. Pay once when the caravan arrives. If the player abandons the escort, release the reserved payment. If a caravan is robbed despite the escort, pay only if the contract's stated terms allow it; show those terms beforehand.
- **Rob:** follow the scouting, confrontation, and looting sequence in [13 §5](13-banditry-crime-notoriety.md#5-caravan-and-settlement-raids-q6--proposal). Take only existing cargo and cash. The caravan and its destination then have fewer goods, which can raise prices.
- **Notoriety:** a reported, identified caravan raid adds the existing **20** notoriety for each affected faction that receives the report. Survivors, witnesses, and later evidence can carry the news. An unknown-culprit report warns locals without increasing the player's notoriety. Notoriety grows **only when word of the crime spreads**.
- The Red Gulch Barkcutters may later act as buyers through intermediaries, but fences remain deferred.
- If the leader is jailed, a free companion can continue trading under decision 18 using that companion's own goods and money.
- Caravan movement, trading, and household consumption stop while the game is paused or offline.

## 7. Anti-exploit rules — proposal

| Risk | Rule |
| --- | --- |
| Buying and reselling at one merchant | Best player purchase rate is **115%** of market value; best sale rate is **75%**. Selling also lowers the local stock-based price, and buying raises it |
| Repeated bulk splitting | Recalculate the stock factor after every item in a bulk transaction, then round only the final total. Splitting a transaction into smaller trades cannot restore an earlier price |
| Regional loops | Legitimate travel trade may earn a profit because it costs time, carrying space, and risk. Each sale moves market prices, and merchants have finite cash |
| Price manipulation | Use only actual stock. Goods placed in the player's storage do not affect a merchant's quote. Do not count reserved deliveries as present stock |
| Crafting and salvage loops | Normal outputs are worth at least their inputs, but selling still uses the lower merchant rate. Doc 35 defers salvage and never returns full inputs. Monitor value gains from alternate recipes, such as Bark Cordage, during balancing |
| Duplication | Save goods, currency, ownership, and transaction ID together. A repeated confirmation, load, or interrupted trade completes at most once. If a trade cannot complete, change neither side |
| Reward farming | Escort and delivery payments occur once per contract. Abandoning and retaking a contract does not create another payment |
| Stolen-goods laundering | Provenance survives transfers, crafting into a main component, and storage. Repairs and bartering do not clear it |
| Infinite funds | Every source of currency is initial supply or a recorded external inflow with a daily cap. Merchants cannot pay from missing funds |
| Offline progress | Businesses, caravans, restocking, and currency inflows stop offline (decision 7) |

For provenance in crafting, if any input is stolen, mark the output as stolen and retain links to the recorded thefts. This keeps the rule simple.

## 8. First-loop cut list — proposal

| First loop in Valewood | Deferred |
| --- | --- |
| Tallies and barter | Additional currency forms; none are currently needed |
| One general merchant and one herbalist at **Asterisk** | Specialist shops in other regions |
| Fixed explanation of prices, with stock affecting quotes | Full regional trade across all nine regions |
| One local caravan between Asterisk and a nearby Valewood settlement, as in doc 23 | Player-owned caravans, interregional routes, paid carriages |
| One optional local escort | Large escort contracts |
| Refusal of known stolen goods; optional simple return of goods | Fences and caravan robbery, which follow the later banditry stage |
| Seasonal food adjustments | Businesses, craft-house automation, colony treasuries |

On a phone, show both sides as a list, with **Buy**, **Sell**, and quantity buttons at least 48dp. On Xbox, use D-pad to select, **A** to choose, and **B** to cancel. Always show the total, who will carry the goods, and the resulting load before confirmation. Build trade counters and tokens from Roblox primitives.

## 9. Open questions for the owner

1. ~~Should the game use tallies as a single currency, and should currency have no carrying weight?~~ Resolved by decision 34: tallies plus barter.
2. Should the Lost Wanderer start with 10 tallies or start with nothing and rely on barter?
3. ~~Is the proposed external currency inflow acceptable, or should the world use only its initial supply?~~ Resolved by decision 34: a steady capped inflow, paired with tally sinks.
4. Are the suggested price margins and modest regional trade profits suitable?
5. ~~Should one relative fine unit equal 5 tallies?~~ Resolved by decision 39: yes, and non-money penalties stay.
