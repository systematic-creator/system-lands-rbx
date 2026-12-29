--!strict
-- Damage and hit formulas (B031, spec 3.10).

local tune = require("../../core/tune")
local tuning = require("../../data/tuning")

export type Strike = {
	base: number,
	factor: number,
	kStat: number,
	bonus: number?,
	dmg: string,
	armor: number,
	defense: number?,
	crit: boolean?,
	block: number?,
	taken: number?,
}

local formula = {}
local function n(k: string): number
	return tune.number(tuning, k)
end

formula.ARMOR_FACTOR = {
	["dmg.cut"] = 1,
	["dmg.pierce"] = 0.9,
	["dmg.blunt"] = 0.8,
	["dmg.heat"] = 0.75,
	["dmg.flow"] = 0.75,
} :: { [string]: number }

function formula.raw(base: number, factor: number, kStat: number, bonus: number?): number
	return base * factor * (1 + n("dmg_per_k") * kStat) * (1 + (bonus or 0))
end

function formula.reduction(armor: number, dmg: string, defense: number?): number
	local a = math.clamp(armor, 0, n("armor_max")) * (formula.ARMOR_FACTOR[dmg] or 1)
	local r = math.min(n("armor_cap"), a / (a + n("armor_k")))
	return math.min(n("defense_cap"), 1 - (1 - r) * (1 - (defense or 0)))
end

function formula.damage(s: Strike): number
	local v = formula.raw(s.base, s.factor, s.kStat, s.bonus)
	v *= if s.crit then n("crit_mult") else 1
	v *= 1 - formula.reduction(s.armor, s.dmg, s.defense)
	v *= 1 - (s.block or 0)
	v *= s.taken or 1
	return math.max(1, math.floor(v + 0.5))
end

export type Aim = {
	kDex: number,
	kRef: number,
	prof: number?,
	spellInt: number?,
	flank: boolean?,
	ambush: boolean?,
	bonus: number?,
}

function formula.hitChance(a: Aim): number
	local skill = if a.spellInt
		then math.clamp(0.5 * a.spellInt, 0, 9)
		else math.min(9, math.max(1, a.prof or 1) - 1)
	local v = n("hit_base") + n("hit_per_k") * (a.kDex - a.kRef) + skill + (a.bonus or 0)
	if a.flank then
		v += n("hit_flank")
	end
	if a.ambush then
		v += n("hit_ambush")
	end
	return math.clamp(v, n("hit_min"), n("hit_max"))
end

function formula.critChance(kDex: number, direct: boolean, hitBonus: number?): number
	local v = n("crit_base") + n("crit_per_k") * kDex
	if direct then
		v += 0.5 * (hitBonus or 0)
	end
	return math.clamp(v, 0, n("crit_max"))
end

-- Direct strikes always hit when they connect (D44). Only AI strikes roll. `roll` is in [0, 100).
function formula.hits(direct: boolean, connected: boolean, a: Aim, roll: () -> number): boolean
	if not connected then
		return false
	end
	return direct or roll() < formula.hitChance(a)
end

-- True when (dx, dz) lies within an arc of `arc` degrees around facing (fx, fz).
function formula.inArc(fx: number, fz: number, dx: number, dz: number, arc: number): boolean
	local len = math.sqrt(dx * dx + dz * dz)
	if len < 1e-6 then
		return true
	end
	return (fx * dx + fz * dz) / len >= math.cos(math.rad(arc / 2)) - 1e-9
end

-- Positional bonus: an ambush opener replaces the flank bonus.
function formula.positionBonus(flank: boolean, ambush: boolean): number
	-- From the side or rear the larger of the two applies, never both (B122).
	if ambush then
		return if flank then math.max(n("ambush_bonus"), n("flank_bonus")) else n("ambush_bonus")
	end
	return if flank then n("flank_bonus") else 0
end

function formula.interrupts(kStr: number, kCon: number): boolean
	return kStr >= kCon - 3
end

return formula
