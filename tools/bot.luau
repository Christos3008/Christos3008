-- A "sensible player" that plays with the real formulas, used by `simulate` and `tune`.
local Loader = require("./loader")
local load = Loader.shared()
local Config, F, Pets, Fmt, Skills, Catalog = load("Config"), load("Formulas"), load("Pets"), load("Format"), load("Skills"), load("Catalog")
local Charms, Fish, LostStars, Tree = load("Charms"), load("Fish"), load("LostStars"), load("Tree")

local Bot = { Config = Config, Format = Fmt }
local STEP = 5 -- seconds per decision
-- What the side activities (fishing, raids, races, expeditions, lost stars, daily quests) take and give, on average
local FIGHTING = 0.85 -- the share of the time that is left for monsters
local SIDE_GEMS, SIDE_TOKENS = 140, 1.2 -- per hour
local WORN = { "clover", "fang", "whistle", "prism", "feather" }

local avgHp, avgCoin, avgGem = 0, 0, 0
for _, m in Config.Monsters do
	avgHp += m.weight / 100 * m.hp
	avgCoin += m.weight / 100 * m.coins
	avgGem += m.weight / 100 * m.gemChance * m.gems
end
-- gems from the quests between one island and the next
local questGems, at = {}, 1
for _, quest in Config.MainQuests do
	questGems[at] = (questGems[at] or 0) + quest.gems
	if quest.kind == "zone" then
		at = quest.goal
	end
end

