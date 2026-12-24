--!strict
-- The skill tree: three pages of six branches, one page per world. Every node is bought once with Star Tokens.
-- Branch rows: { name, stat, amount, cost? }. Where a node sits, what it needs and what it costs come from LAYOUT.
export type Skill = { id: string, branch: number, name: string, stat: string, amount: number, cost: number, x: number, y: number, req: string?, big: boolean, page: number }

local Skills = {}
Skills.Stats = { -- how each stat is written on screen. percent=false means a flat amount
	power = { "pet power", true },
	coins = { "coins", true },
	luck = { "luck", true },
	rollSpeed = { "roll speed", true },
	hatch = { "pet per roll", false },
	bonus = { "luck on bonus rolls", true },
	gems = { "gems", true },
	foundry = { "foundry income", true },
	crit = { "crit chance", true },
	critDamage = { "crit damage", true },
	tap = { "tap damage", true },
	xp = { "pet XP", true },
	special = { "special pet chance", true },
	mutate = { "mutation chance", true },
	potion = { "potion duration", true },
	meteor = { "meteor rewards", true },
	boss = { "damage to giants", true },
	shards = { "Boss Shards", true },
	machineSale = { "cheaper machines", true },
	speed = { "walk speed", true },
	slots = { "equipped pet", false },
	storage = { "pet storage", false },
	offline = { "offline hours", false },
	start = { "more island kept after rebirth", false },
	targets = { "monster hit at once", false },
}

-- { cost, x, y, parent }: x and y are branch-local, y being the distance from the centre
local LAYOUT = {
	{ 1, 0, 1 },
	{ 1, 0, 2, 1 },
	{ 2, -1, 3, 2 },
	{ 2, 1, 3, 2 },
	{ 4, -1, 4, 3 },
	{ 4, 1, 4, 4 },
	{ 6, 0, 5, 2 },
	{ 5, -1, 6, 5 },
	{ 5, 1, 6, 6 },
	{ 5, 0, 7, 7 },
	{ 8, -1, 8, 8 },
	{ 8, 1, 8, 9 },
	{ 20, 0, 9, 10 },
}
Skills.PER_PAGE = 6
Skills.Pages = { -- zone: the best island you need to have reached to open it. cost multiplies every node on it
	{ name = "Starfall", zone = 1, cost = 1 },
	{ name = "Dreamtide", zone = 13, cost = 2 },
	{ name = "The Beyond", zone = 25, cost = 4 },
}

