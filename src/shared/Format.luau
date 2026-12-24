--!strict
local Format = {}
local SUFFIX = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc", "Ud", "Dd", "Td", "Qad", "Qid", "Sxd", "Spd", "Ocd", "Nod", "Vg" }

function Format.number(n: number): string
	if n ~= n or n == math.huge then
		return "∞"
	end
	if n < 1000 then
		return if n < 10 and n % 1 > 0.05 then string.format("%.1f", n) else tostring(math.floor(n))
	end
	local tier = math.min(math.floor(math.log10(n) / 3 + 1e-9), #SUFFIX - 1)
	local value = n / 1000 ^ tier
	local digits = if value >= 100 then 0 elseif value >= 10 then 1 else 2
	local scale = 10 ^ digits
	return string.format(`%.{digits}f`, math.floor(value * scale + 1e-6) / scale) .. SUFFIX[tier + 1]
end

function Format.time(seconds: number): string
	seconds = math.max(0, math.floor(seconds))
	if seconds >= 3600 then
		return string.format("%d:%02d:%02d", seconds // 3600, seconds // 60 % 60, seconds % 60)
	end
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

-- Roblox wants odds as percentages, rounded no earlier than four places after the first digit that isn't zero.
function Format.percent(chance: number): string
	local p = chance * 100
	if p <= 0 then
		return "0%"
	end
	local places = math.max(4, 4 - math.floor(math.log10(p) + 1e-9))
	local text = string.format(`%.{places}f`, p)
	return (string.gsub(string.gsub(text, "0+$", ""), "%.$", "")) .. "%"
end

function Format.commas(n: number): string
	local text = string.format("%.0f", n)
	while true do
		local out, count = string.gsub(text, "^(%-?%d+)(%d%d%d)", "%1,%2")
		text = out
		if count == 0 then
			return text
		end
	end
end
-- "1 in 2,500". Huge numbers switch to 2.5B style.
function Format.oneIn(x: number): string
	if x < 10 then
		return "1 in " .. (string.gsub(string.format("%.1f", x), "%.0$", ""))
	end
	return "1 in " .. (if x < 1e9 then Format.commas(math.floor(x + 0.5)) else Format.number(x))
end

-- "Huge Frozen Inverted Mossy Snail"
function Format.petName(pet: any): string
	local name = pet.id
	if pet.v then
		name = `{pet.v} {name}`
	end
	if pet.m then
		name = `{pet.m} {name}`
	end
	return if pet.s then `{pet.s} {name}` else name
end

return Format
