# 18 — Light survival: food, camping, fatigue, and lasting wounds

**Target file:** `docs/research/18-light-survival-camping-wounds.md`
**Scope:** System Lands (RBX) only.
**Status:** Research and proposals. Not canon; requires lead review and owner approval.

This report extends the preparation and rest steps in [09 — Small-party adventuring core loop](09-party-adventuring-core-loop.md). Combat damage is a separate topic; this report covers what happens to a character after receiving damage. Companion deaths, carry weight, and weather are also outside its scope except where they touch these rules. This report defines the physical wounds referred to by the companion loss rules in [15 — Companions](15-companions-recruitment-relationships.md).

**Verified facts** carry source links and were read on 2026-12-28. Community wikis may lag behind current game versions. Everything proposed for System Lands is a **proposal**, including all balancing values. Reference games are inspiration only.

## 1. Reference comparison — verified facts

| Game | Food | Rest and camp | Wounds and treatment |
| --- | --- | --- | --- |
| *Kenshi* | Characters automatically eat from their own or squad members' inventories. Food does not spoil. Malnutrition lowers stats. | Characters recover in portable camp beds or faster in beds; hunger falls more slowly while sleeping. | An unbandaged wound does not heal. Bandages stabilize wounds; splints temporarily support damaged limbs. Beds heal faster than camp beds. A carried character can be placed in a bed. Severely damaged limbs can be lost permanently unless replaced. |
| *Wartales* | Each rest consumes food for human and animal companions; insufficient food reduces happiness. A Cooking Pot reduces consumption. | Resting restores Fatigue and advances time by 8 in-game hours. Camping gear assigns companions to cooking, training, and production. Armor must be repaired after each battle. | Low Health at the end of a battle can leave an injury. Injuries reduce abilities and can be treated with medicine, by paying an apothecary, or at camp. |
| *Valheim* | Food is optional preparation: up to three different foods raise Health, Stamina, or Eitr temporarily. There is no starvation. Cooking requires a cooking station over a lit fire. | Sitting near a fire or sheltering in a fire's warmth while no enemies are nearby gives Resting; after 20 uninterrupted seconds the player becomes Rested. Comfort changes its duration. Campfires need wood fuel. | Not the focus of this comparison. |

