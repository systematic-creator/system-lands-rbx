--!strict
-- Builds and recycles cell content on the server (B026, spec 5.2). Building is spread over frames.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local world = require(Shared.sim.world)
local stream = require(Shared.sim.stream)
local overworld = require(Shared.api.overworld)
local terrain = require(script.Parent.terrain)
local props = require(script.Parent.props)

local cellhost = {}

function cellhost.new(): any
	local root = Instance.new("Folder")
	root.Name = "Cells"
	root.Parent = workspace
	local host: any = {}
	local st: any = nil
	local s: any = nil
	local built: { [string]: { folder: Folder, props: { [string]: Model } } } = {}
	local queue: { string } = {}
	local lastKey = ""

	local function build(key: string)
		local cx, cz = world.parseKey(key)
		local cell = world.cell(st.extra.overworld.world, cx, cz) :: any
		local folder = Instance.new("Folder")
		folder.Name = key
		terrain.build(cell, folder)
		local list = {}
		for _, o in cell.objects do
			list[o.id] = props.build(key, o, overworld.isDepleted(st, key, o), folder)
		end
		for _, l in cell.lookouts do
			props.lookout(l, folder)
		end
		folder.Parent = root
		built[key] = { folder = folder, props = list }
	end

	function host.clear()
		root:ClearAllChildren()
		table.clear(built)
		table.clear(queue)
		st, s, lastKey = nil, nil, ""
	end

	function host.update()
		if not st then
			return
		end
		local ow = st.extra.overworld
		local anchors = overworld.anchors(st)
		local sig = ""
		for _, a in anchors do
			sig ..= a[1] .. "," .. a[2] .. ";"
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
			end
		end
		for _, ch in ow.changed do
			local b = built[ch.key]
			if b and b.props[ch.id] then
				b.props[ch.id]:Destroy()
				local cx, cz = world.parseKey(ch.key)
				local o = (world.cell(ow.world, cx, cz) :: any).byId[ch.id]
				b.props[ch.id] = props.build(ch.key, o, overworld.isDepleted(st, ch.key, o), b.folder)
			end
		end
		table.clear(ow.changed)
	end

	function host.open(nextPlay: any)
		host.clear()
		st = nextPlay
		s = stream.new(st.extra.overworld.world)
		host.update()
		while #queue > 0 do
			build(table.remove(queue, 1) :: string)
		end
	end

	-- One cell per frame keeps building inside the frame budget.
	function host.step()
		if st and #queue > 0 then
			build(table.remove(queue, 1) :: string)
		end
	end

	return host
end

return cellhost
