--!strict
-- The skill tree: one web of upgrades that grows out of the star in its middle. A node can be bought as soon as the one it
-- hangs on is owned, every node is bought once and stays through rebirths. Coins, gems and dice (one for every pet rolled)
-- pay for it. Where the nodes are and what they are meant to cost is written by tools/tree/grow.py.
local Config = require(script.Parent.Config)
local NODES = require(script.Parent.TreeNodes)

-- text: %s is the amount of one node; flat amounts are written as they are, the others as a percentage
export type Line = { name: string, stat: string, icon: string, color: Color3, text: string, flat: boolean, hint: string? }
export type Node = {
	id: string,
	line: string,
	step: number,
	name: string,
	text: string,
	cur: string,
	amount: number,
	at: number,
	share: number,
	x: number,
	y: number,
	req: string?,
	big: boolean,
	order: number,
}

local rgb = Color3.fromRGB
local Tree = {}
local function line(name: string, stat: string, icon: string, color: Color3, text: string, flat: boolean?, hint: string?): Line
	return { name = name, stat = stat, icon = icon, color = color, text = text, flat = flat == true, hint = hint }
end
Tree.Lines = {
	core = line("Starfall Core", "none", "star", rgb(255, 206, 72), "Where everything begins"),
	-- rolling
	auto = line("Auto Roll", "autoRoll", "auto", rgb(255, 96, 196), "Rolls for you, forever", true, "The button next to ROLL turns it on and off."),
	rolls = line("Quick Hands", "rollSpeed", "dice", rgb(255, 122, 200), "+%s%% roll speed"),
	luck = line("Four-Leaf Charm", "luck", "clover", rgb(84, 224, 96), "+%s%% luck"),
	dice = line("Dice Collector", "dice", "dice2", rgb(190, 130, 255), "+%s%% dice"),
	special = line("Pet Polish", "special", "paint", rgb(255, 146, 226), "+%s%% shiny and big pets"),
	mutate = line("Strange Skies", "mutate", "swirl", rgb(132, 120, 255), "+%s%% mutation chance"),
	bonus = line("Loaded Dice", "bonus", "fire", rgb(255, 150, 60), "+%s%% luck on bonus rolls"),
	hatch = line("One More Pet", "hatch", "paw", rgb(255, 104, 168), "+%s pet per roll", true),
	lucky = line("Lucky Rolls", "lucky", "clover", rgb(120, 240, 90), "Lucky Rolls come sooner", true, "One roll less between two Lucky Rolls."),
	rainbow = line("Rainbow Rolls", "rainbow", "gem", rgb(255, 120, 230), "Rainbow Rolls come sooner", true, "%s rolls less between two Rainbow Rolls."),
	comet = line("Comet Rolls", "comet", "meteor", rgb(255, 170, 70), "A roll with 25x luck", true, "Once every %s rolls."),
	-- loot
	coins = line("Coin Magnet", "coins", "coin", rgb(255, 200, 48), "+%s%% coins"),
	gems = line("Gem Compass", "gems", "gem", rgb(70, 190, 255), "+%s%% gems"),
	jackpot = line("Jackpot", "jackpot", "chest", rgb(255, 168, 40), "+%s%% jackpot chance", false, "A jackpot monster drops 10x the coins."),
	shards = line("Shard Hunter", "shards", "bits", rgb(255, 120, 130), "+%s%% Boss Shards"),
	-- the hero
	power = line("Sharper Claws", "power", "sword", rgb(255, 88, 92), "+%s%% pet power"),
	crit = line("Weak Points", "crit", "target", rgb(255, 124, 84), "+%s%% crit chance"),
	critdmg = line("Shatterpoint", "critDamage", "bolt", rgb(255, 96, 140), "+%s%% crit damage"),
	tap = line("Heavy Hands", "tap", "c_knuckle", rgb(255, 158, 74), "+%s%% tap damage"),
	punch = line("Auto Punch", "punch", "t_lift", rgb(255, 176, 50), "+%s hits a second", true, "You hit what your pets are fighting, all by yourself."),
	targets = line("Wide Swing", "targets", "eye", rgb(255, 110, 110), "+%s monster hit at once", true),
	slots = line("Pet Handler", "slots", "paw", rgb(255, 104, 168), "+%s equipped pet", true),
	boss = line("Giant Slayer", "boss", "crown", rgb(255, 128, 60), "+%s%% damage to giants"),
	raid = line("Rift Breaker", "raid", "dust", rgb(186, 104, 255), "+%s%% damage in raids"),
	xp = line("Training Ground", "xp", "book", rgb(120, 224, 130), "+%s%% pet XP"),
	-- the wide world
	storage = line("Bigger Backpack", "storage", "bag", rgb(64, 214, 196), "+%s pet storage", true),
	speed = line("Swift Boots", "speed", "t_run", rgb(80, 220, 255), "+%s walk speed", true),
	foundry = line("Steam Pipes", "foundry", "factory", rgb(255, 132, 84), "+%s%% foundry income"),
	night = line("Night Lights", "offline", "clock", rgb(130, 140, 255), "+%s offline hours", true),
	meteor = line("Meteor Hammer", "meteor", "meteor", rgb(255, 140, 70), "+%s%% meteor rewards"),
	pearls = line("Pearl Diver", "pearls", "pearl", rgb(130, 226, 255), "+%s%% pearls from fish"),
} :: { [string]: Line }

