--!strict
-- Character creation (B077, spec 3.4, D68): name, a few looks and the starting stat points.
-- Looks are cosmetic. Commands carry them as short digit strings.

local data = require("../data/stats")
local stats = require("./stats")

export type Look = { [string]: string }
export type Draft = { name: string, look: Look, alloc: stats.Block, trait: string? }
export type Block = { w: number, h: number, d: number, x: number, y: number, z: number, c: { number } }

local creation: any = {}

creation.DEFAULT_NAME = "Lost Wanderer"
creation.NAME_MAX = 20
-- Ready-made names need no typing and no text filtering.
creation.NAMES = {
	"Lost Wanderer",
	"Ash",
	"Rowan",
	"Wren",
	"Juniper",
	"Kestrel",
	"Marlow",
	"Sorrel",
	"Briar",
	"Ember",
	"Linden",
	"Tamsin",
}
creation.SPREADS = { "Fighter", "Caster", "Scout" }

local function col(id: string, name: string, r: number, g: number, b: number): any
	return { id = id, name = name, c = { r, g, b } }
end
local CLOTH = {
	col("blue", "Blue", 60, 110, 200),
	col("green", "Green", 70, 125, 70),
	col("red", "Red", 165, 60, 55),
	col("brown", "Brown", 120, 85, 55),
	col("grey", "Grey", 105, 110, 120),
	col("cream", "Cream", 215, 200, 165),
	col("dark", "Charcoal", 50, 52, 60),
}

-- Each list holds at most 9 options, so one digit encodes a choice.
creation.PICKS = {
	{
		id = "skin",
		label = "Skin tone",
		default = "light",
		options = {
			col("fair", "Fair", 245, 215, 190),
			col("light", "Light", 225, 190, 150),
			col("tan", "Tan", 195, 150, 110),
			col("brown", "Brown", 145, 100, 70),
			col("deep", "Deep", 95, 65, 48),
		},
	},
	{
		id = "hair",
		label = "Hair or headwear",
		default = "short",
		options = {
			{ id = "short", name = "Short hair" },
			{ id = "long", name = "Long hair" },
			{ id = "bun", name = "Top knot" },
			{ id = "none", name = "No hair" },
			{ id = "cap", name = "Cap" },
			{ id = "hood", name = "Hood" },
		},
	},
	{
		id = "tint",
		label = "Hair or headwear colour",
		default = "brown",
		options = {
			col("black", "Black", 35, 30, 30),
			col("brown", "Brown", 95, 62, 40),
			col("red", "Auburn", 150, 70, 35),
			col("blond", "Blond", 215, 180, 105),
			col("grey", "Grey", 170, 170, 170),
			col("green", "Moss green", 80, 110, 70),
		},
	},
	{ id = "top", label = "Top colour", default = "blue", options = CLOTH },
	{ id = "bottom", label = "Bottom colour", default = "brown", options = CLOTH },
	{
		id = "build",
		label = "Build",
		default = "average",
		options = {
			{ id = "average", name = "Average", wide = 2, tall = 3.4 },
			{ id = "slight", name = "Slight", wide = 1.7, tall = 3.1 },
			{ id = "tall", name = "Tall", wide = 2, tall = 3.9 },
			{ id = "broad", name = "Broad", wide = 2.5, tall = 3.4 },
		},
	},
}

local function indexOf(pick: any, id: any): number?
	for i, o in pick.options do
		if o.id == id then
			return i
		end
	end
	return nil
end

function creation.option(pick: any, look: Look): any
	return pick.options[indexOf(pick, look[pick.id]) or indexOf(pick, pick.default) or 1]
end

function creation.default(): Draft
	local look = {}
	for _, p in creation.PICKS do
		look[p.id] = p.default
	end
	return { name = creation.DEFAULT_NAME, look = look, alloc = {} }
end

