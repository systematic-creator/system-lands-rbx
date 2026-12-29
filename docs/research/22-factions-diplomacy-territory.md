# 22 — Factions, diplomacy, and territory control

**Target file:** `docs/research/22-factions-diplomacy-territory.md`
**Scope:** System Lands (RBX) only.
**Status:** Research and proposals. Not canon; requires lead review and owner approval.

This report defines political structure, relationships, and ownership. Crime reporting and notoriety remain as in [13 — Banditry and notoriety](13-banditry-crime-notoriety.md). Colony growth and internal vassal management remain in [19 — Colony growth](19-colony-campsite-to-kingdom.md).

**Verified facts** carry source links and were read on 2026-12-28. Community wikis and guides may lag behind current game versions. Everything proposed for System Lands is a **proposal**, including names and values. Reference games are inspiration only.

## 1. Reference comparison — verified facts

| Game | Observed design | Lesson for System Lands (opinion) |
| --- | --- | --- |
| *Mount & Blade II: Bannerlord* | Kingdoms are led by monarchs supported by vassal clan leaders. Local notables have individual relations with the player, while lords share relations within their clan. A mercenary is paid for service; a vassal can receive fiefs. Captured fiefs are awarded through a kingdom vote. | Separate a few personal relationships from faction standing, and let an adventurer work for a faction before governing land. |
| *Kenshi* | Major and minor factions contest or share areas, with border zones between larger territories. Alliances can anger an ally's enemies. Removing a minor faction's leader can destroy its base or let another faction occupy it; larger factions resist the loss of one leader. | Make borders and disputed areas visible. Show alliance consequences beforehand, and give large factions several leaders. |
| *Wartales* | Each region has its own factions. Regional scenarios ask the warband to choose between competing factions, changing which side wins and potentially replacing leaders. | Introduce factions through small local disputes with understandable sides. |

