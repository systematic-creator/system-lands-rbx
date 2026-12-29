--!strict
-- Integration contracts between the M3 world, stealth and opening code and the systems built in M1 and M2.
-- See docs/design/integration-contracts.md. Every provider is optional; without one a neutral default applies.

local contracts = {}

contracts.PROFS = {
	stealth = "prof.stealth",
	observation = "prof.observation",
	persuasion = "prof.persuasion",
}

-- Action events sent to listeners. `kind` is one of these.
contracts.EVENTS = {
	"stealth.unnoticed", -- slipped out of an unaware observer's range
	"stealth.passed", -- passed a hostile group without alerting it
	"stealth.opener", -- successful ambush opener
	"stealth.knockout",
	"stealth.distracted",
	"stealth.avoided", -- road ambush ended undetected
	"observe.ambush", -- spotted a road ambush early
	"fatigue.spend",
	"party.joined",
	"party.leadership", -- once per world
	"quest.completed",
	"world.gathered",
	"world.visited",
	"guidance.soreleg", -- the first fight's wound, in place of a serious one
	-- Sent by M2 so quests can count them.
	"survival.ate",
	"survival.treated",
	"survival.rested",
	"craft.made",
}

function contracts.of(st: any): any
	local c = st.extra.contracts
	if not c then
		c = { providers = {}, listeners = {}, recent = {} }
		st.extra.contracts = c
	end
	return c
end

-- name: "progress" (M1), "survival" (M2) "society" (M4) or "jobs" (B141).
function contracts.provide(st: any, name: string, impl: any)
	contracts.of(st).providers[name] = impl
end

function contracts.has(st: any, name: string, fn: string?): boolean
	local p = contracts.of(st).providers[name]
	return p ~= nil and (fn == nil or p[fn] ~= nil)
end

function contracts.call(st: any, name: string, fn: string, fallback: any, ...: any): any
	local p = contracts.of(st).providers[name]
	local f = p and p[fn]
	if not f then
		return fallback
	end
	local v = f(...)
	if v == nil then
		return fallback
	end
	return v
end

function contracts.listen(st: any, fn: (e: any) -> ())
	table.insert(contracts.of(st).listeners, fn)
end

-- e = { kind, who, target?, group?, solo?, assisted?, amount? }
function contracts.emit(st: any, e: any)
	local c = contracts.of(st)
	e.at = st.clock.elapsed
	table.insert(c.recent, e)
	if #c.recent > 32 then
		table.remove(c.recent, 1)
	end
	for _, fn in c.listeners do
		fn(e)
	end
end

-- Proficiency level 1-10. Unlearned counts as 1.
function contracts.prof(st: any, who: string, prof: string): number
	return contracts.call(st, "progress", "profLevel", 1, who, prof)
end

-- Tiles taken off sneak noise by perks such as Soft Tread.
function contracts.noisePerk(st: any, who: string): number
	return contracts.call(st, "progress", "noisePerk", 0, who)
end

-- Optional replacement for the sneak noise formula (B130).
function contracts.sneakNoise(st: any, who: string, kAgi: number, kDex: number): number?
	return contracts.call(st, "progress", "sneakNoise", nil, who, kAgi, kDex)
end

return contracts
