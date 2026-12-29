--!strict
-- Builds and recycles cell content on the server (B026, spec 5.2). Building is spread over frames.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local world = require(Shared.sim.world)
local stream = require(Shared.sim.stream)
local overworld = require(Shared.api.overworld)
local terrain = require(script.Parent.terrain)
local props = require(script.Parent.props)
local scenery = require(script.Parent.scenery)
local valewood = require(Shared.sim.valewood)

local cellhost = {}

function cellhost.new(log: ((string, any) -> ())?): any
	local root = Instance.new("Folder")
	root.Name = "Cells"
	root.Parent = workspace
	local host: any = {}
	local st: any = nil
	local s: any = nil
	local built: { [string]: { folder: Folder, props: { [string]: Model } } } = {}
	local queue: { string } = {}
	local lastKey = ""
	local failed: { [string]: number } = {}
	local ticks = 0
	local lastAnchors: { { number } } = {}

	local function buildUnsafe(key: string, folder: Folder)
		local cx, cz = world.parseKey(key)
		local cell = world.cell(st.extra.overworld.world, cx, cz) :: any
		assert(cell, "no cell " .. key)
		terrain.build(cell, folder)
		local list: { [string]: any } = {}
		if cell.props and st.extra.story then
			scenery.build(cell, valewood.pointList, st.extra.story.live, folder, list)
		end
		for _, o in cell.objects do
			list[o.id] = props.build(key, o, overworld.isDepleted(st, key, o), folder)
		end
		for _, l in cell.lookouts do
			props.lookout(l, folder)
		end
		folder.Parent = root
		built[key] = { folder = folder, props = list }
	end

	local function build(key: string)
		if built[key] or not s.loaded[key] then
			return
		end
		local folder = Instance.new("Folder")
		folder.Name = key
		local ok, err = pcall(buildUnsafe :: any, key, folder)
		if ok then
			failed[key] = nil
			return
		end
		folder:Destroy()
		built[key] = nil
		if log then
			log("cell " .. key, err)
		end
		failed[key] = (failed[key] or 0) + 1
		if failed[key] < 3 then
			table.insert(queue, key)
		end
	end

	function host.clear()
		root:ClearAllChildren()
		table.clear(built)
		table.clear(queue)
		table.clear(failed)
		st, s, lastKey = nil, nil, ""
	end

	function host.update()
		if not st then
			return
		end
		local ow = st.extra.overworld
		local anchors = overworld.anchors(st)
		if #anchors == 0 then
			return
		end
		lastAnchors = anchors
		local sig = ""
		for _, a in anchors do
			sig ..= world.key(a[1], a[2]) .. ";"
		end
		if sig ~= lastKey then
			lastKey = sig
			local load, drop = stream.update(s, anchors)
			for _, k in load do
				table.insert(queue, k)
			end
			for _, k in drop do
				if built[k] then
					built[k].folder:Destroy()
					built[k] = nil
				end
				local i = table.find(queue, k)
				if i then
					table.remove(queue, i)
				end
				world.release(ow.world, k)
				failed[k] = nil
			end
			for _, k in stream.urgent(queue, anchors) do
				build(k)
			end
		end
		for _, ch in ow.changed do
			local b = built[ch.key]
			local cx, cz = world.parseKey(ch.key)
			local cell = world.cell(ow.world, cx, cz)
			if ch.gone then
				if b and b.props[ch.id] then
					b.props[ch.id]:Destroy()
					b.props[ch.id] = nil
				end
			elseif b and b.props[ch.id] and cell and cell.byId[ch.id] then
				b.props[ch.id]:Destroy()
				local o = cell.byId[ch.id]
				b.props[ch.id] = props.build(ch.key, o, overworld.isDepleted(st, ch.key, o), b.folder)
			end
		end
		table.clear(ow.changed)
		ticks += 1
		if ticks % 100 == 0 then
			stream.trim(s, lastAnchors)
		end
	end

	function host.open(nextPlay: any)
		host.clear()
		st = nextPlay
		s = stream.new(st.extra.overworld.world)
		host.update()
		for _ = 1, #queue do
			local k = table.remove(queue, 1)
			if k then
				build(k)
			end
		end
	end

	function host.counts(): (number, number)
		local n = 0
		if st then
			for _ in st.extra.overworld.world.cells do
				n += 1
			end
		end
		return n, #root:GetDescendants()
	end

	function host.step()
		if st and #queue > 0 then
			build(table.remove(queue, 1) :: string)
		end
	end

	return host
end

return cellhost