local ROMAN = { { 10, "X" }, { 9, "IX" }, { 5, "V" }, { 4, "IV" }, { 1, "I" } }
local function roman(n: number): string
	local out = ""
	for _, pair in ROMAN do
		while n >= pair[1] :: number do
			out ..= pair[2] :: string
			n -= pair[1] :: number
		end
	end
	return out
end

local count: { [string]: number } = {}
for _, row in NODES do
	count[row[1]] = math.max(count[row[1]] or 0, row[2])
end
Tree.List = {} :: { Node }
Tree.ById = {} :: { [string]: Node }
for order, row in NODES do
	local def = Tree.Lines[row[1]]
	local amount: number = row[4]
	local parent = NODES[row[9]]
	local node: Node = {
		id = `{row[1]}{row[2]}`,
		line = row[1],
		step = row[2],
		name = if count[row[1]] > 1 then `{def.name} {roman(row[2])}` else def.name,
		text = string.format(def.text, tostring(if def.flat then amount else math.floor(amount * 1000 + 0.5) / 10)),
		cur = row[3],
		amount = amount,
		at = row[5],
		share = row[6],
		x = row[7],
		y = row[8],
		req = if parent then `{parent[1]}{parent[2]}` else nil,
		big = row[10],
		order = order,
	}
	table.insert(Tree.List, node)
	Tree.ById[node.id] = node
end
Tree.CORE = Tree.List[1].id -- everybody has it

-- Prices ---------------------------------------------------------------------------
-- What a player earns in dice and gems during each island (coins follow from the price of the next island). Taken from
-- tools/simulate; between the given islands it grows evenly.
local EARNED: { [string]: { { number } } } = {
	dice = { { 1, 90 }, { 2, 700 }, { 3, 1_700 }, { 4, 3_800 }, { 6, 12_000 }, { 8, 21_000 }, { 10, 32_000 }, { 13, 60_000 }, { 18, 180_000 }, { 24, 380_000 }, { 36, 480_000 } },
	gems = { { 1, 300 }, { 2, 1_800 }, { 3, 4_000 }, { 4, 9_000 }, { 6, 28_000 }, { 8, 50_000 }, { 12, 95_000 }, { 18, 260_000 }, { 24, 400_000 }, { 36, 420_000 } },
}
local FIRST = { auto1 = 15, coins1 = 150, luck1 = 400, storage1 = 300, power1 = 15, tap1 = 900, rolls1 = 40, coins2 = 1_200 } :: { [string]: number }
local LAST_GROWTH = 6 -- the island after the last one would cost this many times as much
local function earned(cur: string, island: number): number
	if cur == "coins" then
		local costs = Config.ZoneCosts
		return if island >= #Config.Zones then (costs[#Config.Zones] or math.huge) * LAST_GROWTH else costs[island + 1] or math.huge
	end
	local points = EARNED[cur]
	for i = 2, #points do
		local a, b = points[i - 1], points[i]
		if island <= b[1] then
			return a[2] * (b[2] / a[2]) ^ ((island - a[1]) / (b[1] - a[1]))
		end
	end
	return points[#points][2]
end
local function round(value: number): number -- two digits are enough for a price
	if value < 10 or value == math.huge then
		return math.ceil(value)
	end
	local digits = 10 ^ (math.floor(math.log10(value)) - 1)
	return math.floor(value / digits + 0.5) * digits
end
local prices: { [string]: number } = {}
-- Works out all prices again, for the tool that changes what the islands cost.
function Tree.reprice()
	for _, node in Tree.List do
		local island = math.max(1, math.floor(node.at))
		local price = if node.id == Tree.CORE then 0 else FIRST[node.id] or round(earned(node.cur, island) * node.share * (1 + 0.6 * (node.at - island)))
		local last = prices[`{node.line}{node.step - 1}`]
		prices[node.id] = if last and price < math.huge then math.max(price, round(last * 1.15)) else price
	end
end
Tree.reprice()
function Tree.cost(node: Node): number
	return prices[node.id]
end

-- What a player has ----------------------------------------------------------------
function Tree.has(owned: { [string]: any }, id: string): boolean
	return id == Tree.CORE or owned[id] ~= nil
end
-- Whether a node is next in line; paying for it is a different matter.
function Tree.canBuy(owned: { [string]: any }, id: string): boolean
	local node = Tree.ById[id]
	return node ~= nil and node.req ~= nil and owned[id] == nil and Tree.has(owned, node.req)
end
-- The sum of every stat over all owned nodes.
function Tree.totals(owned: { [string]: any }): { [string]: number }
	local totals: { [string]: number } = {}
	for _, def in Tree.Lines do
		totals[def.stat] = 0
	end
	for id in owned do
		local node = Tree.ById[id]
		if node then
			local stat = Tree.Lines[node.line].stat
			totals[stat] += node.amount
		end
	end
	return totals
end
function Tree.count(owned: { [string]: any }): number
	local n = 0
	for id in owned do
		n += if Tree.ById[id] then 1 else 0
	end
	return n
end

return Tree
