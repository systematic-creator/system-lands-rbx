--!strict
-- Opening guidance, lessons and the auto-pause offer (B074, spec 3.7).

local rescue = require("../data/quests/rescue")
local proto = require("../data/proto_ui")
local codec = require("../save/codec")
local clock = require("./time")
local contracts = require("../api/contracts")

local guidance: any = {}
guidance.SHOW = 10
guidance.OFFERS = 2

-- In the order they are offered. "when" names the moment each applies.
local lessons: { any } = {
	{
		id = "move",
		when = "start",
		title = "Moving",
		text = "Follow the goal at the bottom of the screen. Skipping guidance hides tips and keeps the goal.",
		touch = "Drag on the left to walk. To skip tips: Orders > Skip guidance.",
		pad = "Walk with the left stick. To skip tips: RT > Skip guidance.",
	},
	{
		id = "use",
		when = "start",
		title = "Interacting",
		text = "Stand near something to use it or talk.",
		touch = "Walk up to the bundle and tap Interact.",
		pad = "Walk up to the bundle and press A.",
	},
	{
		id = "fight",
		when = "fight",
		title = "Fighting",
		text = "Attack, dodge out of marked areas and block heavy blows.",
		touch = "Tap Attack. Dodge out of marked areas. Block heavy blows.",
		pad = "X attacks. B dodges out of marked areas. Hold RT to block.",
	},
	{
		id = "party",
		when = "party",
		title = "Companions",
		text = "Companions follow and fight on their own. Orders > Companion behavior changes how.",
	},
	{
		id = "camp",
		when = "camp",
		title = "Resting",
		text = "Use the campfire to eat, treat wounds and rest.",
	},
	{
		id = "view",
		when = "travel",
		title = "Top-down view",
		text = "The top-down view lets you give orders. Time keeps running until you pause.",
		touch = "Tap View to try the top-down view.",
		pad = "Press View to try the top-down view.",
	},
	{
		id = "system",
		when = "travel",
		title = "The System menu",
		text = "The System menu holds your stats, pack, Paths, journal and map.",
		touch = "Tap System to see your pack and journal.",
		pad = "Tap D-pad up to see your pack and journal.",
	},
}
guidance.lessons = lessons

function guidance.new(player: any): any
	local flags = player.flags or {}
	return {
		on = player.guidance ~= false,
		learned = codec.copy(player.lessons or {}),
		fights = flags.fights or 0,
		auto = flags.autopause, -- "on", "off" or nil
		shown = {},
	}
end

-- The lesson to show now, passing over learned and expired ones.
function guidance.pick(g: any, now: { [string]: boolean }, dt: number): any
	if not g.on then
		return nil
	end
	for _, l in lessons do
		if now[l.when] and not g.learned[l.id] and (g.shown[l.id] or 0) < guidance.SHOW then
			g.shown[l.id] = (g.shown[l.id] or 0) + dt
			return l
		end
	end
	return nil
end

-- Counts a fight. Returns "pause", "offer" or nil.
function guidance.fightStarted(g: any): string?
	g.fights += 1
	if g.auto == "on" then
		return "pause"
	elseif g.auto == nil and g.on and g.fights <= guidance.OFFERS then
		return "offer"
	end
	return nil
end