-- opts: hours, seed, passes (bool), log (bool), targets ({ [zone]: hour } sets island prices instead of using them)
function Bot.play(opts: any): any
	local seed = opts.seed or 7
	local function rng(): number
		seed = (seed * 16807) % 2147483647
		return seed / 2147483647
	end
	local p = {
		coins = 0,
		gems = 0,
		tokens = 0,
		zone = 1,
		bestZone = 1,
		rebirths = 0,
		pets = {},
		equipped = {},
		tree = {},
		dice = 0,
		skills = {},
		machines = {},
		boosts = {},
		index = {},
		indexClaimed = 0,
		pity = 0,
		mastery = {},
		rolls = 0,
		fish = {},
		lost = {},
		charms = {},
		worn = {},
		mats = {},
	}
	local ctx = { passes = {}, weather = nil, now = 0 }
	if opts.passes then
		for _, pass in Catalog.Passes do
			ctx.passes[pass.key] = true
		end
	end
	local clock, hatched, uid, lastRebirth, shards, rollCredit = 0, 0, 0, 0, 0, 0
	local copies: { [string]: number } = {}
	local unlockedAt, costs, hps = { 0 }, table.clone(Config.ZoneCosts), table.clone(Config.ZoneHp)
	Tree.reprice()
	local open: { [any]: boolean } = {}
	for _, node in Tree.List do
		if node.req == Tree.CORE then
			open[node] = true
		end
	end
	local spent, diceMade = { coins = 0, gems = 0, dice = 0 }, 0
	local kinds = 0 -- monsters beaten
	local bestPull = 0
	local function weakest(slots: number): number
		local low = math.huge
		if #p.equipped < slots then
			return 0
		end
		for _, id in p.equipped do
			low = math.min(low, F.petPower(p.pets[id]))
		end
		return low
	end
	local function equip(slots: number)
		local best = F.bestPets(p.pets)
		p.equipped = {}
		for i, id in best do
			if i <= slots then
				p.equipped[i] = id
			else
				p.pets[id] = nil
			end
		end
	end
	local function give(pet: any, slots: number)
		p.index[pet.id] = true
		if F.petPower(pet) > weakest(slots) then
			uid += 1
			pet.lv, pet.xp = 1, 0
			p.pets[tostring(uid)] = pet
			equip(slots)
		end
	end
	local function fuse(id: string, v: string?, slots: number)
		local key = id .. (v or "Normal")
		copies[key] = (copies[key] or 0) + 1
		local into = Config.FUSE_INTO[v or "Normal"]
		if into and copies[key] >= Config.FUSE_COUNT then
			copies[key] = 0
			give({ id = id, v = into }, slots)
			fuse(id, into, slots)
		end
	end
	give({ id = "Sprout Cat" }, 3)
	local stats = F.stats(p, ctx)
	local function mark(text: string)
		if opts.log then
			print(
				string.format(
					"%9s  %-34s power %-8s roll %.2fs x%d  luck %-7s foundry %s/s",
					Fmt.time(clock),
					text,
					Fmt.number(F.teamPower(p, stats)),
					stats.rollTime,
					stats.hatch,
					Fmt.number(stats.luck),
					Fmt.number(F.foundryIncome(p, stats))
				)
			)
		end
	end
	-- everything beside the main road: two thirds of the fish and lost stars of every island that is open, better charms with time
	local nextFish, nextStar = 1, 1
	local function sideContent()
		while Fish.List[nextFish] and (Fish.List[nextFish] :: any).zone <= p.bestZone do
			if nextFish % 3 > 0 then
				p.fish[(Fish.List[nextFish] :: any).name] = { n = 1 }
				if Fish.found(p.fish) % Fish.STEP == 0 then
					p.tokens += 1
					p.gems += Fish.STEP_GEMS
				end
			end
			nextFish += 1
		end
		while LostStars.List[nextStar] and LostStars.List[nextStar].zone <= p.bestZone do
			local star = LostStars.List[nextStar]
			if nextStar % 3 > 0 then
				p.lost[star.id] = true
				p.gems += LostStars.gems(star)
				if LostStars.found(p.lost) % LostStars.STEP == 0 then
					p.tokens += LostStars.STEP_TOKENS
				end
			end
			nextStar += 1
		end
		if p.bestZone >= 4 then
			for _, id in WORN do
				p.charms[id] = math.min(Charms.MAX, 1 + math.floor(clock / 3600 / 8))
			end
			p.worn = {}
			for i = 1, math.min(#WORN, Charms.slots(p)) do
				p.worn[i] = WORN[i]
			end
		end
	end
	while clock < opts.hours * 3600 do
		sideContent()
		stats = F.stats(p, ctx)
		equip(stats.slots)
		-- rolling
		rollCredit += STEP / stats.rollTime * (if stats.autoRoll then 1 else 0.6)
		local odds = {}
		while rollCredit >= 1 do
			rollCredit -= 1
			p.rolls += 1
			local bonus = F.bonusRoll(p.rolls, stats.every)
			p.dice += stats.hatch * stats.dice
			diceMade += stats.hatch * stats.dice
			local luck = stats.luck * (if bonus then bonus.luck * stats.bonus else 1)
			local pool = odds[luck]
			if not pool then
				pool = F.poolOdds(p.zone, luck)
				odds[luck] = pool
			end
			for _ = 1, stats.hatch do
				local roll, tier = rng(), 1
				for t = 8, 1, -1 do
					roll -= pool[t].chance
					if roll <= 0 then
						tier = t
						break
					end
				end
				if p.pity + 1 >= Config.PITY then
					tier = math.max(tier, 5)
				end
				p.pity = if tier >= 5 then 0 else p.pity + 1
				local pet = { id = pool[tier].id, v = F.rollVariant(rng, stats.special), s = F.rollSize(rng, stats.special) }
				hatched += 1
				bestPull = math.max(bestPull, F.oneIn(pet))
				give(pet, stats.slots)
				if not pet.s then
					fuse(pet.id, pet.v, stats.slots)
				end
			end
		end
		-- fighting on the best island for this team
		local power = F.teamPower(p, stats) * 1.25
		local bestRate, gemRate, kills, where = 0, 0, 0, 1
		for z = 1, p.zone do
			local zone = Config.Zones[z]
			local perSec = math.min(power / (hps[z] * avgHp), stats.targets / 0.65)
			local rate = perSec * zone.coins * avgCoin * stats.coins
			if rate * FIGHTING > bestRate then
				bestRate, gemRate, kills, where = rate * FIGHTING, perSec * avgGem * stats.gems * FIGHTING, perSec * FIGHTING, z
			end
		end
		-- the giant only pays if this team can beat it alone and in time, and nothing else is earned meanwhile
		local giantTime = Config.Boss.HP * hps[where] / (power * stats.boss)
		local wins = giantTime < Config.Boss.LENGTH * 0.8
		local bossShare = if wins then STEP / Config.Boss.EVERY else 0
		if wins then
			bestRate *= 1 - giantTime / Config.Boss.EVERY
		end
		clock += STEP
		kinds += kills * STEP
		p.mastery[tostring(where)] = (p.mastery[tostring(where)] or 0) + kills * STEP
		local income = bestRate + F.foundryIncome(p, stats)
		p.coins += income * STEP + Config.Zones[where].coins * stats.coins * Config.Boss.COINS * bossShare
		p.gems += gemRate * STEP + SIDE_GEMS * STEP / 3600 + 0.05 * STEP + Config.Boss.GEMS * stats.gems * bossShare
		p.tokens += STEP / Config.METEOR_INTERVAL + SIDE_TOKENS * STEP / 3600
		shards += Config.Boss.SHARDS * stats.shards * bossShare
		for _, id in p.equipped do
			local pet = p.pets[id]
			pet.xp += kills * STEP * avgHp * stats.xp
			while pet.lv < Config.PET_MAX_LEVEL and pet.xp >= F.petXpNeeded(pet.lv) do
				pet.xp -= F.petXpNeeded(pet.lv)
				pet.lv += 1
			end
			if shards >= Config.ENCHANT_COST and (pet.el or 0) < 3 then
				shards -= Config.ENCHANT_COST
				pet.e, pet.el = F.rollEnchant(rng)
			end
		end
		-- progress
		local rebirthCost = F.rebirthCost(p.rebirths)
		local nextZone = p.zone + 1
		if opts.targets and nextZone > p.bestZone and opts.targets[nextZone] and not costs[nextZone] then
			local segment = (opts.targets[nextZone] - (opts.targets[nextZone - 1] or 0)) * 3600
			if clock >= opts.targets[nextZone] * 3600 - segment * 0.3 then
				local cost = math.max(p.coins, 0) + income * math.max(60, opts.targets[nextZone] * 3600 - clock)
				cost = math.max(cost, (costs[nextZone - 1] or 0) * 2.5)
				local digits = 10 ^ (math.floor(math.log10(cost)) - 1)
				costs[nextZone] = math.floor(cost / digits + 0.5) * digits
				-- a team arriving here should need a good second per monster, but no island is a sudden wall or a pushover
				local hp = math.clamp(power / avgHp / 0.8, hps[nextZone - 1] * 4, hps[nextZone - 1] * 14)
				digits = 10 ^ (math.floor(math.log10(hp)) - 1)
				hps[nextZone] = math.floor(hp / digits + 0.5) * digits
				Config.ZoneCosts[nextZone] = costs[nextZone]
				Tree.reprice()
			end
		end
		local price = costs[nextZone]
		if p.coins >= rebirthCost and clock - lastRebirth > 600 and p.zone == p.bestZone and p.zone >= 4 then
			p.coins, p.machines, lastRebirth = 0, {}, clock
			p.zone = F.zoneAfterRebirth(p.zone, stats.start)
			p.tokens += F.rebirthTokens(p.rebirths)
			p.rebirths += 1
			p.gems += Config.Rebirth.gems
			mark("REBIRTH " .. p.rebirths)
		elseif price and p.coins >= price then
			p.coins -= price
			p.zone = nextZone
			if nextZone > p.bestZone then
				p.bestZone = nextZone
				unlockedAt[nextZone] = clock / 3600
				p.gems += questGems[nextZone - 1] or 0
				p.gems += Config.chestGems(nextZone)
				mark(`{nextZone} {Config.Zones[nextZone].name}`)
				if opts.log == "goals" then
					local owned, learned = 0, 0
					for _ in p.machines do
						owned += 1
					end
					for _ in p.skills do
						learned += 1
					end
					print(
						`      rebirths {p.rebirths}  rolled {hatched}  found {F.indexCount(p.index)}  beaten {math.floor(kinds)}  machines {owned}  skills {learned}  stars {F.totalStars(p.mastery)}  tree {Tree.count(
							p.tree
						)}  dice {math.floor(diceMade)}  gems {math.floor(p.gems + spent.gems)}  hours {string.format("%.2f", clock / 3600)}`
					)
				end
			end
		end
		local target = price or rebirthCost
		for i in Config.Machines do
			local level = p.machines[tostring(i)] or 0
			if (i == 1 or p.machines[tostring(i - 1)]) and level < Config.Foundry.MAX_LEVEL then
				local cost = F.machineCost(i, level, stats.machinePrice)
				local gain = (F.machineIncome(i, level + 1) - F.machineIncome(i, level)) * stats.foundry
				if p.coins >= cost and (cost / gain < 240 or cost < target * 0.03) then
					p.coins -= cost
					p.machines[tostring(i)] = level + 1
				end
			end
		end
		local bought = nil
		for node in open do -- the tree: whatever doesn't hold up the next island for long
			local cost = Tree.cost(node)
			if p[node.cur] >= cost and (node.cur ~= "coins" or cost <= target * 0.3) then
				p[node.cur] -= cost
				p.tree[node.id] = true
				spent[node.cur] += cost
				bought = node
				break
			end
		end
		if bought then
			open[bought] = nil
			for _, node in Tree.List do
				if node.req == bought.id then
					open[node] = true
				end
			end
			if opts.log == "nodes" then
				mark(`  + {bought.name}`)
			end
		end
		for _, skill in Skills.List do
			if p.tokens >= skill.cost and Skills.canBuy(p.skills, skill.id, p.bestZone) then
				p.tokens -= skill.cost
				p.skills[skill.id] = true
			end
		end
		while Config.IndexMilestones[p.indexClaimed + 1] and F.indexCount(p.index) >= Config.IndexMilestones[p.indexClaimed + 1] do
			p.indexClaimed += 1
			p.gems += Config.IndexMilestones[p.indexClaimed] * Config.INDEX_GEMS
			p.tokens += 2
		end
	end
	mark(`end: {Fmt.commas(hatched)} rolled, {F.indexCount(p.index)} found, {p.rebirths} rebirths, best pull {Fmt.oneIn(bestPull)}`)
	if opts.log then
		for _, id in p.equipped do
			print("   ", Fmt.petName(p.pets[id]), Pets.Defs[p.pets[id].id].rarity, "level " .. p.pets[id].lv)
		end
		local skills = 0
		for _ in p.skills do
			skills += 1
		end
		print(`    tree {Tree.count(p.tree)}/{#Tree.List - 1}, skills {skills}/{#Skills.List}, stars {F.totalStars(p.mastery)}/{#Config.Zones * 3}, best island {p.bestZone}`)
	end
	return { unlockedAt = unlockedAt, costs = costs, hps = hps, bestZone = p.bestZone, rebirths = p.rebirths }
end

return Bot
