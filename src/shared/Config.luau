--!strict
-- Every balance number in the game lives here. Tune freely, then run `lune run tools/simulate`.
local Config = {}

Config.VERSION = 1
Config.MAX_PLAYERS = 12

export type Zone = {
	name: string,
	color: Color3,
	accent: Color3,
	rock: Color3,
	material: Enum.Material,
	cost: number,
	hp: number,
	coins: number,
	egg: string,
	eggCost: number,
	blurb: string,
}
local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

-- hp / coins are for a SMALL crystal; other crystal kinds multiply them.
Config.Zones = {
	{
		name = "Mossy Meadow",
		color = rgb(104, 194, 92),
		accent = rgb(84, 150, 255),
		rock = rgb(120, 100, 84),
		material = Enum.Material.Grass,
		cost = 0,
		hp = 14,
		coins = 6,
		egg = "Meadow Egg",
		eggCost = 60,
		blurb = "Where every collector begins.",
	},
	{
		name = "Coral Cove",
		color = rgb(244, 220, 160),
		accent = rgb(255, 128, 150),
		rock = rgb(190, 160, 120),
		material = Enum.Material.Sand,
		cost = 1_500,
		hp = 85,
		coins = 42,
		egg = "Coral Egg",
		eggCost = 650,
		blurb = "Warm sand and singing shells.",
	},
	{
		name = "Amber Dunes",
		color = rgb(232, 168, 88),
		accent = rgb(255, 190, 60),
		rock = rgb(170, 104, 60),
		material = Enum.Material.Sandstone,
		cost = 20_000,
		hp = 640,
		coins = 230,
		egg = "Amber Egg",
		eggCost = 6_000,
		blurb = "Something old sleeps in the amber.",
	},
	{
		name = "Frostpeak",
		color = rgb(226, 240, 252),
		accent = rgb(120, 210, 255),
		rock = rgb(120, 140, 170),
		material = Enum.Material.Snow,
		cost = 420_000,
		hp = 5_600,
		coins = 1_250,
		egg = "Frost Egg",
		eggCost = 55_000,
		blurb = "The aurora is brighter up here.",
	},
	{
		name = "Ember Caldera",
		color = rgb(74, 58, 62),
		accent = rgb(255, 106, 40),
		rock = rgb(50, 40, 46),
		material = Enum.Material.Basalt,
		cost = 9_000_000,
		hp = 52_000,
		coins = 7_000,
		egg = "Ember Egg",
		eggCost = 520_000,
		blurb = "Mind the lava.",
	},
	{
		name = "Glowcap Mire",
		color = rgb(72, 110, 104),
		accent = rgb(170, 255, 90),
		rock = rgb(56, 66, 70),
		material = Enum.Material.Mud,
		cost = 240_000_000,
		hp = 480_000,
		coins = 40_000,
		egg = "Glowcap Egg",
		eggCost = 5_000_000,
		blurb = "The mushrooms hum at night.",
	},
	{
		name = "Prism Hollow",
		color = rgb(168, 130, 226),
		accent = rgb(236, 130, 255),
		rock = rgb(92, 70, 140),
		material = Enum.Material.Glacier,
		cost = 4_500_000_000,
		hp = 3_900_000,
		coins = 245_000,
		egg = "Prism Egg",
		eggCost = 48_000_000,
		blurb = "Light bends strangely here.",
	},
	{
		name = "Celestial Reach",
		color = rgb(58, 60, 112),
		accent = rgb(255, 230, 130),
		rock = rgb(36, 36, 74),
		material = Enum.Material.Slate,
		cost = 85_000_000_000,
		hp = 32_000_000,
		coins = 1_500_000,
		egg = "Celestial Egg",
		eggCost = 460_000_000,
		blurb = "The edge of the sky.",
	},
} :: { Zone }

-- World layout shared by the map baker, server and client.
Config.HUB_RADIUS = 130
Config.ZONE_RADIUS = 90
Config.PLOT_RING = 205
Config.PLOT_SIZE = 56
Config.METEOR_POS = Vector3.new(0, 0, -62)
Config.SPAWN_POS = Vector3.new(0, 4, 40)
function Config.zoneCenter(index: number): Vector3
	return Vector3.new(0, 0, 290 + 240 * (index - 1))
end
function Config.eggPosition(index: number): Vector3
	return Config.zoneCenter(index) + Vector3.new(-46, 0, -52)
end
function Config.plotCFrame(index: number): CFrame
	local angle = math.rad(42.5 + (index - 1) * 25) -- leaves the +Z side free for the island chain
	local pos = Vector3.new(math.sin(angle) * Config.PLOT_RING, 0, math.cos(angle) * Config.PLOT_RING)
	return CFrame.lookAt(pos, Vector3.zero) -- plot front (-Z) faces the hub
