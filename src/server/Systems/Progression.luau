--!strict
-- The skill tree, star skills and rebirth.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Foundry = require(script.Parent.Foundry)
local Net = require(script.Parent.Net)
local Quests = require(script.Parent.Quests)
local Skills = require(ReplicatedStorage.Shared.Skills)
local Tree = require(ReplicatedStorage.Shared.Tree)
local World = require(script.Parent.World)

local Progression = {}

function Progression.init()
	Economy.onPotion = function(player)
		Quests.track(player, "potion")
	end
	Net.on("BuyNode", function(player, rawId)
		local id = Net.str(rawId, 24)
		local profile = Data.get(player)
		local node = id and Tree.ById[id]
		if not node or not profile or not Tree.canBuy(profile.tree, node.id) or not Economy.spend(player, node.cur, Tree.cost(node)) then
			return
		end
		profile.tree[node.id] = true
		Data.mark(player, "tree")
		Economy.refresh(player)
		Quests.track(player, "upgrade")
	end)
	Net.on("BuySkill", function(player, rawId)
		local id = Net.str(rawId, 24)
		local profile = Data.get(player)
		if not id or not profile or not Skills.canBuy(profile.skills, id, profile.bestZone) or not Economy.spend(player, "tokens", Skills.ById[id].cost) then
			return
		end
		profile.skills[id] = true
		Data.mark(player, "skills")
		Economy.refresh(player)
		Quests.track(player, "talent")
	end)
	Net.on("Rebirth", function(player)
		local profile = Data.get(player)
		if not profile or not Economy.spend(player, "coins", Formulas.rebirthCost(profile.rebirths)) then
			return
		end
		local tokens = Formulas.rebirthTokens(profile.rebirths)
		profile.rebirths += 1
		profile.tokens += tokens
		profile.coins = 0
		profile.zone = Formulas.zoneAfterRebirth(profile.zone, Economy.stats(player).start)
		profile.machines = {}
		profile.foundryStored = 0
		Data.mark(player, "rebirths", "tokens", "coins", "zone", "machines", "foundryStored")
		Economy.addGems(player, Config.Rebirth.gems)
		Economy.refresh(player)
		Economy.updateBoard(player, profile)
		Foundry.redraw(player, profile)
		Quests.track(player, "rebirth", 0)
		World.goto(player, "hub")
		Net.send(player, "Celebrate", "rebirth", `x{Formulas.rebirthMult(profile.rebirths)} everything`, profile.rebirths)
		Net.notify(player, `+{tokens} Star Tokens and +{Config.Rebirth.gems} gems`, "good")
		Data.saveNow(player)
	end)
end

return Progression
