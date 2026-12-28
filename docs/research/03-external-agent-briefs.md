# 03 — External Research Agent Briefs

Three self-contained briefs for outside research agents. Each can be copied and pasted on its own. Please return findings as a Markdown report with sources linked, and clearly separate **verified facts** (with source) from **opinion or proposal**. Do not invent numbers.

---

## Brief A — Party-command + direct-control UX and camera feel

**Context.** We are designing *System Lands (RBX)*, a single-player LitRPG built first on Roblox for **mobile (touch) and Xbox (controller)**, PC later. The player commands a party of up to about 6 characters from a high, isometric-style **overhead command camera**, and can **zoom into first- or third-person direct control** of one character. The world is one 3D world seen from both views (not separate 2D and 3D versions). The world streams in cells (32×32 tiles each).

**Research question.** How do games that mix party/squad command with direct character control handle camera, input, selection, and mode switching, and what feels good or bad on controller and touch?

**Games to examine (as available):** *Kenshi*, *SpellForce 3*, *Mount & Blade II: Bannerlord* (command view vs direct control), *Dragon Age: Origins / Inquisition* (tactical camera), *RimWorld* (controller and mobile ports), *Pillars of Eternity*, *Wartales*, *Black & White*-style god views, and any Roblox or mobile games that switch between overhead and third-person views.

**Please answer:**
1. How does each game switch between command view and direct control (button, zoom threshold, selection)? How long does the transition take, and does it keep orientation/context?
2. Camera parameters that matter: pitch angle range, zoom range, rotation, follow behaviour, collision avoidance when zooming to ground level.
3. Selection and orders: how are characters selected (tap, drag box, radial menu, party bar), how are orders queued, and how does this work on a controller without a mouse?
4. Touch specifics: gesture conflicts (camera pan vs selection vs orders), minimum touch target sizes, thumb reach on phones.
5. Controller specifics: cursor vs snap selection, radial menus, button economy when the same buttons serve command and direct control.
6. Pausing or slowing time while giving orders: who does it, and how does it feel?
7. Common complaints from players and reviewers about these camera/control schemes.
8. Readability: how games keep units, resources, and interactables readable from overhead while still looking good at ground level.

**Deliverable.** A report with: a comparison table per game; 8–12 concrete UX recommendations for our overhead ↔ direct-control switch on touch and Xbox controller; a list of pitfalls; sources.

---

## Brief B — LitRPG progression pacing and economy curves

**Context.** Our progression system uses **Paths** as the umbrella layer. A Path is a Tier track that earns steps from relevant actions while equipped in a limited slot (proposal: 4 shared slots + 1 dedicated Class Path slot). Unequipping a Path loses only progress inside its current unfinished Tier (it becomes Dormant). Rewards are permanent and include choices. **Class Paths** and **Profession Paths** are categories of Paths; classes and professions still exist. Characters have 11 stats (STR, DEX, CON, WIS, INT, END, CHA, Vitality, Agility, Reflex, Willpower) and action-based proficiencies. There is no generic character level. Current draft: Basic Paths have 5 Tiers (150 steps total), Advanced 5 Tiers (400), Elite 3 Tiers (600); early Tiers give small perks or +1 stat, completion gives Unallocated Stat Points and unlocks.

**Research question.** How do well-regarded progression RPGs and LitRPG systems pace rewards so that early game does not inflate stats, mid game keeps builds diverse, and late game rewards Path synergies?

**Sources to consider:** LitRPG/progression fantasy systems (for example *Gifted*, *The Legend of Randidly Ghosthound*, *Defiance of the Fall*, *He Who Fights with Monsters*, *Path of Exile*'s passive tree as a game reference), plus game progression design talks and postmortems on skill trees, reward pacing, and build diversity.

**Please answer:**
1. Early game: what share of early power typically comes from stats vs skills/perks in well-paced systems? Examples of early stat inflation and how it was fixed.
2. Pacing curves: how many meaningful unlocks per hour of play feel good early, mid, and late? Any published or well-argued targets.
3. Mid game: what keeps build diversity (opportunity costs, sidegrades, respec rules, slot limits)?
4. Late game: how do systems reward combining several progression tracks (synergies, set bonuses, capstones) without creating one dominant build?
5. Limited-slot systems: how do games handle swapping costs so players experiment without exploiting?
6. Choice rewards: how many options are ideal, and how do games avoid choice paralysis, especially on small screens or controllers?
7. Economy: how do crafting/profession progression and combat progression stay balanced against each other?

**Deliverable.** A report with findings per question, a proposed pacing table (unlocks and reward sizes across early/mid/late) clearly marked as a proposal, risks, and sources.

---

## Brief C — Stylized low-poly / primitive 3D Valewood art direction on Roblox

**Context.** *System Lands (RBX)* is set in **Valewood**, a starter forest region on a rediscovered frontier continent, with rivers, fords, roads, ruins of the ancient Lost Concord, small settlements, and anomalies. The earlier 2D prototype used grounded, readable art: characters read as people, resource nodes and stations read as physical objects, and terrain is a continuous material field rather than a grid of tiles. The new game is 3D and must be **readable both from a high isometric-style overhead camera and from first/third-person ground level**, on **phones** and **Xbox**, within Roblox performance limits (part counts, lighting, transparency).

**Research question.** What art direction and technical practices make stylized low-poly or primitive-built 3D environments readable from both overhead and ground-level cameras on mobile Roblox?

**Please look at:** Roblox stylized/low-poly experiences and showcases, Roblox documentation on performance (part counts, streaming, lighting modes, mobile quality levels), and stylized 3D games known for readability from top-down and third-person views (for example *Monument Valley*-like clarity, *The Legend of Zelda* stylized titles, low-poly survival games).

**Please answer:**
1. Silhouette, colour, and value rules that keep objects readable from overhead and at ground level.
2. Palette guidance for a temperate forest (Valewood): ground, foliage, water, paths, built structures, interactables.
3. How to mark interactables, resource nodes, selection, and party members without clutter (outlines, highlights, ground rings), and how these read on a small phone screen.
4. Scale and proportion: character-to-tree-to-building ratios that read well from both views.
5. Roblox performance budgets relevant to mobile: suggested part counts per streamed area, lighting choices, transparency limits, mesh vs primitive trade-offs.
6. Camera-dependent detail: what detail matters overhead vs at ground level, and how to avoid noise when zoomed out.
7. Consistency rules across regions so separately built areas match.

**Deliverable.** A short art direction guide (1–3 pages) with a proposed palette, readability checklist for both camera views, mobile performance budget suggestions with sources, and reference links or images.

---

## Where to return results

Return each report as Markdown. Findings will be reviewed and folded into the design docs after owner sign-off. These briefs do not authorize writing game code.
