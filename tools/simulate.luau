-- Balance check: a "sensible player" bot (tools/bot.luau) plays without a break, using the real formulas.
-- `lune run tools/simulate [hours] [seed] [passes]`; "passes" gives the bot every game pass.
local args = require("@lune/process").args
local Bot = require("./bot")
Bot.play({ hours = tonumber(args[1]) or 125, seed = tonumber(args[2]) or 7, passes = args[3] == "passes", log = args[4] or true })
