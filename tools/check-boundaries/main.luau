--!strict
-- Fails if shared/ uses Roblox engine APIs or requires anything under roblox/ (B001, research 02 section 5).
-- Run from the repo root: lune run tools/check-boundaries/main

local fs = require("@lune/fs")
local process = require("@lune/process")

local FORBIDDEN_WORDS = {
	"game",
	"workspace",
	"Instance",
	"Vector3",
	"Vector2",
	"CFrame",
	"Color3",
	"Enum",
	"script",
	"Workspace",
	"UDim2",
	"RaycastParams",
}
local FORBIDDEN_CALLS = { "task%.%w+", "tick%(", "time%(", "Random%.new", "wait%(", "spawn%(", "delay%(" }

local failures: { string } = {}
local filesChecked = 0

-- Removes comments and string literals so words inside them are not flagged.
local function strip(source: string): string
	local out = source
	out = string.gsub(out, "%-%-%[%[.-%]%]", " ")
	out = string.gsub(out, "%-%-[^\n]*", " ")
	out = string.gsub(out, "%[%[.-%]%]", " ")
	out = string.gsub(out, '"[^"\n]*"', '""')
	out = string.gsub(out, "'[^'\n]*'", "''")
	return out
end

-- Removes comments only, keeping string literals so require paths can be checked.
local function stripComments(source: string): string
	local out = source
	out = string.gsub(out, "%-%-%[%[.-%]%]", " ")
	out = string.gsub(out, "%-%-[^\n]*", " ")
	return out
end

local function walk(dir: string)
	for _, name in fs.readDir(dir) do
		local path = dir .. "/" .. name
		if fs.isDir(path) then
			walk(path)
		elseif string.match(name, "%.luau$") then
			filesChecked += 1
			local source = fs.readFile(path)
			if not string.match(source, "^%-%-!strict") then
				table.insert(failures, path .. ": missing --!strict")
			end
			local lineNo = 0
			local withStrings: { string } = {}
			for line in string.gmatch(stripComments(source) .. "\n", "([^\n]*)\n") do
				table.insert(withStrings, line)
			end
			for line in string.gmatch(strip(source) .. "\n", "([^\n]*)\n") do
				lineNo += 1
				for _, word in FORBIDDEN_WORDS do
					if string.match(line, "%f[%w_]" .. word .. "%f[^%w_]") then
						table.insert(
							failures,
							string.format("%s:%d: engine identifier `%s`", path, lineNo, word)
						)
					end
				end
				for _, pattern in FORBIDDEN_CALLS do
					if string.match(line, pattern) then
						table.insert(
							failures,
							string.format("%s:%d: engine call matching `%s`", path, lineNo, pattern)
						)
					end
				end
				for req in string.gmatch(withStrings[lineNo] or "", "require%(([^)]*)%)") do
					if
						string.find(req, "roblox", 1, true)
						or not string.match(req, "^[\"']%.%.?/[^\"']*[\"']$")
					then
						table.insert(
							failures,
							string.format(
								"%s:%d: require must be a relative path inside shared/: %s",
								path,
								lineNo,
								req
							)
						)
					end
				end
			end
		end
	end
end

if not fs.isDir("shared") then
	print("check-boundaries: run from the repo root")
	process.exit(2)
end
walk("shared")

if #failures > 0 then
	for _, f in failures do
		print("FAIL " .. f)
	end
	print(string.format("check-boundaries: %d problem(s) in %d file(s)", #failures, filesChecked))
	process.exit(1)
end
print(string.format("check-boundaries: ok (%d shared files)", filesChecked))