Sources: [Bannerlord Factions](https://mountandblade.fandom.com/wiki/Factions_(Bannerlord)), [Bannerlord relations guide](https://gamerofpassion.com/bannerlord-relations/), [Bannerlord mercenaries and vassals](https://blink5.org/mountandblade-bannor-lords-2/mercenary-work-vassalage), [Bannerlord kingdoms guide](https://vaagame.com/en-US/guides/bannerlord-kingdom-fiefs-influence), [Kenshi Factions](https://kenshi.wiki/factions), [Kenshi faction relations](https://kenshi.wiki/guide-to-faction-relations), [Kenshi World States](https://kenshi.wiki/world-states), [Wartales Region Scenarios](https://game.wiki/wartales/region-scenarios), [Wartales Regions](https://game.wiki/wartales/regions).

The sources consulted for Wartales describe faction choices and their story outcomes more clearly than a separate numerical reputation system. This report therefore does not assume one.

## 2. Faction and territory model (Q1) — proposal

| Faction type | Authority | Land and organization |
| --- | --- | --- |
| **Realm** | A ruler and a few subordinate leaders | May control several regions through settlements |
| **Town or village** | A local leader | Belongs to a realm or is independent; controls its local buildings and surrounding farms |
| **Guild** | A guild leader and branch representatives | Operates in several settlements; owns specific buildings, rarely whole regions |
| **Outlaw group** | A leader and a camp | Holds camps or contested roads; may demand tolls but usually lacks recognized ownership |
| **Player kingdom** (later, optional) | The player | Uses the same ownership and treaty rules as other realms |

Each faction stores a stable ID, type, leader and successors, parent faction if any, settlement and property claims, and relationships. If a leader dies or is removed, a named successor takes over after a delay. A small group may dissolve; a large realm continues. Avoid making one death immediately collapse a large faction.

**Territory** is recorded at two levels:
- **Settlement or site:** one owner faction, or independent. Individual buildings and goods still have their own owners.
- **District:** a group of connected Local Cells associated with a central settlement. A region can contain several districts.

Each district has a control state: **Unclaimed**, **Controlled**, **Contested**, or **Occupied**. Contested means another faction has declared a claim; the existing owner remains until control changes. Occupied means a temporary military presence controls the site while ownership awaits a treaty or consolidation.

Roads may cross several districts. Unclaimed wilderness includes areas where the player may found an optional settlement. Public roads remain passable to ordinary travellers unless a faction has announced a specific toll or closure. Territory ownership does not create hard region locks; regions use soft gates based on danger and terrain ([vision §5](../vision.md#5-decisions--owner-2026-12-28)).

### Example Valewood faction web

All factions below are original proposals.

| Faction | Type and base | Wants | Relationships |
| --- | --- | --- | --- |
| **Asterisk Survey Guild** | Separate partner guild sharing **Asterisk**, the Adventurers' Guild Outpost, with its own standing (decision 28) | Finish the outpost, map Valewood, keep eastern roads open | Neutral toward the two neighboring realms; cooperates with Lantern Keepers |
| **Valewood Hearth Council** | Village coalition around settlements in Valewood | Protect farms and forests; rebuild the ruined western areas | Friendly with the Survey Guild; dislikes Barkcutters |
| **The Red Gulch Barkcutters** | Outlaw group in northern Valewood | Collect tolls and take cargo from traders. A splinter band burned Gareth's village, Fenrahollow, after its residents refused a toll (decision 36) | Rivals of the Hearth Council; secretly trade stolen goods through intermediaries |
| **March of Hollenreach** | Realm neighboring Valewood to the east | Secure a border ford and obtain timber | Rival of the southern realm; trades with the Survey Guild |
| **Southmere Compact** | League of merchant towns south of Valewood | Maintain trade routes and access to the same ford | Rival of Hollenreach; friendly toward the Hearth Council |
| **Lantern Keepers** | Small guild studying Lost Concord ruins | Preserve ruins and recover records | Cooperates with the Survey Guild; opposes stripping ruins for materials |

Only the first three need to appear in Valewood initially. The neighboring realms can first be mentioned by travellers. The Lantern Keepers can appear later through exploration.

Give each faction at most **two allies or friendly groups** and **two rivals** that are visibly important. Other pairs default to neutral. A relationship is stored once for each pair when it is mutual; the player's standing is separate.

## 3. Standing and reputation (Q2) — proposal

Extend the separate Standing record in [13](13-banditry-crime-notoriety.md) with **five proposed bands**:

| Standing | Hidden score | Effect |
| --- | --- | --- |
| **Hostile** | −100 to −50 | Entry refused; armed members may confront the player |
| **Unfriendly** | −49 to −15 | Fewer contracts and restricted services |
| **Neutral** | −14 to 14 | Ordinary trade and access |
| **Friendly** | 15 to 49 | Better access to contracts, guides, and some services |
| **Trusted** | 50 to 100 | Access to restricted sites, faction recruitment later, and mediation |

Standing is separate from **notoriety**. A player can be Friendly overall and still have an unresolved bounty. A faction responds to a crime only when it receives word of it and the crime concerns that faction, under [13](13-banditry-crime-notoriety.md). Apply a crime's standing change only once per faction and crime ID.

**Rules for changing standing:**
1. **Direct:** the faction that receives the help or harm changes most. Proposed small deed: 2–3 points; completed meaningful quest: 5–8; major political decision: 10–15.
2. **Indirect:** only major political decisions affect other factions. A faction's declared ally may receive a change of one quarter of the direct change; a declared rival may receive the opposite quarter. Limit indirect effects to these directly connected factions.
3. **Knowledge:** helpful actions also become known through the recipient or word carried by travellers. Completing a task for a faction representative counts as telling that faction.
4. **Slow gains:** proposed positive standing gain with one faction is capped at **10 points per simulation day**. Repeated trivial favors give nothing.
5. **Recovery:** hostile standing can improve through restitution, mediation, or time without further offences. Do not let major negative choices disappear after one small gift.
6. **Preview:** before a major decision, show the direct effects and any known indirect effects. Unknown relationships are shown as unknown.

Example: returning stolen tools to the Hearth Council is a small local deed and changes only the Council's standing. Publicly supporting Hollenreach's claim to a ford is a major decision: Hollenreach gains 10, Southmere loses 3 after rounding, and no other faction changes automatically.

**Personal relations:** keep personal approval only for named leaders, companions, and important quest characters. A friendly leader may offer a conversation even when their faction is Unfriendly, but cannot alone erase a bounty. Separate standing with a faction from each NPC's own circumstances. Every NPC and character still has its own LitRPG status menu and simulated life, and most can be recruited in varying ways when their circumstances make it viable ([vision §5, owner decision 10](../vision.md#5-decisions--owner-2026-12-28)). Improving faction standing does not by itself make a settled NPC leave home to join the player.

Faction standing grants access and options. It does not grant Path steps by itself, change Path slots, or replace Threshold Trials.

## 4. Diplomacy by stage (Q3) — proposal

| Stage | Available actions |
| --- | --- |
| **Travelling adventurer** | Accept or decline local work; ask for information; negotiate passage; trade; choose a side in a small dispute |
| **Known adventurer** | Take faction contracts; mediate between two factions; buy or receive permission to enter a site; request safe conduct to resolve trouble |
| **Settlement owner** | Request permission to settle; agree to local trade; pay or refuse a demanded levy; ask a faction for protection |
| **Town or multiple settlements** | Sign trade agreements; agree to shared patrols; grant or receive passage rights; send envoys |
| **Kingdom** | Form defensive alliances; accept or offer vassal pacts; exchange territory; declare war; negotiate peace |

A player who never founds a settlement can still become Trusted and mediate between factions.

Every agreement records participants, terms, start time, duration, and consequences for breaking it. Use simple durations such as **7, 14, or 30 simulation days**, with renewal by agreement. Treaties, truces, and faction activity advance only during simulation time: they freeze while the game is paused by pressing pause (switching to top-down view does not pause it), and they do not advance while the player is offline ([vision §5](../vision.md#5-decisions--owner-2026-12-28)).
- **Trade agreement:** reduces tolls or permits merchants to use a route. Goods still move physically.
- **Shared patrol:** each faction assigns actual patrol members.
- **Defensive alliance:** each side may call the other into a defensive war. Refusing damages standing; joining is not completely automatic for the player.
- **Vassal pact:** one settlement or smaller faction accepts protection in exchange for stated obligations. Internal governance and loyalty follow [19 §4](19-colony-campsite-to-kingdom.md#4-second-settlements-and-vassals-q4--proposal).
- **Breaking a treaty:** the other party and its allies learn when the news reaches them. Apply a standing penalty and a **Treaty broken** record that lasts longer than an ordinary dispute.

## 5. War, peace, and changing territory (Q4) — proposal

**Start**
1. A faction has a stated **grievance**: a disputed border, broken treaty, repeated attacks, or refusal to honor an agreement.
2. It sends a demand. The other side has several simulation days to comply, negotiate, or refuse.
3. War begins only after a declaration reaches the other side. The player receives a warning if the player is involved or learns about the war.
4. Limit the number of wars: proposed default, a faction starts no new offensive war while already fighting one, and no war starts during the first Valewood loop.

**Progress**
- Each war has one clear objective, such as control of a ford district.
- Track a simple **war pressure** state for each side: **Holding**, **Strained**, **Ready for peace**. Battles, lost supplies, and captured sites increase pressure.
- Show front lines as changes to district control, not as hundreds of individual tiles.
- The adventuring player may ignore a distant war, take a contract, escort civilians, or mediate.

**Ending**
- Peace options: **Return to previous borders**, **Recognize current control**, **Exchange territory**, or **Pay compensation** with existing goods or currency.
- Either side may accept a **ceasefire** first. After peace, impose a truce, proposed as **14 simulation days**, before either side can start another war over the same issue.
- Breaking a truce is a serious treaty violation.

**Peaceful territorial change**
- Settle unclaimed land after checking existing claims.
- Buy land or a site through an agreement with its owner.
- Restore an abandoned settlement under a charter.
- Accept a voluntary request from a settlement seeking protection.
- Exchange one district for another.
- Win residents' support through sustained aid; the settlement may petition to change allegiance, after its current owner has a chance to respond.

**After a settlement changes hands**
- Change the settlement's political owner once, at the treaty or agreed transfer.
- Residents remain in their homes by default and retain their personal inventories. Some may leave later if dissatisfied.
- Public stores pass to the new authority as recorded transfers. Private property does not automatically change owner.
- Guards of the former owner withdraw or stand down. The new owner must send actual guards.
- Shops, quests, and services remain available where their owners remain. Quests tied to a removed leader redirect to a successor or close fairly.
- Show new banners and signs using simple Roblox primitive shapes. Avoid graphic scenes of occupation.

## 6. Map and UI (Q5) — proposal

- Add an optional **Factions** map layer. Use broad district shading plus distinct border patterns and a small emblem, so color is not the only signal. Show contested districts with stripes.
- The layer shows only discovered or reported districts. It never reveals undiscovered cells. Preview terrain remains terrain only.
- In the world, use readable boundary posts, banners, and short notices when crossing into another district.
- Add a **Factions** page under the System journal. List only factions the player has encountered or heard about. Each row shows the name, standing word, and one status such as **At peace** or **At war**.
- Opening a faction shows: leader, goal in one sentence, allies, rivals, recent reasons your standing changed, available actions, and the source and age of the latest news.
- Limit distant news to what the player has received. Label old information, for example "Last heard 3 days ago." Do not show exact distant armies unless the player has current information.

**Phone:** tap a district to open a compact bottom panel; tap again to open the faction page. Use a list view as an alternative to the map. Keep dialogue decisions to a short list with consequences shown before confirmation.

**Xbox:** D-pad or left stick selects districts or faction rows; **A** opens; **B** goes back; bumpers switch between the map and faction list inside this screen. Keep map labels large enough for television.

## 7. Staged cut list (Q6) — proposal

Faction progression should remain slow at every stage. Later stages add kinds of decisions without making routine actions grant large standing changes.

| Stage | Include |
| --- | --- |
| **First Valewood loop** | Three factions: Asterisk Survey Guild, Valewood Hearth Council, and Red Gulch Barkcutters. Simple standing bands, direct changes only, marked faction property, and one optional dispute with two peaceful or helpful approaches |
| **Next addition** | Limited indirect standing changes, neighboring realms, faction map layer, contracts and mediation |
| **Colony stage** | Settlement permissions, local trade agreements, protection requests, and territorial claims around player settlements |
| **Kingdom stage** | Alliances, vassal pacts, declared wars, peace treaties, and transfer of districts |
| **Deferred** | Internal succession politics, many simultaneous wars, and complex espionage |

No faction access or diplomatic benefit requires Robux.
