--!strict
-- Owning, equipping, fusing, enchanting, levelling and releasing pets.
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

local counts: { [Player]: number } = {}
local weakest: { [Player]: { string } } = {} -- the next pets to make room with, strongest first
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
			table.insert(list, { pet.id, pet.v or "", pet.m or "", pet.s or "" })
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
	counts[player] = (counts[player] or 0) + 1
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
	if profile.pets[uid] then
		counts[player] -= 1
	end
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

local function release(player: Player, pet: Formulas.Pet): number
	local coins = Formulas.releaseValue(pet, Economy.stats(player))
	Economy.addCoins(player, coins)
	return coins
end
-- The weakest pet that nobody would miss: not equipped, not locked.
local function spare(player: Player, profile: any): string?
	for _ = 1, 2 do
		local list = weakest[player]
		while list and #list > 0 do
			local uid = list[#list]
			local pet = profile.pets[uid]
			if pet and not pet.lock and not pet.out and not table.find(profile.equipped, uid) then
				return uid
			end
			table.remove(list)
		end
		-- look through the whole backpack only once every 40 pets
		local best = Formulas.bestPets(profile.pets)
		local fresh = {}
		for i = math.max(1, #best - 40), #best do
			table.insert(fresh, best[i])
		end
		weakest[player] = fresh
	end
	return nil
end
-- A freshly rolled pet. It joins the backpack, or is released for coins if the player's settings or a full backpack say so.
-- Returns its uid, or nil and the coins it was worth.
function PetService.receive(player: Player, profile: any, pet: Formulas.Pet, isNew: boolean): (string?, number?)
	local plain = not pet.v and not pet.s and not pet.m
	if plain and not isNew and (Config.Rarities :: any)[Pets.Defs[pet.id].rarity].order <= profile.settings.autoRelease then
		return nil, release(player, pet)
	end
	if (counts[player] or 0) >= Economy.stats(player).storage then
		local uid = if PetService.isTrading(player) then nil else spare(player, profile)
		if not uid or Formulas.petPower(profile.pets[uid]) >= Formulas.petPower(pet) then
			if isNew then -- it still counts as discovered
				profile.index[pet.id] = true
				Data.mark(player, "index")
				Quests.track(player, "index", 0)
			end
			return nil, release(player, pet)
		end
		release(player, profile.pets[uid])
		PetService.take(player, profile, uid)
	end
	local uid = PetService.give(player, profile, pet)
	if profile.settings.autoEquip and not PetService.isTrading(player) then
		local power, slots = Formulas.petPower(pet), Economy.stats(player).slots
		local low, at = math.huge, 0
		for i, other in profile.equipped do
			local theirs = Formulas.petPower(profile.pets[other])
			if theirs < low then
				low, at = theirs, i
			end
		end
		if #profile.equipped < slots then
			table.insert(profile.equipped, uid)
			teamChanged(player, profile)
		elseif power > low then
			profile.equipped[at] = uid
			teamChanged(player, profile)
		end
	end
	return uid, nil
end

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

-- Gives one pet experience; true if it went up a level.
function PetService.grow(pet: Formulas.Pet, amount: number): boolean
	local level = pet.lv or 1
	local before = level
	pet.xp = (pet.xp or 0) + amount
	while level < Config.PET_MAX_LEVEL and pet.xp :: number >= Formulas.petXpNeeded(level) do
		pet.xp = pet.xp :: number - Formulas.petXpNeeded(level)
		level += 1
	end
	if level > before then
		pet.lv = level
	end
	return level > before
end
function PetService.addXp(player: Player, amount: number)
	local profile = Data.get(player)
	if not profile then
		return
	end
	local levelled = false
	for _, uid in profile.equipped do
		local pet = profile.pets[uid]
		if (pet.lv or 1) < Config.PET_MAX_LEVEL and PetService.grow(pet, amount * Economy.stats(player).xp) then
			levelled = true
			Data.markPet(player, uid)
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

local function away(player: Player, pet: Formulas.Pet): boolean -- and says so
	if pet.out then
		Net.notify(player, `{pet.id} is away on an expedition.`, "bad")
	end
	return pet.out == true
end

local function matching(profile: any, target: Formulas.Pet, exceptUid: string): { string }
	local list = {}
	for uid, pet in profile.pets do
		if uid ~= exceptUid and pet.id == target.id and pet.v == target.v and not pet.lock and not pet.out and not pet.s then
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
	local into = pet and (Config.FUSE_INTO :: any)[pet.v or "Normal"]
	if not into or PetService.isTrading(player) or away(player, pet) then
		return
	end
	local copies = matching(profile, pet, uid :: string)
	local needed = Config.FUSE_COUNT - 1
	if #copies < needed then
		Net.notify(player, `You need {needed - #copies} more unlocked {Format.petName({ id = pet.id, v = pet.v })}.`, "bad")
		return
	end
	-- The chosen pet survives with its size, level, mutation and enchant.
	for i = 1, needed do
		PetService.take(player, profile, copies[i])
	end
	pet.v = into
	Data.markPet(player, uid :: string)
	teamChanged(player, profile)
	Quests.track(player, "fuse")
	Net.notify(player, `✨ Fused a {Format.petName(pet)}!`, "epic")
end

-- Fuses every spare set of plain copies in one go, all the way up the chain.
local function fuseAll(player: Player)
	local profile = Data.get(player)
	if not profile or PetService.isTrading(player) then
		return
	end
	local made: { [string]: number } = {}
	local total = 0
	local groups: { [string]: { string } } = {}
	for uid, pet in profile.pets do
		if (Config.FUSE_INTO :: any)[pet.v or "Normal"] and not pet.lock and not pet.out and not pet.s and not pet.e and not table.find(profile.equipped, uid) then
			local key = `{pet.id}/{pet.v or "Normal"}`
			groups[key] = groups[key] or {}
			table.insert(groups[key], uid)
		end
	end
	for _, from in { "Normal", "Shiny", "Golden" } do -- in chain order, so new Shiny pets can fuse again right away
		local keys = {}
		for key in groups do
			if string.split(key, "/")[2] == from then
				table.insert(keys, key)
			end
		end
		for _, key in keys do
			local parts, uids = string.split(key, "/"), groups[key]
			table.sort(uids, function(a, b) -- mutated and high-level copies survive
				local pa, pb = Formulas.petPower(profile.pets[a]), Formulas.petPower(profile.pets[b])
				return if pa == pb then a < b else pa > pb
			end)
			local into = (Config.FUSE_INTO :: any)[from]
			for i = 1, #uids // Config.FUSE_COUNT do
				local uid = uids[i]
				for j = 1, Config.FUSE_COUNT - 1 do
					PetService.take(player, profile, uids[#uids - (i - 1) * (Config.FUSE_COUNT - 1) - j + 1])
				end
				profile.pets[uid].v = into
				Data.markPet(player, uid)
				made[into] = (made[into] or 0) + 1
				total += 1
				local nextKey = `{parts[1]}/{into}`
				groups[nextKey] = groups[nextKey] or {}
				table.insert(groups[nextKey], uid)
			end
		end
	end
	if total == 0 then
		Net.notify(player, `Nothing to fuse yet: you need {Config.FUSE_COUNT} of the same pet.`, "info")
		return
	end
	Quests.track(player, "fuse", total)
	local parts = {}
	for _, name in { "Shiny", "Golden", "Rainbow" } do
		if made[name] then
			table.insert(parts, `{made[name]} {name}`)
		end
	end
	if profile.settings.autoEquip then
		PetService.equipBest(player)
	end
	Net.notify(player, `✨ Fused {table.concat(parts, ", ")}!`, "epic")
end

-- Paid with Boss Shards, which can't be bought. The new enchant replaces the old one.
local function enchant(player: Player, rawUid: unknown)
	local uid = Net.str(rawUid, 16)
	local profile = Data.get(player)
	local pet = profile and uid and profile.pets[uid]
	if not pet or PetService.isTrading(player) or away(player, pet) or not Economy.spend(player, "shards", Config.ENCHANT_COST) then
		return
	end
	pet.e, pet.el = Formulas.rollEnchant(roll)
	Data.markPet(player, uid :: string)
	if table.find(profile.equipped, uid) then
		Economy.refresh(player)
	end
	Quests.track(player, "enchant")
	Net.send(player, "Enchanted", uid, pet.e, pet.el)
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
		counts[player], weakest[player] = PetService.count(profile), nil
		publish(player, profile)
		PetService.growPaid(player, profile)
	end)
	Players.PlayerRemoving:Connect(function(player)
		task.defer(function()
			counts[player], weakest[player] = nil, nil
		end)
	end)
	Net.on("Fuse", fuse)
	Net.on("FuseAll", fuseAll)
	Net.on("Enchant", enchant)
	Net.on("EquipBest", PetService.equipBest)
	Net.on("Equip", function(player, rawUid)
		local uid = Net.str(rawUid, 16)
		local profile = Data.get(player)
		if not uid or not profile or not profile.pets[uid] or away(player, profile.pets[uid]) then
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
		local removed, coins = 0, 0
		for i = 1, math.min(#(rawList :: any), 400) do
			local uid = Net.str((rawList :: any)[i], 16)
			local pet = uid and profile.pets[uid]
			if pet and not pet.lock and not pet.out and not table.find(profile.equipped, uid) then
				PetService.take(player, profile, uid :: string)
				coins += release(player, pet)
				removed += 1
			end
		end
		if removed > 0 then
			Net.notify(player, `Released {removed} pet{if removed == 1 then "" else "s"} for {Format.number(coins)} coins.`, "info")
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
