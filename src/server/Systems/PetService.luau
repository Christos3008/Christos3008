--!strict
-- Hatching, equipping, fusing, levelling and deleting pets.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Format = require(ReplicatedStorage.Shared.Format)
local Pets = require(ReplicatedStorage.Shared.Pets)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Net = require(script.Parent.Net)
local Quests = require(script.Parent.Quests)

local PetService = {}
PetService.isTrading = function(_player: Player): boolean -- replaced by Trading
	return false
end

local rng = Random.new()
local function roll(): number
	return rng:NextNumber()
end

function PetService.count(profile: any): number
	local n = 0
	for _ in profile.pets do
		n += 1
	end
	return n
end

-- Publishes the equipped team so every client can draw it.
local function publish(player: Player, profile: any)
	local list = {}
	for _, uid in profile.equipped do
		local pet = profile.pets[uid]
		if pet then
			table.insert(list, { pet.id, pet.v or "", pet.m or "" })
		end
	end
	player:SetAttribute("Team", HttpService:JSONEncode(list))
end
local function teamChanged(player: Player, profile: any)
	Data.mark(player, "equipped")
	publish(player, profile)
	Economy.refresh(player)
	Quests.track(player, "equipped", 0)
end

function PetService.give(player: Player, profile: any, pet: Formulas.Pet): string
	local uid = tostring(profile.nextPet)
	profile.nextPet += 1
	if Pets.Defs[pet.id].zone == 0 then
		pet.z = math.max(pet.z or 0, profile.bestZone)
	end
	profile.pets[uid] = pet
	Data.markPet(player, uid)
	Data.mark(player, "nextPet")
	if not profile.index[pet.id] then
		profile.index[pet.id] = true
		Data.mark(player, "index")
		Quests.track(player, "index", 0)
	end
	return uid
end
-- Removes a pet, unequipping it if needed. Returns true if the team changed.
function PetService.take(player: Player, profile: any, uid: string): boolean
	profile.pets[uid] = nil
	Data.markPet(player, uid)
	local at = table.find(profile.equipped, uid)
	if at then
		table.remove(profile.equipped, at)
		return true
	end
	return false
end
PetService.teamChanged = teamChanged

-- Pets bought with Robux stay useful: they grow every time their owner reaches a new island.
function PetService.growPaid(player: Player, profile: any)
	for uid, pet in profile.pets do
		if Pets.isPaid(pet.id) and (pet.z or 0) < profile.bestZone then
			pet.z = profile.bestZone
			Data.markPet(player, uid)
		end
	end
	Economy.refresh(player)
end

