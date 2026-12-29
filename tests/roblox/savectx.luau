--!strict
local f = require("../shared/fixture")
local storage = require("../../roblox/server/storage")

local c = {}
function c.new(): (any, any)
	local store, ctl = storage.memory()
	ctl.time = 1000
	local n = 0
	local ctx = {
		store = store,
		codec = require("../../shared/save/codec"),
		envelope = require("../../shared/save/envelope"),
		migrate = require("../../shared/save/migrate"),
		schema = require("../../shared/schema/save"),
		index = f.index,
		now = function()
			return ctl.time
		end,
		job = "job1",
		token = function()
			n += 1
			return "tok" .. n
		end,
		lease = 600,
	}
	return ctx, ctl
end
return c