end

Config.Crystals = {
	Shard = { weight = 62, hp = 1, coins = 1, gemChance = 0.03, gems = 1, potion = 0, scale = 1 },
	Cluster = { weight = 27, hp = 3.2, coins = 3.6, gemChance = 0.08, gems = 2, potion = 0, scale = 1.5 },
	Geode = { weight = 9, hp = 10, coins = 13, gemChance = 0.35, gems = 4, potion = 0.02, scale = 2.1 },
	Vault = { weight = 2, hp = 36, coins = 60, gemChance = 1, gems = 12, potion = 0.2, scale = 2.6 },
}
Config.Combat = {
	TICK = 0.25,
	BASE_POWER = 3,
	TRAVEL_TIME = 0.35,
	REACH = 85,
	MAX_TARGETS = 3,
	TAP_SHARE = 0.12,
	CRIT_MULT = 3,
	RESPAWN = 2.5,
	PER_ZONE = 20,
	PER_PLAYER = 6,
	ZONE_CAP = 48,
}

Config.Rarities = {
	Common = { order = 1, weight = 5400, power = 1, color = rgb(190, 200, 210) },
	Uncommon = { order = 2, weight = 2800, power = 1.7, color = rgb(110, 220, 120) },
	Rare = { order = 3, weight = 1300, power = 3, color = rgb(80, 160, 255) },
	Epic = { order = 4, weight = 420, power = 6, color = rgb(190, 100, 255) },
	Legendary = { order = 5, weight = 72, power = 15, color = rgb(255, 180, 50) },
	Mythic = { order = 6, weight = 8, power = 42, color = rgb(255, 80, 120) },
	Exclusive = { order = 7, weight = 0, power = 24, color = rgb(120, 240, 255) },
}
Config.PITY = 150 -- a hatch this long after the last Legendary+ is guaranteed Legendary+
Config.Variants = {
	Normal = { order = 0, power = 1, label = "" },
	Golden = { order = 1, power = 3, label = "Golden", chance = 0.01 },
	Rainbow = { order = 2, power = 9, label = "Rainbow", chance = 0.001 },
}
Config.FUSE_COUNT = 5
Config.Mutations = {
	Frozen = { power = 1.5, color = rgb(150, 225, 255), icon = "❄️" },
	Charged = { power = 2, color = rgb(255, 240, 90), icon = "⚡" },
	Celestial = { power = 4, color = rgb(210, 150, 255), icon = "🌟" },
}
Config.PET_ZONE_SCALE = 5 -- each island's pets are this many times stronger than the last
Config.PET_BASE = 4
Config.PET_MAX_LEVEL = 50
Config.PET_LEVEL_POWER = 0.04

Config.Weather = {
	{ id = "Golden Hour", icon = "🌅", text = "2x coins from crystals!", coins = 2 },
	{ id = "Blizzard", icon = "❄️", text = "Pets can become FROZEN (x1.5)!", mutation = "Frozen", hatchChance = 0.12, fieldChance = 0.012 },
	{ id = "Thunderstorm", icon = "⛈️", text = "Pets can become CHARGED (x2)!", mutation = "Charged", hatchChance = 0.08, fieldChance = 0.008 },
	{ id = "Aurora", icon = "🌌", text = "2x egg luck!", luck = 2 },
	{ id = "Starfall", icon = "🌠", text = "2x gems, and pets can turn CELESTIAL (x4)!", gems = 2, mutation = "Celestial", hatchChance = 0.03, fieldChance = 0.003 },
}
Config.WEATHER_CLEAR = 210
Config.WEATHER_LENGTH = 90
Config.METEOR_INTERVAL = 480
Config.METEOR_LENGTH = 150
Config.METEOR_PET_CHANCE = 0.12

