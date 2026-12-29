--!strict
-- Default bindings (B011, spec 3.18). Key names are strings so this table can be tested and remapped.

local bindings = {}

-- Controller, direct control.
bindings.direct = {
	ButtonSelect = "view",
	ButtonR3 = "toggleFirst",
	DPadDown = "pause",
	DPadRight = "speed",
	DPadLeft = "sprint",
	ButtonL1 = "prev",
	ButtonR1 = "next",
	ButtonR2 = "orders",
	ButtonB = "cancel",
	DPadUp = "pack",
	ButtonA = "interact",
	ButtonX = "attackDown",
	ButtonY = "inspect",
} :: { [string]: string }

-- Controller, top-down.
bindings.top = {
	ButtonSelect = "view",
	DPadDown = "pause",
	DPadLeft = "rotateLeft",
	DPadRight = "rotateRight",
	ButtonL1 = "prev",
	ButtonR1 = "next",
	ButtonA = "confirm",
	ButtonB = "cancel",
	ButtonX = "orders",
	ButtonY = "inspect",
	ButtonR3 = "sneak",
	DPadUp = "pack",
} :: { [string]: string }

-- While the Orders list is open.
bindings.menu = {
	DPadUp = "menuUp",
	DPadDown = "menuDown",
	ButtonA = "menuConfirm",
	ButtonB = "cancel",
	ButtonX = "cancel",
	ButtonL1 = "tabPrev",
	ButtonR1 = "tabNext",
	DPadLeft = "sidePrev",
	DPadRight = "sideNext",
	ButtonL2 = "memberPrev",
	ButtonR2 = "memberNext",
	ButtonY = "menuPause",
} :: { [string]: string }

-- Basic developer mapping for keyboard.
bindings.keyboard = {
	V = "view",
	F = "toggleFirst",
	Space = "pause",
	T = "speed",
	LeftShift = "sprint",
	Tab = "next",
	Q = "rotateLeft",
	E = "rotateRight",
	O = "orders",
	X = "cancel",
	G = "all",
	I = "pack",
	R = "interact",
	J = "attackDown",
	K = "blockDown",
	M = "gameMenu",
	C = "sneak",
	Y = "inspect",
} :: { [string]: string }

-- Buttons that do one thing on a tap and another on a hold (D63). Values are the tap and hold actions.
bindings.hold = {
	DPadUp = { tap = "pack", hold = "gameMenu", seconds = 0.5 },
} :: { [string]: { tap: string, hold: string, seconds: number } }

-- Actions fired when a held key is let go.
bindings.release =
	{ attackDown = "attackUp", blockDown = "blockUp", orders = "ordersUp" } :: { [string]: string }

-- Keyboard inside menus.
bindings.keyboardMenu = {
	Up = "menuUp",
	W = "menuUp",
	Down = "menuDown",
	S = "menuDown",
	Return = "menuConfirm",
	KeypadEnter = "menuConfirm",
	Space = "menuConfirm",
	X = "cancel",
	Backspace = "cancel",
	O = "cancel",
	Q = "tabPrev",
	Left = "sidePrev",
	E = "tabNext",
	Right = "sideNext",
	P = "menuPause",
} :: { [string]: string }

-- Roblox keeps the Menu button and Escape for its own menu.
bindings.RESERVED = { ButtonStart = true, Escape = true } :: { [string]: boolean }

function bindings.isPad(inputType: string): boolean
	return string.sub(inputType, 1, 7) == "Gamepad"
end

function bindings.keyAction(mode: string, key: string): string?
	if bindings.RESERVED[key] then
		return nil
	end
	return if mode == "menu" then bindings.keyboardMenu[key] else bindings.keyboard[key]
end

function bindings.action(mode: string, key: string): string?
	if bindings.RESERVED[key] then
		return nil
	end
	local map = if mode == "menu"
		then bindings.menu
		elseif mode == "top" then bindings.top
		else bindings.direct
	return map[key]
end

return bindings
