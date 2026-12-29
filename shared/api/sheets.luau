--!strict
-- Server side of the S5 interface: sneak state and the sheets the menus show.
-- Only facts the player knows leave the server. Later milestones replace the sample providers.

local tune = require("../core/tune")
local tuning = require("../data/tuning")
local tags = require("../core/tags")
local tagview = require("../core/tagview")
local registry = require("../data/tags")
local proto = require("../data/proto_ui")
local creatures = require("../data/creatures")
local nodes = require("../data/nodes")
local biomes = require("../data/biomes")
local stats = require("../system/stats")
local clock = require("../sim/time")
local movement = require("../sim/movement")
local world = require("../sim/world")
local placement = require("../sim/placement")
local discovery = require("../sim/discovery")
local deltas = require("../sim/deltas")
local inventory = require("../sim/inventory")
local ledger = require("../sim/ledger")
local serialize = require("../save/serialize")
local notice = require("../sim/stealth/notice")
local sight = require("../sim/stealth/sight")
local goods = require("./goods")

local sheets = {}
local index: any = nil
local function idx(): any
	index = index or tags.buildIndex(registry :: any)
	return index
end

sheets.TALK_RANGE = 4
sheets.INSPECT_RANGE = 32
sheets.CONE_RAYS = 12
sheets.LEVELS = { "Seen", "Met", "Familiar", "Trusted" }

function sheets.level(met: boolean, points: number): number
	if points >= 6 then
		return 4
	elseif points >= 2 then
		return 3
	end
	return if met then 2 else 1
end

function sheets.condition(hp: number, max: number): string
	local f = hp / math.max(max, 1)
	if hp <= 0 then
		return "Down"
	elseif f >= 0.9 then
		return "Healthy"
	elseif f >= 0.5 then
		return "Hurt"
	end
	return "Badly hurt"
end

sheets.perceptionWord = sight.band

function sheets.buyPrice(unit: number, qty: number): number
	return math.ceil(unit * qty * 1.2 - 1e-9)
end

function sheets.sellPrice(unit: number, qty: number): number
	return math.floor(unit * qty * 0.7 + 1e-9)
end

-- Length of each ray across a 120 degree cone, cut by the same grid the server uses.
function sheets.coneRays(
	blocks: (number, number) -> boolean,
	x: number,
	z: number,
	fx: number,
	fz: number,
	range: number
): { number }
	local out = {}
	local base = math.atan2(fz, fx)
	local half = math.rad(60)
	for i = 0, sheets.CONE_RAYS - 1 do
		local a = base - half + (2 * half) * i / (sheets.CONE_RAYS - 1)
		local cx, cz = math.cos(a), math.sin(a)
		local len = range
		local d = 0.5
		while d < range do
			local tx, tz = math.floor(x + cx * d), math.floor(z + cz * d)
			if (tx ~= math.floor(x) or tz ~= math.floor(z)) and blocks(tx, tz) then
				len = d
				break
			end
			d += 0.5
		end
		out[i + 1] = math.floor(len * 10) / 10
	end
	return out
end

local function leader(st: any): any
	local p = st.party
	return if p.controlled then p.byId[p.controlled] else p.members[1]
end

local function near(m: any, x: number, z: number, r: number): boolean
	return movement.distance(m.mover.x, m.mover.z, x, z) <= r
end

local function itemRow(i: number, s: any, price: number): any
	local d = inventory.def(s.def) :: any
	local dense = s.tg and table.find(s.tg, "trait.mana_dense")
	return {
		index = i,
		name = (if dense then "Mana-dense " else "") .. d.name,
		qty = s.qty,
		unit = inventory.unitValue(s),
		price = price,
		tags = goods.tags(s),
	}
end

