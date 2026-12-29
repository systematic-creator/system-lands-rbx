--!strict
local t = require("./harness")
local assets = require("../../shared/data/assets")

t.test("every asset records its source and an allowed license", function()
	local n = 0
	for key, e in assets.list do
		n += 1
		t.ok(string.match(key, "^[a-z0-9_]+$"), key)
		t.ok(e.kind == "Model" or e.kind == "Image" or e.kind == "Animation", key)
		t.ok(e.id == "" or assets.id(key) ~= nil, key .. " id")
		t.ok(assets.LICENSES[e.license], key .. " license")
		for _, v in { e.source, e.author, e.url, e.edits } do
			t.ok(#v > 0, key)
		end
		t.ok(e.license == "own" or #e.licenseUrl > 0, key .. " license link")
	end
	t.ok(n > 0)
end)

t.test("missing assets fall back to primitives", function()
	local function fallback()
		return "primitive"
	end
	t.eq(assets.id("mdl_unknown"), nil)
	t.eq(assets.resolve("mdl_unknown", { mdl_unknown = "mesh" }, fallback), "primitive")
	local e = table.clone(assets.list.mdl_prop_crate)
	assets.list.mdl_test = e
	e.id = ""
	t.eq(assets.resolve("mdl_test", { mdl_test = "mesh" }, fallback), "primitive")
	e.id = "1"
	t.eq(assets.resolve("mdl_test", {}, fallback), "primitive")
	t.eq(assets.resolve("mdl_test", { mdl_test = "mesh" }, fallback), "mesh")
	assets.list.mdl_test = nil
end)

t.finish("assets_spec")
