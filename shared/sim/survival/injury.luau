--!strict
-- B067. Return a new character record, sharing unchanged fields with the input.
local data = require("../../data/injuries")
local tuning = require("../../data/tuning")
local tune = require("../../core/tune")
local stats = require("../../system/stats")

local injury = {}

function injury.chance(con: number, severity: string): number
	return math.clamp(20 - stats.k(con), 10, 25) * data.chanceScale[severity]
end

-- Resolve in chronological order with a monotonically increasing encounter number.
-- Capture downed before wake. The caller supplies independent uniform [0,1) draws.
function injury.afterFight(
	c: any,
	fight: {
		number: number,
		first: boolean,
		downed: boolean,
		revived: boolean,
		hp: number,
		maxHp: number,
	},
	severity: string,
	draw: () -> number
): any
	local old = c.wound
	if old and old.encounter >= fight.number then
		return c
	end
	local out = table.clone(c)
	local id
	if fight.downed or fight.hp <= 0 then
		id = if fight.first then "wound.sore_leg" else "wound.serious"
	elseif fight.revived or fight.hp < fight.maxHp * 0.25 then
		id = if draw() < 0.5 then "wound.sore_leg" else "wound.sore_arm"
	elseif fight.hp <= fight.maxHp * 0.5 then
		id = "wound.bruise"
	else
		return c
	end

	-- A lesser wound cannot replace a more serious one.
	if id == "wound.serious" or not old or old.id == "wound.bruise" then
		out.wound = { id = id, encounter = fight.number, treated = false, elapsed = 0, sleeps = 0 }
	end
	if
		id == "wound.serious"
		and not fight.first
		and not c.injury
		and draw() < injury.chance(stats.get(c.stats or {}, "CON"), severity) / 100
	then
		out.injury = {
			id = if draw() < 0.5 then "injury.lasting_arm" else "injury.lasting_leg",
			points = 4,
			treated = false,
			brace = false,
		}
	end
	return out
end

function injury.effects(c: any, severity: string)
	local speed, attack, gather, sprint = 1, 1, 1, true
	local w = c.wound
	if w then
		local amount = if w.treated then 0.05 else 0.1
		if w.id == "wound.sore_leg" then
			speed = 1 - amount
		elseif w.id == "wound.sore_arm" then
			attack = 1 + amount
		elseif w.id == "wound.serious" then
			attack, gather, sprint = 1.2, 1.2, false
			speed = if w.treated then 1 else 0.9
		end
	end
	local mods: stats.Block = {}
	local i = c.injury
	if i then
		local penalty = -0.5 * i.points * (if severity == "Relaxed" then 0.5 else 1)
		for _, key in data.stats[i.id] do
			mods[key] = if i.brace then penalty / 2 else penalty
		end
	end
	return { speed = speed, attackTime = attack, gatherTime = gather, canSprint = sprint, mods = mods }
end

local function removePoint(out: any)
	local i = table.clone(out.injury)
	i.points -= 1
	out.injury = if i.points > 0 then i else nil
end

-- dt is simulated seconds only. Pass each completed rest or sleep once.
function injury.advance(c: any, dt: number, event: ("rest" | "sleep")?): any
	local out = table.clone(c)
	if c.wound then
		local w = table.clone(c.wound)
		out.wound = w
		if w.id == "wound.bruise" then
			if event then
				out.wound = nil
			end
		elseif w.id == "wound.serious" then
			if event == "sleep" then
				w.sleeps += 1
			end
			if w.sleeps >= (if w.treated then 2 else 3) then
				out.wound = nil
			end
		else
			w.elapsed += dt
			if w.elapsed >= tune.number(tuning, "day_seconds") * (if w.treated then 0.5 else 1) then
				out.wound = nil
			end
		end
	end
	if event == "sleep" and c.injury and c.injury.treated then
		removePoint(out)
	end
	return out
end

-- Each action targets one slot. Elapsed is cumulative simulation time for this action.
-- consume must check and take the entire recipe atomically, returning success.
type Supplies = ({ [string]: number }) -> boolean
function injury.treat(
	c: any,
	slot: "wound" | "injury",
	elapsed: number,
	has: Supplies,
	consume: Supplies
): (any, string)
	local target = c[slot]
	local items = target and data.supplies[target.id]
	if not items or target.treated then
		return c, "unavailable"
	end
	if not has(items) then
		return c, "missing"
	end
	if elapsed < data.treatmentSeconds then
		return c, "pending"
	end
	if not consume(items) then
		return c, "missing"
	end
	local out = table.clone(c)
	local updated = table.clone(target)
	out[slot] = updated
	updated.treated = true
	if slot == "injury" then
		updated.points = math.min(2, updated.points)
	end
	return injury.advance(out, 0), "complete"
end

function injury.visit(c: any, day: number, tallies: number): (any, number)
	if not c.injury or tallies < data.visitCost or (c.cond and c.cond.lastHealerDay == day) then
		return c, tallies
	end
	local out = table.clone(c)
	removePoint(out)
	-- Keep the daily limit even if the last point clears before another fight.
	out.cond = table.clone(c.cond or {})
	out.cond.lastHealerDay = day
	return out, tallies - data.visitCost
end

function injury.brace(c: any, worn: boolean): any
	if not c.injury then
		return c
	end
	local out = table.clone(c)
	out.injury = table.clone(c.injury)
	out.injury.brace = worn
	return out
end

return injury
