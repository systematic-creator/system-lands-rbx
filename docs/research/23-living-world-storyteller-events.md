# 23 — Living world and storyteller: travelling groups and event pacing

**Target file:** `docs/research/23-living-world-storyteller-events.md`
**Scope:** System Lands (RBX) only.
**Status:** Research and proposals. Not canon; requires lead review and owner approval.

This report decides which world events occur, why, and when. The technical simulation and AI budgets remain in [12 — NPC and off-screen simulation](12-npc-party-ai-offscreen-simulation.md). Player raids are covered by [13](13-banditry-crime-notoriety.md), player merchant businesses by [14](14-craft-houses-merchant-guilds.md), quest delivery by [16](16-great-system-ui-titles-quests.md), and colony defense by [19](19-colony-campsite-to-kingdom.md).

**Verified facts** carry source links and were read on 2026-12-28. Community wikis and guides may lag behind current game versions. Everything proposed for System Lands is a **proposal**, including all values. Reference games are inspiration only.

## 1. Reference comparison — verified facts

| Game | Observed design | Lesson for System Lands (opinion) |
| --- | --- | --- |
| *RimWorld* | Storytellers differ in pacing: Cassandra builds tension in cycles, Phoebe leaves longer calm periods, and Randy is unpredictable. Events depend partly on colony wealth, colonists, injuries, and time since the last major event. Traders and visitors arrive; letters announce events. Raid size uses wealth and combat strength. | Use a patterned default with recovery periods. Adapt threats gently to the player's condition. |
| *Kenshi* | Trading caravans travel with guards. Allied factions' patrols may accompany the player. Factions send representatives to demand loyalty from new player settlements, and later visits or assaults can follow from the player's dialogue choices. | Let different groups meet and react in the world, and give visits an identifiable sender. |
| *Mount & Blade II: Bannerlord* | Villages produce goods and towns consume them; clan caravans choose their destinations automatically and do not trade with factions at war with their own. Attacking a caravan or village can start a war in peacetime. Armies need to be maintained and disband when they cannot be sustained. | Connect deliveries to actual settlement needs. Give travelling armies an end condition. |
| *Wartales* | Caravans travel along roads on the world map and can be attacked. Merchants may flee when attacked, leaving guards to fight. Encountering groups on the world map can lead to combat, and each region has a main scenario in which the player chooses between competing factions. | Put visible travellers on roads and let attacks have consequences beyond loot. |

