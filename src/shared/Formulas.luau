--!strict
-- Pure game math: numbers in, numbers out. Used by the server (authoritative), the client (display) and tests.
local Config = require(script.Parent.Config)
local Charms = require(script.Parent.Charms)
local Catalog = require(script.Parent.Catalog)
local Fish = require(script.Parent.Fish)
local LostStars = require(script.Parent.LostStars)
local Pets = require(script.Parent.Pets)
local Skills = require(script.Parent.Skills)
local Tree = require(script.Parent.Tree)

local Formulas = {}

-- out: away on an expedition. z: which island an exclusive pet is as strong as. v: finish, s: size, m: mutation, e/el: enchant and its level
export type Pet = { id: string, z: number?, v: string?, s: string?, m: string?, e: string?, el: number?, lv: number?, xp: number?, lock: boolean?, out: boolean? }
export type Context = { passes: { [string]: boolean }, weather: any?, now: number, serverLuck: boolean?, serverCoins: boolean?, premium: boolean?, club: boolean?, friends: number? }
export type Stats = {
	power: number,
	coins: number,
	gems: number,
	luck: number, -- everything together, island luck included
	crit: number,
	critDamage: number,
	tap: number,
	speed: number,
	storage: number,
	slots: number,
	hatch: number, -- pets per roll
	rollTime: number, -- seconds between rolls
	bonus: number, -- how much luckier Lucky and Rainbow Rolls are
	autoRoll: boolean,
	foundry: number,
	offlineHours: number,
	xp: number,
	special: number, -- chance of finishes and sizes
	mutate: number,
	potion: number,
	meteor: number,
	boss: number, -- damage to giants
	raid: number, -- damage in Rift Raids
	pearls: number,
	shards: number,
	machinePrice: number,
	targets: number,
	start: number,
	dice: number, -- dice for every pet rolled
	jackpot: number, -- chance of ten times the coins
	punch: number, -- hits a second that happen by themselves
	every: { [string]: number }, -- how many rolls it is from one bonus roll to the next
}

function Formulas.levelOf(list: { any }, id: string): any
	for _, def in list do
		if def.id == id then
			return def
		end
	end
	return nil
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
-- Stars earned on one island, from how many of its monsters were beaten.
function Formulas.stars(beaten: number): number
	local stars = 0
	for _, goal in Config.Mastery.stars do
		stars += if beaten >= goal then 1 else 0
	end
	return stars
end
function Formulas.totalStars(mastery: { [string]: number }): number
	local total = 0
	for _, beaten in mastery do
		total += Formulas.stars(beaten)
	end
	return total
end
-- The luck that comes from the best island you ever reached.
function Formulas.islandLuck(zone: number): number
	return Config.ISLAND_LUCK ^ (zone - 1)
end
-- Adds up the enchants on equipped pets.
local function enchants(profile: any): { [string]: number }
	local totals = {}
	for _, def in Config.Enchants do
		totals[def.stat] = 0
	end
	for _, uid in profile.equipped do
		local pet = profile.pets[uid]
		local def = pet and pet.e and Formulas.levelOf(Config.Enchants, pet.e)
		if def then
			totals[def.stat] += def.values[pet.el or 1] or 0
		end
	end
	return totals
end

