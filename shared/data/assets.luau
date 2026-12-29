--!strict
-- The one place asset IDs live (B145, D70). See docs/design/asset-pipeline.md.
-- An empty id means the asset is not uploaded, and callers use their primitive fallback.
-- tools/assets/upload.py fills in ids returned by Open Cloud. Never type a guessed id.
-- Keep each entry in this layout: the uploader rewrites the id line.

export type Entry = {
	kind: string,
	id: string,
	source: string,
	author: string,
	license: string,
	url: string,
	licenseUrl: string,
	edits: string,
}

local assets = {}

assets.LICENSES = { own = true, ["CC0-1.0"] = true } :: { [string]: boolean }

assets.list = {
	img_palette_valewood = {
		kind = "Image",
		id = "98160009284411",
		source = "own",
		author = "System Lands team",
		license = "own",
		url = "https://github.com/systematic-creator/system-lands-rbx/tree/main/tools/assets",
		licenseUrl = "",
		edits = "None",
	},
	mdl_env_tree_oak = {
		kind = "Model",
		id = "119147630988570",
		source = "own",
		author = "System Lands team",
		license = "own",
		url = "https://github.com/systematic-creator/system-lands-rbx/tree/main/tools/assets",
		licenseUrl = "",
		edits = "None",
	},
	mdl_env_tree_pine = {
		kind = "Model",
		id = "139543327940741",
		source = "own",
		author = "System Lands team",
		license = "own",
		url = "https://github.com/systematic-creator/system-lands-rbx/tree/main/tools/assets",
		licenseUrl = "",
		edits = "None",
	},
	mdl_env_bush_berry = {
		kind = "Model",
		id = "121599273253889",
		source = "own",
		author = "System Lands team",
		license = "own",
		url = "https://github.com/systematic-creator/system-lands-rbx/tree/main/tools/assets",
		licenseUrl = "",
		edits = "None",
	},
	mdl_env_rock_large = {
		kind = "Model",
		id = "120482285970200",
		source = "own",
		author = "System Lands team",
		license = "own",
		url = "https://github.com/systematic-creator/system-lands-rbx/tree/main/tools/assets",
		licenseUrl = "",
		edits = "None",
	},
	mdl_env_rock_flat = {
		kind = "Model",
		id = "108203400351286",
		source = "own",
		author = "System Lands team",
		license = "own",
		url = "https://github.com/systematic-creator/system-lands-rbx/tree/main/tools/assets",
		licenseUrl = "",
		edits = "None",
	},
	mdl_env_rock_tall = {
		kind = "Model",
		id = "137352996796509",
		source = "own",
		author = "System Lands team",
		license = "own",
		url = "https://github.com/systematic-creator/system-lands-rbx/tree/main/tools/assets",
		licenseUrl = "",
		edits = "None",
	},
	mdl_prop_crate = {
		kind = "Model",
		id = "96491288391198",
		source = "own",
		author = "System Lands team",
		license = "own",
		url = "https://github.com/systematic-creator/system-lands-rbx/tree/main/tools/assets",
		licenseUrl = "",
		edits = "None",
	},
	mdl_prop_campfire = {
		kind = "Model",
		id = "128580743282669",
		source = "own",
		author = "System Lands team",
		license = "own",
		url = "https://github.com/systematic-creator/system-lands-rbx/tree/main/tools/assets",
		licenseUrl = "",
		edits = "None",
	},
	mdl_prop_house_timber = {
		kind = "Model",
		id = "110821838386321",
		source = "own",
		author = "System Lands team",
		license = "own",
		url = "https://github.com/systematic-creator/system-lands-rbx/tree/main/tools/assets",
		licenseUrl = "",
		edits = "None",
	},
	mdl_prop_wall_timber = {
		kind = "Model",
		id = "78631922213904",
		source = "own",
		author = "System Lands team",
		license = "own",
		url = "https://github.com/systematic-creator/system-lands-rbx/tree/main/tools/assets",
		licenseUrl = "",
		edits = "None",
	},
	mdl_wpn_stone_knife = {
		kind = "Model",
		id = "83381191854072",
		source = "own",
		author = "System Lands team",
		license = "own",
		url = "https://github.com/systematic-creator/system-lands-rbx/tree/main/tools/assets",
		licenseUrl = "",
		edits = "None",
	},
	mdl_wpn_short_sword = {
		kind = "Model",
		id = "119025235578114",
		source = "own",
		author = "System Lands team",
		license = "own",
		url = "https://github.com/systematic-creator/system-lands-rbx/tree/main/tools/assets",
		licenseUrl = "",
		edits = "None",
	},
	mdl_chr_body = {
		kind = "Model",
		id = "121421093734743",
		source = "own",
		author = "System Lands team",
		license = "own",
		url = "https://github.com/systematic-creator/system-lands-rbx/tree/main/tools/assets",
		licenseUrl = "",
		edits = "None",
	},
	mdl_env_q_commontree_1 = {
		kind = "Model",
		id = "",
		source = "Quaternius Ultimate Nature Pack",
		author = "Quaternius",
		license = "CC0-1.0",
		url = "https://opengameart.org/content/low-poly-nature-pack-1",
		licenseUrl = "https://creativecommons.org/publicdomain/zero/1.0/",
		edits = "Candidate from CommonTree_1.fbx; none yet",
	},
	mdl_env_q_pinetree_1 = {
		kind = "Model",
		id = "",
		source = "Quaternius Ultimate Nature Pack",
		author = "Quaternius",
		license = "CC0-1.0",
		url = "https://opengameart.org/content/low-poly-nature-pack-1",
		licenseUrl = "https://creativecommons.org/publicdomain/zero/1.0/",
		edits = "Candidate from PineTree_1.fbx; none yet",
	},
	mdl_env_q_bushberries_1 = {
		kind = "Model",
		id = "",
		source = "Quaternius Ultimate Nature Pack",
		author = "Quaternius",
		license = "CC0-1.0",
		url = "https://opengameart.org/content/low-poly-nature-pack-1",
		licenseUrl = "https://creativecommons.org/publicdomain/zero/1.0/",
		edits = "Candidate from BushBerries_1.fbx; none yet",
	},
	mdl_env_q_rock_moss_1 = {
		kind = "Model",
		id = "",
		source = "Quaternius Ultimate Nature Pack",
		author = "Quaternius",
		license = "CC0-1.0",
		url = "https://opengameart.org/content/low-poly-nature-pack-1",
		licenseUrl = "https://creativecommons.org/publicdomain/zero/1.0/",
		edits = "Candidate from Rock_Moss_1.fbx; none yet",
	},
	mdl_env_q_rock_2 = {
		kind = "Model",
		id = "",
		source = "Quaternius Ultimate Nature Pack",
		author = "Quaternius",
		license = "CC0-1.0",
		url = "https://opengameart.org/content/low-poly-nature-pack-1",
		licenseUrl = "https://creativecommons.org/publicdomain/zero/1.0/",
		edits = "Candidate from Rock_2.fbx; none yet",
	},
	mdl_chr_q_ranger = {
		kind = "Model",
		id = "",
		source = "Quaternius RPG Characters",
		author = "Quaternius",
		license = "CC0-1.0",
		url = "https://opengameart.org/content/lowpoly-rpg-characters",
		licenseUrl = "https://creativecommons.org/publicdomain/zero/1.0/",
		edits = "Candidate from Ranger.fbx; bow removed, arms lowered, split into 15 R15 parts, rescaled",
	},
} :: { [string]: Entry }

-- The uploaded id for a key, or nil when the fallback should be used.
function assets.id(key: string): string?
	local e = assets.list[key]
	if e and string.match(e.id, "^[1-9]%d*$") then
		return e.id
	end
	return nil
end

-- Uses the loaded mesh when there is one and builds the primitive fallback otherwise.
function assets.resolve<T>(key: string, loaded: { [string]: T }, fallback: () -> T): T
	local mesh = if assets.id(key) then loaded[key] else nil
	if mesh ~= nil then
		return mesh
	end
	return fallback()
end

return assets
