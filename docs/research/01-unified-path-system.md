# 01 — Unified Path + Class + Profession System (v1 Canon)

> **Decision 62 (owner, 2026-12-28):** Perception (stat ID `PERCEPTION`) is the 12th core stat. Where this document lists 11 stats or derives awareness or Observation checks from WIS, [vision §5](../vision.md#5-decisions--owner-2026-12-28) and the [first-loop spec §3.4](../design/first-loop-spec.md#34-character-stats-proficiencies-and-skills) now govern: the 12 stats are STR, DEX, CON, WIS, INT, END, CHA, VITALITY, AGILITY, REFLEX, WILLPOWER and PERCEPTION, and a person's Perception = K(PERCEPTION) + Observation − 1.

**Status:** **v1 Canon (Owner Signed Off 2026-12-28).** The owner signed off the decisions recorded in section 13, which are locked canon for System Lands (RBX). Values marked **tunable default** remain open for balancing, especially proficiency caps and milestone levels, step thresholds, Insight amounts, and individual reward magnitudes. No game code exists yet.

**Related signed-off canon (2026-12-28):** Combat is **real-time with tactical pause**, matching 3D overhead command that zooms into first- or third-person direct control. Gareth Ashwood joins as a **temporary teammate in the tutorial** and does **not** permanently join until his **personal quest** is fulfilled. See [05 — Original System Lands audit](05-original-system-lands-audit.md).

**Inputs read:**
- LitRPG Path research (`system-research.md`): *Gifted* (153 public chapters), *Path of the Weaponmaster*, *Randidly Ghosthound*, *Infinite Realm*, *The New World*, *Path to Transcendence*, *Unlimited Power: The Arcane Path*.
- *System Lands: New Frontier* `docs/DESIGN_BIBLE.md` (sections 3–6, 9, 13–15), `docs/SYSTEM_CODEX.md`, `DO_NOT_INVENT.md`, `vertical_slice/core/stat_database.gd`, `vertical_slice/core/proficiency_database.gd`, `vertical_slice/autoload/progression_service.gd`, `vertical_slice/characters/stat_profile.gd`.

**Owner direction already given (treated as fixed):**
1. Classes and professions stay. **Paths are the encompassing umbrella layer**, and **Class Paths are their own category of Paths**. Underlying **Proficiencies** remain, and **Professions are folded into Profession Paths**.
2. Single-player, 2D-isometric-style party command that zooms into 3D first- or third-person direct control.
3. Mobile and Xbox first, PC later. Built on Roblox as a proving ground, with engine-agnostic System data so it can be ported later.

---

## 1. Design goals

| Goal | How v1 serves it |
| --- | --- |
| Freedom-first | Paths are chosen, swapped, and resumed; rewards lean on choices and sidegrades, not one ladder. |
| No system bloat | One Path rule set (slots, steps, Tiers, Dormant, permanent rewards) covers General, Class, Profession, Solo, and Party Paths. Classes and professions plug into it instead of running parallel tracks. |
| No stat bloat | The 11 System Lands stats stay exactly as they are. Paths mostly grant **Unallocated Stat Points**, perks, skills, and unlocks rather than new attributes. |
| Honest progress | Path steps come from real, successful actions, weighted by difficulty. Grinding trivial actions is throttled. |
| Readable on phone and Xbox | At most 3 options per choice, one Paths screen, short reward text. |

---

## 2. The layers

The System keeps **three layers**, matching the earlier research blueprint, with classes and professions folded in as Path categories rather than added as new layers.

1. **Skills and proficiencies (the engine).** Learned and leveled by doing. Proficiencies are the System Lands action-growth tracks (Swords, Bushcraft, Construction, Leadership, ...). Skills are discrete abilities (active or passive) with levels, grades, tags, and evolutions.
2. **Paths (the build, the umbrella).** Completable Tier tracks. Categories:
   - **General / Skill Paths** — combat, movement, survival, exploration.
   - **Solo Paths** and **Party Paths** — General Paths tagged by playstyle (not separate systems).
   - **Class Paths** — identity Paths that grant and grow a **Class**.
   - **Profession Paths** — identity Paths that *are* the character's professions (for example Forager, Builder, Carpenter). They are built on underlying proficiencies such as Bushcraft, Construction, Carpentry, Leadership, and Smithing.
3. **Race Levels (System Lands canon).** There is no generic character level. Race Levels stay tied to proficiency development as the Design Bible says. **Essence is folded into Race Level**: it is not a separate progression track. The exact Race Level growth formula remains a **tunable default** to be settled later. v1 does not add a breakthrough layer on top.

**Proficiencies and Profession Paths (signed off 2026-12-28).** Proficiencies (Bushcraft, Construction, Leadership, and the rest) remain the underlying action-growth tracks. Professions are folded into Paths: performing **viable activities**, most often activities that combine several proficiencies, grants access to **Profession Paths**. There is no separate profession layer, and completing a Profession Path Tier does not grant a duplicate profession record.

**Classes are records that grow through Class Paths; professions exist as Profession Paths.** A Class is a data record (skills it can teach, milestone passives, tags). You *gain* a Class by completing the Tier I requirement of its Basic Class Path, and you *advance* it through its Class Path chain. A Profession Path itself holds the skills, recipes, techniques, and passives of that profession; completing its Tier I establishes the character in that Profession Path, with no separate profession grant. Multiclassing stays supported: a character can hold several Classes and Profession Paths, but only one Class Path can be active at a time (section 3).

## 3. Active slots (signed off)

| Rule | v1 value |
| --- | --- |
| Shared Path slots at System recognition | **4** |
| Dedicated Class Path slot | **1**, separate from the shared pool. It can hold only a Class Path. |
| Can a Class Path sit in a shared slot? | **No.** Class Paths use only the Class slot. |
| Can a Profession, General, Solo, or Party Path sit in the Class slot? | **No.** |
| Maximum shared slots | **6** |
| Shared slot unlocks (tunable default) | +1 when the character's **Basic Class Path** is completed; +1 when the character completes **any Advanced-grade Path**. |
| Profession Paths | Start by sharing the pool with General/Solo/Party Paths. |
| Dedicated Profession Path slot | **Unlocked by reaching Tier 3 on (or completing) a Profession Path in a shared slot** (signed off 2026-12-28). Whether Profession Paths may still also occupy shared slots afterward remains a **tunable default**. |

**Why a dedicated Class slot:** it keeps the character's class identity from competing with day-to-day Paths, and it makes the Class Path chain readable as its own track on the Paths screen. *Gifted* never showed whether its Class Paths occupy one of its 10 slots, so this is our own choice.

**Why start at 4 + 1:** phone and Xbox screens can show five Path cards without scrolling, and scarcity is what makes Path choice meaningful.

---

## 4. Steps, Tiers, and grades

### 4.1 Steps

- A Path earns **steps** only while it is **active** (equipped in a slot).
- Steps come from **successful, relevant actions** reported by gameplay (the same event style as System Lands' `ProgressionService.record_proficiency_use`: one successful work or combat event, not one per output item).
- **Difficulty weight** per action: Trivial ×0, Routine ×1, Challenging ×2, Dangerous ×3. "Trivial" means the target or task is far below the character (for example, a defeated enemy whose threat is 2+ bands under the party, or repeating a recipe far below the proficiency).
- **Repetition throttle:** the same action on the same target or node within 60 seconds earns steps only the first 3 times; further repeats earn 0 until the window passes.
- One action can feed **several** active Paths if each Path lists that action (for example, a bow kill can feed Path of the Bow and Path of the Lone Hunt). It never feeds a Dormant Path.

### 4.2 Grades and Tier counts

**Signed off:** Basic, Advanced, and rare **Elite Class Paths** have **5 Tiers**; standard Elite Paths have **3 Tiers**. The cumulative step and Insight thresholds below are **tunable defaults**.


| Grade | Tiers | Cumulative steps to reach each Tier | Total steps to complete |
| --- | --- | --- | --- |
| **Basic** | 5 | 10 / 30 / 60 / 100 / 150 | 150 |
| **Advanced** | 5 | 40 / 100 / 180 / 280 / 400 | 400 |
| **Elite** | 3 | 150 / 350 / 600 | 600 |
| **Class Path — Basic** | 5 | 20 / 40 / 60 / 80 / 100 (equal spacing, as in *Gifted*) | 100 Insight |
| **Class Path — Adept** | 5 | 40 / 80 / 120 / 160 / 200 | 200 Insight |
| **Class Path — Advanced** | 5 | 60 / 120 / 180 / 240 / 300 | 300 Insight |
| **Class Path — Elite** (rare) | 5 | 100 / 200 / 300 / 400 / 500 | 500 Insight |

*Gifted* uses 10 Basic Tiers running to 10,000 steps. v1 compresses Basic to 5 Tiers so early progress reads clearly in a game session. Elite stays short with big rewards, as in *Gifted*.

**Signed off (2026-12-28):** Rare **Elite Class Paths** keep **5 Tiers** for longer progression, while standard Elite Paths stay at **3 Tiers**.

### 4.3 Class Path progress is Insight, not a second XP bar

**Essence and Insight (signed off 2026-12-28).** **Essence** is folded into **Race Level**. **Insight** is a separate progress value used only by **Class Paths**, earned from Path Tier completions. Insight does not advance Race Levels, and Race Level progression does not replace Insight.


Class Paths do **not** earn steps from actions. They earn **Insight**, which is converted from Tier completions on the character's other Paths (amounts are **tunable defaults**):

| Event on another Path | Insight to the active Class Path |
| --- | --- |
| A Basic Tier completed | 2 |
| A Basic Path completed (its Tier 5) | +4 bonus |
| An Advanced Tier completed | 5 |
| An Advanced Path completed | +8 bonus |
| An Elite Tier completed | 10 |
| An Elite Path completed | +15 bonus |

- Insight is granted **once per Tier per Path, ever** (Tier rewards are one-time, section 6), so re-equipping cannot farm it.
- Insight earned while **no** Class Path is active is stored in an **Insight reserve** and applied when a Class Path is next equipped. Nothing is lost.
- Insight earned while a Class Path is active goes to that Class Path. Overflow past completion carries to the next Class Path in the chain.
- **Weighting of offers (*Gifted* style):** when a Class Path is offered, each candidate Class gets a score = Σ over the character's Paths of (1 if unlocked + 2 if completed) × affinity(Path, Class). The top 3 candidates are offered. Completed Paths count double, as in *Gifted*.

Profession Paths **do** earn steps from actions (performing the viable activities of that profession, using the underlying proficiencies), because professions are practiced directly.

---

## 5. Dormant Paths

**Signed off:** going Dormant resets only unfinished current-Tier steps. Each slot has a **10-minute swap cooldown** (section 9).

1. Unequipping an active Path moves it to **Dormant Paths**.
2. On unequip, **only the steps earned inside the current unfinished Tier are lost**. Completed Tiers and every reward already granted stay. (This follows *Gifted*'s rule; *Gifted* ch. 68 has one inconsistent line, and the status tables support "keeps highest reached Tier".)
3. A Dormant Path shows its last completed Tier and no step count.
4. Re-equipping resumes cleanly at 0 steps into the next unfinished Tier. No extra penalty.
5. **Class Path Insight** works the same way: unequipping a Class Path loses only Insight inside its current unfinished Tier.
6. Dormant Paths do **not** progress on their own. A reward may advance a Dormant Path only if that reward says so explicitly (as *Gifted*'s Weapon Mastery does). v1 starter content has no such reward.
7. Completed Paths leave the slots and move to a **Completed** list; their rewards stay permanent. Completing a Path frees its slot.

---

## 6. Rewards

### 6.1 Reward types

| Type | Meaning |
| --- | --- |
| **Stat** | +1 to a named stat of the 11. Small and tied to the Path's theme. |
| **USP** | Unallocated Stat Point: +1 to any one of the 11 stats, chosen by the player. |
| **Perk** | A small permanent passive (for example, "gathering yields +5% fiber"). Perks are additive and tagged. |
| **Skill grant** | Learn a named skill. |
| **Skill Seed** | Choose 1 of 3 skills. If the player declines or has no free skill slot, the Seed is **banked** as an item. |
| **Skill Slot** | +1 equipped-skill slot. |
| **Choice** | Choose 1 of 2 or 1 of 3 perks/skills. |
| **Unlock** | Offers a follow-on Path (for example, a Basic Path completion offers its Advanced Path). |
| **Technique / recipe** | Profession reward: a new recipe, station use, or work technique. |

### 6.2 Reward curve by grade (tunable default)

| Tier | Basic Path | Advanced Path | Elite Path |
| --- | --- | --- | --- |
| I | Minor perk **or** +1 themed stat | +1 themed stat + 1 USP | 1 Skill Slot + Lesser Skill Seed + 2 USP |
| II | +1 themed stat | 2 USP + minor perk | 2 Skill Slots + Greater Skill Seed + 3 USP |
| III | Minor perk or skill grant | Choice (1 of 2) + 2 USP | Completion: 5 USP + capstone perk/skill + Elite follow-on offer |
| IV | +1 themed stat or perk | Choice (1 of 3) + 2 USP | — |
| V (completion) | 2 USP + completion perk + Advanced follow-on offer | 4 USP + Advanced perk + Elite follow-on choice (1 of 3) | — |

Shape borrowed from the verified *Gifted* curve: small stats early, Unallocated Stats and choices in the middle, unlocks and bigger payoffs at completion. Value shifts from raw stats toward perks, slots, and unlocks as grades rise.

### 6.3 Class Path rewards (tunable default)

| Tier | Basic Class Path | Adept Class Path | Advanced Class Path |
| --- | --- | --- | --- |
| I | Gain the Class (if not already held) + class skill 1 | Class skill + 1 USP | Class skill + 2 USP |
| II | +1 Skill Slot | +1 Skill Slot + 1 USP | +1 Skill Slot + 2 USP |
| III | Class milestone passive | Choice (1 of 2) class passives | Choice (1 of 3) class passives |
| IV | Class skill 2 + 1 USP | +1 Skill Slot + 2 USP | +2 Skill Slots + 3 USP |
| V (completion) | 2 USP + offer Adept Class Path (1 of up to 3) + 1 high-tier reward | 3 USP + offer Advanced Class Path + 1 high-tier reward | 5 USP + 2 high-tier rewards + rare Elite Class Path offer |

**High-tier rewards** (pick from a class-specific list): +1 Skill Slot, a class skill evolution, a Rare Path unlock, or a resource improvement (for example Mana capacity for magic classes). *Gifted* reports most people get one high-tier reward from a Basic Class Path; v1 follows that.

### 6.4 Permanence, choices, and banking

- **Every granted reward is permanent**, including after the Path goes Dormant or is completed.
- Each Tier reward is granted **once per Path, ever**.
- **Choice rewards** must be chosen when the Tier completes, but the choice can be postponed: it waits in a **pending rewards** list (max 5 shown; older ones stay queued).
- **Optional rewards** (Skill Seeds, optional perk unlocks) may be **declined and banked**. Banked rewards can be claimed later from the Paths screen. Nothing optional is lost by declining (*Gifted* banks declined Advanced Attribute unlocks).
- Unspent USP never expire.

---

## 7. Stats and proficiencies plug-in

### 7.1 The 11 stats (unchanged)

Canonical order from `stat_database.gd`: **STR, DEX, CON, WIS, INT, END, CHA, VIT, AGI, REF, WIL**. DEX (fine control), AGI (bodily movement), and REF (reaction speed) stay separate, as the Design Bible requires.

Each character's stat has three recorded parts, all additive:

| Part | Source |
| --- | --- |
| **Base** | Creation (Lost Wanderer: all 5 + 10 free points) and slow use/strain growth. |
| **Allocated** | USP spent by the player. |
| **Path bonus** | Fixed +1 stat rewards from Path Tiers. |

`Effective = Base + Allocated + Path bonus + equipment/temporary modifiers`. No new stats, no attributes layered on top.

### 7.2 Anti-inflation stat budget

- **Path bonus cap:** at most **+5** Path-bonus points in any single stat from all Paths combined. Further +1 stat rewards for a capped stat convert to 1 USP.
- **USP pacing target:** a focused character earns roughly 8–12 USP by the end of the Valewood opening arc, against 65 starting stat points (11 × 5 + 10). Path stats stay a meaningful but minority share early.
- Stat growth from use/strain stays slower than proficiency growth (Design Bible). Its formula is still unresolved in System Lands and is **not** invented here.

### 7.3 Proficiencies

- Proficiencies keep their System Lands behavior: levels start at 1, learned by use or granted (Leadership is grant-only), progress per successful work event.
- **Tunable defaults:** proficiency caps and milestone levels are not settled. The original prototype capped proficiencies at 10 and deliberately left ranks and milestones as empty extension points. All proficiency levels cited in this section and in section 11 are tunable defaults.
- **Paths never grant proficiency levels directly.** They grant perks that improve proficiency outcomes (yield, quality, speed) or unlock techniques.
- **Proficiency milestones feed Paths (tunable default):** reaching proficiency level 3 / 6 / 10 can unlock related Paths (for example Bushcraft 3 offers Path of the Bushcraft). Profession Paths are unlocked by viable activities, often combining several proficiencies; a proficiency level alone does not create a profession.
- Profession Path Tier requirements may check a proficiency level (for example "Bushcraft 4", a **tunable default**) so Profession Paths reflect real practice.
- **Signed-off proficiency rank names, presentation only:** **Novice → Apprentice → Journeyman → Expert**. These replace the legacy workbook ladder (Apprentice I–IV → Adept). Ranks are derived from level and need no save change. The mapping to levels (1–2 Novice, 3–5 Apprentice, 6–8 Journeyman, 9–10 Expert) is a **tunable default** that depends on the proficiency cap.

---

## 8. Skills: slots, evolutions, merges

### 8.1 Skill slots

- Start with **4 equipped skill slots**. Known skills beyond the equipped set stay learned but inactive.
- Skill grades and slot cost: **Minor 1**, **Lesser 1**, **Greater 2** (*Gifted* uses 1 / 2 / more).
- Extra slots come mainly from Class Paths and Elite Paths.

### 8.2 Practice + proof evolutions (*Weaponmaster* style)

A skill can evolve when **both** are true:
1. **Practice:** the skill is at its grade cap (Minor 10, Lesser 15, Greater 20).
2. **Proof:** a recorded feat using that skill (for combat skills, defeating a Challenging-or-harder enemy with it; for profession skills, completing a Journeyman-grade work with it).

The evolution's **form is shaped by how the skill was used**: the game tracks usage facets (for example, for a bow: aimed shots, moving shots, shots at distant targets, shots protecting an ally). The top 2–3 facets decide which 2–3 evolution options are offered. The player picks 1. Evolving raises the grade (Minor → Lesser → Greater) and the level cap, and resets the skill level to 1 of the new grade.

### 8.3 Tag-based merges (*Gifted* / *Infinite Realm* style)

- Every skill has **tags** (for example `bow`, `stealth`, `movement`, `guard`, `support`, `fire`, `earth`, `craft`, `forage`).
- A merge recipe is a data row: `{inputs: [skill or tag, skill or tag], requires: both at level ≥ 5 and used together ≥ 10 times, output: skill}`.
- Merging replaces the inputs with the output, which **frees skill slots** (good for phone/Xbox).
- Merged skills keep the highest input grade and can still evolve.
- **Skill merges are permanent in v1** (signed off). Unmerging is not allowed (keeps the rules simple); the merge prompt shows the result before confirming.

---

## 9. Anti-exploit and balance math

| Risk | v1 rule |
| --- | --- |
| **Tier-1 stat farming** (equip many shallow Paths, take early rewards, swap) | Basic Tier I gives a minor perk or at most +1 stat; each Tier reward is one-time per Path; Path bonus cap +5 per stat; USP from Basic Paths mostly arrive at completion. Worst case from equipping every Basic Path in the game and taking only Tier I: bounded by the number of Basic Paths, and each costs real steps at Routine+ difficulty. |
| **Slot thrashing** | Unequip loses current-Tier steps (built-in cost). Plus: a Path slot changed in the last **10 minutes of play** cannot be changed again, except filling an empty slot or freeing a slot by completion. Swaps allowed only outside combat. |
| **Trivial repetition** | Difficulty weight (Trivial ×0) and the 60-second repetition throttle (section 4.1). |
| **Multiplicative stacking** | All Path perks of the same kind are **additive**. Total additive bonus of one kind is capped at **+50%**. Multipliers are reserved for rare capstones and capped at **×1.25**, and at most one multiplier per kind applies. |
| **Insight farming** | Insight only from one-time Tier completions. |
| **Choice overload on phone/Xbox** | Max **3** options per choice; reward text ≤ 90 characters; choices queue in pending rewards instead of interrupting play. |
| **Solo vs party imbalance** | Solo and Party Paths use the same grade curves and reward budgets; neither gets a higher stat budget. |
| **One dominant build** | Opportunity cost (slots), tag synergies that reward coherent builds, sidegrade choices rather than strict upgrades. |

**Budget check for one Basic Path:** Tier rewards total about 2 stat points + 2 USP + 2 minor perks + 1 completion perk. Across 4 shared slots, a character completing 4 Basic Paths gains about 8 stat points + 8 USP + perks, spread over the 11 stats.

---

## 10. Phone and Xbox UI rules

- One **Paths** screen with three tabs: **Active** (Class slot + shared slots, plus the dedicated Profession Path slot once unlocked), **Dormant**, **Completed**. Banked and pending rewards appear as a badge.
- Each Path card shows: name, category, grade, Tier (roman numeral), step bar, next reward.
- Controller: D-pad/stick moves between cards, A confirms, B backs out, bumpers switch tabs. Touch: tap card, tap action.
- Reward pop-ups never pause direct-control combat; they queue and show at the next safe moment (out of combat or in command view).
- Text size and contrast must stay readable on a phone at arm's length and on a TV from a couch.

---

## 11. Starter Valewood Paths (8 approved Paths)

All **8 starter Valewood Paths** below were approved by the owner on 2026-12-28. **Warden** (11.4) is **new RBX content**; it did not exist in the original System Lands. Tags, unlock counts, step thresholds, and proficiency gates below remain **tunable defaults**. "Steps" are cumulative.

### 11.1 General — Path of the Bow (Basic, combat)

Unlock: land 10 bow hits. Steps: 10 / 30 / 60 / 100 / 150.

| Tier | Steps | Reward |
| --- | --- | --- |
| I | 10 | Minor perk: +5% bow draw speed |
| II | 30 | +1 DEX |
| III | 60 | Skill grant: **Aimed Shot** (Minor, tags `bow`, `ranged`) |
| IV | 100 | +1 REF |
| V | 150 | 2 USP + completion perk **Steady Breath** (aimed shots lose no accuracy while standing still) + unlock offer: **Path of the Longshot** (Advanced) |

### 11.2 General — Path of the Trailwise (Basic, exploration/survival)

Unlock: discover 3 cells or identify 10 resource nodes with Observation. Steps: 10 / 30 / 60 / 100 / 150.

| Tier | Steps | Reward |
| --- | --- | --- |
| I | 10 | Minor perk: resource nodes within 6 tiles show a faint outline in command view |
| II | 30 | +1 WIS |
| III | 60 | Skill grant: **Forager's Eye** (Minor, tags `forage`, `observe`) |
| IV | 100 | +1 AGI |
| V | 150 | 2 USP + completion perk **Wayfinder** (party movement on known roads costs less Fatigue) + unlock offer: **Path of the Pathfinder** (Advanced) |

### 11.3 Class — Basic Class Path: Hunter

Offered: Class Path offer after the character has unlocked 2 Paths; Hunter scores from bow, tracking, stealth, and beast tags. Progress: Insight 20 / 40 / 60 / 80 / 100.

| Tier | Insight | Reward |
| --- | --- | --- |
| I | 20 | Gain **Class: Hunter** + class skill **Hunter's Mark** (Lesser, tags `bow`, `track`) |
| II | 40 | +1 Skill Slot |
| III | 60 | Class passive **Quarry Sense**: +10% damage to marked targets (additive, counts toward the +50% cap) |
| IV | 80 | Class skill **Snare Trap** (Minor, tags `trap`, `control`) + 1 USP |
| V | 100 | 2 USP + high-tier reward choice (1 of 3: +1 Skill Slot / evolve Hunter's Mark / unlock Rare Path **Path of the Beaststalker**) + offer Adept Class Path (1 of up to 3, for example Adept Hunter, Warden, Stalker) |

### 11.4 Class — Basic Class Path: Warden (new RBX content)

**Warden is new content created for System Lands (RBX).**

Offered the same way; Warden scores from guard, protection, party, and construction tags. Progress: Insight 20 / 40 / 60 / 80 / 100.

| Tier | Insight | Reward |
| --- | --- | --- |
| I | 20 | Gain **Class: Warden** + class skill **Brace** (Lesser, tags `guard`, `shield`) |
| II | 40 | +1 Skill Slot |
| III | 60 | Class passive **Hold the Line**: adjacent allies take 5% less damage (additive) |
| IV | 80 | Class skill **Rally Call** (Minor, tags `support`, `party`) + 1 USP |
| V | 100 | 2 USP + high-tier reward choice (1 of 3: +1 Skill Slot / evolve Brace / unlock Rare Path **Path of the Bulwark**) + offer Adept Class Path (1 of up to 3, for example Adept Warden, Guardian, Outpost Captain) |

### 11.5 Profession — Path of the Bushcraft (Basic Profession Path)

This Profession Path is built on the underlying **Bushcraft** proficiency. Bushcraft itself remains a proficiency.

Unlock: a viable gathering activity that uses Bushcraft (first primitive harvest, which also learns the Bushcraft proficiency). Combined activities, such as identifying resources with Observation and gathering them with Bushcraft, are the typical way to open Profession Paths; any additional combined unlock for this Path is a **tunable default**. Steps from successful gathering, foraging, and campcraft actions: 10 / 30 / 60 / 100 / 150.

| Tier | Steps | Reward |
| --- | --- | --- |
| I | 10 | Establishes this **Profession Path** (no separate profession grant) + minor perk: +5% fiber/berry yield |
| II | 30 | Technique: **Bark Cordage** recipe (primitive rope without a station) |
| III | 60 | +1 WIS |
| IV | 100 | Requires Bushcraft 4 (tunable default). Choice (1 of 2): **Herbal Pocket** (+1 herb find chance) or **Dry Store** (gathered food spoils slower) |
| V | 150 | 2 USP + completion perk **Woodwise** (+10% wood from primitive harvest) + unlock offer: **Path of the Wildcrafter** (Advanced Profession Path) |

### 11.6 Profession — Path of the Builder (Basic Profession Path, Construction)

This Profession Path is built on the underlying **Construction** proficiency. Construction itself remains a proficiency.

Unlock: a viable building activity, namely completing construction work on any structure. Combined activities, such as gathering materials with Bushcraft and then building with Construction, are the typical way to open Profession Paths; any additional combined unlock for this Path is a **tunable default**. Steps from successful construction labour (hauling does not count, matching System Lands' rule): 10 / 30 / 60 / 100 / 150. Cancelled or failed work gives no practice.

| Tier | Steps | Reward |
| --- | --- | --- |
| I | 10 | Establishes this **Profession Path** (no separate profession grant) + minor perk: +5% construction labour speed |
| II | 30 | +1 STR |
| III | 60 | Technique: **Braced Frame** (walls built by this character gain durability) |
| IV | 100 | Requires Construction 4 (tunable default). Choice (1 of 2): **Material Sense** (5% less material on repairs) or **Site Planner** (see missing materials on a site from command view) |
| V | 150 | 2 USP + completion perk **Master Joiner** (+10% construction speed) + unlock offer: **Path of the Architect** (Advanced Profession Path) |

Leadership note: Leadership stays a grant-only **proficiency** (Outpost appointment) as in System Lands. A Profession Path built on Leadership would unlock only after that grant, through viable activities using it, and is not starter content.

### 11.7 Solo — Path of the Lone Hunt (Basic, Solo-tagged General Path)

Unlock: defeat 3 enemies while no ally is within 12 tiles. Steps only from combat actions with no ally within 12 tiles: 10 / 30 / 60 / 100 / 150.

| Tier | Steps | Reward |
| --- | --- | --- |
| I | 10 | Minor perk: +5% damage while no ally is within 12 tiles |
| II | 30 | +1 REF |
| III | 60 | Skill grant: **Self-Reliant** (Minor passive, tags `solo`, `survival`): slow Health recovery while resting alone |
| IV | 100 | +1 END |
| V | 150 | 2 USP + completion perk **Lone Focus** (+10% Fatigue efficiency while alone) + unlock offer: **Path of the Solitary** (Advanced) |

### 11.8 Party — Path of the Shieldmates (Basic, Party-tagged General Path)

Unlock: assist an ally 5 times (block a hit aimed at an ally, revive, heal, or finish an enemy attacking an ally). Steps from assist, protect, revive, and combo actions: 10 / 30 / 60 / 100 / 150.

| Tier | Steps | Reward |
| --- | --- | --- |
| I | 10 | Minor perk: assists grant +1 step to this Path (still subject to throttle) |
| II | 30 | +1 CON |
| III | 60 | Skill grant: **Cover Ally** (Minor, tags `guard`, `party`): take the next hit aimed at an adjacent ally |
| IV | 100 | Choice (1 of 2): +1 VIT or +1 CHA |
| V | 150 | 2 USP + completion perk **Shared Watch** (party members within 6 tiles gain +5% REF-based reaction) + unlock offer: **Path of the Fellowship** (Advanced) |

### 11.9 Example skill evolution and merge (starter)

- **Evolution:** Aimed Shot (Minor, cap 10) + proof (defeat a Challenging enemy with Aimed Shot). If the top facet is "distant targets", options include **Longshot**; if "moving shots", **Snap Shot**; if "protecting an ally", **Covering Shot**. Player picks 1; it becomes Lesser, cap 15.
- **Merge:** Aimed Shot + Forager's Eye, both level ≥ 5 and used in the same outing ≥ 10 times → **Keen Quarry** (Lesser, tags `bow`, `observe`): marked resource creatures are easier to hit. Frees one skill slot.

---

## 12. How this maps to System Lands code concepts

| System Lands concept | v1 Path system use |
| --- | --- |
| `StatDatabase` (11 stats, canonical order) | Same 11 stat ids and order; add Base/Allocated/Path-bonus parts. |
| `ProficiencyDatabase` (acquisition policy, max level, ranks/milestones extension points) | Proficiency milestones unlock Paths; ranks stay presentation-only. |
| `ProgressionService.record_proficiency_use` | Same event style: gameplay reports successful actions; a Path service decides steps. |
| Great System recognition | Recognition grants the 4 + 1 slots; a dedicated Profession Path slot unlocks later. |
| Race Levels and Essence | Essence is folded into Race Level. Insight is separate and advances only Class Paths. |

---

## 13. Decisions — Signed Off (2026-12-28)

| # | Topic | Locked decision |
| --- | --- | --- |
| 1 | Combat model (C07) | **Real-time with tactical pause**, matching 3D overhead command and first-/third-person direct control. |
| 2 | Professions vs. Proficiencies | Keep underlying **Proficiencies** (Bushcraft, Construction, Leadership, etc.). Fold **Professions into Paths**: viable activities, most often a combination of proficiencies, grant access to **Profession Paths**. |
| 3 | Essence vs. Insight | **Essence** is folded into **Race Level**. **Insight** stays separate for Class Path progress and is earned from Path Tier completions. |
| 4 | Gareth Ashwood (C03) | Joins as a **temporary teammate in the tutorial**; does **not** permanently join until his **personal quest** is fulfilled. |
| 5 | Legacy Wildwood workbook | Traits, aptitudes, items, and the profession roster may be used as **proposal seeds only**. Drop its silver prices/currency, level-gated classes, and level 20 cap. |
| 6 | Path slots | **4 shared + 1 dedicated Class slot**, growing to **6 shared**, plus a **dedicated Profession Path slot** unlocked upon reaching Tier 3 on (or completing) a Profession Path in a shared slot. |
| 7 | Tiers and Dormant | **5 Tiers** for Basic, Advanced, and rare Elite Class Paths; **3 Tiers** for standard Elite Paths. Going Dormant resets only unfinished current-Tier steps. **10-minute swap cooldown** per slot. |
| 8 | Balance and skills | **+5 per stat** cap from Paths; **+50%** additive perk cap; **×1.25** multiplier cap. Start with **4 skill slots** (Minor/Lesser/Greater cost **1/1/2**). Skill merges are **permanent** in v1. |
| 9 | Rank names and starters | Presentation-only ranks **Novice → Apprentice → Journeyman → Expert** (not the legacy Apprentice I–IV → Adept). All **8 starter Valewood Paths** approved; **Warden** is new RBX content. |
| 10 | Public documentation | Approved: publish the sanitized [05 — Original System Lands audit](05-original-system-lands-audit.md) and fold these decisions into this document and [02 — Portability architecture](02-portability-architecture.md). |

## Addendum — later owner decisions (not part of the signed-off v1 text)

**Addendum note.** The signed-off text above is unchanged. These later owner decisions in [vision §5](../vision.md#5-decisions--owner-2026-12-28) extend it:

- **Decision 32 (Leadership):** the player gets Leadership 1 once, when Gareth temporarily joins or at the first permanent recruit, whichever comes first. The Outpost appointment named in §11.6 remains another source. Granting Leadership when Gareth joins temporarily does not make him a permanent companion.
- **Decision 38 (proficiencies):** three new proficiencies are added: **Inscription** (rune carving), **Mining** (split from Stoneworking) and **Fishing** (split from Bushcraft). Proficiencies remain the underlying action-growth tracks.
