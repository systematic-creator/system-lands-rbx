--!strict
-- New-world flow (B077, spec 2.4 and 3.4, D68): world settings, then character creation.
-- lib holds the shared modules: creation, stats, data. env: nav, send, flash, roll, pad(), leave().

local nav = require("./nav")

local flow = {}

-- Hook for traits (B142): a later version sets flow.traitRows = function(rows, draft, env) end.
flow.traitRows = nil :: any

function flow.open(env: any, lib: any, slot: number, replace: string?)
	local n: nav.Nav, make, stats, data = env.nav, lib.creation, lib.stats, lib.data
	local draft = make.default()
	local preset = "Standard"
	local waiting = false

	local function start(d: any)
		if waiting then
			return
		end
		waiting = true
		env.flash("Please wait...")
		env.send(make.encode(d, slot, replace, preset))
	end
	env.retry = function()
		waiting = false
	end
	env.start = function()
		start(draft)
	end

	local function changed()
		n.changed()
	end

	local function typeName()
		nav.push(n, "createName", function(e)
			local rows: { nav.Row } = {}
			table.insert(rows, {
				text = "Type a name",
				input = function(text: string)
					if nav.top(n) ~= e then
						return
					end
					if text == "" then
						nav.pop(n)
						return
					end
					local name, why = make.cleanName(text)
					nav.pop(n)
					if name then
						draft.name = name
						changed()
					else
						env.flash(why)
					end
				end,
			})
			nav.text(rows, "2 to 20 letters. Press Enter when done.", "muted")
			return { title = "Your name", rows = rows }
		end)
	end

	local function looks(rows: { nav.Row })
		nav.stepper(rows, "Name: " .. draft.name, function(d)
			local i = table.find(make.NAMES, draft.name) or 0
			draft.name = make.NAMES[(i - 1 + d) % #make.NAMES + 1]
			changed()
		end)
		nav.button(rows, "Type a name", typeName)
		for _, p in make.PICKS do
			nav.stepper(rows, p.label .. ": " .. make.option(p, draft.look).name, function(d)
				make.cycle(draft.look, p, d)
				changed()
			end)
		end
	end

	local function points(rows: { nav.Row })
		for _, name in make.SPREADS do
			local parts = {}
			for _, id in data.order do
				local v = data.spreads[name][id]
				if v then
					table.insert(parts, string.format("+%d %s", v, data.names[id]))
				end
			end
			nav.button(rows, name .. ": " .. table.concat(parts, ", "), function()
				draft.alloc = stats.spread(name)
				changed()
			end)
		end
		local base = stats.base()
		for _, id in data.order do
			local v = draft.alloc[id] or 0
			local function step(d: number)
				if make.adjust(draft.alloc, id, d) then
					changed()
				elseif d > 0 then
					env.flash(if v >= data.freeCap then "At most 5 points in one stat" else "No points left")
				end
			end
			local label = string.format(
				"%s %d%s",
				data.names[id],
				base[id] + v,
				if v > 0 then " (+" .. v .. ")" else ""
			)
			nav.stepper(rows, label, step, function()
				-- Tapping the row adds a point and wraps back to none.
				if v >= data.freeCap then
					draft.alloc[id] = nil
					changed()
				else
					step(1)
				end
			end)
		end
		nav.button(rows, "Clear points", function()
			draft.alloc = {}
			changed()
		end)
		if flow.traitRows then
			flow.traitRows(rows, draft, env)
		end
	end

	local function character(e: nav.Entry): nav.Screen
		local rows: { nav.Row } = {}
		local left = stats.allocate(draft.alloc) or 0
		local go = function()
			start(draft)
		end
		if env.pad() then
			nav.button(rows, "Start (Y)", go, "on")
		end
		nav.button(rows, "Randomize", function()
			make.randomize(draft, env.roll)
			changed()
		end)
		nav.button(rows, "Use defaults", function()
			start(make.default())
		end)
		if e.tab == 1 then
			looks(rows)
			nav.button(rows, string.format("Next: stats (%d points left)", left), function()
				e.tab, e.focus = 2, 1
				changed()
			end)
		else
			nav.text(rows, string.format("%d points left. Unspent points are kept.", left), "head")
			points(rows)
		end
		if env.pad() then
			nav.text(rows, "D-pad left/right changes a value. LB/RB switches tabs. Y starts.", "muted")
		end
		return {
			title = if e.tab == 2 then string.format("%d points left", left) else "Your character",
			rows = rows,
			tabs = { "Looks", "Stats" },
			tab = e.tab,
			head = if env.pad() then nil else { { text = "Start", act = go } },
			figure = make.figure(draft.look),
		}
	end

	nav.push(n, "worldSetup", function()
		local rows: { nav.Row } = {}
		local order = { make.preset("Standard"), make.preset("Story"), make.preset("Hardcore") }
		for _, p in order do
			nav.button(rows, p.text, function()
				preset = p.id
				nav.push(n, "create", character)
			end)
		end
		nav.text(rows, "Pick a difficulty. Your character comes next.", "muted")
		nav.text(rows, "Other preset rules are saved now and take effect as those systems arrive.", "muted")
		return { title = "World settings", rows = rows, back = "Back" }
	end)
end

return flow
