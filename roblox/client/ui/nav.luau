--!strict
-- Navigation stack and the screen model every menu is built from (B038).

-- step adds - and + beside a row. input turns the row into a text field.
export type Row = {
	text: string,
	act: (() -> ())?,
	style: string?,
	fill: number?,
	step: ((number) -> ())?,
	input: ((string) -> ())?,
}
-- head: extra header controls. back: label for the closing control. figure: blocks for a preview.
export type Screen = {
	title: string,
	rows: { Row },
	tabs: { string }?,
	tab: number?,
	grid: any?,
	head: { Row }?,
	back: string?,
	figure: { any }?,
}
export type Entry = { kind: string, build: () -> Screen, focus: number, tab: number, state: any }
export type Nav = { stack: { Entry }, changed: () -> () }

local nav = {}

function nav.new(changed: (() -> ())?): Nav
	return { stack = {}, changed = changed or function() end }
end

function nav.top(n: Nav): Entry?
	return n.stack[#n.stack]
end

function nav.isOpen(n: Nav): boolean
	return #n.stack > 0
end

function nav.push(n: Nav, kind: string, build: (Entry) -> Screen, state: any?): Entry
	local e: any = { kind = kind, focus = 1, tab = 1, state = state or {} }
	e.build = function()
		return build(e)
	end
	table.insert(n.stack, e)
	n.changed()
	return e
end

function nav.pop(n: Nav)
	table.remove(n.stack)
	n.changed()
end

function nav.close(n: Nav)
	table.clear(n.stack)
	n.changed()
end

function nav.drop(n: Nav, kind: string)
	for i = #n.stack, 1, -1 do
		if n.stack[i].kind == kind then
			table.remove(n.stack, i)
		end
	end
	n.changed()
end

function nav.find(n: Nav, kind: string): Entry?
	for _, e in n.stack do
		if e.kind == kind then
			return e
		end
	end
	return nil
end

function nav.move(e: Entry, count: number, d: number)
	if count > 0 then
		e.focus = (math.clamp(e.focus, 1, count) - 1 + d) % count + 1
	end
end

function nav.switch(e: Entry, count: number, d: number)
	if count > 0 then
		e.tab = (e.tab - 1 + d) % count + 1
		e.focus = 1
	end
end

-- Row helpers
function nav.text(rows: { Row }, text: string, style: string?)
	table.insert(rows, { text = text, style = style })
end

function nav.button(rows: { Row }, text: string, act: () -> (), style: string?)
	table.insert(rows, { text = text, act = act, style = style })
end

function nav.stepper(rows: { Row }, text: string, step: (number) -> (), act: (() -> ())?)
	table.insert(rows, {
		text = text,
		step = step,
		act = act or function()
			step(1)
		end,
	})
end

function nav.bar(rows: { Row }, text: string, have: number, need: number)
	table.insert(rows, { text = text, fill = math.clamp(have / math.max(need, 1e-6), 0, 1) })
end

function nav.list(rows: { Row }, heading: string, list: { string }?)
	if list then
		nav.text(rows, heading, "head")
		if #list == 0 then
			nav.text(rows, "None", "muted")
		end
		for _, s in list do
			nav.text(rows, s)
		end
	end
end

return nav
