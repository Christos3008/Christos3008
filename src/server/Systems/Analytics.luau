--!strict
-- Tells the Creator Dashboard (Analytics) how far players get and what they use. Nothing in the game depends on it.
-- Roblox accepts 120 + 20 per player messages a minute; this stays far below, because gems are summed up first.
local AnalyticsService = game:GetService("AnalyticsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Quests = require(script.Parent.Quests)

local Analytics = {}
local FIRST_QUESTS = 24 -- the "first steps" chart
local GEMS_EVERY = 300
local ACTIVITIES = {
	fuse = "Fusing",
	enchant = "Enchanting",
	fish = "Fishing",
	race = "Races",
	raid = "Rift Raids",
	trip = "Expeditions",
	charm = "Charms",
	boss = "Giants",
	meteor = "Titan Meteor",
	star = "Lost Stars",
	collect = "Foundry",
	talent = "Star skills",
	upgrade = "Skill tree",
}
type Notes = { island: number, used: { [string]: boolean }, earned: number, spent: number }
local notes: { [Player]: Notes } = {}

local function send(fn: () -> ())
	local ok, problem = pcall(fn)
	if not ok then
		warn(`[Analytics] {problem}`)
	end
end
-- names may not hold commas or quotes
local function plain(text: string): string
	return (string.gsub(text, "[,\"'\n]", ""))
end
local function step(player: Player, number: number, name: string)
	send(function()
		AnalyticsService:LogOnboardingFunnelStepEvent(player, number, plain(name))
	end)
end
local function island(player: Player, zone: number)
	send(function()
		AnalyticsService:LogFunnelStepEvent(player, "Islands", nil :: any, zone, plain(Config.Zones[zone].name))
	end)
end
local function event(player: Player, name: string, field: string?, value: number?)
	send(function()
		AnalyticsService:LogCustomEvent(player, name, value or 1, if field then { [Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = plain(field) } else nil)
	end)
end
local function gems(player: Player, flow: Enum.AnalyticsEconomyFlowType, amount: number, kind: Enum.AnalyticsEconomyTransactionType, sku: string?)
	local profile = Data.get(player)
	if amount > 0 and profile then
		send(function()
			AnalyticsService:LogEconomyEvent(player, flow, "Gems", amount, math.max(0, profile.gems), kind.Name, sku)
		end)
	end
end
local function sumUp(player: Player)
	local mine = notes[player]
	if mine then
		local earned, spent = mine.earned, mine.spent
		mine.earned, mine.spent = 0, 0
		gems(player, Enum.AnalyticsEconomyFlowType.Source, earned, Enum.AnalyticsEconomyTransactionType.Gameplay)
		gems(player, Enum.AnalyticsEconomyFlowType.Sink, spent, Enum.AnalyticsEconomyTransactionType.Shop)
	end
end

local function onAction(player: Player, kind: string)
	local profile, mine = Data.get(player), notes[player]
	if not profile or not mine then
		return
	end
	if kind == "main" then
		local done = profile.main - 1
		if done >= 1 and done <= FIRST_QUESTS then
			step(player, done + 1, Config.MainQuests[done].text)
		end
	elseif kind == "zone" and profile.bestZone > mine.island then
		mine.island = profile.bestZone
		island(player, profile.bestZone)
	elseif kind == "rebirth" then
		event(player, "Rebirth", nil, profile.rebirths)
	end
	local activity = ACTIVITIES[kind]
	if activity and not mine.used[kind] then -- once per visit
		mine.used[kind] = true
		event(player, "Activity used", activity)
	end
end

-- What Store reports: "Buy clicked", then "Bought".
function Analytics.store(player: Player, what: string, item: any)
	if notes[player] then
		event(player, what, item.name)
		if what == "Bought" and item.gems then
			gems(player, Enum.AnalyticsEconomyFlowType.Source, item.gems, Enum.AnalyticsEconomyTransactionType.IAP, item.key)
			notes[player].earned = math.max(0, notes[player].earned - item.gems)
		end
	end
end

function Analytics.init()
	if RunService:IsStudio() then
		return -- only real players count
	end
	Data.onLoaded(function(player, profile)
		notes[player] = { island = profile.bestZone, used = {}, earned = 0, spent = 0 }
		if profile.main == 1 and profile.rolls == 0 then
			step(player, 1, "Joined")
			island(player, 1)
		end
	end)
	Data.onLeaving(function(player)
		sumUp(player)
		notes[player] = nil
	end)
	local add, spend = Economy.addGems, Economy.spend
	Economy.addGems = function(player: Player, amount: number)
		add(player, amount)
		if notes[player] and amount > 0 then
			notes[player].earned += math.floor(amount)
		end
	end
	Economy.spend = function(player: Player, currency: string, amount: number): boolean
		local paid = spend(player, currency, amount)
		if paid and currency == "gems" and notes[player] then
			notes[player].spent += amount
		end
		return paid
	end
end

function Analytics.start()
	if RunService:IsStudio() then
		return
	end
	local before = Quests.onAction -- Stars put its own in during init
	Quests.onAction = function(player: Player, kind: string, amount: number)
		before(player, kind, amount)
		onAction(player, kind)
	end
	while true do
		task.wait(GEMS_EVERY)
		for _, player in Players:GetPlayers() do
			sumUp(player)
		end
	end
end

return Analytics
