--!strict
local t = require("./harness")
local rigdef = require("../../shared/core/rigdef")
local anim = require("../../shared/core/anim")
local creation = require("../../shared/system/creation")

local function index(l: rigdef.Layout): { [string]: rigdef.Piece }
	local m = {}
	for _, p in l.body do
		m[p.name] = p
	end
	for _, p in l.extras do
		m[p.name] = p
	end
	return m
end

t.test("layout has the 15 R15 parts, parents first, standing on the ground", function()
	for build in rigdef.BUILDS do
		local l = creation.layout({ build = build })
		t.eq(#l.body, 15)
		local seen: any = { HumanoidRootPart = l.root }
		for _, p in l.body do
			local parent = seen[p.parent]
			t.ok(parent, p.name .. " parent")
			seen[p.name] = p
			local c0, c1 = rigdef.offsets(parent, p)
			t.near(parent.x + c0[1] - c1[1], p.x, 1e-9)
			t.near(parent.y + c0[2] - c1[2], p.y, 1e-9)
		end
		local m = index(l)
		t.near(m.LeftFoot.y - m.LeftFoot.h / 2, 0, 1e-9)
		t.ok(m.RightHand.x > 0 and m.LeftHand.x < 0)
		t.eq(m.Head.joint, "Neck")
	end
end)

t.test("creation looks recolour and scale the rig", function()
	local a = creation.layout({ skin = "deep", top = "red", bottom = "dark", hair = "none" })
	local m = index(a)
	t.listEq(m.Head.c, { 95, 65, 48 })
	t.listEq(m.RightHand.c, m.Head.c)
	t.listEq(m.UpperTorso.c, { 165, 60, 55 })
	t.listEq(m.LeftUpperLeg.c, { 50, 52, 60 })
	t.eq(m.Hair, nil)
	local tall = creation.layout({ build = "tall", hair = "none" })
	t.ok(tall.height > a.height)
	t.ok(index(creation.layout({ build = "broad" })).UpperTorso.w > m.UpperTorso.w)
	for _, o in creation.PICKS[2].options do
		t.ok(#creation.layout({ hair = o.id }).extras <= rigdef.MAX_EXTRAS)
	end
	local p, q = rigdef.forPerson("npc.a", { 1, 2, 3 }), rigdef.forPerson("npc.a", { 1, 2, 3 })
	t.listEq(index(p).Head.c, index(q).Head.c)
end)

t.test("clips use only real joints and ordered keys", function()
	local joints = {}
	for _, p in creation.layout({}).body do
		joints[p.joint :: string] = true
	end
	for _, name in { "idle", "walk", "attack", "skill", "dodge", "knockout", "carry" } do
		t.ok(anim.clips[name], name)
	end
	for name, c in anim.clips do
		t.eq(c.keys[1].t, 0, name)
		t.eq(c.keys[#c.keys].t, c.len, name)
		for i, k in c.keys do
			t.ok(i == 1 or k.t > c.keys[i - 1].t, name)
			for j, v in k.pose do
				t.ok(joints[j], name .. " " .. j)
				t.ok(#v == 3 or #v == 6)
			end
		end
		if c.loop then
			local a, b = anim.sample(name, 0, {}), anim.sample(name, c.len - 1e-7, {})
			for j in a do
				t.near(a[j][1], b[j][1], 0.01, name .. " loops " .. j)
			end
		end
	end
end)

t.test("sampling eases between keys and holds the end", function()
	t.near(anim.sample("walk", 0.1, {}).RightHip[1], 15, 1e-6)
	t.near(anim.sample("walk", 0.9, {}).RightHip[1], 15, 1e-6)
	t.near(anim.sample("knockout", 9, {}).Root[1], 90, 1e-9)
end)

t.test("state picks the clip", function()
	local tr = anim.new()
	local up = { state = "up", dodge = true }
	t.eq((anim.advance(tr, 0.1, false, up)), "idle")
	t.eq((anim.advance(tr, 0.1, true, up)), "walk")
	t.eq((anim.advance(tr, 0.1, true, up, true)), "carry")
	t.eq((anim.advance(tr, 0.5, false, up, true)), "carry_idle")
	local name, at = anim.advance(tr, 0.1, false, { state = "up", act = "strike", prog = 1 })
	t.eq(name, "attack")
	t.near(at, 0.85, 1e-9)
	anim.observe(tr, up)
	anim.observe(tr, { state = "up", dodge = false })
	t.eq((anim.advance(tr, 0.1, true, up)), "dodge")
	t.eq((anim.advance(tr, 0.5, false, up)), "idle")
	t.eq((anim.advance(tr, 0.1, false, { state = "ko" })), "knockout")
	t.eq((anim.advance(tr, 0.1, false, { state = "ko", carried = "m1" })), "carried")
end)

t.test("an uploaded animation replaces the code clip by name", function()
	t.eq((anim.source("walk")), "code")
	local kind, id = anim.source("walk", function(key)
		return if key == "anim_walk" then "1" else nil
	end)
	t.eq(kind, "asset")
	t.eq(id, "1")
	t.eq((anim.source("idle", function()
		return ""
	end)), "code")
end)

t.test("distant rigs update less", function()
	t.ok(anim.interval(120, false, false) > anim.interval(20, false, false))
	t.eq(anim.interval(20, true, false), math.huge)
end)

t.finish("rig_spec")
