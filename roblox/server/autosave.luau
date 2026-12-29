--!strict
-- Save scheduling (B021, spec 3.17): every 3 real minutes, event saves coalesced for 15 s,
-- a backup every third autosave, and lock renewal when nothing changed.

local lock = require("./lock")

export type Auto = {
	ctx: lock.Ctx,
	handle: lock.Handle,
	snapshot: () -> any,
	interval: number,
	coalesce: number,
	backupEvery: number,
	lastSave: number,
	lastSum: string?,
	due: number?,
	count: number,
	failures: number,
	saving: boolean,
	closed: boolean,
	lost: boolean,
	onState: ((state: string, detail: any?) -> ())?,
}

local autosave = {}

function autosave.new(
	ctx: lock.Ctx,
	h: lock.Handle,
	snapshot: () -> any,
	interval: number,
	coalesce: number,
	backupEvery: number
): Auto
	return {
		ctx = ctx,
		handle = h,
		snapshot = snapshot,
		interval = interval,
		coalesce = coalesce,
		backupEvery = backupEvery,
		lastSave = ctx.now(),
		lastSum = nil,
		due = nil,
		count = 0,
		failures = 0,
		saving = false,
		closed = false,
		lost = false,
	}
end

local function report(a: Auto, state: string, detail: any?)
	if a.onState then
		a.onState(state, detail)
	end
end

function autosave.request(a: Auto)
	if not a.due then
		a.due = a.ctx.now() + a.coalesce
	end
end

local function attempt(a: Auto, release: boolean, periodic: boolean): (boolean, any)
	local payload = a.snapshot()
	local encoded, text = pcall(a.ctx.codec.encode, payload)
	local sum = if encoded then a.ctx.codec.checksum(text) else nil
	local ok: boolean, detail: any
	if periodic and sum and sum == a.lastSum then
		local gone
		ok, gone = lock.renew(a.ctx, a.handle)
		detail = if gone then lock.LOST else nil
	else
		report(a, "saving")
		ok, detail = lock.save(a.ctx, a.handle, payload, release)
		if ok then
			a.lastSum = sum
			if periodic then
				a.count += 1
				if a.count % a.backupEvery == 0 then
					lock.backup(a.ctx, a.handle)
				end
			end
			if a.ctx.envelope.overBudget(detail) then
				warn(string.format("[System Lands] save is %d bytes, over the 200 KB target", detail))
			end
			report(a, "saved", detail)
		end
	end
	return ok, detail
end

local function write(a: Auto, release: boolean, periodic: boolean): (boolean, any)
	if a.lost then
		return false, lock.LOST
	end
	if a.closed or a.saving then
		return false, "Save unavailable"
	end
	a.saving = true
	local ran, ok, detail = pcall(attempt, a, release, periodic)
	if not ran then
		ok, detail = false, "Save error: " .. tostring(ok)
	end
	a.saving = false
	a.lastSave = a.ctx.now()
	if ok then
		a.failures = 0
		a.due = nil
	elseif detail == lock.LOST then
		a.lost = true
		a.due = nil
		report(a, "lost", detail)
	else
		a.failures += 1
		a.due = a.lastSave + math.min(a.coalesce * 2 ^ (a.failures - 1), math.max(a.interval, a.coalesce))
		report(a, if a.failures >= 2 then "warning" else "retry", detail)
	end
	return ok, detail
end

function autosave.tick(a: Auto)
	if a.lost then
		return
	end
	local now = a.ctx.now()
	if now - a.lastSave >= a.interval then
		write(a, false, true)
	elseif a.due and now >= a.due then
		write(a, false, false)
	end
end

function autosave.now(a: Auto): (boolean, any)
	return write(a, false, false)
end

-- Final save that releases the lock.
function autosave.close(a: Auto): (boolean, any)
	local ok, detail = write(a, true, false)
	if ok then
		a.closed = true
	end
	return ok, detail
end

return autosave
