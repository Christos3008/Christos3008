--!strict
-- The rules of pet expeditions: what pets are good at, where boats sail, what a trip asks for and what it brings back.
-- Nothing here is left to luck: a card shows exactly what the boat will carry home.
local Charms = require(script.Parent.Charms)
local Config = require(script.Parent.Config)
local Fish = require(script.Parent.Fish)
local Formulas = require(script.Parent.Formulas)
local Pets = require(script.Parent.Pets)
local Places = require(script.Parent.Places)

export type Loot = { mats: { [string]: number }, gems: number, pearls: number, xp: number, potion: string? }
export type Offer = { p: string, h: number, w: { string } } -- place, hours, wishes
export type Trip = { p: string, h: number, c: { string }, t: number, s: number, l: Loot } -- place, hours, crew, back at, stars, cargo

local rgb = Color3.fromRGB
local Trips = {
	CREW = 3,
	HOURS = { 0.5, 0.5, 2, 2, 8 }, -- how long the trip of each card lasts
	FIRST = 1 / 30, -- the very first trip, so nobody has to wait to see how it works
	RENEW = 15 * 60, -- new cards for free, this often
	STALE = 6 * 3600, -- cards older than this are replaced
	MAX_CAPTAIN = 20,
	BONUS = 0.03, -- more cargo per captain level
	BOATS = { 1, 2, 5 }, -- the captain level each boat comes with
	FLEET = 1.25, -- the Captain's Fleet pass: this much faster and this much more cargo, and a boat
	STARS = { 1.3, 1.65, 2.1 }, -- cargo for every wish that came true
	PRIZES = { { cards = 8, pet = "Postal Pelican" }, { cards = 16, pet = "Lighthouse Snail" }, { cards = 24, pet = "Captain Whale" } },
}
Trips.Traits = {
	F = { name = "Flyer", icon = "t_fly", color = rgb(112, 204, 255) },
	S = { name = "Swimmer", icon = "t_swim", color = rgb(58, 150, 255) },
	D = { name = "Digger", icon = "t_dig", color = rgb(214, 150, 92) },
	Q = { name = "Runner", icon = "t_run", color = rgb(255, 208, 64) },
	H = { name = "Lifter", icon = "t_lift", color = rgb(255, 104, 92) },
	C = { name = "Thinker", icon = "t_think", color = rgb(190, 128, 255) },
} :: { [string]: { name: string, icon: string, color: Color3 } }
Trips.TraitOrder = { "F", "S", "D", "Q", "H", "C" }

local PLACE: { [string]: any } = {}
for index, def in Places.List do
	PLACE[def.id] = { def = def, index = index }
end
function Trips.place(id: string): (any, number)
	local entry = PLACE[id]
	return entry and entry.def, entry and entry.index or 0
end
-- The island that has to be reached before boats find place number `index`.
function Trips.opensAt(index: number): number
	return math.floor((index - 1) * 1.5) + 1
end
function Trips.cards(cards: { [string]: number }): number
	local n = 0
	for id in cards do
		n += if PLACE[id] then 1 else 0
	end
	return n
end
function Trips.cardGems(index: number): number
	return 40 + index * 10
end

-- the captain learns with every hour that boats were out
function Trips.captain(sailed: number): number
	return math.min(Trips.MAX_CAPTAIN, 1 + math.floor(math.sqrt(sailed / 2.5) + 1e-6))
end
function Trips.hoursFor(level: number): number
	return 2.5 * (level - 1) ^ 2
end
function Trips.boats(sailed: number, fleet: boolean?): number
	local n, level = if fleet then 1 else 0, Trips.captain(sailed)
	for _, needed in Trips.BOATS do
		n += if level >= needed then 1 else 0
	end
	return n
end
function Trips.seconds(hours: number, fleet: boolean?): number
	return math.floor(hours * 3600 / (if fleet then Trips.FLEET else 1) + 0.5)
end

-- What a boat brings home.
function Trips.loot(id: string, hours: number, stars: number, sailed: number, zone: number, fleet: boolean?): Loot
	local def = Trips.place(id)
	local load = 0.7 * (math.max(0.5, hours) * 2) ^ 0.55
	local size = load * (Trips.STARS[stars] or 1) * (1 + Trips.BONUS * (Trips.captain(sailed) - 1)) * (if fleet then Trips.FLEET else 1)
	local function round(x: number): number
		return math.max(1, math.floor(x + 0.5))
	end
	return {
		mats = { [def.main] = round(Charms.Material[def.main].main * size), [def.side] = round(Charms.Material[def.side].side * size * 0.5) },
		gems = round(40 * size * (1 + zone / 12)),
		pearls = round(30 * size * Fish.WORLD_PEARLS[Config.worldOf(zone)]),
		xp = round(300 * load),
		potion = if stars >= 3 and hours >= 2 then def.potion else nil,
	}
