# 08 — Stylized low-poly / primitive 3D Valewood art direction on Roblox

**Target file:** `docs/research/08-valewood-art-direction.md`
**Scope:** System Lands (RBX) only. Research only; no game assets or code.
**Status:** A short art direction guide with proposals for lead review. Nothing here is canon until the owner signs off.

**How to read this report.** **Verified facts** carry source links. **Opinion / proposal** is our direction. Palette values below are **proposals**, not measurements. Roblox publishes no official part-count budget for mobile, so performance guidance is given as practices and measurement methods, plus one documented example.

**Inherited rules** ([05 — Original System Lands audit §5](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md)): readability priority characters > interaction affordances > resource nodes, structures, and roadblocks > traversability and routes > terrain boundaries > decoration; no decorative look-alikes of harvestable or blocking objects; four distinct traversability reads (road with verge, bridge, ford, blocked water); palette limits from 2D measurements (luminance 5th percentile ≥ 0.09, 95th percentile ≤ 0.78, median saturation 0.45–0.58) to be translated into 3D; ground is a continuous material field; placement follows terrain at the contact point.

---

## 1. Direction in one paragraph (proposal)

Valewood is a grounded, readable temperate forest built from simple, solid forms: faceted trunks and canopies, chunky rocks, plank-and-log structures, and weathered Lost Concord stone. Forms are simplified but proportions stay believable, so characters read as people from overhead and up close. Colour is restrained and earthy, with a small set of accent colours reserved for interactables, party identity, and anomalies. Detail lives in silhouette and value, not texture noise, so the scene stays calm when zoomed out and still holds up at ground level.

---

## 2. Verified facts that shape the direction

