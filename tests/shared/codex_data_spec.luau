--!strict
local t = require("./harness")
local c: any = require("../../shared/data/codex")
local creatures = require("../../shared/data/creatures")
local region = require("../../shared/data/cells/region")
local sites = require("../../shared/data/cells/sites")
local dialogue = require("../../shared/data/dialogue/opening")
local registry = require("../../shared/data/tags")
local guidance = require("../../shared/sim/guidance")
local rescue = require("../../shared/data/quests/rescue")
local proto = require("../../shared/data/proto_ui")

local function add(set: any, id: string)
	t.ok(type(id) == "string" and id ~= "" and not set[id], id)
	set[id] = true
end

t.test("Codex sections and existing lessons", function()
	t.eq(table.concat(c.sections, "/"), "Lessons/Bestiary/Glossary/Lore/Learned Knowledge")
	local expected: any = {}
	for _, list in { guidance.lessons, rescue.lessons } do
		for _, lesson in list do
			add(expected, lesson.id)
		end
	end
	local seen: any = {}
	for _, group in { "Controls", "Adventuring", "Party", "World" } do
		t.ok(#c.lessons[group] > 0)
		for _, id in c.lessons[group] do
			add(seen, id)
			t.ok(expected[id])
		end
	end
	for id in expected do
		t.ok(seen[id])
	end
	t.eq(c.guideNotes, proto.guide)
end)

t.test("Every foe has one Observation page", function()
	local seen: any = {}
	for _, page in c.bestiary do
		add(seen, page.id)
		t.ok(creatures.foes[page.id])
		t.eq(page.difficulty, 0)
		for _, variant in page.variants or {} do
			add(seen, variant)
			t.ok(creatures.foes[variant])
			t.eq(page.id, "creature.greyroot_hound")
			t.eq(variant, "creature.greyroot_hound_weak")
		end
		if creatures.foes[page.id].person then
			t.eq(page.title, "Hostile groups")
			t.ok(page.met)
		else
			for _, field in page.cardFields do
				t.ok(creatures.cards[page.id][field])
			end
		end
	end
	for id in creatures.foes do
		t.ok(seen[id])
	end
	t.eq(#c.bestiary, 5)
end)

t.test("Known tags and glossary links resolve", function()
	local tags: any = {}
	for _, row in registry.tags do
		tags[row.id] = row
	end
	local known: any = {}
	for family, ids in c.learnedKnowledge do
		for _, id in ids do
			add(known, id)
			t.eq(tags[id].family, family)
			t.ok(tags[id].visibility ~= "internal")
			t.eq(tags[id].availability, "active")
		end
	end
	t.ok(known["trait.mana_dense"])
	local terms: any = {}
	local starts = 0
	for _, term in c.glossary do
		add(terms, term.id)
		if term.knowledge then
			t.ok(known[term.knowledge])
			t.eq(term.text, nil)
			t.eq(term.start, nil)
			t.eq(term.lesson, nil)
		else
			t.ok(term.text and term.title)
			if term.start then
				starts += 1
				t.eq(term.lesson, nil)
			else
				local found = false
				for _, ids in c.lessons do
					if table.find(ids, term.lesson) then
						found = true
					end
				end
				t.ok(found)
			end
		end
	end
	t.ok(starts > 0 and terms.path and terms.observation and terms.inspection and terms.bond)
end)

t.test("Lore gates each paragraph at its own source", function()
	local pages: any = {}
	local history, writing, ruins = false, false, false
	for _, page in c.lore do
		add(pages, page.id)
		local site = region.byId[page.id]
		t.ok(site and #page.paragraphs > 0)
		for _, p in page.paragraphs do
			t.ok(#p.text > 0)
			t.eq((p.explored and 1 or 0) + (p.read and 1 or 0) + (p.heard and 1 or 0), 1)
			if p.explored then
				t.eq(p.explored, page.id)
				if page.id == "site.vw.fenrahollow" then
					ruins = true
					t.ok(not string.find(p.text, "Barkcutters"))
				end
			elseif p.read then
				local found = false
				for _, point in sites.templates[site.cx .. "_" .. site.cz].points do
					if point.id == p.read and point.kind == "examine" and point.text then
						found = true
					end
				end
				t.ok(found)
				writing = true
			else
				t.eq(page.id, "site.vw.fenrahollow")
				t.eq(p.heard.speaker, "npc.gareth_ashwood")
				t.eq(p.heard.node, "self")
				t.ok(dialogue[p.heard.speaker][p.heard.node].text)
				history = true
			end
		end
	end
	t.ok(history and writing and ruins)
end)
t.finish("codex_data_spec")
