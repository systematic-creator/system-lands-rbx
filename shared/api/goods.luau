--!strict
-- Item commands and the party inventory view for a saved world (B022).

local tune = require("../core/tune")
local tuning = require("../data/tuning")
local inventory = require("../sim/inventory")
local serialize = require("../save/serialize")
local tagstore = require("../core/tagstore")

local goods = {}

function goods.install(st: any)
	local w = st.extra.world
	st.commands.GiveItem = function(cmd: any)
		if not st.party.byId[cmd.from] or not st.party.byId[cmd.to] then
			return false, "Choose two party members"
		end
		local ok: boolean, why: any =
			inventory.transfer(w.inventories[cmd.from], w.inventories[cmd.to], cmd.index, cmd.qty)
		serialize.applyLoad(st)
		if ok and st.extra.onGive then
			st.extra.onGive(cmd.from, cmd.to)
		end
		return ok, why
	end
	-- Test builds only: one plain and one mana-dense wood, to check stacking and persistence.
	st.commands.TestGrant = function()
		if not tune.boolean(tuning, "test_build") then
			return false, "Not available"
		end
		local inv = w.inventories[st.party.members[1].id]
		local ok: boolean, why: any = inventory.add(inv, { def = "item.wood", qty = 1 })
		if
			ok
			and inventory.countTagged(w.inventories, "trait.mana_dense")
				< tune.number(tuning, "trait_world_cap")
		then
			ok, why = inventory.add(inv, { def = "item.wood", qty = 1, tg = { "trait.mana_dense" } })
		end
		serialize.applyLoad(st)
		return ok, why
	end
end

-- Tags of a carried item. Carried items show their discoverable tags.
function goods.tags(s: any): { string }
	local d = inventory.def(s.def) :: any
	local list = table.clone(s.tg or {})
	for _, id in d.tags do
		table.insert(list, id)
	end
	if d.damage then
		table.insert(list, d.damage)
	end
	return list
end

function goods.view(st: any): any
	local w = st.extra.world
	local list = {}
	for _, m in st.party.members do
		local inv = w.inventories[m.id]
		local rows = {}
		for i, s in inv.items do
			local d = inventory.def(s.def) :: any
			local dense = tagstore.has(s.tg, "trait.mana_dense")
			table.insert(rows, {
				index = i,
				name = (if dense then "Mana-dense " else "") .. d.name,
				qty = s.qty,
				weight = d.weight,
				value = inventory.unitValue(s),
				tags = goods.tags(s),
			})
		end
		table.insert(list, {
			id = m.id,
			name = m.name,
			tallies = inv.tallies,
			weight = math.floor(inventory.weight(inv) * 10 + 0.5) / 10,
			capacity = inv.capacity,
			load = (inventory.load(inv)),
			items = rows,
		})
	end
	return { type = "Goods", members = list }
end

return goods
