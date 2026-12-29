# 35 — Items, crafting, and recipe catalog

**Target file:** `docs/research/35-items-crafting-recipe-catalog.md`
**Scope:** System Lands (RBX) only.
**Status:** **This entire report is a proposal pending owner sign-off.** Every new name, rule, item, recipe, and number below is a tunable proposal. Owner decisions in [vision §5](../vision.md#5-decisions--owner-2026-12-28) and [01](01-unified-path-system.md) take precedence.

**Boundary.** Prices and trade belong to the [economy report](36-economy-and-trade.md) (36), food spoilage to [18](18-light-survival-camping-wounds.md), business production to [14](14-craft-houses-merchant-guilds.md), and creature drops to [28](28-creatures-ecosystems-taming.md). The [atlas](31-frontier-continent-region-atlas.md) (31), [lore bible](32-lore-bible-history-timeline.md) (32), [magic report](33-runes-rituals-magic-system.md) (33), and [combat formulas](34-stats-combat-formulas-balance.md) (34) are used as research proposals.

## 1. Reference comparison — verified facts

Sources read on 2026-12-28.

| Reference | Verified fact | Opinion: use in System Lands |
| --- | --- | --- |
| *RuneScape: Dragonwilds* | Higher pickaxes mine faster and reach tougher resources. Artisan crafts resources, armor, weapons, and tools at several stations ([Mining](https://dragonwilds.runescape.wiki/w/Mining), [Artisan](https://dragonwilds.runescape.wiki/w/Artisan)) | Keep hand gathering sufficient for the opening; use better tools for speed and later metal ores |
| *Valheim* | Some items are crafted from inventory; most need a station such as a workbench or forge. Upgrades can require a higher station level ([Crafting](https://valheim.wiki/w/Crafting)) | Give each station a clear role and avoid long upgrade chains |
| *Minecraft* | Small recipes fit the inventory grid, while crafting tables support larger ones; some recipes are shapeless ([Crafting](https://minecraft.wiki/w/Crafting)) | Use a recipe list with visible inputs, without arranging ingredients in a grid on a phone |
| *Kenshi* | Production chains pass materials between stations, such as iron refined into plates. Armor quality depends on the relevant smithing skill ([Crafting](https://kenshi.wiki/crafting), [Iron Plates](https://kenshi.wiki/iron-plates)) | Keep physical hauling and short processing chains |
| *RimWorld* | Bills specify allowed ingredients and require suitable workers. Quality is determined when crafting finishes and depends on skill ([Bills](https://rimworldwiki.com/wiki/Bills), [Quality](https://rimworldwiki.com/wiki/Quality)) | Let later bills list allowed substitutes; keep first-loop quality predictable |

## 2. Materials by regional supply tier (Q1) — proposal

The atlas (31) defines **danger bands**, not material tiers. Propose four **supply tiers** that follow its suggested visiting order. These are content groupings only. Regions remain reachable through soft gates, and common wood, stone, and fiber exist in several regions or can be traded. No supply tier is a character level. Danger bands and supply tiers are separate scales. Neither is a Path Tier or a hard gate (decision 9). Call these categories supply tiers, never region tiers.

All animal materials come from the once-only drops in [28](28-creatures-ecosystems-taming.md). Taking an owned animal or farm product without permission remains stealing ([13](13-banditry-crime-notoriety.md)).

| Supply tier and regions | Raw material | Physical source |
| --- | --- | --- |
| **1: Valewood** | Wood | Trees; the clearable Fallen Tree. Ordinary branch piles near the Awakening Clearing also provide wood |
| 1 | Stone, fiber, berries | Stone Deposits, Fiber Plants, Berry Bushes |
| 1 | Field herb | Unowned herb patches along Valewood streams and clearings |
| 1 | Hide, thick hide, fang, shed horn, feather, coarse fiber, raw meat, wool | Creature drops or gathered wool listed in doc 28 |
| 1 | Raw fish | Valewood streams and coast, using a fishing rod or buying from a fisher |
| **2: Southmere, Hollenreach, Weylmere Fens** | Grain, salt, flax | Southmere farms, tidal salt pans, and flax fields; grain also grows in Hollenreach |
| 2 | Wool, iron ore | Hollenreach farms and small iron deposits; wool is the same item as Valewood wool |
| 2 | Reeds, clay, marsh herb, peat | Weylmere reed beds, clay banks, herb patches, and peat islands |
| **3: Veskarrow Heights, Orvane Barrens** | Copper ore, iron ore, conifer wood, mountain herb | Veskarrow veins, forests, and slopes |
| 3 | Copper ore, salt, ochre, hardy fiber, spring food | Orvane deposits, dry salt flats, mineral banks, scrub, and springs |
| **4: Sennavar Plateau, Kestrow Reach, Merrowen Coast** | Pale stone, highland herb, resonant fragment | Sennavar bedrock, grassland herbs, and loose mineral fragments near the plateau's edges |
| 4 | Resin, fur, cold lichen | Kestrow trees, hunted animals, and tundra |
| 4 | Shell, dye plant, hardy wood, black rock | Merrowen beaches, grassland, groves, and its rare volcanic headland |

- Retain the prototype node amounts in [05 §3](05-original-system-lands-audit.md#3-runtime-registry-prototype-baselines): Berry Bush and Fiber Plant **8** each, Tree and Stone Deposit **6** each, Fallen Tree **4** wood. Propose **4** field herbs per patch.
- Propose that ordinary Valewood berry, fiber, and herb patches recover **2** units per simulation day, up to their starting amount, while unloaded or away from the party. Trees need longer regrowth, proposed as **7** days for a full tree; mineral deposits do not regrow. Save changes as deltas.
- Resonant fragments are optional material for later gear. They are not Essence, and they do not grant Insight. Ancient Forest is not required for any recipe.
- Hollenreach imports wood and can sell or receive iron through trade. A player may buy a later-tier material from a merchant that physically received it.

| Processed material | Made from | Station | Tier |
| --- | --- | --- | --- |
| Leather | 2 hide → 1 leather | Workbench | 1 |
| Charcoal | 2 wood → 1 charcoal | Forge | 2 |
| Linen | 2 flax → 1 linen | Workbench | 2 |
| Wool cloth | 2 wool → 1 wool cloth | Workbench | 2 |
| Iron ingot | 2 iron ore + 1 charcoal → 1 iron ingot | Forge | 2 |
| Copper ingot | 2 copper ore + 1 charcoal → 1 copper ingot | Forge | 3 |
| Fired brick | 2 clay + 1 peat → 2 fired brick | Kiln | 2 |
| Resonant plate | 1 resonant fragment + 1 iron ingot → 1 resonant plate | Forge | 4 |

## 3. Tools (Q2) — proposal

Primitive harvesting by hand remains possible for wood, stone, fiber, berries, and herbs, consistent with [05 §3](05-original-system-lands-audit.md#3-runtime-registry-prototype-baselines). A hand harvest takes a proposed **4 seconds**. Tools reduce time without increasing the node's total contents.

| Tool | Use | Proficiency practiced |
| --- | --- | --- |
| **Stone knife** | Cut fiber; prepare drops already recorded from creatures; light Cut weapon | Bushcraft when gathering; Beast Dismantle when preparing a recorded drop; Daggers in combat |
| **Axe** | Cut trees and clear fallen trees | Axes only when actually using the axe |
| **Pick** | Gather stone and, at the required tier, metal ore | Mining (decision 38) |
| **Hammer** | Build and repair stations and structures; not required for the Primitive Shelter | Construction or Carpentry, according to the work |
| **Fishing rod** | Catch fish at a known shore or bank | Fishing (decision 38) |
| **Forager's sickle** | Gather fiber and herbs faster | Bushcraft or Herbalism |

| Tool tier | Materials | Durability | Gathering time | Access |
| --- | --- | --- | --- | --- |
| **1: Stone** | Wood, stone, lashings | 40 | 3 seconds | First loop; wood, stone, plants |
| **2: Ironbound** | Wood, iron | 70 | 2.5 seconds | Tier 1 resources and deeper ore veins |
| **3: Forged** | Copper-bound iron fittings and conifer or hardy wood | 100 | 2 seconds | All listed ores |
| **4: Resonant** | Iron and resonant material | 130 | 1.5 seconds | Same ores as tier 3; optional durability and speed |

To avoid a circular requirement, set ore access as follows: a **tier 1 pick** can mine iron ore from Hollenreach's exposed deposits, slowly. A **tier 2 or better pick** is needed for the deeper copper and iron veins in Veskarrow Heights and Orvane Barrens and for Sennavar's older mineral faces. Surface resonant fragments can be collected by hand. Traders also carry ore.

Tool proficiency does not come from building a Path; Paths grant perks, recipes, or techniques under [01 §7.3](01-unified-path-system.md#73-proficiencies). Proficiency levels 3, 6, and 10 provide optional quality improvements below. A tool can be used at proficiency 1. Higher proficiency also shortens work by a proposed **2% per level above 1**, capped at **18%**; combine such speed bonuses under the existing additive cap.

## 4. Gear tiers (Q3) — proposal

Use the gear bands and damage types proposed in doc 34. Each character has **main hand**, **off hand**, **body**, and **outer clothing** slots. A bow or staff uses both hands. Values below are for standard quality.

| Gear tier | Weapon base damage | Body armor | Off-hand shield | Main materials | Main proficiency |
| --- | --- | --- | --- | --- | --- |
| 1 | 8–10 | 0–6 | +4 Armor | Wood, stone, hide, fiber | Carpentry, Stoneworking, Leatherworking |
| 2 | 11–13 | 8–14 | +6 Armor | Iron, leather, linen | Smithing |
| 3 | 14–16 | 16–22 | +8 Armor | Iron, copper fittings, thick hide | Smithing, Leatherworking |
| 4 | 17–19 | 24–30 | +10 Armor | Resonant plate, leather | Smithing, with optional Runewright knowledge |

- STR governs axes, hammers, spears, wooden stakes, and swords. DEX governs daggers, bows, and accuracy. Staves use the caster's INT and do not grant a new affinity; any staff gives no damage bonus in the first loop.
- The body armor values are base values. Total Armor = body + shield + quality bonuses (§7), then capped at **40**.
- Outer clothing gives **0 Armor** and a small travel benefit. A fiber rain cape or wool cloak reduces extra off-road travel Fatigue caused by weather by **half**. It is optional; doc 29 does not require seasonal clothing.
- Do not set character-level or stat requirements on gear. A character may use any gear they can carry.
- Crossbows remain an open question in doc 05; defer them.
- Inscriptions follow doc 33: one Rune per item at first, **1 stone**, **6 Mana**, **2 Fatigue**, and **6 seconds**. Gear adds no additional inscription capacity.

## 5. Workstations (Q4) — proposal

| Workstation | Builds with | Makes | Placement | Availability |
| --- | --- | --- | --- | --- |
| **Hands / ground** | Nothing | Prototype hand recipes, bandages, teaching tablets, camp workbench | Anywhere the worker can stand | First loop |
| **Camp workbench** | 3 wood + 2 fiber | Tools, band-1 weapons and armor, leather, bedrolls, brace | Travelling camp, Asterisk rented space with permission, or owned settlement | First loop |
| **Campfire** | 1 wood per lighting | Cooked meals | Camp, under doc 18 | First loop |
| **Existing Asterisk workbench** | Already present | Same recipes as camp workbench; free basic personal crafting in the first loop (decision 33); the rental business comes later | Asterisk Guild Outpost | First loop |
| **Forge** | 6 stone + 4 wood + 2 iron ingots | Charcoal, ingots, metal gear and tools | Existing NPC smithies; later rented premises or owned settlement | Deferred |
| **Kiln** | 6 clay + 2 stone | Fired brick and clay containers | Southmere or Weylmere workshops; rented premises; settlements | Deferred |
| **Loom** | 4 wood + 2 lashings | Speeds up linen and wool cloth production | Workshops and settlements | Deferred; optional |

Use an existing NPC forge for the player's first metalwork, so building a personal forge is not required before obtaining iron. The personal forge recipe above therefore does not block entry to metalworking.

Place stations on traversable ground without cutting required paths, and respect ownership. A camp workbench can be packed by picking it up as one physical item when no job is active. Permanent stations remain world objects. Use Asterisk's station or a camp station; founding a settlement is never required. Later craft houses use the same stations and bills in [14](14-craft-houses-merchant-guilds.md).

## 6. First-loop recipes (Q5) — proposal

Quantities are one unit unless shown. All listed recipes are available at proficiency **1**, except where noted. Hand recipes can also use a workbench. **(P)** marks an original prototype recipe or structure from [05 §3](05-original-system-lands-audit.md#3-runtime-registry-prototype-baselines).

| Output | Inputs | Station | Proficiency | Result or notes |
| --- | --- | --- | --- | --- |
| **Sharpened stone** (P) | 1 stone | Hands | Stoneworking | 1 component |
| **Lashings** (P) | 2 fiber | Hands | Bushcraft | 1 component |
| **Stone knife** (P) | 1 sharpened stone + 1 lashings + 1 wood | Hands | Stoneworking | Cut damage 10 |
| **Wooden stake** (P) | 2 wood + 1 fiber | Workbench | Carpentry | Pierce damage 10 |
| **Camp workbench** | 3 wood + 2 fiber | Hands | Construction | Creates a workstation; building it can unlock Path of the Builder |
| **Bark Cordage** | 2 wood | Hands | Bushcraft | 2 lashings; only after the Path of the Bushcraft Tier II recipe ([01 §11.5](01-unified-path-system.md#115-profession--path-of-the-bushcraft-basic-profession-path)) |
| **Stone axe** | 1 sharpened stone + 1 lashings + 2 wood | Workbench | Stoneworking | Tier 1 axe; also a Cut weapon, damage 9 |
| **Stone pick** | 1 sharpened stone + 1 lashings + 2 wood | Workbench | Stoneworking | Tier 1 pick |
| **Wooden hammer** | 2 wood + 1 lashings | Workbench | Carpentry | Building and repair tool; Blunt damage 8 |
| **Simple bow** | 2 wood + 2 fiber | Workbench | Carpentry | Pierce damage 9 |
| **Arrows** | 1 wood + 1 sharpened stone | Hands | Carpentry | 5 arrows; recoverable only as recorded physical arrows |
| **Wooden shield** | 3 wood + 1 lashings | Workbench | Carpentry | +4 Armor; Shields/Block |
| **Walking staff** | 2 wood + 1 fiber | Hands | Carpentry | Casting focus with no bonus; Blunt damage 8 if used to strike |
| **Hide vest** | 2 leather + 1 fiber | Workbench | Leatherworking | Body armor 6 |
| **Fiber wrap** | 4 fiber | Hands | Tailoring | Body armor 2; possible before hunting |
| **Fiber rain cape** | 3 fiber + 1 lashings | Hands | Tailoring | Optional outer clothing |
| **Leather** | 2 hide | Workbench | Leatherworking | 1 processed material |
| **Bandage** | 2 fiber | Hands | Bushcraft | 1 bandage, preserving [18 §5](18-light-survival-camping-wounds.md#5-wounds-and-treatment-q4--proposal) |
| **Herbal poultice** | 1 bandage + 1 field herb | Hands | Herbalism | 1 poultice; marsh and other regional medicinal herbs can substitute later |
| **Brace** | 1 wood + 2 fiber | Hands | Carpentry | Lessens a lasting injury's penalty while worn (decision 31); does not cure it |
| **Bedroll set** | 1 hide + 3 fiber | Hands | Tailoring | Reusable camp bedroll; Asterisk can also sell one |
| **Fishing rod** | 1 wood + 2 fiber | Hands | Fishing | Tier 1 fishing tool |
| **Torch** | 1 wood + 1 fiber | Hands | Bushcraft | Light for 3 minutes of simulation time; steadies light, no flashing |
| **Roasted trail meal** | 1 raw meat or 1 raw fish + 2 berries, or 6 berries alone | Campfire | Cooking | 1 meal; preserves total Food Value under doc 18 |
| **Teaching tablet** | 1 wood + knowledge of the Rune | Hands | Inscription if learned; otherwise none | 1 physical tablet recording one known Rune, per doc 33 |
| **Storage crate** | 4 wood + 2 lashings | Workbench | Construction | Separate physical storage |
| **Primitive Shelter** (P) | 4 wood + 2 fiber | Built in place | Construction | Existing shelter; does not found a settlement |
| **Permanent Outpost** (P) | 6 wood + 4 stone + 4 fiber | Built in place | Construction | Existing optional construction; the storage crate is built separately |

- For the trail meal, propose Food Value **30** for raw meat, **25** for raw fish, and retain **10** per berry from doc 05. Thus meat with 2 berries gives **50**, fish with 2 berries gives **45**, and 6 berries give **60**. Cooking stale ingredients preserves their current usable Food Value and does not make spoiled food edible.
- The player need not hunt: fiber wrap, the wooden stake, and berries provide armor, a weapon, and food without animal drops.
- Place unowned wood, stone, fiber, berries, and field herbs near the Awakening Clearing so the first useful items can be made before rescuing Gareth Ashwood.
- Teach the prototype hand recipes at the start. Offer the remaining first-loop recipes when the player first holds one of their main ingredients, or from the Field Guide, so skipping the tutorial loses no recipe.
- Rituals consume their listed materials directly under doc 33; they are not crafting recipes and produce no extra item.

## 7. Quality, durability, and inventory (Q6) — proposal

| Quality | How obtained | Durability multiplier | Other effect |
| --- | --- | --- | --- |
| **Standard** | Default for every crafted item | 1.0 | None |
| **Fine** | Worker chooses to make Fine work; relevant proficiency at least **3** | 1.25 | +1 Armor on armor or shield |
| **Excellent** | Worker chooses to make Excellent work; relevant proficiency at least **6** | 1.5 | +1 Armor on armor or shield; weapon base damage +1 |

Fine work takes **1.25×** time and Excellent work **1.5×** time. Quality is deterministic and shown before crafting. Cap the total armor of any equipped set at **40**, including quality bonuses. Do not reroll quality by saving or trading.

**Durability:** tier 1 durable items have **40**, as in the tool table; later tools follow section 3. For weapons and armor of tiers 2–4, use **70, 100, and 130**. Lose **1** durability per successful gathering action, landed weapon attack, or hit received by armor. At zero, the item becomes **worn**: weapon damage and armor are halved, and gathering tools work at hand speed. It remains in the inventory and can be repaired.

Repair outside combat with **1 wood** for wooden items, **1 stone** for stone tools, or **1** unit of the item's main material otherwise. A repair restores up to **50%** of maximum durability and preserves any Rune and its remaining charges. Repairing does not copy an item.

**Weight and stacks:** preserve prototype weights from [05 §3](05-original-system-lands-audit.md#3-runtime-registry-prototype-baselines):

| Item | Weight |
| --- | --- |
| Berries | 0.05 |
| Fiber | 0.10 |
| Wood | 1.00 |
| Stone | 1.50 |
| Sharpened stone | 1.00 |
| Lashings | 0.20 |
| Stone knife | 0.50 |
| Wooden stake | 0.80 |

The prototype outputs weigh less than some inputs because shaping removes waste; record the difference as a consumed-material loss (discarded waste), without creating extra items. Keep the prototype item weights unchanged. Propose new weights: field herb **0.05**, bandage **0.20**, herbal poultice **0.25**, hide **0.80**, leather **1.20**, raw meat **0.40**, raw fish **0.40**, metal ore **1.50**, metal ingot **2.00**, arrow **0.05**, bow **1.20**, shield **2.50**, body armor **2.00–6.00** by tier, bedroll **2.00**, camp workbench **3.00**.

- Set doc 26's fixed base transport capacity **C = 30 weight units**. Personal capacity = **30 + 2 × K(STR)**, minimum **20**, using K from doc 34. Keep carts and animals at their doc 26 multiples of the base C.
- Use the load bands in [26](26-mounts-caravans-travel-logistics.md). Equipped items still count toward weight.
- Stack up to **20** identical raw or consumable items, or **50** arrows. Durable gear does not stack. Separate stacks by ownership, quality, durability, Rune, and freshness.
- Each character, animal, cart, and container has its own inventory. Transfers between characters require adjacency and physical handover, following [02 §1.1](02-portability-architecture.md#11-inherited-system-lands-invariants).
- Reserve inputs, station, and output capacity before starting. Commit and produce once. Cancelled work follows doc 14. Only successful meaningful work gives practice; hauling gives no construction practice.
- **Salvage:** later, dismantling standard crafted gear outside combat returns at most **half of one** of its primary raw inputs, rounded down, and never returns a Rune. To keep the first loop simple, defer salvage. No recipe may turn an output back into the full inputs.
- Nothing is crafted or repaired while offline (decision 7).

## 8. Catalog format for doc 41 — proposal

Use lowercase stable string IDs with a prefix: `item.sharpened_stone`, `item.stone_knife`, `recipe.stone_knife`, `station.camp_workbench`, and `node.field_herb`. Individual durable items also receive a unique instance ID such as a stored serial string. Renaming displayed text never changes an ID. Retire removed IDs instead of reusing them.

| Field | Meaning | Example |
| --- | --- | --- |
| `id` | Stable string ID | `item.stone_knife` |
| `kind` | Material, tool, weapon, armor, clothing, consumable, station, or structure | `weapon` |
| `name_key` | Reference to display text | `name.stone_knife` |
| `supply_tier` | 1–4 | 1 |
| `weight`, `stack_limit` | Physical weight and stack size | 0.50; 1 |
| `source_ids` | Nodes, creatures, recipes, or other sources | `recipe.stone_knife` |
| `equip_slot` | Slot or none | `main_hand` |
| `combat` | Damage type, base damage, armor, Ward, or none | Cut; 10 |
| `durability` | Maximum durability or none | 40 |
| `food_value` | Food Value or none | none |
| `tags` | Search and substitution tags | `cut`, `cutting_tool` |
| `availability` | First loop or deferred stage | `first_loop` |
| `content_version` | Version of the content definition | 1 |
| `visual_key` | Engine-independent primitive shape description; no asset ID | `primitive.knife` |

A recipe row records `id`, input item IDs and quantities, allowed substitutes, output item IDs and quantities, required station, required tool if any, proficiency and minimum level, required Path recipe if any, work time, and availability. Default work time is **3 seconds** by hand and **5 seconds** at a station; structures retain their construction work. Ownership, theft history, freshness, current durability, quality, and Runes belong to saved item instances, not to the catalog definition. Prices refer to these IDs from doc 36. Do not use the legacy workbook's currency or prices.

On phone, show recipes as a searchable or filtered list with **Can make** first. Tap a recipe to see inputs, who carries them, and the station. On Xbox, move with D-pad, press **A** to select or confirm, and **B** to go back. Show at most three substitution choices at a time. Build all items from Roblox primitives; none require Robux.

## 9. Staged cut list — proposal

| Stage | Content |
| --- | --- |
| **First loop** | Supply tier 1 materials; section 6 recipes except Permanent Outpost; hands, camp workbench, campfire, Asterisk workbench; standard quality and basic durability |
| **Businesses and settlements** | Permanent Outpost and more storage; quality choices; brick and cloth production; salvaging; automated bills |
| **Later regions** | Supply tiers 2–4, forges, kilns, higher tool and gear tiers, resonant gear |
| **Undecided** | Crossbows |

Owner decision 38 adds three new proficiencies: **Inscription** (rune carving), **Mining** (split from Stoneworking) and **Fishing** (split from Bushcraft).

## 10. Open questions for the owner

1. Are four supply tiers suitable, given that the atlas defines danger bands rather than material tiers?
2. Should hand gathering remain available for every basic resource, as proposed here?
3. Should quality be deterministic, and should only standard quality appear in the first loop?
4. Is a base transport capacity of C = 30 weight units suitable?
5. ~~Should Mining and Fishing become separate proficiencies, or remain under Stoneworking and Bushcraft?~~ Resolved by decision 38: Mining and Fishing are separate proficiencies, and Inscription is added.