Config.Upgrades = { -- bought with gems, kept forever
	{ id = "power", name = "Sharper Claws", icon = "⚔️", text = "+10% pet power", step = 0.10, max = 25, cost = 15, growth = 1.32 },
	{ id = "coins", name = "Coin Magnet", icon = "🪙", text = "+10% coins", step = 0.10, max = 25, cost = 15, growth = 1.32 },
	{ id = "luck", name = "Four-Leaf Charm", icon = "🍀", text = "+6% egg luck", step = 0.06, max = 20, cost = 25, growth = 1.36 },
	{ id = "crit", name = "Weak Points", icon = "💥", text = "+2% crit chance", step = 0.02, max = 15, cost = 20, growth = 1.4 },
	{ id = "tap", name = "Heavy Hands", icon = "👆", text = "+25% tap damage", step = 0.25, max = 20, cost = 10, growth = 1.3 },
	{ id = "speed", name = "Swift Boots", icon = "👟", text = "+1.5 walk speed", step = 1.5, max = 10, cost = 20, growth = 1.45 },
	{ id = "storage", name = "Bigger Backpack", icon = "🎒", text = "+25 pet storage", step = 25, max = 12, cost = 20, growth = 1.4 },
	{ id = "hatch", name = "Multi-Hatch", icon = "🥚", text = "Hatch 3, then 5, then 8 at once", step = 1, max = 3, cost = 60, growth = 6 },
	{ id = "slots", name = "Pet Handler", icon = "🐾", text = "+1 equipped pet", step = 1, max = 2, cost = 250, growth = 8 },
}
Config.HATCH_COUNTS = { 1, 3, 5, 8 }
Config.Talents = { -- bought with Star Tokens from rebirthing
	{ id = "tPower", name = "Starborn Might", icon = "🌟", text = "+25% pet power", step = 0.25, max = 20, cost = 1, growth = 1.25 },
	{ id = "tCoins", name = "Golden Touch", icon = "💰", text = "+25% coins", step = 0.25, max = 20, cost = 1, growth = 1.25 },
	{ id = "tLuck", name = "Fortune's Favour", icon = "🎲", text = "+10% egg luck", step = 0.10, max = 15, cost = 1, growth = 1.3 },
	{ id = "tGems", name = "Gem Whisperer", icon = "💎", text = "+20% gems", step = 0.20, max = 10, cost = 1, growth = 1.4 },
	{ id = "tFoundry", name = "Master Smith", icon = "🏭", text = "+50% foundry income", step = 0.5, max = 20, cost = 1, growth = 1.25 },
	{ id = "tOffline", name = "Night Shift", icon = "🌙", text = "+2h offline earnings", step = 2, max = 5, cost = 2, growth = 1.5 },
	{ id = "tSlots", name = "Pack Leader", icon = "🐺", text = "+1 equipped pet", step = 1, max = 3, cost = 5, growth = 2.5 },
	{ id = "tStart", name = "Head Start", icon = "🚀", text = "Keep 1 more island after rebirth", step = 1, max = 5, cost = 3, growth = 1.8 },
}
Config.BASE_SLOTS = 3
Config.BASE_STORAGE = 75
Config.BASE_SPEED = 22

Config.Rebirth = { cost = 5_000_000, growth = 5, bonus = 0.5, tokens = 3, gems = 100 }

Config.Machines = {
	{ name = "Pebble Press", cost = 150, income = 1.5, color = rgb(150, 160, 170) },
	{ name = "Copper Smelter", cost = 1_400, income = 9, color = rgb(214, 126, 70) },
	{ name = "Shell Grinder", cost = 11_000, income = 48, color = rgb(255, 150, 170) },
	{ name = "Amber Refinery", cost = 85_000, income = 260, color = rgb(255, 190, 60) },
	{ name = "Cryo Condenser", cost = 750_000, income = 1_600, color = rgb(120, 210, 255) },
	{ name = "Magma Engine", cost = 7_500_000, income = 10_500, color = rgb(255, 100, 40) },
	{ name = "Spore Reactor", cost = 80_000_000, income = 72_000, color = rgb(160, 255, 90) },
	{ name = "Prism Splitter", cost = 900_000_000, income = 500_000, color = rgb(230, 130, 255) },
	{ name = "Gravity Forge", cost = 11_000_000_000, income = 3_800_000, color = rgb(110, 120, 255) },
	{ name = "Star Harvester", cost = 140_000_000_000, income = 30_000_000, color = rgb(255, 230, 130) },
}
Config.Foundry = { LEVEL_COST = 0.55, LEVEL_GROWTH = 1.3, MILESTONE = 10, MAX_LEVEL = 60, OFFLINE_HOURS = 2, OFFLINE_RATE = 0.5 }

Config.Potions = {
	coins = { name = "Coin Potion", icon = "🟡", text = "2x coins", seconds = 600 },
	luck = { name = "Luck Potion", icon = "🟢", text = "2x egg luck", seconds = 600 },
	power = { name = "Power Potion", icon = "🔴", text = "2x pet power", seconds = 600 },
}