function sheets.install(st: any, startX: number, startZ: number)
	local p, w, a = st.party, st.extra.world, st.extra.combat
	local sample = tune.boolean(tuning, "test_build")
	local ui: any = { people = {}, order = {}, own = {}, cones = {}, exposure = "Hidden", providers = {} }
	st.extra.sheets = ui

	if sample and not st.extra.authored then
		for _, def in proto.people do
			local x, z = startX + def.dx, startZ + def.dz
			if not movement.walkable(p.terrain, x, z) then
				x, z = startX + def.dx, startZ
			end
			local rec = { def = def, x = x, z = z, met = false, points = 0, used = {}, node = nil }
			ui.people[def.id] = rec
			table.insert(ui.order, rec)
			if def.merchant then
				ui.merchant = rec
				ui.stock = inventory.new(w.id, "proto_stock")
				ui.cash = proto.cash
				for _, s in proto.stock do
					inventory.add(ui.stock, { def = s[1], qty = s[2] })
				end
			end
		end
	end

	-- Sneaking
	local function setSneak(m: any, on: boolean, own: boolean)
		m.mover.sneaking = on
		ui.own[m.id] = if own then true else nil
		if on then
			m.mover.sprinting = false
		end
	end
	local function follow(on: boolean)
		for _, m in p.members do
			if m.id ~= p.controlled and not ui.own[m.id] then
				m.mover.sneaking = on
			end
		end
	end
	st.commands.SetSneak = function(cmd: any): (boolean, string?)
		if cmd.member == "all" then
			for _, m in p.members do
				setSneak(m, cmd.on, false)
			end
			return true, nil
		end
		local m = p.byId[cmd.member]
		if not m then
			return false, "No such party member"
		end
		local lead = m.id == p.controlled
		setSneak(m, cmd.on, not lead)
		if lead then
			follow(cmd.on)
		end
		return true, nil
	end
	local steer = st.commands.Steer
	st.commands.Steer = function(cmd: any, out: { any }): (boolean, string?)
		local m = p.controlled and p.byId[p.controlled]
		if m and cmd.sprint and m.mover.sneaking then
			m.mover.sneaking = false
			follow(false)
		end
		return steer(cmd, out)
	end

	-- Providers. Each returns the body of one sheet.
	local P = ui.providers
	P.status = function(id: string?)
		local m = (id and p.byId[id]) or leader(st)
		local f = a and a.byId[m.id]
		local c = w.base.characters[m.id] or {}
		local block = if f then f.stats else stats.effective(c.stats or stats.base())
		return {
			id = m.id,
			name = m.name,
			hp = if f then math.ceil(f.hp) else stats.maxHealth(block),
			max = if f then f.maxHp else stats.maxHealth(block),
			fatigue = if f then math.floor(f.fatigue) else 0,
			armor = if f then f.armor else 0,
			stance = if f then f.stance else "Balanced",
			wounded = f ~= nil and f.wounded == true,
			tallies = w.inventories[m.id].tallies,
			stats = stats.rows(block),
			usp = c.usp,
			growth = if sample then proto.growth else {},
			sample = sample,
		}
	end
	P.paths = function(id: string?)
		local m = (id and p.byId[id]) or leader(st)
		return {
			id = m.id,
			name = m.name,
			slots = 4,
			insight = 0,
			paths = if sample then proto.paths else {},
			sample = sample,
		}
	end
	P.journal = function()
		local people = {}
		for _, rec in ui.order do
			if rec.met then
				table.insert(people, {
					id = rec.def.id,
					name = rec.def.name,
					job = rec.def.job,
					level = sheets.LEVELS[sheets.level(true, rec.points)],
					tags = (tagview.visible(idx(), rec.def.tags)),
				})
			end
		end
		return { quests = if sample then proto.quests else {}, people = people, sample = sample }
	end
	P.map = function()
		local ow = st.extra.overworld
		local cells = {}
		local width, height = biomes.width, biomes.height
		if ow then
			width, height = ow.world.width, ow.world.height
			for cz = 0, height - 1 do
				for cx = 0, width - 1 do
					local s = discovery.get(ow.map, cx, cz)
					if s > discovery.UNDISCOVERED then
						local b = placement.cellBiome(cx, cz)
						local d = biomes.defs[b]
						table.insert(cells, {
							cx = cx,
							cz = cz,
							state = s,
							name = d and d.name or b,
							color = d and d.ground,
							tags = { b },
						})
					end
				end
			end
		end
		local l = leader(st)
		local cx, cz = world.cellOf(l.mover.x, l.mover.z)
		return { width = width, height = height, cells = cells, cx = cx, cz = cz }
	end
	P.rules = function()
		local s = w.base.header.settings
		local list = {}
		for k, v in s.rules do
			table.insert(list, { name = tagview.label(k), value = tostring(v) })
		end
		table.sort(list, function(x, y)
			return x.name < y.name
		end)
		return { preset = s.preset, rules = list }
	end
	P.guide = function()
		return { entries = proto.guide }
	end
	P.inspect = function(id: string?)
		local l = leader(st)
		local rec = id and ui.people[id]
		if rec then
			local d = rec.def
			local lv = sheets.level(rec.met, rec.points)
			local known = {}
			if lv >= 4 then
				for _, t in d.tags do
					known[t] = true
				end
			end
			local vis, unknown = tagview.visible(idx(), d.tags, known)
			local out: any = {
				kind = "person",
				id = d.id,
				name = if lv >= 2 then d.name else d.look,
				level = sheets.LEVELS[lv],
				job = d.job,
				gear = d.gear,
				condition = "Healthy",
				paths = { d.publicPath },
				tags = vis,
				unknown = unknown,
			}
			if lv >= 2 then
				out.home, out.family, out.personality, out.paths = d.home, d.family, d.personality, d.paths
			end
			if lv >= 3 then
				out.history, out.profs, out.traits, out.concerns, out.join =
					d.history, d.profs, d.traits, d.concerns, d.join
			end
			if lv >= 4 then
				out.stats = stats.rows((stats.effective(stats.base(), d.alloc)))
				out.skills, out.ties = d.skills, d.ties
			end
			return out
		end
		if id and p.byId[id] then
			local s = P.status(id)
			return {
				kind = "person",
				id = id,
				name = s.name,
				level = "Trusted",
				job = if id == p.members[1].id then "Leader" else "Companion",
				gear = "As carried",
				condition = sheets.condition(s.hp, s.max),
				paths = {},
				stats = s.stats,
				tags = { "kind.person" },
				unknown = false,
			}
		end
		local f = id and a and a.byId[id]
		if
			f
			and f.side ~= "party"
			and not f.hidden
			and f.tier ~= "abstract"
			and near(l, f.mover.x, f.mover.z, sheets.INSPECT_RANGE)
		then
			local d = creatures.foes[f.def]
			local vis, unknown = tagview.visible(idx(), d.tags)
			local cond = if f.state == "ko" then "Knocked out" else sheets.condition(f.hp, f.maxHp)
			if f.person then
				return {
					kind = "person",
					id = f.id,
					name = f.name,
					level = "Seen",
					hostile = f.hostile,
					job = "Outlaw",
					gear = if f.bow then "Bow" else "Axe",
					condition = cond,
					paths = {},
					tags = vis,
					unknown = unknown,
				}
			end
			local c = creatures.cards[f.def] or {}
			local state = if f.state ~= "up"
				then "Defeated"
				elseif notice.alert(f.meter) then "Hostile"
				else "Calm"
			return {
				kind = "creature",
				id = f.id,
				name = f.name,
				role = c.role or "Creature",
				state = state,
				condition = cond,
				behavior = c.behavior or "Unknown",
				food = c.food,
				tameable = table.find(d.tags, "bond.tameable") ~= nil,
				perception = sheets.perceptionWord(d.per),
				per = d.per,
				sight = math.floor(sight.range(f.factor, false, false) * 10 + 0.5) / 10,
				tags = vis,
				unknown = unknown,
			}
		end
		local ow = st.extra.overworld
		if ow and id then
			local key, oid = string.match(id, "^([^/]+)/(.+)$")
			if key and oid then
				local cx, cz = world.parseKey(key)
				if math.abs(cx) > 1000 or math.abs(cz) > 1000 then
					return nil
				end
				local cell = world.cell(ow.world, cx, cz)
				local o = cell and cell.byId[oid]
				if cell and o and near(l, o.x, o.z, sheets.INSPECT_RANGE) then
					local d = nodes[o.def]
					local list = table.clone(d.tags)
					if o.age then
						table.insert(list, o.age)
					end
					if o.trait then
						table.insert(list, o.trait)
					end
					local vis, unknown =
						tagview.visible(idx(), list, nil, deltas.known(ow.deltas, cell.key, o.id))
					return {
						kind = "thing",
						id = id,
						name = d.name,
						left = deltas.charges(ow.deltas, cell.key, o, st.clock.elapsed),
						tags = vis,
						unknown = unknown,
					}
				end
			end
		end
		return nil
	end
	-- Things worth inspecting around the leader, nearest first.
	P.nearby = function()
		local l = leader(st)
		local list = {}
		local function add(id: string, name: string, x: number, z: number, r: number)
			local d = movement.distance(l.mover.x, l.mover.z, x, z)
			if d <= r then
				table.insert(list, { id = id, name = name, d = math.floor(d + 0.5) })
			end
		end
		for _, rec in ui.order do
			add(rec.def.id, if rec.met then rec.def.name else rec.def.look, rec.x, rec.z, 20)
		end
		if a then
			for _, f in a.list do
				if f.side ~= "party" and not f.hidden and f.tier ~= "abstract" then
					add(f.id, f.name, f.mover.x, f.mover.z, 20)
				end
			end
		end
		local ow = st.extra.overworld
		if ow then
			local cx, cz = world.cellOf(l.mover.x, l.mover.z)
			for i = cx - 1, cx + 1 do
				for j = cz - 1, cz + 1 do
					local c = world.cell(ow.world, i, j)
					if c then
						for _, o in c.objects do
							add(c.key .. "/" .. o.id, nodes[o.def].name, o.x + 0.5, o.z + 0.5, 8)
						end
					end
				end
			end
		end
		table.sort(list, function(x, y)
			if x.d ~= y.d then
				return x.d < y.d
			end
			return x.id < y.id
		end)
		while #list > 8 do
			table.remove(list)
		end
		for _, m in p.members do
			if m ~= l then
				table.insert(list, { id = m.id, name = m.name .. " (party)", d = 0 })
			end
		end
		return { list = list }
	end

	local function open(): boolean
		local h = clock.calendar(st.clock.elapsed).hour
		return h >= 6 and h < 20
	end
	local function atStall(): string?
		local rec = ui.merchant
		if not rec or not near(leader(st), rec.x, rec.z, sheets.TALK_RANGE) then
			return "Move closer to the trader"
		elseif a and a.active then
			return "Not during combat"
		elseif not open() then
			return "Closed until 06:00"
		end
		return nil
	end
	P.trade = function()
		if atStall() then
			return nil
		end
		local inv = w.inventories[p.members[1].id]
		local buy, sell = {}, {}
		for i, s in ui.stock.items do
			table.insert(buy, itemRow(i, s, sheets.buyPrice(inventory.unitValue(s), 1)))
		end
		for i, s in inv.items do
			table.insert(sell, itemRow(i, s, sheets.sellPrice(inventory.unitValue(s), 1)))
		end
		return {
			name = ui.merchant.def.name,
			cash = ui.cash,
			tallies = inv.tallies,
			buy = buy,
			sell = sell,
			sample = true,
		}
	end

	local function send(out: { any }, kind: string, body: any)
		table.insert(out, { type = "Sheet", kind = kind, body = body })
	end
	st.commands.RequestSheet = function(cmd: any, out: { any }): (boolean, string?)
		local fn = P[cmd.kind]
		if not fn then
			return false, "Unknown sheet"
		end
		local body = fn(cmd.id)
		if not body then
			return false, if cmd.kind == "trade" then atStall() else "Nothing to inspect there"
		end
		send(out, cmd.kind, body)
		return true, nil
	end

	-- Dialogue
	local function talker(range: number): any
		local l = leader(st)
		local best, bd = nil, range
		for _, rec in ui.order do
			local d = movement.distance(l.mover.x, l.mover.z, rec.x, rec.z)
			if d <= bd then
				best, bd = rec, d
			end
		end
		return best
	end
	local function say(out: { any }, rec: any)
		local node = rec.def.talk[rec.node]
		local options = {}
		for i, o in node.options do
			options[i] = o.label
		end
		send(out, "dialogue", {
			id = rec.def.id,
			name = rec.def.name,
			text = node.text,
			options = options,
			level = sheets.LEVELS[sheets.level(true, rec.points)],
		})
	end
	local function startTalk(rec: any, out: { any }): (boolean, string?)
		if a and a.active then
			return false, "Not during combat"
		end
		if ui.talk then
			return ui.talk(rec, out)
		end
		rec.met, rec.node = true, "start"
		say(out, rec)
		return true, nil
	end
	st.commands.Talk = function(cmd: any, out: { any }): (boolean, string?)
		local rec = ui.people[cmd.id]
		if not rec or not near(leader(st), rec.x, rec.z, sheets.TALK_RANGE) then
			return false, "Move closer to talk"
		end
		if cmd.choice == 0 then
			return startTalk(rec, out)
		end
		local node = rec.node and rec.def.talk[rec.node]
		local o = node and node.options[cmd.choice]
		if not o then
			return false, "That conversation has ended"
		end
		local key = rec.node .. cmd.choice
		if o.gain and not rec.used[key] then
			rec.used[key] = true
			rec.points += o.gain
		end
		rec.node = o.next
		if o.trade then
			local why = atStall()
			send(out, "dialogue", { closed = true })
			if why then
				return false, why
			end
			send(out, "trade", P.trade())
		elseif o.next then
			say(out, rec)
		else
			send(out, "dialogue", { closed = true })
		end
		return true, nil
	end
	local interact = st.commands.Interact
	st.commands.Interact = function(cmd: any, out: { any }): (boolean, string?)
		local rec = talker(2.5)
		local l = leader(st)
		local f = a and a.byId[l.id]
		if rec and st.clock.speed ~= 0 and not (a and (a.active or f.state ~= "up" or next(a.packs))) then
			return startTalk(rec, out)
		end
		if interact then
			return interact(cmd, out)
		end
		return false, "Nothing nearby"
	end

	-- Sample trade. Tallies move through the ledger so the books stay balanced.
	st.commands.Trade = function(cmd: any, out: { any }): (boolean, string?)
		local why = atStall()
		if why then
			return false, why
		end
		local inv = w.inventories[p.members[1].id]
		local buying = cmd.side == "buy"
		if not buying and cmd.side ~= "sell" then
			return false, "Choose buy or sell"
		end
		local from, to = if buying then ui.stock else inv, if buying then inv else ui.stock
		local s = from.items[cmd.index]
		if not s or cmd.qty > s.qty then
			return false, "No such item"
		end
		local unit = inventory.unitValue(s)
		local total = if buying then sheets.buyPrice(unit, cmd.qty) else sheets.sellPrice(unit, cmd.qty)
		if buying and inv.tallies < total then
			return false, "Not enough tallies"
		elseif not buying and total < 1 then
			return false, "Worth less than a tally. Sell more at once."
		elseif not buying and ui.cash < total then
			return false, "The trader can't afford that"
		end
		local ok, err = inventory.transfer(from, to, cmd.index, cmd.qty)
		if not ok then
			return false, err
		end
		if buying then
			ledger.sink(w.ledger, inv, total, "sample_trade")
			ui.cash += total
		else
			ledger.create(w.ledger, inv, total, "sample_trade")
			ui.cash -= total
		end
		serialize.applyLoad(st)
		st.extra.goodsDirty = true
		send(out, "trade", P.trade())
		return true, nil
	end

	-- Stealth view
	local tick = 0
	local function survey()
		local l = leader(st)
		local exposure = "Hidden"
		local cands = {}
		if a then
			for _, f in a.list do
				if
					f.side ~= "party"
					and f.hostile
					and f.state == "up"
					and not f.hidden
					and f.tier == "full"
				then
					local s = f.meter.state
					if s == "Alerted" then
						exposure = "Detected"
					elseif s ~= "Unaware" and exposure == "Hidden" then
						exposure = "Being noticed"
					end
					local d = movement.distance(l.mover.x, l.mover.z, f.mover.x, f.mover.z)
					if d <= 24 then
						table.insert(cands, { f = f, d = d })
					end
				end
			end
		end
		table.sort(cands, function(x, y)
			if x.f.meter.value ~= y.f.meter.value then
				return x.f.meter.value > y.f.meter.value
			end
			return x.d < y.d
		end)
		local cones = {}
		for i = 1, math.min(#cands, 6) do
			local f = cands[i].f
			local mv = f.mover
			local alert = notice.alert(f.meter)
			local range = sight.range(f.factor, a.field.dark, alert)
			local m = f.meter
			local check = m.state == "Investigating" or m.state == "Searching"
			cones[i] = {
				id = f.id,
				fx = math.floor(mv.facingX * 100 + 0.5) / 100,
				fz = math.floor(mv.facingZ * 100 + 0.5) / 100,
				rays = sheets.coneRays(a.field.blocks, mv.x, mv.z, mv.facingX, mv.facingZ, range),
				cx = if check then math.floor(m.x * 10) / 10 else nil,
				cz = if check then math.floor(m.z * 10) / 10 else nil,
			}
		end
		ui.cones, ui.exposure = cones, exposure
		local rec = talker(2.5)
		ui.prompt = if rec and not (a and a.active)
			then "Talk to " .. (if rec.met then rec.def.name else rec.def.look)
			else nil
	end
	survey()
	table.insert(st.hooks, function()
		tick += 1
		if tick % 4 == 0 then
			survey()
		end
	end)
	st.snapshotParts.stealth = function()
		local sneaking = {}
		for _, m in p.members do
			if m.mover.sneaking then
				sneaking[m.id] = true
			end
		end
		local people = {}
		local l = leader(st)
		for _, rec in ui.order do
			if near(l, rec.x, rec.z, 48) then
				table.insert(people, {
					id = rec.def.id,
					name = if rec.met then rec.def.name else rec.def.look,
					x = rec.x,
					z = rec.z,
				})
			end
		end
		return {
			sneaking = sneaking,
			exposure = ui.exposure,
			light = if a and a.field.dark then "In darkness" else "In light",
			cones = ui.cones,
			people = people,
			prompt = ui.prompt,
		}
	end
	return ui
end

return sheets