Skills.Branches = {
	{
		name = "Might",
		color = Color3.fromRGB(255, 92, 92),
		icon = "sword",
		nodes = {
			{ "Sharp Claws", "power", 0.10 },
			{ "Hunter", "power", 0.10 },
			{ "Keen Eye", "crit", 0.03 },
			{ "Heavy Paw", "tap", 0.25 },
			{ "Bullseye", "critDamage", 0.50 },
			{ "Fists of Stone", "tap", 0.50 },
			{ "WARLORD", "power", 0.50 },
			{ "Deadeye", "crit", 0.05 },
			{ "Sweeping Strikes", "targets", 1, 8 },
			{ "Savagery", "power", 0.20 },
			{ "Executioner", "critDamage", 1 },
			{ "Rampage", "power", 0.25 },
			{ "TITAN'S WRATH", "power", 1 },
		},
	},
	{
		name = "Fortune",
		color = Color3.fromRGB(96, 224, 112),
		icon = "clover",
		nodes = {
			{ "Lucky Penny", "luck", 0.10 },
			{ "Horseshoe", "luck", 0.10 },
			{ "Quick Flick", "rollSpeed", 0.05 },
			{ "Golden Touch", "special", 0.25 },
			{ "Sleight of Hand", "rollSpeed", 0.10 },
			{ "Midas", "special", 0.50 },
			{ "FOUR-LEAF CROWN", "luck", 0.50 },
			{ "Strange Weather", "mutate", 0.50 },
			{ "Alchemist's Eye", "special", 0.75 },
			{ "Serendipity", "luck", 0.20 },
			{ "Storm Caller", "mutate", 1 },
			{ "Gilded World", "special", 1 },
			{ "FATE'S CHOSEN", "luck", 1 },
		},
	},
	{
		name = "Wealth",
		color = Color3.fromRGB(255, 200, 64),
		icon = "coin",
		nodes = {
			{ "Pocket Change", "coins", 0.10 },
			{ "Coin Purse", "coins", 0.10 },
			{ "Gem Sense", "gems", 0.10 },
			{ "Haggler", "coins", 0.15 },
			{ "Jeweller", "gems", 0.20 },
			{ "Investor", "coins", 0.20 },
			{ "GOLD RUSH", "coins", 0.50 },
			{ "Gem Rush", "gems", 0.30 },
			{ "Banker", "coins", 0.25 },
			{ "Treasurer", "coins", 0.25 },
			{ "Diamond Mind", "gems", 0.50 },
			{ "Tycoon", "coins", 0.35 },
			{ "DRAGON'S HOARD", "coins", 1 },
		},
	},
	{
		name = "Industry",
		color = Color3.fromRGB(255, 148, 60),
		icon = "factory",
		nodes = {
			{ "Oiled Gears", "foundry", 0.10 },
			{ "Overtime", "foundry", 0.15 },
			{ "Night Shift", "offline", 1 },
			{ "Bulk Orders", "machineSale", 0.05 },
			{ "Graveyard Shift", "offline", 2 },
			{ "Supply Chain", "machineSale", 0.10 },
			{ "ASSEMBLY LINE", "foundry", 0.50 },
			{ "Sleepless", "offline", 3 },
			{ "Recycling", "machineSale", 0.10 },
			{ "Automation", "foundry", 0.35 },
			{ "Perpetual Motion", "offline", 6 },
			{ "Mass Production", "foundry", 0.50 },
			{ "STAR ENGINE", "foundry", 2 },
		},
	},
	{
		name = "Bond",
		color = Color3.fromRGB(255, 120, 190),
		icon = "paw",
		nodes = {
			{ "Belly Rubs", "xp", 0.10 },
			{ "Big Backpack", "storage", 25 },
			{ "Good Trainer", "xp", 0.25 },
			{ "Kennel", "storage", 25 },
			{ "Coach", "xp", 0.50 },
			{ "Stable", "storage", 50 },
			{ "PACK LEADER", "slots", 1, 8 },
			{ "Mentor", "xp", 0.50 },
			{ "Ranch", "storage", 50 },
			{ "Alpha", "slots", 1, 12 },
			{ "Beastmaster", "xp", 1 },
			{ "Sanctuary", "storage", 100 },
			{ "ONE HEART", "slots", 1, 25 },
		},
	},
	{
		name = "Voyage",
		color = Color3.fromRGB(84, 176, 255),
		icon = "island",
		nodes = {
			{ "Light Steps", "speed", 0.10 },
			{ "Slow Sip", "potion", 0.10 },
			{ "Long Brew", "potion", 0.25 },
			{ "Stargazer", "meteor", 0.25 },
			{ "Master Brewer", "potion", 0.50 },
			{ "Meteor Hunter", "meteor", 0.50 },
			{ "HEAD START", "start", 1 },
			{ "Wind Runner", "speed", 0.15 },
			{ "Skybreaker", "meteor", 0.50 },
			{ "Shortcut", "start", 1 },
			{ "Endless Flask", "potion", 1 },
			{ "Star Chaser", "meteor", 1 },
			{ "BEYOND THE SKY", "start", 2 },
		},
	},
	-- page 2: opens with Dreamtide
	{
		name = "Dice",
		color = Color3.fromRGB(90, 230, 255),
		icon = "dice",
		nodes = {
			{ "Warm Hands", "rollSpeed", 0.05 },
			{ "Weighted Dice", "bonus", 0.10 },
			{ "Snake Eyes", "bonus", 0.10 },
			{ "Snap Roll", "rollSpeed", 0.05 },
			{ "Double Six", "bonus", 0.20 },
			{ "Nimble Fingers", "rollSpeed", 0.10 },
			{ "ONE MORE DIE", "hatch", 1 },
			{ "Lucky Streak", "bonus", 0.20 },
			{ "Whirlwind", "rollSpeed", 0.10 },
			{ "Card Shark", "bonus", 0.20 },
			{ "Hot Table", "bonus", 0.30 },
			{ "Blur", "rollSpeed", 0.15 },
			{ "HOUSE ALWAYS LOSES", "bonus", 1 },
		},
	},
	{
		name = "Polish",
		color = Color3.fromRGB(255, 150, 220),
		icon = "star",
		nodes = {
			{ "Soft Cloth", "special", 0.10 },
			{ "Fresh Coat", "special", 0.10 },
			{ "Glitter", "special", 0.20 },
			{ "Odd Cloud", "mutate", 0.20 },
			{ "Mirror Shine", "special", 0.25 },
			{ "Static Air", "mutate", 0.30 },
			{ "SHOWROOM", "special", 0.50 },
			{ "Growth Spurt", "special", 0.25 },
			{ "Wild Weather", "mutate", 0.40 },
			{ "Collector's Eye", "special", 0.30 },
			{ "Prismatic", "special", 0.50 },
			{ "Eye of the Storm", "mutate", 0.75 },
			{ "ONE OF A KIND", "special", 1.5 },
		},
	},
	{
		name = "Giant Hunt",
		color = Color3.fromRGB(255, 110, 80),
		icon = "crown",
		nodes = {
			{ "Aim for the Toes", "boss", 0.10 },
			{ "Slingshot", "boss", 0.15 },
			{ "Shard Pouch", "shards", 0.15 },
			{ "Climber", "boss", 0.20 },
			{ "Shard Sack", "shards", 0.20 },
			{ "Weak Knees", "boss", 0.30 },
			{ "GIANT SLAYER", "boss", 0.75 },
			{ "Shard Cart", "shards", 0.25 },
			{ "Topple", "boss", 0.40 },
			{ "Trophy Wall", "shards", 0.25 },
			{ "Shard Caravan", "shards", 0.40 },
			{ "Earthshaker", "boss", 0.75 },
			{ "BIGGER THEY ARE", "boss", 2 },
		},
	},
	{
		name = "Fury",
		color = Color3.fromRGB(255, 70, 110),
		icon = "sword",
		nodes = {
			{ "War Paint", "power", 0.20 },
			{ "Pressure", "critDamage", 0.30 },
			{ "Focus", "crit", 0.03 },
			{ "Fast Fists", "tap", 0.50 },
			{ "Lethal", "critDamage", 0.50 },
			{ "Knuckles", "tap", 1 },
			{ "BERSERK", "power", 1 },
			{ "Sixth Sense", "crit", 0.05 },
			{ "Cleave", "targets", 1, 8 },
			{ "Bloodhound", "power", 0.50 },
			{ "Finisher", "critDamage", 1 },
			{ "Stampede", "power", 0.75 },
			{ "UNSTOPPABLE", "power", 2 },
		},
	},
	{
		name = "Commerce",
		color = Color3.fromRGB(255, 176, 40),
		icon = "coin",
		nodes = {
			{ "Market Stall", "coins", 0.20 },
			{ "Regulars", "coins", 0.20 },
			{ "Gem Setter", "gems", 0.15 },
			{ "Extra Shift", "foundry", 0.40 },
			{ "Appraiser", "gems", 0.25 },
			{ "Franchise", "foundry", 0.60 },
			{ "GRAND BAZAAR", "coins", 1 },
			{ "Gem Auction", "gems", 0.30 },
			{ "Trade Winds", "coins", 0.50 },
			{ "Monopoly", "foundry", 1 },
			{ "Crown Jewels", "gems", 0.50 },
			{ "Merchant Fleet", "coins", 0.75 },
			{ "MONEY TREE", "coins", 2 },
		},
	},
	{
		name = "Kinship",
		color = Color3.fromRGB(150, 230, 130),
		icon = "paw",
		nodes = {
			{ "Snack Time", "xp", 0.20 },
			{ "Bunk Beds", "storage", 50 },
			{ "Playdate", "xp", 0.40 },
			{ "Treehouse", "storage", 50 },
			{ "Obedience", "xp", 0.60 },
			{ "Meadow", "storage", 100 },
			{ "ROOM FOR ONE MORE", "slots", 1, 10 },
			{ "Old Friends", "xp", 0.75 },
			{ "Preserve", "storage", 100 },
			{ "Homebody", "start", 1, 10 },
			{ "Whisperer", "xp", 1 },
			{ "Ark", "storage", 200 },
			{ "FAMILY", "slots", 1, 25 },
		},
	},
	-- page 3: opens with The Beyond
	{
		name = "Destiny",
		color = Color3.fromRGB(70, 255, 170),
		icon = "clover",
		nodes = {
			{ "Good Omen", "luck", 0.15 },
			{ "Tea Leaves", "luck", 0.15 },
			{ "Crystal Ball", "bonus", 0.20 },
			{ "Shooting Star", "luck", 0.20 },
			{ "Prophecy", "bonus", 0.30 },
			{ "Wishbone", "luck", 0.25 },
			{ "WRITTEN IN STARS", "luck", 0.75 },
			{ "Seventh Son", "bonus", 0.40 },
			{ "Blessing", "luck", 0.35 },
			{ "Charmed Life", "luck", 0.40 },
			{ "Rainbow's End", "bonus", 0.60 },
			{ "Miracle", "luck", 0.50 },
			{ "THE CHOSEN ONE", "luck", 2 },
		},
	},
	{
		name = "Cosmos",
		color = Color3.fromRGB(150, 120, 255),
		icon = "meteor",
		nodes = {
			{ "Night Sky", "mutate", 0.30 },
			{ "Comet Trail", "meteor", 0.40 },
			{ "Nebula", "mutate", 0.40 },
			{ "Impact", "meteor", 0.50 },
			{ "Supernova", "mutate", 0.50 },
			{ "Crater", "meteor", 0.75 },
			{ "EVENT HORIZON", "special", 1 },
			{ "Gravity Well", "mutate", 0.75 },
			{ "Meteor Shower", "meteor", 1 },
			{ "Stardust", "special", 0.75 },
			{ "Dark Matter", "mutate", 1 },
			{ "Extinction", "meteor", 1.5 },
			{ "BIG BANG", "special", 2.5 },
		},
	},
	{
		name = "Ascension",
		color = Color3.fromRGB(255, 100, 70),
		icon = "sword",
		nodes = {
			{ "First Step", "power", 0.40 },
			{ "Inner Fire", "power", 0.40 },
			{ "Clarity", "critDamage", 0.75 },
			{ "Momentum", "tap", 1.5 },
			{ "Transcend", "critDamage", 1 },
			{ "Meteor Fist", "tap", 2.5 },
			{ "DEMIGOD", "power", 2 },
			{ "All-Seeing", "crit", 0.05 },
			{ "Shockwave", "targets", 1, 8 },
			{ "Radiance", "power", 1 },
			{ "Judgement", "critDamage", 2 },
			{ "Legion", "power", 1.5 },
			{ "GODHOOD", "power", 5 },
		},
	},
	{
		name = "Infinity",
		color = Color3.fromRGB(255, 160, 90),
		icon = "factory",
		nodes = {
			{ "Blueprints", "foundry", 0.75 },
			{ "Robotics", "foundry", 0.75 },
			{ "Dream Shift", "offline", 3 },
			{ "Wholesale", "machineSale", 0.05 },
			{ "Time Zones", "offline", 5 },
			{ "Self-Repair", "machineSale", 0.10 },
			{ "SINGULARITY", "foundry", 2 },
			{ "Never Closed", "offline", 6 },
			{ "Nanotech", "machineSale", 0.10 },
			{ "Cold Fusion", "foundry", 1.5 },
			{ "Always On", "offline", 10 },
			{ "Dyson Sphere", "foundry", 2.5 },
			{ "INFINITE LOOP", "foundry", 6 },
		},
	},
	{
		name = "Royalty",
		color = Color3.fromRGB(255, 220, 90),
		icon = "gem",
		nodes = {
			{ "Tribute", "coins", 0.40 },
			{ "Gilded Gates", "coins", 0.40 },
			{ "Signet Ring", "gems", 0.25 },
			{ "Royal Hunt", "shards", 0.30 },
			{ "Sceptre", "gems", 0.40 },
			{ "Spoils of War", "shards", 0.40 },
			{ "CORONATION", "coins", 2 },
			{ "Treasury", "gems", 0.50 },
			{ "Bounty", "shards", 0.50 },
			{ "Golden Age", "coins", 1.5 },
			{ "Diamond Throne", "gems", 0.75 },
			{ "Empire", "coins", 2.5 },
			{ "KING OF EVERYTHING", "coins", 5 },
		},
	},
	{
		name = "Timeless",
		color = Color3.fromRGB(120, 190, 255),
		icon = "arrow",
		nodes = {
			{ "Second Wind", "rollSpeed", 0.05 },
			{ "Bottled Time", "potion", 0.50 },
			{ "Fast Forward", "rollSpeed", 0.10 },
			{ "Light Feet", "speed", 0.10 },
			{ "Overclock", "rollSpeed", 0.10 },
			{ "Deep Pockets", "potion", 0.75 },
			{ "TIME LOOP", "hatch", 1 },
			{ "Rewind", "start", 1, 10 },
			{ "Aged Potions", "potion", 1 },
			{ "Hourglass", "rollSpeed", 0.15 },
			{ "Memory", "start", 1, 12 },
			{ "Eternal Flask", "potion", 1.5 },
			{ "BEYOND TIME", "rollSpeed", 0.40 },
		},
	},
}

