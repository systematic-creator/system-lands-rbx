# 25 — Law and justice: guards, trials, jail, fines, and pardons

**Target file:** `docs/research/25-law-justice-guards-trials.md`
**Scope:** System Lands (RBX) only.
**Status:** Research and proposals. Not canon; requires lead review and owner approval.

This report begins when a faction receives a crime report under [13 — Banditry and notoriety](13-banditry-crime-notoriety.md). Detection, rumors, and the basic definitions of crimes remain there. It develops the existing resolution options into a detailed process. Faction standing and treaties follow [22 — Factions, diplomacy, and territory](22-factions-diplomacy-territory.md).

**Verified facts** carry source links and were read on 2026-12-28. Community wikis and guides may lag behind current versions. Everything proposed for System Lands is a **proposal**, including all values. Reference games are inspiration only.

## 1. Reference comparison — verified facts

| Game | Observed design | Lesson for System Lands (opinion) |
| --- | --- | --- |
| *Kenshi* | Each faction tracks bounties. Offenses have different bounty amounts and prison sentences; residents may warn trespassers before treating them as criminals. Police divide their time between patrolling and staying at the station. Players can deliver wanted characters to the relevant faction for a bounty. | Give warnings for minor offenses, keep cases faction-specific, and allow lawful bounty work. |
| *The Elder Scrolls V: Skyrim* | An arrested player can pay, go to jail, resist, or sometimes use another option. Stolen goods are confiscated into an evidence chest. Bounties are tracked by hold, and some settlements offer fewer choices. Serving time removes progress toward skill levels. | Offer clear choices at arrest and store confiscated items separately. Do not remove Path progress as punishment. |
| *Mount & Blade II: Bannerlord* | Criminal ratings are separate for each faction and can restrict access or lead to war. Ratings decline over time; payment may leave some rating. Captured characters can be released or ransomed. Peace can free captives but does not necessarily erase a criminal rating with the captor. | Separate criminal cases from military captivity. Let settling a case close it while relationships recover more slowly. |

