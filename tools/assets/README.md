# Asset tools

See [the asset pipeline](../../docs/design/asset-pipeline.md). Tested with Blender 4.2 LTS.

```sh
# Build the procedural batch: FBX, OBJ previews, tiles and triangle counts.
blender -b --python tools/assets/build_batch.py -- /tmp/batch
python3 tools/assets/compose_sheet.py /tmp/batch /tmp/sheet.png   # needs Pillow

# Preview library models and test an R15 conversion.
blender -b --python tools/assets/preview_library.py -- /tmp/lib pack/FBX/PineTree_1.fbx
blender -b --python tools/assets/retarget_r15.py -- pack/FBX/Ranger.fbx pack/Textures/Ranger_Texture.png /tmp/r15 Walk

# Check what an upload would send. Uploads nothing.
python3 tools/assets/upload.py tools/assets/batch1 --keys all --dry-run
```

- `batch1/` holds the files for upload. `batch1.json` lists their triangle counts.
- `r15_layout.json` copies the average build from `shared/core/rigdef.luau`.
- The `upload-assets` workflow does the real upload, only after the owner approves the preview sheet. It uses the `System-lands-publish` key in `ROBLOX_API_KEY`, which the owner confirmed on 2026-12-29 has `asset:read`, `asset:write` and `universe-places:write`.
