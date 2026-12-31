--!strict
-- Validator for save schema v1 (B017, spec 5.3).

local rng = require("../core/rng")
local tagstore = require("../core/tagstore")
local items = require("../data/items")

local schema = {}

schema.VERSION = 1
schema.COLLECTIONS = {
	"header",
	"rng",
	"player",
	"characters",
	"lineages",
	"households",
	"groups",
	"unions",
	"property",
	"debts",
	"inventories",
	"reservations",
	"life_events",
	"pending_life",
	"cohorts",
	"regions",
	"creatures",
	"party",
	"quests",
	"factions",
	"crimes",
	"events",
	"storyteller",
	"economy",
	"businesses",
	"colonies",
	"migration_recovery",
}
schema.STATS = {
	"STR",
	"DEX",
	"CON",
	"WIS",
	"INT",
	"END",
	"CHA",
	"VITALITY",
	"AGILITY",
	"REFLEX",
	"WILLPOWER",
	"PERCEPTION",
}

local function int(v: any, min: number): boolean
	return type(v) == "number" and v % 1 == 0 and v >= min
end
local function num(v: any): boolean
	return type(v) == "number" and v == v and math.abs(v) < math.huge
end

function schema.validWorldId(id: any): boolean
	return type(id) == "string" and #id == 20 and string.match(id, "^[a-z0-9]+$") ~= nil
end

