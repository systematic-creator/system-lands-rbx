# 34 — Stats, combat formulas, and balance math

> **Decision 62 (owner, 2026-12-28):** Perception (stat ID `PERCEPTION`) is the 12th core stat. Where this document lists 11 stats or derives awareness or Observation checks from WIS, [vision §5](../vision.md#5-decisions--owner-2026-12-28) and the [first-loop spec §3.4](../design/first-loop-spec.md#34-character-stats-proficiencies-and-skills) now govern: the 12 stats are STR, DEX, CON, WIS, INT, END, CHA, VITALITY, AGILITY, REFLEX, WILLPOWER and PERCEPTION, and a person's Perception = K(PERCEPTION) + Observation − 1.

**Target file:** `docs/research/34-stats-combat-formulas-balance.md`
**Scope:** System Lands (RBX) only.
**Status:** **This entire report is a proposal pending owner sign-off.** Every new name, rule, formula value, and number below is a tunable proposal. Owner decisions in [vision §5](../vision.md#5-decisions--owner-2026-12-28) and the v1 Path canon in [01](01-unified-path-system.md) take precedence.

**Boundary.** Path rewards and stat budgets remain in [01](01-unified-path-system.md); tactical orders and AI remain in [10](10-topdown-pause-planning-ux.md), [12](12-npc-party-ai-offscreen-simulation.md), and [20](20-party-tactical-combat.md); treatment remains tied to [18](18-light-survival-camping-wounds.md). Item definitions belong to the [items and crafting report](35-items-crafting-recipe-catalog.md) (35). The [atlas](31-frontier-continent-region-atlas.md) (31), [lore bible](32-lore-bible-history-timeline.md) (32), and [magic report](33-runes-rituals-magic-system.md) (33) are used here as research proposals.

## 1. Reference comparison — verified facts

Sources read on 2026-12-28.

| Reference | Verified fact | Opinion: use in System Lands |
| --- | --- | --- |
| *Pillars of Eternity* | Attacks compare Accuracy with a defense and can miss, graze, hit, or critically hit. The original game's Damage Reduction subtracts from each attack ([Combat](https://pillarsofeternity.fandom.com/wiki/Combat)) | Use only miss, hit, and critical hit. Percentage armor avoids making fast light attacks useless |
| *Divinity: Original Sin 2* | Physical and magical armor separately reduce damage and stop disabling effects of the matching kind ([Physical and Magical Armor](https://divinity.fandom.com/wiki/Physical_and_Magical_Armor_(Original_Sin_2))) | Keep one Health bar and one armor value for easier reading on a phone |
| *Wartales* | Turn-based party combat uses armor that absorbs damage, and Guard reduces damage while armor remains. Companions can suffer injuries that persist after battle ([Combat](https://game.wiki/wartales/combat), [Injuries](https://wartales.fandom.com/wiki/Injuries)) | Adapt the aftermath of injuries to System Lands' real-time combat with tactical pause |
| *Path of Exile* | Armour reduces physical hit damage less effectively against larger hits, and physical damage reduction is capped ([Armour](https://pathofexile.fandom.com/wiki/Armour)) | Use a curve with diminishing returns and a hard cap |
| Roblox documentation | Lower-end devices, especially mobile, have severe memory limits. Roblox advises testing on a baseline device and running expensive work less often than every frame where possible ([Design for performance](https://create.roblox.com/docs/performance-optimization/design), [Improve performance](https://create.roblox.com/docs/performance-optimization/improve)) | Limit active combatants and update status effects on a slower clock. These pages give guidance, not a fixed combatant limit |

## 2. The 11 stats (Q1) — proposal

Use the existing effective value: base + allocated + Path bonus + equipment and temporary modifiers. Path bonuses remain capped at **+5 per stat** across all Paths ([01 §7](01-unified-path-system.md#7-stats-and-proficiencies-plug-in)). Equipment and temporary modifiers of the same stat add together and are limited to **−3 to +3** for these formulas. No gear or formula changes a stored stat, and no new stat is added.

For combat, define **K(x)**: **x − 5** for an effective stat up to 15, and **10 + (x − 15) / 2** above 15. Treat effective stats below 1 as 1. Thus a stat of 5 gives K = 0, 10 gives 5, 15 gives 10, and 25 gives 15.

| Stat | Combat contribution | Other checks |
| --- | --- | --- |
| **STR** | Damage with axes, hammers, spears, wooden stakes, and swords; interruption of enemy heavy attacks | Carrying capacity, forcing or clearing physical obstacles |
| **DEX** | Hit chance for all attacks; critical chance; damage with daggers, bows, and crossbows if added later | Fine crafting, inscription, setting traps |
| **CON** | Part of maximum Health; resistance to slowing, stunning, and lasting injuries | Enduring harsh weather, resisting interruption while crafting |
| **WIS** | Strength of healing; resistance to burning and poison | Observation, Tracking, recognizing dangers |
| **INT** | Magical damage and strength of magical shields; Mana capacity under the magic report (33) | Reading Runes, studying Concord devices, scholarly checks |
| **END** | Reduces Fatigue gained from combat actions | Travel and sustained physical work |
| **CHA** | Extends the duration of support effects given to allies; no direct damage | Persuasion, recruitment conversations, negotiation, prices |
| **VIT (VITALITY)** | Main contributor to maximum Health; natural Health recovery | Recovery during rest |
| **AGI (AGILITY)** | Movement speed and dodge distance; reduces falling damage | Climbing, crossing difficult ground, stealth movement |
| **REF (REFLEX)** | Evades incoming attacks; slightly extends the manual dodge window | Reacting to traps and sudden hazards |
| **WIL (WILLPOWER)** | Resists magical interruption and fear; shortens mental control effects | Resisting intimidation, maintaining concentration |

Derived values:

- **Maximum Health = round(50 + 8 × (5 + K(VIT)) + 2 × (5 + K(CON)))**. A character with all stats at 5 has **100 Health**. Changing maximum Health preserves the current fraction of Health.
- **Mana** keeps the magic report's values: **30 + 3 × INT**, capped at 120, for a character with a Magical Aptitude, and a basic pool of **15** otherwise. Do not apply K to Mana capacity. Use that report's costs, regeneration, and WIS timing as well.
- **Fatigue from combat** = base cost × (1 − 0.02 × K(END)), with the multiplier limited to **0.80–1.20**. Keep fractional Fatigue internally. Keep Fatigue separate from Health, with the bands in [18 §3](18-light-survival-camping-wounds.md#3-fatigue-model-q3--proposal).
- **Movement** = normal speed × (1 + 0.01 × K(AGI)), limited to **90–110%**, before terrain, Fatigue, and wounds. Dodge distance uses the same multiplier.
- **Manual dodge window** = **0.25 seconds + 0.01 × K(REF)**, limited to **0.20–0.35 seconds**.
- **Support duration** = normal duration × (1 + 0.02 × K(CHA)), limited to **90–120%**.
- **Noncombat checks:** use the relevant stat's K, add the relevant proficiency level minus 1, and compare with a proposed difficulty of **0** (routine), **5** (challenging), or **10** (difficult). Prefer visible deterministic outcomes for exploration; do not hide required opening progress behind a failed roll.
- Health, Fatigue, and Mana never convert into one another.

## 3. Damage and armor (Q2) — proposal

**Raw damage** = weapon or spell base × action factor × **(1 + 0.03 × K(governing stat))** × **(1 + additive damage bonuses)** × one permitted capstone multiplier.

- Action factors: **light 1.0**, **heavy 1.5**, **basic ranged 1.0**, **spell 1.0**. Proposed full attack cycles, including recovery: light **1.0 seconds**, heavy **1.8 seconds**, basic bow **1.4 seconds**. Spells keep doc 33's casting times and cooldowns.
- Unarmed base damage is **4**. Use these starting gear bands, with exact items in doc 35:

| Gear band | Typical weapon base | Typical full armor |
| --- | --- | --- |
| 1: Valewood and first loop | 8–10 | 0–10 |
| 2 | 11–13 | 10–20 |
| 3 | 14–16 | 20–30 |
| 4 | 17–19 | 30–40 |

- Additive damage bonuses include Path perks, applicable small titles, and the existing **+15%** flank bonus from [20 §6](20-party-tactical-combat.md#6-enemies-telegraphs-and-terrain-q6--proposal). Count them together toward the existing **+50%** cap for one kind. At most one capstone multiplier per kind applies, and it is at most **×1.25** ([01 §9](01-unified-path-system.md#9-anti-exploit-and-balance-math)). Critical hits are separate outcome rules, not Path multipliers.

| Damage type | Examples | Effective armor |
| --- | --- | --- |
| **Cut** | Stone knives, swords, claws | 100% of Armor |
| **Pierce** | Spears, wooden stakes, arrows | 90% of Armor |
| **Blunt** | Hammers, unarmed strikes, creature charges | 80% of Armor |
| **Heat** | Fire | 75% of Armor + Ward |
| **Flow** | Harmful Water, Earth, and Air effects (and other harmful non-Fire elements; see [50 §5](50-elemental-taxonomy.md)) | 75% of Armor + Ward |

**Armor reduction = A / (A + 40)**, capped at **60%**, where A is effective armor. **Ward** is extra protection against magic on some later armor and creatures; it is **0** on ordinary first-loop gear. Armor does not create a second health bar.

**Final damage = raw × critical factor × (1 − combined reduction) × (1 − block reduction)**. Combined reduction = **1 − (1 − armor reduction) × (1 − defensive bonus)**, capped at **75%**. Defensive bonuses such as Warden's Hold the Line add together up to their existing cap. A weakness may replace a defensive bonus; a proposed weakness increases damage by at most **20%**, and no target has both for the same attack.

Apply damage first to a magical shield, then to Health. Round only the final result to the nearest whole number, with halves upward; a damaging hit deals at least **1**. Then apply damage once per action on the server ([20 §9](20-party-tactical-combat.md#9-roblox-constraints-q8)).

**Magic:** Minor offensive spell base **12**; Lesser **17**; Greater **24**. An area spell deals **75%** to each target after the first and affects at most **4** additional targets. Dawn Thread heals **10 + K(WIS) + 0.5 × K(INT)**, limited to maximum Health. Root Shield absorbs **12 + K(INT)** for **6 seconds**. Side Gust moves an ordinary enemy up to **1 tile** onto a traversable tile and deals no damage. Other costs and affinity rules follow doc 33.

**Heavy-hit interruption:** a heavy attack interrupts an interruptible enemy wind-up if the attacker's K(STR) is at least the target's K(CON) − 3. Never interrupt an attack marked as uninterruptible. This preserves the stronger telegraphs in doc 20.

## 4. Hits, dodges, blocks, and critical hits (Q3) — proposal

- If a direct or simulated attack does not reach its target, or a ranged attack loses line of sight before impact under existing rules, it misses without a roll. Otherwise roll once.
- **Hit chance = 85% + 1.5 percentage points × (K(attacker's DEX) − K(defender's REF)) + 1 percentage point × (weapon proficiency − 1)**. Limit proficiency contribution to **0–9** points. A flanking attack adds **5** points. Clamp the result to **50–95%**. Keep spell hit checks on INT instead of proficiency: replace the proficiency term by **0.5 × K(INT)** points for spells, limited to **0–9**.
- A successful manual dodge avoids the attack entirely. Otherwise use the hit roll; do not roll a second passive dodge.
- A frontal block reduces damage by **50%**, or **70%** with a shield. Side and rear attacks cannot be blocked. Blocking pays the existing Fatigue cost only when it stops a hit.
- **Critical chance = 5% + 0.5 percentage points × K(DEX)**, clamped to **0–20%**. Make the critical roll only after a hit. A critical hit multiplies damage by **1.5**. Status ticks, falls, healing, and shields do not critically hit.
- Healing and shields on allies succeed automatically when range and line of sight are valid.
- Use saved seeded RNG. Direct control, automatic companions, and top-down orders use the same formulas. Proficiency improves accuracy here; it is not granted directly by Paths.

## 5. Status effects (Q4) — proposal

Apply a listed status only on a successful hit that was not blocked. The chance is the listed chance minus **2 percentage points × K(resistance stat)**, clamped to **5–80%**. Show status as a simple icon and a readable label; do not show blood or graphic injury.

| Status | Typical source | Chance and resistance | Duration and effect | Counter |
| --- | --- | --- | --- | --- |
| **Cut** | Cut attacks from Greyroot hounds | 20%; CON | 4 seconds; **1** damage each second | Bandage outside combat; ends when combat ends |
| **Slowed** | Earth binding, snares | 50%; CON | 3 seconds; movement **25%** slower | Side Gust or waiting; can still walk away |
| **Stunned** | Brute heavy attack | 25%; CON | **0.8 seconds**; cannot attack or move | Ends automatically; **4 seconds** of stun immunity afterward |
| **Burning** | Some later Fire skills | 30%; WIS | 3 seconds; **2** Heat damage each second | Water effect or rain on an outdoor target |
| **Poisoned** | Later marsh creatures | 30%; WIS | 6 seconds; **1** damage each second | Herbal poultice outside combat |
| **Shaken** | Later intimidating enemies | 30%; WIL | 3 seconds; **10%** less damage dealt | Ends automatically |

- The same status never stacks. Reapplying it refreshes duration to the new duration only if that duration is longer than the time remaining. At most **3** harmful statuses affect one character; a new one replaces the one with the shortest remaining time.
- Poison and burning ticks cannot reduce a player's or companion's Health below **1**; after reaching 1 they end. This prevents an unseen tick from downing a character. Cut follows the same rule.
- Ticks ignore armor and do not trigger further statuses. Limit simultaneous damage over time to **3 Health per second** per target.
- Stunned, slowed, and movement penalties combine without stopping walking entirely unless stunned. A stunned character recovers without losing a committed cost already spent under doc 20.
- Clear all temporary harmful combat statuses when combat ends or a character is downed. Pause freezes every duration.
- The first loop uses Cut, Slowed, and Stunned. Add Burning with the Fire evolution. Defer Poisoned and Shaken.

## 6. Injuries, falls, and recovery (Q5) — proposal

Owner decision 12 says **lasting injuries always exist**, but medicine can heal them. [18 §5](18-light-survival-camping-wounds.md#5-wounds-and-treatment-q4--proposal) now follows this decision. Keep doc 18's bruise, sprain or cut, and serious wound triggers and treatments.

| Condition | Proposed precise effect |
| --- | --- |
| **Bruise** | No mechanical penalty |
| **Sore leg** | Movement 10% slower; 5% after one bandage |
| **Sore arm** | Attacks 10% slower; 5% after one bandage |
| **Serious wound** | Existing 20% slower attacks and heavy work, and no sprinting |
| **Lasting arm injury** | −2 effective DEX and −2 effective STR, as temporary modifiers |
| **Lasting leg injury** | −2 effective AGI and −2 effective REF, as temporary modifiers |

- **Lasting injury from combat:** after a serious wound is recorded, roll **20% − 1 percentage point × K(CON)**, clamped to **10–25%**. Roll at most once per character per encounter. The opening tutorial's first fight cannot cause a lasting injury.
- Keep one ordinary wound and, separately, at most **one lasting injury** per character. A further lasting-injury result while one exists refreshes nothing and adds no second injury.
- **Falls:** measure height relative to the character's own height until tile size is settled. A fall of up to **2** character-heights does no damage. Above that, damage = maximum Health × **8% × (height − 2)**, capped at **80%** of maximum Health. Reduce this by **2% relative per K(AGI)**, limited to a reduction between 0% and 20%. Armor does not reduce falls.
- A fall causing at least **20%** of maximum Health gives a sore leg; at least **40%** gives a serious wound and rolls for a lasting leg injury. Warn players with visible ledges. Normal walking never causes hidden fall damage.
- **Treatment:** use doc 18's physical medicine. One bandage and one herbal poultice begin treatment of a lasting injury and halve its effective stat penalty immediately. After **2 sleeps** with that treatment, the injury is fully healed. Without medicine, the lasting injury remains, but the character can still travel and take support or crafting roles. Under owner decision 31, repeated healer visits also reduce a lasting injury, and a brace lessens its penalty while worn without curing it, as in doc 18.
- Relaxed also retains lasting injuries, but halves their starting chance and their penalties.
- **Downed:** at 0 Health, a character is downed. An adjacent ally revives them; propose a **2-second** revive to **25%** of maximum Health. If a whole party is defeated, everyone wakes at the last camp or shelter at **30%** Health with the recoverable dropped pack described in [09](09-party-adventuring-core-loop.md). No permanent loss by default.
- **Natural recovery:** no automatic Health recovery during combat. Outside combat, a short rest restores **10%** of maximum Health, and sleep restores **50% + 2% × K(VIT)**, limited to **40–70%**. Starvation prevents this natural recovery under doc 18. Restoring Health does not remove wounds.

## 7. Party scaling (Q6) — proposal

Use the prototype Leadership caps only as a baseline: no Leadership allows the leader only; levels 1–2 allow **3**; 3–4 allow **4**; 5–7 allow **5**; 8 or more allow **6** ([05 §3](05-original-system-lands-audit.md#3-runtime-registry-prototype-baselines)). The owner has not fixed these caps. Under owner decision 32, the player gets Leadership 1 once, when Gareth temporarily joins or at the first permanent recruit, whichever comes first; an Outpost appointment remains another source. Use the cap that was actually granted.

| Human party members | Enemy budget | Example standard Valewood encounter |
| --- | --- | --- |
| 1 | 2 | 1 Greyroot hound, or 1 Mossbell as a harder optional fight |
| 2 | 3 | 2 Greyroot hounds, or 1 Mossbell |
| 3 | 4 | 2 Greyroot hounds and 1 additional ordinary enemy, or 1 Mossbell and 1 Greyroot hound |
| 4 | 5 | 1 Mossbell and 2 Greyroot hounds |
| 5 | 6 | 1 Mossbell and 3 Greyroot hounds |
| 6 | 7 | 2 Mossbells and 1 Greyroot hound |

Count an ordinary Greyroot hound as **1** budget unit and a Mossbell as **2**. A budget is a maximum; use fewer enemies when fewer creatures are present. The opening first fight is always one weak enemy ([24](24-onboarding-phone-xbox.md)).

- A travelling tamed creature has its own creature slot under [28 §5](28-creatures-ecosystems-taming.md#5-party-colony-and-camera-views-q4--proposal). Under owner decision 37, that slot is one shared slot for any travelling tamed creature or bought mount. Add **0.5** budget units only if that creature is set to guard or otherwise fight; only fighting creatures add to encounter difficulty, and the shared slot does not change Leadership limits.
- Fix the encounter when the party approaches and the enemies become visible, before combat. Use nearby existing creatures or NPCs; do not create duplicate animals outside habitat records. If too few exist, start with fewer.
- Do not add enemies when a companion joins mid-fight, and do not increase individual Health or damage mid-fight. Downed or jailed members do not retroactively change an encounter.
- Keep the doc 20 limit of one simultaneous heavy attack against one character in the first loop. Cap active first-loop combat at **3** human party members, **1** creature, and **4** enemies; later cap it at **6** human members, **1** creature, and **6** enemies unless device tests support more. Update status effects every **0.5 seconds**; resolve individual hits when they occur.
- Use the atlas's danger bands as gentle adjustments to enemy values:

| Danger band | Enemy Health factor | Enemy damage factor | Typical atlas areas |
| --- | --- | --- | --- |
| Low | 1.00 | 1.00 | Most of Valewood |
| Moderate | 1.20 | 1.10 | Southmere, Hollenreach, Red Gulch |
| High | 1.40 | 1.20 | Later regions as marked in the atlas |
| Severe | 1.60 | 1.30 | The most dangerous later areas |

These are encounter bands, not character levels or Path Tiers. Do not scale enemies to the player's equipment or stats. Storyteller settings change how often events occur, not these formulas.

**Mounted combat, included from the start (decision 16):** built as a separate mounted phase after on-foot party combat is solid, so it need not block the first playable. Until that phase, riders dismount at their current position when combat starts ([26](26-mounts-caravans-travel-logistics.md)). In the mounted phase, a mounted charge after moving at least **3 tiles** may add **+20%** to one heavy attack, within the same additive damage cap. Mounts have their own Health; damage goes to the intended target only. A downed mount leaves the rider standing beside it without added fall damage, and the mount recovers under existing creature rules.

## 8. Worked examples (Q7) — all values are tunable proposals

**A. New Lost Wanderer.** All stats are 5; spend the 10 free points as **+3 STR, +3 DEX, +2 VIT, +2 CON**. The result is STR 8, DEX 8, VIT 7, CON 7. Health = 50 + 8 × 7 + 2 × 7 = **120**. A basic stone knife has Cut damage **10**.
- Light hit on an unarmored target: 10 × (1 + 0.03 × 3) = **10.9**, rounded to **11**.
- Against a target with REF 5, at Daggers proficiency 1: hit chance = 85 + 1.5 × 3 = **89.5%**. Critical chance = 5 + 0.5 × 3 = **6.5%**.
- A critical light hit on that unarmored target: 10.9 × 1.5 = 16.35, rounded to **16**.

A different allocation for a caster puts **+5 INT** and **+5 WIS** into those stats. INT 10 gives **60 Mana**. Warmth Flick against armor 4 uses effective armor **3**: reduction = 3 / 43 = **7.0%**. Damage = 12 × 1.15 × (1 − 3 / 43) = 12.84, rounded to **13**. Dawn Thread heals 10 + 5 + 0.5 × 5 = **17.5 Health**, which rounds to **18**.

**B. Small party against Valewood threats.** The character from example A, a companion with a bow, and a companion with a shield face **1 Mossbell and 1 Greyroot hound**. The party has three members, and the enemies use **3 of 4** budget units.

| Character or creature | Proposed combat values |
| --- | --- |
| Greyroot hound | 40 Health, Armor 0, REF 7; Cut attack base 8; all other relevant stats 5 |
| Mossbell | 110 Health, Armor 10 for Cut, REF 3; Blunt charge base 16; other relevant stats 5 |
| Bow companion | 100 Health, DEX 8, Armor 0; bow base 9 |
| Shield companion | 120 Health; Armor 10; carries a shield |

- The first character's light knife hit on the Mossbell: Armor 10 reduces damage by 10 / 50 = **20%**. Damage = 10.9 × 0.8 = 8.72, rounded to **9**. A flanking heavy hit adds 15%: 10 × 1.5 × 1.09 × 1.15 × 0.8 = 15.04, rounded to **15**.
- The bow companion's hit on the Mossbell: piercing effective armor = **9**, reduction = 9 / 49 = **18.4%**. Damage = 9 × 1.09 × (1 − 9 / 49) = 8.01, rounded to **8**.
- The hound hits the shield companion: 8 × 0.8 = **6.4**; with a shield block, 6.4 × 0.3 = 1.92, rounded to **2**.
- The Mossbell charges the shield companion: Blunt effective armor = **8**, reduction = **16.7%**. Unblocked damage = 16 × (1 − 8 / 48) = 13.33, rounded to **13**. Three such charges would remove 39 of 120 Health.
- The hound threatens a Cut. Against the first character's CON 7, the chance is 20 − 2 × 2 = **16%**. If applied, four ticks deal **1** damage each unless combat ends first.

**C. Injured companion.** Suppose the first character is downed after failing to avoid several hits, and the party wins. The character recovers, receives a serious wound, and rolls a lasting arm injury. The chance was 20 − 2 = **18%**.
- STR and DEX become **6** and **6** effectively. The stored values remain 8.
- A light knife hit on an unarmored target now deals 10 × (1 + 0.03 × 1) = 10.3, rounded to **10**, instead of 11. Hit chance against REF 5 falls from **89.5%** to **86.5%**. The serious wound also makes attacks 20% slower.
- After one bandage and one herbal poultice, the lasting penalty halves to **−1 STR** and **−1 DEX**. STR 7 then gives an unarmored light hit of 10 × 1.06 = 10.6, rounded to **11**. The serious wound follows its own two-sleep treated recovery; the lasting injury fully heals after two treated sleeps.
- Separately, a fall from **5** character-heights by this character at AGI 5 deals 120 × 0.08 × 3 = 28.8, rounded to **29**, or **24%** of maximum Health. From full Health this alone would give a sore leg.

## 9. First-loop cut list — proposal

| First loop | Deferred |
| --- | --- |
| All 11 stats; gear band 1; Cut, Pierce, Blunt, Heat, and Flow | Later gear bands and Ward |
| Fixed hit, block, dodge, and critical rules | Parry rewards and complex resistances |
| Cut, Slowed, Stunned, and later-opening Burning | Poisoned and Shaken |
| Wounds, lasting injuries, medicine, falls, recoverable defeat | Optional permanent death |
| Encounters for 1–3 human party members | Larger parties and guild battles |
| On-foot combat | Mounted combat, included from the start but built as a separate phase after on-foot party combat (decision 16) |

## 10. Open questions for the owner

1. ~~Should lasting injuries heal only through medicine?~~ Resolved by decision 31: medicine fully heals them, repeated healer visits also reduce them, and braces lessen their penalty. (They exist on Relaxed as well, under decision 12.)
2. Is a base hit chance of 85% suitable for direct control, or should a direct physical strike that connects always hit?
3. Which Leadership caps should be final? The timing of the Leadership grant is resolved by decision 32.
4. Should a fighting tamed creature increase the enemy budget?
5. Is the proposed 20% baseline chance of a lasting injury after a serious wound appropriate for the opening hours?
