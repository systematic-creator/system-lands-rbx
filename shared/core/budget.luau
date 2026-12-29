--!strict
-- Performance and memory budget checks (spec 5.4).

local budget = {}
-- Initial ceilings from spec 5.4 ("recalibrate after S0"), not a device limit.
budget.CLIENT_MB = { phone = 1000, console = 2000 }
budget.FPS = { phone = 30, console = 60 }
budget.WARN_FRACTION = 0.85
budget.MAX_CELLS = 75 -- 5 x 5 around each of up to 3 separate anchors
budget.MAX_CELL_PARTS = 6000
budget.MAX_RIGS = 48
budget.MAX_LUA_KB = 150000

function budget.memory(device: string, mb: number): (string, number)
	local cap = (budget.CLIENT_MB :: any)[device] or budget.CLIENT_MB.phone
	if mb > cap then
		return "over", cap
	elseif mb >= cap * budget.WARN_FRACTION then
		return "near", cap
	end
	return "ok", cap
end

-- Returns the list of limits a server sample breaks.
function budget.server(sample: { cells: number, parts: number, rigs: number, luaKb: number }): { string }
	local out = {}
	if sample.cells > budget.MAX_CELLS then
		table.insert(out, string.format("%d cells cached (limit %d)", sample.cells, budget.MAX_CELLS))
	end
	if sample.parts > budget.MAX_CELL_PARTS then
		table.insert(out, string.format("%d world parts (limit %d)", sample.parts, budget.MAX_CELL_PARTS))
	end
	if sample.rigs > budget.MAX_RIGS then
		table.insert(out, string.format("%d rigs (limit %d)", sample.rigs, budget.MAX_RIGS))
	end
	if sample.luaKb > budget.MAX_LUA_KB then
		table.insert(out, string.format("Lua heap %d KB (limit %d)", sample.luaKb, budget.MAX_LUA_KB))
	end
	return out
end

return budget
