--!strict
-- Server-wide weather and the co-op Titan Meteor.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Pets = require(ReplicatedStorage.Shared.Pets)
local Monsters = require(script.Parent.Monsters)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Net = require(script.Parent.Net)
local PetService = require(script.Parent.PetService)
local Quests = require(script.Parent.Quests)

local Events = {}
local rng = Random.new()
local meteor: Monsters.Monster? = nil
local falling = false
local weatherRun = 0
local calledWeather: { number } = {} -- bought events wait here for their turn
local calledMeteors = 0

local function publishWeather(index: number, endsAt: number)
	Economy.weather = Config.Weather[index]
	workspace:SetAttribute("Weather", index)
	workspace:SetAttribute("WeatherEnds", endsAt)
	for _, player in Players:GetPlayers() do
		Economy.refresh(player)
	end
end

-- Runs one weather event from start to finish. Index 0 clears the sky.
function Events.setWeather(index: number)
	weatherRun += 1
	local run = weatherRun
	local weather = Config.Weather[index] :: any
	publishWeather(index, os.time() + Config.WEATHER_LENGTH)
	if not weather then
		return
	end
	Net.notifyAll(`{weather.icon} {weather.id}! {weather.text}`, "epic")
	for _ = 1, Config.WEATHER_LENGTH // 10 do
		task.wait(10)
		if weatherRun ~= run then
			return
		end
		if weather.mutation then
			for _, player in Players:GetPlayers() do
				PetService.fieldMutate(player, weather.mutation, weather.fieldChance)
			end
		end
	end
	publishWeather(0, 0)
end

local function buildMeteor(): Model
	local model = Instance.new("Model")
	model.Name = "Titan Meteor"
	local base = CFrame.new(Config.METEOR_POS + Vector3.new(0, 8, 0))
	local function part(shape: Enum.PartType, size: number, cf: CFrame, color: Color3, material: Enum.Material): Part
		local p = Instance.new("Part")
		p.Shape = shape
		p.Size = Vector3.one * size
		p.CFrame = base * cf
		p.Color = color
		p.Material = material
		p.Anchored = true
		p.CanTouch = false
		p.Parent = model
		return p
	end
	model.PrimaryPart = part(Enum.PartType.Ball, 20, CFrame.identity, Color3.fromRGB(62, 54, 78), Enum.Material.Slate)
	for i = 1, 14 do
		local a, b = i * 2.4, math.acos(1 - 2 * (i - 0.5) / 14)
		local dir = Vector3.new(math.sin(b) * math.cos(a), math.cos(b), math.sin(b) * math.sin(a))
		part(
			Enum.PartType.Block,
			4.4,
			CFrame.lookAt(dir * 8.6, dir * 20) * CFrame.Angles(0.6, 0.6, i),
			if i % 2 == 0 then Color3.fromRGB(90, 240, 255) else Color3.fromRGB(80, 68, 100),
			if i % 2 == 0 then Enum.Material.Neon else Enum.Material.Slate
		)
	end
	return model
end

