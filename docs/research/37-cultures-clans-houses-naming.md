# 37 — Cultures, clans, houses, and naming

**Target file:** `docs/research/37-cultures-clans-houses-naming.md`
**Scope:** System Lands (RBX) only.
**Status:** **This entire report is a proposal pending owner sign-off.** Every new name, rule, and number below is a tunable proposal. Owner decisions in [vision §5](../vision.md#5-decisions--owner-2026-12-28) take precedence, especially decisions 22 and 27: births, aging, families, clans, and houses exist from the start.

**Boundary.** Geography remains in the atlas (31), history in the lore bible (32), and faction politics in [22](22-factions-diplomacy-territory.md). NPC life events and recruitment remain in [27](27-npc-lives-status-recruitment.md); lineage storage belongs to the [save report](41-data-schemas-save-format.md) (41). Docs 31–36 are research proposals: [atlas](31-frontier-continent-region-atlas.md), [lore bible](32-lore-bible-history-timeline.md), [magic](33-runes-rituals-magic-system.md), [combat](34-stats-combat-formulas-balance.md), [items](35-items-crafting-recipe-catalog.md), and [economy](36-economy-and-trade.md).

## 1. Reference comparison — verified facts

Sources read on 2026-12-28.

| Reference | Verified fact | Opinion: use in System Lands |
| --- | --- | --- |
| *Crusader Kings III* | Dynasties contain houses with their own names and heads. Marriage can create alliances. Succession laws determine who receives titles, money, and artifacts ([Dynasty](https://ck3.paradoxwikis.com/Dynasty), [Alliance](https://ck3.paradoxwikis.com/Alliance), [Succession](https://ck3.paradoxwikis.com/Succession)) | Separate personal property, leadership, and political alliances; support common households as well as nobles |
| *Dwarf Fortress* | Civilizations have their own symbols, arts, languages, ethics, and governments. Characters receive names at birth, and historical records preserve families ([Civilization](https://dwarffortresswiki.org/index.php/Civilization), [Name](https://dwarffortresswiki.org/index.php/Name), [Historical figure](https://dwarffortresswiki.org/index.php/Historical_figure)) | Give each culture a recognizable sound and a few customs, using small readable name tables |
| *Kenshi* | The Shek have a distinct culture centered on pride, honor, and strength, although individual members vary ([Shek](https://kenshi.wiki/shek)) | Describe cultures through customs and let individuals disagree with them |
| *Mount & Blade II: Bannerlord* | Kingdoms are composed of several clans. A guide to the game describes clan tiers gained through renown, which affect eligibility to serve a kingdom ([Wikipedia](https://en.wikipedia.org/wiki/Mount_%26_Blade_II:_Bannerlord), [clan tier guide](https://blink5.org/mountandblade-bannor-lords-2/clan-tier-progression)) | Let several houses support one faction without making each house a separate faction |

## 2. Cultures by region (Q1) — proposal

Use the groups named in the atlas (31). Every region also contains migrants, mixed families, and people who changed customs. These descriptions are common practices, not rules for every individual. Culture grants no stat bonus, Path, or inherited Magical Aptitude. Beliefs about the Great System build on doc 32 and remain beliefs. Dress is built from simple Roblox shapes and optional clothing; visual customization stays free.

| Region and culture | Customs and dress | Crafts | Attitudes toward the Lost Concord and the Great System |
| --- | --- | --- | --- |
| **Valewood — Eldenrow**, alongside farming, woodworking, and Asterisk households | Households mark a shared gathering season by hanging woven loops at the trailhead. Common dress: short green or brown wraps and patched traveling cloaks | Basketry, woodworking, herbal preparations | Many maintain old ruins as warnings or useful shelters. Some elders describe the Great System as a shared inheritance; Survey Guild newcomers often want to measure it |
| **Southmere — Tamsen**, and southern merchant towns | Tide meetings settle use of landing places. People wear wide reed hats and striped sashes | Salt making, weaving, boat repair, keeping trade records | Merchants buy copies of Concord records and argue over ownership. Many take a practical view of the Great System as a record of skills |
| **Hollenreach — Orrin**, and the March's farming and noble households | Public promises are read at boundary stones. Common dress: wool coats fastened with carved pins | Smithing, stone walls, wool working | Noble houses claim rights over some ruins, while Orrin communities preserve stories independently. Courts often treat Great System readings as evidence of ability only |
| **Weylmere — Neysha** | Villages share the repair of causeways; guests help carry a plank or pay for passage. Common dress: wrapped leggings and tall reed capes | Reed building, pottery, medicine | Causeway builders avoid damaged Concord waterworks or reuse safe channels. Many believe different people understand only parts of the Great System |
| **Veskarrow — Veskhearth**, collective name proposed for Rusk, Halvet, and neighboring clans | Clans meet in winter halls to renew passage agreements. Common dress: layered wool and thick shoulder mantles | Herding, stonecutting, metalwork | Mountain markers are respected as old structures and used as landmarks. Residents differ on whether Great System titles have any meaning beyond personal skill |
| **Orvane — Orvani** | Travelers are offered shade at shared springs; each clan keeps certain springs clean in turn. Common dress: loose light cloth and ochre-colored head coverings | Herding, leatherworking, mineral dyes | Exposed Trial lines are mapped as hazards. Caravan families often take a practical view of the Great System |
| **Sennavar — Sennavari** | Surveyor families compare measurements at seasonal gatherings and move warning cairns when danger changes. Common dress: pale coats with knotted measuring cords | Surveying, dry-stone building, record keeping | Communities live closest to major Trial remains and are cautious about disturbing them. Scholars and residents hold several competing beliefs about the Great System |
| **Kestrow — Kestrowi** | Neighboring households exchange stored food before winter; marriage celebrations bring together both households. Common dress: fur-lined coats and resined boots | Fishing, hunting, sealing boats with resin | The coastal observatory is studied by invitation. Many Kestrowi regard the Great System as something to learn beside older practical skills |
| **Merrowen — Merrowen Tide culture** | A new boat receives carved shells from the people who helped build it. Common dress: light woven tunics and dyed belts | Boatbuilding, shell carving, dyeing, fishing | Tide communities preserve records near the Landing Rings. Some see the Great System as a witness that cannot judge conduct |

No culture is inherently hostile. The Red Gulch Barkcutters remain an outlaw group whose members come from different backgrounds. Festivals use food, music, and nonalcoholic drinks.

## 3. Households, clans, and houses (Q2) — proposal

| Group | Proposed structure | Head | Standing |
| --- | --- | --- | --- |
| **Household** | People living together, usually **2–6**; may include relatives, partners, adopted members, or lodgers | One adult household representative, who may rotate | Household's local reputation, derived from known actions of its members |
| **Clan** | Several households linked by descent, adoption, marriage, or a shared agreement | Elected or chosen clan head, with a council of household representatives | Separate standing of the player with that clan |
| **Common house** | A named household or extended family with recognized members and property | Named adult head | Same standing rules as clans |
| **Noble or merchant house** | A house whose leadership is recognized by a realm or merchant league | Head and designated heir | Same rules; recognition adds political duties |

- A person belongs to **one household at a time** and may keep ties to several families. A person can be a member of one house and one clan; migration does not erase either without a recorded choice.
- Clan and house heads do not own every member's belongings. Each item and building keeps one recorded owner under [27 §3](27-npc-lives-status-recruitment.md#3-seeded-lazy-generation-q2--proposal).
- Store player standing with a clan or house separately from faction standing. Use the same five bands as [22 §3](22-factions-diplomacy-territory.md#3-standing-and-reputation-q2--proposal), but show a house's standing as **Unknown** until the player meets its members. A known deed changes house standing directly; apply only **half**, rounded toward zero, to its faction if the faction hears of it, and never apply the same deed twice.
- Houses may support, oppose, or stay neutral toward a faction. Changing a house head does not automatically change faction ownership of land.

| Proposed group | Proposed head | Ties |
| --- | --- | --- |
| **Eldenrow — Reedbank Circle**, one Valewood clan | **Iven Alder**, gathering speaker | Cooperates with the Valewood Hearth Council; keeps its own gathering grounds |
| **House Corvellan** | **Maera Corvellan** | Seeks a Southmere Compact seat |
| **House Pellam** | **Oren Pellam** | Competes with House Corvellan in the Compact |
| **House Varden** | **Selka Varden** | March of Hollenreach; wants timber agreements |
| **House Trevane** | **Davin Trevane** | March of Hollenreach; wants stronger control of the ford |
| **House Sullow** | **Pavi Sullow** | Independent marsh guides; trades with Southmere |
| **Rusk Clan** and **Halvet Clan** | **Bruna Rusk**; **Tali Halvet** | Share mountain passes; some trade with Valewood |
| **Sareth Clan** and **Iluun Clan** | **Asha Sareth**; **Keru Iluun** | Share responsibility for Orvane springs |
| **Avenril Clan** | **Neri Avenril** | Maintains Sennavar warning cairns; cooperates cautiously with Lantern Keepers |
| **Tovren Clan** and **Maelis Clan** | **Ura Tovren**; **Esk Maelis** | Exchange goods and arrange marriages in Kestrow |
| **House Elvarin** | **Lio Elvarin** | Merrowen trade with Southmere merchants |

The word **Circle** here names one Eldenrow clan; it does not create a new organization level. Family ties are public only when the person or community would reasonably disclose them, following decision 19.

## 4. Inheritance and succession (Q3) — proposal

Keep **personal property**, **house property**, and **leadership** separate.

1. **Personal property:** when a person dies, first settle recorded debts from that person's own property, without taking another member's belongings or creating debt beyond the estate. Then follow a valid written will. Without a will, pass property in this order: surviving spouse or partner; children in equal shares, including adopted children; parents; siblings; other household members named as dependents.
2. Divide indivisible items by giving each item to one heir in a stable order, balancing estimated value from doc 36 where possible. A sentimental item named in a will goes to the named person.
3. **House property:** a common house follows its recorded house agreement. By default, its shared meeting house and heirloom tools pass to the next head **as custodian**, not as personal possessions.
4. **Physical transfer:** ownership changes once, but movable goods still need to be carried or collected from recorded storage under [02 §1.1](02-portability-architecture.md#11-inherited-system-lands-invariants). Stolen property is never legitimized by inheritance.
5. **Child heirs:** a child inherits property, but an adult guardian holds it in trust until adulthood. The guardian cannot sell it except to pay recorded essential care costs, which are shown in the household record.
6. **Leadership:** an existing head may name an adult successor. Otherwise apply the group's custom:

| Custom | Proposed groups | Selection |
| --- | --- | --- |
| **Council choice** | Eldenrow, Tamsen, Neysha, Veskhearth | Household representatives choose among up to **3** willing adult candidates |
| **Designated line** | Hollenreach noble houses | Eldest adult child willing to serve; adopted children count equally; then siblings or a designated branch |
| **Member nomination** | Southmere and Merrowen merchant houses | Members nominate an adult from the house; confirm with a simple majority |
| **Seasonal renewal** | Orvani, Sennavari, Kestrowi | The council confirms or replaces the head at a cultural gathering; a vacancy is filled by an acting head until then |

- The **same default rules** apply when a custom produces no candidate: acting adult steward, then council choice.
- If a head is jailed, injured, or absent, an acting steward handles daily duties. Absence alone does not remove the head.
- **If no eligible member remains:** a council may invite an adult adopted into the group or a willing related household to continue it with consent. Otherwise mark the house **ended**, keep its historical record, transfer remaining common property to a local community or a recorded caretaker, and leave residents' personal property untouched.
- A dispute can create a social quest. It does not automatically start a war. Great System readings never prove a claim to leadership or land.
- Social office names are separate from the displayed titles in [16](16-great-system-ui-titles-quests.md). Inheriting an office grants no Path, stat, or combat bonus.
- Default party defeat remains recoverable and transfers nothing.

## 5. Marriage and family (Q4) — proposal

- **Courtship and marriage:** only adults aged **18 or older** can court, marry, or form a partnership. Both people must consent. Marriage requires reaching Trusted familiarity through ordinary conversations and shared activities, followed by a proposal either person can accept, postpone, or decline. Show courtship through conversation and brief celebrations; keep all romance non-explicit.
- A person has at most **one current marriage** under the default rules. Partners may stay in separate households, move together, or form a new household. Marriage does not merge inventories or force either partner to join the other's clan.
- Marriage between houses improves relations between those houses only if both publicly welcome it. It does **not** automatically create a military alliance.
- Either adult may separate by agreement or through a local mediation. Children keep relationships with both parents. Former partners retain their own property.
- **Births:** consenting adult households can choose to have a child through a non-graphic family event. Propose checking each eligible household **once every 14 simulation days**, with a **10%** chance if the household wants another child and has enough food and space. A new child receives a new stable ID and compact lineage links.
- **Aging:** owner decision 35 approves a family clock separate from historical dating. Every **7 simulation days**, each NPC gains **1 life-year**, using coarse weekly ticks. A child becomes an adult at **18 life-years**, after **126 simulation days**, about **42 hours** at 1× or **8.4 hours** at 5×. This makes generational change visible without changing the calendar in decision 25. Under owner decision 41, the player character ages at half the NPC rate, **1 life-year every 14 simulation days**, about 170 hours of play from young adult to old age. On death from old age, play continues as an heir from the player's family line (decision 27). A world setting can turn player aging off.
- Children live at home, learn ordinary skills through safe activities, and are never recruited into adventuring, crime, or combat. Adulthood unlocks normal recruitment checks; it does not make recruitment automatic.
- Aging and births occur from the start for distant NPCs too, at reduced frequency under [12](12-npc-party-ai-offscreen-simulation.md). Generate an unseen child's record only once. Nothing advances offline.
- Families may teach Runes, crafts, and customs. They do not guarantee a Magical Aptitude, consistent with doc 33.
- **Adoption:** two adults, or one adult, may adopt a child with approval from the child's existing guardian or local caregiver and, where the child can express it, the child's agreement. An adopted child has the same inheritance rights as any other child. Keep the child's earlier family history.
- **Death:** ordinary NPC deaths remain rare and non-graphic, as in doc 27. The Lost Wanderer does not die by default from combat defeat (decision 4). Player aging and death from old age follow decision 41.

## 6. Joining or founding a house (Q5) — proposal

| Action | Proposed requirements | Changes |
| --- | --- | --- |
| **Join a clan or house** | Friendly standing with that group; complete one request or receive an invitation; both sides agree | Gain guest access to specified meeting places, invitations to gatherings, and optional requests. Keep personal property |
| **Marry into a house** | Adult marriage; choose whether to join either house, keep both affiliations, or remain separate | Adds family ties; no automatic leadership |
| **Found a common house or clan** | At least **2 willing adults**, including the founder; record a name and choose a custom. No settlement required | Creates a new group. The founder is its first head unless members agree otherwise |
| **Gain noble recognition** | Later: an existing house requests recognition from a realm or league after sustained service; Friendly or better faction standing | Adds political duties and invitations; may create obligations to that faction |
| **Leave** | Tell the head or send a message; settle personal debts | Keep personal belongings and personal family relationships; lose access to the group's private property |

Joining does not change the player's Paths or Leadership party cap. House members do not automatically become adventuring companions; each still follows doc 27. A house the player founds can later live in an optional settlement, but founding a house never requires founding a settlement.

## 7. Name-generation tables (Q6) — proposal

All entries are proposed original names. Given names have no required gender. Preserve authored names such as **Gareth Ashwood** unchanged.

| Culture | Given names | Family or house roots | Settlement endings |
| --- | --- | --- | --- |
| Eldenrow | Iven, Lessa, Toren, Miri, Halen, Yara | Alderwen, Fenra, Mossel, Kestil, Bremble | -hollow, -rest, -lea |
| Tamsen | Onessa, Pell, Sava, Rian, Toma, Esi | Corvellan, Pellam, Durn, Assel, Vey | -mouth, -quay, -reen |
| Orrin and Hollenreach | Selka, Davin, Bren, Alis, Corren, Wenna | Varden, Trevane, Hollis, Merret, Osk | -ford, -barrow, -stead |
| Neysha | Pavi, Nima, Sulo, Esha, Renna, Obi | Sullow, Imari, Venu, Tessel, Onra | -causeway, -isle, -mere |
| Veskhearth | Bruna, Tali, Hesk, Dorra, Kemi, Arvo | Rusk, Halvet, Storre, Velk, Odda | -crag, -holm, -skar |
| Orvani | Asha, Keru, Zemi, Idral, Suna, Ravi | Sareth, Iluun, Ammaru, Tesh, Qori | -spring, -dun, -sara |
| Sennavari | Neri, Aven, Liss, Orel, Tavi, Senn | Avenril, Coru, Ilven, Maresk, Thal | -cairn, -rise, -vel |
| Kestrowi | Ura, Esk, Jori, Maela, Venn, Kiri | Tovren, Maelis, Rennuk, Ostra, Hali | -reach, -wick, -thaw |
| Merrowen | Lio, Maren, Eni, Seral, Akua, Tessa | Elvarin, Noru, Pellune, Sarai, Veyra | -strand, -wind, -cove |

**Combining names**
- Person: **given name + family name**, for example **Lessa Fenra**. Children usually take the family name chosen by their parents at birth; adults may keep their name, take a partner's name, or use a joined name after marriage.
- Clan: **root + Clan**, or a descriptive pattern such as **Eldenrow + Reedbank Circle**. Existing atlas names remain unchanged.
- House: **House + root**, for example **House Sullow**.
- Settlement: **place root + ending from the same row**, for example **Fenra-lea**, written **Fenralea**. Remove a repeated letter at the join where pronunciation would be awkward, and preserve existing places such as **Asterisk**. For endings beginning with a consonant, keep the full descriptive form if shortening is unclear, such as **Imari Causeway**.
- Use a separate saved seeded stream for names, consistent with doc 27. Check generated full names for duplicates within the same region and try up to **5** alternatives. If all collide, use an unused descriptive distinction such as occupation or home settlement. Never change an existing person's name to resolve a collision.
- Exclude authored names, existing faction names, and names on a content review list from random generation. Keep names readable on phone and television.
- Player characters may enter their own name or choose one from the tables.

## 8. First-loop cut list — proposal

| First loop | Deferred |
| --- | --- |
| Valewood households, one Eldenrow clan, and Ashwood family history as needed for Home Again | Full implementation of other regional cultures |
| Family and house information in status menus, revealed gradually | Noble recognition and political house disputes |
| Basic births, aging, marriage, and inheritance records from the start | Large succession disputes and many-generation ceremonies |
| Player can marry, join a Valewood household, or found a small house after reaching Asterisk | Player noble houses and ties to kingdoms |
| Valewood name table; other regions can reuse the same generator later | Additional translated naming variants |

## 9. Open questions for the owner

1. ~~Is the proposed aging rate of one life-year per 7 simulation days suitable, and should the player character age?~~ Resolved by decisions 35 and 41: NPCs age one life-year every 7 simulation days, and the player character ages at half that rate unless a world setting turns player aging off.
2. Should the Lost Wanderer be able to discover a Concord-era family history, or remain without a defined family?
3. Should Valewood offer marriage and house founding during the first loop, or only show existing NPC families until later?
4. Are the proposed succession customs and heads suitable for the atlas groups?
5. ~~Do any present-day native communities descend from Concord survivors?~~ Resolved by decision 29: some partly do, and others never had Concord ties; no culture is defined only by that descent.