-- Returns true, or false and the first problem found.
function schema.validate(p: any, index: any): (boolean, string?)
	local err: string? = nil
	local function need(cond: any, msg: string): boolean
		if not cond and not err then
			err = msg
		end
		return cond and true or false
	end
	local function tg(v: any, where: string)
		local ok, why = tagstore.validate(index, v)
		need(ok, where .. ": " .. tostring(why))
	end
	if not need(type(p) == "table", "payload is not a table") then
		return false, err
	end
	for _, k in schema.COLLECTIONS do
		if not need(type(p[k]) == "table", "missing collection " .. k) then
			return false, err
		end
	end
	need(p.stealth == nil or type(p.stealth) == "table", "bad stealth")

	-- Reserved S6 keys (spec 5.3): cohorts, pending_life and life_events. Empty is fine.
	for key, cohort in p.cohorts do
		if need(type(cohort) == "table", "bad cohort " .. tostring(key)) then
			need(cohort.m == nil or type(cohort.m) == "table", "bad cohort members")
			for _, member in cohort.m or {} do
				need(type(member) == "string", "bad cohort member")
			end
		end
	end
	for id, list in p.pending_life do
		if need(type(list) == "table", "bad pending_life " .. tostring(id)) then
			for _, change in list do
				need(type(change) == "table" and type(change.k) == "string", "bad pending change")
			end
		end
	end
	need(p.life_events.recent == nil or type(p.life_events.recent) == "table", "bad life_events")
	if type(p.life_events.recent) == "table" then
		for _, record in p.life_events.recent do
			need(
				type(record) == "table" and type(record.person) == "string" and type(record.kind) == "string",
				"bad life event"
			)
		end
	end

	local h = p.header
	need(int(h.seed, 1) and h.seed <= 999999, "bad seed")
	need(num(h.sim_seconds) and h.sim_seconds >= 0, "bad sim_seconds")
	need(int(h.next_id, 1), "bad next_id")
	need(
		type(h.settings) == "table"
			and type(h.settings.rules) == "table"
			and type(h.settings.structure) == "table",
		"bad settings"
	)

	for _, name in rng.STREAM_NAMES do
		local s = p.rng[name]
		need(
			type(s) == "table" and int(s.state, 0) and s.state < 4294967296 and int(s.calls, 0),
			"bad rng " .. name
		)
	end

	for id, c in p.characters do
		if need(type(id) == "string" and type(c) == "table", "bad character") then
			need(type(c.kind) == "string", "character without kind")
			need(type(c.pos) == "table" and num(c.pos[1]) and num(c.pos[2]), "bad position for " .. id)
			if c.stats ~= nil and need(type(c.stats) == "table", "bad stats") then
				for k, v in c.stats do
					need(type(k) == "string" and num(v), "bad stat")
				end
			end
			need(c.usp == nil or (num(c.usp) and c.usp >= 0), "bad unspent points")
			if c.look ~= nil and need(type(c.look) == "table", "bad look") then
				for k, v in c.look do
					need(type(k) == "string" and type(v) == "string", "bad look")
				end
			end
			tg(c.tg, id)
		end
	end
	for id, c in p.creatures do
		if need(type(c) == "table", "bad creature") then
			tg(c.tg, tostring(id))
		end
	end

	local held = 0
	for id, inv in p.inventories do
		if
			need(
				type(inv) == "table"
					and type(inv.holder) == "string"
					and int(inv.tallies, 0)
					and type(inv.items) == "table",
				"bad inventory " .. tostring(id)
			)
		then
			held += inv.tallies
			for _, s in inv.items do
				local d: any = if type(s) == "table" then items[s.def] else nil
				if need(d, "unknown item in " .. tostring(id)) and d then
					need(int(s.qty, 1) and s.qty <= d.stack, "bad quantity of " .. s.def)
					need(s.dur == nil or (num(s.dur) and s.dur >= 0), "bad durability")
					tg(s.tg, s.def)
				end
			end
		end
	end

	local e = p.economy
	if
		need(
			type(e.ledger) == "table"
				and type(e.ledger.created) == "table"
				and type(e.ledger.removed) == "table"
				and type(e.tx) == "table",
			"bad economy"
		)
	then
		local net = 0
		for _, v in e.ledger.created do
			if need(int(v, 0), "bad ledger") then
				net += v
			end
		end
		for _, v in e.ledger.removed do
			if need(int(v, 0), "bad ledger") then
				net -= v
			end
		end
		need(net == held, "tallies do not match the ledger")
	end

	local party = p.party
	if need(type(party.members) == "table" and #party.members >= 1 and #party.members <= 3, "bad party") then
		local seen = {}
		for _, id in party.members do
			need(p.characters[id] ~= nil and not seen[id], "bad party member")
			seen[id] = true
		end
		need(
			p.player.controlled_id == nil or seen[p.player.controlled_id],
			"controlled character not in party"
		)
		need(type(party.orders) == "table", "bad party orders")
		if party.auto ~= nil and need(type(party.auto) == "table", "bad autonomy") then
			for _, c in party.auto do
				if
					need(
						type(c) == "table"
							and type(c.preset) == "string"
							and type(c.rules) == "table"
							and #c.rules <= 2,
						"bad autonomy"
					)
				then
					need(c.on == nil or type(c.on) == "boolean", "bad autonomy")
					need(c.day == nil or (type(c.day) == "string" and #c.day == 24), "bad schedule")
					if c.work ~= nil and need(type(c.work) == "table", "bad work") then
						for _, r in c.work do
							need(int(r, 1) and r <= 4, "bad work rank")
						end
					end
				end
			end
		end
		need(party.stances == nil or type(party.stances) == "table", "bad stances")
		local function pair(v: any): boolean
			return type(v) == "table" and num(v[1]) and num(v[2])
		end
		local cb = party.combat
		if cb ~= nil and need(type(cb) == "table" and type(cb.foes) == "table", "bad combat") then
			for _, foe in cb.foes do
				need(
					type(foe) == "table"
						and type(foe.id) == "string"
						and pair(foe.pos)
						and pair(foe.home)
						and num(foe.hp)
						and (foe.face == nil or pair(foe.face)),
					"bad foe"
				)
			end
			for _, pos in cb.packs or {} do
				need(pair(pos), "bad pack")
			end
		end
		if
			type(p.stealth) == "table"
			and p.stealth.watchers ~= nil
			and need(type(p.stealth.watchers) == "table", "bad watchers")
		then
			for _, wt in p.stealth.watchers do
				need(
					type(wt) == "table" and num(wt.meter) and type(wt.st) == "string" and pair(wt.last),
					"bad watcher"
				)
			end
		end
	end

	-- Stealth records (B126, B135). All optional.
	local sv = p.stealth
	if type(sv) == "table" then
		for _, k in { "ko", "carry", "sneak", "spared", "calls", "paid", "met", "plan", "ambush" } do
			need(sv[k] == nil or type(sv[k]) == "table", "bad stealth " .. k)
		end
		if not err then
			for _, k in sv.ko or {} do
				need(type(k) == "table" and num(k.t) and (k.imm == nil or num(k.imm)), "bad knockout")
			end
			for id, tid in sv.carry or {} do
				need(type(id) == "string" and type(tid) == "string", "bad carry")
			end
			for _, c in sv.calls or {} do
				need(
					type(c) == "table"
						and num(c.t)
						and type(c.at) == "table"
						and num(c.at[1])
						and num(c.at[2]),
					"bad call"
				)
			end
			if sv.plan then
				need(type(sv.plan.o) == "table" and type(sv.plan.mode) == "string", "bad ambush plan")
			end
		end
	end

	local region = p.regions.valewood
	if
		need(
			type(region) == "table" and type(region.cells) == "table" and type(region.discovery) == "table",
			"bad region"
		)
	then
		for key, cell in region.cells do
			if need(type(cell) == "table", "bad cell") then
				tg(cell.tg, tostring(key))
			end
		end
	end
	return err == nil, err
end

return schema
