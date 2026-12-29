--!strict
-- Tiny test harness for Lune. Each spec calls t.test(name, fn) and ends with t.finish().

local process = require("@lune/process")

local harness = {}
local passed = 0
local failed = 0

function harness.test(name: string, fn: () -> ())
	local ok, err = pcall(fn)
	if ok then
		passed += 1
	else
		failed += 1
		print("FAIL " .. name .. ": " .. tostring(err))
	end
end

function harness.eq(actual: any, expected: any, message: string?)
	if actual ~= expected then
		error(
			string.format("%s: expected %s, got %s", message or "eq", tostring(expected), tostring(actual)),
			2
		)
	end
end

function harness.near(actual: number, expected: number, tolerance: number, message: string?)
	if math.abs(actual - expected) > tolerance then
		error(
			string.format(
				"%s: expected %s +/- %s, got %s",
				message or "near",
				tostring(expected),
				tostring(tolerance),
				tostring(actual)
			),
			2
		)
	end
end

function harness.ok(value: any, message: string?)
	if not value then
		error(message or "expected a truthy value", 2)
	end
end

function harness.listEq(actual: { any }, expected: { any }, message: string?)
	harness.eq(#actual, #expected, (message or "listEq") .. " length")
	for i, v in expected do
		harness.eq(actual[i], v, (message or "listEq") .. " [" .. i .. "]")
	end
end

function harness.finish(suite: string)
	print(string.format("%s: %d passed, %d failed", suite, passed, failed))
	if failed > 0 then
		process.exit(1)
	end
end

return harness
