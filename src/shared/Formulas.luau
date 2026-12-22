--!strict
-- Pure game math: numbers in, numbers out. Used by the server (authoritative), the client (display) and tests.
local Config = require(script.Parent.Config)
local Pets = require(script.Parent.Pets)

local Formulas = {}

export type Pet = { id: string, v: string?, m: string?, lv: number?, xp: number?, lock: boolean? }
export type Context = { passes: { [string]: boolean }, weather: any?, now: number }
export type Stats = {
	power: number,
	coins: number,
	gems: number,
	luck: number,
	crit: number,
	tap: number,
	speed: number,
	storage: number,
	slots: number,
	hatch: number,
	foundry: number,
	offlineHours: number,
}

function Formulas.levelOf(list: { any }, id: string): any
	for _, def in list do
		if def.id == id then
			return def
		end
	end
	return nil
end

function Formulas.upgradeCost(def: any, level: number): number
	return math.floor(def.cost * def.growth ^ level + 0.5)
end

function Formulas.rebirthCost(rebirths: number): number
	return Config.Rebirth.cost * Config.Rebirth.growth ^ rebirths
end
function Formulas.rebirthMult(rebirths: number): number
	return 1 + Config.Rebirth.bonus * rebirths
end
function Formulas.rebirthTokens(rebirths: number): number
	return Config.Rebirth.tokens + math.floor(rebirths / 2)
end

function Formulas.indexCount(index: { [string]: any }): number
	local n = 0
	for id in index do
		if Pets.Defs[id] then
			n += 1
		end
	end
	return n
end
function Formulas.indexBonus(claimed: number): number
	return 1 + 0.05 * claimed
end

function Formulas.stats(profile: any, ctx: Context): Stats
	local function up(id: string): number
		local def = Formulas.levelOf(Config.Upgrades, id)
		return (profile.upgrades[id] or 0) * def.step
	end
	local function tal(id: string): number
		local def = Formulas.levelOf(Config.Talents, id)
		return (profile.talents[id] or 0) * def.step
	end
	local function boost(id: string): number
		return if (profile.boosts[id] or 0) > ctx.now then 2 else 1
	end
	local weather = ctx.weather or {}
	local rebirth = Formulas.rebirthMult(profile.rebirths)
	return {
		power = (1 + up("power")) * (1 + tal("tPower")) * rebirth * boost("power") * Formulas.indexBonus(profile.indexClaimed),
		coins = (1 + up("coins")) * (1 + tal("tCoins")) * rebirth * boost("coins") * (weather.coins or 1) * (if ctx.passes.vip then 1.5 else 1),
		gems = (1 + tal("tGems")) * (weather.gems or 1),
		luck = (1 + up("luck")) * (1 + tal("tLuck")) * boost("luck") * (weather.luck or 1),
		crit = 0.05 + up("crit"),
		tap = 1 + up("tap"),
		speed = Config.BASE_SPEED + up("speed"),
		storage = Config.BASE_STORAGE + up("storage"),
		slots = Config.BASE_SLOTS + up("slots") + tal("tSlots") + (if ctx.passes.slots then 2 else 0),
		hatch = Config.HATCH_COUNTS[1 + up("hatch")],
		foundry = rebirth * (1 + tal("tFoundry")),
		offlineHours = Config.Foundry.OFFLINE_HOURS + tal("tOffline"),
	}
end

function Formulas.petXpNeeded(level: number): number
	return math.floor(12 * level ^ 1.6)
end

-- A single pet's power before the player's own multipliers.
function Formulas.petPower(pet: Pet): number
	local def = Pets.Defs[pet.id]
	if not def then
		return 0
	end
	local zone = def.zone
	if zone == 0 then
		zone = 4 -- meteor exclusives sit mid-game
	end
	local power = Config.PET_BASE * Config.PET_ZONE_SCALE ^ (zone - 1) * Config.Rarities[def.rarity].power
	power *= Config.Variants[pet.v or "Normal"].power
	if pet.m then
		power *= Config.Mutations[pet.m].power
	end
	return power * (1 + Config.PET_LEVEL_POWER * ((pet.lv or 1) - 1))
end

function Formulas.teamPower(profile: any, stats: Stats): number
	local total = Config.Combat.BASE_POWER
	for _, uid in profile.equipped do
		local pet = profile.pets[uid]
		if pet then
			total += Formulas.petPower(pet)
		end
	end
	return total * stats.power
end

-- Luck scales the weight of Rare and better, more strongly for rarer tiers.
function Formulas.eggOdds(zone: number, luck: number): { { id: string, rarity: string, chance: number } }
	local list, total = {}, 0
	for _, id in Pets.Order do
		local def = Pets.Defs[id]
		if def.zone == zone then
			local rarity = Config.Rarities[def.rarity]
			local weight = rarity.weight
			if rarity.order >= 3 then
				weight *= luck ^ (1 + (rarity.order - 3) * 0.1)
			end
			total += weight
			table.insert(list, { id = id, rarity = def.rarity, chance = weight })
		end
	end
	for _, entry in list do
		entry.chance /= total
	end
	return list
end

function Formulas.rollEgg(zone: number, luck: number, pity: number, rng: () -> number): string
	local odds = Formulas.eggOdds(zone, luck)
	if pity + 1 >= Config.PITY then
		local total = 0
		local top = {}
		for _, entry in odds do
			if Config.Rarities[entry.rarity].order >= 5 then
				total += entry.chance
				table.insert(top, entry)
			end
		end
		local roll = rng() * total
		for _, entry in top do
			roll -= entry.chance
			if roll <= 0 then
				return entry.id
			end
		end
		return top[1].id
	end
	local roll = rng()
	for _, entry in odds do
		roll -= entry.chance
		if roll <= 0 then
			return entry.id
		end
	end
	return odds[1].id
end

function Formulas.rollVariant(rng: () -> number): string?
	local roll = rng()
	if roll < Config.Variants.Rainbow.chance then
		return "Rainbow"
	elseif roll < Config.Variants.Rainbow.chance + Config.Variants.Golden.chance then
		return "Golden"
	end
	return nil
end

function Formulas.machineIncome(index: number, level: number): number
	if level <= 0 then
		return 0
	end
	return Config.Machines[index].income * level * 2 ^ math.floor(level / Config.Foundry.MILESTONE)
end
function Formulas.machineCost(index: number, level: number): number -- cost of going from level to level + 1
	local base = Config.Machines[index].cost
	if level == 0 then
		return base
	end
	return math.floor(base * Config.Foundry.LEVEL_COST * Config.Foundry.LEVEL_GROWTH ^ (level - 1))
end
function Formulas.foundryIncome(profile: any, stats: Stats): number
	local total = 0
	for index in Config.Machines do
		total += Formulas.machineIncome(index, profile.machines[tostring(index)] or 0)
	end
	return total * stats.foundry
end
function Formulas.offlineEarnings(income: number, seconds: number, hours: number): number
	return income * math.clamp(seconds, 0, hours * 3600) * Config.Foundry.OFFLINE_RATE
end

-- Pet value order for sorting and Equip Best.
function Formulas.bestPets(pets: { [string]: Pet }): { string }
	local uids, power = {}, {}
	for uid, pet in pets do
		table.insert(uids, uid)
		power[uid] = Formulas.petPower(pet)
	end
	table.sort(uids, function(a, b)
		if power[a] == power[b] then
			return a < b
		end
		return power[a] > power[b]
	end)
	return uids
end

return Formulas