function guidance.install(st: any): any
	local p, w, a, b, ui = st.party, st.extra.world, st.extra.combat, st.extra.story, st.extra.sheets
	local r = st.extra.rescue
	local g = guidance.new(w.base.player)
	st.extra.guidance = g
	r.learned = g.learned
	r.guiding = function()
		return g.on
	end
	table.insert(w.writers, function(out: any)
		out.player.guidance = g.on
		out.player.lessons = codec.copy(g.learned)
		out.player.flags = out.player.flags or {}
		out.player.flags.fights = if g.fights > 0 then g.fights else nil
		out.player.flags.autopause = g.auto
	end)

	local function learnOn(name: string, id: string, test: ((any) -> boolean)?)
		local old = st.commands[name]
		st.commands[name] = function(cmd: any, out: { any }): (boolean, string?)
			local ok, why = old(cmd, out)
			if ok and (not test or test(cmd)) then
				g.learned[id] = true
			end
			return ok, why
		end
	end
	learnOn("Interact", "use")
	learnOn("Talk", "use")
	learnOn("SetControl", "view", function(c)
		return c.member == nil
	end)
	learnOn("RequestSheet", "system", function(c)
		return c.kind == "status" or c.kind == "journal" or c.kind == "map"
	end)
	learnOn("Dodge", "fight")
	learnOn("Block", "fight", function(c)
		return c.on == true
	end)
	learnOn("Behavior", "party")
	local give = st.extra.onGive
	st.extra.onGive = function(from: string, to: string)
		g.learned.party = true
		give(from, to)
	end

	ui.providers.guide = function()
		local out = {}
		for _, list in { lessons, rescue.lessons, proto.guide } do
			for _, l in list do
				table.insert(out, {
					title = l.title,
					text = l.text,
					learned = if l.id then g.learned[l.id] == true else nil,
				})
			end
		end
		return { entries = out, live = true, on = g.on, auto = g.auto == "on" }
	end

	st.commands.Guide = function(cmd: any, out: { any }): (boolean, string?)
		local op = cmd.op
		if op == "skip" or op == "resume" then
			g.on = op == "resume"
			if not g.on then
				g.offer = nil
			end
			b.say(if g.on then "Guidance on" else "Tips off. Your goal stays on screen.")
		elseif op == "accept" then
			g.auto, g.offer = "on", nil
			if a.active then
				clock.pause(st.clock)
			end
			b.say("Auto-pause on: fights start paused")
		elseif op == "decline" then
			g.offer = nil
		elseif op == "never" then
			g.auto, g.offer = "off", nil
			b.say("Auto-pause off")
		else
			return false, "Unknown choice"
		end
		table.insert(out, { type = "Sheet", kind = "guide", body = ui.providers.guide() })
		b.drain(out)
		return true, nil
	end

	local x0, z0 = p.members[1].mover.x, p.members[1].mover.z
	table.insert(st.hooks, function(dt: number, out: { any })
		for _, e in out do
			if e.type == "CombatStart" then
				local what = guidance.fightStarted(g)
				if what == "pause" then
					clock.pause(st.clock)
				elseif what == "offer" then
					g.offer = "autopause"
				end
			elseif e.type == "CombatEnd" then
				g.offer = nil
				if g.fights == 1 then
					-- The first fight leaves a sore leg instead of a serious wound.
					for _, m in p.members do
						local f = a.byId[m.id]
						if f.wounded then
							f.wounded = false
							contracts.emit(st, { kind = "guidance.soreleg", who = m.id })
							b.say(m.name .. " has a sore leg, nothing serious")
						end
					end
				end
			end
		end
		local m = p.members[1].mover
		if math.abs(m.x - x0) + math.abs(m.z - z0) > 2 then
			g.learned.move = true
		end
		if b.has("camp:rest") then
			g.learned.camp = true
		end
		local fresh = not b.has("use:pt.bundle") and not b.has("done:quest.vw.wake")
		local calm = not a.active
		g.tip = guidance.pick(g, {
			start = fresh and calm,
			travel = not fresh and calm and not r.tip,
			fight = a.active,
			party = #p.members > 1 and calm and not r.tip,
			camp = calm and m.x // 32 == 8 and m.z // 32 == 6,
		}, dt)
		b.drain(out)
	end)

	local story = st.snapshotParts.story
	st.snapshotParts.story = function()
		local s = story()
		s.guide = g.on
		s.offer = g.offer
		-- Skipping hides tips only (D67).
		if not g.on then
			s.tip, s.touch, s.pad = nil, nil, nil
		elseif g.tip and (a.active or not s.tip) then
			s.tip, s.touch, s.pad = g.tip.text, g.tip.touch, g.tip.pad
		end
		return s
	end
	return g
end

return guidance
