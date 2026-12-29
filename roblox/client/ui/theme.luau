--!strict
-- Colours and sizes for the interface (B038). Pure data so tests can check contrast.

local theme = {}
theme.colors = {
	panel = { 16, 18, 26 },
	row = { 38, 43, 58 },
	focus = { 38, 96, 164 },
	text = { 255, 255, 255 },
	muted = { 190, 198, 214 },
	accent = { 255, 214, 120 },
	good = { 90, 210, 110 },
	warn = { 240, 180, 60 },
	bad = { 230, 80, 70 },
	danger = { 140, 40, 40 },
} :: { [string]: { number } }

theme.notice = {
	Unaware = { 230, 230, 230 },
	Suspicious = { 250, 220, 90 },
	Investigating = { 250, 150, 50 },
	Alerted = { 240, 70, 60 },
	Searching = { 240, 110, 90 },
	Calm = { 130, 180, 230 },
} :: { [string]: { number } }

theme.TEXT = 16
theme.ROW = 48
theme.GAP = 8

-- Minimum 16 px on phone and 26 px at 1080p (spec 3.19).
function theme.scale(console: boolean, height: number): number
	if console then
		return math.max(1.625, height / 1080 * 1.625)
	end
	return 1
end

local function channel(v: number): number
	local c = v / 255
	return if c <= 0.03928 then c / 12.92 else ((c + 0.055) / 1.055) ^ 2.4
end

function theme.luminance(c: { number }): number
	return 0.2126 * channel(c[1]) + 0.7152 * channel(c[2]) + 0.0722 * channel(c[3])
end

function theme.contrast(a: { number }, b: { number }): number
	local x, y = theme.luminance(a), theme.luminance(b)
	return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05)
end

return theme