**Art references**
- *Monument Valley*: levels are first built as a playable "white box" version, user-tested until players can reliably solve them, and only then given an art pass with details and colour; palettes came from freeform tweaking rather than a formal plan ([Architizer interview with Ken Wong](https://architizer.com/blog/practice/materials/an-interview-with-ken-wong-of-monument-valley/)).
- *The Legend of Zelda: Breath of the Wild*: the art director described a painterly style combining realism with playability, and an "intentional contraction of reality" (for example, a cut tree immediately becomes firewood) as visual shorthand ([TweakTown summary of the art book interview](https://www.tweaktown.com/news/63954/legend-zelda-breath-wild-art-style-explained/index.html)).

**Roblox performance**
- Draw calls have significant overhead; identical meshes with the same texture characteristics are collapsed into one draw call by instancing ([Improve performance](https://create.roblox.com/docs/performance-optimization/improve)).
- Decals, textures, and particles do not batch well and add draw calls ([Improve performance](https://create.roblox.com/docs/performance-optimization/improve)).
- Partial transparency on overlapping objects causes transparency overdraw; avoid transparency values other than 0 and 1 where possible ([Design for performance](https://create.roblox.com/docs/performance-optimization/design); [Optimize your game](https://create.roblox.com/docs/tutorials/curriculums/environmental-art/optimize-your-experience)).
- Shadow handling is expensive; shadows degrade with quality level and are disabled below quality level 4 ([Improve performance](https://create.roblox.com/docs/performance-optimization/improve)).
- Even at the lowest quality level, draw distance is at least 500 studs; terrain water stays transparent at all quality levels ([Design for performance](https://create.roblox.com/docs/performance-optimization/design)).
- Built-in materials use far less memory than custom textures ([Design for performance](https://create.roblox.com/docs/performance-optimization/design)).
- Instance streaming is the highest-impact mechanism for client memory; `StreamingMinRadius` default of 64 is recommended ([Streaming](https://create.roblox.com/docs/workspace/streaming); [Improve performance](https://create.roblox.com/docs/performance-optimization/improve)).
- Models can use SLIM level of detail at distance when streaming is enabled ([Improve performance](https://create.roblox.com/docs/performance-optimization/improve)).
- The design-for-performance page gives an **example** of a team deciding to stay below 1,000 draw calls and 1,000,000 triangles on its baseline device; it is an example of finding a device limit, not an official budget ([Design for performance](https://create.roblox.com/docs/performance-optimization/design)).
- The Studio device emulator is not accurate for memory use ([Design for performance](https://create.roblox.com/docs/performance-optimization/design)).
- `LightingStyle` Realistic gives the most advanced lighting and shadows; Soft gives a flatter, retro look ([Lighting](https://create.roblox.com/docs/environment/lighting)). `PrioritizeLightingQuality` chooses whether lighting quality or view distance scales down first ([Lighting](https://create.roblox.com/docs/environment/lighting)).
- `Highlight`: outline plus interior overlay; `AlwaysOnTop` shows through occluders, `Occluded` hides behind objects; at most 255 highlights display at once; the first highlight costs up to 1 ms of GPU time on mobile; on mobile, cost grows with screen coverage; adding or removing highlights can cause spikes, while changing properties is lightweight ([Highlighting objects](https://create.roblox.com/docs/effects/highlighting)).

---

## 3. Answers to the research questions

### Q1. Silhouette, colour, and value rules

**Opinion / proposal**
- **Silhouette first.** Every gameplay object should be recognisable by outline alone from overhead and from ground level. Test assets as flat dark shapes.
- **One dominant shape per category:** trees = vertical trunk + canopy mass; rocks = low angular lumps; bushes = rounded clusters; structures = straight-edged boxes and pitched roofs. Do not let decoration borrow these shapes if it changes meaning (interaction-first dressing).
- **Value separation:** keep characters lighter or more saturated than the ground beneath them; keep the ground in a middle value band so both dark and light objects stand out. Translate the inherited 2D luminance limits into 3D by checking screenshots in grayscale from both cameras.
- **Saturation budget:** reserve the highest saturation for interactables, party markers, and anomalies; keep foliage and ground moderately saturated.
- **Contact:** every object shows a clear ground contact (slightly darker base, or contact shadow) so overhead views reveal position, not just canopy.

### Q2. Palette guidance for Valewood (proposal)

Proposed palette, as starting points to tune. Hex values are suggestions, not measurements.

| Role | Proposed colours | Notes |
| --- | --- | --- |
| Ground: forest floor | muted olive-brown `#6B6A45`, moss green `#5E7040` | Continuous material field; soft large-scale variation only |
| Ground: road with verge | warm packed earth `#9A7B52`, verge slightly greener | Road reads lighter and warmer than forest floor |
| Foliage: canopy | deep green `#3F5A34`, mid green `#56753E`, yellow-green accent `#7C8F45` | Two or three greens per species; avoid neon |
| Bark and wood | grey-brown `#6A5643`, cut wood `#B08A5A` | Cut faces lighter to show harvested state |
| Stone | cool grey `#7D7F7A`, Lost Concord stone `#8C8A80` with pale carved accents | Ruins slightly cooler and lighter than natural rock |
| Water: blocked | deep blue-green `#2F5D66` | Darker, reads as deep |
| Water: ford (wet) | shallow teal `#5E8C86` with visible stones | Lighter and broken by stones, distinct from blocked water |
| Bridge | plank brown `#8A6844` with darker rails | Straight edges, man-made read |
| Built structures | timber `#7A5A3C`, thatch `#A89058`, canvas `#B9AE8E` | Warm and man-made against cool greens |
| Interactables / resource nodes | small warm accent, e.g. berry red `#A8433A`, fiber tan `#C2B280` | Accent only on the harvestable part |
| Party / selection | clear blue `#3E7CB1` ring; hostile accent kept separate | Must differ from resource accents |
| Anomalies | unusual hue, e.g. violet `#7A5AA6` glow used sparingly | Only for anomalies, never decoration |

Rules (proposal):
- Keep the four traversability reads distinct by **value and texture**, not only hue: road (lighter, warm, edged by verge), bridge (straight planks, rails), ford (lighter wet teal with stones), blocked water (darker, smooth).
- Appearance follows world state: stumps and root scars after felling, lighter cut faces, excavation pits.
- Check the palette in grayscale and at the lowest graphics quality.

### Q3. Marking interactables, resource nodes, selection, and party members

**Verified facts**
- `Highlight` is intended for showing important or interactable objects, distant objects through closer ones, and the position and status of other characters; `AlwaysOnTop` keeps it visible through occluders ([Highlighting objects](https://create.roblox.com/docs/effects/highlighting)).
- Limits and costs as listed in section 2.

**Opinion / proposal**
- **Default state:** interactables are readable by shape and accent colour alone, with no outline.
- **Focus state** (hover on PC later, reticle snap on Xbox, tap candidate on touch): outline only, no fill, so the object keeps its own colours.
- **Selection:** ground ring under party members; selected members get a brighter ring. Rings read from overhead and at ground level and cost little.
- **Occluded party members** under canopy: use `AlwaysOnTop` outline or a small marker above the head only while occluded.
- **Pool highlights:** keep a small fixed set of Highlight instances and move their `Adornee`, instead of creating and destroying them, to avoid rebuild spikes.
- **Phone size:** outlines should be thick enough to see at arm's length; rings should be larger than the character footprint.

### Q4. Scale and proportion

**Verified facts**
- The original phone view showed about 14–18 tiles across by default, 8–10 zoomed in, and 24–28 zoomed out; an actor occupies 1 tile; the audit gives no Roblox stud size ([05 §4](https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md)).

**Opinion / proposal**
- Pick a tile-to-stud size first (04 assumes 4 studs per tile as an assumption to confirm) and lock a character height relative to it.
- From overhead, a character should occupy enough pixels to read facing and carried load at default zoom; if not, enlarge characters slightly (stylised proportion) rather than adding detail.
- Trees: canopy should be clearly wider than a character but not so wide that a few trees hide the party; use canopy fade in overhead view.
- Buildings: doorways and roofs sized so a character reads against them at ground level; roofs can fade or hide in overhead view.
- Keep proportions consistent: one scale sheet with character, tree, rock, bush, door, bridge, and ford side by side, checked from both cameras.

### Q5. Roblox performance budgets relevant to mobile

**Verified facts:** see section 2. Roblox does not publish a fixed mobile part-count budget.

**Opinion / proposal**
- **Measure, don't guess:** choose a baseline Android phone, profile a worst-case view (overhead, zoomed out, party of 6, settlement edge) with Render stats and the Developer Console on the real device, and set internal budgets from that.
- **Parts per streamed area:** set a target per 3×3 cell window after measurement; prefer fewer, larger, repeated meshes over many small parts.
- **Reuse meshes** so instancing applies; store shared assets as packages to avoid duplicate IDs.
- **Lighting:** start with Soft or a restrained Realistic setup; disable `CastShadow` on small foliage and clutter; keep local lights few.
- **Transparency:** avoid semi-transparent leaf cards stacked in depth; use opaque faceted canopy shapes. Water transparency is engine-managed but still costs overdraw when layered with other transparency.
- **Mesh vs primitive:** primitives are fine for blockout and simple props; low-poly meshes give better silhouettes for trees, rocks, and characters at similar or lower part counts. Use box collision for decorative meshes.
- **LOD:** consider SLIM for distant large models once streaming is enabled.

### Q6. Camera-dependent detail

**Opinion / proposal**
- **Overhead:** large shapes, value grouping, routes, and state changes matter; small surface detail becomes noise. Avoid high-frequency texture patterns on the ground.
- **Ground level:** silhouettes, contact points, and a few readable material changes matter; keep eye-level surfaces simple but not empty.
- **Avoid noise when zoomed out:** no independent per-tile random variation; use broad, low-contrast variation; limit small props per area; keep decoration lowest in the readability order.
- **Canopies:** fade or dither canopies above the party in overhead view; keep them solid at ground level.

### Q7. Consistency across regions

**Opinion / proposal**
- One **style sheet**: palette roles, value bands, silhouette vocabulary, scale sheet, material list, and highlight/ring rules.
- One **asset library** of shared base meshes (trunks, rocks, planks) recoloured per region within limits.
- **Region accents** change a small set of colours (for example foliage hue shift), never the gameplay accent colours for interactables, party, and hostiles.
- Review each new cell from both cameras, in grayscale, on the baseline phone and on Xbox, before accepting it.

---

## 4. Readability checklist

**Both views**
- [ ] Characters are the most readable elements on screen.
- [ ] Interactables are recognisable by silhouette without outlines.
- [ ] No decorative look-alike of a harvestable or blocking object.
- [ ] Road with verge, bridge, ford, and blocked water are distinguishable in grayscale.
- [ ] Harvested or changed objects show their new state.
- [ ] Objects sit on the terrain at their contact point.

**Overhead**
- [ ] Party members visible under canopy (fade or marker).
- [ ] Selection rings visible at default and far zoom.
- [ ] Ground reads as a continuous field, no tile diamonds or broad transition bands.
- [ ] Queued orders and routes visible without covering characters.

**Ground level (first/third person)**
- [ ] Interactables readable at eye level by shape and accent.
- [ ] Doorways, bridges, and fords readable when approached.
- [ ] Camera not blocked by clutter; occluders fade where needed.

**Devices**
- [ ] Checked on a baseline Android phone and on Xbox, at lowest and highest quality.
- [ ] Highlight count well under 255 and pooled.

---

## 5. Reference links and images

Reference links are listed in Sources. Images are not embedded; the linked Roblox pages include example images for highlights, lighting styles, and transparency overdraw.

---

## 6. Sources

- System Lands (RBX) 05 — Original System Lands audit: https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/05-original-system-lands-audit.md
- System Lands (RBX) 04 — Roblox technical research: https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/research/04-roblox-camera-controls-streaming.md
- System Lands (RBX) vision: https://github.com/systematic-creator/system-lands-rbx/blob/main/docs/vision.md
- Architizer, interview with Ken Wong (Monument Valley): https://architizer.com/blog/practice/materials/an-interview-with-ken-wong-of-monument-valley/
- TweakTown, Breath of the Wild art-style explained: https://www.tweaktown.com/news/63954/legend-zelda-breath-wild-art-style-explained/index.html
- Roblox Creator Docs, Improve performance: https://create.roblox.com/docs/performance-optimization/improve
- Roblox Creator Docs, Design for performance: https://create.roblox.com/docs/performance-optimization/design
- Roblox Creator Docs, Optimize your game (environmental art): https://create.roblox.com/docs/tutorials/curriculums/environmental-art/optimize-your-experience
- Roblox Creator Docs, Lighting: https://create.roblox.com/docs/environment/lighting
- Roblox Creator Docs, Highlighting objects: https://create.roblox.com/docs/effects/highlighting
- Roblox Creator Docs, Instance streaming: https://create.roblox.com/docs/workspace/streaming
