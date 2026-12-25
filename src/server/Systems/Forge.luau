--!strict
-- Forging, improving and wearing charms.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Charms = require(ReplicatedStorage.Shared.Charms)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Net = require(script.Parent.Net)
local Quests = require(script.Parent.Quests)

local Forge = {}

function Forge.init()
	Net.on("ForgeCharm", function(player, rawId)
		local id = Net.str(rawId, 16)
		local def = id and Charms.ById[id]
		local profile = Data.get(player)
		if not def or not profile then
			return
		end
		local level = profile.charms[def.id] or 0
		if level >= Charms.MAX then
			return
		elseif not Charms.canForge(profile, def) then
			Net.notify(player, "You need more materials for that.", "bad")
			return
		end
		for material, amount in Charms.cost(def, level) do
			profile.mats[material] -= amount
		end
		profile.charms[def.id] = level + 1
		if level == 0 and #profile.worn < Charms.slots(profile) then -- the first ones are put on right away
			table.insert(profile.worn, def.id)
		end
		Data.mark(player, "mats", "charms", "worn")
		Economy.refresh(player)
		Quests.track(player, "charm")
		Net.send(player, "Forged", def.id, level + 1)
	end)
	Net.on("WearCharm", function(player, rawId)
		local id = Net.str(rawId, 16)
		local profile = Data.get(player)
		if not id or not profile or not Charms.ById[id] or not profile.charms[id] then
			return
		end
		local at = table.find(profile.worn, id)
		if at then
			table.remove(profile.worn, at)
		elseif #profile.worn < Charms.slots(profile) then
			table.insert(profile.worn, id)
		else
			Net.notify(player, "All charm slots are taken. Take one off first.", "bad")
			return
		end
		Data.mark(player, "worn")
		Economy.refresh(player)
	end)
end

return Forge