function Formulas.stats(profile: any, ctx: Context): Stats
	local up = Tree.totals(profile.tree)
	local function boost(id: string): number
		return if (profile.boosts[id] or 0) > ctx.now then 2 else 1
	end
	local skill = Skills.totals(profile.skills)
	local enchant = enchants(profile)
	local charm = Charms.totals(profile)
	local passes = ctx.passes
	local weather = ctx.weather or {}
	local rebirth = Formulas.rebirthMult(profile.rebirths)
	local mastery = 1 + Config.Mastery.bonus * Formulas.totalStars(profile.mastery)
	local speed = (1 + up.rollSpeed) * (1 + skill.rollSpeed) * (1 + enchant.rollSpeed) * (1 + charm.rollSpeed) * (weather.rollSpeed or 1) * (if passes.turbo then 1.5 else 1)
	return {
		power = (1 + charm.power) * (1 + up.power) * (1 + skill.power) * rebirth * boost("power") * (1 + Config.INDEX_POWER * profile.indexClaimed),
		coins = (1 + up.coins)
			* (1 + charm.coins)
			* (1 + skill.coins)
			* (1 + enchant.coins)
			* (1 + Fish.STEP_COINS * (Fish.found(profile.fish) // Fish.STEP))
			* mastery
			* rebirth
			* boost("coins")
			* (weather.coins or 1)
			* (if passes.vip then 1.5 else 1)
			* (if ctx.premium then 1 + Catalog.PREMIUM_COINS else 1)
			* (if ctx.club then 1 + Catalog.Club.coins else 1)
			* (if ctx.serverCoins then 2 else 1)
			* (1 + Config.FRIEND_COINS * math.min(ctx.friends or 0, Config.FRIEND_MAX)),
		gems = (1 + charm.gems) * (1 + up.gems) * (1 + skill.gems) * (1 + enchant.gems) * (weather.gems or 1) * (if passes.gems then 2 else 1) * (if ctx.club then 1 + Catalog.Club.gems else 1),
		luck = Formulas.islandLuck(profile.bestZone)
			* (1 + up.luck)
			* (1 + charm.luck)
			* (1 + skill.luck)
			* (1 + enchant.luck)
			* mastery
			* (1 + LostStars.STEP_LUCK * (LostStars.found(profile.lost) // LostStars.STEP))
			* (1 + Config.INDEX_LUCK * profile.indexClaimed)
			* boost("luck")
			* (weather.luck or 1)
			* (1 + (if passes.luck then 0.5 else 0) + (if passes.luck2 then 1 else 0) + (if passes.luck3 then 2 else 0))
			* (if ctx.serverLuck then 2 else 1),
		crit = 0.05 + up.crit + skill.crit,
		critDamage = Config.Combat.CRIT_MULT * (1 + up.critDamage) * (1 + skill.critDamage) * (1 + enchant.critDamage),
		tap = (1 + up.tap) * (1 + skill.tap),
		speed = (1 + charm.speed) * (Config.BASE_SPEED + up.speed) * (1 + skill.speed),
		storage = Config.BASE_STORAGE + up.storage + skill.storage + (if passes.storage then 200 else 0) + (if passes.storage2 then 500 else 0),
		slots = Config.BASE_SLOTS + up.slots + skill.slots + (if passes.slots then 2 else 0) + (if passes.slots2 then 2 else 0),
		hatch = 1 + up.hatch + skill.hatch + (if passes.hatch then 2 else 0),
		rollTime = math.max(Config.Roll.FASTEST, Config.Roll.COOLDOWN / speed),
		bonus = (1 + up.bonus) * (1 + skill.bonus),
		autoRoll = up.autoRoll > 0,
		foundry = rebirth * (1 + up.foundry) * (1 + skill.foundry) * (if passes.foundry then 2 else 1),
		offlineHours = Config.Foundry.OFFLINE_HOURS + up.offline + skill.offline + (if passes.offline then 8 else 0),
		xp = (1 + charm.xp) * (1 + up.xp) * (1 + skill.xp) * (1 + enchant.xp) * (weather.xp or 1) * (if passes.xp then 2 else 1),
		special = (1 + charm.special) * (1 + up.special) * (1 + skill.special) * (weather.special or 1) * (if passes.special then 2 else 1),
		mutate = (1 + up.mutate) * (1 + skill.mutate),
		potion = 1 + skill.potion,
		meteor = (1 + up.meteor) * (1 + skill.meteor) * (1 + charm.meteor),
		raid = (1 + up.raid) * (1 + charm.raid),
		pearls = (1 + up.pearls) * (1 + charm.pearls),
		boss = (1 + charm.boss) * (1 + up.boss) * (1 + skill.boss) * (1 + enchant.boss),
		shards = (1 + up.shards) * (1 + skill.shards),
		machinePrice = math.max(0.4, 1 - skill.machineSale),
		targets = Config.Combat.MAX_TARGETS + up.targets + skill.targets + (if passes.reach then 2 else 0),
		start = skill.start,
		dice = 1 + up.dice,
		jackpot = up.jackpot,
		punch = up.punch,
		every = Formulas.bonusEvery(up),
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
	local zone = if def.zone == 0 then math.max(pet.z or 0, Config.EXCLUSIVE_ZONE) else def.zone
	local power = Config.PET_BASE * Config.PET_ZONE_SCALE ^ (zone - 1) * Config.Rarities[def.rarity].power
	power *= Config.Variants[pet.v or "Normal"].power
	if pet.s then
		power *= Config.Sizes[pet.s].power
	end
	if pet.m then
		power *= Config.Mutations[pet.m].power
	end
	if pet.e == "Strength" then
		power *= 1 + Config.Enchants[1].values[pet.el or 1]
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

-- Every island holds one pet of each tier, in order. Luck scales Rare and better, more strongly for rarer tiers.
function Formulas.poolOdds(zone: number, luck: number): { { id: string, rarity: string, chance: number } }
	local list, total = {}, 0
	local here = luck / Config.POOL_RARITY ^ (zone - 1)
	for tier, id in Pets.ByIsland[zone] do
		local name = Pets.Tiers[tier]
		local weight = (Config.Rarities :: any)[name].weight
		if tier >= 3 then
			weight *= here ^ (1 + (tier - 3) * 0.1)
		end
		total += weight
		table.insert(list, { id = id, rarity = name, chance = weight })
	end
	for _, entry in list do
		entry.chance /= total
	end
	return list
end

function Formulas.rollPool(zone: number, luck: number, pity: number, rng: () -> number, least: number?): string
	local odds = Formulas.poolOdds(zone, luck)
	local roll = rng()
	local tier = 1
	for t = #odds, 1, -1 do -- rarest first
		roll -= odds[t].chance
		if roll <= 0 then
			tier = t
			break
		end
	end
	tier = math.max(tier, least or 1)
	if pity + 1 >= Config.PITY then
		tier = math.max(tier, Config.Rarities.Legendary.order)
	end
	return odds[tier].id
end

-- Picks a finish or a size: the rarest one that hits, or nil for a plain pet.
local function pick(list: any, special: number, rng: () -> number): string?
	local roll, best = rng(), nil
	for id, def in list do
		if def.chance and roll < math.min(0.5, def.chance * special) and (not best or def.chance < list[best].chance) then
			best = id
		end
	end
	return best
end
-- The exact chance of every entry: a roll that is good enough for two of them gets the rarer one.
function Formulas.finishOdds(list: any, special: number): { { id: string, chance: number } }
	local out = {}
	for id, def in list do
		if def.chance then
			table.insert(out, { id = id, chance = math.min(0.5, def.chance * special) })
		end
	end
	table.sort(out, function(a, b)
		return a.chance > b.chance
	end)
	for i = 1, #out - 1 do
		out[i].chance -= out[i + 1].chance
	end
	return out
end
function Formulas.rollVariant(rng: () -> number, special: number): string?
	return pick(Config.Variants, special, rng)
end
function Formulas.rollSize(rng: () -> number, special: number): string?
	return pick(Config.Sizes, special, rng)
end

-- How rare a pet is: the X of "1 in X". Luck 1 gives the number printed on the pet everywhere; pass your own luck and
-- special chance to get what it was worth to you. Nil for pets that can't be rolled.
local baseOdds: { [string]: number } = {}
function Formulas.oneIn(pet: Pet, luck: number?, special: number?): number?
	local def = Pets.Defs[pet.id]
	if not def or def.zone == 0 then
		return nil
	end
	local chance = 0
	if luck then
		chance = Formulas.poolOdds(def.zone, luck)[Config.Rarities[def.rarity].order].chance
	else
		if not baseOdds[pet.id] then
			for _, entry in Formulas.poolOdds(def.zone, 1) do
				baseOdds[entry.id] = entry.chance
			end
		end
		chance = baseOdds[pet.id]
	end
	if pet.v then
		chance *= math.min(0.5, (Config.Variants[pet.v].chance or 1) * (special or 1))
	end
	if pet.s then
		chance *= math.min(0.5, Config.Sizes[pet.s].chance * (special or 1))
	end
	return 1 / chance
end

-- How often the bonus rolls come, from the sums of the skill tree. A roll that isn't unlocked is missing.
function Formulas.bonusEvery(up: { [string]: number }): { [string]: number }
	local out = {}
	for _, bonus in Config.Roll.BONUS :: { any } do
		if type(bonus.every) == "table" then
			out[bonus.id] = bonus.every[math.min(#bonus.every, up[bonus.id] or 0)]
		else
			out[bonus.id] = math.max(1, bonus.every - (up[bonus.id] or 0))
		end
	end
	return out
end
-- The n-th roll a player makes: which bonus it gets, if any.
function Formulas.bonusRoll(n: number, every: { [string]: number }): { id: string, luck: number, name: string }?
	for _, bonus in Config.Roll.BONUS :: { any } do
		if every[bonus.id] and n % every[bonus.id] == 0 then
			return bonus
		end
	end
	return nil
end

function Formulas.rollEnchant(rng: () -> number): (string, number)
	local kind = Config.Enchants[math.min(#Config.Enchants, 1 + math.floor(rng() * #Config.Enchants))].id
	local roll = rng()
	for level = #Config.EnchantLevels, 2, -1 do
		roll -= Config.EnchantLevels[level].chance
		if roll < 0 then
			return kind, level
		end
	end
	return kind, 1
end

-- What releasing a pet pays: a few monsters' worth of coins from its island.
function Formulas.releaseValue(pet: Pet, stats: Stats): number
	local def = Pets.Defs[pet.id]
	if not def or def.zone == 0 then
		return 0
	end
	return math.floor(Config.Zones[def.zone].coins * math.sqrt(Config.Rarities[def.rarity].power) * stats.coins)
end

-- The islands a rebirth leaves you with.
function Formulas.zoneAfterRebirth(zone: number, start: number): number
	return math.clamp(zone - Config.Rebirth.LOSES + start, 1, zone)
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
		if not pet.out then
			table.insert(uids, uid)
			power[uid] = Formulas.petPower(pet)
		end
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
