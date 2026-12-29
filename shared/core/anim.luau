--!strict
-- Samples clips and chooses which one a character shows (B144, D69). Presentation only.

local clips = require("../data/clips")

export type Track = {
	clip: string,
	t: number,
	once: string?, -- a one-shot clip playing over the base clip
	onceT: number,
	moving: number, -- seconds left before a walker counts as stopped
	ready: boolean?, -- whether a dodge was ready in the last snapshot
}

local anim = {}
anim.clips = clips
anim.BLEND = 0.12

local ZERO = { 0, 0, 0, 0, 0, 0 }

-- Joints each clip touches, so still joints cost nothing.
local used: { [string]: { string } } = {}
local sets: { [string]: { [string]: boolean } } = {}
for name, c in clips do
	local seen, list = {}, {}
	for _, k in c.keys do
		for j in k.pose do
			if not seen[j] then
				seen[j] = true
				table.insert(list, j)
			end
		end
	end
	table.sort(list)
	used[name], sets[name] = list, seen
end
anim.used = used
anim.sets = sets

function anim.clipTime(c: clips.Clip, t: number): number
	if c.loop then
		return t % c.len
	end
	return math.clamp(t, 0, c.len)
end

-- Writes the pose of a clip at time t into out, reusing its tables.
function anim.sample(name: string, t: number, out: clips.Pose): clips.Pose
	local c = clips[name] or clips.idle
	local at = anim.clipTime(c, t)
	local keys = c.keys
	local i = 1
	while i < #keys - 1 and keys[i + 1].t <= at do
		i += 1
	end
	local a, b = keys[i], keys[i + 1]
	local f = math.clamp((at - a.t) / math.max(b.t - a.t, 1e-6), 0, 1)
	f = f * f * (3 - 2 * f)
	for _, j in used[name] or used.idle do
		local p, q = a.pose[j] or ZERO, b.pose[j] or ZERO
		local o = out[j]
		if not o then
			o = { 0, 0, 0, 0, 0, 0 }
			out[j] = o
		end
		for n = 1, 6 do
			local u, v = p[n] or 0, q[n] or 0
			o[n] = u + (v - u) * f
		end
	end
	return out
end

-- The key an uploaded animation for this clip would have in the asset manifest.
function anim.assetKey(name: string): string
	return "anim_" .. name
end

-- Chooses the backend: an uploaded animation when lookup finds one, otherwise the code clip.
function anim.source(name: string, lookup: ((string) -> string?)?): (string, string?)
	local id = if lookup then lookup(anim.assetKey(name)) else nil
	if id and id ~= "" then
		return "asset", id
	end
	return "code", nil
end

function anim.new(phase: number?): Track
	return { clip = "idle", t = phase or 0, once = nil, onceT = 0, moving = 0 }
end

function anim.reset(tr: Track)
	tr.clip, tr.t, tr.once, tr.onceT, tr.moving, tr.ready = "idle", 0, nil, 0, 0, nil
end

function anim.trigger(tr: Track, name: string)
	tr.once, tr.onceT = name, 0
end

-- Notes a combat snapshot row. A dodge starts when its readiness drops.
function anim.observe(tr: Track, row: any)
	if row.dodge ~= nil then
		if tr.ready == true and row.dodge == false then
			anim.trigger(tr, "dodge")
		end
		tr.ready = row.dodge
	end
end

local ACTS: { [string]: string } = { strike = "attack", knockout = "attack", distract = "skill" }

-- Advances a track and returns the clip and time to show.
-- row is the combat snapshot row, if any. speed scales walking.
function anim.advance(
	tr: Track,
	dt: number,
	moved: boolean,
	row: any?,
	carrying: boolean?,
	speed: number?
): (string, number)
	if moved then
		tr.moving = 0.15
	else
		tr.moving = math.max(0, tr.moving - dt)
	end
	local walking = tr.moving > 0
	local state = if row then row.state else "up"
	local name: string
	local scrub: number? = nil
	if row and row.carried then
		name = "carried"
	elseif state ~= nil and state ~= "up" then
		name = "knockout"
	elseif tr.once then
		tr.onceT += dt
		name = tr.once
		scrub = tr.onceT
		if tr.onceT >= clips[name].len then
			tr.once = nil
			name, scrub = if walking then "walk" else "idle", nil
		end
	elseif row and row.act and ACTS[row.act] then
		name = if row.ranged then "skill" else ACTS[row.act]
		-- The wind-up follows the core's progress; the blow lands as the action ends.
		scrub = math.clamp(row.prog or 0, 0, 1) * 0.85 * clips[name].len
	elseif carrying then
		name = if walking then "carry" else "carry_idle"
	else
		name = if walking then "walk" else "idle"
	end
	if state ~= "up" then
		tr.once = nil
	end
	if name ~= tr.clip then
		tr.clip, tr.t = name, 0
	else
		tr.t += dt * (if walking then math.clamp(speed or 1, 0.5, 3) else 1)
	end
	return name, scrub or tr.t
end

-- Seconds between pose updates. Fewer updates for distant and crowded rigs keep phones smooth.
-- Distance is measured on the ground, so zooming the overhead camera out never freezes anyone.
function anim.interval(distance: number, far: boolean?, calm: boolean): number
	if far then
		return math.huge
	elseif distance > 80 then
		return 1 / 10
	elseif calm then
		return 1 / 15
	end
	return 1 / 30
end

return anim
