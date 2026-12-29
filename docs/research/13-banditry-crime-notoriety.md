# 13 — Banditry, crime, witnesses, and spreading notoriety

**Target file:** `docs/research/13-banditry-crime-notoriety.md`
**Scope:** System Lands (RBX) only. The player as thief or raider. Defense of the player's own settlements is out of scope.
**Status:** Later play style. Research and proposals only; not canon until the lead reviews it and the owner approves it. The first loop remains adventuring with a small party.

Reference games are inspiration only. Facts below were read on 2026-12-28; community wikis may lag behind game versions, so the comparison mostly avoids version-specific values. Every design for System Lands is a **proposal**.

## 1. Comparison of reference games — verified facts

| Game | What counts as a crime | Detection and spread | Bounties and longer-term standing | Resolution |
| --- | --- | --- | --- | --- |
| *Kenshi* | Separate offences include trespassing, burglary, theft, looting unconscious people, assault, and escaping prison. Some offences exist only under certain factions; one faction bans particular items. Attacking enemies classed as bandits does not itself give a bounty. | Characters who witness a crime against their faction or allies may attack. Residents of private houses often ask the player to leave before charging trespass. | Most bounties fade over time. A bounty above c.10,000 makes a character notorious and it no longer expires on its own. Captors may cage the character; allies ignore a wanted character unless they witness a crime. | Serve the sentence, escape (a further crime), or have another character pay bail, listed as double the bounty. |
| *Wartales* | Theft, attacks on civilian groups and trading caravans, burglary, and fights with the Guard. | Suspicion is shown on the world map. Stolen items are marked as stolen. | Suspicion starts active pursuit when the warband becomes Wanted at 100; it ends below 50. The warband as a whole carries Suspicion. | Pay a fine, return goods, negotiate, hand over a companion, wait, or hand in eligible outlaw prisoners. |
| *Mount & Blade II: Bannerlord* | Attacking caravans, forcing villagers to give supplies, and raiding villages. The same attack on an enemy during war, including as a mercenary, carries far less penalty. | Attacks lower relations with the target faction and raise a criminal rating; enough offences can ban the player from towns or start a war. | Raiding takes time after defeating militia, leaving the raider exposed to arriving nobles. A looted village stops producing and supplying recruits for a time. | Players often operate away from towns where they want to keep trading. |
| *Red Dead Redemption 2* | Murder, theft, trespass, and many lesser offences; killing in a duel is not treated as murder. | A witness must report the crime. Witnesses can be bribed, intimidated, or killed first. A report may describe an unknown suspect if the witness could not identify the player. | Active pursuit can end while the bounty remains. Bounties are tracked separately by state. Honor changes even for unseen crimes and affects story and some prices. | Pay at a post office, which can settle bounties from any state, or surrender. |