Sources: [Kenshi Food](https://kenshi.wiki/food), [Kenshi Guide to Health](https://kenshi.wiki/guide-to-health), [Kenshi Medical Items](https://kenshi.wiki/medical-items), [Kenshi Bed](https://kenshi.wiki/bed), [Kenshi Strength](https://kenshi.wiki/strength), [Wartales Camp](https://wartales.fandom.com/wiki/Camp), [Wartales Camping](https://game.wiki/wartales/camping), [Wartales Armor](https://game.wiki/wartales/armor), [Wartales Injuries](https://wartales.fandom.com/wiki/Injuries), [Valheim Food](https://valheim.weirdgloop.org/w/Food), [Valheim Cooking Station](https://valheim.weirdgloop.org/w/Cooking_Station), [Valheim Resting](https://valheim.weirdgloop.org/w/Resting), [Valheim Comfort](https://valheim.weirdgloop.org/w/Comfort), [Valheim Campfire](https://valheim.weirdgloop.org/w/Campfire).

Additional verified details:
- In Kenshi, carrying another character adds to the carrier's encumbrance. [Kenshi Strength](https://kenshi.wiki/strength)
- Wartales companions can take part in confessions that include choices affecting friendship. [Wartales Confessions](https://wartales.fandom.com/wiki/Confessions)
- Sleeping in a Valheim bed skips to the next morning, and crafting stations continue processing during the fast-forward. [Valheim Bed](https://valheim.weirdgloop.org/w/Bed)

**Opinion:** keep Valheim's prepared meals as a positive choice before an outing, and keep the existing System Lands need to eat. Use Kenshi-style automatic eating and simple camp routines, but do not copy Kenshi's dismemberment or Wartales' constant equipment upkeep.

## 2. Food model (Q1) — proposal

Food and medicine remain physical items in individual inventories. There is no thirst. Keep Health and Fatigue separate ([05 §1](05-original-system-lands-audit.md)). Use the prototype baselines in [05 §3](05-original-system-lands-audit.md#3-runtime-registry-prototype-baselines): satiety 0–100, 100 Food Value per day, 1,200 simulation seconds per day; hungry below 50, starving below 15, auto-eat below 60. At that rate, a full day of food lasts 20 minutes of unpaused play at normal speed. Paused time consumes nothing.

**Eating order:**
1. When a character falls below 60 satiety outside combat, they eat from their own inventory.
2. If they have no permitted food, a nearby companion walks over and hands over one item. The recipient then eats it. Reserve the item first so two characters cannot take the same one.
3. At camp, a character can take food from a camp bundle that was placed there, or from a designated settlement food store.
4. If nobody nearby has food, show one warning. Do not draw food from distant storage.

Automatic eating prefers the oldest food that is close to becoming stale, then ordinary food. Within that group, choose the largest item that fits the character's missing satiety; if none fits, choose the smallest available item. Never split one item into fractions. Limit wasted satiety by offering mostly small portions: the prototype berry has Food Value 10 ([05 §3](05-original-system-lands-audit.md#3-runtime-registry-prototype-baselines)). If a food item exceeds the remaining satiety, the excess is lost; show this before a manual meal.

In combat, food does not automatically restore Health. A character may eat manually if out of immediate danger, but the default is to wait until combat ends. Starving characters still do not die: at zero satiety they become weak, as described below.

| Food | Proposed use |
| --- | --- |
| Raw forage, such as berries | Safe to eat immediately; small Food Value; available along the way |
| Raw ingredients that need cooking | Cannot be auto-eaten. A starving character may eat only those marked as edible in an emergency; the player must confirm |
| Cooked meal | Preserves the ingredients' total Food Value and adds a temporary **Well Fed** benefit |
| Preserved food (later) | Drying or smoking turns ingredients into travel food that lasts longer, with no bonus |

The Well Fed benefit lasts until the character's next full sleep, and cooking two meals does not stack a second copy. Proposed benefit: travel Fatigue builds 15% more slowly. This gives food a preparation choice without making uncooked food useless.

**Freshness:** Path of the Bushcraft already has a **Dry Store** perk, under which gathered food spoils slower ([01 §11.5](01-unified-path-system.md#115-profession--path-of-the-bushcraft-basic-profession-path)). Use only the simple rule below, so the signed-off perk remains meaningful.
- Use three states: **Fresh**, **Stale**, and **Spoiled**. Perishable food becomes Stale after 3 simulation days and Spoiled after 5. Stale food gives three quarters of its Food Value, rounded down. Spoiled food cannot be eaten and can be discarded.
- Store freshness as a day value per stack, and merge stacks only when their freshness matches.
- Preserved food remains fresh for a proposed 15 days.
- Dry Store applies to food gathered by the character who has it. Its exact amount remains tunable.

**Supply display:** one indicator, "Food: about 2 days", sums all food carried by the travelling party and divides total Food Value by 100 per character per day. Base this number only on carried food so it is easy to predict; show each character's current satiety when the indicator is expanded. Show a separate marker next to any character who carries no food. Expanding the indicator lists each holder. It is a display aggregate, never a shared inventory.

## 3. Fatigue model (Q3) — proposal

Use Fatigue from 0 (fresh) to 100 (exhausted), separate from Health. Travel and combat use the same Fatigue meter; do not add a second stamina meter.

| Activity | Proposed change |
| --- | --- |
| Walking on a road | +1 Fatigue per 30 simulation seconds |
| Walking off-road or through a ford | Same rate multiplied by 1.25 |
| Carrying a heavy load | Additional +50% to the travel rate when near carry capacity |
| Combat attack, block, or dodge | Small cost per action: proposed 1 for a light attack or blocked hit, 2 for a heavy attack, and 3 for a dodge |
| Short rest of about 20 seconds outside combat | Recover up to 10 Fatigue; no food required; available again after 2 minutes of simulation time |
| Sleep at a basic camp | Recover 60 Fatigue |
| Sleep at a sheltered camp after a cooked meal | Recover 80 Fatigue |
| Rest at a rented or friendly bed in a settlement | Clear all Fatigue |

Travel on known roads costs less Fatigue for a party with the **Wayfinder** completion perk, and **Lone Focus** improves Fatigue efficiency while alone, as already defined in [01](01-unified-path-system.md). Well Fed and these perks should be combined under existing bonus rules; do not create new stats.

| Fatigue | Label | Effect |
| --- | --- | --- |
| 0–49 | Fresh | None |
| 50–74 | Tired | Movement 5% slower; a quiet portrait icon |
| 75–89 | Weary | Movement 15% slower; heavy attacks and dodges recover more slowly |
| 90–100 | Exhausted | Movement 25% slower; cannot sprint or use heavy attacks; normal attacks and walking remain possible |

Hunger adds soft effects: **Hungry** makes travel Fatigue build 25% faster. **Starving** prevents clearing Fatigue completely during sleep, leaving at least 25, and prevents natural Health recovery. Neither causes a sudden collapse or death. Fatigue never prevents walking away from danger.

At the proposed road rate, 20 minutes of continuous road walking adds 40 Fatigue, before combat and off-road travel. A typical short phone outing can therefore include several places before needing a camp.

## 4. Camp setup and breaking camp (Q2) — proposal

1. **Choose a site.** Select **Make camp** while outside combat. Show a footprint preview on connected, traversable ground. Refuse water, blocked tiles, occupied private property, and sites that would cut off passage.
2. **Read safety.** The preview labels the site **Quiet**, **Exposed**, or **Dangerous**, based only on what the party knows: nearby threats already seen or heard, roads, and shelter from terrain. Trailwise characters can improve the prompt by pointing out nearby suitable ground, without revealing undiscovered cells or hidden enemies.
3. **Gather and set up.** Characters walk to the site. The camp uses a reusable bedroll set carried by one character. Setting it out takes a few seconds. Without bedrolls, the party can still make a rough camp with reduced recovery.
4. **Light a fire, optionally.** One wood from a member's inventory lights a simple fire. Reserve it before lighting; burning consumes it. A cold camp is less noticeable but cannot cook.
5. **Cook and treat.** The cook reserves ingredients from nearby members, receives them by physical handover, and cooks a batch. Put finished meals into the cook's inventory, then distribute them by handover. Another member treats wounds. Cancelling before cooking commits releases reservations and leaves already moved ingredients where they are. A committed cooking cycle consumes its inputs once.
6. **Choose rest.** Offer **Short rest** or **Sleep until morning**. Show expected recovery, food use, and medicine before confirming.
7. **Sleep.** Simulation time advances, including hunger, healing, and freshness. Companions eat automatically if needed. Allow at most one camp conversation per night.
8. **Break camp.** One action extinguishes the fire, collects remaining camp goods into individual inventories, and packs the bedrolls. If something does not fit, show it and let the player choose what to leave. Leave only a harmless cold fire ring. Items left behind follow ground-pile rules: at most 4 distinct stacks per pile.

**Interruptions:** if a hostile group approaches while the party rests, wake the party and return to normal time. Keep all recovery already completed for the rested portion. The party can fight, retreat, or rest again. Do not interrupt every night: use no interruptions at Quiet sites in the opening area, and at most one interruption per camp elsewhere. Use saved seeded RNG.

| Travelling camp | Permanent settlement |
| --- | --- |
| Set up and removed during travel | Founded deliberately and remains in the world |
| Reusable bedrolls and temporary fire | Built structures with hauled materials |
| No residents, storage network, or territory | Housing, residents, storage, and work |
| Available from the start, including solo | Optional later play style |

Building a Primitive Shelter (prototype: 4 wood, 2 fiber) can improve recovery at a place, but it does not by itself found a settlement. Founding one requires a separate confirmation.

## 5. Wounds and treatment (Q4) — proposal

Keep Health as the immediate combat resource. Wounds are persistent conditions recorded after combat or when a character is downed. Show wounds with a sling, simple bandage, limp, or portrait icon; no blood detail or dismemberment.

| Severity | How it occurs (proposal) | Effect | Treatment | Healing time |
| --- | --- | --- | --- | --- |
| **Bruise** | End a fight at or below half Health, or receive a heavy but non-downing hit | None, or a small dialogue mention | None needed | One short rest or one sleep |
| **Sprain or cut** | End a fight below one quarter Health, or be downed and revived during the fight | Slightly slower movement or attacks, depending on one of two labels: **Sore leg** or **Sore arm** | One bandage reduces the penalty immediately | Half a simulation day if treated; one day untreated |
| **Serious wound** | Whole party defeated, or a character ends the fight downed | Cannot sprint; attacks and heavy work 20% slower | One bandage plus one herbal poultice; otherwise heals more slowly | Treated: two sleeps. Untreated: three sleeps, and the character moves more slowly while travelling |
| **Lasting injury** | Possible in every setting after a serious wound, from the first loop on, except in the exempt first tutorial fight (decision 12) | A non-graphic condition such as a stiff shoulder | Medicine fully heals it; repeated healer visits also reduce it; a wearable brace lessens its penalty (decision 31) | Reduced by treatment and fully healed by medicine; never removes the character from play |

- From the first loop, keep **at most one ordinary wound** and, separately, **at most one lasting injury** per character in every setting. Lasting injuries always exist (decision 12 in [vision §5](../vision.md#5-decisions--owner-2026-12-28)); chances are proposed in [34 §6](34-stats-combat-formulas-balance.md). A new ordinary wound of higher severity replaces the lower one; the same or lower severity does not stack.
- The first loop uses recoverable defeat: a downed companion can be revived by an adjacent ally, and otherwise recovers wounded after the fight ([09](09-party-adventuring-core-loop.md)). Reviving gets the character back up with low Health; it does not erase the wound.
- A companion can help a seriously wounded character travel. Helping slows both characters slightly. The wounded character keeps their own inventory.
- If no medicine remains, a character can rest and recover naturally. Medicine shortens recovery; it is never required to continue.
- Treatment consumes one physical item from the treater once the action completes. An interrupted treatment before completion releases the reservation.
- Basic bandages: 2 fiber make 1 bandage. Herbal poultices: 1 bandage and 1 herb. These recipes are proposals.
- Lasting injuries can be fully healed by medicine. Repeated healer visits also reduce them, and a brace lessens their penalty while worn; a brace does not cure them (decision 31 in [vision §5](../vision.md#5-decisions--owner-2026-12-28)). A character with one can still take support, crafting, or settlement roles. If the chosen setting can cause death, follow the separately chosen defeat rules and warn the player beforehand.
- Fatigue does not create wounds, and eating does not directly remove them.

## 6. Default automation, settings, and controls (Q5) — proposal

| Automatic by default | Player decides |
| --- | --- |
| Companions eat their own food and hand food to nearby hungry members | Which items are reserved and never auto-eaten |
| After combat, the nearest carrier treats the most serious wound if medicine exists | Whether to save the last medicine; default reserve is one bandage for emergencies, used automatically only for a serious wound |
| Companions help set up and pack a camp the player starts | Where and when to camp |
| At camp, one assigned cook prepares a meal if a fire is lit and ingredients exist | Whether to light a fire |
| Camp members distribute cooked meals evenly by physical handover | Sleeping, founding a settlement, and eating reserved food |

Foraging remains a player-directed activity. Companions do not take food belonging to NPCs or open another person's storage.

**Settings:**
- **Relaxed:** hunger falls at half speed; Fatigue builds at half speed; ordinary wounds are limited to bruises and disappear after one sleep. Lasting injuries still exist: when the conditions for a serious wound are met, roll at half the usual chance, and the injury's penalties are halved.
- **Standard (default):** the rules above.
- **Demanding (later):** full freshness tracking, with lasting injuries as in every setting.
- **Accessibility:** disable hunger independently; show expanded text instead of relying on icons; reduce timing pressure by allowing camp menus to pause in solo play; allow all camp actions to be completed with a single confirmation.

**Phone:** show a small icon on a portrait when a character is hungry, tired, or wounded. Tapping the party supply indicator opens Supplies. Use one **Camp** button that changes to the next likely action, while a long-press opens all camp actions.

**Xbox:** use the same party bar. D-pad or left stick moves focus, A confirms, and B goes back. Camp actions appear in a short list; never require a timing-based button press to light a fire or cook.

Warn once when food drops below one day, once when a character becomes starving, and once when a character becomes weary. Group party-wide warnings into one message. Do not pause direct-control combat with a survival pop-up.

## 7. Paths and proficiencies (Q6) — proposal

Basic survival actions are available to everyone, including solo players. Paths make them better without being required.

| Path or proficiency | Connection |
| --- | --- |
| Path of the Trailwise | Existing discovery and Observation progress continues unchanged. Wayfinder affects road travel Fatigue as written. Do not add new unlock conditions to this Path without approval. |
| Path of the Bushcraft | Existing steps come from successful gathering, foraging, and campcraft. A first successful camp at a new site can count as campcraft; repeatedly setting up and removing the same camp is trivial and gives nothing. |
| Cooking | Successful cooking gives Cooking practice to the character who cooked, once per cooking cycle. Later, combining Cooking with other activities may open a Cook Profession Path through the existing rules. |
| Herbalism | Identifying and gathering herbs, and successfully preparing herbal poultices, give Herbalism practice under existing limits. A later Healer Profession Path must follow the same Profession Path rules. |

Only active Paths earn steps. Dormant Paths gain nothing. Automatic actions by a companion count only for that companion, once, under the existing difficulty and repetition limits ([01 §4.1](01-unified-path-system.md#41-steps)). Any new Path or reward needs owner approval.

## 8. First-loop cut list — proposal

| First loop | Deferred |
| --- | --- |
| Raw berries and one cooked meal; Well Fed benefit | Preserved food and many recipes |
| Automatic eating and nearby food handovers | Detailed food preferences per character |
| Simple three-state freshness, supporting Dry Store | Different spoilage rates for each food type and advanced storage |
| Reusable travelling camp, fire, cook, short rest, and sleep | Weather effects on camp and multiple camp upgrades |
| Four Fatigue bands and soft hunger effects | Additional food effects tied to weather |
| Bruise, sprain or cut, serious wound, and lasting injuries; bandage and herbal poultice | Harsh world settings |
| Default automation, Relaxed setting, and phone and Xbox warnings | Settlement-wide food management |

All camp objects can be built from Roblox primitive blocks, cylinders, and wedges. No survival benefit requires Robux.
