--!strict
-- Fighters and their actions: strikes, dodges, blocks and revives (B032, spec 3.10).

local tune = require("../../core/tune")
local tuning = require("../../data/tuning")
local stats = require("../../system/stats")
local rng = require("../../core/rng")
local movement = require("../movement")
local sight = require("../stealth/sight")
local formula = require("./formula")
local status = require("./status")

export type Fighter = { [string]: any }
export type Arena = { [string]: any }

local actions = {}
local function n(k: string): number
	return tune.number(tuning, k)
end

function actions.fighter(
	id: string,
	side: string,
	mover: movement.Mover,
	block: stats.Block,
	weapon: any
): Fighter
	local max = stats.maxHealth(block)
	return {
		id = id,
		name = id,
		side = side,
		mover = mover,
		stats = block,
		maxHp = max,
		hp = max,
		fatigue = 0,
		armor = 0,
		shield = false,
		absorb = 0,
		weapon = weapon,
		arrows = 0,
		state = "up", -- up | down | surrendered | defeated
		cooldown = 0,
		heavyCd = 0,
		dodgeCd = 0,
		dodgeLeft = 0,
		blocking = false,
		status = status.new(),
		act = nil,
		stance = "Balanced",
		person = true,
		hostile = side == "foe",
		perception = stats.perception(block),
		fired = 0,
	}
end

function actions.up(f: Fighter?): boolean
	return f ~= nil and f.state == "up"
end

function actions.dist(a: Fighter, b: Fighter): number
	return movement.distance(a.mover.x, a.mover.z, b.mover.x, b.mover.z)
end

function actions.face(a: Fighter, x: number, z: number)
	local dx, dz = x - a.mover.x, z - a.mover.z
	local d = math.sqrt(dx * dx + dz * dz)
	if d > 1e-6 then
		a.mover.facingX, a.mover.facingZ = dx / d, dz / d
	end
end

function actions.range(w: any): number
	return w.range or (if w.ranged then n("bow_range") else n("melee_range"))
end

function actions.canTarget(a: Fighter, b: Fighter?): boolean
	if not b or b.side == a.side or b.state ~= "up" or b.protected then
		return false
	end
	return b.side == "party" or b.hostile == true
end

function actions.ready(f: Fighter): boolean
	return f.state == "up" and f.act == nil and f.cooldown <= 1e-6 and not f.status.active["status.stunned"]
end

local function roll(arena: Arena): number
	return rng.nextFloat(arena.rng) * 100
end

-- Starts a strike. `direct` is fixed now and never changes mid-action.
function actions.strike(
	arena: Arena,
	f: Fighter,
	target: Fighter?,
	heavy: boolean,
	direct: boolean
): (boolean, string?)
	if f.carrying then
		return false, "Set them down first"
	end
	if not actions.ready(f) then
		return false, "Not ready"
	end
	local w = if heavy and f.heavy then f.heavy else f.weapon
	if f.side == "foe" and not f.heavy then
		heavy = false
	end
	if w.ranged then
		heavy = false
		if f.side == "party" and f.arrows < 1 then
			return false, "No arrows"
		end
	end
	if heavy and f.fatigue >= 90 then
		heavy = false
		w = f.weapon
	end
	if heavy and target and f.side == "foe" and actions.heavyOn(arena, target.id) then
		heavy = false
		w = f.weapon
	end
	local cycle = w.cycle
		or (if w.ranged then n("bow_cycle") elseif heavy then n("heavy_cycle") else n("light_cycle"))
	local windup = if f.side == "foe"
		then n(if heavy then "telegraph_heavy" else "telegraph_light")
		else n("direct_windup")
	if target then
		actions.face(f, target.mover.x, target.mover.z)
	end
	f.blocking = false
	f.act = {
		kind = "strike",
		target = target and target.id,
		w = w,
		heavy = heavy,
		direct = direct,
		left = windup,
		total = windup,
		range = actions.range(w),
		fx = f.mover.facingX,
		fz = f.mover.facingZ,
	}
	f.cooldown = math.max(cycle, windup + 0.2)
	f.fatigue = math.min(100, f.fatigue + (if heavy then 2 else 1) * stats.fatigueMult(f.stats))
	if w.ranged and f.side == "party" then
		f.arrows -= 1
		f.fired += 1
	end
	return true, nil
end

function actions.heavyOn(arena: Arena, id: string): boolean
	for _, o in arena.list do
		if o.side == "foe" and o.act and o.act.heavy and o.act.target == id then
			return true
		end
	end
	return false
end

function actions.connects(arena: Arena, f: Fighter, t: Fighter, act: any): boolean
	if t.state ~= "up" or t.dodgeLeft > 0 then
		return false
	end
	local d = actions.dist(f, t)
	if d > act.range + 1e-6 then
		return false
	end
	if act.w.ranged then
		return not sight.crosses(arena.field.blocks, f.mover.x, f.mover.z, t.mover.x, t.mover.z, false)
	end
	return formula.inArc(act.fx, act.fz, t.mover.x - f.mover.x, t.mover.z - f.mover.z, n("melee_arc"))
end

function actions.hurt(arena: Arena, t: Fighter, amount: number, by: Fighter?)
	if t.state == "ko" and arena.onHurtKo then
		arena.onHurtKo(arena, t, by)
	end
	local absorbed = math.min(t.absorb, amount)
	t.absorb -= absorbed
	t.hp = math.max(0, t.hp - (amount - absorbed))
	t.lastHitBy = by and by.id
	if t.side == "foe" and t.person and t.hp <= t.maxHp * n("surrender_at") then
		t.hp = math.max(1, t.hp)
		actions.fall(t, "surrendered")
		table.insert(arena.out, { type = "Surrendered", id = t.id })
	elseif t.hp <= 0 then
		actions.fall(t, if t.side == "party" then "down" else "defeated")
		table.insert(arena.out, { type = if t.side == "party" then "Downed" else "Defeated", id = t.id })
	end
