# 33 — Runes, Rituals, and magic system

**Target file:** `docs/research/33-runes-rituals-magic-system.md`
**Scope:** System Lands (RBX) only.
**Status:** **This entire report is a proposal pending owner sign-off.** Every new name, rule, and number below is a tunable proposal. Owner decisions in [vision §5](../vision.md#5-decisions--owner-2026-12-28) and the v1 Path canon in [01](01-unified-path-system.md) take precedence.

> **Element names note (2026-12-28).** The owner rejected the invented affinity names originally proposed in this report on 2026-12-28 and asked for plain element names. Those names have been replaced here with Fire, Water, Earth, and Air, mapped by meaning. [Doc 50 — Elemental taxonomy](50-elemental-taxonomy.md) now defines the elements, their tiers, and their interactions, pending owner sign-off of that chart. Where this report differs from doc 50 on elements, follow doc 50.

**Boundary.** The [frontier continent region atlas](31-frontier-continent-region-atlas.md) (31) supplies the later region names. The [lore bible](32-lore-bible-history-timeline.md) (32) covers Concord history. Combat damage formulas (34), material and recipe lists (35), and save schemas (41) belong to their planned reports.

## 1. Reference comparison — verified facts

Sources read on 2026-12-28.

| Reference | Verified fact | Opinion: use in System Lands |
| --- | --- | --- |
| *Old School RuneScape* | Spells require combinations of runes. Players craft runes from essence at runic altars or obtain them through shops and drops; some staves supply elemental runes ([Runes](https://oldschool.runescape.wiki/w/Runes), [Runecraft](https://oldschool.runescape.wiki/w/Runecraft)) | Use physical materials for inscriptions, but pay for ordinary casting with Mana to reduce inventory handling |
| *RuneScape: Dragonwilds* | Players gather rune essence and imbue it into runes at altars or natural vents. Combat magic and utility spells both use runes, and several skills unlock utility spells ([Runecrafting](https://dragonwilds.runescape.wiki/w/Runecrafting), [Magic](https://dragonwilds.runescape.wiki/w/Magic)) | Connect magic to gathering and everyday professions |
| *Divinity: Original Sin 2* | Water can become steam under fire, ice under freezing, or electrified water under shock ([Gamepressure](https://www.gamepressure.com/originalsinii/environmental-effects-and-combinations/zea274)) | Start with two surface reactions and distinct ground patterns |
| *Path of Exile* | Support gems linked to a skill gem modify that skill; some changes trade one benefit for another, such as more damage for a smaller area ([PoE Vault](https://www.poe-vault.com/guides/path-of-exile-beginner-guide-skill-gems)) | Allow at most one modifier Rune per skill and make modifiers sidegrades |
| *Unlimited Power: The Arcane Path* | A reader review describes the protagonist experimenting with skills and combining earth, water, and fire magic learned from scratch. This is a secondary account, not a detailed manual of the novel ([WebNovel review](https://m.webnovel.com/review/17022804406317305/965567584726482944)) | Discover aptitudes through experimentation and meaningful practice |
| *Defiance of the Fall* | Inscriptions empower equipment and form arrays. Arrays are described as circulating energy systems that weaken when their anchors are damaged ([Inscriptions](https://defiance-of-the-fall.fandom.com/wiki/Inscriptions), [Arrays](https://defiance-of-the-fall.fandom.com/wiki/Arrays)) | Separate stored Runes from coordinated Rituals, and make a ritual's anchors visible and breakable |

**Existing setting.** The Lost Concord mastered the complementary arts of Runes and Rituals through widespread education and unusually broad magical aptitude. Its failed continent-scale Threshold Trial used the land as a runic ritual structure for teleportation. The Lost Wanderer has exactly one guaranteed innate Magical Aptitude ([outline §1](../outline.md#1-premise-and-lore)). The Great System measures capability, not morality or legitimacy; nothing here explains what it is.

## 2. Aptitudes and affinities (Q1) — proposal

An **affinity** is the kind of magic a character can shape. **Magical Aptitude** is the hidden innate permission to use one affinity fully. Keep this separate from the Class-scoring term "affinity" in [01 §4.3](01-unified-path-system.md#43-class-path-progress-is-insight-not-a-second-xp-bar), which remains unchanged.

| Proposed affinity | Shape | Uses | Basic skill |
| --- | --- | --- | --- |
| **Fire** | Split triangle | Warmth and fire; separate Light magic comes later (doc 50) | **Warmth Flick**: ranged strike; lights an unlit, unowned or owned campfire |
| **Water** | Two waves | Water, soothing | **Dawn Thread**: a small ranged strike on an enemy, or healing on an ally; choose one target |
| **Earth** | Square with inner bar | Stone, roots, protection | **Root Shield**: temporary shield on self or an adjacent ally |
| **Air** | Three offset strokes | Air, pushing, movement | **Side Gust**: pushes one ordinary enemy or clears one small temporary surface effect |

- Assign the Lost Wanderer's affinity at creation with seeded RNG, equally among the four. It is **exactly one innate Magical Aptitude**. Character creation may offer an optional setting to choose the affinity instead; by default it stays hidden. Innate-trait rerolls affect traits only and do not add or change this aptitude. These choices are separate from the starting 11 stats.
- **Discovery:** examining a practice stone at the Awakening Clearing gives a hint. The first time the player uses the contextual **Sense** action on a magical clue, or enters a fight, the aptitude appears as a queued notice and grants the matching basic skill. If the tutorial is skipped, the aptitude still reveals itself at the ruined village at the latest ([24](24-onboarding-phone-xbox.md)). Reveal it under Status, and store learned Runes in the Journal ([16](16-great-system-ui-titles-quests.md)).
- **Gating:** an aptitude permits specialized magical Class and Profession Paths, affinity skills, and advanced techniques for that affinity. Filter eligible Class candidates first, then apply the existing scoring and offer no more than three. All eight approved starter Paths remain available regardless of affinity. Everyday professions such as farming and trading never require a Magical Aptitude.
- **Other work:** anyone, including a character without a Magical Aptitude, can learn the universal and modifier Runes, use a finished inscribed item, and help with a Ritual. Only a character with the matching affinity can inscribe or cast that affinity's specialized magic.
- **NPCs:** present-day NPCs often have no Magical Aptitude; propose that one in five has one, generated when their detailed record is first needed. Families and houses may pass down Rune knowledge, tools, or lessons, but not a guaranteed affinity. Show an NPC's affinity only after repeated contact or after seeing them use it (decision 19). Creatures show visible magical traits on their compact cards; tamed creatures can show an affinity on their fuller cards.
- Deferred: a later **learned affinity** could let a character use the basic Rune of one additional affinity after study, without creating a second innate aptitude. Do not include this in the first loop.

## 3. Mana and costs (Q2) — proposal

Health, Fatigue, and Mana remain three separate meters. There is no new stat and no separate stamina meter.

| Rule | Proposed tunable value |
| --- | --- |
| Maximum Mana | **30 + 3 × INT** for a character with a Magical Aptitude. Starting INT 5 gives **45**. Other characters can hold a basic pool of **15** for universal Runes and Ritual help |
| Capacity rewards | An existing class resource improvement can add **+10** Mana once. Do not add capacity beyond **120** |
| Regeneration | Starts **3 seconds** after the last cast. **0.5 Mana per second** in combat and **1.5** outside combat. Joining a camp rest gives **3 per second** while that rest lasts |
| Weather and rest | Fatigue at 90 or above halves Mana regeneration. Sleep advances regeneration through simulated time and still consumes food under [18](18-light-survival-camping-wounds.md) |
| Minor skill | **8 Mana**, **1 Fatigue**, **0.6-second** cast, **4-second** cooldown |
| Lesser skill | **12 Mana**, **2 Fatigue**, **0.8-second** cast, **8-second** cooldown |
| Greater skill | **18 Mana**, **3 Fatigue**, **1.2-second** cast, **12-second** cooldown |

- At **0** Mana the character can still walk, attack, block, and use nonmagical skills. The game refuses a cast the character cannot pay for. At Fatigue 90 or above, Greater magical skills are unavailable; Minor and Lesser ones remain usable.
- WIS reduces recovery time before regeneration starts by a proposed 0.1 seconds per WIS point above 5, to a minimum of 1.5 seconds. WIL powers resistance to magical interruption. END and VIT retain their Fatigue and Health roles. Damage formulas remain for doc 34.
- Follow [20 §3](20-party-tactical-combat.md#3-unified-combat-rules-q3--proposal): reserve the cost when casting starts and spend it at release. Interruption before release frees the reservation. A released cast still costs its full amount if it misses. Changing views does not cancel a committed action.
- Pause freezes Mana, casting, and cooldowns. Offline time gives no regeneration or progress (decision 7). Save current Mana; loading, switching characters, or changing equipment never refills it.
- Companions automatically save **12 Mana** for defensive or support skills, as a concrete default for the reserve in [20 §5](20-party-tactical-combat.md). Direct player orders can spend the reserve.
- Healing restores ordinary Health only. It cannot remove lasting injuries; those still require medicine (decision 12). Reviving follows existing adjacent-ally rules.

## 4. Runes (Q3) — proposal

A **Rune** records and holds one magical function. It is a knowledge entry, not an extra skill slot or a progression track.

**Learning.** A character learns a Rune by studying a marked object for **3 seconds**, reading a physical teaching tablet, or taking a lesson from a teacher. Each Rune has at least two sources, and an unowned Valewood source exists for every first-loop Rune. Copying a known Rune onto a tablet creates one physical teaching item and consumes **1 wood**; reading it teaches the reader without teaching anyone else automatically.

| Proposed Rune | Kind | Requirement | Function |
| --- | --- | --- | --- |
| **Mark of Keeping** | Universal | None | Protect a container or structure with a small durability bonus |
| **Mark of Reading** | Universal | None | Make a nearby magical trace visible; does not reveal hidden enemies or undiscovered cells |
| **Mark of Embers** | Affinity | Fire | Stores a brief light or heat effect |
| **Mark of Currents** | Affinity | Water | Stores a wet patch or a small healing effect |
| **Mark of Binding** | Affinity | Earth | Stores a slowing patch or a protective effect |
| **Mark of Passage** | Affinity | Air | Stores a short push; does not teleport |

Propose two modifier Runes, both universal: **Narrowing**, which reduces an area by one tile where possible and shortens cooldown by **1 second**, and **Lingering**, which adds **2 seconds** to a timed effect and raises the cost by **3 Mana**. Each equipped magical skill holds **one** modifier, changed only outside combat. Lingering has no effect on instant strikes and cannot be attached to them. Narrowing applies only to area skills with a radius of at least 2 tiles.

**Inscribing.** Outside combat, the worker physically holds the target and materials. A basic inscription takes **6 seconds**, **6 Mana**, **2 Fatigue**, and **1 stone**. The resulting item goes to the worker's inventory.

| Surface | Proposed limit | Duration |
| --- | --- | --- |
| Weapon, tool, clothing, or other item | **1** Rune; advanced inscribers may add a second | **5** activations, then the Rune fades and the underlying item remains |
| Structure, such as a door or wall | **2** Runes per structure | Until erased, or until the structure is destroyed |
| Land tile | **1** Rune per tile; **3** active land Runes per character | **60 seconds**, or one trigger for a trap-like effect |

The fourth land Rune requires the player to remove an existing one or confirm replacement of the oldest; show which one will disappear. Land Runes never change underlying terrain, `is_walkable`, ownership, or map boundaries. Writing on another person's property is an offense under [13](13-banditry-crime-notoriety.md); notoriety grows only if word spreads. Erasing a Rune outside combat returns no materials. Item Runes activate only when their effect is useful and have a **5-second** cooldown.

**Surface reactions.** Fire on a wet patch creates steam for **3 seconds**, blocking line of sight through that tile. Air on steam clears it. This report originally proposed these two reactions for the first loop; doc 50 §6 now defers all surface reactions until after the first loop. Rain wets outdoor tiles naturally under [29](29-seasons-weather-day-night.md); magic does not change regional weather. No effect spreads through an unlimited number of tiles.

## 5. Rituals (Q4) — proposal

A **Ritual** coordinates known Runes over time to affect a place or several people. Only willing characters who are conscious and standing within **3 tiles** of the center can participate. The lead must know the Ritual; helpers do not need a Magical Aptitude.

| Proposed Ritual | Participants | Time | Cost | Result | Availability |
| --- | --- | --- | --- | --- | --- |
| **Camp Ward** | 1 lead, up to 2 helpers | **15 seconds** | **10 Mana**, **1 wood**, **1 fiber** | Warns the party if a hostile enters a **4-tile** radius for **5 minutes**; does not prevent combat | First loop |
| **Settling Circle** | 1 lead, up to 2 helpers | **20 seconds** | **12 Mana**, **2 stone** | Quiets one small anomaly or restores one optional Concord device | First loop |
| **Shared Mending** | 2–4 | **30 seconds** | **20 Mana**, **1 bandage** plus **1** stone | Gives participants a small temporary shield after a fight; medicine still heals lasting injuries | Deferred |
| **Long Keeping** | 2–4 | **60 seconds** | **30 Mana**, **3 stone**, **2 wood** | Preserves a building's inscribed Runes for **1 day** after damage that would otherwise erase one | Deferred: structures and colonies |

All participants gain **3 Fatigue**. Helpers share the Mana cost equally with the lead; round each helper's share down and give the remainder to the lead, so the total paid never changes. A helper with too little Mana cannot be assigned unless the player assigns that helper's contribution to another participant before starting. Two or more helpers reduce time by **25%**, never below that.

- Prepare Rituals outside combat only. Reserve all materials from specific nearby inventories; companions physically hand them over. Consume materials and Mana when the Ritual **starts**. Under owner decision 30, materials are consumed once the Ritual starts, with no refund if it is interrupted or cancelled after starting; the paid Mana and Fatigue are also lost. Cancelling before the Ritual starts releases the reservations and keeps the materials. Show this rule before starting.
- Damage to the lead, the lead leaving the area, or a participant being downed interrupts the Ritual if the number of remaining participants falls below the minimum. If a helper leaves and the remaining group still meets the minimum, the Ritual continues without a time reduction.
- Breaking a visible anchor ends an active area Ritual. The lead may end their own Ritual safely after completion.
- **Threshold Trials:** a Ritual may prepare a local test site, reveal its existing entrance, or mark the site as ready. Existing progression rules alone decide whether a Trial is available and what it unlocks. Do not add a Trial requirement to any Path. The Bellroot Cistern remains an ordinary vault, not a Threshold Trial ([17 §7](17-exploration-ruins-dungeons-discoveries.md#7-example-the-bellroot-cistern--proposal)).
- The historical continent-scale Trial cannot be restarted. Players cannot teleport by Ritual, and no Ritual creates fast travel (decision 15) or opens a region gate beyond the soft gates of decision 9.

## 6. Magic and Paths (Q5) — proposal

| Path or activity | Proposed relationship | Grade and progress |
| --- | --- | --- |
| **Path of the Waymarker** (new General Path) | Unlocks after studying 2 Runes and completing 1 inscription. Offers modifier Runes as technique rewards | Basic, **5 Tiers**; action steps in a shared slot |
| **Path of the Runewright** (new Profession Path) | Unlocks through the combined activity of gathering stone and inscribing a Rune. Uses **Inscription**, a new proficiency approved by owner decision 38, and existing Construction proficiencies. Teaches inscriptions for items and structures | Basic Profession Path in a shared slot; action steps |
| **Path of the Circle Tender** (new Profession Path) | Unlocks after preparing and completing Rituals with physical materials. Teaches additional Rituals | Deferred; Basic Profession Path |
| **Runecaster** (new Basic Class Path) | Offered to a revealed Magical Aptitude after the existing Class Path offer condition is met. Uses the character's own affinity | Class Path, **5 Tiers**; **Insight only** |
| **Water Mender** (example Advanced Class Path) | Requires Water and completion of Runecaster | Advanced Class Path, **5 Tiers**; Insight only |
| **Keeper of the Still Line** (example rare Elite Class Path) | Follows an advanced magical Class Path; requires a matching aptitude | Rare Elite Class Path, **5 Tiers**; Insight only |
| **Path of the Master Runewright** (example standard Elite Path) | Follows advanced Runewright work | Standard Elite, **3 Tiers** |

- These are proposed additions requiring approval. Leave every unlock, step, and reward of the **eight approved starter Paths** in [01 §11](01-unified-path-system.md#11-starter-valewood-paths-8-approved-paths) unchanged. Hunter and Warden remain fully usable without advanced magic. A Warden may choose to inscribe a shield, and a Hunter may carry an inscribed tool, but neither receives a replacement skill or loses an existing reward.
- Class Paths use only the dedicated Class slot. Other Paths use the existing **4 shared slots**, growing to **6**. Reaching Tier 3 on, or completing, a Profession Path in a shared slot unlocks the dedicated Profession Path slot as in canon. Magic adds no slots.
- Casting, inscribing, and completing Rituals can give steps only to active non-Class Paths that list those actions. Class Paths advance **only through Insight from Tier completions**. Neither Mana nor a physical material is Essence; Essence remains folded into Race Level. Paths unlock techniques but never grant proficiency levels directly.
- Use the four starting skill slots under [01 §8](01-unified-path-system.md#8-skills-slots-evolutions-merges). If no skill slot is free when the basic magical skill is granted, bank it until the player chooses a loadout outside combat. Universal Rune study and inscription are out-of-combat interactions and need no equipped combat skill; active spells still need equipped slots.
- **Evolution:** Warmth Flick at its Minor cap of 10, plus a proof of defeating a Challenging-or-harder enemy with it, offers up to three evolutions based on use: repeated distant hits, casting while protecting an ally, or casting while moving. Show effects and slot costs before choosing.
- **Merge:** Root Shield and Warden's **Brace**, both at level 5 or higher and used together at least 10 times under the existing merge rule, become **Rooted Brace**. It keeps the highest input grade. Show a permanent-merge confirmation; merging cannot copy a modifier or bypass affinity requirements.
- Dormant Paths keep previously learned Runes and permanent rewards. Learned knowledge persists; an inactive skill cannot be cast until equipped again.

## 7. Anomalies and Concord ruins (Q6) — proposal

Use the lore bible's distinction: **corruption** is lasting alteration, a **glitch** is a short irregular interruption or repetition, and an **anomaly** is an area where such effects concentrate.

- **Reading:** anyone sees a physical clue. Mark of Reading highlights the anomaly's boundary and its damaged anchor within **6 tiles**. It does not reveal hidden loot.
- **Stable ruins:** Concord devices can be inspected and operated by any character. A magical character may use an optional shortcut interaction. Every required ruin route, including Bellroot Cistern, remains solvable without a particular affinity and without companions.
- **Unstable magic:** intentionally casting inside a dangerous anomaly shows an **Unstable** warning before confirmation. The player may step outside, wait, or proceed. A proposed **25%** misfire chance in such an area adds **4 Fatigue** and creates a visible pulse on the caster's tile after **1 second**; the caster can move away to avoid minor Health loss. Use saved seeded RNG and roll once per cast.
- **Resolving:** Settling Circle closes a small temporary anomaly early, or stabilizes one persistent or expanding local anomaly if that site allows it. Temporary anomalies still fade on their own. Closing one can leave altered plants or resources, which remain physical items and are generated only once.
- Failed or unstable magic never removes an aptitude, erases a Path, deletes saved data, or causes permanent death. Defeat remains recoverable by default.
- Present instability with slow geometric shifts, repeated sounds, and steady outlines. Avoid flashing lights, gore, and alcohol. Add a reduced-effects setting. No effect changes the shared calendar.

## 8. Limits and anti-exploit rules — proposal

| Risk | Rule |
| --- | --- |
| Stacking | Only the strongest copy of the same Rune or surface effect applies to one target; applying it again refreshes duration. Magical bonuses and any small title bonuses count toward the existing additive **+50%** perk cap. At most one multiplier per kind, capped at **×1.25** |
| Material loops | Erasing, salvaging, or transferring an inscribed item cannot recover inscription materials. Rune slots belong to the physical item and cannot be moved between items |
| Cost loops | No spell, Rune, or Ritual restores Mana to another character. Ritual sharing divides a cost rather than reducing it |
| Progress farming | Cancelled or failed work gives no practice. Use [01 §4.1](01-unified-path-system.md#41-steps): trivial actions give no steps, and repeated actions follow the 60-second throttle. Self-casting and repeated healing at full Health give no progress. Insight remains one-time |
| Save manipulation | Save current Mana, charges, active effects, and seeded outcomes. Rebuilding reservations on load must revalidate an unfinished action once; an interrupted start cannot charge or produce twice ([02](02-portability-architecture.md)) |
| Unfair knowledge or control | Magic reveals only defined traces. It cannot control NPCs, change recruitment willingness, erase crime reports, or cross private boundaries without consequences |
| Performance | Limit the first loop to **12** active surface or land effects in the active area. Remove the oldest temporary effect with a visible fade. Unloaded cells store elapsed simulation time and resolve expired effects when revisited; no offline progress |
| Authority | The server validates intent, affinity, range, line of sight, cost, and materials once per action under [20](20-party-tactical-combat.md) |

## 9. Phone and Xbox controls (Q7) — proposal

| Action | Phone | Xbox |
| --- | --- | --- |
| Cast | Tap one of the equipped skill buttons beside the right-hand controls, each at least 48dp. A single tap selects a visible target; tap **Cast** to confirm or **Cancel** to leave | Add **Use skill** to the existing order radial. Choose with the left stick or D-pad, press **A**, select a target, and press **A** again. **B** cancels |
| Aim in first or third person | Aim at the reticle with existing gentle assistance, or tap a visible target | Use the right stick or cycle visible targets; confirm separately with **A** |
| Plan in top-down | Select a character, choose a skill, and tap a known target to queue it | Select with the existing ground reticle and queue the skill |
| Inscribe | Open the item or long-press a ground tile, choose **Inscribe**, select a Rune, preview, then confirm | Use the item menu or interact menu; **A** confirms, **B** goes back |
| Prepare a Ritual | **Inscribe** menu also lists Rituals. Choose a template, tap proposed anchor positions, assign nearby helpers from a list, and confirm | Place anchors with the ground reticle, cycle participants with D-pad, and confirm on a summary screen |

Show cost, range, duration, and any instability before confirmation. Invalid targets use a cross and a short reason, not color alone. No drawing gestures or timed tracing are required. Extend the existing controls in [06](06-camera-controls-ux.md) without replacing bumpers used to cycle party members. Opening a casting menu **does not pause**; in top-down, the player presses the separate pause control to plan (decision 5). The existing optional auto-pause setting remains available.

## 10. First-loop cut list — proposal

| First loop: Valewood opening and small-party adventuring | Deferred |
| --- | --- |
| Four affinities, one innate aptitude, and one basic skill for each | Learned additional affinities and advanced magical Classes |
| Waymarker, Runewright, and Runecaster as optional Paths | Circle Tender, advanced and Elite magical Paths |
| Six main Runes and two modifiers | Larger Rune combinations and second item Rune slots |
| Item inscriptions and limited land Runes | Business production, automated workshops, colony wards, and defensive raid magic |
| Two solo-capable Rituals: Camp Ward and Settling Circle | Shared Mending, Long Keeping, and Rituals at Threshold Trial sites |
| Two surface reactions | Additional elemental reactions |
| Optional clues in existing Valewood ruins, Bellroot Cistern, and one small anomaly | Other regions, Sennavar Convergence, and large anomaly complexes |
| On-foot casting | Mounted casting, built after on-foot combat (decision 16) |

Introduce the aptitude optionally at the Awakening Clearing, the first cast around the ruined village, and inscription and Camp Ward at the first camp or in Asterisk. Provide the stone, wood, and fiber needed through ordinary nearby resources. Use Roblox blocks, cylinders, and wedges for anchors and Rune shapes. No part of magic requires Robux. Founding a settlement is never required to learn or practice magic.

## 11. Open questions for the owner

1. Are four affinities suitable, and should the player be able to choose an affinity during creation or always receive a hidden one?
2. Should later progression allow one learned additional affinity?
3. ~~Should starting a Ritual consume Mana and materials immediately, with the partial material return described above, or should all payment occur at completion?~~ Resolved by decision 30: materials are consumed at the start, with no refund if the Ritual is interrupted; cancelling before the start keeps them.
4. Should every character have the basic 15-Mana pool for universal Runes?
5. Are the proposed new magical Paths suitable additions to the eight approved starter Paths?
