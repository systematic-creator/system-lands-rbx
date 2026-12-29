# 07 — LitRPG progression pacing and economy curves

**Target file:** `docs/research/07-progression-pacing-economy.md`
**Scope:** System Lands (RBX) only. Research only; no game code or data files.
**Status:** Findings and proposals for lead review. Nothing here is canon until the owner signs off.

**How to read this report.** **Verified facts** carry source links. **Opinion / proposal** is our reading. The pacing table in section 4 is a **proposal**. No numbers are presented as facts unless a source or the repository states them.

**Baseline used.** [01 — Unified Path System (v1 canon)](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/01-unified-path-system.md): 4 shared slots + 1 dedicated Class slot, growing to 6 shared, plus a dedicated Profession Path slot; 5 Tiers for Basic, Advanced, and rare Elite Class Paths, 3 Tiers for standard Elite Paths; Dormant resets only unfinished current-Tier steps; 10-minute swap cooldown per slot; +5 per-stat cap from Paths; +50% additive perk cap; ×1.25 multiplier cap; at most 3 options per choice; no generic character level. Tier thresholds (Basic 150, Advanced 400, Elite 600 steps) are tunable defaults. The research brief matches these, except that the vision notes rare Elite Class Paths have 5 Tiers ([vision §6](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/vision.md)).

**Legacy policy respected.** This report does not use the legacy workbook's silver prices or currency, level-gated classes, or level 20 cap, and does not invent currencies or base prices.

---

## 1. Summary

- **Early power:** in the references, early rewards are small and mostly flat (small stat nodes, minor perks), while identity and build-defining effects arrive later. Path of Exile's tree is built mostly of small "basic" passives, with stronger "notable" nodes and build-changing "keystones". Our v1 curve (small perks or +1 stat early, USP and choices mid, unlocks at completion) matches that shape.
- **Pacing targets:** no source consulted publishes a universal "unlocks per hour" target. Pacing should be set by playtest against session length on phone and Xbox, not by a borrowed number.
- **Diversity:** comes from opportunity cost (limited points or slots), sidegrades and trade-offs (keystones that change how a character works), and respec rules that allow experiments at a cost.
- **Late synergies:** subclass trees (Path of Exile Ascendancy) and class evolutions shaped by earlier actions (Defiance of the Fall) reward combining tracks. Caps on stacking (already in v1) stop one combination from dominating.
- **Slots:** *Randidly Ghosthound*'s Paths are invested one at a time, and longer Paths give better rewards; *Gifted* uses 10 Path slots with Dormant Paths. Slot limits plus a swap cost make choices meaningful without blocking experiments.
- **Choices:** v1 already caps choices at 3 options and queues them, which fits phone and controller use.
- **Economy:** in RuneScape: Dragonwilds, gathering, artisan, and combat skills level separately by use, and gathering feeds crafting. Our Profession Paths can follow the same "practice feeds production" logic without tying professions to combat power.

---

## 2. Findings per question

### Q1. Early game: share of power from stats vs skills/perks; early stat inflation