Sources: [Kenshi Bounty](https://kenshi.wiki/bounty), [Kenshi Police Station](https://kenshi.wiki/police-station), [UESP Skyrim Crime](https://en.uesp.net/wiki/Skyrim:Crime), [Bannerlord criminal rating guide](https://blink5.org/mountandblade-bannor-lords-2/roguery-crime), [Bannerlord prisoners guide](https://gamerofpassion.com/bannerlord-prisoners/), [Bannerlord captivity guide](https://blink5.org/mountandblade-bannor-lords-2/captivity-escape).

## 2. Guard response flow (Q1) — proposal

1. **Receive case:** a guard acts only on information their faction has received from [13](13-banditry-crime-notoriety.md), or that the guard witnessed directly.
2. **Patrol or post:** guards follow their existing schedules. They do not know where a suspect is unless they see the suspect or receive a fresh report.
3. **Warn:** for minor trespass, carrying a weapon into a restricted place, or an unclear situation, tell the character to stop or leave. Show the required action.
4. **Question:** if the report contains only a description, the guard asks about the incident. The player can explain, offer to show items voluntarily, or leave. A description alone does not justify arrest.
5. **Demand surrender:** if the character is identified, the guard names the alleged offense and offers settlement or surrender.
6. **Pursue:** if the suspect flees, guards follow and call nearby guards of the same faction.
7. **Arrest:** use non-lethal restraint. If the suspect fights, guards defend themselves and use defeat as in [20](20-party-tactical-combat.md).
8. **Give up or transfer:** ended pursuits and custody records are saved.

**Proposed pursuit limits:**
- Search the last known position for **30 seconds** of simulation time after losing sight.
- End local pursuit if the suspect remains unseen for **60 seconds**, or if the suspect crosses beyond the guards' permitted area.
- A guard may send word to the next post, but the next group only learns the report when that message arrives.
- Giving up ends **pursuit**, not the underlying case. A faction that later sees the identified suspect may reopen the confrontation.
- After a suspect escapes, do not immediately create another pursuit from guards who have no new information.

| Location | Guard behavior |
| --- | --- |
| **Towns and Asterisk** | Frequent visible patrols and fixed posts. Warn first for minor offenses. Nearby guards can reinforce. Bring prisoners to the local guard post |
| **Roads** | Small patrols between settlements. Investigate reported robberies, escort travelers, and stop known suspects. They do not chase far from their travelers or assignment; a captured suspect is taken to the nearest friendly post |
| **Faction borders and territories** | Enforce that faction's rules, such as entry warnings or protection agreements. Other factions' cases are ignored unless the factions formally share enforcement |
| **Outlaw camps** | No regular patrols. The group may demand restitution or expel offenders under its own rules |
| **Wilderness** | No automatic response. A bounty may still be held by a faction that knows of the crime |

Every NPC and character, including guards, fellow prisoners, and victims, has its own LitRPG status menu and simulated life, outlined by the Paths they have taken and completed ([vision §5](../vision.md#5-decisions--owner-2026-12-28)). Being arrested, losing property to a crime, or receiving a pardon changes that NPC's life record and may make a previously settled NPC willing to be recruited. Most NPCs can be recruited in varying ways when their circumstances make it viable; a guard with a steady job and a stable household does not leave just because the player asks. Use existing guards and the simulation limits in [12](12-npc-party-ai-offscreen-simulation.md). Do not spawn reinforcement guards without a source.

## 3. Offenses and consequences (Q3) — proposal

Fines below are **relative units**, because no currency or base prices are canon ([07](07-progression-pacing-economy.md)). Convert one unit to the game's currency when the economy is defined. Return of stolen property is separate from the fine.

| Offense | First or minor response | Standard consequence | No-money alternative |
| --- | --- | --- | --- |
| **Trespass** | Warning and request to leave | 1 unit if repeated | Leave and complete one small task |
| **Minor theft** | Return goods; warning for a first minor offense if goods are returned immediately | Return goods + 2 units | Return goods or equivalent property + 1 service task |
| **Major theft or looting** | Return goods | Return goods + 4 units | Return goods or equivalent + 2 service tasks, or short jail |
| **Assault** | Demand surrender | 4 units; compensate the victim if they lost property | 2 service tasks or short jail |
| **Escaping custody** | New case for the escape | Original penalty remains + 2 units | 1 additional service task or short jail |
| **Caravan raid** | Demand surrender; pursue if resisted | Return goods + 8 units; hearing available | Return goods or equivalent + 3 service tasks, or jail |
| **Settlement raid** | Hearing or pursuit | Return goods + 12 units; mandatory opportunity for a hearing | Return goods or equivalent + 3 service tasks and one restoration job, or jail |
| **Killing** | Hearing or pursuit | 12 units; hearing available | Jail or a longer restoration task; no permanent removal of Paths |

- Combine several offenses against the same faction into **one case settlement screen**, while keeping each crime record.
- Cap a combined payment at **16 units** and combined jail at **10 minutes of simulation time**.
- A first minor offense can end with a warning. Repeated offenses against the same faction within **3 simulation days** remove the warning option, but do not exceed the caps.
- Lawful self-defense, as defined in [13](13-banditry-crime-notoriety.md), is not an offense.
- Paying a fine transfers existing currency. If the paying character lacks currency, nearby companions may contribute their own with the player's confirmation.

## 4. Justice and redemption flow (Q2, Q3) — proposal

**Immediate settlement versus hearings**

| Approach | Strength | Weakness |
| --- | --- | --- |
| Immediate settlement | Fast and suitable for small offenses on a phone | Offers little chance to challenge weak evidence |
| Short hearing | Gives investigation, evidence, and persuasion a purpose | Too many hearings interrupt play |
| **Recommended mix** | Immediate settlement for minor offenses; optional hearing for any contested case; hearing offered for serious cases | Needs clear presentation of evidence |

**Flow**
1. **Confront:** guards state the charge.
2. **Choose:** surrender and settle, request a hearing, return to the guard post later under a short safe-conduct, or flee.
3. **Review evidence:** open one case screen.
4. **Decide:** dismiss, acquit, or find responsible.
5. **Serve or settle:** choose among available penalties.
6. **Release and reconcile:** return lawful belongings and update the case.

**Evidence rules:**
- **Direct identification:** a witness who clearly saw the character commit the act can support a finding.
- **Physical evidence:** recovered stolen goods show possession, but the holder may explain how they received them. Possession alone is not automatic guilt.
- **Rumor or description:** can cause questioning or start an investigation. It cannot by itself convict.
- **Contradicting evidence:** an alibi from a reliable witness, proof that the item was purchased, or identification of another actor can clear the suspect.
- Each piece of evidence appears as **Supports the charge**, **Challenges the charge**, or **Uncertain**. Never use a hidden random roll to decide guilt.

**Hearing:** one screen with up to **3 evidence entries** presented by the player, selected from known evidence. A local official reviews both sides. If no direct identification or corroborating combination of evidence supports the charge, dismiss it. If the player presents evidence that clears them, acquit them. Otherwise, the official can adjourn the case for further investigation when evidence is incomplete.

**Mistaken identity:**
- The player can request a hearing, show an alibi, or return an item they unknowingly acquired.
- Guards must return lawful property taken during the investigation.
- An acquittal closes that faction's case and removes notoriety caused only by that case. Other true cases remain.
- A dismissed case can reopen only with new evidence. Do not repeatedly accuse the player using the same rumor.

**Penalties**
- **Fine:** immediate transfer of existing currency to the faction.
- **Restitution:** return the actual goods to the victim or the authority. If goods were consumed or destroyed, transfer equivalent existing goods.
- **Community service:** choose a short local task such as carrying repair wood, clearing a path, or delivering supplies. Use existing materials. The player can travel and adventure between tasks, but the case remains open until completed.
- **Jail:** propose **2 minutes** of simulation time for a short sentence and **5–10 minutes** for a serious one. During jail, the prisoner can talk to another prisoner, inspect the room, plan an escape, or speak with a visiting companion. Allow **Serve the rest** to advance to the end of the sentence outside combat, applying normal food and time effects consistently.
- **Escape:** find a loose fastening, distract a guard, or have companions create an opening. The player receives a clear indication of likely risks. Escape creates a separate case; the original penalty remains.
- **Pardon:** a faction leader or village council may pardon the player after meaningful reconciliation, completion of a task for the faction, or an amnesty in a peace treaty. A pardon closes only the named cases. It does not automatically return stolen goods already recovered by victims.
- **Reconciliation:** after closing cases, an optional task for the victim can reduce remaining notoriety under [13](13-banditry-crime-notoriety.md). Show separately whether the legal case is closed and whether the faction still dislikes the player.

A player with no money can always choose community service or, when needed, jail. Basic food for a prisoner is supplied by the holding settlement from its stores; do not let jail cause a permanent loss.

**Offline and pause:** jail timers stop when the player presses pause. Switching to top-down view does not pause the game. Nothing advances while offline ([vision §5](../vision.md#5-decisions--owner-2026-12-28)).

## 5. Party members and confiscated items (Q4) — proposal

| Arrested character | Result |
| --- | --- |
| **One companion** | Control and party leadership stay with the Lost Wanderer. Other companions remain free unless separately identified in the case. The player can pay, arrange service, wait, or help the companion escape |
| **Lost Wanderer, with free companions** | Offer to continue controlling a free companion while the leader is held, or stay with the leader in jail. The companion acts as temporary field leader; this does not permanently change leadership |
| **Lost Wanderer, solo** | Play the jail scene directly. On release, return to the same character and location outside the guard post |
| **Several members** | Resolve their cases together where possible. Release times are individual only if their penalties differ |

Members who wait nearby can rest at a permitted location. Free companions do not automatically attack guards when another member surrenders.

**Item storage**
1. On arrest, move only the stolen items identified in that case into a physical **evidence container**.
2. For jail, also move weapons and other carried equipment into a separate **personal property container**, except a basic set of clothing.
3. Record each transfer with item IDs and quantities. Save the containers as part of the world.
4. After the case closes, goods identified as stolen are returned to their original owners by a physical transfer or courier.
5. On release, return personal property from the property container. If the character cannot carry everything, leave the excess in that container and mark it for collection.
6. If the prisoner escapes, equipment remains in the property container unless recovered during the escape.
7. Do not confiscate items from companions who are not involved, unless those companions knowingly carry the stolen goods and the faction has evidence of that.
8. Preserve quest-critical items: keep them in personal property and return them on release.

## 6. Optional lawful-play roles (Q5) — proposal

| Role | How to take part | Rewards and limits |
| --- | --- | --- |
| **Guard helper** | Report a crime, return lost goods, or help a nearby patrol separate a fight | Small recognition from the faction if its guards learn of the help |
| **Protector** | Escort a traveler or caravan, or defend a village | Payment from the issuer's existing funds; stolen goods recovered go back to owners |
| **Bounty hunter** | Accept a posted case, investigate, and bring in a living suspect after non-lethal capture | Reward reserved from the issuing faction's funds and paid once. If the player discovers the suspect is innocent, they can present evidence instead |
| **Investigator** | Collect testimony and physical evidence for a hearing | Recognition and access to further contracts |
| **Settlement leader** (later, optional) | Set a small number of laws for the player's own settlements | Uses the same justice process; residents respond to fairness and enforcement |

**Player settlement laws:** offer three presets: **Lenient**, **Standard**, and **Strict**. Allow simple choices for private storage, restricted areas, and whether first minor offenses receive warnings. Show residents a summary of current laws. Assign actual residents or hired guards to enforce them. A steward can resolve minor cases, while serious cases wait for the player or follow the steward's preset.

Do not allow execution, torture, slavery, or punishments involving children. Lenient and strict laws affect safety and resident satisfaction gradually, using [19](19-colony-campsite-to-kingdom.md).

Lawful actions award progression only through existing Path and proficiency rules. No role requires founding a settlement except leading one's own settlement.

## 7. Phone and Xbox flows (Q6) — proposal

1. **Surrender:** when a guard approaches, show a contextual **Surrender** action. Surrender opens the case and offers a pause button; the solo game pauses when the player presses pause ([vision §5](../vision.md#5-decisions--owner-2026-12-28)). The guard's demand remains visible until the player responds or moves away.
2. **Case screen:** show the faction, charge, evidence summary, and choices: **Pay**, **Return goods**, **Community service**, **Jail**, **Request hearing**, and **Leave / resist** where applicable.
3. **Payment:** show which character supplies each amount and item. Require a final confirmation before transferring anything.
4. **Hearing:** tap an evidence entry on phone to review it, then **Present**. On Xbox, D-pad or left stick selects, **A** confirms, and **B** returns without confirming.
5. **Jail:** show remaining time and available actions in a compact list. On Xbox, keep **Serve the rest** behind a confirmation.
6. Use large buttons and text labels. Never map a single combat button press directly to an irreversible payment.
7. In a private server with several human players, only the world owner or an agreed rule should pause everyone; this remains an owner decision ([vision §8](../vision.md#8-open-questions)).

## 8. Staged cut list — proposal

| Stage | Include |
| --- | --- |
| **First Valewood adventuring loop** | Clear ownership markers and one optional warning if the player takes owned goods. Full law enforcement is not required for this first loop |
| **First crime addition** | One local authority at Asterisk or another Valewood settlement: warnings, pursuit, surrender, restitution, fines, and community service, consistent with [13 §8](13-banditry-crime-notoriety.md#8-smallest-later-addition-and-cut-list-q9--proposal) |
| **Next addition** | Short hearings, evidence containers, road patrols, and guard-helper or protector jobs |
| **Later** | Jail, arrest of individual companions, escape, bounty hunting, and pardons |
| **Colony stage** | Laws and courts in the player's own settlements |

All settlement options are available without Robux.
