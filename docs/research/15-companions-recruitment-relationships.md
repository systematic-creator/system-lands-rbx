# 15 — Companions: recruitment, personalities, relationships, and lasting injuries

**Target file:** `docs/research/15-companions-recruitment-relationships.md`
**Scope:** System Lands (RBX) only.
**Status:** Research and proposals. Not canon; requires lead review and owner approval.

This report builds on [09 — Small-party adventuring core loop](09-party-adventuring-core-loop.md), which covers basic recruitment and proposes recoverable defeat for the first loop. It adds recruitment decisions, personalities, relationships, and longer-term loss. Physical wound rules, combat tactics, and quest presentation are left to their own topics.

**Verified facts** carry source links and were read on 2026-12-28. Community wikis may lag behind current game versions. Everything proposed for System Lands is a **proposal**, including all numeric values. Reference games are inspiration only.

## 1. Reference comparison — verified facts

| Game | Recruitment | Personality and traits | Relationships and reactions | Injury, loss, and leaving |
| --- | --- | --- | --- | --- |
| *Wartales* | Hire generated mercenaries in inns after inspecting class and traits; unique companions join through rescues, dialogue, gifts, or quests. | Some traits exist at recruitment; others come from confessions, personal goals, or activities. Hidden personalities influence later confessions. | Companions develop relationships through proximity and shared camp activities. Camp events bring confessions and personal goals. | Ending a battle below 50% Health can cause an injury needing treatment. Retreating can cause injuries and reduce happiness. Low happiness, including from missing food or wages, may cause companions to leave. |
| *Kenshi* | Generic recruits are mostly hired; some are free or may join after being freed. Unique recruits appear once per game and have their own dialogue. | Generic recruits have semi-random backstories that vary somewhat by area or faction. | One free unique recruit has a defined personality, an ambition, and extra dialogue with another companion. | Lost limbs remain lost unless replaced with robotic limbs. Limb loss depends on a setting that can disable it. |
| *Battle Brothers* | Hire mercenaries in settlements; most require wages. | Backgrounds set starting attributes and equipment, influence possible traits, and open specific events. New recruits have 0–2 random traits. A paid tryout reveals all traits before hiring. | Mood affects starting morale. It falls after losing a brother or dismissing one without compensation, and otherwise drifts back toward Content. | A character struck down may survive with a permanent injury. The listed chance is 33%, or 90% with the Survivor trait, with exceptions. |
| *RimWorld* | RimWorld recruitment is outside the selected comparison; the focus here is traits and social behavior. | Most humans have 1–3 traits. Backstories can supply traits; conflicting combinations are excluded. | Nearby pawns have random social interactions influenced by compatibility. Very low opinion can lead to insults and fights. | Social fights can cause damage and permanent injury. |

