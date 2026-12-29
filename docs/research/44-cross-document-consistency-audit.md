# 44 — Cross-document consistency audit

> **Decision 62 (owner, 2026-12-28):** Perception (stat ID `PERCEPTION`) is the 12th core stat. Where this document lists 11 stats or derives awareness or Observation checks from WIS, [vision §5](../vision.md#5-decisions--owner-2026-12-28) and the [first-loop spec §3.4](../design/first-loop-spec.md#34-character-stats-proficiencies-and-skills) now govern: the 12 stats are STR, DEX, CON, WIS, INT, END, CHA, VITALITY, AGILITY, REFLEX, WILLPOWER and PERCEPTION, and a person's Perception = K(PERCEPTION) + Observation − 1.

**Target file:** `docs/research/44-cross-document-consistency-audit.md`
**Scope:** System Lands (RBX) only.
**Status:** **This entire report is a proposal pending owner sign-off.** Every new name, rule, value, classification, resolution, and glossary entry below is a **proposal** pending owner sign-off. Owner decisions in [docs/vision.md §5](../vision.md#5-decisions--owner-2026-12-28) remain the authority.

## 1. Scope of review and precedence

This audit compares [docs/vision.md](../vision.md), including owner decisions 1–27 and the open questions in §8, [docs/outline.md](../outline.md), and research docs 01–43, including the original lore summary in [05](05-original-system-lands-audit.md). Docs 01–36 were read from `main`, and docs 37–43 from the reports published alongside this audit.

Research documents reviewed: [01](01-unified-path-system.md), [02](02-portability-architecture.md), [03](03-external-agent-briefs.md), [04](04-roblox-camera-controls-streaming.md), [05](05-original-system-lands-audit.md), [06](06-camera-controls-ux.md), [07](07-progression-pacing-economy.md), [08](08-valewood-art-direction.md), [09](09-party-adventuring-core-loop.md), [10](10-topdown-pause-planning-ux.md), [11](11-region-world-streaming.md), [12](12-npc-party-ai-offscreen-simulation.md), [13](13-banditry-crime-notoriety.md), [14](14-craft-houses-merchant-guilds.md), [15](15-companions-recruitment-relationships.md), [16](16-great-system-ui-titles-quests.md), [17](17-exploration-ruins-dungeons-discoveries.md), [18](18-light-survival-camping-wounds.md), [19](19-colony-campsite-to-kingdom.md), [20](20-party-tactical-combat.md), [21](21-world-persistence-datastores.md), [22](22-factions-diplomacy-territory.md), [23](23-living-world-storyteller-events.md), [24](24-onboarding-phone-xbox.md), [25](25-law-justice-guards-trials.md), [26](26-mounts-caravans-travel-logistics.md), [27](27-npc-lives-status-recruitment.md), [28](28-creatures-ecosystems-taming.md), [29](29-seasons-weather-day-night.md), [30](30-colony-defense-walls-garrisons-sieges.md), [31](31-frontier-continent-region-atlas.md), [32](32-lore-bible-history-timeline.md), [33](33-runes-rituals-magic-system.md), [34](34-stats-combat-formulas-balance.md), [35](35-items-crafting-recipe-catalog.md), [36](36-economy-and-trade.md), [37](37-cultures-clans-houses-naming.md), [38](38-valewood-first-loop-quest-content-catalog.md), [39](39-ui-ux-wireframes-spec.md), [40](40-audio-music-direction.md), [41](41-data-schemas-save-format.md), [42](42-technical-prototypes-performance-budget.md), [43](43-accessibility-and-controls.md).

The discrepancies summarized below are **verified findings from those documents**. Some are direct contradictions; others are gaps or compatible proposals that need one shared wording. All resolutions are **opinions or proposals**. This audit itself changes no other document. The [resolution log](44a-audit-resolutions.md) records which fixes have since been applied and which entries await the owner.

Proposed precedence:

1. Owner decisions in vision §5, including the signed-off rules in vision §6.
2. The signed-off Path system in [01](01-unified-path-system.md) and the inherited invariants in [02 §1.1](02-portability-architecture.md#11-inherited-system-lands-invariants), which vision §6 preserves.
3. Other statements in the vision and the current outline. The outline says the vision wins if they differ.
4. Current research proposals. A more specific document on a topic wins only where it does not contradict the levels above.
5. Historical material in 05, including prototype values in §3. The legacy Wildwood workbook is not canon (05 §6).

## 2. Documentation practice — verified facts

- Architecture decision records are short, numbered descriptions of one decision, with context, status, and consequences. A reversed decision is retained and marked as superseded, and numbers are not reused ([Documenting Architecture Decisions](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions)). A collection of such records forms a decision log ([Architectural Decision Records](https://adr.github.io/)).
- Reference documentation is useful when it is consistent, uses standard patterns, and follows the structure of what it describes ([Diátaxis: reference](https://diataxis.fr/reference/)).

**Proposal:** keep vision §5 as the single owner decision log, adding each new decision under a new number and marking any replaced decision as superseded. Apply each approved resolution to every cited document, and replace answered open questions with a link to the decision. Review each new document against the glossary and the affected documents before sign-off.

## 3. Conflict table

There are **14** entries that need an owner decision and **48** that the lead can resolve. A13 and A25 are two records of the same Leadership question.

| ID | Topic | Documents and discrepancy | Proposed resolution and winning source | Decides |
| --- | --- | --- | --- | --- |
| A01 | Lore summary | 05 §1 gives brief lore; outline §1 and 32 §1 give more detail. | Outline wins as the fuller summary, because it combines the original lore with later owner decisions. Add a cross-reference from 05. This is a gap, not a contradiction. | Lead |
| A02 | Threshold Trials | 05 §1: Threshold Trials gate higher progression. Outline §1: they test readiness, including possible settlement gates. 32 §3 and §4 distinguish the historical teleportation Trial. | Outline §1 and 05 §1 can both stand if Trials test readiness only where the current design already names a gate. Call the historical event the continent-scale Threshold Trial. Add no new Path or character locks. | Lead |
| A03 | Asterisk guilds | Outline §1 names an Adventurers' Guild Outpost; 05 §1 and others use Guild Outpost. Outline §2 and 22 §2 place the Asterisk Survey Guild there. 32 §4 says the Survey Guild mapped routes for the Adventurers' Guild. | Make the Asterisk Survey Guild a separate partner organization sharing an outpost owned by the Adventurers' Guild. This keeps the Survey Guild's own faction standing in 22 §2. Use the full title on first mention and Guild Outpost afterward. | **Owner** |
| A04 | Rediscovered continent | Outline §1 calls the continent rediscovered while native peoples live there; 32 §4 treats the word as the newcomers' view. | Adopt 32 §4 because it preserves both facts. Use rediscovered only as the outsiders' term, and let native dialogue challenge it. | Lead |
| A05 | Families and generations | 27 §4 labels births later and §8 lists births and aging as later optional systems. Vision §5, decision 27, and outline §7 record that the original design deferred generations, romance, marriage, children, and bloodlines. | Vision decisions 22 and 27 win. Include coarse births and aging, families, clans, and houses from the start, using 37 §8 and 41 §7. Defer only large succession disputes and other extended features. | Lead |
| A06 | Secret harm and recruitment | 27 §4 and its worked example in §7 say player-caused harm never improves recruitment. 38 §6 follows decision 21. | Vision decision 21 wins. Allow undiscovered harm to ease recruitment, with a nonzero chance of discovery and lasting consequences. Keep harm non-graphic and never bypass Home Again. Rewrite the example in 27 §7. | Lead |
| A07 | Anomaly behavior | 17 §2–§3 describes ruins and vaults without defining anomalies. Outline §2 describes anomaly zones; 32 §5 defines corruption, glitches, and anomalies. | Use 32 §5, limited by outline §2: anomalies can be temporary, persistent, or expanding. This fills a gap without changing 17's vault layout. | Lead |
| A08 | Concord descendants | 31 §2 does not define native groups as Concord descendants. 32 §2 and §4 propose that some native communities descend partly from Concord survivors. | Approve a limited version of 32 §4: some communities have partial descent, others lived beyond Concord centers, and no culture is entirely defined by it. Until approved, keep the question open as in 31 and present only in-world beliefs, as 37 §2 does. | **Owner** |
| A09 | Interrupted Rituals | 02 §1.1: committed cycles do not refund consumed inputs. 33 §5 returns half of each material, rounded down, after an interrupted Ritual. | 02 wins because vision §6 preserves its invariants. Do not return materials already consumed. Allow cancellation before starting to release reservations. If the owner wants partial recovery, record it as an explicit exception with physical accounting. | **Owner** |
| A10 | Titles | 16 §4 and §7 propose recognition-only titles. 33 §8 and 34 §3 include small title bonuses under existing caps. | Vision decision 6 wins. Give every title a small situational bonus from the first loop, counting toward existing perk caps. Keep recognition-only achievements distinct from titles. | Lead |
| A11 | Existence of lasting injuries | 18 §5, §6, and §8 make lasting injuries a later, harsher-setting option and limit Relaxed wounds to bruises. 15 §5 and §7 also defer lasting injuries. 34 §6 enables them. | Vision decision 12 wins. Remove the optional and later labels from 18 §5, §6, and §8 and from 15 §5 and §7. In all settings, including Relaxed, allow one lasting injury alongside one ordinary wound from the first loop, after the exempt first tutorial fight. Halve chance and penalties on Relaxed as 34 §6 proposes. | Lead |
| A12 | Treatment of lasting injuries | 18 §5: natural recovery is possible, medicine shortens recovery, and lasting injuries can be reduced by healers or braced. 34 §6: only medicine fully heals lasting injuries. | Correct 18 §5: ordinary wounds still heal naturally; lasting injuries require medicine to heal fully, using 34 §6. Without medicine, the character can still travel, craft, or take support roles. A brace masks the combat penalty without curing (35 §6). | **Owner** |
| A13 | Starting party and Leadership | 05 §3 allows only the leader without Leadership; 09 §1 and §3 and 34 §7 start with a growing party. 01 §11.6 calls Leadership grant-only and mentions Outpost appointment. Vision §6 says the prototype caps are not final. | Grant Leadership 1 early through rescuing Gareth or recruiting another companion, as 38 §4 proposes, and keep Outpost appointment as another grant. Founding an Outpost is optional, so it cannot be the only source. Use prototype caps as tunable values. | **Owner** |
| A14 | Tamed creatures and mounts | 28 §5 gives one separate travelling creature slot for tamed creatures; 26 §3 defines purchased riding mounts without that slot. 34 §7 adds 0.5 encounter budget for a fighting tamed creature. | Use one creature slot per travelling tamed or purchased riding creature. A mount the player rides still occupies that slot, so buying a mount does not bypass the limit. Keep human Leadership caps unchanged and count only fighting creatures in encounter budgets. | **Owner** |
| A15 | Region bands and material tiers | 31 §2 defines danger bands Low, Moderate, High, and Severe. 35 §2 defines four supply tiers by visiting order. | Keep both names under their own definitions. Neither is a Path Tier or a hard gate (decision 9). Label supply categories supply tiers, not region tiers. | Lead |
| A16 | Inscription proficiency | 05 §1 lists the current proficiencies. 33 §6 adds Inscription for the Path of the Runewright. 35 §3 reuses Stoneworking and Bushcraft for mining and fishing. | Approve Inscription as an additional proficiency, as proposed in 33 §6. Keep 35 §3's reuse of existing proficiencies for mining and fishing; do not add Mining or Fishing proficiencies in the first loop. | **Owner** |
| A17 | Crafting weights | 05 §3 lists sharpened stone and stone knife weights below their inputs. 35 §7 keeps those weights and records waste. | 35 wins as a clarification of 05. Record waste as a consumed-material loss and keep item weights unchanged. | Lead |
| A18 | Outpost storage crate | 19 §2 adds a storage crate to the Permanent Outpost. 05 §3 and 35 §6 list only 6 wood, 4 stone, and 4 fiber for the Outpost; 35 §6 gives the crate a separate recipe. | Use separate construction for the Outpost and the crate, following 05 and 35. Change 19 §2 to say the crate is built separately. | Lead |
| A19 | Carry capacity | 26 §2 defines C as one normal character's capacity. 35 §7 sets a fixed C of 30 and varies personal capacity with STR. | Use 35 §7: C is a fixed transport unit, and personal capacity is character-specific. Rename C to base transport capacity in text to avoid implying every character carries the same amount. | Lead |
| A20 | Combined armor | 35 §4 defines body armor ranges and separate shield bonuses; §7 adds quality bonuses and caps total equipped Armor at 40. | Keep 35 §4 ranges as base body values. Calculate body plus shield plus quality, then apply the total cap of 40. Add this clarification to 35 §4. | Lead |
| A21 | Asterisk workbench | 14 §10 defers renting an Asterisk workbench until after the first loop. 35 §5 offers free use of an existing workbench during the opening. | Allow free personal crafting at the existing Asterisk workbench in the first loop, following 35 §5. Keep 14 §10 for the later rental business with storage, hiring, and automated bills. Camp workbenches remain available. | **Owner** |
| A22 | Currency | 05 §6 warns against adopting legacy workbook currency or prices. 36 §2 proposes tallies, and §7 allows capped external currency inflows. | Approve tallies as a new currency, since 05 §6 restricts only the legacy workbook. Keep barter. Approve a small capped inflow only if tests show shortages; otherwise start with the initial supply. | **Owner** |
| A23 | Fines | 25 §3 uses relative fine units. 36 §2 converts each unit to 5 tallies. | Adopt 5 tallies per fine unit if tallies are approved, keeping non-monetary penalties. Law and fines remain a later play style. | **Owner** |
| A24 | NPC aging | Vision decision 25 sets a 56-day year. 32 §4 uses historical years After the Breaking. 37 §5 ages NPCs one life-year every 7 simulation days; 41 §7 saves that clock. | Approve the separate family clock so generations change visibly during play. Display character ages as life-years, and keep the calendar and historical dating in decision 25's 56-day years. Label the two units clearly and save the chosen rule, as 41 §7 proposes. | **Owner** |
| A25 | Timing of Leadership grant | 38 §4 grants Leadership 1 when Gareth first joins temporarily, or at an earlier first permanent recruitment. 01 §7.3 says Leadership is grant-only. | Same decision as A13: grant Leadership once, at the first of those events. If the player skips guidance, the same story events still grant it. Granting it does not make Gareth permanent. | **Owner** |
| A26 | First fight and rescue | 24 §2 places the first fight at the ruined village. 38 §2 adds an optional earlier fight with Gareth's captor and lets the player fight or retreat around the village hound. | Use 38 §2 with 24 §2: keep the opening order of outline §1. Trigger the guided combat lesson at the first actual fight, usually the village. If the player avoids combat, keep offering an optional practice lesson later. Update 24's step label from First fight to Village encounter. | Lead |
| A27 | Generated quest templates | 16 §7 limits the first loop to one simple procedural template. 38 §4 uses The Missing Cart and catalogs other templates. | 16 §7 sets the first-loop limit and 38 §4 already respects it. Build The Missing Cart first; add the others only after it works. All generated quests come from real world events (decision 8). | Lead |
| A28 | Destruction of Gareth's village | 32 §9 leaves the destroyer open. 38 §2 proposes that a splinter band of Red Gulch Barkcutters razed Fenrahollow after residents refused a toll. 22 §2 describes Barkcutters collecting tolls and taking cargo. | Approve 38 §2, attributing the fire to one splinter band rather than every Barkcutter. Document the escalation in 22 §2. Home Again in 38 §3 depends on this village, so decide before building that quest. | **Owner** |
| A29 | Pause on entering top-down | 06 §3 and §4 pause when entering top-down by default. 10 §2 also enters pause through an optional setting. 39 §5 never pauses on switching. | Vision decision 5 wins. Remove pause-on-entry defaults and the automatic option from 06 and 10; switching views never pauses. The player pauses with a separate control. Close the related questions in 06 §6 and 10 §8. | Lead |
| A30 | Creature status cards | 28 introduction proposes compact cards for tamed creatures and asks whether wild animals need full Path histories. 39 §2 and §3 follow decision 24. | Vision decision 24 wins. Every creature gets a compact card; tamed creatures get a fuller card. Update 28's introduction and do not require full wild-animal Path histories. | Lead |
| A31 | Controller tabs | 01 §10 and 16 §6 use bumpers to switch tabs. 39 §9 gives innermost tabs priority. In command view, 06 §3 and 10 §2 use bumpers for party selection. | Adopt 39 §9 for menus. Keep 06 §3 in command view: bumpers select party members only when no System menu is open. Show the current action in controller prompts. | Lead |
| A32 | Item handover | 26 §2 walks separated characters together before transferring. 39 §6 disables confirmation and says Move closer. | Combine them: add a player-chosen **Walk over** action to 39 §6 that moves the giver under 26 §2, then asks for confirmation. Keep confirmation disabled while the characters are apart. | Lead |
| A33 | Mounted combat in combat and UI | 34 §7 and §9 call mounted combat deferred. 39 §9 puts its controls among deferred items. 33 §10 correctly schedules mounted casting after on-foot combat. Vision §8 still asks whether mounted combat ships in the first playable or right after it. | Vision decision 16 wins. Mark mounted combat as included from the start, in a separate phase built after on-foot party combat is solid; it need not block the first playable. Add 33 §10's phase wording to 34 and 39, and clarify vision §8. | Lead |
| A34 | Riding mounts and transport timing | 26 §3 says riders dismount when combat starts and mounted combat is deferred. 26 §7 puts riding mounts in later adventuring and mounted combat under further deferred. 40 §6, 41 §2, 42 §2, and 43 §2 provide for a mounted phase. | Vision decision 16 wins. Create a mounted phase directly after on-foot combat and move riding mounts and mounted combat into it. Treat dismounting only as transitional behavior for builds made before that phase. Leave paid carriages later (decision 15). | Lead |
| A35 | World save slots | 21 §10 allows the first loop to show one visible slot. 41 §4 shows all three. | Vision decision 13 wins. Show three slots from the start. Never transfer characters or items between worlds. | Lead |
| A36 | Saved reservations | 02 §1.1 rebuilds runtime reservations on load. 21 §8 and 41 §2–§3 save committed claims and rebuild runtime reservations. | Keep 02 as the invariant and use 41's distinction: persist committed job and quest claims as authoritative data, rebuild derived runtime reservations from them, and release uncommitted claims. Add one clarifying sentence to each of the three documents. | Lead |
| A37 | Unseen NPC records | 27 §3 generates individual records on first meeting or inspection. 41 §7 adds cohorts and minimal lineage records for unseen births, deaths, marriages, and inheritance. | Use 41 §7 with 27 §3. It supports decisions 10, 22, and 27 at low cost. Generate full details only when needed, applying saved lineage and life events first. | Lead |
| A38 | Seasonal presentation | 29 §2 and its staging in §8 keep the first Valewood version visually in spring and place seasons, snow, and storms later. 40 §3 and §6 defer snow audio. | Keep the shared 56-day calendar and four seasons from the start (decision 25). Add simple seasonal changes when the calendar passes spring, and defer elaborate festivals, crop effects, and most extra audio. Update 29 §2 and §8 and 40 §6 accordingly. | Lead |
| A39 | Performance benchmark party | 12 §7 labels its first benchmark first loop but uses six characters. 12 §2 caps full rigs at 24 globally, counting party members first. 42 §3 separates three-character and six-character tests. | Use 42 §3. Rename 12 §7's six-character test as a stress test and count party members within the 24 full rigs, as 12 §2 specifies. These are compatible test cases. | Lead |
| A40 | Offline business progress | 14 §9 proposes optional offline progression for a later owner decision; §10 lists it as deferred. | Vision decision 7 wins. Remove optional offline progression from 14 §9 and §10. No progress occurs offline. | Lead |
| A41 | Conditional raid warning | 19 §5 warns the player at least one simulation day ahead only when scouts or messengers can detect the threat. 30, at the end of §8, still treats remote changes to defense presets as an open question. | Vision decisions 11 and 26 win. Every colony raid warns the player first; if scouts detect it late, still give a shorter warning. Every warning offers remote defense presets. Colonies remain a later play style. | Lead |
| A42 | Automatic pause defaults | 10 §4 proposes automatic combat pauses on by default. 43 §6 sets them off by default, except optional auto-pause in the opening's first fights. | Use 43 §6, which keeps pause under player control in line with decision 5 and preserves the optional tutorial auto-pause of decision 17. | Lead |
| A43 | Build order after the first loop | Outline §6 gives banditry and businesses, then colonies, then more regions. Vision §8 still lists this order as open. Outline §6 says its order follows the owner's latest direction. | Add the order from outline §6 to vision §5 and remove the duplicate open question from vision §8, if the owner confirms. Keep the first loop as small-party adventuring (decision 2). | **Owner** |
| A44 | Settled questions still listed as open | 27 §9 still asks whether reformed bandits can be recruited, whether births and aging exist, and whether everyday professions should be added. | Close those questions with decisions 20, 22, and 23, retaining only unanswered details such as the aging rate. | Lead |

### Original audit conflicts

These retain their IDs from 05 §2. C03 and C07 were already resolved by the owner; the other thirteen were listed as remaining.

| ID | Topic | Documents and discrepancy | Proposed resolution and winning source | Decides |
| --- | --- | --- | --- | --- |
| C01 | Cell size | 05 §2: legacy 20×20, older 25×25, current 32×32 tiles. Outline §2 and 11 §1 use 32×32. | Outline §2 and 11 §1 win: use 32×32-tile Local Cells and tile-by-tile movement because current world and save designs use them. | Lead |
| C02 | Stat count | 05 §2: some documents list 10 core stats and omit AGILITY. 01 §7.1 and 05 §1 list 11. | 01 wins: keep all 11 stats as signed-off canon, with DEX, AGILITY, and REFLEX separate. | Lead |
| C03 | Gareth Ashwood | 05 §2 C03 records the original disagreement. Vision §6, outline §1 and §7, and 38 §2–§3 agree. | Already resolved by the owner. Gareth is temporary in the tutorial and permanently joins only after **Home Again**. Founding a settlement stays optional. | Lead |
| C04 | Roadblock | 05 §2: an older document calls the roadblock open; later design uses a clearable fallen tree. 38 §2 has a fallen tree on the main track with a way around. | 05 §5 and 38 §2 win: every Fallen Tree is a clearable roadblock, consistent with soft gates (decision 9). | Lead |
| C05 | Camera rotation | 05 §2: older directional rotation versus a stationary overhead camera. 06 §3 proposes stepped rotation; 06 §6 leaves the choice open. | Adopt 06 §3: stepped quarter turns that reproject the real 3D view, plus reset rotation. This is the specific design for the current 3D camera. | Lead |
| C06 | Time speeds | 05 §2 and §3: prototype 10×; speeds above 5× are locked until Village tier. 19 §2 repeats this. | 05 §3 wins: offer Pause, 1×, 2×, and 5× in the first loop. Keep 10× for testing only. | Lead |
| C07 | Combat model | 05 §2 C07: real-time combat with tactical pause versus turn-based combat. Vision §3 and §5, decision 5. | Already resolved by the owner: real-time with tactical pause. Positions carry into combat without free repositioning. | Lead |
| C08 | Cross-cell roads | 05 §2: an older summary says cross-cell roads are unsupported. 11 §2 and outline §2 describe continuous roads. | Outline §2 and 11 §2 win: keep roads continuous across cells and regions, and check routes and visuals during implementation. | Lead |
| C09 | Split-party movement | 05 §2: older documents limit split parties across cells; later prototypes allow individual and multi-hop routes. 12 §2 and §8 and 26 §2 already assume separate movement. | Allow individual party members to cross cells and follow multi-hop routes in the first loop, keeping separate inventories and sharing discovery under 17 §4. Defer larger independent expeditions. | Lead |
| C10 | Ford topology | 05 §2 and §5: 24-tile slab default versus the recommended Natural Gravel Run. | Keep the 24-tile slab default from 05 §5. Change it only after approval and with save relocation if any saved world uses it. | Lead |
| C11 | Art palette | 05 §2: neutral recolorable tiles versus restrained color modulation. 05 §5 and 08 §3 use continuous ground. | 05 §5 and 08 §3 win: use continuous ground with restrained color variation, respecting 05's readability values and 43 §3–§4 accessibility cues. | Lead |
| C12 | Art experiments | 05 §2: newer road and transition art experiments were never integrated. | 05 §2 wins: integrate an experiment only after a separate review against traversal, readability, and phone and Xbox performance. | Lead |
| C13 | Proficiencies and hunger | 05 §2: older statements call Leadership the only proficiency or say stats, hunger, and proficiencies have no effect. 01 §2 and §7 and 18 §2 define current behavior. | 01 §2 and §7 and 18 §2 win: stats, hunger, and proficiencies affect gameplay; Leadership limits party size. Hunger is in scope and thirst is not. | Lead |
| C14 | Device testing | 05 §2: automated or static tests versus real-device proof. 42 §4 requires live phone and Xbox sessions. | 05 §2 and 42 §4 agree: use automated checks for preliminary verification and require real phone and Xbox tests before accepting the first loop. | Lead |
| C15 | Source precedence | 05 §2: older onboarding documents disagree about source precedence. | 05 §2 wins: owner decisions first, then signed-off canon and current design documents. Use the order in section 1 of this report. | Lead |

### Overrides recorded in outline §7

| ID | Topic | Documents and discrepancy | Proposed resolution and winning source | Decides |
| --- | --- | --- | --- | --- |
| O1 | Generations, families, clans, and houses | Outline §7; vision §5, decisions 22 and 27. See also A05. | Vision decisions 22 and 27 win over the original design. Births, aging, families, clans, and houses exist from the start, with compact lineage records and coarse ticks. | Lead |
| O2 | Length of the year | Outline §7; vision §5, decision 25; 29 §2. | Vision decision 25 wins: 20-minute days and a 56-day year with four 14-day seasons replace the earlier 28-day year. See A24 for the separate aging proposal. | Lead |
| O3 | Gareth and permanent recruitment | Outline §7; vision §6; 05 §2 C03. | Vision §6 wins. This duplicates C03. | Lead |

## 4. Decisions for the owner

Resolve these before building the affected systems. A13 includes A25. A23 can wait until law and justice are built, and A43 can wait until after the first-loop plan.

- **A03 — Asterisk guilds.**
- **A08 — Concord descendants.**
- **A09 — Interrupted Rituals.**
- **A12 — Treatment of lasting injuries.**
- **A13 — Starting party and Leadership.**
- **A14 — Tamed creatures and mounts.**
- **A16 — Inscription proficiency.**
- **A21 — Asterisk workbench.**
- **A22 — Currency.**
- **A23 — Fines.**
- **A24 — NPC aging.**
- **A28 — Destruction of Gareth's village.**
- **A43 — Build order after the first loop.**

## 5. Conflicts the lead can resolve

No new owner decision is needed for: **A01, A02, A04, A05, A06, A07, A10, A11, A15, A17, A18, A19, A20, A26, A27, A29, A30, A31, A32, A33, A34, A35, A36, A37, A38, A39, A40, A41, A42, A44, C01, C02, C03, C04, C05, C06, C07, C08, C09, C10, C11, C12, C13, C14, C15, O1, O2, O3**. These either apply an existing owner decision or signed-off rule, or clarify terminology and presentation between compatible proposals. Priority corrections are families (A05), secret harm (A06), titles (A10), lasting injuries (A11), top-down pause (A29), mounted combat (A33, A34), and world saves (A35).

## 6. Terminology glossary — proposal

| Canonical term | Meaning and terms to avoid |
| --- | --- |
| **System Lands (RBX)** | The game. Use **Wildwood** only for its historical name. |
| **Great System** | In-world interface and rules. It measures capability, not morality or legitimacy; its origin and purpose are unknown. |
| **Lost Concord**; **Runes**; **Rituals** | The lost civilization and its complementary arts. Capitalize Runes and Rituals when naming the arts. |
| **Threshold Trial** | A test of readiness. Call the failed historical event the **continent-scale Threshold Trial**. **The Breaking** and **AB** (After the Breaking) are proposed later scholarly terms. |
| **Corruption**; **Glitch**; **Anomaly** | Lasting alteration; short interruption or repetition; an area where unusual effects concentrate. Corruption does not imply moral guilt. |
| **Lost Wanderer** | The Concord-era player character displaced forward in time. |
| **Awakening Clearing**; **Valewood**; **Ancient Forest** | Starting place; coastal starter forest region; rare forest variant, not its own region. Use **frontier continent** until a name is approved. |
| **Gareth Ashwood**; **Home Again** | Temporary tutorial teammate; his personal quest, required for permanent recruitment. **Fenrahollow** is the proposed name of his ruined village. |
| **Asterisk**; **Adventurers' Guild**; **Asterisk Survey Guild** | Asterisk is the Adventurers' Guild Outpost, shortened to **Guild Outpost** after first mention. Use the full Survey Guild name on first mention. |
| **World → Region → Local Cell → Tile** | Spatial hierarchy. A Local Cell is 32×32 tiles. |
| **Danger band**; **supply tier**; **gear tier**; **Path Tier** | Four separate meanings. Capitalize **Tier** for Path Tiers. Danger bands: Low, Moderate, High, Severe. |
| **Path**; **Class Path**; **Profession Path**; **General Path**; **Solo Path**; **Party Path** | Progression tracks. Four shared slots plus one Class slot at first, growing to six shared slots; the dedicated Profession Path slot unlocks on reaching Tier 3 of, or completing, a Profession Path in a shared slot. |
| **Basic**; **Advanced**; **Elite** | Path grades. Basic, Advanced, and rare Elite Class Paths have 5 Tiers; standard Elite Paths have 3. |
| **Proficiency**; **skill**; **Insight**; **Race Level** | Proficiencies are underlying action-growth tracks; skills are discrete abilities. Insight advances only Class Paths. Essence is folded into Race Level. There is no generic character level. |
| **Stats** | STR, DEX, CON, WIS, INT, END, CHA, VITALITY, AGILITY, REFLEX, WILLPOWER. |
| **Health**; **Fatigue**; **Mana**; **hunger** | Separate condition values. There is no thirst. |
| **Leadership** | Grant-only proficiency limiting party size. Use **head of house** for a clan or house office. |
| **Title** | A Great System recognition granting a small situational bonus. Distinct from a social office or a recognition-only achievement. |
| **First-person**; **third-person**; **top-down** | The three camera views. Use **Direct Control** for the first two and **Party Command** for top-down as the perspective names. **Tactical pause** starts through the pause control or an enabled auto-pause assist. |
| **Downed**; **lasting injury** | Downed is the recoverable defeat state. A lasting injury is a non-graphic condition that medicine can heal. Avoid **permanent injury**. |
| **Household**; **family**; **clan**; **house**; **faction** | Household: people living together. Family: lineage and kinship. Clan and house: social and political groups. Faction: an organization with its own standing. |
| **Day**; **season**; **year**; **life-year** | A day is 20 real minutes; a season is 14 days; a year is 56 days. **Life-year** is the proposed separate unit of NPC aging. |
| **Tally** / **tallies**; **C** | Proposed currency; proposed base transport unit of 30 weight units. Neither is approved yet. |
| **Notoriety**; **standing** | Notoriety rises only when word of a crime spreads. Standing is a faction's attitude toward the player. |
| **World save slot** | One of three independent worlds. Distinct from Path slots and creature slots. |
| **First loop**; **mounted phase**; **deferred** | First loop: Valewood opening and small-party adventuring. Mounted phase: included from the start and built after on-foot party combat. Deferred: later law, businesses, colonies, other regions, and other continents. |

## 7. Readiness assessment — proposal

The research is **consistent enough to start the build plan for the first loop**: the Valewood opening from the Awakening Clearing to Asterisk, followed by small-party adventuring. Combat, Path progression, Valewood geography, Gareth's role, saves, and the calendar have clear authorities. Before implementing the affected parts, the owner should decide A03, A08, A09, A12, A13 and A25, A21, A22, A24, and A28, and the lead should correct the passages that contradict owner decisions.

Still missing:

- A fixed tile size in studs. The introduction of 04 and 11 §7 treat 4 studs as an assumption. Choose one before laying out Valewood; 4 studs is the proposed baseline, subject to testing.
- A single approved first-loop cut list combining 09, 24, 34–43, and the corrections in this audit. Families, lasting injuries, and titles must appear in it.
- Final Leadership caps, the Race Level growth formula, and the interaction between Paths and aptitudes (05 §1 and §3; vision §8).
- What automatic troops do when a plan ends, and who controls pause in a private server with several human players (vision §8).
- Approval of remaining content and lore in docs 31–43.
- Live measurements on phones and Xbox confirming performance and save budgets.

Law and banditry, businesses, colonies and raids, other regions, and ocean travel remain later work. Their unresolved entries do not need to block planning the first loop.

## 8. Open questions for the owner

1. Do you approve the recommended resolutions for A03, A08, A09, A12, A13, A14, A16, A21, A22, A23, A24, A25, A28, and A43?
2. Should the Lost Wanderer age under the same family clock as NPCs?
3. If tallies are rejected, should the first loop use barter only, including replacing the 5-tally option in Gareth's rescue?
4. Should 4 studs per tile become the fixed world scale?
