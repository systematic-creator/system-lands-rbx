--!strict
-- Fades roofs over the party and canopies or walls between the camera and the focused member (B027).

local CollectionService = game:GetService("CollectionService")

local occlusion = {}

function occlusion.new(): (x: number, z: number, view: string, dt: number) -> ()
	local faded: { [BasePart]: boolean } = {}
	local acc = 0
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	return function(x, z, view, dt)
		acc += dt
		if acc < 0.1 then
			return
		end
		acc = 0
		local focus = Vector3.new(x * 4, 3, z * 4)
		local want: { [BasePart]: boolean } = {}
		for _, roof in CollectionService:GetTagged("SL_Roof") do
			if roof:IsA("BasePart") then
				local d = roof.Position - focus
				local under = math.abs(d.X) < roof.Size.X / 2 + 2 and math.abs(d.Z) < roof.Size.Z / 2 + 2
				if under then
					want[roof] = true
				end
			end
		end
		if view ~= "first" then
			local list = CollectionService:GetTagged("SL_Occluder")
			local eye = workspace.CurrentCamera.CFrame.Position
			for _ = 1, 6 do
				params.FilterDescendantsInstances = list
				local hit = workspace:Raycast(eye, focus - eye, params)
				if not hit then
					break
				end
				want[hit.Instance] = true
				local i = table.find(list, hit.Instance)
				if not i then
					break
				end
				table.remove(list, i)
			end
		end
		for p in faded do
			if not want[p] then
				p.LocalTransparencyModifier = 0
			end
		end
		for p in want do
			p.LocalTransparencyModifier = if CollectionService:HasTag(p, "SL_Roof") then 1 else 0.75
		end
		faded = want
	end
end

return occlusion
