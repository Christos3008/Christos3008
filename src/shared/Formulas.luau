--!strict
-- Pure game math: numbers in, numbers out. Used by the server (authoritative), the client (display) and tests.
local Config = require(script.Parent.Config)
local Catalog = require(script.Parent.Catalog)
local Pets = require(script.Parent.Pets)
local Skills = require(script.Parent.Skills)

local Formulas = {}

-- z: which island an exclusive pet is as strong as
export type Pet = { id: string, z: number?, v: string?, m: string?, lv: number?, xp: number?, lock: boolean? }
export type Context = { passes: { [string]: boolean }, weather: any?, now: number, serverLuck: boolean?, serverCoins: boolean?, premium: boolean?, club: boolean?, friends: number? }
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
		coins = (1 + up("coins"))
			* (1 + skill.coins)
			* rebirth
			* boost("coins")
			* (weather.coins or 1)
			* (if passes.vip then 1.5 else 1)
			* (if ctx.premium then 1 + Catalog.PREMIUM_COINS else 1)
			* (if ctx.club then 1 + Catalog.Club.coins else 1)
			* (if ctx.serverCoins then 2 else 1)
			* (1 + Config.FRIEND_COINS * math.min(ctx.friends or 0, Config.FRIEND_MAX)),
		gems = (1 + skill.gems) * (weather.gems or 1) * (if passes.gems then 2 else 1) * (if ctx.club then 1 + Catalog.Club.gems else 1),
		luck = (1 + up("luck"))
			* (1 + skill.luck)
			* boost("luck")
			* (weather.luck or 1)
			* (1 + (if passes.luck then 0.5 else 0) + (if passes.luck2 then 1 else 0) + (if passes.luck3 then 2 else 0))
			* (if ctx.serverLuck then 2 else 1),
		crit = 0.05 + up("crit") + skill.crit,
		critDamage = Config.Combat.CRIT_MULT * (1 + skill.critDamage),
		tap = (1 + up("tap")) * (1 + skill.tap),
		speed = (Config.BASE_SPEED + up("speed")) * (1 + skill.speed),
		storage = Config.BASE_STORAGE + up("storage") + skill.storage + (if passes.storage then 200 else 0) + (if passes.storage2 then 500 else 0),
		slots = Config.BASE_SLOTS + up("slots") + skill.slots + (if passes.slots then 2 else 0) + (if passes.slots2 then 2 else 0),
		hatch = Config.HATCH_COUNTS[1 + up("hatch")] + (if passes.hatch then 3 else 0),
		foundry = rebirth * (1 + skill.foundry) * (if passes.foundry then 2 else 1),
		offlineHours = Config.Foundry.OFFLINE_HOURS + skill.offline + (if passes.offline then 8 else 0),
		xp = (1 + skill.xp) * (if passes.xp then 2 else 1),
		golden = (1 + skill.golden) * (if passes.golden then 2 else 1),
		mutate = 1 + skill.mutate,
		potion = 1 + skill.potion,
		meteor = 1 + skill.meteor,
		eggPrice = 1 - skill.eggSale,
		machinePrice = 1 - skill.machineSale,
		targets = Config.Combat.MAX_TARGETS + skill.targets + (if passes.reach then 2 else 0),
		start = skill.start,
	}
end

function Formulas.eggCost(egg: number, stats: Stats): number
	return math.floor(Config.Zones[egg].eggCost * stats.eggPrice)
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
	local zone = if def.zone == 0 then math.max(pet.z or 0, Config.EXCLUSIVE_ZONE) else def.zone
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

-- Every egg holds one pet of each tier, in order. Luck scales Rare and better, more strongly for rarer tiers.
function Formulas.eggOdds(egg: number, luck: number): { { id: string, rarity: string, chance: number } }
	local list, total = {}, 0
	for tier, id in Pets.ByEgg[egg] do
		local name = Pets.Tiers[tier]
		local weight = (Config.Rarities :: any)[name].weight
		if tier >= 3 then
			weight *= luck ^ (1 + (tier - 3) * 0.1)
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
	local roll = rng()
	local tier = 1
	for t = #odds, 1, -1 do -- rarest first
		roll -= odds[t].chance
		if roll <= 0 then
			tier = t
			break
		end
	end
	if pity + 1 >= Config.PITY then
		tier = math.max(tier, Config.Rarities.Legendary.order)
	end
	return odds[tier].id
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