Sources: [Wartales Recruitment](https://wartales.fandom.com/wiki/Recruitment), [Wartales Traits](https://wartales.fandom.com/wiki/Traits), [Wartales Camp](https://wartales.fandom.com/wiki/Camp), [Wartales Injuries](https://wartales.fandom.com/wiki/Injuries), [Wartales Combat Mechanics](https://wartales.fandom.com/wiki/Combat_Mechanics), [Kenshi Generic Recruits](https://kenshi.wiki/generic-recruits), [Kenshi Unique Recruits](https://kenshi.wiki/unique-recruits), [Kenshi Beep](https://kenshi.wiki/beep), [Kenshi Robot Limbs](https://kenshi.wiki/robot-limbs), [Battle Brothers Backgrounds](https://battlebrothers.fandom.com/wiki/Backgrounds), [Battle Brothers Traits](https://battlebrothers.fandom.com/wiki/Traits), [Battle Brothers Game Guide](https://battlebrothers.fandom.com/wiki/Game_Guide), [Battle Brothers Mood](https://battlebrothers.fandom.com/wiki/Mood), [Battle Brothers Permanent Injuries](https://battlebrothers.fandom.com/wiki/Permanent_Injuries), [RimWorld Traits](https://rimworldwiki.com/wiki/Traits), [RimWorld Social](https://rimworldwiki.com/wiki/Social).

In Wartales, losing all Health can put a companion into a Dying state, where any further damage kills that unit. [Attributes](https://wartales.fandom.com/wiki/Attributes), [Dying](https://wartales.fandom.com/wiki/Dying)

**Opinion:** combine Wartales' ordinary hires and unique companions with Battle Brothers' partial information before hiring. Use only a small part of RimWorld's social behavior; constant interactions between every pair would overwhelm a phone player.

## 2. Recruitment and departure flow (Q1) — proposal

1. **Meet:** the player meets a candidate in the world, at a settlement, or during a rescue.
2. **Preview:** show name, background, one sentence about what the person wants, visible personality and trait, working proficiencies, and the cost or condition.
3. **Meet the requirement:** pay, deliver items, complete help, or pass a persuasion check.
4. **Check space:** if the travelling party is at its Leadership cap, offer to swap the candidate with a travelling companion, leave the new recruit waiting, or decline. Never recruit automatically.
5. **Join:** the person keeps their own inventory, equipment, and Paths. State any upkeep clearly, including food.
6. **Leave temporarily or permanently:** the options below apply.

| Route | Proposed requirement or cost | Use |
| --- | --- | --- |
| Hiring | One-time payment of existing currency or goods, plus food and, for some hires, a recurring wage agreed beforehand | Fast, predictable; good for generated recruits |
| Rescue | Free the person or bring them to safety; they then choose whether to join | Starts with gratitude; no fee |
| Persuasion | A short conversation using information the player learned; CHA may help, but a failed attempt allows another approach after the next rest | Lets a poor solo player still find companions |
| Personal quest | Complete that character's quest and invite them | Unique authored companions |
| Faction membership (deferred) | Sufficient standing with a faction; the recruit may object to crimes against that faction | Later regions |

**Gareth Ashwood:** he is a temporary teammate during the tutorial. Paying, persuading, or rescuing him again cannot make him permanent. He permanently joins only after his personal quest, part of his **Home Again** arc, is fulfilled. If the player wants to continue alone after the tutorial, that remains possible.

**Leaving:**
- **Dismiss:** available outside combat. Show what the companion carries and let the player exchange items through physical handovers. The departing companion keeps their own belongings. They walk to a known settlement and stay there.
- **Leave at a settlement or camp:** frees a travelling slot without ending loyalty. The companion keeps eating from food they carry or from storage the player assigns. They can rejoin when the player returns, without losing progress.
- **Companion chooses to leave:** only after at least two clear warnings across separate rests. They explain the complaint and one way to resolve it.
- **Win back:** find the former companion and either apologize and perform a small favor or, for a paid hire dismissed without cause, offer a new agreement. Keep their progress. A second voluntary departure after rejoining makes the return harder; after a third, they refuse. Authored companions never become permanently unavailable solely because of one dismissal.

Solo play remains fully viable: no main objective requires a companion, and hidden stories that a companion would reveal have an alternative way to be learned.

## 3. Personality and traits (Q2) — proposal

Give each companion **one personality**, **two traits at most initially**, and room for **one acquired trait** later. Show the personality and first trait before recruitment. The second trait appears as an unknown detail and is revealed when its triggering situation occurs, or after three rests, whichever comes first. Do not hide a trait that would make recruitment unsafe or costly without mention; warn that some details are unknown.

Traits mainly change dialogue, reactions, and preferences. They do not change Path rules, grant random Path progress, or override player orders except in the serious cases stated below. All trait names below are new proposals.

| Trait | Revealed when | Behavior |
| --- | --- | --- |
| Steady | Visible at recruitment | Approves when the player retreats safely from a bad fight |
| Curious | Visible at recruitment | Asks to investigate ruins and unusual tracks |
| Frugal | Visible at recruitment | Complains when food is wasted; approves of sharing supplies |
| Protective | After an ally is revived or protected | Objects when the player attacks defenceless civilians |
| Grudge-holder | After the party is betrayed or robbed | Remembers an insult longer; dislikes forgiving a repeat offender |
| Hearth-minded | At the second camp rest | Approves of helping residents and rebuilding |
| Restless | After two rests in the same settlement | Asks to travel again |
| Secretive | After a hidden discovery or a personal conversation | Gives shorter answers until loyalty is Warm |

Suggested personalities: **Warm**, **Dry**, **Blunt**, **Cautious**, **Proud**, and **Cheerful**. Personality controls tone; traits control what the character cares about. Allow contrasting traits in one character, such as Restless and Hearth-minded, and let the character comment on that tension. Exclude such pairs only if playtests show they confuse players.

## 4. Relationships (Q3) — proposal

Track two things:
- **Loyalty to the player:** a hidden score from 0 to 100 shown only as **Distrustful** (0–24), **Wary** (25–44), **Steady** (45–69), **Warm** (70–89), or **Devoted** (90–100). Most new recruits start at 50; rescued recruits start at 60.
- **Bond between two companions:** one of **Rivals**, **Neutral**, **Friends**. This is mutual and needs no separate directional scores.

Change loyalty only on meaningful events: following or ignoring a companion's request, fulfilling a promise, helping someone the companion cares about, reviving a companion, failing to provide food, unpaid wages, or a crime. Use small changes of about 3–5 points and larger changes of about 10–15 for major choices. Limit repeated minor praise or gifts to one loyalty change per day.

**Shared memories:** keep up to **3** short memories per companion, for example "You pulled Tavi out of the flooded mill." When full, replace the oldest minor memory; keep memories tied to personal quests. Camp dialogue reuses these memories.

**Companion bonds:** two companions who share a victory, a rescue, or a completed journey can gain a shared moment. Two shared moments make them Friends. Repeated arguments create Rivalry only after a camp event gives the player a choice. A Rivalry produces teasing and occasional disagreement, not automatic attacks.

**Crimes:** companions react only if they saw the act or later heard about it, consistent with the rule that notoriety depends on word spreading. There is no global morality score. A Protective companion objects to robbing civilians; another companion may accept robbing a faction that harmed their home. A companion never starts a crime on automatic behavior.

**Budget for the player:** at most one camp conversation or complaint per rest. Additional reactions wait in a queue or become a one-line comment.

## 5. Loss and injury options (Q4) — proposal

| Option | What happens | Advantages | Drawbacks |
| --- | --- | --- | --- |
| **Recoverable defeat** | Downed companion is revived during combat or recovers wounded afterward, as proposed in 09 | Safe for new and solo players; preserves stories | Less tension |
| **Rescue window** | Downed companion dies or is taken if not rescued within a set time during combat | Creates urgent decisions | A solo player cannot rescue anyone; can feel unfair |
| **Full permadeath** | Downed companion may die at once | High stakes and memorable losses | Loses authored content; encourages reloading |
| **Player-chosen world setting** | Player selects one of the above when creating the world | Supports different players | More rules to test and explain |

**Recommendation:** use recoverable defeat as the default. Offer a **world setting** later with three choices: **Story** (recoverable defeat, default), **Hardship** (rescue window), and **Final** (permadeath). Keep the first Valewood loop on Story.

For later Hardship or Final modes:
- Show the setting when creating the world, with plain wording, and require confirmation for Final.
- Allow changing a harsher setting to a gentler one at camp; changing to a harsher one requires another confirmation. Switching to Final never takes effect during combat.
- Before a fight, mark dangerous encounters. When a companion is downed, show a persistent portrait warning and the remaining rescue time. The timer stops during tactical pause.
- Show what happens to the whole party after a total defeat on the setting screen before the player chooses.

**Lasting injuries:** they always exist, including in the first loop (decision 12 in [vision §5](../vision.md#5-decisions--owner-2026-12-28)), alongside temporary wounds ([18 §5](18-light-survival-camping-wounds.md)). A severe defeat may leave a non-graphic lasting condition, such as a stiff shoulder. Medicine can fully heal it, repeated healer visits also reduce it, and a crafted brace lessens its penalty (owner decision 31). The companion stays useful, for example by taking a support or settlement role. No dismemberment or gore.

After any permanent loss or departure, remaining companions who knew that person may mention them once at the next rest. Unique companions' essential information must already be obtainable elsewhere.

## 6. Paths (Q5) — proposal

Companions use the signed-off [v1 Path System](01-unified-path-system.md) individually and unchanged.
- Each companion has their own 4 shared slots, growing to 6, plus 1 Class slot. The dedicated Profession Path slot unlocks for that character on reaching Tier 3 of, or completing, a Profession Path in a shared slot.
- Basic, Advanced, and rare Elite Class Paths have 5 Tiers; standard Elite Paths have 3. There is no generic character level.
- **Joining later:** a recruit arrives with their own proficiencies and previously earned Tiers, built from their background. Keep early Valewood recruits near the player's strength so one hire does not replace the player. Do not grant the Lost Wanderer's progress to the recruit or award bonus progress for joining.
- Only the character who successfully performs an action earns its practice and Path steps, under existing thresholds and repetition limits.
- **Inactive companions:** those left at a settlement earn practice only from successful work they actually perform. Their equipped Paths remain equipped; being away does **not** make a Path Dormant, because unequipping loses unfinished current-Tier steps. If the player does unequip a Path, the normal Dormant rules and swap cooldown apply.
- Companion reward choices go to that companion's pending rewards and do not interrupt combat. By default, the player chooses; an optional later setting could let companions pick a recommended option.
- **Unique authored companions** have fixed backgrounds, personalities, traits, and a personal quest. Their authored history may include existing Paths, but gives no extra slots or stronger progression.
- **Generated recruits** use saved seeded RNG to combine a background, personality, and compatible traits. Generate once when first created and save the result, so reloading or dismissing does not reroll them.

## 7. Phone and Xbox presentation and first Valewood set (Q6) — proposal

- Add a **Companions** view beside the existing party sheet. Each companion is one row: portrait built from the character model, name, personality, relationship word, and one status icon for injury or complaint.
- Opening a companion shows background, up to three traits, the current complaint with its cause, and up to three memories. A separate button opens that character's Paths screen.
- During travel, show a short speech bubble of one or two lines, at most about 90 characters, for example: "I'd rather we didn't touch their stores." These are original examples.
- Keep any reply to at most three choices. Conversations that need a decision open at camp or outside combat.
- **Phone:** tap a portrait or row; tap a trait to read it; dismiss bubbles automatically.
- **Xbox:** D-pad moves between companions, A opens, B returns, and bumpers switch companions, consistent with [01 §10](01-unified-path-system.md#10-phone-and-xbox-ui-rules).
- Use Roblox primitives and existing UI shapes; no purchased assets or Robux.

**First Valewood set:**
1. **Gareth Ashwood**, temporary during the tutorial. Show his concern for his home through a few lines, without changing his recruitment rule.
2. **Tavi Orrel**, an authored collector of Lost Concord fragments who asks for help recovering a notebook. Curious and Hearth-minded.
3. **Marn Vey**, an authored former caravan guard who can be hired or persuaded after the player helps clear a road. Steady, with hidden Protective.
4. Optionally, one generated hire at **Asterisk**, to test generated recruits.

| First loop | Deferred |
| --- | --- |
| Rescue, persuasion, hiring, and personal-quest recruitment in small form | Faction recruitment |
| Dismiss, leave at camp, and rejoin | Win-back after repeated departures, capture, and ransom |
| One personality, two traits, loyalty shown as words | Acquired traits and large trait pools |
| A few camp conversations and shared memories | Rivalries, Hardship and Final settings |
| Story defeat rules with lasting injuries | Complex social simulation |

## Sources

- [Wartales Wiki: Recruitment](https://wartales.fandom.com/wiki/Recruitment)
- [Wartales Wiki: Traits](https://wartales.fandom.com/wiki/Traits)
- [Wartales Wiki: Camp](https://wartales.fandom.com/wiki/Camp)
- [Wartales Wiki: Injuries](https://wartales.fandom.com/wiki/Injuries)
- [Wartales Wiki: Combat Mechanics](https://wartales.fandom.com/wiki/Combat_Mechanics)
- [Wartales Wiki: Attributes](https://wartales.fandom.com/wiki/Attributes)
- [Wartales Wiki: Dying](https://wartales.fandom.com/wiki/Dying)
- [Kenshi Wiki: Generic Recruits](https://kenshi.wiki/generic-recruits)
- [Kenshi Wiki: Unique Recruits](https://kenshi.wiki/unique-recruits)
- [Kenshi Wiki: Beep](https://kenshi.wiki/beep)
- [Kenshi Wiki: Robot Limbs](https://kenshi.wiki/robot-limbs)
- [Battle Brothers Wiki: Character Backgrounds](https://battlebrothers.fandom.com/wiki/Backgrounds)
- [Battle Brothers Wiki: Traits](https://battlebrothers.fandom.com/wiki/Traits)
- [Battle Brothers Wiki: Game Guide](https://battlebrothers.fandom.com/wiki/Game_Guide)
- [Battle Brothers Wiki: Mood](https://battlebrothers.fandom.com/wiki/Mood)
- [Battle Brothers Wiki: Permanent Injuries](https://battlebrothers.fandom.com/wiki/Permanent_Injuries)
- [RimWorld Wiki: Traits](https://rimworldwiki.com/wiki/Traits)
- [RimWorld Wiki: Social](https://rimworldwiki.com/wiki/Social)
