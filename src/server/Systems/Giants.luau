--!strict
-- Every island with players on it is visited by a giant now and then. Everyone who helps to beat it is paid, and it is
-- the only place Boss Shards (for enchants) come from.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local MonsterModel = require(ReplicatedStorage.Shared.MonsterModel)
local Pets = require(ReplicatedStorage.Shared.Pets)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Monsters = require(script.Parent.Monsters)
local Net = require(script.Parent.Net)
local PetService = require(script.Parent.PetService)
local Quests = require(script.Parent.Quests)

local Giants = {}
local BOSS = Config.Boss
local rng = Random.new()
local active: { [number]: { giant: Monsters.Monster, leaves: number } } = {}
local nextVisit: { [number]: number } = {}

local function onDeath(giant: Monsters.Monster)
	active[giant.zone] = nil
	local zone = Config.Zones[giant.zone]
	local world = Config.worldOf(giant.zone)
	for player, damage in giant.damage do
		local profile = Data.get(player)
		if player.Parent ~= Players or not profile or damage < giant.maxHp * BOSS.MIN_SHARE then
			continue
		end
		local stats = Economy.stats(player)
		local coins = zone.coins * BOSS.COINS * stats.coins
		local gems = math.floor(BOSS.GEMS * stats.gems)
		local shards = math.max(1, math.floor(BOSS.SHARDS * stats.shards + rng:NextNumber()))
		Economy.addCoins(player, coins)
		Economy.addGems(player, gems)
		profile.shards += shards
		Data.mark(player, "shards")
		Net.send(player, "Loot", { { p = giant.position, c = coins, g = gems, big = true } })
		Economy.addMaterial(player, "teeth", 1 + (if giant.damage[player] > giant.maxHp * 0.4 then 1 else 0))
		Quests.track(player, "boss")
		if rng:NextNumber() < BOSS.PET_CHANCE and PetService.count(profile) < stats.storage then
			local id = Pets.Boss[world]
			PetService.give(player, profile, { id = id })
			Net.notifyAll(`👑 {player.DisplayName} earned an Exclusive {id} from {MonsterModel.name(giant.zone, "Giant")}!`, "epic")
		else
			Net.notify(player, `👑 {MonsterModel.name(giant.zone, "Giant")} is down! +{shards} Boss Shards and {gems} 💎`, "epic")
		end
	end
end

function Giants.summon(zone: number)
	if active[zone] then
		return
	end
	local players = math.max(1, Monsters.population(zone))
	local hp = Config.Zones[zone].hp * (BOSS.HP + BOSS.HP_PER_PLAYER * (players - 1))
	active[zone] = { giant = Monsters.addGiant(zone, hp, onDeath), leaves = os.clock() + BOSS.LENGTH }
	nextVisit[zone] = os.clock() + BOSS.EVERY
	workspace:SetAttribute(`Giant{zone}`, os.time() + BOSS.LENGTH)
end

function Giants.start()
	while true do
		task.wait(1)
		local now = os.clock()
		for zone in Config.Zones do
			local visit = active[zone]
			if visit and now > visit.leaves then
				active[zone] = nil
				Monsters.remove(visit.giant)
			elseif Monsters.population(zone) > 0 and not visit then
				if not nextVisit[zone] then
					nextVisit[zone] = now + 45
				elseif now >= nextVisit[zone] then
					Giants.summon(zone)
				end
			end
		end
	end
end

return Giants