local function onMeteorDeath(rock: Monsters.Monster)
	meteor = nil
	workspace:SetAttribute("MeteorEnds", 0)
	Net.sendAll("Meteor", "destroyed", rock.position)
	local ranking = {}
	for player, damage in rock.damage do
		if player.Parent == Players and Data.get(player) then
			table.insert(ranking, { player = player, damage = damage })
		end
	end
	table.sort(ranking, function(a, b)
		return a.damage > b.damage
	end)
	for place, entry in ranking do
		local player = entry.player
		local profile = Data.get(player)
		-- Mostly the same for everyone, so new players profit from joining in.
		local bonus = if place == 1 then 1.5 elseif place <= 3 then 1.25 else 1
		bonus *= Economy.stats(player).meteor
		local coins = Config.Zones[profile.zone].coins * 120 * Economy.stats(player).coins * bonus
		local gems = math.floor(60 * bonus * Economy.stats(player).gems)
		Economy.addCoins(player, coins)
		Economy.addGems(player, gems)
		Economy.addTokens(player, 1)
		Economy.addMaterial(player, "bits", 6 * bonus)
		local potions = { "coins", "luck", "power" }
		Economy.addPotion(player, potions[rng:NextInteger(1, 3)], 1)
		Net.send(player, "Loot", { { p = rock.position, c = coins, g = gems, big = true } })
		Quests.track(player, "meteor")
		if rng:NextNumber() < Config.METEOR_PET_CHANCE and PetService.count(profile) < Economy.stats(player).storage then
			local id = Pets.Meteor[rng:NextInteger(1, #Pets.Meteor)]
			PetService.give(player, profile, { id = id })
			Net.notifyAll(`☄️ {player.DisplayName} found an Exclusive {id} in the meteor!`, "epic")
		else
			Net.notify(player, `☄️ Meteor destroyed! You placed #{place}: +{gems} 💎, a Star Token and a potion`, "epic")
		end
	end
end

-- A called meteor is easier, so it can be beaten by a few players.
function Events.spawnMeteor(easy: boolean?)
	if meteor or falling then
		return
	end
	local power = 0
	for _, player in Players:GetPlayers() do
		if Data.get(player) then
			power += Economy.power(player)
		end
	end
	if power == 0 then
		return
	end
	falling = true
	Net.notifyAll("☄️ A Titan Meteor is falling on the hub! Everyone attack!", "epic")
	Net.sendAll("Meteor", "falling", Config.METEOR_POS)
	task.wait(5)
	falling = false
	-- Needs about half the server's firepower for the full duration.
	local rock = Monsters.addMeteor(power * Config.METEOR_LENGTH * (if easy then 0.2 else 0.35), Config.METEOR_POS + Vector3.new(0, 2, 0), buildMeteor(), onMeteorDeath)
	meteor = rock
	workspace:SetAttribute("MeteorEnds", os.time() + Config.METEOR_LENGTH)
	task.wait(Config.METEOR_LENGTH)
	if meteor == rock then
		meteor = nil
		Monsters.remove(rock)
		workspace:SetAttribute("MeteorEnds", 0)
		Net.notifyAll("The Titan Meteor crumbled to dust. Gather more friends next time!", "bad")
	end
end

-- Starts an event as soon as nothing else of its kind is going on. name: "meteor" or a weather id.
function Events.call(name: string)
	if name == "meteor" then
		calledMeteors += 1
		return
	end
	for index, weather in Config.Weather :: { any } do
		if weather.id == name then
			table.insert(calledWeather, index)
		end
	end
end
function Events.waiting(): number
	return calledMeteors + #calledWeather
end

-- A random event, never the same twice in a row. The best ones have a smaller weight.
local function pickWeather(last: number): number
	local total = 0
	for index, weather in Config.Weather :: { any } do
		total += if index == last then 0 else weather.weight or 1
	end
	local roll = rng:NextNumber() * total
	for index, weather in Config.Weather :: { any } do
		if index ~= last then
			roll -= weather.weight or 1
			if roll <= 0 then
				return index
			end
		end
	end
	return if last == 1 then 2 else 1
end

function Events.start()
	workspace:SetAttribute("Weather", 0)
	workspace:SetAttribute("MeteorEnds", 0)
	task.spawn(function()
		while true do
			local nextAt = os.time() + Config.METEOR_INTERVAL
			workspace:SetAttribute("NextMeteor", nextAt)
			while os.time() < nextAt do
				task.wait(1)
				if calledMeteors > 0 and not meteor and not falling then
					calledMeteors -= 1
					Events.spawnMeteor(true)
				end
			end
			Events.spawnMeteor()
		end
	end)
	local last = 0
	while true do
		local clearUntil = os.time() + Config.WEATHER_CLEAR
		while os.time() < clearUntil and #calledWeather == 0 do
			task.wait(1)
		end
		local called = table.remove(calledWeather, 1)
		local index = called or pickWeather(last)
		last = index
		Events.setWeather(index)
	end
end

return Events