end

function actions.fall(t: Fighter, state: string)
	t.state = state
	t.act = nil
	t.blocking = false
	t.dodgeLeft = 0
	status.clear(t.status)
	movement.stop(t.mover)
end

local function resolve(arena: Arena, f: Fighter, act: any)
	local t = act.target and arena.byId[act.target]
	if not t or t.state ~= "up" then
		return
	end
	if arena.onAttacked then
		arena.onAttacked(t, f)
	end
	if act.charge and actions.dist(f, t) <= act.range + 1e-6 then
		local gap = actions.dist(f, t) - 1
		if gap > 0 then
			movement.steer(f.mover, arena.terrain, act.fx, act.fz, gap, 1)
		end
	end
	local flank = not formula.inArc(
		t.mover.facingX,
		t.mover.facingZ,
		f.mover.x - t.mover.x,
		f.mover.z - t.mover.z,
		n("block_arc")
	)
	local kDex = stats.kOf(f.stats, "DEX")
	local aim = {
		kDex = kDex,
		kRef = stats.kOf(t.stats, "REFLEX"),
		prof = f.prof,
		flank = flank,
		ambush = act.ambush,
	}
	if
		not formula.hits(act.direct, actions.connects(arena, f, t, act), aim, function()
			return roll(arena)
		end)
	then
		table.insert(arena.out, { type = "Miss", id = f.id, target = t.id })
		return
	end
	local crit = roll(arena) < formula.critChance(kDex, act.direct)
	local blocked = t.blocking and not flank
	local dmg = formula.damage({
		base = act.w.base,
		factor = act.w.factor or (if act.heavy then n("heavy_factor") else 1),
		kStat = stats.kOf(f.stats, act.w.stat),
		bonus = formula.positionBonus(flank, act.ambush == true),
		dmg = act.w.dmg,
		armor = t.armor,
		crit = crit,
		block = if blocked then n(if t.shield then "block_shield" else "block_mult") else 0,
		taken = if t.side == "party" then arena.taken else 1,
	})
	table.insert(
		arena.out,
		{ type = "Hit", id = f.id, target = t.id, amount = dmg, crit = crit, blocked = blocked }
	)
	if act.ambush and arena.onOpener then
		arena.onOpener(arena, f, t)
	end
	actions.hurt(arena, t, dmg, f)
	if t.state ~= "up" then
		return
	end
	local kCon = stats.kOf(t.stats, "CON")
	if
		act.heavy
		and not blocked
		and t.act
		and t.act.kind == "strike"
		and t.side == "foe"
		and formula.interrupts(stats.kOf(f.stats, "STR"), kCon)
	then
		t.act = nil
	end
	if
		act.w.status
		and status.try(t.status, act.w.status, kCon, blocked, roll(arena))
		and act.w.status == "status.stunned"
	then
		t.act = nil
	end
end

function actions.dodge(arena: Arena, f: Fighter, dx: number, dz: number): (boolean, string?)
	if f.state ~= "up" or f.dodgeCd > 1e-6 or f.status.active["status.stunned"] or f.fatigue >= 90 then
		return false, "Can't dodge now"
	end
	if dx == 0 and dz == 0 then
		dx, dz = -f.mover.facingX, -f.mover.facingZ
	end
	local fx, fz = f.mover.facingX, f.mover.facingZ
	local len = math.sqrt(dx * dx + dz * dz)
	movement.steer(f.mover, arena.terrain, dx / len, dz / len, n("dodge_distance"), 1)
	f.mover.facingX, f.mover.facingZ = fx, fz
	f.act = nil
	f.blocking = false
	f.dodgeLeft = stats.dodgeWindow(f.stats)
	f.dodgeCd = n("dodge_cooldown")
	return true, nil
end

function actions.revive(f: Fighter, t: Fighter): boolean
	if f.state ~= "up" or t.state ~= "down" or f.act or actions.dist(f, t) > 1.6 then
		return false
	end
	f.blocking = false
	movement.stop(f.mover)
	f.act = { kind = "revive", target = t.id, left = n("revive_seconds"), total = n("revive_seconds") }
	return true
end

function actions.wake(t: Fighter, frac: number)
	t.state = "up"
	t.hp = math.max(1, stats.round(t.maxHp * frac))
	t.cooldown = 0
end

function actions.step(arena: Arena, f: Fighter, dt: number)
	if f.state ~= "up" then
		return
	end
	f.cooldown = math.max(0, f.cooldown - dt)
	f.heavyCd = math.max(0, f.heavyCd - dt)
	f.dodgeCd = math.max(0, f.dodgeCd - dt)
	f.dodgeLeft = math.max(0, f.dodgeLeft - dt)
	local bleed = status.step(f.status, dt)
	if bleed > 0 and f.hp > 1 then
		f.hp = math.max(1, f.hp - bleed)
	end
	f.mover.woundMult = status.speedMult(f.status)
	local act = f.act
	if act then
		act.left -= dt
		if act.left <= 1e-6 then
			f.act = nil
			if act.kind == "strike" then
				resolve(arena, f, act)
			elseif arena.acts and arena.acts[act.kind] then
				arena.acts[act.kind](arena, f, act)
			elseif act.kind == "revive" then
				local t = arena.byId[act.target]
				if t and t.state == "down" and actions.dist(f, t) <= 1.8 then
					actions.wake(t, n("revive_hp"))
					table.insert(arena.out, { type = "Revived", id = t.id })
				end
			end
		end
	end
end

return actions
