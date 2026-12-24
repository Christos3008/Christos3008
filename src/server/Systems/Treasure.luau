--!strict
-- One hidden chest per island, opened once per player. A whole world of them pays a pet.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Net = require(script.Parent.Net)
local PetService = require(script.Parent.PetService)
local Quests = require(script.Parent.Quests)

local Treasure = {}

function Treasure.init()
	Net.on("OpenChest", function(player, rawZone)
		local zone = Net.int(rawZone, 1, #Config.Zones)
		local profile = Data.get(player)
		if not zone or not profile or zone > profile.zone or profile.chests[tostring(zone)] then
			return
		end
		if not PetService.near(player, Config.chestPosition(zone), 18) then
			return
		end
		profile.chests[tostring(zone)] = true
		Data.mark(player, "chests")
		Economy.addGems(player, Config.chestGems(zone))
		Quests.track(player, "chest", 0)
		Net.notify(player, `🗝️ Hidden chest found! +{Config.chestGems(zone)} 💎`, "epic")
		local world, found = Config.worldOf(zone), 0
		for index = (world - 1) * Config.PER_WORLD + 1, world * Config.PER_WORLD do
			found += if profile.chests[tostring(index)] then 1 else 0
		end
		if found == Config.PER_WORLD then
			local id = Config.CHEST_PETS[world]
			PetService.give(player, profile, { id = id })
			Net.notifyAll(`🗝️ {player.DisplayName} found every chest of {Config.Worlds[world].name} and got {id}!`, "epic")
		end
	end)
end

return Treasure
