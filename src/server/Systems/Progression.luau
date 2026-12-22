--!strict
-- Gem upgrades, rebirth and the Star Token talent tree.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Foundry = require(script.Parent.Foundry)
local Net = require(script.Parent.Net)
local Quests = require(script.Parent.Quests)
local World = require(script.Parent.World)

local Progression = {}

local function buy(list: { any }, field: string, currency: string, quest: string)
	return function(player: Player, rawId: unknown)
		local id = Net.str(rawId, 24)
		local profile = Data.get(player)
		local def = id and Formulas.levelOf(list, id)
		if not def or not profile then
			return
		end
		local level = profile[field][id] or 0
		if level >= def.max or not Economy.spend(player, currency, Formulas.upgradeCost(def, level)) then
			return
		end
		profile[field][id] = level + 1
		Data.mark(player, field)
		Economy.refresh(player)
		Quests.track(player, quest)
	end
end

function Progression.init()
	Net.on("BuyUpgrade", buy(Config.Upgrades, "upgrades", "gems", "upgrade"))
	Net.on("BuyTalent", buy(Config.Talents, "talents", "tokens", "talent"))
	Net.on("Rebirth", function(player)
		local profile = Data.get(player)
		if not profile or not Economy.spend(player, "coins", Formulas.rebirthCost(profile.rebirths)) then
			return
		end
		local tokens = Formulas.rebirthTokens(profile.rebirths)
		profile.rebirths += 1
		profile.tokens += tokens
		profile.coins = 0
		profile.zone = math.min(profile.zone, 1 + (profile.talents.tStart or 0))
		profile.machines = {}
		profile.foundryStored = 0
		Data.mark(player, "rebirths", "tokens", "coins", "zone", "machines", "foundryStored")
		Economy.addGems(player, Config.Rebirth.gems)
		Economy.refresh(player)
		Economy.updateBoard(player, profile)
		Foundry.redraw(player, profile)
		Quests.track(player, "rebirth", 0)
		World.goto(player, "hub")
		Net.notify(player, `🌟 Rebirth {profile.rebirths}! +{tokens} Star Tokens, everything is now x{Formulas.rebirthMult(profile.rebirths)}`, "epic")
		Data.saveNow(player)
	end)
end

return Progression