end

-- Wishes are short texts: "t:F" a trait, "r:4" a tier or better, "f:" any finish, "s:" Big or Huge, "z:7" an island,
-- "w:2" a world, "l:10" a level.
function Trips.meets(wish: string, pet: Formulas.Pet): boolean
	local kind, value = string.sub(wish, 1, 1), string.sub(wish, 3)
	local def, number = Pets.Defs[pet.id], tonumber(value) or 0
	if not def then
		return false
	elseif kind == "t" then
		return def.trait == value
	elseif kind == "r" then
		return (Config.Rarities :: any)[def.rarity].order >= number
	elseif kind == "f" then
		return pet.v ~= nil
	elseif kind == "s" then
		return pet.s ~= nil
	elseif kind == "z" then
		return def.zone == number
	elseif kind == "w" then
		return def.zone > 0 and Config.worldOf(def.zone) == number
	elseif kind == "l" then
		return (pet.lv or 1) >= number
	end
	return false
end
function Trips.wish(wish: string): (string, string, Color3) -- text, icon, colour
	local kind, value = string.sub(wish, 1, 1), string.sub(wish, 3)
	local number = tonumber(value) or 0
	if kind == "t" then
		local trait = Trips.Traits[value]
		return trait.name, trait.icon, trait.color
	elseif kind == "r" then
		for name, rarity in Config.Rarities :: any do
			if rarity.order == number then
				return `{name} or better`, "crown", rarity.color
			end
		end
	elseif kind == "f" then
		return "Shiny or better", "gem", Config.Variants.Shiny.color
	elseif kind == "s" then
		return "Big or Huge", "paw", Config.Sizes.Big.color
	elseif kind == "z" then
		return `From {Config.Zones[number].name}`, "island", Config.Zones[number].accent
	elseif kind == "w" then
		return `From {Config.Worlds[number].name}`, "island", rgb(120, 220, 160)
	end
	return `Level {number} or more`, "arrow", rgb(255, 190, 90)
end
-- How many wishes a crew makes true: its stars.
function Trips.stars(wishes: { string }, crew: { Formulas.Pet }): number
	local n = 0
	for _, wish in wishes do
		for _, pet in crew do
			if Trips.meets(wish, pet) then
				n += 1
				break
			end
		end
	end
	return n
end

-- Pets that can go: at home and not in the team.
function Trips.spare(profile: any): { string }
	local list = {}
	for uid, pet in profile.pets do
		if not pet.out and Pets.Defs[pet.id] and not table.find(profile.equipped, uid) then
			table.insert(list, uid)
		end
	end
	return list
end
-- The best crew: the most wishes, then the fewest pets, then the ones that are missed the least.
function Trips.pick(profile: any, wishes: { string }): { string }
	local by: { [number]: { uid: string, power: number } } = {} -- [wishes granted, as bits] = the least precious pet
	local weakest: { uid: string, power: number }? = nil
	for _, uid in Trips.spare(profile) do
		local pet, bits = profile.pets[uid], 0
		for i, wish in wishes do
			bits += if Trips.meets(wish, pet) then 2 ^ (i - 1) else 0
		end
		local entry = { uid = uid, power = Formulas.petPower(pet) }
		local function better(than: any): boolean
			return not than or entry.power < than.power or (entry.power == than.power and uid < than.uid)
		end
		if bits > 0 and better(by[bits]) then
			by[bits] = entry
		end
		if better(weakest) then
			weakest = entry
		end
	end
	local top, crew = -1, if weakest then { weakest.uid } else {}
	local function try(list: { number })
		local bits, power, uids = 0, 0, {}
		for _, mask in list do
			bits = bit32.bor(bits, mask)
			power += by[mask].power
			table.insert(uids, by[mask].uid)
		end
		local score = 0
		for i = 0, #wishes - 1 do
			score += if bit32.btest(bits, 2 ^ i) then 100 else 0
		end
		score -= #list + math.log10(1 + power) / 100
		if score > top then
			top, crew = score, uids
		end
	end
	for a in by do
		try({ a })
		for b in by do
			if b > a then
				try({ a, b })
				for c in by do
					if c > b then
						try({ a, b, c })
					end
				end
			end
		end
	end
	return crew
end

function Trips.hoursText(hours: number): string
	if hours < 1 then
		return `{math.floor(hours * 60 + 0.5)} min`
	end
	return if hours == 1 then "1 hour" else `{math.floor(hours * 10 + 0.5) / 10} hours`
end
return Trips
