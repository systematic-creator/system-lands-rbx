--!strict
-- Authored Valewood generator (B070, B071, spec 4.2). The older test layout stays in worldgen for old saves.

local biomes = require("../data/biomes")
local region = require("../data/cells/region")
local roads = require("../data/cells/roads")
local sites = require("../data/cells/sites")
local opening = require("../data/cells/opening")
local asterisk = require("../data/cells/asterisk")
local world = require("./world")
local worldgen = require("./worldgen")

local v: any = {}
v.templates = {}
v.spots = {}
v.points = {}
v.pointList = {}
v.lights = {}

local function rect(r: any, ox: number, oz: number): any
	return { x0 = ox + r.x0, z0 = oz + r.z0, x1 = ox + r.x1, z1 = oz + r.z1 }
end

for _, set in { sites.templates, opening, asterisk } do
	for key, t in set do
		v.templates[key] = t
		local cx, cz = world.parseKey(key)
		local ox, oz = cx * 32, cz * 32
		for id, s in t.spots do
			v.spots[id] = { x = ox + s[1], z = oz + s[2], key = key }
			v.spots[key .. "/" .. id] = v.spots[id]
		end
		for _, p in t.points do
			local q = table.clone(p)
			q.x, q.z, q.key = ox + p.x, oz + p.z, key
			q.block = if p.block then rect(p.block, ox, oz) else nil
			v.points[p.id] = q
			table.insert(v.pointList, q)
		end
		if t.light then
			table.insert(v.lights, { x = ox + t.light[1], z = oz + t.light[2] })
		end
	end
end
for i, e in region.exits do
	local q = {
		id = "pt.exit_" .. i,
		kind = "examine",
		label = "Read the border marker",
		look = "sign",
		x = e.x,
		z = e.z,
		key = world.key(e.cx, e.cz),
		text = "The road to " .. e.region .. " is closed for now.",
	}
	v.points[q.id] = q
	table.insert(v.pointList, q)
end
table.sort(v.pointList, function(a, b)
	return a.id < b.id
end)

function v.spot(id: string): (number, number)
	local s = v.spots[id]
	assert(s, "no spot " .. id)
	return s.x, s.z
end

function v.locationAt(x: number, z: number): any
	return region.byCell[world.key(world.cellOf(x, z))]
end

local function each(r: any, fn: (number, number) -> ())
	for z = r.z0, r.z1 do
		for x = r.x0, r.x1 do
			fn(x, z)
		end
	end
end

function v.setBlock(c: any, p: any, on: boolean)
	each(p.block, function(x, z)
		local i = world.index(x - c.cx * 32, z - c.cz * 32)
		if on then
			c.under[i] = c.under[i] or c.tiles[i]
			c.tiles[i] = "BLOCKED_OBSTACLE"
			c.low[i] = true
		elseif c.under[i] then
			c.tiles[i] = c.under[i]
			c.under[i], c.low[i] = nil, nil
		end
	end)
end

-- cleared is a live set of point IDs whose blockade is gone.
function v.newWorld(seed: number, cleared: { [string]: boolean }): world.World
	local function layout(c: any, reserve: (number, number, number) -> (), add: any)
		local ox, oz = c.cx * 32, c.cz * 32
		c.props, c.cover, c.brush, c.low, c.under = {}, {}, {}, {}, {}
		for _, s in roads.byCell[c.key] or {} do
			each({
				x0 = math.max(s[1], ox),
				z0 = math.max(s[2], oz),
				x1 = math.min(s[3], ox + 31),
				z1 = math.min(s[4], oz + 31),
			}, function(x, z)
				world.setTile(c, x, z, "ROAD_OPEN")
			end)
		end
		local t = v.templates[c.key]
		if t then
			each({ x0 = t.clear[1], z0 = t.clear[2], x1 = t.clear[3], z1 = t.clear[4] }, function(x, z)
				reserve(x, z, 0)
			end)
			for _, p in t.props do
				local k = sites.kinds[p.kind]
				local r = rect(p, ox, oz)
				r.kind = p.kind
				table.insert(c.props, r)
				if k.solid then
					each(p, function(x, z)
						local i = world.index(x, z)
						c.under[i] = c.under[i] or c.tiles[i]
						c.tiles[i] = "BLOCKED_OBSTACLE"
						if k.low then
							c.low[i] = true
						end
					end)
				end
			end
			for _, r in t.roofs or {} do
				table.insert(c.roofs, rect(r, ox, oz))
			end
			for _, r in t.cover do
				table.insert(c.brush, rect(r, ox, oz))
				each(r, function(x, z)
					c.cover[world.index(x, z)] = true
				end)
			end
			if t.lookout then
				local l = { id = t.lookout.id, x = ox + t.lookout.x, z = oz + t.lookout.z }
				table.insert(c.lookouts, l)
				world.setTile(c, l.x, l.z, "BLOCKED_OBSTACLE")
			end
			for _, o in t.nodes do
				add(o.id, o.def, ox + o.x, oz + o.z)
			end
			for _, p in t.points do
				if p.block and not cleared[p.id] then
					v.setBlock(c, v.points[p.id], true)
				end
			end
		end
		for _, e in region.exits do
			if e.cx == c.cx and e.cz == c.cz then
				reserve(e.x - ox, e.z - oz, 2)
			end
		end
	end
	return world.new(seed, biomes.width, biomes.height, function(s, cx, cz)
		return worldgen.build(s, cx, cz, layout)
	end)
end

local function cellAt(w: world.World, tx: number, tz: number): (any, number)
	local cx, cz = tx // 32, tz // 32
	return world.cell(w, cx, cz), (tz - cz * 32) * 32 + (tx - cx * 32) + 1
end

function v.covered(w: world.World, tx: number, tz: number): boolean
	local c, i = cellAt(w, tx, tz)
	return c ~= nil and c.cover ~= nil and c.cover[i] == true
end

function v.opaque(w: world.World, tx: number, tz: number): boolean
	local c, i = cellAt(w, tx, tz)
	if not c then
		return true
	end
	return c.tiles[i] == "BLOCKED_OBSTACLE" and not (c.low and c.low[i])
end

return v
