--!strict
-- Test tools. They work in Studio, or live for the user ids listed in Config.DEV_USER_IDS.
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Events = require(script.Parent.Events)
local Foundry = require(script.Parent.Foundry)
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
	Tokens = function(player, profile)
		profile.tokens += 25
		Data.mark(player, "tokens")
	end,
	Pets = function(player, profile)
		for _ = 1, 5 do
			PetService.give(player, profile, { id = Pets.Order[math.random(#Pets.Order)] })
		end
	end,
	Weather = function()
		Events.setWeather(math.random(#Config.Weather))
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
