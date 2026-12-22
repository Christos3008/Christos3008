--!strict
-- The skill tree. Six branches grow out of the centre; every node is bought once with Star Tokens.
-- Branch rows: { name, stat, amount, cost, x, y, parent }. x/y are branch-local (y = distance from the centre).
export type Skill = { id: string, branch: number, name: string, stat: string, amount: number, cost: number, x: number, y: number, req: string?, big: boolean }

local Skills = {}
Skills.Stats = { -- how each stat is written on screen. percent=false means a flat amount
	power = { "pet power", true },
	coins = { "coins", true },
	luck = { "egg luck", true },
	gems = { "gems", true },
	foundry = { "foundry income", true },
	crit = { "crit chance", true },
	critDamage = { "crit damage", true },
	tap = { "tap damage", true },
	xp = { "pet XP", true },
	golden = { "Golden and Rainbow chance", true },
	mutate = { "mutation chance", true },
	potion = { "potion duration", true },
	meteor = { "meteor rewards", true },
	eggSale = { "cheaper eggs", true },
	machineSale = { "cheaper machines", true },
	speed = { "walk speed", true },
	slots = { "equipped pet", false },
	storage = { "pet storage", false },
	offline = { "offline hours", false },
	start = { "island kept after rebirth", false },
	targets = { "crystal hit at once", false },
}