function creation.cycle(look: Look, pick: any, d: number)
	local i = indexOf(pick, look[pick.id]) or 1
	look[pick.id] = pick.options[(i - 1 + d) % #pick.options + 1].id
end

-- Adds or removes one point, staying inside the budget.
function creation.adjust(alloc: stats.Block, id: string, d: number): boolean
	local v = (alloc[id] or 0) + d
	local left = stats.allocate(alloc) or 0
	if v < 0 or v > data.freeCap or (d > 0 and left < d) then
		return false
	end
	if v == 0 then
		alloc[id] = nil
	else
		alloc[id] = v
	end
	return true
end

-- roll(n) returns an integer from 1 to n.
function creation.randomize(draft: Draft, roll: (number) -> number)
	for _, p in creation.PICKS do
		draft.look[p.id] = p.options[roll(#p.options)].id
	end
	local alloc = {}
	local left = data.freePoints
	while left > 0 do
		if creation.adjust(alloc, data.order[roll(#data.order)], 1) then
			left -= 1
		end
	end
	draft.alloc = alloc
end

-- Trims a name. Returns nil and a reason when it can't be used.
function creation.cleanName(text: any): (string?, string?)
	if type(text) ~= "string" then
		return nil, "Choose a name"
	end
	local name = string.gsub(string.gsub(text, "^%s+", ""), "%s+$", "")
	name = string.gsub(name, "%s+", " ")
	if #name < 2 or #name > creation.NAME_MAX then
		return nil, "Names need 2 to 20 letters"
	elseif not string.match(name, "^[%a][%a '%-]*$") then
		return nil, "Use only letters, spaces, ' and -"
	end
	return name, nil
end

function creation.isPreset(name: string): boolean
	return table.find(creation.NAMES, name) ~= nil
end

function creation.encode(draft: Draft, slot: number, replace: string?, preset: string?): any
	local look, points = {}, {}
	for i, p in creation.PICKS do
		look[i] = tostring(indexOf(p, draft.look[p.id]) or indexOf(p, p.default))
	end
	for i, id in data.order do
		points[i] = tostring(draft.alloc[id] or 0)
	end
	return {
		type = "CreateWorld",
		slot = slot,
		replace = replace,
		preset = preset,
		name = draft.name,
		look = table.concat(look),
		stats = table.concat(points),
	}
end

local function digits(s: any, count: number): { number }?
	if type(s) ~= "string" or #s ~= count or not string.match(s, "^%d+$") then
		return nil
	end
	local out = {}
	for i = 1, count do
		out[i] = tonumber(string.sub(s, i, i)) :: number
	end
	return out
end

-- Hook for traits (B142, after M1). A later version sets creation.traits to
-- { check = function(id): (boolean, string?) end, apply = function(record, id) end }
-- and adds a "trait" field to CreateWorld. Until then no trait is accepted.
creation.traits = nil :: any

-- Server side: validates a CreateWorld command.
function creation.decode(cmd: any): (Draft?, string?)
	local draft = creation.default()
	if cmd.name ~= nil then
		local name, why = creation.cleanName(cmd.name)
		if not name then
			return nil, why
		end
		draft.name = name
	end
	if cmd.look ~= nil then
		local list = digits(cmd.look, #creation.PICKS)
		if not list then
			return nil, "Invalid appearance"
		end
		for i, p in creation.PICKS do
			local o = p.options[list[i]]
			if not o then
				return nil, "Invalid appearance"
			end
			draft.look[p.id] = o.id
		end
	end
	if cmd.stats ~= nil then
		local list = digits(cmd.stats, #data.order)
		if not list then
			return nil, "Invalid points"
		end
		for i, id in data.order do
			if list[i] > 0 then
				draft.alloc[id] = list[i]
			end
		end
		local left, why = stats.allocate(draft.alloc)
		if not left then
			return nil, why
		end
	end
	if cmd.trait ~= nil then
		if not creation.traits then
			return nil, "Traits aren't available yet"
		end
		local ok, why = creation.traits.check(cmd.trait)
		if not ok then
			return nil, why
		end
		draft.trait = cmd.trait
	end
	return draft, nil
end

-- Writes the character into a fresh world, before its systems are set up.
function creation.apply(st: any, draft: Draft)
	local w = st.extra.world
	local m = st.party.members[1]
	local left = assert(stats.allocate(draft.alloc), "invalid allocation")
	m.name = draft.name
	local c: any = {
		kind = "player",
		name = draft.name,
		stats = stats.effective(stats.base(), draft.alloc),
		usp = if left > 0 then left else nil,
		look = table.clone(draft.look),
	}
	if draft.trait and creation.traits then
		creation.traits.apply(c, draft.trait)
	end
	w.base.characters[m.id] = c
end

-- Sends saved looks to the client. Unknown IDs fall back to the default.
function creation.install(st: any)
	local looks: { [string]: Look } = {}
	local any = false
	for id, c in st.extra.world.base.characters do
		if type(c.look) == "table" then
			local look = {}
			for _, p in creation.PICKS do
				look[p.id] = creation.option(p, c.look).id
			end
			looks[id] = look
			any = true
		end
	end
	if any then
		st.snapshotParts.looks = function()
			return looks
		end
	end
end

-- The block figure, in studs from the ground, facing -z. The first block is the torso.
-- The world rig and the creation preview both draw this list.
function creation.figure(look: Look): { Block }
	local o: any = {}
	for _, p in creation.PICKS do
		o[p.id] = creation.option(p, look)
	end
	local wide, tall = o.build.wide, o.build.tall
	local legs = tall * 0.45
	local out: { Block } = {}
	local function add(w: number, h: number, d: number, x: number, y: number, z: number, c: { number })
		table.insert(out, { w = w, h = h, d = d, x = x, y = y, z = z, c = c })
	end
	local tint = o.tint.c
	local top = tall + 1.4
	add(wide, tall - legs, 1.2, 0, (tall + legs) / 2, 0, o.top.c)
	add(wide * 0.9, legs, 1.1, 0, legs / 2, 0, o.bottom.c)
	local hair = o.hair.id
	if hair == "long" then
		add(1.7, 1.9, 0.4, 0, top - 0.95, 0.75, tint)
	elseif hair == "hood" then
		add(1.8, 1.7, 1.5, 0, tall + 0.75, 0.2, tint)
	end
	add(1.4, 1.4, 1.4, 0, tall + 0.7, 0, o.skin.c)
	add(0.9, 0.3, 0.2, 0, tall + 0.8, -0.75, { 30, 30, 30 })
	if hair ~= "none" then
		add(1.55, 0.4, 1.55, 0, top + 0.05, 0, tint)
		if hair == "short" or hair == "bun" then
			add(1.55, 0.9, 0.25, 0, top - 0.4, 0.68, tint)
		end
		if hair == "bun" then
			add(0.7, 0.5, 0.7, 0, top + 0.5, 0.2, tint)
		elseif hair == "cap" then
			add(1.4, 0.15, 0.6, 0, top - 0.1, -1, tint)
		end
	end
	return out
end

-- World presets (spec 3.1).
creation.PRESETS = {
	{
		id = "Story",
		text = "Story: 0.75x damage, Calm storyteller",
		rules = { 1.25, 1.5, 0.75, "Relaxed", 0.75, "Calm", 1 } :: { any },
	},
	{
		id = "Standard",
		text = "Standard: 1x damage, Standard storyteller",
		rules = { 1, 1, 1, "Standard", 1, "Standard", 1 } :: { any },
	},
	{
		id = "Hardcore",
		text = "Hardcore: 1.25x damage, Eventful storyteller",
		rules = { 0.75, 0.75, 1.25, "Harsh", 1.25, "Eventful", 1.25 } :: { any },
	},
}
local RULES = {
	"rule.growth",
	"rule.gather",
	"rule.damage_taken",
	"rule.injury",
	"rule.hunger",
	"rule.storyteller",
	"rule.creature_density",
}

function creation.preset(id: string?): any
	for _, p in creation.PRESETS do
		if p.id == (id or "Standard") then
			return p
		end
	end
	return nil
end

function creation.applyPreset(settings: any, preset: any)
	settings.preset = preset.id
	for i, k in RULES do
		settings.rules[k] = preset.rules[i]
	end
end

return creation
