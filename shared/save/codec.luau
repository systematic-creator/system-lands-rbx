--!strict
-- Canonical JSON encoding and checksum for saves. Keys are sorted so equal data gives equal bytes.
-- Empty tables encode as {} and decode as empty tables, which work as either lists or maps.

local rng = require("../core/rng")

local codec = {}

local ESC: { [string]: string } =
	{ ['"'] = '\\"', ["\\"] = "\\\\", ["\n"] = "\\n", ["\r"] = "\\r", ["\t"] = "\\t" }

local function esc(c: string): string
	return ESC[c] or string.format("\\u%04x", string.byte(c))
end

local function enc(v: any, out: { string }, depth: number)
	assert(depth < 40, "save data too deep")
	local t = type(v)
	if t == "string" then
		table.insert(out, '"' .. string.gsub(v, '[%c"\\]', esc) .. '"')
	elseif t == "number" then
		assert(v == v and v ~= math.huge and v ~= -math.huge, "save number must be finite")
		if v % 1 == 0 and math.abs(v) < 1e15 then
			table.insert(out, string.format("%d", v))
		else
			table.insert(out, string.format("%.17g", v))
		end
	elseif t == "boolean" then
		table.insert(out, if v then "true" else "false")
	elseif t == "table" then
		local n = 0
		local isList = true
		for k in v do
			n += 1
			if type(k) ~= "number" then
				isList = false
			end
		end
		if isList and n > 0 then
			assert(n == #v, "sparse list in save data")
			table.insert(out, "[")
			for i = 1, n do
				if i > 1 then
					table.insert(out, ",")
				end
				enc(v[i], out, depth + 1)
			end
			table.insert(out, "]")
		else
			local keys = {}
			for k in v do
				assert(type(k) == "string", "mixed keys in save data")
				table.insert(keys, k)
			end
			table.sort(keys)
			table.insert(out, "{")
			for i, k in keys do
				if i > 1 then
					table.insert(out, ",")
				end
				enc(k, out, depth + 1)
				table.insert(out, ":")
				enc(v[k], out, depth + 1)
			end
			table.insert(out, "}")
		end
	else
		error("cannot save a " .. t)
	end
end

function codec.encode(v: any): string
	local out = {}
	enc(v, out, 0)
	return table.concat(out)
end

local UNESC: { [string]: string } =
	{ n = "\n", r = "\r", t = "\t", b = "\b", f = "\f", ['"'] = '"', ["\\"] = "\\", ["/"] = "/" }

local function decodeRaw(s: string): any
	local i = 1
	local function ws()
		i = string.find(s, "[^ \n\r\t]", i) or #s + 1
	end
	local function str(): string
		i += 1
		local parts = {}
		while true do
			local j = string.find(s, '["\\]', i)
			assert(j, "unterminated string")
			table.insert(parts, string.sub(s, i, j - 1))
			if string.sub(s, j, j) == '"' then
				i = j + 1
				return table.concat(parts)
			end
			local c = string.sub(s, j + 1, j + 1)
			if c == "u" then
				local code = tonumber(string.sub(s, j + 2, j + 5), 16)
				assert(code, "bad escape")
				table.insert(parts, utf8.char(code))
				i = j + 6
			else
				assert(UNESC[c], "bad escape")
				table.insert(parts, UNESC[c])
				i = j + 2
			end
		end
	end
	local function val(depth: number): any
		assert(depth < 40, "too deep")
		ws()
		local c = string.sub(s, i, i)
		if c == '"' then
			return str()
		elseif c == "{" then
			i += 1
			local t = {}
			ws()
			if string.sub(s, i, i) == "}" then
				i += 1
				return t
			end
			while true do
				ws()
				assert(string.sub(s, i, i) == '"', "expected key")
				local k = str()
				ws()
				assert(string.sub(s, i, i) == ":", "expected :")
				i += 1
				t[k] = val(depth + 1)
				ws()
				local d = string.sub(s, i, i)
				i += 1
				if d == "}" then
					return t
				end
				assert(d == ",", "expected ,")
			end
		elseif c == "[" then
			i += 1
			local t = {}
			ws()
			if string.sub(s, i, i) == "]" then
				i += 1
				return t
			end
			while true do
				table.insert(t, val(depth + 1))
				ws()
				local d = string.sub(s, i, i)
				i += 1
				if d == "]" then
					return t
				end
				assert(d == ",", "expected ,")
			end
		elseif string.sub(s, i, i + 3) == "true" then
			i += 4
			return true
		elseif string.sub(s, i, i + 4) == "false" then
			i += 5
			return false
		elseif string.sub(s, i, i + 3) == "null" then
			i += 4
			return nil
		end
		local num = string.match(s, "^-?%d+%.?%d*[eE]?[-+]?%d*", i)
		local n = num and tonumber(num)
		assert(num and n, "unexpected character")
		i += #num
		return n
	end
	local v = val(0)
	ws()
	assert(i > #s, "trailing data")
	return v
end

function codec.decode(s: any): (any, string?)
	if type(s) ~= "string" then
		return nil, "save payload is not text"
	end
	local ok, v = pcall(decodeRaw, s)
	if not ok then
		return nil, "corrupt save payload"
	end
	return v, nil
end

function codec.checksum(s: string): string
	return string.format("%08x-%d", rng.hashString(s), #s)
end

function codec.copy(v: any): any
	if type(v) ~= "table" then
		return v
	end
	local out = {}
	for k, x in v do
		out[k] = codec.copy(x)
	end
	return out
end

return codec
