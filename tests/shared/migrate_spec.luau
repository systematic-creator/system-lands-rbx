--!strict
local t = require("./harness")
local f = require("./fixture")
local codec = require("../../shared/save/codec")
local envelope = require("../../shared/save/envelope")
local migrate = require("../../shared/save/migrate")

t.test("inline envelope round trip and checks", function()
	local p = f.payload()
	local root, size = envelope.pack(f.W1, 7, 1, p)
	t.ok(size < 5000)
	t.eq((envelope.check(root, f.W1, 7)), nil)
	t.eq((envelope.check(root, f.W2, 7)), "incompatible")
	t.eq((envelope.check(root, f.W1, 8)), "incompatible")
	t.eq(codec.encode(envelope.unpack(root)), codec.encode(p))
	root.schema = 2
	t.eq((envelope.check(root, f.W1, 7)), "incompatible")
	root.payload = string.sub(root.payload, 1, -5)
	local _, kind = envelope.unpack(root)
	t.eq(kind, "corrupt")
	t.eq(#envelope.key(f.W1, "premig"), 29)
end)

t.test("split envelopes can be read", function()
	local p = f.payload()
	local core, rest = {}, {}
	for k, v in p do
		if k == "regions" then
			rest[k] = v
		else
			core[k] = v
		end
	end
	local root = envelope.pack(f.W1, 7, 3, p)
	root.payload, root.checksum, root.manifest = nil, nil, {}
	local store = {}
	for name, part in { core = core, region = rest } do
		local text = codec.encode(part)
		local sum = codec.checksum(text)
		store[name] =
			{ world_id = f.W1, section = name, generation = 3, schema = 1, payload = text, checksum = sum }
		table.insert(root.manifest, { key = name, section = name, generation = 3, checksum = sum })
	end
	local out = envelope.unpack(root, function(k)
		return true, store[k]
	end)
	t.eq(codec.encode(out), codec.encode(p))
	local _, kind = envelope.unpack(root, function()
		return false, nil
	end)
	t.eq(kind, "readfail")
	store.core.generation = 2
	local _, kind2 = envelope.unpack(root, function(k)
		return true, store[k]
	end)
	t.eq(kind2, "corrupt")
end)

t.test("migrations run one step at a time on a copy", function()
	local steps = {
		[0] = function(p: any)
			p.colonies = {}
			return p
		end,
		[1] = function(p: any)
			p.extra = true
			return p
		end,
	}
	local src = { a = 1 }
	local out = migrate.run(src, 0, 2, steps)
	t.ok(out.extra and out.colonies)
	t.eq((src :: any).extra, nil)
	t.eq((migrate.run(src, 0, 3, steps)), nil)
	t.eq((migrate.run(src, 3, 2, steps)), nil)
	local p = f.payload()
	p.colonies = nil
	local prepared, changed = migrate.prepare(p, 0, f.index, steps)
	t.ok(prepared and changed)
end)

t.finish("migrate_spec")