Skills.List = {} :: { Skill }
Skills.ById = {} :: { [string]: Skill }
for branchIndex, branch in Skills.Branches do
	local page = (branchIndex - 1) // Skills.PER_PAGE + 1
	for index, row in branch.nodes :: { any } do
		local place = LAYOUT[index]
		local skill: Skill = {
			id = `{branchIndex}_{index}`,
			branch = branchIndex,
			name = row[1],
			stat = row[2],
			amount = row[3],
			cost = (row[4] or place[1]) * Skills.Pages[page].cost,
			x = place[2],
			y = place[3],
			req = if place[4] then `{branchIndex}_{place[4]}` else nil,
			big = string.upper(row[1]) == row[1],
			page = page,
		}
		table.insert(Skills.List, skill)
		Skills.ById[skill.id] = skill
	end
end

function Skills.describe(skill: Skill): string
	local text = (Skills.Stats :: any)[skill.stat]
	if skill.stat == "machineSale" then
		return `{math.round(skill.amount * 100)}% {text[1]}`
	end
	return if text[2] then `+{math.round(skill.amount * 100)}% {text[1]}` else `+{skill.amount} {text[1]}{if skill.amount > 1 and skill.stat ~= "storage" and skill.stat ~= "offline" then "s" else ""}`
end
-- Adds up every owned node. Unknown ids (from removed nodes) are ignored.
function Skills.totals(owned: { [string]: any }): { [string]: number }
	local totals = {}
	for stat in Skills.Stats :: any do
		totals[stat] = 0
	end
	for id in owned do
		local skill = Skills.ById[id]
		if skill then
			totals[skill.stat] += skill.amount
		end
	end
	return totals
end
function Skills.canBuy(owned: { [string]: any }, id: string, bestZone: number): boolean
	local skill = Skills.ById[id]
	return skill ~= nil and not owned[id] and bestZone >= Skills.Pages[skill.page].zone and (skill.req == nil or owned[skill.req] ~= nil)
end

return Skills
