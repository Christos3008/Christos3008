-- Works out what every island should cost so that the last one opens after the given hours of play.
-- `lune run tools/tune [hours] [seed] [log]` prints new Config.ZoneCosts and Config.ZoneHp. Paste them into src/shared/Config.luau.
local args = require("@lune/process").args
local Bot = require("./bot")
local Config = Bot.Config
local hours = tonumber(args[1]) or 120
local count = #Config.Zones

-- The first islands go by quickly, later ones settle into a steady rhythm.
local weights, total = {}, 0
for zone = 2, count do
	weights[zone] = math.min(1, (zone - 1) / 12) ^ 1.6
	total += weights[zone]
end
local targets, clock = {}, 0
for zone = 2, count do
	clock += weights[zone] / total * hours
	targets[zone] = clock
end
Config.ZoneCosts, Config.ZoneHp = { 0 }, { 18 }
local result = Bot.play({ hours = hours * 1.08, seed = tonumber(args[2]) or 7, targets = targets, log = args[3] == "log" })
-- One lucky pet makes an island cheap or dear, so prices and health are evened out with their neighbours.
local function even(values: { number }): { number }
	local out = table.clone(values)
	for zone = 3, count do
		local sum, weight = 0, 0
		for near = math.max(2, zone - 2), math.min(count, zone + 2) do
			local w = 3 - math.abs(near - zone)
			-- on a slope that is the same on both sides of the island, or the ends would bend
			sum += (math.log10(values[near]) + (zone - near) * math.log10(values[math.min(count, zone + 2)] / values[math.max(2, zone - 2)]) / (math.min(count, zone + 2) - math.max(2, zone - 2))) * w
			weight += w
		end
		out[zone] = 10 ^ (sum / weight)
	end
	return out
end
for zone = 2, count do
	if not result.costs[zone] then
		error(`the bot never got close to island {zone}. Try more hours.`)
	end
end
local costs, hps = even(result.costs), even(result.hps)
local out, health = { "0" }, { "18" }
for zone = 2, count do
	table.insert(out, string.format("%.2g", costs[zone]))
	table.insert(health, string.format("%.2g", hps[zone]))
end
print("Config.ZoneCosts = { " .. table.concat(out, ", ") .. " }")
print("Config.ZoneHp = { " .. table.concat(health, ", ") .. " }")
