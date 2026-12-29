# Art and asset pipeline

How System Lands makes or sources, reviews, uploads and uses meshes and animations. This follows owner decisions 69 and 70 (2026-12-29) in [vision §5](../vision.md) and [first-loop spec §3.20](first-loop-spec.md#320-presentation-and-audio). The budgets below are starting defaults to tune after measuring on a phone.

## 1. Style guide

The direction builds on [R08 Valewood art direction](../research/08-valewood-art-direction.md).

- **Low-poly and stylized.** Chunky, faceted forms with flat shading. Silhouettes must read from the overhead camera first and still hold up in third and first person.
- **Believable proportions with a slight exaggeration.** Characters have a slightly large head and hands and sturdy limbs. Weapons and tools are a little oversized so they read from above.
- **Flat colour.** Environment and props share one small palette texture. Each face maps to a single swatch. Use two or three tones per material instead of painted detail.
- **Palette.** Muted, grounded colours from R08: deep and mid greens for foliage, grey-brown bark, warm timber and thatch, cool grey stone. Saturated accents are kept for things the player can use, such as berries. Violet glow is only for anomalies.
- **Characters are tinted in game.** Body part meshes carry no texture, so skin and outfit colours from character creation apply directly.
- **Materials.** Prefer built-in Roblox materials, which cost far less memory than custom textures. SurfaceAppearance is for a few hero assets only.
- **Lighting.** Decision 69 names Future lighting. Roblox has since replaced `Lighting.Technology` with `LightingStyle` and `PrioritizeLightingQuality`. The lighting pass uses those successors, set in the place file, and checks the cost on a phone.
- **Outlines and post effects.** Outlines (Highlight) mark only the selected member and the current target, at most 4 at once on a phone. Post effects are limited to a light colour correction and, on Xbox, mild bloom. No depth of field or blur on phones.
- **Content.** 13+, non-graphic and alcohol-free. No gore on weapons or props.

## 2. Budgets for phones

An Android playtest showed about 941 of 1,000 MB in use. That reading covered the whole Roblox app, but it leaves little headroom, so these budgets are deliberately tight. They sit inside the scene limits in spec §5.4 (under 1,000 draw calls and under 1M triangles).

| Asset class | Triangles, at most | MeshParts, at most |
| --- | --- | --- |
| Small prop or rock | 300 | 1 |
| Weapon or tool | 300 | 1 |
| Bush | 400 | 1 |
| Tree | 800 | 1 |
| Building piece or small house | 1,500 | 2 |
| One character body part | 250 | 1 |
| Whole character (15 parts) | 2,500 | 15 |

- **Textures.** One shared palette of 256×256 or less. Any other texture is 512×512 or less, and 1,024×1,024 only for a hero asset with a stated reason. All custom textures loaded at once stay under about 32 MB of memory.
- **Scene target.** Aim for under 300,000 visible triangles on a phone.
- **Reuse.** Repeat the same mesh so Roblox can instance it. Vary rotation and scale instead of making near-copies.
- **Collision.** The core owns movement, so decorative meshes have collision, touch and query off. Canopies that fade for the camera keep query on.
- **Rigs.** Client rigs are pooled. Distant rigs update their pose less often or hold still. Small parts cast no shadows.

## 3. Naming

Keys are lowercase `<kind>_<group>_<name>` and never change once used.

| Prefix | Meaning | Example |
| --- | --- | --- |
| `mdl_env_` | Trees, plants, rocks | `mdl_env_tree_pine` |
| `mdl_prop_` | Props and building pieces | `mdl_prop_crate` |
| `mdl_wpn_` | Weapons and tools | `mdl_wpn_short_sword` |
| `mdl_chr_` | Character body parts | `mdl_chr_body` |
| `img_` | Textures | `img_palette_valewood` |
| `anim_` | Animations | `anim_walk` |

Files use the key as their name (`mdl_prop_crate.fbx`). The Roblox display name is `SL <key>`. Inside a character model, each mesh is named exactly as its R15 part, such as `LeftUpperArm`.

## 4. Making assets

- Generators live in `tools/assets/` and run in headless Blender. They are seeded, so the same scripts give the same meshes.
- One Blender unit is one stud. Props stand on the origin. Characters face forward (-Z in Roblox).
- Each asset is exported as FBX for upload and OBJ for inspection. The run also writes triangle counts and a PNG preview sheet.
- Git keeps the scripts and the small upload files, each under 1 MB. OBJ previews and full-size preview sheets stay out of git.
- **Review gate.** The owner looks at the preview sheet before anything in a batch is uploaded or used in the game.
- **batch1:** the owner approved the batch1 preview sheet as the current art direction on 2026-12-29. Uploading remains a separate step.
- Commands are in `tools/assets/README.md`.

### Sources and licenses

On 2026-12-29 the owner widened the pipeline to free public-domain libraries.

- **Allowed:** our own Blender work, and CC0 1.0 assets from libraries such as Quaternius (low-poly stylized models, rigged characters with animations) and Kenney.
- **Not allowed:** anything else, including CC-BY, editorial or custom "free" licenses. Some Quaternius kits now use the Quaternius Asset License (QAL) instead of CC0, so the author's name alone is not enough.
- **Verify each pack before use.** Open that pack's own page and confirm it says CC0, and check the license file in the download when there is one. Record the page link. Prefer the author's own uploads.
- **Record for every asset:** source, author, license, source URL, license link and the edits we made. These live in the manifest.
- Library assets follow the same style, budgets and review gate. Reduce or reject models that are over budget.
- Downloaded packs stay out of git. Only the prepared files for an approved batch are committed.
- `tools/assets/retarget_r15.py` converts a rigged Quaternius character into the 15 rigid R15 parts and transfers an animation onto them.

## 5. Uploading

The `upload-assets` GitHub Actions workflow runs only when started by hand. It uploads through the [Open Cloud Assets API](https://create.roblox.com/docs/cloud/guides/usage-assets): `POST https://apis.roblox.com/assets/v1/assets`, then polls `GET /assets/v1/operations/{id}`.

- **Owner.** Assets belong to the Roblox user `systemic_creator` (ID 12118687553, from the public users API). The experience must belong to the same account for the server to load them.
- **Key.** The repo secret `ROBLOX_API_KEY` holds the `System-lands-publish` key. On 2026-12-29 the owner confirmed it has `asset:read` and `asset:write` (not restricted by creator, no IP restriction) plus `universe-places:write`. Because that key can write assets broadly, the workflow runs only from `main`.

Supported types, from the Roblox guide checked on 2026-12-29. The limit is one asset and 20 MB per call.

| Type | Formats | How we use it |
| --- | --- | --- |
| Model | `.fbx`, `.gltf`, `.glb`, `.rbxm`, `.rbxmx` | Our FBX files. Roblox returns a Model holding one or more MeshParts, uploaded as a package. |
| Image | `.png`, `.jpeg`, `.bmp`, `.tga` | Textures. The returned ID works directly in texture properties. |
| Decal | same as Image | Not used. A Decal upload creates a separate image, and scripts need that image's ID. |
| Mesh | Roblox mesh data only | Not used. Only content downloaded from Roblox's asset delivery is accepted. |
| Animation | `.rbxm`, `.rbxmx` | Supported for later. Roblox warns that files edited outside Studio might not upload or work. |

Audio and Video are also supported by the API but are outside this pipeline.

The workflow defaults to a dry run. A real upload needs the approval box ticked.

After uploading, the workflow writes the returned IDs into the manifest on a new branch and opens a pull request. That pull request is merged like any other. If the repository does not let GitHub Actions create pull requests, the branch is still pushed and the run summary links to it so the pull request can be opened by hand.

## 6. Moderation

Every upload is moderated. The state is `Reviewing`, `Approved` or `Rejected`.

- The workflow waits a few minutes for moderation. Only `Approved` assets go into the manifest.
- An asset still `Reviewing` is left out of the manifest, so the game keeps its fallback. Its ID is listed in the run summary and can be added in a later pull request once approved.
- A `Rejected` asset is never used and is not uploaded again unchanged. Fix the cause first.

## 7. The manifest

`shared/data/assets.luau` is the only place asset IDs are stored. Each entry has a stable key, the Roblox type, an ID, and its provenance: `source`, `author`, `license`, `url`, `licenseUrl` and `edits`. Our own work uses the license `own`. An empty ID means "not uploaded". IDs come only from an upload result and are never typed from guesswork. Code elsewhere refers to assets by key.

## 8. Fallback rule

Every use of a mesh must have a primitive fallback.

- If the ID is empty or invalid, or the mesh fails to load or is still loading, draw the primitive version.
- Loading never blocks starting or loading a world.
- A Model ID is not a mesh ID. The server loads each Model once with `InsertService:LoadAsset`, strips anything unexpected, and keeps a template for reuse. The loader sets each mesh's size and checks its facing, so import scale differences do not matter.
- Fallbacks keep the same footprint, pivot and gameplay meaning. Swapping between mesh and fallback changes looks only.
- Animations follow the same rule: with no uploaded animation, or if it fails, the code-driven clip plays.

## 9. Rig and animation

- Characters use the 15 standard R15 parts and Motor6D joints (`Root`, `Waist`, `Neck`, and the shoulders, elbows, wrists, hips, knees and ankles) under an invisible `HumanoidRootPart`.
- Body meshes are rigid pieces, one per R15 part, sized to the same layout. This keeps them cheap and avoids skinning.
- Clips are keyframe tables in `shared/data/clips.luau`. The client applies them to `Motor6D.Transform`.
- Gameplay asks for a clip by name. If `anim_<clip>` has an ID, an Animator plays that asset instead. Hit timing always comes from the core.
