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
local out, health = { "0" }, { "18" }
for zone = 2, count do
	local cost = result.costs[zone]
	if not cost then
		error(`the bot never got close to island {zone}. Try more hours.`)
	end
	table.insert(out, string.format("%.2g", cost))
	table.insert(health, string.format("%.2g", result.hps[zone]))
end
print("Config.ZoneCosts = { " .. table.concat(out, ", ") .. " }")
print("Config.ZoneHp = { " .. table.concat(health, ", ") .. " }")