**Verified facts**
- Path of Exile: basic passive skills "only grant minor improvements"; notable passives are larger; keystones "significantly alter" how a character functions ([PoE Wiki: Passive skill](https://pathofexile.fandom.com/wiki/Passive_skill)).
- Path of Exile's tree pathways between clusters are made of nodes that give +10 to an attribute, described as roads between "suburbs" of specialised clusters ([same](https://pathofexile.fandom.com/wiki/Passive_skill)).
- v1 canon: early Tiers give small perks or +1 stat; Path bonus cap +5 per stat; a focused character earns roughly 8–12 USP by the end of the Valewood opening arc against 65 starting stat points ([01 §6.2, §7.2](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/01-unified-path-system.md)).
- v1 canon names "Tier-1 stat farming" (equip many shallow Paths, take early rewards, swap) as a risk and bounds it with one-time Tier rewards, the +5 cap, and USP arriving mostly at completion ([01 §9](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/01-unified-path-system.md)).

**Opinion / proposal**
- Well-paced systems seem to make early growth **broad and small**, and put **behaviour changes** (new skills, new options) ahead of large stat jumps. For us, early Tiers should mostly add verbs (a skill, a technique, a recipe) and small perks, with stats as seasoning.
- Keep the opening-arc USP target (8–12 against 65 starting points) as the inflation yardstick, and check it in playtest: if a new character's Path stats exceed that share, early rewards are inflating.
- Watch for **perk stacking** early: several +5% perks feel small alone but add up; the +50% additive cap already bounds this.

### Q2. Pacing curves: meaningful unlocks per hour

**Verified facts**
- No source consulted publishes a general target for meaningful unlocks per hour for RPGs.
- v1 compresses Basic Paths to 5 Tiers (from 10 Basic Tiers in *Gifted*) "so early progress reads clearly in a game session" ([01 §4.2](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/01-unified-path-system.md)).
- v1 step thresholds are cumulative and back-loaded: Basic 10 / 30 / 60 / 100 / 150; Advanced 40 / 100 / 180 / 280 / 400; Elite 150 / 350 / 600 (tunable defaults) ([01 §4.2](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/01-unified-path-system.md)).
- Steps come only from successful, relevant actions, weighted by difficulty (Trivial ×0, Routine ×1, Challenging ×2, Dangerous ×3), with a repetition throttle ([01 §4.1](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/01-unified-path-system.md)).

**Opinion / proposal**
- Treat "meaningful unlock" as any Tier reward that changes what the player can do or choose (skill, technique, choice, unlock, slot), not every +1 stat.
- Because steps are action-based, pace in **actions**, then translate to time in playtests. Record, per session, how many Tier rewards each character earned and how many changed play.
- Proposed feel targets (proposal, to validate): early game, something meaningful every short session; mid game, fewer but larger choices; late game, rarer capstones with visible synergy payoffs. See the table in section 4.

### Q3. Mid game: what keeps build diversity

**Verified facts**
- Path of Exile: all classes share one tree but start in different places; a node can be allocated only if connected to an allocated node; characters gain a limited number of points (99 from levels plus quest points) ([PoE Wiki](https://pathofexile.fandom.com/wiki/Passive_skill)).
- Path of Exile quests grant 20 passive refund points in total ([PoE Wiki](https://pathofexile.fandom.com/wiki/Passive_skill)).
- Diablo 4 lets players respec skills for gold, with costs rising as characters level; the article argues this keeps early builds flexible while making full late rebuilds costly ([Rock Paper Shotgun: Diablo 4 respec](https://www.rockpapershotgun.com/diablo-4-respec)).
- v1: slot limits (4 shared + 1 Class, up to 6 shared), sidegrade choices rather than strict upgrades, and tag synergies are the listed defences against one dominant build ([01 §9](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/01-unified-path-system.md)).
- v1: skill merges are permanent ([01 §8.3](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/01-unified-path-system.md)).

**Opinion / proposal**
- **Opportunity cost** is the main diversity tool: with few slots, each equipped Path displaces another. Keep slot growth slow.
- **Sidegrades:** make mid-Tier choices trade one strength for another (for example yield vs speed) rather than offering a strictly better option.
- **Respec:** v1 rewards are permanent, and Dormant keeps completed Tiers. That is friendly to experiments because swapping never deletes earned rewards. Keep it that way; do not add permanent punishments for trying Paths.
- **Permanent merges** are the one irreversible choice; the merge prompt already shows the result before confirming. Keep that preview prominent on phone.

### Q4. Late game: rewarding combinations without one dominant build

**Verified facts**
- Path of Exile Ascendancy classes grant access to a subclass skill tree specific to the chosen class ([PoE Wiki](https://pathofexile.fandom.com/wiki/Passive_skill)).
- Defiance of the Fall: classes advance along paths; higher-rarity classes give more attribute points and better skills; a character's first class is mainly based on achievements and experiences; evolving a class in a completely different direction is possible but likely weaker ([DotF Wiki: Classes](https://defiance-of-the-fall.fandom.com/wiki/Classes)). Note: that wiki also describes classes attained at a level threshold; System Lands has no generic character level, so that part is not applicable.
- He Who Fights with Monsters: at Iron rank a person has used all four essence slots; higher ranks require all abilities unlocked and advanced; at Gold rank progress needs "essence revelations" rather than the earlier method ([HWFWM Wiki: Ranks](https://he-who-fights-with-monsters.fandom.com/wiki/Ranks)).
- v1: Class Paths advance by Insight from other Paths' Tier completions; completed Paths count double in Class offer scoring; multipliers reserved for rare capstones and capped at ×1.25, one per kind ([01 §4.3, §9](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/01-unified-path-system.md)).

**Opinion / proposal**
- Reward combinations with **new options** (a synergy skill, a technique, an unlock to a Rare Path) rather than bigger multipliers.
- Make synergies **tag-based and visible**: show on the Paths screen which active Paths share tags with the Class Path, so players can see why a combination pays off.
- Offer **several viable capstones** per Class chain (v1 already offers high-tier reward choices), so late builds branch instead of converging.
- Let late progression change **how** progress is earned (as HWFWM changes progression method at high ranks) through feats and quests, not only repetition.

### Q5. Limited-slot systems: swapping costs

**Verified facts**
- *Randidly Ghosthound*: a person may have many Paths but can invest PP into only one Path at a time until it is completed; PP come from skill levels; longer Paths are considered better and give better rewards but take more time; some Paths branch into reward choices ([RG Wiki: Path](https://randidly-ghosthound.fandom.com/wiki/Path)).
- *Gifted* chapter 65 status display shows "Paths (10/10)" and a "Dormant Paths (3)" list ([Royal Road: Gifted ch. 65](https://www.royalroad.com/fiction/181303/gifted/chapter/3983886/chapter-65)).
- v1: going Dormant loses only unfinished current-Tier steps; 10-minute swap cooldown per slot; swaps only outside combat; Insight is granted once per Tier per Path ever ([01 §5, §9](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/01-unified-path-system.md)).

**Opinion / proposal**
- The v1 swap cost (lose current-Tier progress + cooldown) discourages thrashing while keeping earned rewards. Show the exact steps that would be lost before confirming a swap, so the cost is a choice, not a surprise.
- Consider measuring the cooldown in **play time**, as v1 states ("10 minutes of play"), so leaving the game does not bypass it and idle time does not punish.
- Keep empty-slot fills free, as v1 does, so new players can try Paths early.

### Q6. Choice rewards: number of options and choice paralysis

**Verified facts**
- Hick's law: decision time grows logarithmically with the number of choices ([Wikipedia: Hick's law](https://en.wikipedia.org/wiki/Hick%27s_law)).
- v1: at most 3 options per choice; reward text ≤ 90 characters; choices queue in pending rewards instead of interrupting play; Class offers show the top 3 candidates ([01 §1, §4.3, §9](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/01-unified-path-system.md)).
- v1: choices can be postponed in a pending list; optional rewards can be banked ([01 §6.4](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/01-unified-path-system.md)).

**Opinion / proposal**
- Keep 2–3 options. Show each option as a card with one line of effect and its tags.
- Let players **compare**: on phone, swipe between option cards; on controller, move between cards with the stick and confirm with A.
- Allow postponing, but remind the player with a badge rather than a pop-up during direct-control play (v1 already queues pop-ups to safe moments).

### Q7. Economy: crafting/profession vs combat progression

**Verified facts**
- RuneScape: Dragonwilds has skills grouped into combat, gathering, and artisan; skills level through use; skill levels do not raise power level, which comes from armour worn; artisan skills trail the gathering skills that supply them ([Dragonwilds skills guide, fan wiki](https://runescape-dragonwilds.wiki/skills/skills-guide/)).
- v1: Profession Paths earn steps from the profession's viable activities; Paths never grant proficiency levels directly; hauling gives no construction practice; materials are physical and must be hauled ([01 §4.3, §7.3](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/01-unified-path-system.md); [05 — Original System Lands audit](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md)).
- Vision: non-combat play includes craft houses and merchant guilds, run directly or automated with scheduling; adventuring with a small party is the first loop ([vision §4, §5](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/vision.md)).

**Opinion / proposal**
- Keep **combat and profession progression on separate reward budgets** that feed each other through materials and gear, not through shared power stats. A crafter should progress by making things; a fighter by fighting; a hybrid by doing both more slowly.
- Make profession rewards **capability unlocks** (recipes, techniques, station use, quality) rather than combat stats, so profession progress does not inflate combat.
- Because materials are physical, profession pacing is also logistics pacing: Tier steps should count completed work, not hauling, as v1 states.
- Do not set prices or currencies here; none are canon.

---

## 3. Reference comparison

| Reference | Progression unit | Limit that creates choices | Swap / respec | Late-game combination |
| --- | --- | --- | --- | --- |
| *Gifted* | Paths with Tiers and steps; 10 slots shown in ch. 65 | Slot count | Dormant Paths kept | Class Paths offered from Path history (per v1 notes) |
| *Randidly Ghosthound* | Paths completed with PP from skill levels | One Path invested at a time | Switching before completion not described on the page consulted | Branching reward choices; longer Paths give better rewards |
| *Defiance of the Fall* | Classes with rarity and evolutions | Class choice shaped by achievements | Evolution direction matters | Higher rarity gives more attributes and better skills |
| *He Who Fights with Monsters* | Ranks; four essence slots | Essence slots | Not covered | Higher ranks need all abilities advanced; later method changes |
| *Path of Exile* | Passive points on one shared tree | Limited points; connected nodes | Limited refund points from quests | Ascendancy subclass trees; keystones change play |
| *Diablo 4* | Skill points | Point budget | Gold cost rising with level | Not covered |
| *RuneScape: Dragonwilds* | Skills levelled by use | Time and supply chains | Not applicable | Gathering feeds artisan and cooking |

---

## 4. Proposed pacing table (PROPOSAL — not canon)

All values are proposals for tuning. Step thresholds are the v1 tunable defaults, repeated only for reference.

| Phase | Typical Paths in play | Tier spacing (reference) | Meaningful unlocks (proposal) | Reward size (proposal) | Diversity lever |
| --- | --- | --- | --- | --- | --- |
| **Early** (opening arc, Valewood) | 1–3 Basic Paths + Basic Class Path | Basic 10 / 30 / 60 / 100 / 150 | A small reward often; at least one new verb (skill, technique, recipe) per session | Minor perk or +1 themed stat; USP mostly at completion; stay within the 8–12 USP opening target | Free fills of empty slots; cheap experiments |
| **Mid** (Advanced Paths, Class chain advancing) | 4 shared + Class slot, Profession slot unlocking | Advanced 40 / 100 / 180 / 280 / 400 | Fewer, larger: choices of 1 of 2 or 1 of 3, skill slots, evolutions | 2 USP + choice per mid Tier; skill evolutions by practice + proof | Slot pressure; sidegrade choices; swap cost visible before confirming |
| **Late** (Elite Paths, rare Elite Class Paths) | Up to 6 shared + Class + Profession slots | Elite 150 / 350 / 600 | Rare capstones and synergy unlocks | Capstone perk/skill, USP bundle, Rare Path offers; multipliers only for rare capstones within ×1.25 | Tag synergies; several capstone options per Class chain |

---

## 5. Risks

- **Early stat inflation** through many Basic Tier I rewards; bounded by v1 rules, but verify with the USP yardstick.
- **Slot thrashing** to farm early rewards; bounded by Dormant loss and cooldown.
- **Profession neglect** if combat Paths give more visible rewards; give professions visible capability unlocks.
- **Profession dominance** if profession perks boost combat indirectly beyond caps; count them toward the +50% additive caps.
- **Choice fatigue** if pending rewards pile up; keep the badge and allow batch review.
- **Permanent merges** regretted by players; keep the preview and consider a clear warning.
- **Unmeasured pacing:** without playtest data on steps per hour, time-based targets are guesses. Instrument Tier completions per session in the first playable build.
- **Borrowed level gates:** some LitRPG references gate classes by level; System Lands has no generic character level, so unlocks must key off actions, proficiencies, and Path completions.

---

## 6. Sources

- System Lands (RBX) 01 — Unified Path System: https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/01-unified-path-system.md
- System Lands (RBX) vision: https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/vision.md
- System Lands (RBX) 05 — Original System Lands audit: https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md
- Path of Exile Wiki, Passive skill: https://pathofexile.fandom.com/wiki/Passive_skill
- Path of Exile Wiki, Keystone: https://pathofexile.fandom.com/wiki/Keystone
- Rock Paper Shotgun, Diablo 4 respec: https://www.rockpapershotgun.com/diablo-4-respec
- Defiance of the Fall Wiki, Classes: https://defiance-of-the-fall.fandom.com/wiki/Classes
- He Who Fights with Monsters Wiki, Ranks: https://he-who-fights-with-monsters.fandom.com/wiki/Ranks
- The Legend of Randidly Ghosthound Wiki, Path: https://randidly-ghosthound.fandom.com/wiki/Path
- Royal Road, Gifted chapter 65: https://www.royalroad.com/fiction/181303/gifted/chapter/3983886/chapter-65
- Wikipedia, Hick's law: https://en.wikipedia.org/wiki/Hick%27s_law
- RuneScape Dragonwilds skills guide (fan wiki): https://runescape-dragonwilds.wiki/skills/skills-guide/
