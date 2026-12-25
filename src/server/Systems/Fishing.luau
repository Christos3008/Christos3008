--!strict
-- Fishing. The server picks the bite and the fish; the player's screen runs the reeling game and says whether it was won.
-- Everybody sees the lines in the water through the player attributes Cast (where) and Rod.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Fish = require(ReplicatedStorage.Shared.Fish)
local Boards = require(script.Parent.Boards)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Net = require(script.Parent.Net)
local PetService = require(script.Parent.PetService)
local Quests = require(script.Parent.Quests)

local Fishing = {}
local MIN_REEL = 1.2 -- nobody reels faster than this
local MAX_REEL = 45
local KOI_KINDS = 60 -- for the Golden Koi board
type Line = { spot: Vector3, world: number, zone: number, id: number, bite: number?, fish: Fish.Def? }
local lines: { [Player]: Line } = {}
local rng = Random.new()
local nextId = 0

local function stop(player: Player)
	lines[player] = nil
	player:SetAttribute("Cast", nil)
end

function Fishing.pick(world: number, zone: number, rod: number): Fish.Def
	local roll = rng:NextNumber()
	local pool, chances = Fish.pool(world, zone), Fish.chances(rod)
	for tier = #Fish.Tiers, 2, -1 do
		roll -= chances[tier]
		if roll < 0 and #pool[tier] > 0 then
			return pool[tier][rng:NextInteger(1, #pool[tier])]
		end
	end
	return pool[1][rng:NextInteger(1, #pool[1])]
end

-- Pays for a fish and writes it into the log.
function Fishing.land(player: Player, profile: any, def: Fish.Def)
	local tier = Fish.ByTier[def.tier]
	local trophy = rng:NextNumber() < Fish.TROPHY.chance
	local size = rng:NextNumber(0.6, 1.5)
	local kg = math.max(0.01, def.kg * size * (if trophy then Fish.TROPHY.kg else 1))
	local pearls = math.max(1, math.floor(tier.pearls * (0.6 + size * 0.4) * Fish.WORLD_PEARLS[def.world] * (if trophy then Fish.TROPHY.pearls else 1) * Economy.stats(player).pearls + 0.5))
	local entry = profile.fish[def.name]
	local new = entry == nil
	entry = entry or { n = 0, kg = 0 }
	local record = not new and kg > entry.kg
	entry.n += 1
	entry.kg = math.max(entry.kg, math.floor(kg * 100 + 0.5) / 100)
	profile.fish[def.name] = entry
	Economy.addMaterial(player, "glass", def.tier + (if new then 3 else 0))
	local gems = tier.gems + (if new then Fish.NEW_GEMS * def.tier else 0)
	Data.mark(player, "fish")
	local stats = Economy.stats(player)
	local coins = Config.Zones[math.max(1, profile.zone)].coins * tier.coins * stats.coins
	Economy.addCoins(player, coins)
	Economy.addPearls(player, pearls)
	Economy.addGems(player, gems)
	Quests.track(player, "fish")
	if def.tier >= 5 then
		Quests.track(player, "bigfish")
	end
	Net.send(player, "Caught", { id = def.name, kg = kg, pearls = pearls, gems = gems, coins = coins, new = new, record = record, trophy = trophy })
	if def.tier >= 6 then
		Net.notifyAll(`{player.DisplayName} caught {def.name}! ({Fish.Tiers[def.tier]}, {Fish.kgText(kg)})`, "epic")
	end
	if new then
		local found = Fish.found(profile.fish)
		if found % Fish.STEP == 0 then
			Economy.addTokens(player, 1)
			Economy.addGems(player, Fish.STEP_GEMS)
			Economy.refresh(player)
			Net.notify(player, `{found} kinds of fish! +1 Star Token, +{Fish.STEP_GEMS} gems, and {math.round(Fish.STEP_COINS * 100)}% more coins forever`, "epic")
		end
		if found >= KOI_KINDS then
			Boards.give(player, "koi")
		end
	end
end

function Fishing.init()
	Net.on("Cast", function(player, rawX, rawZ)
		local x, z = Net.int(rawX, -20_000, 20_000), Net.int(rawZ, -20_000, 20_000)
		local profile = Data.get(player)
		if not x or not z or not profile then
			return
		end
		local spot = Vector3.new(x, 0, z)
		if not PetService.near(player, spot, Fish.REACH) or not Fish.water(x, z) or Config.inRaid(spot) then
			return
		end
		local world, zone = Config.locate(spot)
		if zone > profile.bestZone then
			return
		end
		nextId += 1
		local id = nextId
		lines[player] = { spot = spot, world = world, zone = zone, id = id }
		player:SetAttribute("Rod", profile.rod)
		player:SetAttribute("Cast", spot)
		local rod = Fish.Rods[profile.rod]
		task.delay(rng:NextNumber(2.4, 5.5) / rod.speed, function()
			local line = lines[player]
			if line and line.id == id then
				line.bite = os.clock()
				line.fish = Fishing.pick(world, zone, profile.rod)
				Net.send(player, "Bite", line.fish.tier)
			end
		end)
	end)
	Net.on("Reel", function(player, rawWon)
		local line = lines[player]
		local profile = Data.get(player)
		if not line or not profile then
			return
		end
		local fish, bite = line.fish, line.bite
		local near = PetService.near(player, line.spot, Fish.REACH + 14)
		stop(player)
		if rawWon == true and fish and bite and near then
			local took = os.clock() - bite
			if took >= MIN_REEL and took <= MAX_REEL then
				Fishing.land(player, profile, fish)
			end
		end
	end)
	Net.on("BuyRod", function(player)
		local profile = Data.get(player)
		local rod = profile and Fish.Rods[profile.rod + 1]
		if profile and rod and Economy.spend(player, "pearls", rod.cost) then
			profile.rod += 1
			Data.mark(player, "rod")
			player:SetAttribute("Rod", profile.rod)
			Quests.track(player, "rod")
			Net.notify(player, `{rod.name} is yours!`, "epic")
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		lines[player] = nil
	end)
end

return Fishing