function PetService.equipBest(player: Player)
	local profile = Data.get(player)
	if not profile then
		return
	end
	local best = Formulas.bestPets(profile.pets)
	local slots = Economy.stats(player).slots
	profile.equipped = {}
	for i = 1, math.min(slots, #best) do
		profile.equipped[i] = best[i]
	end
	teamChanged(player, profile)
end

function PetService.addXp(player: Player, amount: number)
	local profile = Data.get(player)
	if not profile then
		return
	end
	local levelled = false
	for _, uid in profile.equipped do
		local pet = profile.pets[uid]
		local level = pet.lv or 1
		if level < Config.PET_MAX_LEVEL then
			pet.xp = (pet.xp or 0) + amount * Economy.stats(player).xp
			if pet.xp >= Formulas.petXpNeeded(level) then
				pet.xp -= Formulas.petXpNeeded(level)
				pet.lv = level + 1
				levelled = true
				Data.markPet(player, uid)
			end
		end
	end
	if levelled then
		Economy.refresh(player)
	end
end

-- Weather can mutate an equipped pet that has no mutation yet.
function PetService.fieldMutate(player: Player, mutation: string, chance: number)
	local profile = Data.get(player)
	if not profile or PetService.isTrading(player) then
		return
	end
	for _, uid in profile.equipped do
		local pet = profile.pets[uid]
		if not pet.m and roll() < chance * Economy.stats(player).mutate then
			pet.m = mutation
			Data.markPet(player, uid)
			teamChanged(player, profile)
			Net.notify(player, `{(Config.Mutations :: any)[mutation].icon} Your {pet.id} became {string.upper(mutation)}!`, "epic")
		end
	end
end

local function near(player: Player, position: Vector3, range: number): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return root ~= nil and root:IsA("BasePart") and (root.Position - position).Magnitude <= range
end
PetService.near = near

local function hatch(player: Player, rawEgg: unknown, rawCount: unknown)
	local egg = Net.int(rawEgg, 1, #Pets.ByEgg)
	local wanted = Net.int(rawCount, 1, 11)
	local profile = Data.get(player)
	if not egg or not wanted or not profile or egg > profile.zone then
		return
	end
	if not near(player, Config.eggPosition(egg), 40) then
		Net.notify(player, "Get closer to the egg.", "bad")
		return
	end
	local stats = Economy.stats(player)
	local price = Formulas.eggCost(egg, stats)
	local room = stats.storage - PetService.count(profile)
	if room < 1 then
		Net.notify(player, "Your backpack is full! Fuse or release some pets.", "bad")
		return
	end
	-- Hatch as many as were asked for, limited by upgrades, space and coins.
	local affordable = math.floor(profile.coins / price)
	local count = math.max(1, math.min(wanted, stats.hatch, room, affordable))
	if not Economy.spend(player, "coins", price * count) then
		return
	end
	local weather = Economy.weather
	local results = {}
	for _ = 1, count do
		local id = Formulas.rollEgg(egg, stats.luck, profile.pity, roll)
		local rarity = Pets.Defs[id].rarity
		local order = (Config.Rarities :: any)[rarity].order
		profile.pity = if order >= 5 then 0 else profile.pity + 1
		local pet: Formulas.Pet = { id = id, v = Formulas.rollVariant(roll, stats.golden) }
		if weather and weather.mutation and roll() < weather.hatchChance * stats.mutate then
			pet.m = weather.mutation
		end
		local isNew = not profile.index[id]
		PetService.give(player, profile, pet)
		table.insert(results, { id = id, v = pet.v, m = pet.m, new = isNew })
		if order >= 6 or pet.v == "Rainbow" then
			Net.notifyAll(`🎉 {player.DisplayName} hatched a {rarity} {Format.petName(pet)}!`, "epic")
		end
	end
	profile.hatched += count
	Data.mark(player, "pity", "hatched")
	Net.send(player, "Hatched", egg, results)
	Quests.track(player, "hatch", count)
	-- New players shouldn't need to discover the equip button before they feel stronger.
	if #profile.equipped < stats.slots and profile.hatched <= 10 then
		PetService.equipBest(player)
	end
end

local function matching(profile: any, target: Formulas.Pet, exceptUid: string): { string }
	local list = {}
	for uid, pet in profile.pets do
		if uid ~= exceptUid and pet.id == target.id and pet.v == target.v and not pet.lock then
			table.insert(list, uid)
		end
	end
	-- Use up the least valuable copies first.
	table.sort(list, function(a, b)
		local pa, pb = Formulas.petPower(profile.pets[a]), Formulas.petPower(profile.pets[b])
		if pa == pb then
			return a < b
		end
		return pa < pb
	end)
	return list
end

local function fuse(player: Player, rawUid: unknown)
	local uid = Net.str(rawUid, 16)
	local profile = Data.get(player)
	local pet = profile and uid and profile.pets[uid]
	if not pet or pet.v == "Rainbow" or PetService.isTrading(player) then
		return
	end
	local copies = matching(profile, pet, uid :: string)
	local needed = Config.FUSE_COUNT - 1
	if #copies < needed then
		Net.notify(player, `You need {needed - #copies} more unlocked {Format.petName({ id = pet.id, v = pet.v })}.`, "bad")
		return
	end
	-- The chosen pet survives with its level and mutation.
	for i = 1, needed do
		PetService.take(player, profile, copies[i])
	end
	pet.v = if pet.v == "Golden" then "Rainbow" else "Golden"
	Data.markPet(player, uid :: string)
	teamChanged(player, profile)
	Quests.track(player, "fuse")
	Net.notify(player, `✨ Fused a {Format.petName(pet)}!`, "epic")
end

function PetService.init()
	Quests.givePet = function(player, id)
		local profile = Data.get(player)
		if not profile then
			return false
		end
		PetService.give(player, profile, { id = id })
		return true
	end
	Data.onLoaded(function(player, profile)
		if next(profile.pets) == nil and profile.hatched == 0 then
			local uid = PetService.give(player, profile, { id = "Sprout Cat" })
			profile.equipped = { uid }
		end
		-- Drop anything that no longer exists (for example a pet removed in an update).
		for uid, pet in profile.pets do
			if not Pets.Defs[pet.id] then
				profile.pets[uid] = nil
			end
		end
		for i = #profile.equipped, 1, -1 do
			if not profile.pets[profile.equipped[i]] then
				table.remove(profile.equipped, i)
			end
		end
		publish(player, profile)
		PetService.growPaid(player, profile)
	end)
	Net.on("Hatch", hatch)
	Net.on("Fuse", fuse)
	Net.on("EquipBest", PetService.equipBest)
	Net.on("Equip", function(player, rawUid)
		local uid = Net.str(rawUid, 16)
		local profile = Data.get(player)
		if not uid or not profile or not profile.pets[uid] then
			return
		end
		local at = table.find(profile.equipped, uid)
		if at then
			table.remove(profile.equipped, at)
		elseif #profile.equipped >= Economy.stats(player).slots then
			Net.notify(player, "All pet slots are full. Unequip one first.", "bad")
			return
		else
			table.insert(profile.equipped, uid)
		end
		teamChanged(player, profile)
	end)
	Net.on("LockPet", function(player, rawUid)
		local uid = Net.str(rawUid, 16)
		local profile = Data.get(player)
		local pet = profile and uid and profile.pets[uid]
		if pet and not PetService.isTrading(player) then
			pet.lock = if pet.lock then nil else true
			Data.markPet(player, uid :: string)
		end
	end)
	Net.on("DeletePets", function(player, rawList)
		local profile = Data.get(player)
		if not profile or typeof(rawList) ~= "table" or PetService.isTrading(player) then
			return
		end
		local changed, removed = false, 0
		for i = 1, math.min(#(rawList :: any), 400) do
			local uid = Net.str((rawList :: any)[i], 16)
			local pet = uid and profile.pets[uid]
			if pet and not pet.lock and not table.find(profile.equipped, uid) then
				changed = PetService.take(player, profile, uid :: string) or changed
				removed += 1
			end
		end
		if removed > 0 then
			Net.notify(player, `Released {removed} pet{if removed == 1 then "" else "s"}.`, "info")
		end
	end)
end

function PetService.start()
	-- Slot count can shrink (never by play, but e.g. if a pass is refunded).
	while true do
		task.wait(5)
		for _, player in Players:GetPlayers() do
			local profile = Data.get(player)
			if profile and #profile.equipped > Economy.stats(player).slots then
				PetService.equipBest(player)
			end
		end
	end
end

return PetService