Skills.Branches = {
	{
		name = "Might",
		color = Color3.fromRGB(255, 92, 92),
		icon = "sword",
		nodes = {
			{ "Sharp Claws", "power", 0.10, 1, 0, 1 },
			{ "Hunter", "power", 0.10, 1, 0, 2, 1 },
			{ "Keen Eye", "crit", 0.03, 2, -1, 3, 2 },
			{ "Heavy Paw", "tap", 0.25, 2, 1, 3, 2 },
			{ "Bullseye", "critDamage", 0.50, 3, -1, 4, 3 },
			{ "Fists of Stone", "tap", 0.50, 3, 1, 4, 4 },
			{ "WARLORD", "power", 0.50, 6, 0, 5, 2 },
			{ "Deadeye", "crit", 0.05, 5, -1, 6, 5 },
			{ "Sweeping Strikes", "targets", 1, 8, 1, 6, 6 },
			{ "Savagery", "power", 0.20, 5, 0, 7, 7 },
			{ "Executioner", "critDamage", 1, 8, -1, 8, 8 },
			{ "Rampage", "power", 0.25, 8, 1, 8, 9 },
			{ "TITAN'S WRATH", "power", 1, 20, 0, 9, 10 },
		},
	},
	{
		name = "Fortune",
		color = Color3.fromRGB(96, 224, 112),
		icon = "clover",
		nodes = {
			{ "Lucky Penny", "luck", 0.10, 1, 0, 1 },
			{ "Horseshoe", "luck", 0.10, 1, 0, 2, 1 },
			{ "Bargain Eggs", "eggSale", 0.05, 2, -1, 3, 2 },
			{ "Golden Touch", "golden", 0.25, 2, 1, 3, 2 },
			{ "Egg Dealer", "eggSale", 0.10, 4, -1, 4, 3 },
			{ "Midas", "golden", 0.50, 4, 1, 4, 4 },
			{ "FOUR-LEAF CROWN", "luck", 0.50, 6, 0, 5, 2 },
			{ "Strange Weather", "mutate", 0.50, 5, -1, 6, 5 },
			{ "Alchemist's Eye", "golden", 0.75, 6, 1, 6, 6 },
			{ "Serendipity", "luck", 0.20, 5, 0, 7, 7 },
			{ "Storm Caller", "mutate", 1, 8, -1, 8, 8 },
			{ "Gilded World", "golden", 1, 8, 1, 8, 9 },
			{ "FATE'S CHOSEN", "luck", 1, 20, 0, 9, 10 },
		},
	},
	{
		name = "Wealth",
		color = Color3.fromRGB(255, 200, 64),
		icon = "coin",
		nodes = {
			{ "Pocket Change", "coins", 0.10, 1, 0, 1 },
			{ "Coin Purse", "coins", 0.10, 1, 0, 2, 1 },
			{ "Gem Sense", "gems", 0.10, 2, -1, 3, 2 },
			{ "Haggler", "coins", 0.15, 2, 1, 3, 2 },
			{ "Jeweller", "gems", 0.20, 4, -1, 4, 3 },
			{ "Investor", "coins", 0.20, 4, 1, 4, 4 },
			{ "GOLD RUSH", "coins", 0.50, 6, 0, 5, 2 },
			{ "Gem Rush", "gems", 0.30, 5, -1, 6, 5 },
			{ "Banker", "coins", 0.25, 5, 1, 6, 6 },
			{ "Treasurer", "coins", 0.25, 5, 0, 7, 7 },
			{ "Diamond Mind", "gems", 0.50, 8, -1, 8, 8 },
			{ "Tycoon", "coins", 0.35, 8, 1, 8, 9 },
			{ "DRAGON'S HOARD", "coins", 1, 20, 0, 9, 10 },
		},
	},
	{
		name = "Industry",
		color = Color3.fromRGB(255, 148, 60),
		icon = "factory",
		nodes = {
			{ "Oiled Gears", "foundry", 0.10, 1, 0, 1 },
			{ "Overtime", "foundry", 0.15, 1, 0, 2, 1 },
			{ "Night Shift", "offline", 1, 2, -1, 3, 2 },
			{ "Bulk Orders", "machineSale", 0.05, 2, 1, 3, 2 },
			{ "Graveyard Shift", "offline", 2, 4, -1, 4, 3 },
			{ "Supply Chain", "machineSale", 0.10, 4, 1, 4, 4 },
			{ "ASSEMBLY LINE", "foundry", 0.50, 6, 0, 5, 2 },
			{ "Sleepless", "offline", 3, 5, -1, 6, 5 },
			{ "Recycling", "machineSale", 0.10, 5, 1, 6, 6 },
			{ "Automation", "foundry", 0.35, 5, 0, 7, 7 },
			{ "Perpetual Motion", "offline", 6, 8, -1, 8, 8 },
			{ "Mass Production", "foundry", 0.50, 8, 1, 8, 9 },
			{ "STAR ENGINE", "foundry", 2, 20, 0, 9, 10 },
		},
	},
	{
		name = "Bond",
		color = Color3.fromRGB(255, 120, 190),
		icon = "paw",
		nodes = {
			{ "Belly Rubs", "xp", 0.10, 1, 0, 1 },
			{ "Big Backpack", "storage", 25, 1, 0, 2, 1 },
			{ "Good Trainer", "xp", 0.25, 2, -1, 3, 2 },
			{ "Kennel", "storage", 25, 2, 1, 3, 2 },
			{ "Coach", "xp", 0.50, 4, -1, 4, 3 },
			{ "Stable", "storage", 50, 4, 1, 4, 4 },
			{ "PACK LEADER", "slots", 1, 8, 0, 5, 2 },
			{ "Mentor", "xp", 0.50, 5, -1, 6, 5 },
			{ "Ranch", "storage", 50, 5, 1, 6, 6 },
			{ "Alpha", "slots", 1, 12, 0, 7, 7 },
			{ "Beastmaster", "xp", 1, 8, -1, 8, 8 },
			{ "Sanctuary", "storage", 100, 8, 1, 8, 9 },
			{ "ONE HEART", "slots", 1, 25, 0, 9, 10 },
		},
	},
	{
		name = "Voyage",
		color = Color3.fromRGB(84, 176, 255),
		icon = "island",
		nodes = {
			{ "Light Steps", "speed", 0.10, 1, 0, 1 },
			{ "Slow Sip", "potion", 0.10, 1, 0, 2, 1 },
			{ "Long Brew", "potion", 0.25, 2, -1, 3, 2 },
			{ "Stargazer", "meteor", 0.25, 2, 1, 3, 2 },
			{ "Master Brewer", "potion", 0.50, 4, -1, 4, 3 },
			{ "Meteor Hunter", "meteor", 0.50, 4, 1, 4, 4 },
			{ "HEAD START", "start", 1, 6, 0, 5, 2 },
			{ "Wind Runner", "speed", 0.15, 5, -1, 6, 5 },
			{ "Skybreaker", "meteor", 0.50, 5, 1, 6, 6 },
			{ "Shortcut", "start", 1, 8, 0, 7, 7 },
			{ "Endless Flask", "potion", 1, 8, -1, 8, 8 },
			{ "Star Chaser", "meteor", 1, 8, 1, 8, 9 },
			{ "BEYOND THE SKY", "start", 2, 20, 0, 9, 10 },
		},
	},
}

Skills.List = {} :: { Skill }
Skills.ById = {} :: { [string]: Skill }
for branchIndex, branch in Skills.Branches do
	for index, row in branch.nodes :: { any } do
		local skill: Skill = {
			id = `{branchIndex}_{index}`,
			branch = branchIndex,
			name = row[1],
			stat = row[2],
			amount = row[3],
			cost = row[4],
			x = row[5],
			y = row[6],
			req = if row[7] then `{branchIndex}_{row[7]}` else nil,
			big = string.upper(row[1]) == row[1],
		}
		table.insert(Skills.List, skill)
		Skills.ById[skill.id] = skill
	end
end

function Skills.describe(skill: Skill): string
	local text = (Skills.Stats :: any)[skill.stat]
	if skill.stat == "eggSale" or skill.stat == "machineSale" then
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
function Skills.canBuy(owned: { [string]: any }, id: string): boolean
	local skill = Skills.ById[id]
	return skill ~= nil and not owned[id] and (skill.req == nil or owned[skill.req] ~= nil)
end

return Skills
