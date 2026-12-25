--!strict
-- Pet expeditions: spare pets sail out for half an hour up to a night and bring back what charms are forged from.
-- The clock keeps running while the player is away. The rules are in shared Trips; a boat's cargo is fixed when it leaves.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Pets = require(ReplicatedStorage.Shared.Pets)
local Places = require(ReplicatedStorage.Shared.Places)
local Rules = require(ReplicatedStorage.Shared.Trips)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Net = require(script.Parent.Net)
local PetService = require(script.Parent.PetService)
local Quests = require(script.Parent.Quests)

local Trips = {}
local rng = Random.new()

local function fleet(player: Player): boolean
	local passes = Economy.passes[player]
	return passes ~= nil and passes.fleet == true
end
local function oneOf(list: { any }): any
	return list[rng:NextInteger(1, #list)]
end

-- Three wishes: one that the pets at home can grant, one that they probably can, and one to grow into.
local function wishes(profile: any): { string }
	local traits, zones, tier, level = {}, {}, 1, 1
	local used = {} -- what the other cards ask for already
	for _, offer in profile.offers do
		for _, wish in offer.w do
			used[wish] = true
		end
	end
	for _, uid in Rules.spare(profile) do
		local pet = profile.pets[uid]
		local def = Pets.Defs[pet.id]
		if not table.find(traits, def.trait) then
			table.insert(traits, def.trait)
		end
		if def.zone > 0 and not table.find(zones, def.zone) then
			table.insert(zones, def.zone)
		end
		tier = math.max(tier, (Config.Rarities :: any)[def.rarity].order)
		level = math.max(level, pet.lv or 1)
	end
	local list = { `t:{oneOf(if #traits > 0 then traits else Rules.TraitOrder)}` }
	local function add(choices: { string })
		for try = 1, 20 do
			local wish = oneOf(choices)
			if not table.find(list, wish) and (try > 8 or not used[wish]) then
				table.insert(list, wish)
				return
			end
		end
	end
	local second = { `t:{oneOf(Rules.TraitOrder)}`, `r:{math.clamp(tier - 1, 2, 7)}` }
	if #zones > 0 then
		local zone = oneOf(zones)
		table.insert(second, `z:{zone}`)
		if profile.bestZone > Config.PER_WORLD then
			table.insert(second, `w:{Config.worldOf(zone)}`)
		end
	end
	if level >= 5 then
		table.insert(second, `l:{math.max(5, level // 10 * 5)}`)
	end
	add(second)
	add({ `t:{oneOf(Rules.TraitOrder)}`, `r:{math.clamp(tier, 3, 8)}`, `l:{math.min(Config.PET_MAX_LEVEL, level // 5 * 5 + 5)}`, "s:", "f:" })
	while #list < 3 do -- all of them were the same: any trait that is not there yet
		for _, trait in Rules.TraitOrder do
			if #list < 3 and not table.find(list, `t:{trait}`) then
				table.insert(list, `t:{trait}`)
			end
		end
	end
	return list
end

-- A new card for a slot. Two of the five look for places that are missing from the postcards.
local function deal(profile: any, slot: number)
	if profile.sailed == 0 and next(profile.trips) == nil and slot == 1 then
		profile.offers[1] = { p = Places.List[1].id, h = Rules.FIRST, w = { "t:Q", "t:F", "r:3" } }
		return
	end
	local taken, all, missing = {}, {}, {}
	for i, offer in profile.offers do
		if i ~= slot then
			taken[offer.p] = true
		end
	end
	for index, def in Places.List do
		if profile.bestZone >= Rules.opensAt(index) then
			local list = if profile.cards[def.id] == nil then missing else all
			if not taken[def.id] then
				table.insert(list, def.id)
			end
		end
	end
	local first = if slot == 2 or slot == 5 then missing else all
	local rest = if first == missing then all else missing
	local pool = if #first > 0 then first elseif #rest > 0 then rest else { Places.List[1].id }
	if slot ~= 2 and slot ~= 5 and #all > 0 and #missing > 0 and rng:NextNumber() < 0.4 then
		pool = missing
	end
	profile.offers[slot] = { p = oneOf(pool), h = Rules.HOURS[slot], w = wishes(profile) }
end
function Trips.renew(player: Player, profile: any)
	for slot = 1, #Rules.HOURS do
		profile.offers[slot] = nil
	end
	for slot = 1, #Rules.HOURS do
		deal(profile, slot)
	end
	profile.offersAt = os.time()
	Data.mark(player, "offers", "offersAt")
end

function Trips.send(player: Player, slot: number, place: string, uids: { string }): boolean
	local profile = Data.get(player)
	local offer = profile and profile.offers[slot]
	if not profile or not offer or offer.p ~= place or #uids == 0 or #uids > Rules.CREW or PetService.isTrading(player) then
		return false
	end
	local dock = nil
	for i = 1, Rules.boats(profile.sailed, fleet(player)) do
		if not profile.trips[tostring(i)] then
			dock = i
			break
		end
	end
	if not dock then
		Net.notify(player, "All your boats are out at sea.", "bad")
		return false
	end
	local crew = {}
	for i, uid in uids do
		local pet = profile.pets[uid]
		if not pet or pet.out or table.find(profile.equipped, uid) or table.find(uids, uid) ~= i then
			Net.notify(player, "One of these pets can't go. Pick another one.", "bad")
			return false
		end
		table.insert(crew, pet)
	end
	local stars = Rules.stars(offer.w, crew)
	for i, pet in crew do
		pet.out = true
		Data.markPet(player, uids[i])
	end
	profile.trips[tostring(dock)] = {
		p = offer.p,
		h = offer.h,
		c = uids,
		t = os.time() + Rules.seconds(offer.h, fleet(player)),
		s = stars,
		l = Rules.loot(offer.p, offer.h, stars, profile.sailed, profile.bestZone, fleet(player)),
	}
	deal(profile, slot)
	Data.mark(player, "trips", "offers")
	Quests.track(player, "sail")
	return true
end

function Trips.open(player: Player, dock: number): boolean
	local profile = Data.get(player)
	local trip = profile and profile.trips[tostring(dock)]
	if not profile or not trip or os.time() < trip.t then
		return false
	end
	profile.trips[tostring(dock)] = nil
	local crew = {}
	for _, uid in trip.c do
		local pet = profile.pets[uid]
		if pet then
			local before = pet.lv or 1
			pet.out = nil
			PetService.grow(pet, trip.l.xp)
			Data.markPet(player, uid)
			table.insert(crew, { uid = uid, from = before, to = pet.lv or 1 })
		end
	end
	for id, amount in trip.l.mats do
		Economy.addMaterial(player, id, amount)
	end
	Economy.addGems(player, trip.l.gems)
	Economy.addPearls(player, trip.l.pearls)
	if trip.l.potion then
		Economy.addPotion(player, trip.l.potion, 1)
	end
	local captain, boats = Rules.captain(profile.sailed), Rules.boats(profile.sailed, fleet(player))
	profile.sailed += trip.h
	local _, index = Rules.place(trip.p)
	local new, prize, gems = profile.cards[trip.p] == nil and index > 0, nil, 0
	profile.cards[trip.p] = math.max(profile.cards[trip.p] or 0, trip.s)
	if new then
		gems = Rules.cardGems(index)
		Economy.addGems(player, gems)
		for _, entry in Rules.PRIZES do
			if Rules.cards(profile.cards) == entry.cards then
				prize = entry.pet
				PetService.give(player, profile, { id = entry.pet })
			end
		end
	end
	Data.mark(player, "trips", "sailed", "cards")
	Quests.track(player, "trip")
	Quests.track(player, "cards", 0)
	local now = Rules.captain(profile.sailed)
	Net.send(player, "TripBack", {
		p = trip.p,
		s = trip.s,
		l = trip.l,
		crew = crew,
		new = new,
		gems = gems,
		prize = prize,
		captain = if now > captain then now else nil,
		boat = Rules.boats(profile.sailed, fleet(player)) > boats,
	})
	return true
end

function Trips.init()
	Data.onLoaded(function(player, profile)
		-- pets are away exactly when a boat has them, whatever happened to the save
		local away = {}
		for dock, trip in profile.trips do
			if not Rules.place(trip.p) then -- the place is gone since an update: everybody comes home
				profile.trips[dock] = nil
			else
				for _, uid in trip.c do
					away[uid] = true
				end
			end
		end
		for uid, pet in profile.pets do
			local out = if away[uid] and not table.find(profile.equipped, uid) then true else nil
			if pet.out ~= out then
				pet.out = out
				Data.markPet(player, uid)
			end
		end
		local stale = os.time() - profile.offersAt > Rules.STALE or #profile.offers < #Rules.HOURS
		for _, offer in profile.offers do
			stale = stale or not Rules.place(offer.p)
		end
		if stale then
			Trips.renew(player, profile)
		end
	end)
	Net.on("SendTrip", function(player, rawSlot, rawPlace, rawList)
		local slot, place = Net.int(rawSlot, 1, #Rules.HOURS), Net.str(rawPlace, 12)
		if not slot or not place or typeof(rawList) ~= "table" then
			return
		end
		local uids = {}
		for i = 1, Rules.CREW + 1 do
			local uid = Net.str((rawList :: any)[i], 16)
			if uid then
				table.insert(uids, uid)
			end
		end
		Trips.send(player, slot, place, uids)
	end)
	Net.on("OpenTrip", function(player, rawDock)
		local dock = Net.int(rawDock, 1, #Rules.BOATS + 1)
		if dock then
			Trips.open(player, dock)
		end
	end)
	Net.on("NewTrips", function(player)
		local profile = Data.get(player)
		if profile and os.time() - profile.offersAt >= Rules.RENEW then
			Trips.renew(player, profile)
		end
	end)
end

function Trips.start()
	while true do
		task.wait(60)
		for _, player in Players:GetPlayers() do
			local profile = Data.get(player)
			if profile and os.time() - profile.offersAt > Rules.STALE then
				Trips.renew(player, profile)
			end
		end
	end
end

return Trips