Sources: [Kenshi Wiki: Bounty](https://kenshi.wiki/bounty), [Kenshi factions](https://kenshi.wiki/holy-nation), [Kenshi faction relations](https://kenshi.fandom.com/wiki/Guide_to_Faction_Relations), [Wartales: Crime and Suspicion](https://wartales.fandom.com/wiki/Crime_and_Suspicion), [Game Rant on Bannerlord banditry](https://gamerant.com/mount-blade-2-bannerlord-best-things-do-bandit/), [Eurogamer on RDR2](https://www.eurogamer.net/red-dead-redemption-2-bounty-wanted-how-to-pay-bounties-lose-wanted-level-4975), [RDR2 Bounty wiki](https://reddead.fandom.com/wiki/Bounty), [RDR2 Honor wiki](https://reddead.fandom.com/wiki/Honor), [Polygon on RDR2 bounties](https://www.polygon.com/red-dead-redemption-2-rdr2-guide/2018/11/14/18092958/bounty-hunting-wanted-witness-crime/).

**Opinion:** take from RDR2 the delay between witnessing and reporting and the split between seeing and identifying; from Kenshi, faction-specific laws; from Wartales, consequences for a whole travelling band; from Bannerlord, the effect of war and the time cost of raiding.

## 2. Crime definitions (Q1) — proposal

Each action is classified against the **law of each interested faction**, not by one universal label.

| Action | Default rule | Variation |
| --- | --- | --- |
| Theft | Taking an item with an owner, or taking it from a container, without permission | Currency and goods carry owner and provenance IDs. Unowned wilderness resources are free unless a faction regulates that area. |
| Trespass | Entering or remaining in a private or restricted area after a warning | Private buildings can open at certain hours. Show ownership before entry. |
| Assault | Starting an attack on a non-hostile person | Defending against an ongoing attack is lawful if the defender stops when the attacker surrenders or flees. |
| Killing | Finishing a defeated person lethally | A lawful wartime combatant may be defeated; attacking civilians remains a crime in war. |
| Looting | Taking items from a defeated or unconscious person | Allowed after lawful combat or against declared hostile raiders; taking clearly personal keepsakes can still be theft. |
| Raiding | Seizing multiple goods by force or threat from a caravan or settlement | During a declared war, the raider's side may authorize a military supply seizure; the victim's side still treats it as an attack. |

Store three facts with the action: acting character, owner or victim, and the war or treaty state at that moment. A later peace treaty does not rewrite history, but a treaty may grant amnesty. Show the player the likely legal status before confirming an ambiguous action, for example an owned-item marker and a "this may be a crime here" prompt.

## 3. Crime → witness → rumor → faction-response flow (Q2, Q3) — proposal

1. **Action.** Record a crime event with actor, companions present, location, time, and transferred items.
2. **Detection.** Nearby NPCs check sight and sound.
3. **Knowledge.** Each observer stores what it learned: the act, the evidence, and the identity or description of each participant.
4. **Decision.** The observer reports, hides, intervenes, or stays silent.
5. **Report.** The observer, or a messenger, travels to an authority or shares the story with another person.
6. **Rumor.** The story moves between settlements with travellers.
7. **Response.** Only factions that receive the information act, according to their own laws and interests.

### Detection

- **Line of sight:** check distance, facing, and obstruction. A person asleep or facing away usually does not see the act.
- **Sound:** breaking a lock, shouting, and fighting create noise events. A listener may investigate and discover evidence without knowing who caused it.
- **Darkness:** night and cover shorten recognition distance. Shadows can allow a witness to see that something happened while failing to identify anyone.
- **Evidence:** an owner who later notices missing stock, a broken door, or a robbed caravan creates an **unknown-culprit** report. Discovering distinctly traceable stolen goods can connect an item to a holder, but the holder may explain or return it. Evidence alone does not increase notoriety.
- **Identification:** save identification separately for each party member. Levels are **none**, **description** (species, clothing colors, distinctive equipment), and **identified** (known by face or name). NPC recognition uses familiarity: a merchant in a town the player visits often recognizes the player more easily.
- **Disguises:** a hood or mask hides identity only if worn before the witness sees the face. It does not erase earlier identification. Keep disguises disabled in the smallest version.
- **Companions:** a companion who commits a crime is the actor. Following the player's direct order also implicates the player if a witness sees the player direct it. Automatic behavior must not start a crime without a player order.

Proposed prototype values: daytime sight up to 12 tiles in a forward cone; darkness reduces this to 6 unless the actor is lit; recognition needs a closer range, about half the sight distance. Limit checks to nearby NPCs and noise events.

### Spreading, distortion, and fading

- A direct witness has **confidence 100**. Each retelling lowers confidence, proposed by 20, and stops when confidence would fall below 40 or after **3 retellings**.
- Local spread: a witness tells a guard or town authority on arrival. The authority records the case for that settlement.
- Between settlements: existing travellers, caravans, and couriers carry rumors. They arrive according to normal travel time, including off-screen travel. No instant world notification.
- Between factions: formal sharing requires an alliance, treaty, or shared interest. The receiving faction decides whether the act offends its own laws. A rival faction may ignore it or even welcome an attack on its enemy.
- **Distortion:** at each retelling, use saved seeded RNG to drop a detail or exaggerate. Proposed distortion may change the number of attackers or the amount stolen, but it must not randomly name an innocent character. Corrupt factions can add deliberate false accusations only as authored content, and the player must be able to challenge them.
- **Duplicate reports:** each faction counts one crime once, keyed by crime ID. A later report can add identification.
- **Nobody witnesses or reports:** the hidden event remains in the save for physical accounting only. Keep the loss discoverable: missing goods can later be noticed. Until a person learns of it, **notoriety does not change**.
- **Stopping a witness:** the player can persuade, bribe, or intimidate the witness. Bribes transfer existing currency. Silencing one witness does nothing to other witnesses or evidence already delivered. The authority itself, if it witnessed the act, needs no courier.
- **Fading:** rumors lose strength each day once settled. An open case against an unknown culprit remains as evidence for longer but does not affect the player's notoriety.

Notoriety grows **when, and only if, word of the crime spreads**: the trigger is the first time an observer tells any other person or authority, followed by the first time it reaches each new faction. A lone witness may react immediately, such as fleeing, without making the player notorious.

## 4. Notoriety, bounties, and morality (Q4, Q5) — proposal

| Record | Key | Changes | Removal |
| --- | --- | --- | --- |
| **Active pursuit** | Local settlement or patrol | Starts when guards know the suspect is nearby | Ends when the player escapes or surrenders |
| **Bounty / fine** | Faction + region + identified character | Created when that faction's authority receives an identified case | Paid, served, or cleared by restitution or amnesty |
| **Notoriety** | Faction; also the settlement where it is known | 0–100, rising only when word spreads | Slow decline after restitution; serious crimes leave a longer memory |
| **Personal memory** | Individual NPC | Victim remembers being robbed or helped | Personal apology, return of goods, or later help |
| **Standing** | Faction | Existing relationship, including lawful favors and crimes | Normal faction interactions |

**Recommendation: no global morality score.** System Lands is freedom-first, and factions can disagree about the same act. Separate faction records preserve that disagreement. Companion reactions can be personal: a companion may object to a crime without creating a hidden global score. Gareth Ashwood remains temporary during the tutorial and joins permanently only after his personal quest; crime should not bypass that requirement.

Proposed severity, applied once per faction that hears an identified report: trespass 2, theft 5, assault 10, caravan raid 20, settlement raid 30, killing 25. Unidentified rumors add a local warning ("travelers were robbed on the east road") and may increase patrols, but add no notoriety to the player. If the player is identified later, apply the increase then.

| Notoriety or severity | Response |
| --- | --- |
| 1–9, or first minor offence | Warning; guards may ask the player to leave or return an item |
| 10–29 | Merchants of that faction restrict trade or refuse stolen goods; a fine is offered |
| 30–59 | Local guards attempt to stop and arrest the player; bounty hunters may take the case |
| 60–100 | Stronger patrols and bounty hunters; entry to the faction's settlements is refused until resolved |

Escalate by crime severity as well: a reported killing or raid can go directly to an arrest attempt. Only the concerned faction and those that formally share its law respond.

**Who responds:** the victim's faction, local town guards, guards of an allied faction that shares reports, and bounty hunters paid from the faction's funds. Criminal groups may also protect their own interests if the player robs them.

**Resolving a case:**
- **Restitution:** return the actual stolen items, or equivalent replacement goods if the originals were consumed or destroyed. Returned items move physically.
- **Fine:** transfer existing currency from the payer to the faction. Offer a smaller amount for returning goods.
- **Imprisonment:** a short, skippable custody period. The rest of the party can pay to release the prisoner. The player is not permanently separated from the game.
- **Service:** optional lawful work for the victim or settlement.
- **Reconciliation:** after settling all open cases, deliver supplies or complete a task for the victim. This lowers notoriety faster than waiting.
- Bribery of witnesses is itself a social risk; it does not restore goods.

## 5. Caravan and settlement raids (Q6) — proposal

**Caravan raid**
1. **Scout:** watch the road or use Observation and Tracking to learn route, cargo, guards, and nearby witnesses. Show uncertain information as uncertain.
2. **Choose approach:** wait at a narrow road, follow from cover, or negotiate. The player may instead protect the same caravan or trade with it.
3. **Confront:** demand a toll, demand cargo, or attack. The caravan may pay, flee, or fight. A successful threat can avoid a fight.
4. **Fight if needed:** start from current world positions with the existing tactical pause.
5. **Take loot:** move only items that exist in the caravan's cargo or individuals' inventories into a party member's inventory. Respect carry limits. Leave excess where it is, using ground piles of at most 4 distinct stacks.
6. **Escape:** survivors may run to report. Carrying capacity determines how much the party can take in one trip.
7. **Sell or use:** ordinary merchants who know the goods are stolen refuse them; fences pay less. Keep provenance on stolen items.

**Settlement raid (deferred beyond the first caravan raid)**
1. Scout storage, guards, civilians, alarms, and escape routes.
2. Choose a limited target, such as one storehouse, or a larger raid. Civilians flee or hide.
3. An alarm can call local defenders. The longer the party stays, the greater the chance that reinforcements arrive.
4. Take goods over time from physical storage. The player can withdraw at any time with what they already carry.
5. Leave a reduced food or material stock that affects the settlement's normal life.

**Recovery:** the settlement gathers, produces, and receives aid using actual materials. No instant refill. If every replacement would otherwise appear from nowhere, have neighboring settlements send a real relief shipment. A raided settlement remembers the raider only if it learned who did it. Returning goods during recovery helps reconciliation.

The trade-off is immediate goods and a tactical challenge against lost access to shops, risk to companions, transport limits, and damage to a place the player may later need.

## 6. Player feedback and switching play styles (Q7) — proposal

- **Before acting:** mark owned objects and private areas when inspected. Use the same ownership symbol on phone and Xbox.
- **Detection:** a small icon above the observer shows **noticed**, **recognized**, or **heard something**, with a distinct shape and short text so color is not the only cue.
- **Reporting:** "Witness going to report" appears briefly, with a map marker. After the report, a queued notice says which settlement heard the rumor and where it is spreading.
- **Hunters:** show a named entry in a **Wanted** journal: faction, region, bounty, reason, and known hunters with their last reported location. Do not reveal exact positions of hunters the player could not know about.
- **Phone:** tap the notice or the journal entry to expand it. Keep persistent indicators to one compact badge at the edge of the screen.
- **Xbox:** show the same journal from the pause or command menu; D-pad moves, A opens details, B goes back, matching the controller conventions in [01 §10](01-unified-path-system.md#10-phone-and-xbox-ui-rules).
- Do not interrupt direct-control combat with pop-ups. Pause rumors along with the simulation during tactical pause.

**Switching:** there is no mode lock. A player can settle cases, reconcile, and return to lawful adventuring. Another region where the rumor has not arrived may still welcome the player. Criminal contacts can offer work after a lawful period. Quest-critical characters surrender instead of dying, and essential services always have an alternative provider, so a criminal run cannot soft-lock the game.

## 7. Paths and 13+ content (Q8) — proposal

- Use the signed-off [v1 Path System](01-unified-path-system.md) unchanged: 4 shared slots plus 1 Class slot, shared slots growing to 6, and the dedicated Profession Path slot unlocking on reaching Tier 3 of, or completing, a Profession Path in a shared slot. Basic, Advanced, and rare Elite Class Paths have 5 Tiers; standard Elite Paths have 3.
- Scouting feeds existing **Observation** and **Tracking**; taking loot uses **Loot**; stealth-tagged combat can relate to **Hunter**; leading a group can relate to **Leadership**. Fighting uses existing weapon proficiencies.
- Award progress only for successful actions, once per event, with existing difficulty weights and repetition limits. Taking stored goods back and forth between characters must not award practice.
- Notoriety grants no new currency, level, or automatic Path. Any new criminal Path needs separate owner approval.
- **Content:** use stylized fantasy violence without gore or dismemberment. Make non-lethal knockout and surrender the default outcome for defeated people. Do not show torture, slavery, sexual violence, or attacks on children; keep children out of raid targets entirely. No alcohol or other real-world drug content.
- Roblox describes Mild content as possibly containing repeated mild violence, and Moderate content as possibly containing moderate violence. Creators must disclose violence through the content questionnaire. [Roblox content ratings](https://create.roblox.com/docs/production/promotion/content-maturity) Aim to keep this feature on the mild side and recheck the questionnaire when it ships.

## 8. Smallest later addition and cut list (Q9) — proposal

**Smallest deferred addition after the first Valewood loop:** one settlement and one nearby road camp belonging to a single local faction. Allow theft from marked owned containers and one optional caravan robbery. Use direct sight witnesses, one local authority, and travelers who carry word to one neighboring settlement. Include fines, restitution, a warning, and guards. Keep all other crime features deferred.

| Deferred beyond the smallest addition |
| --- |
| Disguises and false identities |
| Distorted rumors and spreading across many regions |
| Multiple factions with different laws; war and mercenary authorization |
| Settlement raids and settlement recovery |
| Bounty hunters, imprisonment, and negotiated surrender |
| Fences and a criminal underground |
| Criminal Paths or criminal organizations |

## Sources

- [Kenshi Wiki: Bounty](https://kenshi.wiki/bounty)
- [Kenshi Wiki: Holy Nation](https://kenshi.wiki/holy-nation)
- [Kenshi Wiki (Fandom): Guide to Faction Relations](https://kenshi.fandom.com/wiki/Guide_to_Faction_Relations)
- [Wartales Wiki: Crime and Suspicion](https://wartales.fandom.com/wiki/Crime_and_Suspicion)
- [Game Rant: Mount & Blade 2 Bannerlord bandit guide](https://gamerant.com/mount-blade-2-bannerlord-best-things-do-bandit/)
- [Eurogamer: Red Dead Redemption 2 bounty and wanted system](https://www.eurogamer.net/red-dead-redemption-2-bounty-wanted-how-to-pay-bounties-lose-wanted-level-4975)
- [Red Dead Wiki: Bounty](https://reddead.fandom.com/wiki/Bounty)
- [Red Dead Wiki: Honor](https://reddead.fandom.com/wiki/Honor)
- [Polygon: Red Dead Redemption 2 bounties](https://www.polygon.com/red-dead-redemption-2-rdr2-guide/2018/11/14/18092958/bounty-hunting-wanted-witness-crime/)
- [RDR2.org: Wanted System](https://www.rdr2.org/wiki/wanted-system/)
- [Roblox: Content ratings](https://create.roblox.com/docs/production/promotion/content-maturity)
