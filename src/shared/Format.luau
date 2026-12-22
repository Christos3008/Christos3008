--!strict
local Format = {}
local SUFFIX = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }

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

function Format.percent(chance: number): string
	if chance < 0.001 then
		return `1 in {Format.number(math.round(1 / chance))}`
	end
	local p = chance * 100
	return if p >= 10 then string.format("%.0f%%", p) elseif p >= 1 then string.format("%.1f%%", p) else string.format("%.2f%%", p)
end

function Format.petName(pet: any): string
	local name = pet.id
	if pet.v then
		name = `{pet.v} {name}`
	end
	return if pet.m then `{pet.m} {name}` else name
end

return Format