Sources: [RimWorld AI Storytellers](https://rimworldwiki.com/wiki/AI_Storytellers), [RimWorld Cassandra Classic](https://rimworldwiki.com/wiki/Cassandra_Classic), [RimWorld Events](https://rimworldwiki.com/wiki/Events), [RimWorld Raid Points](https://rimworldwiki.com/wiki/Raid_points), [Kenshi Travelling traders](https://kenshi.fandom.com/wiki/Wandering_Trader), [Kenshi Events](https://kenshi.wiki/events), [Bannerlord trade guide](https://vaagame.com/en-US/guides/bannerlord-trade-workshops-caravans), [Bannerlord raiding guide](https://blink5.org/mountandblade-bannor-lords-2/raiding-villages-and-caravans), [Bannerlord Army](https://mountandblade.fandom.com/wiki/Army), [Bannerlord caravan routes](https://blink5.org/mountandblade-bannor-lords-2/caravan-routes-safe-paths), [Wartales Combat](https://game.wiki/wartales/combat), [Wartales Region Scenarios](https://game.wiki/wartales/region-scenarios), [Item Level Gaming on Wartales caravans](https://itemlevel.net/wartales-is-attacking-caravans-worth-it/), [Wartales community update report](https://www.player.one/wartales-fleeing-merchants-and-improved-ally-system-implemented-community-149185).

## 2. Caravan and travelling-group lifecycle (Q1) — proposal

NPC caravans reuse the loading, pricing, and cargo rules in [14 §6](14-craft-houses-merchant-guilds.md#6-trade-routes-and-caravans--proposal). This section adds how the world decides to send them.

1. **Need or surplus:** once per simulation morning, a settlement checks whether it has surplus goods above its reserve or knows of another settlement's shortage. Its knowledge comes from previous deliveries and messages, not from a perfect global view.
2. **Choose destination:** prefer a known destination that needs the goods, is reachable, and permits trade. Break ties using saved seeded RNG. If no destination is suitable, keep the goods at home.
3. **Reserve and load:** reserve the goods in the origin's storage, then physically load them into the cart or carriers' inventories. Also load food for the travellers. If workers, guards, or a cart are unavailable, postpone departure.
4. **Choose route:** use known roads first. Compare travel time with known dangers, closures, and tolls. Store the route and departure time.
5. **Depart:** schedule departures in the morning, staggered by settlement. Avoid sending every caravan on the same road at exactly the same time.
6. **Travel:** use full simulation near the player and the existing abstract travel records elsewhere ([12](12-npc-party-ai-offscreen-simulation.md)).
7. **Arrive and unload:** unload goods into the destination's storage or sell them through a recorded exchange. Any unsold goods remain with the caravan.
8. **Return or continue:** carry return goods or payment home, or take another load if available. Record completion and schedule the next check. A caravan cannot deliver the same cargo twice.

| Interruption | Outcome |
| --- | --- |
| **Delayed** by a blocked road or ford | Stop at the last reachable point, wait, reroute, or return home. Update estimated arrival; notify the player only if they track that caravan |
| **Helped** by the player clearing a road, giving food, or escorting | Continue sooner or with less risk. Escort rewards come from the caravan's own funds and are reserved when accepted |
| **Attacked** near the player | The player can intervene, watch, or leave. Resolve through normal combat |
| **Threatened** off-screen | Follow [12](12-npc-party-ai-offscreen-simulation.md): hostile groups avoid, pursue, or wait by default, and no abstract battle is approved. The caravan waits, reroutes, or turns back, keeping its cargo |
| **Cargo stolen** | Move only existing goods to the thieves, ground, or survivors. Record each transfer |
| **Caravan abandoned** | Survivors return home or seek the nearest friendly settlement. Remaining cargo stays where it was left |

**Example:** a Valewood farm holds 12 bundles of food and keeps 8 for itself. Asterisk needs building supplies but also has low food. The farm loads 4 bundles; a traveller escort carries them east. If the party clears a fallen tree, the caravan arrives on time and unloads 4 bundles at Asterisk. If bandits take 1 bundle, Asterisk receives 3, and the bandits hold 1. Numbers here are illustrative proposals.

**Other travelling groups** use the same origin, route, and return structure: faction patrols, messengers, migrants, hunters, and wandering traders. Patrols carry their own supplies and return to their base.

## 3. Other off-screen faction actions (Q2) — proposal

Faction relationships, territory, and wars follow [22 — Factions, diplomacy, and territory](22-factions-diplomacy-territory.md).

Each active region allows at most **2** new off-screen faction activities per simulation day. Check them once per simulation day with the event scheduler.

| Activity | Why it happens | Evidence the player can find |
| --- | --- | --- |
| Patrol a road | Recent attacks or a treaty requiring shared patrols | Patrol tracks, a marked roadside post, travellers saying the road is safer |
| Repair a road or bridge | A route is blocked and the faction has workers and materials | Work site, moved materials, reopened route |
| Gather supplies | Settlement stock falls below its reserve | New stumps or harvested plants, a work camp, residents discussing the need |
| Scout a ruin | A guild wants knowledge or resources | Survey markers, a scout's note, a rumor at Asterisk |
| Investigate a crime | A report reached the appropriate faction | Notices or questioning by guards, following [13](13-banditry-crime-notoriety.md) |
| Send an envoy | A dispute, trade proposal, or request for peace | Messenger on the road, sealed letter, changed banner at a settlement |
| Fortify or withdraw | War pressure or an approaching threat | New barriers, abandoned outpost, residents' accounts |

Use existing people and materials. Off-screen work records the same changes as nearby work. Limit evidence objects and remove old minor traces after several days; keep important changes until the world changes again.

## 4. Event catalog (Q3) — proposal

Every event stores a stable ID, cause, participants, location, start time, expiry, and outcome. Prefer events caused by existing world conditions.

| Event | Trigger | Warning signs | Player choices | Aftermath if ignored or resolved |
| --- | --- | --- | --- | --- |
| **Shortage** | Settlement food or essential material stays below reserve for 1 day | Fewer goods at market, notice board request, residents discussing supplies | Deliver goods, escort a shipment, trade, or do nothing | Residents send for aid or ration supplies. Arrival of other goods ends the shortage. No permanent settlement loss from one shortage |
| **Rescue** | A traveller or scout is stranded after an incident; not during the tutorial unless scripted | Calls for help, tracks, damaged cart | Help directly, send directions, or pass by | Another traveller or local patrol eventually rescues them, or they reach safety later. Helping earns recognition if others learn of it |
| **Road trouble / peaceful opportunity** | A fallen tree, broken cart, travelling merchant, or festival preparation | Visible scene or conversation | Clear the obstacle for any traveller, trade, repair, join in, or ignore | Local workers clear it later; merchant continues along the route |
| **Monster surge** | Creatures spread from an existing den after several quiet days, or a den is disturbed | More tracks, frightened birds, warning from hunters | Avoid the area, hunt, drive creatures away, warn a settlement | Patrols or hunters reduce the group over time. Creatures return toward their den after the event expires |
| **Migration** | War, repeated shortages, or a settlement offering homes | Families on the road carrying belongings, messages between settlements | Escort, share food, offer housing later, or leave them alone | Migrants travel to a known welcoming settlement. If none accepts them, they rest at a temporary refuge and try another route |
| **Raid threat** | An outlaw or enemy faction has a reason and an available group | Scouts, road warning, messenger | Defend, warn others, negotiate, intercept, or avoid | Defenders follow [19 §5](19-colony-campsite-to-kingdom.md#5-colony-defense-overview-q5--proposal). The raid ends after a limited attempt; attackers withdraw with only goods actually taken |

In the first loop, avoid combining a raid and a monster surge. Migration and raids on player colonies are deferred until colonies exist.

Events can create optional quest offers under [16](16-great-system-ui-titles-quests.md), alongside authored stories ([vision §5](../vision.md#5-decisions--owner-2026-12-28)). An event does not require the player to accept a quest.

## 5. Storyteller and pacing (Q4) — proposal

| Approach | Strength | Weakness |
| --- | --- | --- |
| **Patterned** | Predictable rhythm with built-in recovery time | Can feel repetitive if every cycle is identical |
| **Random-leaning** | Surprising combinations | Can stack several threats or produce long empty periods |
| **Adaptive** | Responds to player condition and world needs | Can feel artificial if it changes too obviously |

**Recommendation:** use a **patterned scheduler with small adaptive adjustments**, selecting events from real world conditions. Routine caravans and patrols run on their own schedules and do not count as major story events.

**Scheduler:**
1. Evaluate new event opportunities every **5 minutes of simulation time**, and when a significant world condition changes. A simulation day is 1,200 seconds in the prototype baseline ([05 §3](05-original-system-lands-audit.md#3-runtime-registry-prototype-baselines)), so this is about four checks per day.
2. Build a list of eligible events whose causes exist and whose participants and materials are available.
3. Remove events blocked by cooldowns, location conflicts, or current limits.
4. Choose among the remaining events using weights and a dedicated saved seeded RNG stream. Allow **no event** as a valid result.
5. Save the chosen event and its participants so reloading does not reroll it.

**Proposed limits for the first loop:**
- At most **1 major threat** and **2 minor events** active near the player.
- At least **5 minutes** between new player-facing events.
- After a major threat, enforce **10 minutes** without another major threat, equivalent to half a prototype simulation day.
- Target roughly **two peaceful or minor events for each major threat** over time.
- Do not repeat the same event type in the same settlement within **1 simulation day**.
- No major random event during the tutorial, while the party is resting in a protected opening camp, or in the first **3 minutes** after loading.
- If a solo player is seriously wounded, if two party members are seriously wounded, or if the party has just suffered a defeat, suppress new major threats until the party has rested. Do not reduce a solo player's events to nothing; use smaller threats and more peaceful events.

World events also change individual NPC lives. Every NPC and character has its own LitRPG status menu and simulated life, outlined by the Paths they have taken and completed ([vision §5, owner decision 10](../vision.md#5-decisions--owner-2026-12-28)). A death in the household, loss of a job, raid, or migration changes that NPC's recorded life and may make an NPC who previously declined interested in recruitment. Recruitment is never automatic: the player still approaches the NPC, and most NPCs remain tied to their existing lives while those lives are stable.

**Prevent compounding:** a shortage cannot itself immediately trigger a raid and a migration at the same settlement. Allow at most one follow-on event, and schedule that follow-on only after a delay. Give settlements a basic recovery action, such as requesting aid or sending workers to gather, so an ignored event resolves without the player.

**Settings:** offer **Calm**, **Standard**, and **Eventful**. Calm lengthens intervals and reduces hostile events. A separate option can reduce notification frequency without changing the world.

When game speed increases, the scheduler follows simulation time. Do not create a burst of events to compensate for skipped or delayed checks.

## 6. News, ignoring events, and pause (Q5) — proposal

- **Nearby:** the player sees or hears the event directly.
- **Local settlement:** residents, notice boards, and arriving travellers share what they know.
- **Distant:** couriers, caravans, and travellers carry news along roads. A report records its source, time, and certainty. Rumors can describe an approximate location without exposing exact hidden contents.
- Do not send an instant notification for every distant event. Only urgent threats to the player's own party or settlement that the player could know about appear as prominent warnings.
- Use the notification priorities in [16](16-great-system-ui-titles-quests.md). Put ordinary news in **Messages** and optional leads in the journal.

**Ignoring events:** every event has an expiry or a resolution without the player. On expiry, release unused reservations, return borrowed goods or leave them at their recorded location, send participants home, and close any linked quest with a short explanation. Ignoring an event has no hidden penalty unless the player accepted a commitment.

If an event becomes irrelevant because the player or another character solved its cause, close it immediately. Prevent stalled states, such as a caravan remaining under attack after its attackers are gone, by checking active events at each scheduler step.

**Tactical pause:** the player pauses by pressing pause; switching to the top-down view does not pause the game. While paused, all event timers, caravan travel, cooldowns, and news delivery stop. Nothing new starts during pause. The player can read existing messages. On resume, continue from the saved simulation time. Logging off stops the simulation; there is no offline progress ([vision §5](../vision.md#5-decisions--owner-2026-12-28)).

## 7. Phone and Xbox presentation and cut list (Q6) — proposal

- **In the world:** use simple silhouettes built from Roblox primitives: a cart, carried bundles, banners, or a damaged road marker. Pair brief sounds with visual cues.
- **Map:** show known event areas with a distinct icon. Show approximate areas when information is uncertain. Do not reveal undiscovered cells by panning.
- **Phone:** show one short side notice at a time. Tap it to read details or track the location. Allow **Ignore** to dismiss the notice without accepting or abandoning anything.
- **Xbox:** use the same short notice and open its details from the Messages list. D-pad or left stick moves focus, **A** confirms, and **B** closes. Never force focus away from direct-control combat.
- Keep each notice to one sentence, for example: "A food cart heading to Asterisk is stopped at the west ford."

| First Valewood loop | Later additions |
| --- | --- |
| One or two caravans between Asterisk and a nearby village | Caravans across several regions |
| One small patrol and occasional travellers | Multiple faction patrols and envoys |
| Road trouble, rescue, shortage, and one small creature threat | Large monster surges, migrations, and faction wars |
| Patterned scheduler with cooldowns and recovery period | Selectable storyteller styles beyond Calm, Standard, and Eventful |
| Local dialogue, short notices, and journal leads | Courier network and detailed regional news history |
| No raids on player settlements | Colony visits and raids, when colonies are added |

Physical rewards come only from existing goods, and participation grants progression only through existing rules for successful actions. Events count toward the NPC limits in [12](12-npc-party-ai-offscreen-simulation.md). No event or recovery option requires Robux.
