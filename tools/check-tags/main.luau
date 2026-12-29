--!strict
-- Validates the master tag registry (B005). Run from the repo root: lune run tools/check-tags/main

local process = require("@lune/process")
local schema = require("../../shared/schema/tags")
local registry = require("../../shared/data/tags")

local report = schema.validateRegistry(registry)
for _, w in report.warnings do
	print("WARN " .. w)
end
for _, e in report.errors do
	print("FAIL " .. e)
end
print(
	string.format(
		"check-tags: %d tags in %d families (%d active, %d reserved), %d error(s), %d warning(s)",
		report.total,
		report.families,
		report.active,
		report.reserved,
		#report.errors,
		#report.warnings
	)
)
if not report.ok then
	process.exit(1)
end
-- The spec (3.21) fixes these counts.
if report.total ~= 188 or report.active ~= 149 or report.reserved ~= 39 or report.families ~= 22 then
	print("FAIL tag counts differ from spec 3.21 (188 total, 149 active, 39 reserved, 22 families)")
	process.exit(1)
end