-- kind: which tracked action advances it. total=true compares against an all-time value.
Config.MainQuests = {
	{ text = "Break 10 crystals", kind = "break", goal = 10, gems = 10, hint = "Cross the bridge to Mossy Meadow. Your pet attacks by itself; tap crystals to help!" },
	{ text = "Hatch 2 eggs", kind = "hatch", goal = 2, gems = 15, hint = "Visit the glowing egg on the island." },
	{ text = "Equip 3 pets", kind = "equipped", goal = 3, total = true, gems = 15, hint = "Open Pets and press Equip Best." },
	{ text = "Build a Pebble Press", kind = "machines", goal = 1, total = true, gems = 15, hint = "Go to your Foundry from the menu. It earns coins while you're away!" },
	{ text = "Unlock Coral Cove", kind = "zone", goal = 2, total = true, gems = 25, hint = "Walk to the next gate or open Islands." },
	{ text = "Buy 2 gem upgrades", kind = "upgrade", goal = 2, gems = 20, potion = "coins" },
	{ text = "Hatch 15 eggs", kind = "hatch", goal = 15, gems = 30, potion = "luck" },
	{ text = "Fuse a Golden pet", kind = "fuse", goal = 1, gems = 40, hint = "5 identical pets make 1 Golden. Open Pets, then Fuse." },
	{ text = "Unlock Amber Dunes", kind = "zone", goal = 3, total = true, gems = 50, potion = "power" },
	{ text = "Break 250 crystals", kind = "break", goal = 250, gems = 50 },
	{ text = "Own 4 foundry machines", kind = "machines", goal = 4, total = true, gems = 60 },
	{ text = "Damage a Titan Meteor", kind = "meteor", goal = 1, gems = 75, hint = "It lands in the hub plaza every 8 minutes." },
	{ text = "Unlock Frostpeak", kind = "zone", goal = 4, total = true, gems = 80, potion = "luck" },
	{ text = "Discover 20 pets", kind = "index", goal = 20, total = true, gems = 100 },
	{ text = "Rebirth for the first time", kind = "rebirth", goal = 1, total = true, gems = 150, hint = "Rebirthing resets coins, islands and foundry, but multiplies everything." },
	{ text = "Learn 3 talents", kind = "talent", goal = 3, gems = 100 },
	{ text = "Unlock Ember Caldera", kind = "zone", goal = 5, total = true, gems = 150, potion = "power" },
	{ text = "Hatch 200 eggs", kind = "hatch", goal = 200, gems = 200 },
	{ text = "Rebirth 3 times", kind = "rebirth", goal = 3, total = true, gems = 300 },
	{ text = "Unlock Glowcap Mire", kind = "zone", goal = 6, total = true, gems = 300 },
	{ text = "Discover 35 pets", kind = "index", goal = 35, total = true, gems = 400 },
	{ text = "Unlock Prism Hollow", kind = "zone", goal = 7, total = true, gems = 500 },
	{ text = "Fuse 25 times", kind = "fuse", goal = 25, gems = 500 },
	{ text = "Unlock Celestial Reach", kind = "zone", goal = 8, total = true, gems = 1000 },
	{ text = "Rebirth 10 times", kind = "rebirth", goal = 10, total = true, gems = 2500 },
}
Config.DailyQuests = {
	{ text = "Break %d crystals", kind = "break", goal = 200, gems = 40 },
	{ text = "Hatch %d eggs", kind = "hatch", goal = 30, gems = 40 },
	{ text = "Damage %d Titan Meteors", kind = "meteor", goal = 2, gems = 60 },
	{ text = "Collect the foundry %d times", kind = "collect", goal = 5, gems = 30 },
	{ text = "Fuse %d pets", kind = "fuse", goal = 3, gems = 50 },
	{ text = "Upgrade machines %d times", kind = "machineLevel", goal = 15, gems = 40 },
	{ text = "Break %d Vaults", kind = "vault", goal = 3, gems = 50 },
}
Config.DailyRewards = {
	{ gems = 25 },
	{ gems = 35, potion = "coins" },
	{ gems = 50 },
	{ gems = 60, potion = "luck" },
	{ gems = 80 },
	{ gems = 100, potion = "power" },
	{ gems = 250, potion = "luck" },
}
Config.Gifts = { -- minutes played this session
	{ minutes = 5, gems = 15 },
	{ minutes = 12, gems = 20, potion = "coins" },
	{ minutes = 22, gems = 35 },
	{ minutes = 35, gems = 50, potion = "luck" },
	{ minutes = 50, gems = 75, potion = "power" },
	{ minutes = 75, gems = 150 },
}
Config.IndexMilestones = { 5, 10, 15, 20, 25, 30, 35, 40, 45, 50 } -- each: gems = 10 x milestone, +5% power forever
Config.Codes = {
	STARFALL = { gems = 100 },
	RELEASE = { gems = 50, potion = "luck" },
	METEOR = { gems = 50, potion = "power" },
}

-- Create these passes on the Creator Dashboard, then paste their ids. 0 = hidden from the store.
Config.Passes = {
	{ key = "vip", id = 0, name = "VIP", icon = "👑", text = "+50% coins and a VIP name tag" },
	{ key = "slots", id = 0, name = "+2 Pet Slots", icon = "🐾", text = "Equip two more pets" },
	{ key = "autohatch", id = 0, name = "Auto Hatch", icon = "🥚", text = "Keep hatching without pressing the button" },
}
Config.DEV_USER_IDS = {} :: { number } -- your UserId here enables the dev panel in live servers

return Config
