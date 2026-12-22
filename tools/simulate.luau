-- Balance check: a simple "sensible player" bot plays with the real formulas.
-- `lune run tools/simulate [hours] [seed] [passes]`; "passes" gives the bot every game pass.
local Loader = require("./loader")
local load = Loader.shared()
local Config, F, Pets, Fmt = load("Config"), load("Formulas"), load("Pets"), load("Format")
local Skills = load("Skills")

local seed = tonumber(require("@lune/process").args[2]) or 7
local function rng()
	seed = (seed * 16807) % 2147483647
	return seed / 2147483647
end
local p = { coins = 0, gems = 0, tokens = 0, zone = 1, rebirths = 0, pets = {}, equipped = {}, upgrades = {}, skills = {}, machines = {}, boosts = {}, index = {}, indexClaimed = 0, pity = 0 }
local nextUid, clock, hatched = 1, 0, 0
local ctx = { passes = {}, weather = nil, now = 0 }
if require("@lune/process").args[3] == "passes" then
	for _, pass in load("Catalog").Passes do
		ctx.passes[pass.key] = true
	end
end
local function give(id, v)
	p.pets[tostring(nextUid)] = { id = id, v = v }
	p.index[id] = true
	nextUid += 1
end
give("Sprout Cat")
local function mark(text)
	print(string.format("%8s  %-34s power %-8s foundry %s/s", Fmt.time(clock), text, Fmt.number(F.teamPower(p, F.stats(p, ctx))), Fmt.number(F.foundryIncome(p, F.stats(p, ctx)))))
end
local avgHp, avgCoin, avgGem = 0, 0, 0
for _, c in Config.Crystals do
	avgHp += c.weight / 100 * c.hp
	avgCoin += c.weight / 100 * c.coins
	avgGem += c.weight / 100 * c.gemChance * c.gems
end
local HOURS = tonumber(require("@lune/process").args[1]) or 125
while clock < HOURS * 3600 do
	local stats = F.stats(p, ctx)
	local best = F.bestPets(p.pets)
	p.equipped = {}
	for i = 1, math.min(stats.slots, #best) do
		p.equipped[i] = best[i]
	end
	-- keep storage tidy, fusing copies
	local n, groups = 0, {}
	for uid, pet in p.pets do
		n += 1
		local key = pet.id .. (pet.v or "")
		groups[key] = groups[key] or {}
		table.insert(groups[key], uid)
	end
	for _, g in groups do
		local pet = p.pets[g[1]]
		if #g >= Config.FUSE_COUNT and pet and pet.v ~= "Rainbow" then
			for i = 2, Config.FUSE_COUNT do
				p.pets[g[i]] = nil
			end
			pet.v = if pet.v then "Rainbow" else "Golden"
		end
	end
	if n > stats.storage - 8 then
		for i = 20, #best do
			p.pets[best[i]] = nil
		end
	end
	for _, uid in p.equipped do
		local pet = p.pets[uid]
		if pet then
			pet.lv = pet.lv or 1
			pet.xp = (pet.xp or 0) + 3 * stats.xp
			while pet.lv < 50 and pet.xp >= F.petXpNeeded(pet.lv) do
				pet.xp -= F.petXpNeeded(pet.lv)
				pet.lv += 1
			end
		end
	end
	-- farm the best island for 5 seconds
	local power = F.teamPower(p, stats) * 1.25
	local bestRate, gemRate = 0, 0
	for z = 1, p.zone do
		local zone = Config.Zones[z]
		local perSec = math.min(power / (zone.hp * avgHp), 3 / 0.65)
		local rate = perSec * zone.coins * avgCoin * stats.coins
		if rate > bestRate then
			bestRate, gemRate = rate, perSec * avgGem * stats.gems
		end
	end
	clock += 5
	p.coins += bestRate * 5 + F.foundryIncome(p, stats) * 5
	p.gems += gemRate * 5 + 0.06 * 5 -- quests, gifts and meteors
	-- spend
	local cost = F.rebirthCost(p.rebirths)
	local nextZone = Config.Zones[p.zone + 1]
	if p.coins >= cost and (p.zone >= math.min(#Config.Zones, 4 + p.rebirths // 2)) then
		p.coins, p.zone, p.machines = 0, math.min(p.zone, 1 + stats.start), {}
		p.tokens += F.rebirthTokens(p.rebirths)
		p.rebirths += 1
		p.gems += 100
		mark("REBIRTH " .. p.rebirths)
	elseif nextZone and p.coins >= nextZone.cost then
		p.coins -= nextZone.cost
		p.zone += 1
		mark("unlocked " .. nextZone.name)
	end
	local target = if nextZone then nextZone.cost else cost
	for i in Config.Machines do
		local level = p.machines[tostring(i)] or 0
		if (i == 1 or p.machines[tostring(i - 1)]) and level < 60 then
			local c = F.machineCost(i, level, stats.machinePrice)
			local gain = (F.machineIncome(i, level + 1) - F.machineIncome(i, level)) * stats.foundry
			if p.coins >= c and (c / gain < 240 or c < target * 0.05) then
				p.coins -= c
				p.machines[tostring(i)] = level + 1
			end
		end
	end
	local eggId = p.zone
	local egg = F.eggCost(eggId, stats)
	-- once the team one-shots this island, a sensible player saves up instead
	local strong = power > Config.Zones[p.zone].hp * avgHp * 5
	local eggs = if strong then 0 else math.min(math.floor(p.coins * 0.5 / egg), stats.hatch * 2)
	for _ = 1, eggs do
		p.coins -= egg
		local id = F.rollEgg(eggId, stats.luck, p.pity, rng)
		p.pity = if Config.Rarities[Pets.Defs[id].rarity].order >= 5 then 0 else p.pity + 1
		give(id, F.rollVariant(rng, stats.golden))
		hatched += 1
	end
	for _, def in Config.Upgrades do
		local level = p.upgrades[def.id] or 0
		local c = F.upgradeCost(def, level)
		if level < def.max and p.gems >= c then
			p.gems -= c
			p.upgrades[def.id] = level + 1
		end
	end
	for _, skill in Skills.List do
		if Skills.canBuy(p.skills, skill.id) and p.tokens >= skill.cost then
			p.tokens -= skill.cost
			p.skills[skill.id] = true
		end
	end
	p.tokens += 5 / Config.METEOR_INTERVAL -- one per meteor
	while Config.IndexMilestones[p.indexClaimed + 1] and F.indexCount(p.index) >= Config.IndexMilestones[p.indexClaimed + 1] do
		p.indexClaimed += 1
		p.gems += Config.IndexMilestones[p.indexClaimed] * Config.INDEX_GEMS
		p.tokens += 2
	end
end
for _, uid in F.bestPets(p.pets) do
	print("best pet:", Fmt.petName(p.pets[uid]), Pets.Defs[p.pets[uid].id].rarity)
	break
end
print("luck", F.stats(p, ctx).luck)
mark(`end: {hatched} hatched, {F.indexCount(p.index)} discovered, {p.rebirths} rebirths`)
