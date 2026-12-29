# 50 — Elemental taxonomy

**Target file:** `docs/research/50-elemental-taxonomy.md`
**Scope:** System Lands (RBX) only.
**Status:** **Owner-approved in part (2026-12-28).** Decisions 49–55 in [vision §5](../vision.md#5-decisions--owner-2026-12-28) approve the 19-element chart and its safety limits, the four first-loop elements, the Magical Aptitude rules, the element tags and four first-loop interactions. Implementation details used by the [first-loop spec](../design/first-loop-spec.md) were adopted with its sign-off on 2026-12-29. The optional family tendency in §4 and other unmarked proposals still await later content. Where this document differs from those decisions, the decisions win.

**Versions read.** Main of system-lands-rbx at `efc353d`, including audit 44 and resolution log 44a. The open PR #14 branch `design/first-loop-spec` at `b35fb4c` supplied the vision with decisions 1–47, outline, [first-loop spec](https://github.com/systematic-creator/system-lands-rbx/blob/b35fb4ca92c24d86470802dea160c8f027613e50/docs/design/first-loop-spec.md), and draft [45](https://github.com/systematic-creator/system-lands-rbx/blob/b35fb4ca92c24d86470802dea160c8f027613e50/docs/research/45-universal-tag-registry.md). The companion reports 46–48 were read as context. Sections marked **verified** summarize external sources; all other design statements were proposals when this report was written and are approved only where marked below.

**Approved chart (decisions 49–51).** Use **19** plain-named elements in one Element family: **5 base**, **8 advanced**, and **6 rare**. A character's single innate Magical Aptitude is one specific element. The first loop keeps four starting elements: Fire, Water, Earth, and Air.

## 1. Research survey — verified facts

The last sentence or paragraph of each entry marked *Opinion* is an assessment for System Lands.

**Pokémon.** Creatures and moves have mostly plain-named types. As of Generation IX there are 18 regular types and one special type, Stellar. A creature has one or two types, and a damaging move can be more effective, less effective, or ineffective against a target ([Bulbapedia](https://bulbapedia.bulbagarden.net/wiki/Type)). *Opinion:* familiar names and showing strengths are helpful; a full grid of every pair would be hard to read on a phone.

**Final Fantasy.** Element sets differ between entries. The community overview of the first game lists Fire, Ice, Lightning, Earth, Poison, Time, Instant Death, and Spirit, and later remakes split some of these categories ([Final Fantasy Wiki](https://finalfantasy.fandom.com/wiki/Final_Fantasy_elements)). In *Final Fantasy X*, Fire opposes Ice and Lightning opposes Water; equipment can give a character elemental attacks, and a scanning ability reveals the four basic elemental affinities ([Final Fantasy X elements](https://finalfantasy.fandom.com/wiki/Final_Fantasy_X_elements)). *Opinion:* keep one vocabulary within System Lands, and let inspection reveal known weaknesses.

**Divinity: Original Sin 2.** Magic is grouped into schools including Aerotheurge, Geomancer, Pyrokinetic, and Hydrosophist ([skills](https://divinityoriginalsin2.wiki.fextralife.com/Skills+Overview)). Players learn skills from books and can combine two books to create another skill ([skill books](https://divinityoriginalsin2.wiki.fextralife.com/Skill_Books)). Water removes Burning and can become Steam through Fire, freeze through Ice, or become electrified ([environmental effects](https://www.gamepressure.com/originalsinii/environmental-effects-and-combinations/zea274)). *Opinion:* environmental reactions are understandable when they resemble everyday effects. Several overlapping surfaces add complexity, so limit how many effects exist at once.

**The Elder Scrolls.** Destruction is one school of magic, alongside others; its elemental damage uses fire, frost, shock, and occasionally poison ([UESP](https://en.uesp.net/wiki/Lore:Destruction)). In *Skyrim*, most spells beyond the starting ones are learned by reading spell tomes ([UESP spells](https://en.uesp.net/wiki/Skyrim:Spells)). *Opinion:* separate what a spell does, such as damage or defense, from the element it uses. Teaching an element through a discovered text fits existing Runes.

**Avatar.** Most benders control one of Water, Earth, Fire, or Air. Skilled practitioners develop specialized techniques: Waterbenders control ice, some Earthbenders control lava or metal, and master Firebenders can generate lightning ([SlashFilm](https://www.slashfilm.com/1526194/avatar-the-last-airbender-powers-explained/)). *Opinion:* deriving advanced elements from one innate element gives progression a clear path without adding another innate aptitude.

**Genshin Impact.** The game has seven elements, and applying elemental effects in sequence triggers reactions ([Genshin Impact Wiki](https://genshin-impact.fandom.com/wiki/Element), [Polygon](https://www.polygon.com/genshin-impact-guides/23298594/elemental-reactions-resonance-pyro-cryo-dendro-anemo-geo-electro-hydro/)). For example, Pyro and Hydro can cause Vaporize, and Cryo and Pyro can cause Melt ([Polygon](https://www.polygon.com/genshin-impact-guides/23298594/elemental-reactions-resonance-pyro-cryo-dendro-anemo-geo-electro-hydro/)). *Opinion:* reactions reward combining party members, but many named reactions need in-game explanations. Use a short list and preview the result before casting.

**Magicka.** Eight primary elements can be combined. Water combined with Cold, Fire, or Arcane forms Ice, Steam, or Poison. Some combinations oppose or transform others ([Magicka Wiki](https://magicka.fandom.com/wiki/Elements)). *Opinion:* store only a few predefined combinations. Let players choose a finished skill on phone and Xbox rather than entering element sequences.

**Dwarf Fortress.** It uses no comparable spell-element chart in the source read. Material definitions instead specify temperatures for melting, boiling, ignition, and heat or cold damage ([Dwarf Fortress Wiki](https://dwarffortresswiki.org/index.php/Temperature)). *Opinion:* attach a few elemental reactions to materials, and avoid simulating temperature for every object.

**Wuxing.** The five phases are wood, fire, earth, metal, and water. One cycle describes production, such as wood producing fire; another describes conquest, such as water conquering fire ([Internet Encyclopedia of Philosophy](https://iep.utm.edu/wuxing/)). *Opinion:* two small cycles can support both crafting combinations and combat, but some traditional relationships are less obvious to players. In System Lands, surviving cultural records may describe different cycles.

**Classical and Hermetic elements.** The classical Greek set is fire, earth, air, and water, with aether added later ([Classical element](https://en.wikipedia.org/wiki/Classical_element)). The same account, in its section on Hermeticism, describes Paracelsus treating alchemical sulphur, mercury, and salt as principles corresponding to flammability, volatility, and solidity ([Classical element](https://en.wikipedia.org/wiki/Classical_element)). *Opinion:* start with familiar base elements and keep philosophical interpretations as optional lore.

**LitRPG and progression fantasy.** In *He Who Fights with Monsters*, characters bond essences and awaken abilities; three essences lead to a confluence essence, with specialties depending on the combination ([wiki](https://he-who-fights-with-monsters.fandom.com/wiki/Essences)). In *Cradle*, the environment contains vital aura with aspects such as fire, water, and sword edges, which practitioners can absorb and refine ([Books of Brilliance](https://booksofbrilliance.com/2026/12/08/cradle-sacred-arts-explained/)). In *Defiance of the Fall*, understanding Dao depends heavily on affinity ([wiki](https://defiance-of-the-fall.fandom.com/wiki/Dao)). *Opinion:* elemental locations are a good way to introduce elements through exploration. Do not add essences, cultivation, or other parallel progression tracks to the signed-off Paths.

## 2. Full element list — owner-approved

The Great System displays these common names to everyone. Whether different histories influenced the list, or why the System uses it, remains unexplained. Cultural scholars and Concord records may describe elements differently without changing the names on the player's interface.

| Tier | Element and tag | Identity |
| --- | --- | --- |
| Base | Fire — `elem.fire` | Warmth, flame, and burning |
| Base | Water — `elem.water` | Flowing water, wetting, and soothing |
| Base | Earth — `elem.earth` | Soil and stone used for barriers and binding |
| Base | Air — `elem.air` | Wind, breaths of air, and clearing effects |
| Base | Kinetic — `elem.kinetic` | Direct force and movement |
| Advanced | Ice — `elem.ice` | Cold that freezes water and slows targets |
| Advanced | Lightning — `elem.lightning` | Quick electrical bursts that travel through water |
| Advanced | Steam — `elem.steam` | Hot vapor that obscures a small area |
| Advanced | Nature — `elem.nature` | Growth and control of living plants |
| Advanced | Metal — `elem.metal` | Shaping and reinforcing metal |
| Advanced | Sound — `elem.sound` | Vibrations that signal, distract, or interrupt |
| Advanced | Light — `elem.light` | Illumination and revealing magical traces |
| Advanced | Darkness — `elem.darkness` | Shadow and concealment |
| Rare | Mind — `elem.mind` | Sensing nearby emotions and sending simple willing messages |
| Rare | Space — `elem.space` | Bending short distances within sight |
| Rare | Time — `elem.time` | Briefly slowing or hastening one local action |
| Rare | Life — `elem.life` | Mending ordinary injuries and restoring plants |
| Rare | Death — `elem.death` | Ending lingering magical effects and weakening a target's defenses |
| Rare | Gravity — `elem.gravity` | Increasing or reducing weight in a small area |

Light and Darkness carry no moral meaning. Mind cannot control NPCs or change recruitment willingness, consistent with [33 §8](33-runes-rituals-magic-system.md). Space does not teleport or create fast travel (decision 15). Time affects only a local action and cannot rewind saves, pause the whole game, or change the calendar. Life healing and medicine follow decisions 12 and 31. Death is presented without graphic effects.

**Concord elements:** do not add a separate Concord or Void element. The Lost Concord is known for mastering Runes and Rituals; its devices and writings already use `origin.concord`. Anomalies reuse `place.anomaly` and the corruption, glitch, and anomaly distinctions in 33 §7. A special element would imply more about the System or the Breaking than the lore establishes.

**Relation to physical actions.** Ordinary knife cuts, arrows, and hammer blows keep their existing damage tags and have no element. Kinetic applies only to magical force.

## 3. Interaction chart — owner-approved

### Strengths and weaknesses

Owner-approved damage effects (decision 49): a **strong** attack deals **+20%** damage; an attack against a **resistant** target uses a **20%** defensive bonus; everything else is neutral. The full chart applies after the first loop; decision 52 enables only the two Fire resistances in the [first-loop spec §3.11](../design/first-loop-spec.md#311-magic). These fit [34 §3](34-stats-combat-formulas-balance.md): a weakness increases damage by at most 20%, and a target cannot have both a weakness and a defensive bonus against the same attack. No element is completely immune. A connected direct-control strike always hits (decision 44); elements change only the resulting damage or effect.

| Attacking element | Strong against | Resisted by defenders with |
| --- | --- | --- |
| Fire | Ice, Nature | Fire, Water |
| Water | Fire, Earth | Water, Nature |
| Earth | Lightning | Earth, Nature |
| Air | Earth | Air |
| Kinetic | Ice | Kinetic, Metal |
| Light | Darkness | Light |
| Darkness | Light | Darkness |
| Life | Death | Life |
| Death | Life | Death |

**Inherited interactions.** An advanced element lists its components in registry metadata. Components do not add extra element tags to the object.

| Advanced element | Components |
| --- | --- |
| Ice | Water, Air |
| Lightning | Fire, Air |
| Steam | Fire, Water |
| Nature | Earth, Water |
| Metal | Earth, Fire |
| Sound | Kinetic, Air |
| Light, Darkness | None; their interaction is listed above |

Resolve an attack against a defender in this order:
1. If the attacker and defender have the same element, the result is **resistant**.
2. If the chart names a relation between those two exact elements, use it.
3. Otherwise, expand each advanced element into itself and its two components. Collect every chart relation between an attacking entry and a defending entry.
4. Strong and resistant results together give **neutral**. Otherwise, any strong result gives **strong**, any resistant result gives **resistant**, and no result gives **neutral**.

Examples: Water against Ice is **resistant**, because Water is resisted by Ice's Water component. Fire against Steam is **resistant**, because Fire is resisted by both Fire and Water. The server can compute this fixed chart once at load.

Mind, Space, Time, and Gravity are neutral in damage unless the same element attacks. Their value comes from their distinct effects.

A creature or character has **at most one** defensive element. Ordinary creatures have none and take neutral damage. Use only the creature's own listed element or a character's **innate** element, unless a temporary defensive status replaces it; if both exist, the temporary status replaces the creature's element for that purpose. Learning or specializing changes which magic a character can use, not this defensive element. Applying a status never grants immunity.

Show one selected target's result beside the skill: **Strong ↑**, **Resisted ↓**, or **Neutral =**, using words and distinct symbols. Before the player discovers a target's element, show **Unknown**. The Journal shows only the row for the selected skill's element and a small four-row chart for Fire, Water, Earth, and Air. Phone players tap an element to open its row; Xbox players move between elements with the D-pad. Do not rely on color alone.

### Combinations and surfaces

Party members may create an advanced effect together through the surface table below. Creating a surface effect does not teach either character the advanced element.

| Incoming element | Existing surface or weather | Result |
| --- | --- | --- |
| Fire | Wet | **First loop (decision 52):** Steam for 3 seconds, blocking line of sight through that tile, as in 33 §4 |
| Water | Burning | **First loop (decision 52):** Removes Burning immediately |
| Air or Kinetic | Steam | **Air: first loop (decision 52):** Clears Steam immediately. Kinetic clearing Steam is deferred |
| Ice | Wet | Deferred: Frozen patch for 3 seconds; applies Slowed to a creature entering it |
| Fire | Frozen patch | Deferred: Melts into Wet |
| Lightning | Wet | Deferred: Interrupts a normal wind-up of at most 2 creatures on adjacent wet tiles; adds no damage |
| Earth | Wet | Deferred: Mud for 3 seconds; slows movement |
| Nature | Wet | Deferred: A brief barrier; no permanent terrain change |
| Light | Darkness area effect | Deferred: Removes the magical Darkness effect |

Limit each tile to one surface effect. Apply only one reaction per cast, and never chain reactions automatically. A reaction replaces the existing surface. Keep 33 §8's limit of **12** active surface or land effects in the active area. Later, rain may create Wet on outdoor tiles and remove Burning; night or fog may allow Darkness magic to provide concealment, without changing the existing detection rules more than the strongest existing modifier. Magic never changes regional weather. By decision 52, the first loop uses only the three Fire, Air and Water surface reactions marked above, plus the two Fire resistances, which do not stack beyond −20% in total; see the [first-loop spec §3.11](../design/first-loop-spec.md#311-magic). All other rows and all weather reactions are deferred.

## 4. Magical Aptitude — owner-approved

| Option | Benefits | Costs |
| --- | --- | --- |
| **A. One specific element** | Clear identity; preserves one innate aptitude; each element can have a distinct starting skill | A character starts with a narrow set |
| B. One element family | Broader starting choices | A family would grant several elements at once; families would overlap, such as Ice belonging to both Water and Air |
| C. One base element plus every advanced element derived from it | Deep specialization | Makes base aptitudes much stronger and gives too many skills early |

**Owner-approved: A (decision 51).** Keep the existing discovery process in [33 §2](33-runes-rituals-magic-system.md). Keep Magical Aptitude separate from the Class-scoring meaning of "affinity" in [01 §4.3](01-unified-path-system.md). Trait rerolls never change the innate aptitude.

**Distribution.** In the first loop, assign Fire, Water, Earth, or Air equally, **25%** each, as the current four are assigned. Optional choice at creation remains optional. In a later world with the full list, use **80%** base, **15%** advanced, and **5%** rare. Choose equally within the tier: each of 5 base elements is **16%**, each of 8 advanced elements is **1.875%**, and each of 6 rare elements is about **0.83%**. Do not reroll an existing character when new content is added.

**Learning more, approved for later (decision 51).** Keep at most **one** additional learned element. Study with a teacher or two physical teaching tablets, and complete one optional practical task. The learned element grants only its basic skill and basic Rune. Any element may be learned this way, including a rare one whose teacher or source the player finds; this lets every player eventually encounter rare magic without rerolling. Also allow a character to study **one specialization**: an advanced element that contains the character's innate element, after completing Runecaster. For example, innate Water can specialize in Ice, Steam, or Nature. The specialization is part of developing the same innate aptitude. A character therefore has at most one innate element, one specialization, and one independently learned element. Never grant two innate aptitudes.

**NPCs and families.** Keep 20% of NPCs with a Magical Aptitude, using the distribution available to that world. Reveal it gradually under decision 19. Families and houses pass down lessons, tools, and Rune knowledge, but no element is guaranteed or tied to ancestry (decisions 27 and 29). Propose that a child who has an aptitude has a **25%** chance to share an aptitude of a parent who also has one, choosing equally if both parents qualify; otherwise use the normal distribution. This small tendency is optional and never applies to an entire culture.

**Paths.** Filter magical Class candidates by innate or specialized elements, then apply existing Class scoring and offer at most three. A learned additional element does not unlock a second element's advanced Class. Class Paths still advance only through Insight. Rare Elite Class Paths remain 5 Tiers and standard Elite Paths 3 Tiers. The eight canon starter Paths and everyday professions remain available to everyone. Runewright and Circle Tender remain usable without a particular element; their specialized recipes may filter by element.

**Runes, Rituals, and Inscription.** Universal Runes, including Mark of Keeping and Mark of Reading, stay universal. An elemental Rune can be inscribed by a character who has that element innately, through specialization, or through learning. Anyone can use a finished inscribed item. Rituals remain universal unless a later Ritual explicitly requires one element's lead. Helpers need no aptitude. A later cooperative Ritual may accept two helpers of the components of an advanced element to supply that advanced element, without granting anyone a new aptitude. Interrupting a started Ritual still gives no refund (decision 30). Inscription stays one proficiency for all elements.

## 5. Element tags — owner-approved

Keep one master registry and one Element family, `elem.*`. Use the 19 IDs in section 2. Add registry metadata `element_tier` with values `base`, `advanced`, or `rare`, and an optional `components` list. These fields describe an element; they do not create separate registries or make tags automatically match their components.

| Use | Behavior | Storage |
| --- | --- | --- |
| Character aptitude | Derive the elemental tag from the saved innate affinity. Derive up to two additional character elements later from saved specialization and learned-element fields | Saved affinity only; no copied tag |
| Skills, Paths, Runes, Rituals, status effects | One element on elemental content; universal magic has none. Filter by element and check casting permission | Type |
| Damage | Fire maps to `dmg.heat`. Other harmful magic maps to `dmg.flow`, preserving the two existing magical damage types. The element tag selects the interaction row | Type, derived |
| Resistances | Read the defender's element and apply section 3. Do not create a separate resistance tag for every pair | Derived |
| Creatures | At most one elemental type tag on a magical creature. Reveal it through Observation or a compact card when visible, following decisions 19 and 24 | Type; a later individual variant could save one element only if no existing field holds it |
| Temporary surfaces | First-loop Wet, Steam and Burning surfaces use `cond.wet`, `cond.steam` and `cond.burning` ([45 §3.22](45-universal-tag-registry.md#322-condition)). The Steam surface does not use the deferred `elem.steam` element | Derived from runtime state |
| Materials | Only magical materials, such as a later ember crystal, carry an element. Ordinary wood, stone, and water materials need no element | Type |
| Biomes and regions | No element required. A later optional habitat may define one prevailing element once, used for spawning magical creatures | Type |
| Mana-dense spots | Keep `trait.mana_dense` neutral. Mana-dense wood stays in the first loop at 1.5× value and extends Camp Ward to 8 minutes (decision 54). A later mana-dense location may store one prevailing element on the location itself, generated from the seed. Observation reveals it | Location field if it differs from the seed; otherwise derived |

All 19 tags drive aptitude or casting rules and element filters. Defend against leaks by sending the client only known elements, as spec §3.21 already requires.

**Cardinality.** Change 45 §3.4 from at most one element to: at most one on an ability, item, creature, or location; a character may later show its innate element plus its specialization and learned element. Mark which one is innate in the interface. Add Place to the carriers only if later habitats need elements; 45 already allows locations.

**Migration.** The table refers to the four rows in the current 45 §3.4 by their present uses, without repeating the rejected names.

| Current 45 §3.4 entry, described by use | Replacement |
| --- | --- |
| Warmth, light, and fire; Warmth Flick; Mark of Embers | `elem.fire`. Warmth Flick keeps its existing brief ability to light a campfire; separate Light magic comes later |
| Water and soothing; Dawn Thread; Mark of Currents | `elem.water` |
| Stone, roots, and protection; Root Shield; Mark of Binding | `elem.earth` |
| Air, pushing, and movement; Side Gust; Mark of Passage | `elem.air` |

Before release, replace the old IDs everywhere in content, including `affinity.*` values and audio cue names. If any saved test world contains old IDs, use a one-to-one migration under [41 §6](41-data-schemas-save-format.md): convert the saved affinity, preserve the character, and discard only the retired vocabulary. Retain retired IDs as nonassignable tombstones if the registry keeps every retired ID, or remove them before the first release. Never reuse an old ID for a different meaning. Do not automatically move existing Fire characters to Light, or Earth characters to Nature; specialization and learning cover those later.

**Counts.** If the four old tags are removed before release, 45 changes from 170 tags to **185**: 170 − 4 + 19. The first loop remains at **146**: 146 − 4 + 4. Later tags become **39**: 24 + 15. If retired rows remain as tombstones, list those four separately and do not count them as usable tags. Decision 52 then adds three active Condition tags for temporary surfaces, bringing the current 45 to **188** tags: **149** in the first loop and **39** later.

## 6. First loop and later — owner-approved

| Element | First loop | Play in Valewood |
| --- | --- | --- |
| Fire | Yes | Warmth Flick deals Heat damage and lights a campfire |
| Water | Yes | Dawn Thread deals a small attack or heals an ally |
| Earth | Yes | Root Shield protects self or an adjacent ally |
| Air | Yes | Side Gust pushes an enemy or interrupts a normal wind-up |
| All other 15 | Deferred | None required |

Preserve the existing costs and basic effects of these four skills. By decision 52, the first loop adds four interactions, defined exactly in the [first-loop spec §3.11](../design/first-loop-spec.md#311-magic): Fire makes Steam on Wet for 3 seconds; Air clears Steam; Water douses Burning; and Fire does 20% less damage to a target on Wet ground or to a target protected by an Earth shield (Root Shield or another Earth protection effect) while that shield lasts, because Earth smothers Fire. In the first loop, these reductions do not stack beyond −20% in total. Defer every other weakness, resistance and surface reaction, and align 33 §4 with this list.

Every allowed starting aptitude can complete Valewood's required routes, use universal Runes, inscribe universal items, and help with Camp Ward and Settling Circle. Companions and ordinary weapons remain available regardless of element. A Fire player has the most direct damage option; Water can heal; Earth defends; Air controls movement. This keeps the starting choices distinct without making any of them necessary.

Later, introduce other elements through teachers, optional creatures, and places, showing only elements the player has encountered. Advanced and rare elements are all deferred. Their order remains open under decision 40. Later businesses and colonies can filter workers or materials by element, but neither needs a separate element system.

## 7. Required changes

- **[33 — Runes, Rituals, and magic system](33-runes-rituals-magic-system.md):** replace the four affinities in §2 with the plain-named list and tiers; update distribution and learning rules. Keep the four starting Rune and skill functions in §4 and assign them to the new names. Keep in §4 only the four first-loop interactions of decision 52, and add section 3's other reactions as later content. Rename the advanced Class example in §6 to **Water Mender**. Update §8 limits, §10 cut list, and §11 open questions.
- **[34 — Stats, combat formulas, and balance math](34-stats-combat-formulas-balance.md):** update §3 damage examples to Fire as Heat and other harmful elements as Flow. Add the later elemental weakness and resistance calculation within existing caps. In §5, change the element names attached to Slowed and Burning. Preserve decision 44.
- **[35 — Items, crafting, and recipe catalog](35-items-crafting-recipe-catalog.md):** no direct use of the rejected names was found. Keep its rule that staves grant no new affinity. Add a short rule that ordinary materials are neutral, later magical materials may carry one element, and inscribed items derive their element from the inscribed Rune rather than storing it again.
- **[45 — Universal tag registry](https://github.com/systematic-creator/system-lands-rbx/blob/b35fb4ca92c24d86470802dea160c8f027613e50/docs/research/45-universal-tag-registry.md):** replace §3.4, the element notes and legacy aliases in §3, and the family counts in §3. Change the legacy aliases so `fire` and `earth` point to `elem.fire` and `elem.earth`. Update §2 and §4 examples, and §7 and §8 assignments, including `status.shielded`. Update Registry totals as in section 5.
- **[First-loop spec](https://github.com/systematic-creator/system-lands-rbx/blob/b35fb4ca92c24d86470802dea160c8f027613e50/docs/design/first-loop-spec.md):** replace affinity IDs in §3.11 and element tags of the four skills in §4.8. Save the new affinity IDs under §5.3. Keep §3.21's rule that no required quest step depends on an element. Add later learned-element fields only when those features are built.
- **Other documents:** [40 — Audio and music direction](40-audio-music-direction.md) has four audio cue names using the rejected names; rename them to `aud.magic.fire`, `aud.magic.water`, `aud.magic.earth`, and `aud.magic.air`. A text search of main and the PR #14 branch found the rejected names in docs 33, 34, 40, and 45 and in the first-loop spec only.

## 8. Owner answers

All questions previously listed here are answered (2026-12-28):

1. **Starting elements:** Fire, Water, Earth, and Air only (decision 50).
2. **Innate Magical Aptitude:** one specific element (decision 51).
3. **Learning more later:** one specialization after completing Runecaster and one independently learned element (decision 51).
4. **Innate rare elements:** only in later worlds, at 5%, with 80% base and 15% advanced (decision 51).
5. **Concord element:** none (decision 49).
6. **Strengths and surface reactions:** four interactions in the first loop; everything else later (decision 52).
