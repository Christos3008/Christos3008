--!strict
-- Pure game math: numbers in, numbers out. Used by the server (authoritative), the client (display) and tests.
local Config = require(script.Parent.Config)
local Catalog = require(script.Parent.Catalog)
local Pets = require(script.Parent.Pets)
local Skills = require(script.Parent.Skills)

local Formulas = {}

export type Pet = { id: string, v: string?, m: string?, lv: number?, xp: number?, lock: boolean? }
export type Context = { passes: { [string]: boolean }, weather: any?, now: number, serverLuck: boolean?, premium: boolean? }
export type Stats = {
	power: number,
	coins: number,
	gems: number,
	luck: number,
	crit: number,
	critDamage: number,
	tap: number,
	speed: number,
	storage: number,
	slots: number,
	hatch: number,
	foundry: number,
	offlineHours: number,
	xp: number,
	golden: number,
	mutate: number,
	potion: number,
	meteor: number,
	eggPrice: number,
	machinePrice: number,
	targets: number,
	start: number,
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
	local function boost(id: string): number
		return if (profile.boosts[id] or 0) > ctx.now then 2 else 1
	end
	local skill = Skills.totals(profile.skills)
	local passes = ctx.passes
	local weather = ctx.weather or {}
	local rebirth = Formulas.rebirthMult(profile.rebirths)
	return {
		power = (1 + up("power")) * (1 + skill.power) * rebirth * boost("power") * Formulas.indexBonus(profile.indexClaimed),
		coins = (1 + up("coins")) * (1 + skill.coins) * rebirth * boost("coins") * (weather.coins or 1) * (if passes.vip then 1.5 else 1) * (if ctx.premium then 1 + Catalog.PREMIUM_COINS else 1),
		gems = (1 + skill.gems) * (weather.gems or 1) * (if passes.gems then 2 else 1),
		luck = (1 + up("luck")) * (1 + skill.luck) * boost("luck") * (weather.luck or 1) * (if passes.luck then 1.5 else 1) * (if ctx.serverLuck then 2 else 1),
		crit = 0.05 + up("crit") + skill.crit,
		critDamage = Config.Combat.CRIT_MULT * (1 + skill.critDamage),
		tap = (1 + up("tap")) * (1 + skill.tap),
		speed = (Config.BASE_SPEED + up("speed")) * (1 + skill.speed),
		storage = Config.BASE_STORAGE + up("storage") + skill.storage + (if passes.storage then 200 else 0),
		slots = Config.BASE_SLOTS + up("slots") + skill.slots + (if passes.slots then 2 else 0),
		hatch = Config.HATCH_COUNTS[1 + up("hatch")] + (if passes.hatch then 3 else 0),
		foundry = rebirth * (1 + skill.foundry) * (if passes.foundry then 2 else 1),
		offlineHours = Config.Foundry.OFFLINE_HOURS + skill.offline,
		xp = 1 + skill.xp,
		golden = 1 + skill.golden,
		mutate = 1 + skill.mutate,
		potion = 1 + skill.potion,
		meteor = 1 + skill.meteor,
		eggPrice = 1 - skill.eggSale,
		machinePrice = 1 - skill.machineSale,
		targets = Config.Combat.MAX_TARGETS + skill.targets,
		start = skill.start,
	}
end

function Formulas.eggCost(egg: number, stats: Stats): number
	local zone, tier = Config.eggZone(egg)
	return math.floor(Config.Zones[zone].eggCost * Config.EGG_COST[tier] * stats.eggPrice)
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
	local power = Config.PET_BASE * Config.PET_ZONE_SCALE ^ (zone - 1) * Config.EGG_POWER[def.tier] * Config.Rarities[def.rarity].power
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
-- A rarity's weight is shared by all pets of that rarity in the egg.
function Formulas.eggOdds(egg: number, luck: number): { { id: string, rarity: string, chance: number } }
	local list, total = {}, 0
	local members: { [string]: number } = {}
	for _, id in Pets.ByEgg[egg] do
		local rarity = Pets.Defs[id].rarity
		members[rarity] = (members[rarity] or 0) + 1
	end
	for _, id in Pets.ByEgg[egg] do
		local name = Pets.Defs[id].rarity
		local rarity = (Config.Rarities :: any)[name]
		local weight = rarity.weight / members[name]
		if rarity.order >= 3 then
			weight *= luck ^ (1 + (rarity.order - 3) * 0.1)
		end
		total += weight
		table.insert(list, { id = id, rarity = name, chance = weight })
	end
	for _, entry in list do
		entry.chance /= total
	end
	return list
end

function Formulas.rollEgg(egg: number, luck: number, pity: number, rng: () -> number): string
	local odds = Formulas.eggOdds(egg, luck)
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

function Formulas.rollVariant(rng: () -> number, golden: number): string?
	local rainbow, gold = Config.Variants.Rainbow.chance * golden, Config.Variants.Golden.chance * golden
	local roll = rng()
	return if roll < rainbow then "Rainbow" elseif roll < rainbow + gold then "Golden" else nil
end

function Formulas.machineIncome(index: number, level: number): number
	if level <= 0 then
		return 0
	end
	return Config.Machines[index].income * level * 2 ^ math.floor(level / Config.Foundry.MILESTONE)
end
function Formulas.machineCost(index: number, level: number, price: number): number -- cost of going from level to level + 1
	local base = Config.Machines[index].cost * price
	if level == 0 then
		return math.floor(base)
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
