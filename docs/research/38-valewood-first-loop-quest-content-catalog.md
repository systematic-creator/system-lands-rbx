# 38 — Valewood first-loop quest and content catalog

**Target file:** `docs/research/38-valewood-first-loop-quest-content-catalog.md`
**Scope:** System Lands (RBX) only.
**Status:** **This entire report is a proposal pending owner sign-off.** Every new name, rule, and number below is a tunable proposal. Owner decisions in [vision §5](../vision.md#5-decisions--owner-2026-12-28) and the Path canon in [01](01-unified-path-system.md) take precedence.

**Boundary.** Onboarding remains in [24](24-onboarding-phone-xbox.md), quest delivery in [16](16-great-system-ui-titles-quests.md), exploration in [17](17-exploration-ruins-dungeons-discoveries.md), and event pacing in [23](23-living-world-storyteller-events.md). Docs 31–36 and the [cultures and families report](37-cultures-clans-houses-naming.md) (37) are used as research proposals. Geography, danger bands, history, items, and tallies come from those proposals.

## 1. Reference comparison — verified facts

Sources read on 2026-12-28.

| Reference | Verified fact | Opinion: use in System Lands |
| --- | --- | --- |
| *Wartales* | Quests include regional main stories, contracts, side quests, and personal requests from individual mercenaries ([Quests](https://game.wiki/wartales/quests)) | Keep one opening route, local jobs, and a separate personal arc for Gareth |
| *The Witcher 3* | Witcher Senses help find objects and scavenge; the ending depends on the player's choices ([Wikipedia](https://en.wikipedia.org/wiki/The_Witcher_3:_Wild_Hunt)) | Build investigations from physical clues, and give a few choices lasting outcomes |
| *RuneScape: Dragonwilds* | The tutorial quest First Steps can be skipped; several primary and secondary quests also teach mechanics ([Guide for new players](https://dragonwilds.runescape.wiki/w/Guide_for_new_players)) | Attach lessons to story moments and let skipped guidance rejoin the same story |
| *Kenshi* | Players choose their own activities rather than following a fixed story ([About Kenshi](https://kenshi.wiki/about-kenshi)) | Let world events and encounters create situations that need no quest |

## 2. Opening quest chain (Q1) — proposal

Owner decision 36 settles that a splinter band of Red Gulch Barkcutters burned Gareth's village, named **Fenrahollow**, after its residents refused a toll. A fire spread through the houses. Most residents fled east; Gareth stayed behind to draw off pursuers and was captured. This recent attack is separate from the ancient Breaking in doc [32](32-lore-bible-history-timeline.md). Show no graphic remains.

| ID and quest | Trigger and objectives | Choices, lessons, and result |
| --- | --- | --- |
| `quest.vw.wake` — **A Strange Morning** | Starts at the Awakening Clearing. Pick up an unowned item and follow the landmark east | Optionally gather wood, stone, or fiber, craft one primitive item, and examine the practice stone in doc [33](33-runes-rituals-magic-system.md). The Great System gives one short message pointing east |
| `quest.vw.rescue` — **The Hunter's Trail** | Find tracks east of the clearing. Follow them to a small captors' camp and free Gareth Ashwood | Slip in while one captor watches the outer path, persuade the captor to leave by offering **5 tallies**, or drive the captor away by fighting. The guided combat lesson starts at the first actual fight, normally the village. Untie Gareth in every case. Hand him an item to learn that inventories are separate. He joins only as a temporary teammate. The reused Concord stone from doc [32](32-lore-bible-history-timeline.md) serves as a post at this camp |
| `quest.vw.village` — **Through Fenrahollow** | Reach the ruined village. Survey it from the safe overlook and find the tracks leading east | Give Gareth a movement order from top-down view, then separately pause and plan under doc 24. Meet one weak Greyroot hound. Fight or retreat around it. If the player avoids combat, keep offering an optional practice lesson later. Defeats remain recoverable |
| `quest.vw.camp` — **The First Camp** | Leave Fenrahollow or finish the village encounter. Rest at the protected camp | Eat or hand over food, treat a wound, and optionally make a bandage. Save and explain that nothing progresses offline |
| `quest.vw.tracks` — **Tracks to the East** | Examine the carriage-wheel tracks and footprints. Follow them east | Choose the main track or a side path; Tavi Orrel waits at their junction. Gather an optional resource. A later clearable Fallen Tree blocks the main track; the side path goes around it |
| `quest.vw.asterisk` — **Asterisk under Construction** | Speak with a resident at the Guild Outpost | Choose among optional offers. Gareth's temporary service ends here, and he remains at Asterisk asking for news of survivors. Any item the player handed him remains his unless physically returned; offer the player a chance to take it back |

Skipping guidance removes prompts only; the rescue and story remain available under doc 24. If the player passes the captors' camp without rescuing Gareth, the camp and Gareth remain there. An Asterisk resident can give Gareth's location as a lead. If rescued, Gareth travels temporarily and stops at Asterisk whether or not guidance was shown.

If the player completes a later objective first, record it and do not send the player back for a repeated lesson. The only required story step for Gareth's permanent recruitment remains Home Again.

## 3. Gareth Ashwood: Home Again (Q2) — proposal

Place the survivors at **Mossel Rest**, a nearby Hearth Council settlement on a short branch north of the road between the Orrel farm and Asterisk. Gareth's adult sister, **Lessa Ashwood**, leads the refugees there. Neither sibling is forced onto the player's path.

| ID and stage | Available when | Objectives | Choices and outcome |
| --- | --- | --- | --- |
| `quest.vw.home_news` — **News of the Survivors** | Gareth has been rescued and the player has reached Asterisk | Hear Gareth's request; ask at Asterisk, or follow a survivor notice on the board | Ask Tomas Orrel or a caravan driver, or read the notice. Either route identifies Mossel Rest. No timer |
| `quest.vw.home_sister` — **Mossel Rest** | News of the Survivors complete | Travel to Mossel Rest and meet Lessa | Lessa explains that the family record box is in a woodshed at Fenrahollow, where scavengers are searching. She gives the player Gareth's carved hunting whistle to show that she survived |
| `quest.vw.home_relics` — **What Fenrahollow Held** | Mossel Rest complete | Return to Fenrahollow and recover the Ashwood family record box and village seed jar | Toren Kestil, who now wants to leave the splinter band, and one other scavenger hold them in a woodshed. Persuade one to return them, exchange **3 bandages**, or fight. Toren surrenders if defeated; either outcome leaves his reformed-bandit route in section 4 available |
| `quest.vw.home_again` — **Home Again** | What Fenrahollow Held complete | Bring the record box to Lessa and reunite the siblings at Mossel Rest; help the survivors choose a home | **Rebuild Fenrahollow:** help reopen its well and deliver **4 wood**. **Settle at Mossel Rest:** arrange shelter through the Hearth Council and deliver **4 wood**. Gareth accepts either choice. Planting or storing the seeds follows the chosen home |

- Gareth does not rejoin for these stages; he travels on his own to Mossel Rest for the final scene. This keeps his temporary and permanent states distinct.
- After the final scene, Gareth offers to join. The player may **invite him**, ask him to **wait at Mossel Rest**, or **decline for now**. He waits without expiring. If the party is full, offer the swap choices from [15](15-companions-recruitment-relationships.md).
- Only this authored arc makes Gareth permanent. Money, persuasion, another rescue, or a generated quest cannot replace it. The player may delay or abandon the arc and continue adventuring.
- Both endings allow completion at comparable cost. Rebuilding leaves a few occupied houses; settling moves the refugees' household records to Mossel Rest. Neither requires the player to found a settlement.
- If Lessa later dies under an optional future death rule, **Halen Mossel** of Mossel Rest completes her remaining steps. If Gareth dies under such a rule, the arc closes as failed. Default defeat is recoverable.

## 4. Authored side quests and generated templates (Q3, Q4) — proposal

### First permanent companion
Place **Tavi Orrel** at the safe junction of the main track and side path after the first camp, between Fenrahollow and Asterisk. If the player passes without stopping, Tavi remains there, and Asterisk residents can mention the meeting place. Tavi's notebook quest is free and needs no combat. The Asterisk apprentice, named **Sava Assel**, is a second Open candidate with a free persuasion route. Label both as **permanent companions** and label Gareth **temporary**. Recruitment always requires the player's invitation.

Under owner decision 32, the player gets **Leadership 1** once, when Gareth first joins temporarily, or at the first permanent recruitment, whichever comes first. An Outpost appointment remains another source, and the grant does not make Gareth permanent. This allows the prototype party of 3 and addresses the gap recorded in docs 05 and 34.

### Authored side quests

| ID and quest | Trigger | Objectives | Choices and rewards |
| --- | --- | --- | --- |
| `quest.vw.tavi` — **Tavi's Lost Notes** | Meet Tavi | Find Tavi's notebook beneath a hollow root beside the stream | Pick it up directly; Tracking reveals it sooner. Return it, or first ask about a drawing inside. Reward: Tavi offers to join; if declined, the offer remains available later |
| `quest.vw.shelves` — **Shelves for the Outpost** | Existing doc 16 offer from the Asterisk builder | Deliver **4 wood and 2 fiber** | Gather or buy. Reward: one **stone axe** from the builder's storage |
| `quest.vw.road` — **The Fallen Tree** | Meet Marn Vey near a side road outside Asterisk | Clear the Fallen Tree blocking the side road | Clear it with tools or by hand; avoid or fight **1 Greyroot hound** nearby. Reward: Marn becomes available to persuade or hire. The recovered wood goes into the inventory of the character who clears it. Clearing it before meeting Marn still counts |
| `quest.vw.herbs` — **Remedies for the Refugees** | Speak with the Mossel Rest herbalist | Bring **3 field herbs** | Gather or buy. Reward: choose **2 herbal poultices** or **15 tallies** from the herbalist |
| `quest.vw.farm` — **The Orrel Fence** | Visit Tomas and Edda Orrel | Inspect and repair the farm fence using **2 wood and 1 fiber** | Repair the fence or widen it into a gated path for Fernback deer using the same materials. Reward: **8 berries** and a rumor about a nearby cache |
| `quest.vw.timber` — **Timber from the Old Grove** | Read the Asterisk notice or speak with Iven Alder | Investigate a disagreement over cutting timber for Asterisk | A single optional faction dispute under [22](22-factions-diplomacy-territory.md). **Clear fallen wood:** deliver **4 wood** from already fallen trees. **Negotiate:** bring the builders' request to Iven and agree on a marked cutting area. Either peaceful approach improves standing with the Survey Guild and Hearth Council. Reward: **20 tallies** from the Survey Guild |
| `quest.vw.cistern` — **Water under the Roots** | Hear Tavi's rumor or discover Bellroot Cistern | Reach the lower basin and read its Concord device | Use the main puzzle or the side channel; fight or avoid creatures in the store. Reward: **25 tallies** from the Survey Guild for reporting the site, plus the rumored location of another ruin |
| `quest.vw.reformed` — **Returning the Tools** | Meet **Toren Kestil**, a former member of the splinter band, after the Home Again recovery stage or at Mossel Rest | Verify that he has returned stolen property; accompany him to return **1 stone axe** to Tomas Orrel | Speak for him, let him explain himself, or refuse to help. Reward: Tomas improves his personal opinion of Toren; Toren offers to join as a reformed bandit. The returned axe belongs to Tomas |
| `quest.vw.leaves` — **The Repeated Leaves** | Visit or hear about the coastal anomaly | Observe the leaves and examine the surrounding stones | Leave the anomaly to fade or close it with Settling Circle. Reward: a journal observation; no physical reward |

### Generated templates
[16 §7](16-great-system-ui-titles-quests.md#7-first-loop-cut-list--proposal) proposes one simple procedural template for the first loop. Use **The Missing Cart** first. The other templates are proposed small extensions; build them only after the first template works. Every template binds to a real event, reserves its reward on acceptance, and follows doc 16's repetition limits. If no payer can cover the reward, offer no quest. Decision 8 requires this link to real world events.

| Template ID | Real trigger | Objectives and choices | Reward |
| --- | --- | --- | --- |
| `template.vw.missing_cart` — **The Missing Cart** | A caravan loses cargo and the settlement hears of it | Find and return surviving cargo from the ground, by bargaining, or by fighting | Caravan owner: **20 tallies**; partial return pays the same fraction, rounded down |
| `template.vw.delivery` | A settlement remains short of food or an essential material for 1 day | Deliver the recorded shortage, capped at **5 units** | Settlement: ceil(base value × quantity × **1.25**), paid once |
| `template.vw.clear_road` | A new Fallen Tree delays a caravan | Remove the tree or lead the driver around it | Caravan owner: **10 tallies** |
| `template.vw.escort` | A caravan departs along a road with known trouble | Accompany it to its destination | Caravan owner: **15 tallies**, as in doc [36](36-economy-and-trade.md) |
| `template.vw.rescue` | A traveller becomes stranded after the tutorial | Follow tracks; give a bandage or guide the traveller back | Traveller: **2 bandages** or **10 tallies**, depending on what they hold |
| `template.vw.predators` | Greyroot hounds spread near a farm | Drive them off, hunt them, or warn the farmer | Farmer or Hearth Council: **15 tallies**; warning alone ends the quest with **5 tallies** |

## 5. World events (Q5) — proposal

Use the scheduler and limits of doc 23: at most **1 major threat** and **2 minor events** near the player. Dynamic events begin after the player reaches Asterisk, except authored opening scenes. Event definitions use the IDs below; each occurrence stores its own instance ID.

| Event ID | Cause and warning | Player choices | Calm / Standard / Eventful |
| --- | --- | --- | --- |
| `event.vw.road_tree` | Storm or decay; a tree falls across a road | Clear it, go around, or leave it | All settings |
| `event.vw.trader` | A travelling merchant arrives at a camp or settlement | Trade, ask for news, or pass by | All settings; preferred peaceful event on Calm |
| `event.vw.shortage` | Asterisk or Mossel Rest stays below reserve for 1 day | Deliver supplies, help a caravan, or ignore | All settings |
| `event.vw.rescue` | A traveller is stranded at a flooded stream or after losing a cart | Help directly, send directions, or pass by | All settings |
| `event.vw.gathering` | Reedbank Circle prepares a seasonal gathering | Share food, deliver fiber, or watch | All settings |
| `event.vw.cargo_loss` | An actual caravan loses cargo to a broken wheel or theft | Recover, bargain, steal the cargo, or ignore | Calm: mechanical loss only. Standard and Eventful: both causes |
| `event.vw.hounds` | A Greyroot den is disturbed; hunters report fresh tracks | Avoid, drive away, hunt, or warn others | Calm: **1** hound, minor. Standard: **2** hounds. Eventful: **3** hounds |
| `event.vw.toll` | Barkcutters threaten a known caravan; scouts or a messenger warn ahead | Pay the road toll, negotiate, warn the driver, detour, or fight | Calm: caravan detours before contact. Standard and Eventful: full encounter |
| `event.vw.anomaly` | A small existing anomaly becomes unstable; objects nearby shift | Observe, close with Settling Circle, or leave | Calm: harmless visual change. Standard and Eventful: small creatures become restless |

- **Calm:** lengthen intervals and prefer peaceful events. **Standard:** use the baseline pacing in doc 23. **Eventful:** select hostile and urgent events more often, within the same existing caps. Propose the following interval between new player-facing events: Calm **8 minutes**, Standard **5 minutes**, Eventful **5 minutes**; on Eventful, increase the chance of choosing an eligible event when the scheduler would otherwise choose none.
- Never run a hound surge and a Barkcutter threat together. Do not place random major threats during the tutorial or at the final Home Again scene.
- Colony raids, large migrations, faction wars, and interregional events are deferred. Any later colony raid warns first under decision 11.
- Ignored events resolve without the player. Timers stop during tactical pause and while offline.

## 6. NPC roster (Q6) — proposal

Every NPC has a simulated life and a status menu. First inspection shows basic status; further details appear as familiarity grows under decision 19. All named recruits are adults.

| ID and NPC | Role and location | Faction; family or household | Recruitment |
| --- | --- | --- | --- |
| `npc.gareth_ashwood` — **Gareth Ashwood** | Hunter; captors' camp, Asterisk, later Mossel Rest | House Ashwood, a common family house; sympathetic to the Hearth Council | Temporary in the tutorial; permanent only after Home Again |
| `npc.lessa_ashwood` — **Lessa Ashwood** | Head of House Ashwood in the survivors' refuge; manages stores | Valewood Hearth Council; Gareth's sister | Unwilling while responsible for refugees |
| `npc.tavi_orrel` — **Tavi Orrel** | Collector of Concord fragments; junction on the eastern tracks | No faction; adult cousin of Tomas Orrel, living independently | Open; return the notebook. Free |
| `npc.marn_vey` — **Marn Vey** | Former caravan guard; eastern road and Asterisk | No faction; distant relative of a Southmere Vey family | Persuade or hire for **20 tallies** after clearing the road |
| `npc.sava_assel` — **Sava Assel** | Apprentice builder at Asterisk | Asterisk Survey Guild; lodger at the outpost, family in Southmere | Open; persuade with a conversation, or help with shelves and ask again |
| `npc.pell_durn` — **Pell Durn** | Asterisk builder; gives Shelves for the Outpost | Asterisk Survey Guild; House Durn | Unwilling during construction |
| `npc.onessa_durn` — **Onessa Durn** | Survey Guild coordinator at Asterisk; posts notices | Asterisk Survey Guild; Pell's sister | Unwilling while coordinating |
| `npc.alis_merret` — **Alis Merret** | Asterisk guard | Asterisk Survey Guild; married to **Esi Merret**, who travels the eastern road | Unwilling while on duty, as in doc 27 |
| `npc.tomas_orrel` — **Tomas Orrel** | Farmer west of Asterisk | Valewood Hearth Council; husband of Edda | Unwilling unless family circumstances change |
| `npc.edda_orrel` — **Edda Orrel** | Farmer and seed keeper | Valewood Hearth Council; Orrel household | Unwilling; may offer a short local guiding trip |
| `npc.halen_mossel` — **Halen Mossel** | Mossel Rest speaker; keeps the survivors' list | Valewood Hearth Council; House Mossel | Unwilling while holding the role |
| `npc.yara_mossel` — **Yara Mossel** | Herbalist at Mossel Rest | Valewood Hearth Council; Halen's adult child | Open after Remedies for the Refugees, for a short expedition only |
| `npc.iven_alder` — **Iven Alder** | Gathering speaker | Reedbank Circle elder from doc 37; cooperates with the Hearth Council | Unwilling while clan head |
| `npc.rian_assel` — **Rian Assel** | Indebted travelling merchant | Southmere Compact trader; Sava Assel's uncle | Eager after the player settles his recorded debt of **25 tallies**; refusal if the player stole his cargo |
| `npc.toren_kestil` — **Toren Kestil** | Former Barkcutter seeking to leave | Formerly Red Gulch Barkcutters; left his Eldenrow household | Recruitable only after completing Returning the Tools |
| `npc.generated_hire` | Optional generated traveller seeking work at Asterisk | Generate from doc 37 names and doc 27 life records | Hire; show wage before accepting |

The Fenrahollow refugees include adult and child residents generated as households. Children are never recruited.
If the player secretly harms someone, owner decision 21 applies, as described in doc 27. No authored quest requires this, and it never bypasses Gareth's rule.

## 7. Dungeons, ruins, and anomalies (Q7) — proposal

Danger uses the atlas bands. Keep doc 17's count of **2 surface Concord ruins and 1 short vault** for the first loop. All required routes work solo and without a particular magical affinity. Loot is created once and persists.

| ID and site | Location and danger | Content and rewards | Lore clue |
| --- | --- | --- | --- |
| `site.vw.fenrahollow` — **Fenrahollow foundations** | Ruined village; **Low** | Open story location. Unowned supplies in abandoned roadside piles; surviving household goods remain owned and marked as such | Burned modern homes stand over an older Concord foundation |
| `site.vw.teaching_court` — **Alderwen Teaching Court** | West-central woods, north of the route toward Fenrahollow; **Low** | Surface ruin. Turn a single stone dial to open a cabinet holding **2 field herbs and 1 bandage**. No required fight | A lesson wall shows that Concord children and adults learned ordinary crafts alongside Runes |
| `site.vw.coast_post` — **Tideglass Survey Post** | Coastal path west of Fenrahollow; **Low** | Surface ruin. Move one counterweight to raise a shutter. Reward: **1 simple bow and 5 arrows** | The post recorded local water levels; its final carved entries mention lights along a distant stone line. Treat this as a witness's observation |
| `site.vw.bellroot` — **Bellroot Cistern** | Side path between Fenrahollow and Asterisk; **Low to Moderate** | Existing short vault from [17 §7](17-exploration-ruins-dungeons-discoveries.md#7-example-the-bellroot-cistern--proposal). Optional fight with **1 Greyroot hound** in the collapsed store. Crate: **2 bandages and 3 fiber**. Alcove: one physical lore tablet | The cistern supplied nearby farms. The tablet describes ordinary workers maintaining channels by hand |
| `site.vw.leaves` — **Repeating Glade** | Near the coast; **Low** | Harmless anomaly from doc [31](31-frontier-continent-region-atlas.md) where fallen leaves repeat their fall. Reward: observation only | The pattern weakens and returns with no visible trigger; no explanation of the Great System |
| `site.vw.broken_line` — **Broken Stone Line** | Deep Ancient Forest; **Moderate** | Optional late first-loop site guarded by **1 Mossbell**, avoidable by circling. Reward: **2 bandages** left by an earlier traveller, recorded as unowned, and a journal observation | A broken segment once connected to the larger Threshold Trial. This is not itself a playable Trial |

Add **3 waymarks, 2 lookouts, 4 hidden caches, and 2 roadside stories** as in doc 17. The cistern ridge is one lookout; the Fenrahollow overlook is the other. Collectible hidden caches hold only **2–4** basic supplies each.

Defer larger dungeons, the Barkcutter stronghold in Red Gulch, Threshold Trial sites, and ruins beyond Valewood.

## 8. Content table and open questions (Q8) — proposal

IDs are permanent string IDs under [02](02-portability-architecture.md). Scope estimates describe relative building effort: **S** reuses existing pieces, **M** needs several scenes or interactions, **L** needs a distinct location or several branches. They are not measured production times.

| Stable ID | Depends on | Scope | Availability |
| --- | --- | --- | --- |
| `quest.vw.wake`, `quest.vw.rescue`, `quest.vw.village` | Awakening Clearing, `npc.gareth_ashwood`, `site.vw.fenrahollow` | M | First loop: opening |
| `quest.vw.camp`, `quest.vw.tracks`, `quest.vw.asterisk` | Eastern route, camp, Asterisk | M | First loop: opening |
| `quest.vw.tavi` | `npc.tavi_orrel`, recruitment | S | First loop: opening |
| `quest.vw.home_news` | `quest.vw.rescue`, `quest.vw.asterisk` | S | First loop |
| `quest.vw.home_sister` | `quest.vw.home_news`, `npc.lessa_ashwood` | S | First loop |
| `quest.vw.home_relics` | `quest.vw.home_sister`, `site.vw.fenrahollow` | M | First loop |
| `quest.vw.home_again` | `quest.vw.home_relics`, Mossel Rest | M | First loop |
| `quest.vw.shelves`, `quest.vw.farm`, `quest.vw.herbs` | Local NPCs and physical inventories | S | First loop |
| `quest.vw.road` | `npc.marn_vey`, clearable Fallen Tree | S | First loop |
| `quest.vw.timber` | Faction standing, `npc.iven_alder` | S | First loop |
| `quest.vw.cistern` | `site.vw.bellroot` | S beyond the site itself | First loop |
| `quest.vw.reformed` | `npc.toren_kestil`; available after `quest.vw.home_relics` or a meeting at Mossel Rest | M | First loop, optional |
| `quest.vw.leaves` | `site.vw.leaves`, Runes and Rituals | S | First loop, optional |
| `template.vw.missing_cart` | `event.vw.cargo_loss`, caravans | M | First loop |
| `template.vw.delivery`, `template.vw.clear_road`, `template.vw.escort`, `template.vw.rescue`, `template.vw.predators` | Working `template.vw.missing_cart` and matching events | S each | Later extension of Valewood |
| `event.vw.road_tree`, `event.vw.trader`, `event.vw.shortage`, `event.vw.rescue`, `event.vw.gathering`, `event.vw.cargo_loss` | Storyteller, caravans, settlements | S each | First loop |
| `event.vw.hounds`, `event.vw.toll`, `event.vw.anomaly` | Creatures, factions, anomalies | M each | First loop |
| `npc.gareth_ashwood`, `npc.lessa_ashwood`, `npc.tavi_orrel`, `npc.marn_vey`, `npc.sava_assel` | NPC lives, families, recruitment | M | First loop |
| `npc.pell_durn`, `npc.onessa_durn`, `npc.alis_merret`, `npc.tomas_orrel`, `npc.edda_orrel`, `npc.halen_mossel`, `npc.yara_mossel`, `npc.iven_alder`, `npc.rian_assel`, `npc.toren_kestil`, `npc.generated_hire` | NPC lives and doc 37 family records | M | First loop |
| `site.vw.fenrahollow` | Opening route | M | First loop: opening |
| `site.vw.teaching_court`, `site.vw.coast_post` | Exploration and simple mechanisms | S each | First loop |
| `site.vw.bellroot` | Exploration, interiors | L | First loop |
| `site.vw.leaves`, `site.vw.broken_line` | Anomalies; Ancient Forest for the second site | S each | First loop, optional |
| `deferred.vw.red_gulch` | Larger dungeons and faction occupation | L | Deferred: Barkcutter stronghold |
| `deferred.vw.trials` | Later progression content | L | Deferred: Threshold Trial sites |
| `deferred.vw.colony` | Businesses and colonies | L | Deferred: player businesses, settlements, and colony raids |
| `deferred.other_regions` | Later regions | L | Deferred: quests and ruins outside Valewood |

All paths, quests, and rewards preserve the Path rules in doc 01. No quest changes Path slots or grants a generic character level. Build all scenes with Roblox primitives; travel remains on foot.

### Open questions for the owner
1. ~~Should a splinter band of Red Gulch Barkcutters have razed Fenrahollow, or should another cause be used?~~ Resolved by decision 36: yes, after residents refused a toll.
2. Are the two Home Again endings, rebuilding Fenrahollow or settling at Mossel Rest, suitable, and is Lessa Ashwood a suitable surviving relative?
3. ~~When should the Lost Wanderer receive Leadership 1: at Gareth's rescue, as proposed here, or at the first permanent recruitment?~~ Resolved by decision 32: once, at whichever comes first.
4. ~~Must the tutorial require a fight at the village?~~ Proposed resolution: avoidance is allowed, with a later practice lesson.
5. ~~Should additional generated templates wait?~~ Proposed resolution: yes, until The Missing Cart works.
