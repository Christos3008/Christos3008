--!strict
-- Test tools. They work in Studio, or live for the user ids listed in Config.DEV_USER_IDS.
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Events = require(script.Parent.Events)
local Foundry = require(script.Parent.Foundry)
local Giants = require(script.Parent.Giants)
local Net = require(script.Parent.Net)
local Pets = require(ReplicatedStorage.Shared.Pets)
local PetService = require(script.Parent.PetService)

local Dev = {}
local function allowed(player: Player): boolean
	return RunService:IsStudio() or table.find(Config.DEV_USER_IDS, player.UserId) ~= nil
end

local COMMANDS: { [string]: (Player, any) -> () } = {
	Coins = function(player, profile)
		Economy.addCoins(player, math.max(10_000, profile.coins * 9))
	end,
	Gems = function(player)
		Economy.addGems(player, 5_000)
	end,
	Dice = function(player, profile)
		profile.dice = math.max(500, profile.dice * 5)
		Data.mark(player, "dice")
	end,
	Tokens = function(player, profile)
		profile.tokens += 25
		Data.mark(player, "tokens")
	end,
	Pets = function(player, profile)
		for _ = 1, 5 do
			PetService.give(player, profile, { id = Pets.Order[math.random(#Pets.Order)] })
		end
	end,
	Island = function(player, profile)
		profile.zone = math.min(#Config.Zones, profile.zone + 1)
		profile.bestZone = math.max(profile.bestZone, profile.zone)
		Data.mark(player, "zone", "bestZone")
		PetService.growPaid(player, profile)
	end,
	Shards = function(player, profile)
		profile.shards += 100
		Data.mark(player, "shards")
	end,
	Giant = function(_, profile)
		Giants.summon(profile.zone)
	end,
	Weather = function()
		Events.setWeather(math.random(#Config.Weather))
	end,
	Machines = function(player, profile) -- the whole foundry
		for index in Config.Machines do
			local key = tostring(index)
			profile.machines[key] = math.max(1, profile.machines[key] or 0)
		end
		Data.mark(player, "machines")
		Economy.refresh(player)
		Foundry.redraw(player, profile)
	end,
	Trips = function(player, profile) -- every boat is back right now
		for _, trip in profile.trips do
			trip.t = os.time()
		end
		profile.offersAt = 0
		Data.mark(player, "trips", "offersAt")
	end,
	Meteor = function()
		Events.spawnMeteor()
	end,
	Reset = function(player, _)
		Data.reset(player)
		Economy.refresh(player)
		Foundry.redraw(player, Data.get(player))
	end,
}

function Dev.init()
	Data.onLoaded(function(player)
		if allowed(player) then
			player:SetAttribute("Dev", true)
		end
	end)
	Net.on("Dev", function(player, rawName)
		local name = Net.str(rawName, 16)
		local profile = Data.get(player)
		local command = name and COMMANDS[name]
		if allowed(player) and command and profile then
			command(player, profile)
		end
	end)
end

return Dev
