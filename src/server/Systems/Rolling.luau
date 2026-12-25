--!strict
-- The heart of the game: a free roll every few seconds. The server owns the timer, the odds and the result.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Pets = require(ReplicatedStorage.Shared.Pets)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Net = require(script.Parent.Net)
local PetService = require(script.Parent.PetService)
local Quests = require(script.Parent.Quests)

local Rolling = {}
local EARLY = 0.1 -- forgives a request that arrives a little too soon; the timer still never runs fast
local readyAt: { [Player]: number } = {}
local rng = Random.new()
local function random(): number
	return rng:NextNumber()
end

-- The island a player rolls from: their choice, or the newest one.
function Rolling.pool(profile: any): number
	return if profile.pool > 0 then math.min(profile.pool, profile.zone) else profile.zone
end

function Rolling.roll(player: Player)
	local profile = Data.get(player)
	local now = os.clock()
	if not profile or now < (readyAt[player] or 0) - EARLY then
		return
	end
	local stats = Economy.stats(player)
	readyAt[player] = math.max(now, readyAt[player] or 0) + stats.rollTime
	profile.rolls += 1
	local bonus = Formulas.bonusRoll(profile.rolls, stats.every)
	local luck = stats.luck * (if bonus then bonus.luck * stats.bonus else 1)
	local zone = Rolling.pool(profile)
	local weather = Economy.weather
	local results, count = {}, {}
	local function tally(kind: string)
		count[kind] = (count[kind] or 0) + 1
	end
	local welcome = profile.rolls == Config.WELCOME
	for _ = 1, stats.hatch do
		local id = Formulas.rollPool(zone, luck, profile.pity, random, if welcome then Config.Rarities.Rare.order else 1)
		local rarity = Pets.Defs[id].rarity
		local order = (Config.Rarities :: any)[rarity].order
		profile.pity = if order >= Config.Rarities.Legendary.order then 0 else profile.pity + 1
		local pet: Formulas.Pet = { id = id, v = Formulas.rollVariant(random, stats.special), s = Formulas.rollSize(random, stats.special) }
		if weather and weather.mutation and random() < weather.hatchChance * stats.mutate then
			pet.m = weather.mutation
		end
		local isNew = not profile.index[id]
		local rare = Formulas.oneIn(pet, luck, stats.special) :: number
		local printed = Formulas.oneIn(pet) :: number
		if printed > profile.bestPull.x then
			profile.bestPull = { x = printed, id = id, v = pet.v, s = pet.s }
			Data.mark(player, "bestPull")
		end
		local uid, sold = PetService.receive(player, profile, pet, isNew)
		table.insert(results, { id = id, v = pet.v, s = pet.s, m = pet.m, new = isNew or nil, uid = uid, sold = sold })
		if rare >= Config.Roll.ANNOUNCE then
			Net.sendAll("RareRoll", player.DisplayName, { id = id, v = pet.v, s = pet.s, m = pet.m }, printed)
		end
		tally("hatch")
		if order >= 4 then
			tally("epic")
		end
		if order >= 5 then
			tally("legendary")
		end
		if order >= 7 then
			tally("secret")
		end
		if pet.s == "Huge" then
			tally("huge")
		end
		if pet.s then
			tally("big")
		end
		local finish = Config.Variants[pet.v or "Normal"].order
		for level, kind in { "shiny", "golden", "rainbow" } do
			if finish >= level then
				tally(kind)
			end
		end
	end
	profile.hatched += #results
	profile.dice += #results * stats.dice
	Data.mark(player, "pity", "hatched", "rolls", "dice")
	Net.send(player, "Rolled", zone, results, if bonus then bonus.name elseif welcome then "BEGINNER'S LUCK!" else nil, stats.rollTime)
	tally("throw")
	if bonus then
		tally(if bonus.id == "lucky" then "lucky" else "rainbowroll")
	end
	for kind, amount in count do
		Quests.track(player, kind, amount)
	end
end

function Rolling.init()
	Net.on("Roll", Rolling.roll)
	Net.on("SetPool", function(player, rawZone)
		local zone = Net.int(rawZone, 0, #Config.Zones)
		local profile = Data.get(player)
		if zone and profile and zone <= profile.zone then
			profile.pool = zone
			Data.mark(player, "pool")
			if zone > 0 then
				Net.notify(player, `Now rolling pets from {Config.Zones[zone].name}.`, "good")
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		readyAt[player] = nil
	end)
end

return Rolling
