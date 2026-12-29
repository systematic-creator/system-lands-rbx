# 46 — Tag systems in games

**Target file:** `docs/research/46-tag-systems-in-games.md`
**Scope:** System Lands (RBX) only.
**Status:** **This entire report is a proposal pending owner sign-off.** Every new name, tag, rule, and number in it is a **proposal** pending owner sign-off.

**Versions read.** Main of system-lands-rbx at `efc353d`, including the merged audit 44 and its resolution log 44a. The open PR #14 branch `design/first-loop-spec` at `b35fb4c` supplied the vision, outline, [first-loop spec](https://github.com/systematic-creator/system-lands-rbx/blob/b35fb4ca92c24d86470802dea160c8f027613e50/docs/design/first-loop-spec.md), and the draft registry [45](https://github.com/systematic-creator/system-lands-rbx/blob/b35fb4ca92c24d86470802dea160c8f027613e50/docs/research/45-universal-tag-registry.md). That branch now records owner decisions 1–47 in vision §5. Sections below marked **verified** summarize external sources; all other design statements are **proposals**.

## 1. Survey of games and engines — verified facts

The quoted works and their terms below are references only. Where a source does not say whether a category is shown to players, this survey says so.

### Path of Exile
- **Model:** gems carry lists of tags, which the community wiki also calls keywords, on the first line of the gem description. **Structure:** flat labels grouped for reference. **Rules:** gem tags belong to the gem item and can determine which modifiers apply to that gem. The wiki notes that these tags do not necessarily describe which support gems work with the granted skill ([Gem tag](https://www.poewiki.net/wiki/Gem_tag)). **Visibility:** displayed. Grinding Gear Games added the Arcane gem tag in version 3.15.0 for skills and supports concerned with spending Mana ([3.15.0 patch notes](https://www.pathofexile.com/forum/view-thread/3147479)).
- **Lesson for System Lands:** one displayed tag should mean the same thing to the player and to the rules. Do not use a label for presentation that differs from the label used by matching rules.

### Last Epoch
- **Model:** skills have skill types, such as melee attack, spell, throwing attack, and minion, and damage types. **Structure:** mostly flat, overlapping lists. **Rules:** damage is split by type and each part meets its own protection ([Damage Types](https://lastepoch.fandom.com/wiki/Damage_Types)). Loot filters group affixes into categories such as offensive, defensive, and class-specific ([PCGamesN](https://www.pcgamesn.com/last-epoch/loot-filters)). **Visibility:** player-facing through skill information and filters. A forum discussion about whether tags always scale damage shows that players can be unsure what a tag does; that discussion is anecdotal ([Last Epoch Forums](https://forum.lastepoch.com/t/scaling-tags-spell-or-attack/75182)).
- **Lesson:** each tooltip should state the specific effect of a tag on that item or skill, rather than relying on the tag name alone.

### Grim Dawn
- **Model:** no general visible tag system was identified in the sources read. It classifies damage into types, most with a corresponding damage-over-time type, such as Fire and Burn, and resistances reduce damage of a type. **Structure:** partly grouped: Fire, Cold, and Lightning together form Elemental damage. **Rules and visibility:** modifiers and resistances address these visible damage categories ([Damage Types](https://grimdawn.fandom.com/wiki/Damage_Types), [Elemental Damage](https://grimdawn.fandom.com/wiki/Elemental_Damage)).
- **Lesson:** borrow only a very small grouping of related damage types. A grouping like Elemental is useful when several modifiers need to address the same three members.

### Unreal Engine Gameplay Tags
- **Model:** hierarchical labels separated by dots. **Structure:** a child such as `Family.Genus.Species` implicitly belongs to its parents. **Rules:** matching can include descendants or require an exact match; queries test any, all, or none ([Using Gameplay Tags](https://docs.unrealengine.com/5.1/using-gameplay-tags-in-unreal-engine/)). **Visibility:** this is an engine feature; visibility depends on the game that uses it.
- **Lesson:** keep the query operations in [45](https://github.com/systematic-creator/system-lands-rbx/blob/b35fb4ca92c24d86470802dea160c8f027613e50/docs/research/45-universal-tag-registry.md) §4.1 and make exact versus broad matching explicit. Do not assume that a shared family prefix makes tags hierarchical, because doc 45 deliberately defines flat tags.

### Dwarf Fortress
- **Model:** raw definition files use bracketed tokens for creatures and inorganic materials. **Structure:** tokens apply to a whole creature, to a caste, or to both; castes are subtypes within a creature ([Creature token](https://dwarffortresswiki.org/index.php/Creature_token)). **Rules:** tokens set properties, yields, and restrictions, including whether AI characters use a material ([Inorganic material definition token](https://dwarffortresswiki.org/index.php/Inorganic_material_definition_token)). **Visibility:** the tokens themselves are definition data.
- **Lesson:** creature variants can share a species definition. Keep material properties separate from creature properties.

### RimWorld
- **Model:** definitions describe things. Thing categories form a parent-child tree, such as Foods containing Meals and Raw Food ([Thing Categories](https://www.rimworldwiki.com/wiki/Property:Thing_Categories)). Definitions can inherit from a named parent ([XML file structure](https://www.rimworldwiki.com/wiki/Modding_Tutorials/XML_file_structure)). **Rules:** stuff categories let a recipe accept any material of a category, and the chosen material changes the finished object's stats ([Stuff](https://rimworldwiki.com/wiki/Stuff)). **Visibility:** categories and material choices appear to players; internal definitions and trade tags are modding data.
- **Lesson:** doc 45 §4.2 already allows recipes to accept any wood. Keep its explicit limits on transferring instance traits into crafted output, because RimWorld shows that transferring material effects adds balance work.

### Cataclysm: Dark Days Ahead
- **Model:** flat flags on items, effects, characters, and other objects. Some flags must be registered in shared flag files. **Structure:** definitions can copy another definition and extend or delete its flags. **Rules:** flags change behavior, for example whether something is flammable. The documentation distinguishes technical flags that the engine adds to a single item during play ([JSON Flags](https://github.com/CleverRaven/Cataclysm-DDA/blob/master/doc/JSON/JSON_FLAGS.md)). **Visibility:** flags are internal definitions.
- **Lesson:** the split between registered definition flags and flags added to individual items matches decision 43's type tags and instance tags.

### Divinity: Original Sin 2
- **Model:** analogous classification through environmental surfaces and elemental interactions; no official general tag system was verified. **Structure:** each surface is a separate state. **Rules:** fire applies Burning and removes Wet; water or ice puts out fire; lightning electrifies water ([Environmental Effects](https://divinityoriginalsin2.wiki.fextralife.com/Environmental_Effects_%28Original_Sin_2%29)). **Visibility:** surfaces are shown on the battlefield.
- **Lesson:** write elemental interactions as a small, explicit reaction table. The first loop defers surface reactions under [first-loop spec](https://github.com/systematic-creator/system-lands-rbx/blob/b35fb4ca92c24d86470802dea160c8f027613e50/docs/design/first-loop-spec.md) §1.5.

### Slay the Spire
- **Model:** keywords on cards describe repeatable behaviors. **Structure:** flat. **Rules:** for example, an Ethereal card is Exhausted if it remains in hand at the end of the turn, and Exhaust removes a card from that combat ([Keywords](https://slaythespire.wiki.gg/wiki/Keywords)). **Visibility:** player-facing.
- **Lesson:** use a few consistent keywords for status effects, with the same wording everywhere.

### Monster Train
- **Model:** unit abilities and spell keywords. **Structure:** flat. **Rules:** Armor absorbs damage before health, and Quick lets a unit attack before enemies ([Abilities, Buffs and Effects](https://www.ign.com/wikis/monster-train/Abilities,_Buffs_and_Effects)). **Visibility:** player-facing, written on cards.
- **Lesson:** a keyword can replace a repeated explanation only if the player can open its definition on both phone and Xbox.

### Noita
- **Model:** materials carry engine tags. **Structure:** flat. **Rules:** most reactions address material tags, such as acid acting on materials tagged corrodible. Almost all material tags are in one materials file ([Reaction documentation](https://noita.wiki.gg/wiki/Documentation:_Reaction)). **Visibility:** the tags are in game data; players mainly see the materials' behavior.
- **Lesson:** tag materials by the physical property a reaction needs. Keep a single registry file, but also track whether every registered tag is actually used.

### Kenshi
- **Model:** races have mechanical traits ([Races](https://kenshi.wiki/races)). Individual characters also have personality tags. **Structure:** flat per character; racial values are shared by race. **Rules:** personality mainly selects dialogue and also affects some behavior and recruitment ([Personality](https://kenshi.wiki/personality)). **Visibility:** personality appears as a character tag in the wiki's description; the source does not establish when players see every personality.
- **Lesson:** let NPC traits drive dialogue and recruitment, while revealing them gradually under decision 19. Do not copy Kenshi's topics that are unsuitable for a 13+ game.

### Wartales
- **Model:** mercenary traits are individual traits alongside classes and specializations. **Structure:** flat. **Rules:** traits affect companions; some are chosen as trade-offs during starting party creation, and others result from events ([GameRant](https://gamerant.com/wartales-worst-traits/)). **Visibility:** player-facing.
- **Lesson:** distinguish innate traits chosen at character creation from traits acquired during play. Doc 45 §3 already keeps innate social personality choices separate from tags.

### Minecraft
- **Model:** data-pack tags are named lists of registry entries. **Structure:** a tag can include another tag. **Rules:** other tags, commands, recipes, advancements, and behaviors refer to them, so one recipe can accept every kind of log. **Visibility:** tags are mainly data for packs and commands ([Tag (Java Edition)](https://minecraft.wiki/w/Tag_%28Java_Edition%29)).
- **Lesson:** a recipe that asks for a category automatically accepts newly added matching content. Validate nested references: Minecraft fails to load a circular tag reference.

## 2. Comparison — verified structure, proposed lessons

| Work | Classification | Structure | Main rule use | Visibility |
| --- | --- | --- | --- | --- |
| Path of Exile | Gem tags | Flat | Gem modifiers | Shown |
| Last Epoch | Skill and damage tags | Flat, overlapping | Damage, protection, filters | Shown |
| Grim Dawn | Damage types | Flat with one grouping | Resistances, damage over time | Shown |
| Unreal Engine | Gameplay Tags | Hierarchical | Queries and matching | Depends on game |
| Dwarf Fortress | Definition tokens | Creature and caste | Material and creature properties | Definition data |
| RimWorld | Defs, categories, stuff | Hierarchical categories; inherited defs | Recipes, material effects, storage | Mixed |
| Cataclysm: Dark Days Ahead | Flags | Flat, with definition copying | Item and world behavior | Mostly internal |
| Divinity: Original Sin 2 | Surfaces and elements | Separate states | Environmental reactions | Shown |
| Slay the Spire | Keywords | Flat | Card behavior | Shown |
| Monster Train | Keywords and abilities | Flat | Unit and spell behavior | Shown |
| Noita | Material tags | Flat | Material reactions | Mostly internal |
| Kenshi | Races and personality | Flat per character | Race values, dialogue, recruitment | Mixed |
| Wartales | Traits | Flat | Companion bonuses and drawbacks | Shown |
| Minecraft | Data-pack tags | Nestable lists | Recipes, commands, behavior | Mostly internal |

## 3. What worked and what failed

**Verified evidence**
- **Shared categories reduce repeated definitions.** Minecraft recipes and RimWorld stuff categories let one rule accept many objects, as cited above.
- **Labels can mislead when they differ from rules.** Path of Exile's gem tags do not reliably describe support compatibility ([Gem tag](https://www.poewiki.net/wiki/Gem_tag)).
- **Inheritance and repeated lists cost maintenance.** Cataclysm's documentation warns against overusing copied definitions, especially chained inheritance, because it reduces readability ([JSON Inheritance](https://github.com/CleverRaven/Cataclysm-DDA/blob/master/doc/JSON/JSON_INHERITANCE.md)). A Minecraft Forge issue records duplicate tags between Forge and Minecraft and notes that the overlap made it unclear which tag to use ([issue](http://www.gitmemories.com/MinecraftForge/MinecraftForge/issues/6190)); this is community evidence.
- **Unused tags remain.** Noita's wiki notes engine-side tags that are almost entirely unreferenced ([Reaction documentation](https://noita.wiki.gg/wiki/Documentation:_Reaction)).
- **Environmental chains can overwhelm a fight.** Game Developer describes Original Sin 2 battles in which much of the battlefield is covered in fire and other hazards ([Game Developer](https://www.gamedeveloper.com/design/designing-drama-into-the-turn-based-combat-of-i-divinity-original-sin-2-i-)). Some players complained on Larian's forum that surface effects were unintuitive or too common ([forum](https://forums.larian.com/ubbthreads.php?ubb=showflat&Number=601181)); this is anecdotal.

**Opinion.** The strongest approach for System Lands is the regulated flat registry already drafted: one owner, stable IDs, and a named consumer for every tag. A deep general hierarchy would make it harder to tell a phone player why a rule applied.

## 4. Lessons across systems — proposal

| System | Transfer to System Lands | Do not transfer |
| --- | --- | --- |
| Progression | Compatible tags for Path prerequisites and skill combinations, within [01](01-unified-path-system.md) | Many overlapping gear and skill modifiers as in Path of Exile |
| Crafting and materials | Recipe inputs by material and use, as in Minecraft and RimWorld | Automatic transfer of every input property to every output |
| Combat and elements | A few elements and a fixed reaction table, later | Spreading reactions across large areas |
| Creatures and ecology | Species definitions with variants, as in Dwarf Fortress | A separate tag for every species |
| Generated world objects | Shared type tags plus sparse instance changes | Per-cell simulation of countless material states, as in Noita |
| NPC traits | Traits that choose dialogue and recruitment behavior | Tags that assign morality or ancestry to groups |
| World interactions | Visible, consistent keywords with tooltips | Internal definition names shown to players |

## 5. Review of the draft registry — proposal

Keep doc 45's foundation: one registry, stable IDs, stored type tags, sparse instance tags, and the requirement that every tag drive a rule or filter. The first-loop version should implement the existing families used by doc 45 §8 and add only the visibility field below.

| Doc 45 part | Action | Supporting example | Reason |
| --- | --- | --- | --- |
| §1–§2: definitions and storage sources | Keep | Cataclysm's definition flags and per-item technical flags | Separates shared definitions from individual changes |
| §6: flat tags | Keep | Noita's flat material tags | Avoids unexpected matches through deep hierarchies |
| §4.1: queries | Add | Unreal's exact and hierarchical matching | If any grouping is added later, require queries to say whether they include members of a group |
| §3.7 Use | Add optional named filter groups | Grim Dawn's Elemental grouping; RimWorld's food categories | `use.cutter`, `use.chopper`, `use.miner`, `use.rod`, and `use.hammer` are tools. Prefer adding `use.tool` where appropriate over creating a hierarchy |
| §6 registry row | Add a `visibility` field: public, discoverable, or internal | Slay the Spire and Monster Train explain visible keywords; Kenshi personalities affect behavior | Supports gradual inspection under decisions 19 and 24 |
| §6 registry row | Add a player description | Path of Exile's difference between gem labels and support compatibility | Ensures the tooltip explains the actual rule |
| §2 inheritance | Change | Cataclysm's warning about chained inheritance | Limit inheritance to one step and show the resolved tag list in review |
| §2 and §7: biome of a tree | Change | Dwarf Fortress separating species traits from individual variation | The oak example carries `biome.forest` and `biome.ancient_forest` from its definition even when placed in one biome. Keep allowed spawning biomes separate from an instance's actual location biome |
| §2: union of tags | Clarify | Cataclysm's ability to delete inherited flags | Age changes replace one derived age; state that a derived tag replaces its previous value when the underlying field changes |
| §6: automatic checks | Keep and extend | Noita's unused tags; Minecraft Forge duplicate tags | Run consumer checks for filters that are actually built, and reject circular inheritance |
| §4.4: elemental reactions | Add later | Noita and Original Sin 2 | Define a small reaction table only when surface reactions are built |
| §3.15 Rarity | Keep, with separate labels | Grim Dawn's distinct damage groupings | Prevent confusion between item rarity and rare Elite Class Paths |

For later businesses, colonies, and other regions, reuse the same registry and add tags only through its governance process. Do not create separate registries for those systems.

## 6. Open questions for the owner

1. Should every player-visible tag have a required tooltip description and a visibility setting in the registry?
2. Should the allowed spawning biomes of a tree or creature be stored separately from the biome where an individual object stands?
3. Should the registry remain fully flat, with named filter groups added only for the interface?
