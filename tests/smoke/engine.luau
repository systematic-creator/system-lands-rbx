-- A small stand-in for the Roblox engine, so the real server and client scripts can run
-- together under Lune. It checks wiring and runtime errors, not looks or physics.

local fs = require("@lune/fs")
local luau = require("@lune/luau")

local engine = {}
local sources = {}

-- Datatypes
local V = {}
V.__index = function(v, k)
	if k == "Magnitude" then
		return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z)
	elseif k == "Unit" then
		local m = math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z)
		return V.new(v.X / m, v.Y / m, v.Z / m)
	elseif k == "Lerp" then
		return function(a, b, t)
			return V.new(a.X + (b.X - a.X) * t, a.Y + (b.Y - a.Y) * t, a.Z + (b.Z - a.Z) * t)
		end
	end
	error("bad vector member " .. tostring(k))
end
function V.new(x, y, z)
	assert(
		type(x or 0) == "number" and type(y or 0) == "number" and type(z or 0) == "number",
		"vector needs numbers"
	)
	return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, V)
end
V.__add = function(a, b)
	return V.new(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
end
V.__sub = function(a, b)
	return V.new(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
end
V.__mul = function(a, b)
	if type(a) == "number" then
		a, b = b, a
	end
	return V.new(a.X * b, a.Y * b, a.Z * b)
end
V.__div = function(a, b)
	return V.new(a.X / b, a.Y / b, a.Z / b)
end
V.__unm = function(a)
	return V.new(-a.X, -a.Y, -a.Z)
end
V.__eq = function(a, b)
	return a.X == b.X and a.Y == b.Y and a.Z == b.Z
end
local Vector3 = { new = V.new, one = V.new(1, 1, 1), zero = V.new() }
local Vector2 = {
	new = function(x, y)
		return V.new(x, y, 0)
	end,
	zero = V.new(),
}

local CF = {}
CF.__index = CF
function CF.new(x, y, z)
	local p = if type(x) == "table" then x else V.new(x, y, z)
	return setmetatable({ Position = p }, CF)
end
CF.__mul = function(a, b)
	return CF.new(a.Position + b.Position)
end
function CF.Lerp(a, b, t)
	return CF.new(a.Position:Lerp(b.Position, t))
end
function CF.PointToObjectSpace(a, p)
	return p - a.Position
end
local CFrame = {
	new = CF.new,
	Angles = function()
		return CF.new()
	end,
	fromEulerAnglesYXZ = function()
		return CF.new()
	end,
	lookAt = function(a, b)
		assert(a and b, "lookAt needs two points")
		return CF.new(a)
	end,
}

local Col = {}
Col.__index = Col
function Col.new(r, g, b)
	return setmetatable({ R = r or 0, G = g or 0, B = b or 0 }, Col)
end
function Col.Lerp(a)
	return a
end
local Color3 = {
	new = Col.new,
	fromRGB = function(r, g, b)
		return Col.new(r / 255, g / 255, b / 255)
	end,
}
local function udim(s, o)
	return { Scale = s or 0, Offset = o or 0 }
end
local function udim2(a, b, c, d)
	assert(type(a or 0) == "number" and type(b or 0) == "number", "bad UDim2")
	assert(type(c or 0) == "number" and type(d or 0) == "number", "bad UDim2")
	return { X = udim(a, b), Y = udim(c, d) }
end
local UDim2 = {
	new = udim2,
	fromOffset = function(x, y)
		return udim2(0, x, 0, y)
	end,
	fromScale = function(x, y)
		return udim2(x, 0, y, 0)
	end,
}

local enumCache = {}
local function enumItem(group, name)
	local k = group .. "." .. name
	enumCache[k] = enumCache[k] or { Name = name, Value = 200, EnumType = group }
	return enumCache[k]
end
local Enum = setmetatable({}, {
	__index = function(_, group)
		return setmetatable({}, {
			__index = function(_, name)
				return enumItem(group, name)
			end,
		})
	end,
})

local function copy(v)
	if type(v) == "function" then
		error("functions cannot cross a remote")
	end
	if type(v) ~= "table" then
		return v
	end
	local t = {}
	for k, x in v do
		t[k] = copy(x)
	end
	return t
end

function engine.new(opts)
	opts = opts or {}
	local E =
		{ now = 0, errors = {}, warnings = {}, data = opts.data or {}, tasks = {}, close = {}, render = {} }

	local function signal()
		local s = { fns = {} }
		function s:Connect(fn)
			table.insert(self.fns, fn)
			return {
				Disconnect = function()
					local i = table.find(s.fns, fn)
					if i then
						table.remove(s.fns, i)
					end
				end,
			}
		end
		function s:Fire(...)
			for _, fn in table.clone(self.fns) do
				E.spawn(fn, ...)
			end
		end
		return s
	end
	E.signal = signal

	local function resume(co, ...)
		local ok, err = coroutine.resume(co, ...)
		if not ok then
			table.insert(E.errors, tostring(err) .. "\n" .. debug.traceback(co))
		end
	end
	function E.spawn(fn, ...)
		local co = coroutine.create(fn)
		resume(co, ...)
		return co
	end
	local task = {
		spawn = E.spawn,
		defer = function(fn, ...)
			local args = table.pack(...)
			table.insert(E.tasks, {
				at = E.now,
				co = coroutine.create(function()
					fn(table.unpack(args, 1, args.n))
				end),
			})
		end,
		delay = function(s, fn, ...)
			local args = table.pack(...)
			table.insert(E.tasks, {
				at = E.now + (s or 0),
				co = coroutine.create(function()
					fn(table.unpack(args, 1, args.n))
				end),
			})
		end,
		wait = function(s)
			s = s or 0.03
			table.insert(E.tasks, { at = E.now + s, co = coroutine.running() })
			coroutine.yield()
			return s
		end,
	}

	local EVENTS = {
		Activated = true,
		InputBegan = true,
		InputChanged = true,
		InputEnded = true,
		OnClientEvent = true,
		OnServerEvent = true,
		Heartbeat = true,
		RenderStepped = true,
		PlayerAdded = true,
		PlayerRemoving = true,
		GamepadConnected = true,
		GamepadDisconnected = true,
		WindowFocusReleased = true,
		MenuOpened = true,
		MenuClosed = true,
		Error = true,
		MouseEnter = true,
		MouseLeave = true,
		FocusLost = true,
	}
	local I = {}
	local M = {}
	local function new(class, name)
		local o = {
			_p = {
				ClassName = class,
				Name = name or class,
				Visible = true,
				Text = "",
				Size = if class == "Part" then V.new(4, 1, 2) else udim2(),
				Position = if class == "Part" then V.new() else udim2(),
				CFrame = CF.new(),
				AbsoluteSize = V.new(800, 400),
				AbsolutePosition = V.new(),
				CanvasPosition = V.new(),
				AbsoluteCanvasSize = V.new(400, 800),
				AbsoluteWindowSize = V.new(400, 300),
			},
			_c = {},
			_a = {},
			_tags = {},
		}
		return setmetatable(o, I)
	end
	E.instance = new
	I.__index = function(o, k)
		if M[k] then
			return M[k]
		end
		local v = o._p[k]
		if v ~= nil then
			return v
		end
		if EVENTS[k] then
			o._p[k] = signal()
			return o._p[k]
		end
		for _, c in o._c do
			if c._p.Name == k then
				return c
			end
		end
		return nil
	end
	I.__newindex = function(o, k, v)
		if k == "Parent" then
			assert(not o._dead, "parenting a destroyed instance")
			local old = o._p.Parent
			if old then
				local i = table.find(old._c, o)
				if i then
					table.remove(old._c, i)
				end
			end
			if v then
				table.insert(v._c, o)
			end
		elseif k == "Text" then
			assert(type(v) == "string" or type(v) == "number", "Text must be a string, got " .. type(v))
		elseif k == "CFrame" then
			o._p.Position = v.Position
		end
		o._p[k] = v
	end
	function M.CaptureFocus(o)
		E.typing = o
	end
	function M.FindFirstChild(o, name, deep)
		for _, c in o._c do
			if c._p.Name == name then
				return c
			end
			if deep then
				local d = M.FindFirstChild(c, name, true)
				if d then
					return d
				end
			end
		end
		return nil
	end
	function M.WaitForChild(o, name)
		return assert(M.FindFirstChild(o, name), "missing child " .. name)
	end
	function M.GetChildren(o)
		return table.clone(o._c)
	end
	function M.GetDescendants(o)
		local out = {}
		local function walk(n)
			for _, c in n._c do
				table.insert(out, c)
				walk(c)
			end
		end
		walk(o)
		return out
	end
	function M.Destroy(o)
		for _, c in table.clone(o._c) do
			M.Destroy(c)
		end
		if not o._dead then
			o.Parent = nil
			rawset(o, "_dead", true)
		end
	end
	function M.ClearAllChildren(o)
		for _, c in table.clone(o._c) do
			M.Destroy(c)
		end
	end
	function M.IsA(o, c)
		return o._p.ClassName == c or (c == "BasePart" and o._p.ClassName == "Part")
	end
	function M.SetAttribute(o, k, v)
		o._a[k] = v
	end
	function M.GetAttribute(o, k)
		return o._a[k]
	end
	function M.PivotTo(o, cf)
		assert(o._p.PrimaryPart, "no PrimaryPart")
		o._p.PrimaryPart.CFrame = cf
	end
	function M.GetPropertyChangedSignal()
		return signal()
	end
	function M.FireServer(o, ...)
		local args = table.pack(...)
		for i = 1, args.n do
			args[i] = copy(args[i])
		end
		task.defer(function()
			o.OnServerEvent:Fire(E.player, table.unpack(args, 1, args.n))
		end)
	end
	function M.FireClient(o, _who, list)
		local c = copy(list)
		task.defer(function()
			o.OnClientEvent:Fire(c)
		end)
	end

	local game = new("DataModel", "game")
	local services = {}
	local function service(name, props)
		local s = new(name, name)
		s.Parent = game
		for k, v in props or {} do
			s[k] = v
		end
		services[name] = s
		return s
	end
	game.JobId = "smoke"
	game.GetService = function(_, n)
		return services[n] or service(n)
	end
	game.BindToClose = function(_, fn)
		table.insert(E.close, fn)
	end
	E.game, E.services, E.Enum = game, services, Enum

	local ws = service("Workspace", {
		Raycast = function()
			return nil
		end,
	})
	local cam = new("Camera")
	cam.ViewportSize = V.new(1280, 720)
	cam.WorldToViewportPoint = function()
		return V.new(), false
	end
	cam.ScreenPointToRay = function(_, x, y)
		return { Origin = V.new(E.aimX or x, 50, E.aimZ or y), Direction = V.new(0, -1, 0) }
	end
	ws.CurrentCamera = cam
	E.workspace = ws

	local player = new("Player", "Tester")
	player.UserId = 7
	new("PlayerGui", "PlayerGui").Parent = player
	local players = service("Players", {
		LocalPlayer = player,
		GetPlayers = function()
			return { player }
		end,
	})
	player.Parent = players
	E.player = player
	service("RunService", {
		IsStudio = function()
			return false
		end,
		BindToRenderStep = function(_, _, _, fn)
			table.insert(E.render, fn)
		end,
	})
	service("GuiService", {
		IsTenFootInterface = function()
			return opts.console == true
		end,
		GetGuiInset = function()
			return V.new(), V.new()
		end,
	})
	service("UserInputService", {
		GamepadEnabled = opts.console == true,
		TouchEnabled = opts.console ~= true,
		KeyboardEnabled = false,
		GetFocusedTextBox = function()
			return E.typing
		end,
	})
	-- E.banned names come back filtered; E.filterDown makes the filter fail.
	service("TextService", {
		FilterStringAsync = function(_, text)
			assert(not E.filterDown, "filter down")
			return {
				GetNonChatStringForBroadcastAsync = function()
					return if text == E.banned then "####" else text
				end,
			}
		end,
	})
	service("Stats", {
		GetTotalMemoryUsageMb = function()
			return 400
		end,
	})
	local guid = 0
	service("HttpService", {
		GenerateGUID = function()
			guid += 1
			return "guid" .. guid
		end,
	})
	local tagged = {}
	service("CollectionService", {
		AddTag = function(_, o, tag)
			o._tags[tag] = true
			tagged[tag] = tagged[tag] or {}
			table.insert(tagged[tag], o)
		end,
		HasTag = function(_, o, tag)
			return o._tags[tag] == true
		end,
		GetTagged = function(_, tag)
			local out = {}
			for _, o in tagged[tag] or {} do
				if not o._dead then
					table.insert(out, o)
				end
			end
			return out
		end,
	})
	service("DataStoreService", {
		GetDataStore = function(_, store)
			local function k(key)
				if E.storeDown then
					error("store down")
				end
				return store .. "/" .. key
			end
			return {
				GetAsync = function(_, key)
					return copy(E.data[k(key)])
				end,
				UpdateAsync = function(_, key, fn)
					local v = fn(copy(E.data[k(key)]))
					if v ~= nil then
						E.data[k(key)] = copy(v)
					end
					return copy(v)
				end,
				RemoveAsync = function(_, key)
					E.data[k(key)] = nil
				end,
			}
		end,
	})

	local seed = 12345
	local Random = {
		new = function()
			return {
				NextInteger = function(_, a, b)
					seed = (seed * 1103515245 + 12345) % 2147483648
					return a + (seed // 7) % (b - a + 1)
				end,
			}
		end,
	}
	local fakeOs = setmetatable({
		clock = function()
			return E.now
		end,
		time = function()
			return 1700000000 + math.floor(E.now)
		end,
	}, { __index = os })

	local loaded = {}
	local function run(node)
		local env = {
			game = game,
			workspace = ws,
			script = node,
			task = task,
			os = fakeOs,
			Enum = Enum,
			Vector3 = Vector3,
			Vector2 = Vector2,
			CFrame = CFrame,
			Color3 = Color3,
			UDim = { new = udim },
			UDim2 = UDim2,
			Random = Random,
			RaycastParams = {
				new = function()
					return {}
				end,
			},
			Instance = {
				new = function(c)
					return new(c)
				end,
			},
			print = function() end,
			warn = function(msg)
				table.insert(E.warnings, tostring(msg))
			end,
			require = function(target)
				local m = target
				if type(target) == "string" then
					m = node.Parent
					for part in string.gmatch(target, "[^/]+") do
						if part == ".." then
							m = m.Parent
						elseif part ~= "." then
							m = assert(M.FindFirstChild(m, part), "missing " .. target)
						end
					end
				end
				assert(type(m) == "table" and m._p._path, "bad require in " .. node._p._path)
				if loaded[m] == nil then
					loaded[m] = run(m)
					-- Older smoke tests use the test world; pass { opening = true } for the authored one.
					if string.find(m._p._path, "wiring_opening", 1, true) then
						loaded[m].sandbox = not opts.opening
						local setup = loaded[m].setup
						loaded[m].setup = function(st, isNew)
							setup(st, isNew)
							E.st = st
						end
					end
				end
				return loaded[m]
			end,
		}
		local fn = luau.load(node._p._src, { debugName = node._p._path, environment = env })
		return fn()
	end
	E.scripts = {}
	local function mount(dir, parent)
		for _, name in fs.readDir(dir) do
			local path = dir .. "/" .. name
			if fs.isDir(path) then
				local f = new("Folder", name)
				f.Parent = parent
				mount(path, f)
			elseif string.match(name, "%.luau$") then
				local isScript = string.match(name, "%.(server)%.luau$")
					or string.match(name, "%.(client)%.luau$")
				local m = new("ModuleScript", (string.gsub(name, "%..*$", "")))
				m._path = path
				sources[path] = sources[path] or fs.readFile(path)
				m._src = sources[path]
				m.Parent = parent
				if isScript then
					E.scripts[isScript] = m
				end
			end
		end
	end
	local rs = service("ReplicatedStorage")
	for _, pair in { { "Shared", "shared" }, { "RobloxShared", "roblox/shared" } } do
		local f = new("Folder", pair[1])
		f.Parent = rs
		mount(pair[2], f)
	end
	local srv = new("Folder", "Server")
	srv.Parent = service("ServerScriptService")
	mount("roblox/server", srv)
	local cli = new("Folder", "Client")
	cli.Parent = player
	mount("roblox/client", cli)

	function E.start()
		E.spawn(run, E.scripts.server)
		E.spawn(run, E.scripts.client)
		E.step(0.5)
	end
	function E.step(seconds)
		local dt = 0.05
		for _ = 1, math.max(1, math.floor(seconds / dt + 0.5)) do
			E.now += dt
			local due, keep = {}, {}
			for _, t in E.tasks do
				table.insert(if t.at <= E.now then due else keep, t)
			end
			E.tasks = keep
			for _, t in due do
				resume(t.co)
			end
			services.RunService.Heartbeat:Fire(dt)
			services.RunService.RenderStepped:Fire(dt)
			for _, fn in E.render do
				E.spawn(fn, dt)
			end
		end
	end
	function E.gui()
		return player.PlayerGui
	end
	local function shown(o)
		while o and o ~= player do
			if o._p.Visible == false or o._p.Enabled == false then
				return false
			end
			o = o._p.Parent
		end
		return true
	end
	function E.find(text, class)
		for _, d in player.PlayerGui:GetDescendants() do
			if
				(not class or d.ClassName == class)
				and string.find(tostring(d.Text), text, 1, true)
				and shown(d)
			then
				return d
			end
		end
		return nil
	end
	function E.dump()
		local out = {}
		for _, d in player.PlayerGui:GetDescendants() do
			if d.Text ~= "" and shown(d) then
				table.insert(out, d.Text)
			end
		end
		return table.concat(out, " | ")
	end
	function E.click(text)
		local b = E.find(text, "TextButton")
		assert(b, "no button '" .. text .. "' in: " .. E.dump())
		b.Activated:Fire()
		E.step(0.3)
	end
	function E.input(kind, key, pos)
		return {
			UserInputType = enumItem("UserInputType", kind),
			KeyCode = enumItem("KeyCode", key or "Unknown"),
			Position = pos or V.new(),
			Delta = V.new(),
			UserInputState = enumItem("UserInputState", "Begin"),
			GetPropertyChangedSignal = function()
				return signal()
			end,
		}
	end
	function E.press(key, hold, kind)
		local i = E.input(kind or "Gamepad1", key)
		services.UserInputService.InputBegan:Fire(i, false)
		E.step(hold or 0.1)
		services.UserInputService.InputEnded:Fire(i, false)
		E.step(0.3)
	end
	function E.send(cmd)
		rs.SystemLandsRemotes.Command:FireServer(cmd)
		E.step(0.3)
	end
	function E.vec(x, y, z)
		return V.new(x, y, z)
	end
	return E
end

return engine
