--!strict
-- Seeded, engine-agnostic pseudo-random generator (B002).
-- Uses a 32-bit LCG stepped with 16-bit halves so every product stays exact in a double.
-- The same seed and call sequence always give the same results on every platform.

local MOD = 4294967296 -- 2^32
local MULT = 1664525
local INC = 1013904223

export type Stream = {
	name: string,
	state: number,
	calls: number,
}

export type StreamState = {
	state: number,
	calls: number,
}

local rng = {}

-- Streams named in the save schema (spec 5.3).
rng.STREAM_NAMES = table.freeze({ "combat", "storyteller", "weather", "life", "loot" })

local function toU32(n: number): number
	return math.floor(n) % MOD
end

-- (a * b) mod 2^32 without exceeding exact double precision.
local function mulMod32(a: number, b: number): number
	local aLow = a % 65536
	local aHigh = (a - aLow) / 65536
	local low = aLow * b
	local high = (aHigh * b) % 65536
	return (low + high * 65536) % MOD
end

-- FNV-1a style hash of a string into 32 bits, used to separate named streams.
local function hashString(text: string): number
	local h = 2166136261
	for i = 1, #text do
		h = bit32.bxor(h, string.byte(text, i))
		h = mulMod32(h, 16777619)
	end
	return h
end
rng.hashString = hashString

function rng.newStream(seed: number, name: string): Stream
	local mixed = bit32.bxor(toU32(seed), hashString(name))
	-- Warm up so nearby seeds diverge.
	local state = mixed
	for _ = 1, 4 do
		state = (mulMod32(state, MULT) + INC) % MOD
	end
	return { name = name, state = state, calls = 0 }
end

function rng.nextU32(stream: Stream): number
	stream.state = (mulMod32(stream.state, MULT) + INC) % MOD
	stream.calls += 1
	return stream.state
end

-- Float in [0, 1).
function rng.nextFloat(stream: Stream): number
	return rng.nextU32(stream) / MOD
end

-- Integer in [min, max], inclusive.
function rng.nextInt(stream: Stream, min: number, max: number): number
	assert(max >= min, "rng.nextInt: max must be >= min")
	local span = max - min + 1
	return min + (rng.nextU32(stream) % span)
end

function rng.newStreams(seed: number): { [string]: Stream }
	local streams: { [string]: Stream } = {}
	for _, name in rng.STREAM_NAMES do
		streams[name] = rng.newStream(seed, name)
	end
	return streams
end

function rng.snapshot(streams: { [string]: Stream }): { [string]: StreamState }
	local out: { [string]: StreamState } = {}
	for name, stream in streams do
		out[name] = { state = stream.state, calls = stream.calls }
	end
	return out
end

function rng.restore(saved: { [string]: StreamState }): { [string]: Stream }
	local streams: { [string]: Stream } = {}
	for name, state in saved do
		streams[name] = { name = name, state = toU32(state.state), calls = state.calls }
	end
	return streams
end

return rng
