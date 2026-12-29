--!strict
-- Keeps server rig anchors on the authoritative positions (B014, spec 5.2).
-- Rigs are always anchored; while paused nothing is written and the Frozen flag is set.

local rigpool = require(script.Parent.rigpool)

local rigsync = {}

local STUDS = 4

export type Sync = {
	folder: Folder,
	focus: Part,
	rigs: { [string]: BasePart },
	frozen: boolean,
	pool: rigpool.Pool,
	wanted: { string },
}

local function poolAnchor(folder: Folder): Part
	local root = Instance.new("Part")
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.Transparency = 1
	root.Size = Vector3.new(2, 5, 2)
	root.Parent = folder
	return root
end

local function newPool(folder: Folder): rigpool.Pool
	return rigpool.new(48, function()
		return poolAnchor(folder)
	end, function(root: BasePart, id: string)
		root.Name = id
		root:SetAttribute("EntityId", id)
	end, function(root: BasePart)
		root.Name = "Pooled"
		root:SetAttribute("EntityId", nil)
	end)
end

function rigsync.new(): Sync
	local folder = Instance.new("Folder")
	folder.Name = "Rigs"
	folder.Parent = workspace
	local focus = Instance.new("Part")
	focus.Name = "StreamFocus"
	focus.Anchored = true
	focus.CanCollide = false
	focus.CanQuery = false
	focus.CanTouch = false
	focus.Transparency = 1
	focus.Size = Vector3.one
	focus.Parent = workspace
	return { folder = folder, focus = focus, rigs = {}, frozen = false, pool = newPool(folder), wanted = {} }
end

-- The server rig is an invisible authoritative anchor. The client draws the visible rig from snapshots,
-- so smoothing never fights replicated movement.
local function make(s: Sync, id: string): BasePart
	local root = Instance.new("Part")
	root.Name = id
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.Transparency = 1
	root.Size = Vector3.new(2, 5, 2)
	root:SetAttribute("EntityId", id)
	root.Parent = s.folder
	return root
end

function rigsync.update(s: Sync, st: any)
	local frozen = st.clock.speed == 0
	if frozen ~= s.frozen then
		s.frozen = frozen
		s.folder:SetAttribute("Frozen", frozen)
	end
	for _, m in st.party.members do
		local root: any = s.rigs[m.id]
		local fresh = root == nil
		if not root then
			root = make(s, m.id)
			s.rigs[m.id] = root
		end
		if not frozen or fresh then
			local mv = m.mover
			local pos = Vector3.new(mv.x * STUDS, 1.7, mv.z * STUDS)
			root.CFrame = CFrame.lookAt(pos, pos + Vector3.new(mv.facingX, 0, mv.facingZ))
		end
	end
	local arena = st.extra.combat
	if arena then
		local wanted = s.wanted
		table.clear(wanted)
		for _, f in arena.list do
			if f.side ~= "party" and f.tier ~= "abstract" and not f.hidden then
				table.insert(wanted, f.id)
			end
		end
		rigpool.sync(s.pool, wanted)
		for id, root in s.pool.live do
			local mv = arena.byId[id].mover
			local pos = Vector3.new(mv.x * STUDS, 1.7, mv.z * STUDS)
			root.CFrame = CFrame.lookAt(pos, pos + Vector3.new(mv.facingX, 0, mv.facingZ))
		end
	end
	local anchor = (st.party.controlled and st.party.byId[st.party.controlled]) or st.party.members[1]
	if anchor then
		s.focus.Position = Vector3.new(anchor.mover.x * STUDS, 0, anchor.mover.z * STUDS)
	end
end

function rigsync.clear(s: Sync)
	s.folder:ClearAllChildren()
	table.clear(s.rigs)
	s.pool = newPool(s.folder)
end

function rigsync.attach(s: Sync, player: Player)
	player.ReplicationFocus = s.focus
end

return rigsync
