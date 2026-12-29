--!strict
-- Routes named actions to handlers (B011). Later milestones register more handlers.

export type Router = {
	handlers: { [string]: (arg: any?) -> () },
	mode: () -> string,
	blocked: boolean,
}

local router = {}

function router.new(mode: () -> string): Router
	return { handlers = {}, mode = mode, blocked = false }
end

function router.on(r: Router, action: string, fn: (arg: any?) -> ())
	r.handlers[action] = fn
end

function router.fire(r: Router, action: string, arg: any?): boolean
	local fn = r.handlers[action]
	if not fn or r.blocked then
		return false
	end
	fn(arg)
	return true
end

-- Next speed in the 1x, 2x, 5x cycle.
function router.nextSpeed(speed: number): number
	if speed == 1 then
		return 2
	elseif speed == 2 then
		return 5
	end
	return 1
end

function router.cycle(ids: { string }, current: string, dir: number): string
	local i = table.find(ids, current) or 1
	return ids[(i - 1 + dir) % #ids + 1]
end

return router
