--!strict
local t = require("./harness")
local f = require("./fixture")
local wiring = require("../../roblox/server/wiring_life")
local serialize = require("../../shared/save/serialize")
local envelope = require("../../shared/save/envelope")
local codec = require("../../shared/save/codec")
local schema = require("../../shared/schema/save")
local play = require("../../shared/api/play")
local clock = require("../../shared/sim/time")
local life = require("../../shared/sim/family/life")
local aging = require("../../shared/sim/family/aging")
local events = require("../../shared/sim/people/events")
local fixed = require("../../shared/core/fixed_step")
local DAY = 1200

local function populated(count: number, detailed: number)
	local st, w = f.world()
	local p = w.base
	for i = 1, count do
		local id = "npc.test." .. i
		local key = "family." .. math.ceil(i / 4)
		p.households[key] = p.households[key] or { home = "loc.vw.asterisk", members = {}, food = 1 }
		table.insert(p.households[key].members, id)
		p.lineages[id] = { age0 = 24, day0 = 0, given = "Resident" }
		if i <= detailed then
			p.characters[id] = {
				kind = "npc",
				pos = { 10, 10 },
				stats = serialize.baseStats(),
				job = "job.farmer",
				home = "loc.vw.asterisk",
				cond = { hp = 100, fat = 0, mana = 0, sat = 100 },
			}
		end
	end
	return st
end

for _, count in { 100, 1000 } do
	t.test("5x life " .. count, function()
		for run = 1, 3 do
			local st = populated(count, 0)
			local elapsed = 0
			local state = wiring.install(st, function()
				return elapsed
			end)
			local step = st.hooks[#st.hooks]
			t.ok(clock.setSpeed(st.clock, 5))
			local samples = {}
			local total, peak = 0, 0
			local stream = st.extra.world.streams.life
			local last = stream.calls
			local checks = {}
			local observed = 0
			for tick = 1, 6 * DAY * fixed.HZ / 5 do
				elapsed = tick / fixed.HZ
				for _ = 1, clock.stepsPerTick(st.clock) do
					clock.advance(st.clock, fixed.DT)
					local start = os.clock()
					step()
					local ms = (os.clock() - start) * 1000
					total += ms
					table.insert(samples, ms)
					if stream.calls ~= last then
						last = stream.calls
						observed += 1
						while checks[1] and checks[1] <= tick - fixed.HZ do
							table.remove(checks, 1)
						end
						table.insert(checks, tick)
						peak = math.max(peak, #checks)
					end
				end
			end
			for i = 1, count do
				t.eq(state.nextCheck["npc.test." .. i], 10)
			end
			t.eq(observed, count)
			t.ok(peak > 0 and peak <= 10)
			table.sort(samples)
			local p95 = samples[math.ceil(#samples * 0.95)]
			print(
				string.format(
					"S6 %d run %d mean %.6f p95 %.6f max %.4f ms/step peak %d/s",
					count,
					run,
					total / #samples,
					p95,
					samples[#samples],
					peak
				)
			)
			t.ok(p95 <= 0.25 and total / #samples <= 0.25)
		end
	end)
end

t.test("80 NPC inline save", function()
	local st = populated(80, 20)
	wiring.install(st)
	for i = 1, 159 do
		st.extra.world.base.lineages["ancestor." .. i] = { age0 = 60, day0 = 0, died = 0, settled = true }
	end
	local p = serialize.write(st)
	local valid, why = schema.validate(p, f.index)
	t.ok(valid, why)
	t.eq(#p.life_events.abstract.people, 80)
	local root, bytes = envelope.pack(f.W1, 1, 1, p)
	local size = #codec.encode(root)
	print("S6 payload", bytes, "encoded root", size)
	t.ok(size <= 200000)
end)

local function reload(st: any)
	local nextPlay = play.new(f.road)
	serialize.read(nextPlay, f.W1, codec.decode(codec.encode(serialize.write(st))))
	wiring.install(nextPlay)
	return nextPlay
end

t.test("authored families and partial check batch survive reload", function()
	local st = f.world()
	st.extra.authored = true
	local state = wiring.install(st)
	play.step(st, 5 * DAY, {})
	local saved = serialize.write(st)
	t.eq(#saved.life_events.abstract.people, 15)
	local function completed(checks: any)
		local n = 0
		for _, d in checks do
			if d == 10 then
				n += 1
			end
		end
		return n
	end
	t.eq(completed(state.nextCheck), 1)
	local restored = reload(st)
	t.eq(codec.encode(serialize.write(restored)), codec.encode(saved))
	play.step(restored, fixed.DT, {})
	t.eq(completed(serialize.write(restored).life_events.nextCheck), 2)
end)

t.test("pause, offline, birth and inheritance", function()
	local st, w = f.world()
	local p = w.base
	st.clock.elapsed = 14 * DAY - fixed.DT
	p.lineages.a = { age0 = 24, day0 = 0 }
	p.lineages.b = { age0 = 24, day0 = 0 }
	p.lineages.elder = { age0 = aging.passingAge(w.seed, "elder") - 2, day0 = 0 }
	p.lineages.a.p1 = "elder"
	p.property.elder = { tallies = 10 }
	p.debts.elder = 3
	p.unions = { a = "b", b = "a" }
	local key = ""
	for i = 1, 1000 do
		key = "family." .. i
		p.households = { [key] = { members = { "a", "b", "elder" }, home = "loc.vw.asterisk", food = 1 } }
		if life.birth(codec.copy(p), key, 14, 3, 80) then
			break
		end
	end
	p.characters.a = { kind = "npc", pos = { 1, 1 } }
	events.enqueue(p.pending_life, "a", { k = "jobId", v = "job.builder" })
	wiring.install(st)
	t.eq(p.characters.a.job, "job.builder")
	p.header.settings.rules["rule.player_aging"] = false
	play.step(st, 0, {})
	t.eq(p.lineages.m1.paused, 13)
	clock.pause(st.clock)
	local before = codec.encode(serialize.write(st))
	play.step(st, DAY, {})
	t.eq(codec.encode(serialize.write(st)), before)
	st = reload(st)
	t.eq(codec.encode(serialize.write(st)), before)
	play.step(st, fixed.DT, {})
	local after = codec.encode(serialize.write(st))
	st = reload(st)
	t.eq(codec.encode(serialize.write(st)), after)
	play.step(st, fixed.DT, {})
	p = st.extra.world.base
	t.eq(p.lineages.elder.died, 14)
	t.eq(p.property.elder.tallies, 7)
	t.eq(#p.property.elder.claims, 1)
	t.eq(p.property.elder.claims[1].owner, "a")
	t.eq(#p.households[key].members, 3)
	t.eq(p.lineages["npc.birth." .. key .. ".14"].day0, 14)
end)
t.finish("s6_stress_spec")
