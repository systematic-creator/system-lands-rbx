# 27 — NPC lives: status menus, generated Path histories, and circumstance-driven recruitment

**Target file:** `docs/research/27-npc-lives-status-recruitment.md`
**Scope:** System Lands (RBX) only.
**Status:** Research and proposals. Not canon; requires lead review and owner approval.

This report researches how to implement owner decision 10: **every NPC and character has its own LitRPG status menu and a simulated life**, outlined by the Paths they have taken and completed. Most NPCs can be recruited in varying ways where viable, depending on their circumstances ([vision §5](../vision.md#5-decisions--owner-2026-12-28)). It builds on NPC simulation in [12](12-npc-party-ai-offscreen-simulation.md), companion behavior after joining in [15](15-companions-recruitment-relationships.md), status UI in [16](16-great-system-ui-titles-quests.md), saves in [21](21-world-persistence-datastores.md), and world events in [23](23-living-world-storyteller-events.md).

**Verified facts** carry source links and were read on 2026-12-28. Everything proposed for System Lands is a **proposal**, including names and values. Reference works are inspiration only.

## 1. Reference comparison — verified facts

| Reference | Observed design | Lesson for System Lands (opinion) |
| --- | --- | --- |
| *Kenshi* | Unique recruits appear once and may depend on world state. Generic recruits range from inexperienced hires to people who join after being freed. Killing important leaders can change settlements and faction presence. | Give most ordinary NPCs a possible way to join when their circumstances make it viable, while keeping a smaller set of authored characters. Let world changes alter availability. |
| *RimWorld* | Characters have childhood and, when old enough, adulthood backstories that affect skills. They also have traits and social relationships. Prisoners can be recruited after their resistance is reduced. | Derive a character's current abilities from a short life history. Offer several routes to recruitment. |
| *Dwarf Fortress* | Most of the population is abstract; historical figures retain individual histories, families, and titles. Other characters become tracked historical figures when they become important. Legends mode can hide undiscovered history. | Track detailed lives only when needed. Keep a consistent history, and reveal history gradually. |
| *Crusader Kings III* | Characters record memories of events involving family, friends, rivals, and others. Rulers can invite characters to court, with acceptance depending on the character's situation. | Store a few meaningful shared memories and show the reasons affecting an invitation. |
| *Mount & Blade II: Bannerlord* | Wanderers can be hired at taverns. Hiring costs depend on the wanderer, and some information becomes visible after speaking with them. | Let conversation reveal more information, and show the cost before confirming. |
| LitRPG: *Gifted*, *The New World*, *The Legend of Randidly Ghosthound* | *Gifted* shows personal status and progress through Paths and Tiers. In *The New World*, analyzing another character depends on relative ability. In *Randidly Ghosthound*, some skill information is hidden until the skill is unlocked. | Use the same Path structure for NPCs and the player. Reveal additional information through familiarity or abilities, rather than giving every detail on first sight. |

Sources: [Kenshi Unique Recruits](https://kenshi.wiki/unique-recruits), [Kenshi Generic Recruits](https://kenshi.wiki/generic-recruits), [Kenshi World States](https://kenshi.wiki/world-states), [RimWorld Characters](https://rimworldwiki.com/wiki/Characters), [RimWorld Social](https://rimworldwiki.com/wiki/Social), [RimWorld Prisoner](https://rimworldwiki.com/wiki/Prisoner), [Dwarf Fortress Historical figure](https://dwarffortresswiki.org/index.php/Historical_figure), [Dwarf Fortress Legends](https://dwarffortresswiki.org/Legends), [Crusader Kings III memories update](https://www.gamewatcher.com/crusader-kings-3-patch-notes-update-1-7-0-adds-character-memories-new-childhood-personality-events-and-more/), [Crusader Kings III interactions](https://ck3.paradoxwikis.com/index.php?title=Interactions&action=edit&section=238), [Bannerlord wanderers guide](https://blink5.org/mountandblade-bannor-lords-2/companion-spawn-list), [Gifted, chapter 157](https://www.royalroad.com/fiction/181303/gifted/chapter/4555032/chapter-157), [The New World, chapter 149](https://www.royalroad.com/fiction/12024/the-new-world/chapter/163457/149-a-gift), [Randidly Ghosthound Skill](https://randidly-ghosthound.fandom.com/wiki/Skill).

## 2. NPC status menu on phone and Xbox (Q1) — proposal

### Opening the menu

| View | Phone | Xbox |
| --- | --- | --- |
| **First-person** | Look at or tap a nearby character, then tap **Inspect**. A separate **Talk** action starts conversation | Aim at the character and use the displayed **Inspect** prompt; keep **Talk** as a separate action |
| **Third-person** | Tap a nearby character or use the nearby-character prompt, then **Inspect** | Cycle nearby interactable characters with the existing selection control, then **Inspect** |
| **Top-down** | Tap a known character, then **Inspect** on the selection panel | Select a known character with the reticle or selection cycling, then **Inspect** |
| **Party or known people** | Open from the Party sheet or a **People** list in the Journal | Open the same list with directional navigation |

Use the existing control mappings in [06](06-camera-controls-ux.md); assign final button bindings there to avoid conflicts. Hover is never required. Inspecting is free and available for every NPC and character, including authored characters, workers, guards, and bandits. The player's own character and each companion use the same underlying record.

Inspecting requires the character to be nearby and visible, or previously recorded. Panning the camera or viewing a preview cell does not inspect characters or reveal undiscovered cells. Distant remembered entries show **Last known** information.

### Layout

All five tabs use the Great System frame from [16](16-great-system-ui-titles-quests.md). The header remains visible on every tab: name, occupation, settlement, and a short condition word.

| Tab | Contents |
| --- | --- |
| **Overview** | Identity, faction, home settlement, current visible activity, Health and condition when known, one-sentence life summary, and willingness to join with its main reason |
| **Paths** | **Active**, **Dormant**, and **Completed** Paths, matching [01](01-unified-path-system.md). Each entry shows grade and current Tier. A timeline below orders the life events that led to those Paths. Also show proficiencies and titles |
| **Abilities and gear** | Known stats and skills, displayed titles, visible equipment, and additional equipment the character has disclosed |
| **Life and ties** | Family, friends, coworkers, employer, rivals, and important life events. Selecting a known person opens that person's recorded status |
| **Join** | Available offers: join the party, accept temporary work, or later work in a business or settlement. Show reasons, conditions, cost, and failure consequences |

- **Phone:** use a nearly full-screen panel in landscape. Show one tab at a time as a vertical list. Tap a tab or row; use a clearly labeled **Back** button. Do not require swiping.
- **Xbox:** D-pad or left stick moves focus; **A** opens details or follows a linked person; **B** returns to the previous person or closes; bumpers change tabs. Restore focus to the previously selected row. Keep the panel inside the television-safe area.
- In solo play, opening a full status menu may offer **Pause to read**. Do not pause a private server with several human players unless the owner has decided who controls pause ([vision §8](../vision.md#8-open-questions)). During combat, show only a small summary and do not take control away from the player.
- Put hidden details behind labeled states such as **Unknown**, **Not yet shared**, or **Rumored**, never fake values.

### What is revealed

Every NPC has a complete status record. The amount shown depends on what the player knows.

| Knowledge level | How to reach it | Information shown |
| --- | --- | --- |
| **Seen** | First inspection | Name if introduced, otherwise a description; visible occupation or faction insignia; visible equipment; approximate condition; public Class or Profession Path if that Path is openly displayed |
| **Met** | First conversation | Name, occupation, home, basic Path list, one public trait, and public family ties the character willingly mentions |
| **Familiar** | Help, shared work, a conversation about their life, or reliable local information | More Path history, proficiencies, additional traits, current concerns, and recruitment reasons |
| **Trusted or joined** | Join the party, or earn trust | Full known Paths, skills, personal relationships, and relevant memories. Secrets that are central to an authored story may still require a story moment |

Hiding information should not make inspection feel useless. Even the first inspection shows some Path information. Mark unknown entries with a short hint such as "Talk with this person to learn more." Hostile characters show only Seen information and abilities observed in combat. Inspection never reveals another character's hidden inventory or secret crimes automatically.

Do not create a new Path or ability requirement just to inspect. Later Observation-related abilities, if approved, may reveal more combat detail without changing Path canon.

## 3. Seeded lazy generation (Q2) — proposal

### Data model

| Record | Fields |
| --- | --- |
| **Population manifest**, one per settlement or roaming group | Stable group ID, home settlement, initial household and job slots, population generator version, counter for later-born or newly arrived NPCs |
| **Identity**, derived for every NPC | Stable string ID such as `npc.valewood.asterisk.initial.0012`; household ID; generator version |
| **Household blueprint** | Household members and their IDs, family links, home and property IDs, shared family history |
| **Workplace blueprint** | Employer ID, job slots, assigned worker IDs |
| **Generated baseline** | Name, age group, origin, occupation, personality, traits, Path history, proficiencies, titles, starting inventory, relationships |
| **Saved state** | Whether generated, current location, current Paths and proficiencies, possessions, relationship changes, life-event references, recruitment state, player knowledge |
| **Shared life event** | Event ID, simulation time, type, participants, cause, location, consequences, and who knows about it |

Use separate deterministic seed streams for household, identity, Path history, inventory, and later life events. Derive each stream from the world seed, stable ID, purpose, and generator version. Inspecting one NPC must not consume another NPC's random values or change combat RNG.

### Generation order

1. **Create the population outline at world creation or when defining a region.** Create stable IDs for initial residents and link each ID to a household and, where applicable, a job slot. This outline can itself be reconstructed from the settlement seed.
2. **Generate on first meeting or inspection.** Walking up to an NPC, speaking, entering combat with that NPC, or inspecting them generates the record. Seeing only a distant crowd does not need to generate everyone. Unseen people can be held as cohorts, and a birth, death, marriage, or inheritance affecting an ungenerated NPC saves only a minimal lineage record and pending delta, as in [41 §7](41-data-schemas-save-format.md).
3. **Build the household blueprint first, applying saved lineage and life events before filling in details.** If the player inspects either spouse, the same household blueprint gives both spouses the same names, ages, home, and shared history.
4. **Build the individual's history.** Choose an age-appropriate origin and sequence of short history chapters. Assign Paths and proficiencies that fit those chapters. Keep to [01](01-unified-path-system.md): 4 shared slots growing to 6, 1 Class slot, and the dedicated Profession slot only after reaching Tier 3 of or completing a Profession Path in a shared slot. Basic, Advanced, and rare Elite Class Paths have 5 Tiers; standard Elite Paths have 3. No generic character level.
5. **Use workplace blueprints.** An employer and worker refer to the same workplace and assignment. If a workplace has three job slots, generation cannot assign six workers to it.
6. **Apply earlier changes.** Apply any life events that affected the NPC before the player met them.
7. **Record generation.** Save that the NPC was generated and what the player learned. Mark the initial inventory as created once in the material ledger.

**Avoid cascading generation:** a linked person remains a lightweight reference until met or inspected. The blueprint gives enough shared facts to display that person, for example "spouse: Mara, carpenter." Do not generate every relative's full history recursively.

**Inheritance and property:** a house or tool belongs to one recorded owner. Household members may have permission to use it. Generate starting property once per household, not once for every member who mentions it.

### Authored NPCs

- Gareth Ashwood and other authored NPCs have fixed identities, essential history, relationships, and quest conditions.
- Load authored fields first. Generate only fields explicitly left open, using the same rules.
- If an authored character shares a household or workplace with generated characters, the authored relationship is fixed and the generated character must match it.
- Authored characters still experience ordinary life events, but protect events required for their personal quest or redirect the quest to a valid alternative.
- Authored status gives no extra Path slots.

### Changes before the player meets an NPC

- Store a settlement-wide event, such as a raid or the closing of a workshop, once in the settlement's event history.
- If the event affects a specific ungenerated NPC, store a small **pending life delta** under that NPC's stable ID: for example, lost job, moved home, or spouse died.
- If a spouse has been met and the other has not, an event affecting the unmet spouse still updates the shared household record.
- On first generation, load saved lineage and the pending deltas in simulation-time order first, then fill in the remaining baseline details so they agree with those records. Remove the pending deltas only after their effects are included in the saved state.
- A dead ungenerated NPC keeps a small death record so the same ID cannot reappear alive.

### Saves and content updates

Store the NPC generator version in the world save. Each player has three separate world save slots, and characters and items never move between worlds ([vision §5](../vision.md#5-decisions--owner-2026-12-28)). Regenerate baselines with that version and apply deltas. If a later update changes generation, migrate by preserving the existing generator for old worlds or by saving the affected baselines. Never silently regenerate a met NPC into a different person.

## 4. Life events and recruitability (Q3, Q4) — proposal

### Life events

| Event | Can be caused by | Effect on life and Paths | Likely effect on recruitment |
| --- | --- | --- | --- |
| **Marriage or new partnership** | World; player may help two characters meet | Adds a mutual family link and possibly a shared home | Usually less willing to leave home |
| **Birth or taking in family** (from the start) | World; adult households | Adds a family member with a new stable ID and compact lineage links; NPCs age in coarse ticks (decision 22) | Less willing to travel; may accept work near home |
| **Death of a family member** | World event, combat, or player action; rare and non-graphic | Ends the living relationship but keeps the history; transfers property physically to an heir or recorded storage | May become Open, Eager, or withdraw from others, depending on personality and cause |
| **Injury or illness** | Combat, world event | Recovery, including lasting injuries that medicine can heal ([vision §5](../vision.md#5-decisions--owner-2026-12-28)); records the helper | May feel grateful to a rescuer |
| **Job loss or business closure** | Shortage, raid, employer leaving, player changes to a business | Ends employment; the NPC looks for other work | More willing to join or work elsewhere |
| **New job or promotion** | World or player hiring | Starts or advances a Profession Path through actual work | May reduce willingness to leave |
| **Debt** | World circumstances such as failed harvest or rebuilding costs | Records a debt between existing people or factions | May accept paid help or a job; may join after the debt is settled |
| **Raid or loss of home** | World event or player raid | Damages or transfers only recorded property; may cause migration | Varies: seek safety, revenge, or a fresh start |
| **Migration** | War, shortage, opportunity | Same character and inventory move to another settlement | Often Open temporarily |
| **Take or complete a Path** | Actual successful actions | Updates that character's Paths and may grant an existing title under normal rules | Can create a goal, such as traveling to learn a craft |
| **Faction change** | Diplomacy, settlement transfer, personal choice | Changes allegiance or duties | May enable or block joining a player |
| **Help or harm from the player** | Player | Records a memory and trust change | Helps or harms several recruitment routes |

Use the world-event limits in [23](23-living-world-storyteller-events.md). Personal life events should usually be quiet. Avoid several severe losses for the same household in a short period. By default, party defeat remains recoverable; ordinary NPC deaths are rare, and the owner should decide how often they occur.

Births, aging, families, clans, and houses exist from the start under decisions 22 and 27 in [vision §5](../vision.md#5-decisions--owner-2026-12-28). Use the coarse ticks and compact lineage records proposed in [37 §8](37-cultures-clans-houses-naming.md) and [41 §7](41-data-schemas-save-format.md), including for distant NPCs. Under owner decision 35, NPCs age 1 life-year every 7 in-game days on a separate life clock, and the 56-day calendar year stays. The player character ages at half that rate unless a world setting turns player aging off (decision 41).

**Player learns through:** the NPC's dialogue, visible changes at home or work, the status menu, companions' comments, or news carried by travelers under [13](13-banditry-crime-notoriety.md) and [23](23-living-world-storyteller-events.md). Show notifications only for people the player knows or has marked as important. Do not announce distant events instantly.

### Recruitment model

Store each recruitable NPC's state as **Unwilling**, **Open**, or **Eager**. Recompute it only after a relevant event or when the player opens the Join tab.

| Factor | Pushes toward Unwilling | Pushes toward Open or Eager |
| --- | --- | --- |
| **Family** | Spouse, children, or elders depend on the NPC | Family agrees, another relative can help, or the NPC is alone |
| **Home and property** | Secure home, farm, or business | Home lost, land unusable, or another person can manage it |
| **Job** | Steady, satisfying work | Lost job, completed apprenticeship, unmet ambition |
| **Faction** | Current duty as a guard, official, or sworn member | Released from duty, conflict with faction, or player has good standing |
| **Personality and traits** | Hearth-minded or Cautious when risks are high | Restless, Curious, or interested in the player's goal |
| **Player reputation** | Known crimes or hostility toward the NPC's faction | Favorable standing, fulfilled promises, personal help |

Represent willingness with a small, readable set of reasons rather than an exposed numerical formula. For internal consistency, use proposed weights: strong tie **−2**, moderate tie **−1**, strong reason to leave **+2**, moderate reason **+1**. Count at most the two strongest anchoring factors and the two strongest motivating factors in these categories, then add at most one personality or reputation modifier.
- **−1 or lower:** Unwilling.
- **0 or +1:** Open.
- **+2 or higher:** Eager.

A few explicit blocks override the calculation: essential duty that cannot be abandoned, known severe betrayal by the player, or a character who is a child. Show the player up to **three reasons**, starting with the strongest.

An Unwilling NPC may still offer a **local alternative**: trade, give information, help for a short nearby task, or work for the player's business in the same settlement. This keeps most characters useful without requiring them to abandon their lives.

### Preventing exploitation

- Save the **true cause** of every life event, including whether the player or a party member caused it directly or by order.
- Harm the player secretly causes **can** make an NPC easier to recruit while the NPC does not know who caused it (decision 21 in [vision §5](../vision.md#5-decisions--owner-2026-12-28)). There is always a nonzero chance of discovery, including after the NPC has joined. Keep all such harm non-graphic and suitable for 13+. It never bypasses Gareth's Home Again requirement.
- If the NPC saw the act or later learns who caused it, the consequences last: they refuse further recruitment or break an existing relationship, may become hostile, and notoriety can follow. Ordinary appreciation does not erase this; only an exceptional authored reconciliation could change it, if the owner approves one.
- Notoriety still follows [13](13-banditry-crime-notoriety.md): it grows **only if word of the crime spreads**, and only applicable factions respond. Discovery does not create omniscient notoriety.
- The same rule covers a manufactured problem, such as secretly taking a merchant's stock and then paying the resulting debt: it can ease recruitment only while undiscovered, with a chance of discovery.
- Paying a debt transfers existing money to the actual creditor. Repeatedly lending and collecting cannot generate rewards.
- Recruitment outcomes are saved. Reloading the same saved state gives the same result; do not reroll willingness when opening the menu.

### Exceptions

Keep exceptions few:
- **Children:** never recruited into adventuring, crime, or combat.
- **Major faction rulers and essential story figures:** may decline while holding their role; some can become available if their role changes.
- **Gareth Ashwood:** follows his existing personal-quest rule.
- A small number of authored characters may have another clearly explained condition.
Every exception still has a full status menu and a simulated life.

## 5. Recruitment routes (Q5) — proposal

All routes use the party-size and Leadership checks in [15](15-companions-recruitment-relationships.md). If the party is full, offer to swap, leave the recruit waiting at a known place, or decline. A recruit keeps their own inventory, equipment, and Paths.

| Route | Conditions | Player action | Failure and retry |
| --- | --- | --- | --- |
| **Hire** | Open or Eager NPC who wants income; or an Unwilling NPC willing to take short local work | Review wage and terms in the Join tab; transfer existing currency | If payment or conditions are insufficient, nothing transfers. Return later with enough funds. No penalty for simply asking |
| **Persuade** | Open NPC, or Eager NPC; sometimes Unwilling if the player addresses a specific concern | Choose a response tied to the NPC's goals or offer a concrete arrangement | A failed attempt shows the remaining concern. Retry after a relevant change or after **1 simulation day**. Repeated identical attempts are unavailable |
| **Rescue** | NPC is in danger or needs help | Free, defend, escort, or treat the NPC | Rescue does not force joining. If the NPC declines, they may offer information or goods, or become Open later |
| **Settle a debt** | NPC has a real recorded debt | Pay the creditor, return goods, or help resolve the underlying problem | If the debt was already paid or the creditor is unknown, explain this. Partial payment does not recruit |
| **Event-driven** | Raid, migration, shortage, or another real world event changes circumstances | Meet the NPC and respond to their request | The offer can expire when circumstances change. The NPC remains in the world and can be approached through another route |
| **Help fulfill a goal** | NPC wants a task completed, such as finding a lost relative or restoring a workplace | Complete the agreed task | Failure does not permanently block other routes unless the player deliberately betrayed the NPC |
| **Faction or business introduction** | Player has suitable standing or agrees to employ the NPC | Accept an introduction from a faction, employer, or existing companion | Low standing explains what would improve it. Standing changes remain slow |
| **Turn away from wrongdoing** | An outlaw or hostile NPC surrenders or regrets their situation; reformed bandits can be recruited (decision 20) | Offer a lawful alternative; resolve any crimes under the applicable rules | Refusal leaves the NPC under normal surrender or capture rules. No forced recruitment |
| **Personal quest** | Authored or generated personal goal | Complete the quest and invite the NPC | Follows the quest's own retry rules |

**Party, business, and colony destinations:** show separate choices when the player has those options.
- **Adventuring party:** travels with the player and counts toward Leadership limits.
- **Business:** works at a specific craft house or merchant guild, with schedule and pay under [14](14-craft-houses-merchant-guilds.md).
- **Colony:** moves to the player's settlement, requiring housing and supplies under [19](19-colony-campsite-to-kingdom.md). Family members may move together if they agree.
- Moving a recruited character between destinations requires agreement and physical travel. Business and colony recruitment are deferred until those systems exist.

**First companion:** ensure at least **two** early Valewood NPCs are naturally Open to joining, with at least one free route that does not require payment. Place these opportunities before or at Asterisk. The player starts solo; Gareth remains temporary.

**Gareth Ashwood:** hiring, persuading, rescuing again, or changing his circumstances cannot make him a permanent companion. He permanently joins only after his personal quest is fulfilled. His temporary tutorial participation is an exception to ordinary recruitment checks, not a permanent recruit.

## 6. Save and simulation budgets (Q6) — proposal

### Verified Roblox limits

- DataStores allow **4,194,304 characters per key**, **25 MB per minute** read throughput and **4 MB per minute** write throughput per key, and total storage of **500 MB + 1 MB × lifetime users**. [Data store limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits)
- Roblox describes a 60-frame-per-second frame budget as about **16.67 ms**. Humanoids have a significant computation cost; Roblox advises avoiding unnecessary Humanoids and reducing performance problems from frequently creating models. [Identifying performance issues](https://create.roblox.com/docs/performance-optimization/identify), [Improving performance](https://create.roblox.com/docs/performance-optimization/improve)
- The performance pages consulted do not give a fixed maximum number of simulated NPCs.

### Proposed tiers

Persistence categories below are separate from the movement tiers A–D in [12](12-npc-party-ai-offscreen-simulation.md). A relevant distant companion can use abstract travel while retaining detailed life data.

| Persistence category | Who | Saved data | Updates |
| --- | --- | --- | --- |
| **Ungenerated** | NPCs never met or inspected | Nothing per NPC, unless affected by an earlier event. Keep settlement manifest and shared events | Settlement-level events only; store small pending deltas for affected individuals |
| **Generated, distant** | NPCs previously met but not currently relevant | Generated flag, generator version if different, current-state deltas, important life events, player knowledge | Schedule an occasional life check, proposed every **3–7 simulation days**, using saved seeded RNG |
| **Detailed** | Nearby NPCs, party members, authored NPCs with active quests, pending recruits, business workers and colony residents relevant to management | Same delta format, with more current details: progress, recent events, commitments | Use existing [12](12-npc-party-ai-offscreen-simulation.md) schedules and meaningful life events |

**Relevant means:** in the party, traveling as part of a player activity, tied to an active quest or debt, recently met within the current area, or explicitly followed by the player. When relevance ends, apply due events and demote the character without generating a new identity or losing items.

### Estimated sizes

Estimates use 1 KB = 1,000 bytes of uncompressed JSON and must be measured. The underlying character data remains within the budgets proposed in [21](21-world-persistence-datastores.md).

| Data | Estimated size |
| --- | --- |
| Detailed ordinary NPC, including inventory, Paths, and life data | **1.5 KB**, matching [21](21-world-persistence-datastores.md); keep life-specific additions within about **500 bytes** of this by storing Path IDs and references |
| Party member or important authored NPC | **3 KB**, matching [21](21-world-persistence-datastores.md) |
| Generated distant NPC | **500 bytes** of deltas |
| Ungenerated NPC with a pending change | **150 bytes** |
| One life event | **100 bytes**, stored once and referenced by all participants |

Example estimates:
- **First loop:** 3 party characters × 3 KB + 12 detailed NPCs × 1.5 KB + 8 distant met NPCs × 500 bytes = 9 + 18 + 4 = **31 KB**, plus shared events. This is comparable to the 39 KB for party and NPCs in [21](21-world-persistence-datastores.md).
- **Later kingdom:** 6 party characters × 3 KB + 60 detailed NPCs × 1.5 KB + 600 distant met NPCs × 500 bytes + 400 affected ungenerated NPCs × 150 bytes = 18 + 90 + 300 + 60 = **468 KB**. This allows more NPCs than the 21 example and must be tested against its 2 MB kingdom budget.

If delta storage proves harder to migrate than full storage, save full generated records for met NPCs only after measuring the size. Do not discard possessions or Path progress to save space.

**History limits:**
- Keep up to **5** recent minor life events per detailed NPC and **2** per distant NPC.
- Keep up to **8** major milestones per NPC, including key family changes, completed Paths, joining, and death. If necessary, combine older minor milestones into a short structured summary; never remove facts needed for family links, ownership, quests, or Paths.
- Current family links, employment, and ownership live in current state, so deleting an old event does not lose the current relationship.
- Keep player knowledge to compact field flags and a small list of learned facts.

### Processing and transitions

- Generate at most **2 NPC records per frame**, proposed, and spread preparation ahead when possible. If the player inspects an ungenerated NPC, generate that one immediately.
- Life-event processing uses the existing AI budget in [12](12-npc-party-ai-offscreen-simulation.md), proposed at most **0.25 ms per frame** within that budget. Do not add a separate per-frame loop over all NPCs.
- Process at most **10 distant life checks per simulation second**, proposed. If work is delayed, retain the queue and process later in stable order.
- Send the client only the information the player is allowed to see, and only when the status menu opens or its displayed data changes.
- **Transition:** finish due events, save the same stable IDs, and switch tiers. Apply shared events atomically to both spouses, both sides of an employment change, and transferred property.
- **Different tiers in one household:** if one spouse is nearby and the other distant, the shared event updates both records once. Store the event with a unique ID and ignore duplicate application.
- **Pause and offline:** all life events, recruitment retries, and distant checks stop during tactical pause. Switching to top-down does not itself pause. There is no offline progress; loading resumes from saved simulation time.
- Validate generation time, frame time, memory, and save size on a real Android phone and Xbox.

## 7. Worked examples — proposal

All character names in these examples are original proposals.

### A. The farmer

**Initial life:** Tomas Orrel and his wife Edda run a farm west of Asterisk. Tomas's generated history shows an apprenticeship, completion of the available early Tiers of a Profession Path, and current farm work. His Paths must be drawn from the approved Path catalog and can include an everyday farming Profession Path (decision 23). He has a home, a steady job, and family responsibilities: **Unwilling**.

- **Player asks him to join:** Tomas says he cannot leave Edda and the farm. The status menu lists **Family depends on him**, **Home and farm**, and **Steady work**. It offers alternatives: buy supplies from him, help repair the farm, or ask whether he can guide the party on a short local trip.
- **A peaceful change:** Edda and Tomas jointly decide that Edda's brother can manage the farm, and Tomas has long wanted to see Asterisk. If Edda agrees, Tomas becomes **Open** to a limited journey. He may leave for a short expedition rather than permanently.
- **A world raid:** bandits attack the area and, under the world's allowed death rules, Edda is killed. The shared event updates both household records and transfers property once. Tomas becomes **Open** or **Eager**, depending on his personality; he may instead grieve and remain at the farm for a short period. The player learns of the raid from Tomas or from travelers.
- **Secretly caused harm:** the player or an ordered companion secretly arranges for the farm's stored harvest to be lost, shown only through its aftermath. The event records the player as the true cause. While Tomas does not know, the loss can make him **Open** to joining. There is always a chance he finds out. If Tomas learns the truth, the relationship breaks for good: he leaves the party or refuses to join, and may turn hostile. Notoriety grows only if word spreads.
- **Later business or colony:** even while Unwilling to adventure, Tomas could supply a player's business from his own farm. Moving to a player's colony would require both spouses to agree.

### B. The apprentice at Asterisk

A young adult apprentice helps build the Guild Outpost. They are **Open** because their current work is temporary and they are Curious. The player can ask them to join a short expedition. If the player persuades poorly, the apprentice says they must finish today's work; the player can retry after completing a small helping task or the next day. If the first companion has not yet been recruited, this apprentice can serve as one of the early free recruitment opportunities. Their starting Paths remain appropriate to the early Valewood loop.

### C. The indebted merchant

A traveling merchant in Valewood owes an established supplier after losing cargo. The player sees the merchant's concern after talking with them. Paying the supplier transfers the player's existing currency to that supplier and closes the debt once. The merchant becomes **Eager** and offers to join the party. Later, the same merchant could manage a player's business instead. If the player originally stole that cargo in secret, resolving the debt can still grant this benefit until the merchant discovers the theft. There is always a chance of discovery, and discovery ends the relationship.

### D. The guard and the spouse never met

A guard at Asterisk is **Unwilling** because of current duty and loyalty to the faction. Completing favors does not immediately override that duty. If the guard later retires from duty or is dismissed after a change in leadership, the guard becomes **Open**.

Before the player ever meets this guard, the guard's spouse meets the player on the road. The spouse's household blueprint already names the guard. A distant life event then changes the guard's job. The settlement stores a pending delta for the guard. When the player later inspects the guard, generation applies that delta and shows the same spouse, home, and job change. The guard's recruitment state reflects the changed life.

## 8. Staged cut list (Q7) — proposal

| Stage | Include |
| --- | --- |
| **First Valewood loop** | Inspect every NPC; four information levels, with a simplified status menu; generated Path histories from approved Paths; household and workplace consistency; authored Gareth; Unwilling, Open, and Eager states with clear reasons; at least two early recruitment opportunities; hire, persuade, rescue, and help routes; a small set of life events such as job loss, injury, loss of home, and taking a Path; saved deltas; coarse births and aging; families, clans, houses, marriage, and basic inheritance with compact lineage records; reformed-bandit recruitment |
| **Next addition** | Debt, migration, event-driven recruitment, more kinds of distant life events, and more detailed family histories |
| **Businesses and colonies** | Recruiting directly into businesses and settlements; whole households moving; employment changes |
| **Later optional systems** | Large succession disputes, ceremonies spanning many generations, advanced inspection abilities, and larger kingdoms |

## 9. Open questions for the owner

1. ~~How much is visible on first inspection?~~ Resolved by decision 19: basic status first, more as the player gets to know the NPC.
2. How often may ordinary NPCs die from world events when companion defeat is recoverable by default?
3. Reformed bandits can be recruited (decision 20). Still open: should any other NPC groups be excluded besides children and essential role holders?
4. Births, aging, and family lines exist from the start (decisions 22 and 27). Decision 35 sets the time scale: 1 life-year every 7 in-game days.
5. ~~Should everyday professions exist?~~ Resolved by decision 23: everyday Profession Paths such as farming and trading exist.
6. ~~Should player-caused harm never improve recruitment?~~ Resolved by decision 21: undiscovered harm can ease recruitment, with a chance of discovery.
