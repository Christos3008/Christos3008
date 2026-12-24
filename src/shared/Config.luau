--!strict
-- Every balance number in the game lives here. Tune freely, then run `lune run tools/simulate`.
local Config = {}

Config.VERSION = 5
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
	water: Color3?, -- colour of the waterfall, if it isn't plain water
	blurb: string,
}
local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

-- Each island of worlds 2 and 3 is this many times richer and tougher than the one before it.
Config.LATE = { hp = 5.4, coins = 5, egg = 5.6 }
local lateHp, lateCoins, lateEgg = 120e9, 2.15e9, 800e9
local function late(name: string, color: Color3, accent: Color3, rock: Color3, material: Enum.Material, egg: string, blurb: string, water: Color3?): Zone
	lateHp *= Config.LATE.hp
	lateCoins *= Config.LATE.coins
	lateEgg *= Config.LATE.egg
	return { name = name, color = color, accent = accent, rock = rock, material = material, cost = 0, hp = lateHp, coins = lateCoins, egg = egg, eggCost = lateEgg, blurb = blurb, water = water }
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
		hp = 18,
		coins = 6,
		egg = "Meadow Egg",
		eggCost = 75,
		blurb = "Where every collector begins.",
	},
	{
		name = "Coral Cove",
		color = rgb(244, 220, 160),
		accent = rgb(255, 128, 150),
		rock = rgb(190, 160, 120),
		material = Enum.Material.Sand,
		cost = 4_000,
		hp = 110,
		coins = 42,
		egg = "Coral Egg",
		eggCost = 900,
		blurb = "Warm sand and singing shells.",
	},
	{
		name = "Amber Dunes",
		color = rgb(232, 168, 88),
		accent = rgb(255, 190, 60),
		rock = rgb(170, 104, 60),
		material = Enum.Material.Sandstone,
		cost = 70_000,
		hp = 760,
		coins = 230,
		egg = "Amber Egg",
		eggCost = 8_000,
		blurb = "Something old sleeps in the amber.",
	},
	{
		name = "Frostpeak",
		color = rgb(226, 240, 252),
		accent = rgb(120, 210, 255),
		rock = rgb(120, 140, 170),
		material = Enum.Material.Snow,
		cost = 1_400_000,
		hp = 5_600,
		coins = 1_250,
		egg = "Frost Egg",
		eggCost = 65_000,
		blurb = "The aurora is brighter up here.",
	},
	{
		name = "Ember Caldera",
		color = rgb(74, 58, 62),
		accent = rgb(255, 106, 40),
		rock = rgb(50, 40, 46),
		water = rgb(255, 112, 30),
		material = Enum.Material.Basalt,
		cost = 36_000_000,
		hp = 46_000,
		coins = 7_000,
		egg = "Ember Egg",
		eggCost = 500_000,
		blurb = "Mind the lava.",
	},
	{
		name = "Glowcap Mire",
		color = rgb(72, 110, 104),
		accent = rgb(170, 255, 90),
		rock = rgb(56, 66, 70),
		material = Enum.Material.Mud,
		cost = 1_600_000_000,
		hp = 390_000,
		coins = 40_000,
		egg = "Glowcap Egg",
		eggCost = 4_000_000,
		blurb = "The mushrooms hum at night.",
	},
	{
		name = "Prism Hollow",
		color = rgb(168, 130, 226),
		accent = rgb(236, 130, 255),
		rock = rgb(92, 70, 140),
		material = Enum.Material.Glacier,
		cost = 60_000_000_000,
		hp = 3_200_000,
		coins = 245_000,
		egg = "Prism Egg",
		eggCost = 32_000_000,
		blurb = "Light bends strangely here.",
	},
	{
		name = "Sugar Summit",
		color = rgb(255, 190, 220),
		accent = rgb(255, 104, 168),
		rock = rgb(196, 130, 100),
		material = Enum.Material.Pavement,
		cost = 1_900_000_000_000,
		hp = 26_000_000,
		coins = 1_500_000,
		egg = "Candy Egg",
		eggCost = 250_000_000,
		water = rgb(255, 170, 214),
		blurb = "Please don't lick the scenery.",
	},
	{
		name = "Storm Spire",
		color = rgb(128, 150, 186),
		accent = rgb(255, 226, 80),
		rock = rgb(78, 92, 128),
		material = Enum.Material.Concrete,
		cost = 48_000_000_000_000,
		hp = 215_000_000,
		coins = 9_300_000,
		egg = "Storm Egg",
		eggCost = 1_900_000_000,
		blurb = "Hold on to your hat.",
	},
	{
		name = "Haunted Hollow",
		color = rgb(96, 84, 122),
		accent = rgb(255, 138, 44),
		rock = rgb(58, 48, 78),
		material = Enum.Material.Cobblestone,
		cost = 900_000_000_000_000,
		hp = 1_750_000_000,
		coins = 57_000_000,
		egg = "Haunted Egg",
		eggCost = 14_000_000_000,
		water = rgb(140, 255, 150),
		blurb = "Nobody has lived here for years. Probably.",
	},
	{
		name = "Neon City",
		color = rgb(56, 54, 84),
		accent = rgb(0, 236, 255),
		rock = rgb(40, 38, 62),
		material = Enum.Material.Asphalt,
		cost = 15_000_000_000_000_000,
		hp = 14_500_000_000,
		coins = 350_000_000,
		egg = "Neon Egg",
		eggCost = 105_000_000_000,
		water = rgb(0, 226, 255),
		blurb = "The lights never go out.",
	},
	{
		name = "Celestial Reach",
		color = rgb(58, 60, 112),
		accent = rgb(255, 230, 130),
		rock = rgb(36, 36, 74),
		material = Enum.Material.Slate,
		cost = 115_000_000_000_000_000,
		hp = 120_000_000_000,
		coins = 2_150_000_000,
		egg = "Celestial Egg",
		eggCost = 800_000_000_000,
		blurb = "The edge of the sky.",
	},
	-- Worlds 2 and 3. Their hp, coins and egg prices grow by the numbers in Config.LATE; `cost` comes from `lune run tools/tune`.
	late("Blossom Court", rgb(255, 196, 216), rgb(255, 111, 159), rgb(140, 90, 94), Enum.Material.Grass, "Blossom Egg", "Petals fall here all year round.", nil),
	late("Primal Jungle", rgb(95, 158, 74), rgb(255, 176, 46), rgb(107, 90, 68), Enum.Material.LeafyGrass, "Fossil Egg", "Mind the footprints. They are fresh.", nil),
	late("Plunder Bay", rgb(232, 210, 154), rgb(255, 77, 77), rgb(122, 92, 72), Enum.Material.Sand, "Pirate Egg", "X marks several spots.", rgb(47, 168, 184)),
	late("Toybox Town", rgb(111, 195, 255), rgb(255, 210, 63), rgb(224, 87, 79), Enum.Material.SmoothPlastic, "Toy Egg", "Wind it up and stand back.", rgb(255, 154, 208)),
	late("Clockwork Keep", rgb(166, 124, 82), rgb(255, 179, 71), rgb(90, 70, 54), Enum.Material.Metal, "Brass Egg", "Every hour, on the hour.", rgb(255, 217, 160)),
	late("Harvest Hills", rgb(217, 184, 74), rgb(232, 85, 47), rgb(138, 101, 64), Enum.Material.Ground, "Barnyard Egg", "Fresh air and very large vegetables.", nil),
	late("Midnight Carnival", rgb(74, 47, 110), rgb(255, 79, 139), rgb(51, 33, 77), Enum.Material.Pavement, "Carnival Egg", "The show never closes.", rgb(255, 211, 92)),
	late("Jade Temple", rgb(79, 163, 122), rgb(255, 210, 74), rgb(74, 94, 88), Enum.Material.Cobblestone, "Jade Egg", "The idols moved. You are sure of it.", rgb(111, 255, 196)),
	late("Olympus Heights", rgb(238, 240, 246), rgb(111, 183, 255), rgb(185, 178, 160), Enum.Material.Marble, "Marble Egg", "Please wipe your sandals.", nil),
	late("Storybook Wood", rgb(123, 191, 106), rgb(176, 107, 255), rgb(110, 79, 58), Enum.Material.LeafyGrass, "Storybook Egg", "Once upon a time, you arrived.", rgb(90, 74, 140)),
	late("Toxic Works", rgb(92, 102, 80), rgb(180, 255, 46), rgb(60, 66, 56), Enum.Material.Concrete, "Toxic Egg", "The glowing puddles are not a drink.", rgb(157, 255, 58)),
	late("Dragonkeep", rgb(109, 116, 136), rgb(255, 90, 60), rgb(72, 76, 92), Enum.Material.Cobblestone, "Royal Egg", "Long live whoever is in charge.", nil),
	late("Lunar Base", rgb(201, 204, 216), rgb(127, 216, 255), rgb(139, 143, 158), Enum.Material.Concrete, "Lunar Egg", "One small step for your pets.", rgb(184, 228, 255)),
	late("Rust Planet", rgb(194, 96, 58), rgb(125, 255, 176), rgb(125, 61, 40), Enum.Material.Sandstone, "Martian Egg", "The locals come in peace. Mostly.", rgb(125, 255, 176)),
	late("Melody Meadows", rgb(143, 214, 192), rgb(255, 95, 168), rgb(90, 74, 134), Enum.Material.Grass, "Melody Egg", "Everything here is in tune.", rgb(255, 159, 208)),
	late("Origami Vale", rgb(246, 239, 226), rgb(255, 107, 94), rgb(200, 183, 156), Enum.Material.Limestone, "Paper Egg", "Fold along the dotted line.", rgb(159, 216, 255)),
	late("Feast Street", rgb(255, 179, 92), rgb(255, 77, 61), rgb(140, 82, 54), Enum.Material.Brick, "Bento Egg", "Come hungry.", rgb(255, 207, 106)),
	late("Viking Fjord", rgb(159, 184, 200), rgb(255, 184, 74), rgb(94, 110, 124), Enum.Material.Snow, "Rune Egg", "Sing loudly. The mountains like it.", rgb(168, 220, 255)),
	late("Golden Savanna", rgb(224, 184, 88), rgb(255, 138, 60), rgb(147, 112, 63), Enum.Material.Grass, "Savanna Egg", "Best seen at sunrise.", nil),
	late("Void Abyss", rgb(44, 33, 68), rgb(180, 92, 255), rgb(26, 18, 48), Enum.Material.Basalt, "Void Egg", "It looks back.", rgb(154, 77, 255)),
	late("Chrono Ruins", rgb(184, 168, 120), rgb(92, 224, 216), rgb(110, 100, 80), Enum.Material.Sandstone, "Hourglass Egg", "You were here tomorrow.", rgb(143, 244, 236)),
	late("Heavenly Gates", rgb(255, 244, 216), rgb(255, 212, 92), rgb(216, 200, 160), Enum.Material.Marble, "Halo Egg", "Speak softly, sing sweetly.", rgb(255, 242, 176)),
	late("Glitch Zone", rgb(42, 42, 60), rgb(0, 255, 156), rgb(28, 28, 42), Enum.Material.Neon, "G1itch Egg", "H?ve a n1ce d@y.", rgb(255, 46, 230)),
	late("Genesis Core", rgb(253, 246, 255), rgb(255, 159, 74), rgb(91, 74, 138), Enum.Material.Glacier, "Genesis Egg", "Where everything started.", rgb(255, 233, 160)),
} :: { Zone }

-- World layout shared by the map baker, server and client.
Config.HUB_RADIUS = 130
Config.ZONE_RADIUS = 90
Config.PLOT_RING = 205
Config.PLOT_SIZE = 56
Config.METEOR_POS = Vector3.new(0, 0, -62)
Config.SPAWN_POS = Vector3.new(0, 4, 40)
-- Three worlds of twelve islands. Each world is its own chain, far from the others.
Config.PER_WORLD = 12
Config.WORLD_GAP = 4000
Config.Worlds = {
	{ name = "Starfall Isles", color = rgb(255, 224, 110), blurb = "Meadows, volcanoes and the edge of the sky" },
	{ name = "Dreamtide", color = rgb(255, 130, 190), blurb = "Pirates, dinosaurs, toys and old legends" },
	{ name = "The Beyond", color = rgb(150, 120, 255), blurb = "Past the moon, where nothing is ordinary" },
}
Config.ARRIVAL_RADIUS = 56
function Config.worldOf(zone: number): number
	return math.max(0, zone - 1) // Config.PER_WORLD + 1
end
function Config.zoneCenter(index: number): Vector3
	return Vector3.new((Config.worldOf(index) - 1) * Config.WORLD_GAP, 0, 290 + 240 * ((index - 1) % Config.PER_WORLD))
end
-- Where a portal drops you in worlds 2 and 3.
function Config.arrivalCenter(world: number): Vector3
	return Vector3.new((world - 1) * Config.WORLD_GAP, 0, 120)
end
-- Portals stand on the hub, either side of the path to the islands.
function Config.portalCFrame(world: number): CFrame
	local position = Vector3.new(if world == 2 then -40 else 40, 0, 82)
	return CFrame.lookAt(position, Vector3.new(0, 0, 40))
end
-- The world a point is in, and the island there (0 between islands and on the hub).
function Config.locate(position: Vector3): (number, number)
	local world = math.clamp(math.floor(position.X / Config.WORLD_GAP + 0.5) + 1, 1, #Config.Worlds)
	local row = math.floor((position.Z - 170) / 240) + 1
	local inside = row >= 1 and row <= Config.PER_WORLD and math.abs(position.X - (world - 1) * Config.WORLD_GAP) < 150
	return world, if inside then (world - 1) * Config.PER_WORLD + row else 0
end
-- One big egg per island: egg n stands on island n.
function Config.eggPosition(egg: number): Vector3
	return Config.zoneCenter(egg) + Vector3.new(-46, 0, -42)
end
-- A pond on every island, with a river running to a waterfall at the edge.
Config.POND_RADIUS = 15
function Config.pondPosition(zone: number): Vector3
	return Config.zoneCenter(zone) + Vector3.new(50, 0, 34)
end
-- Every island hides one chest somewhere on its hills.
function Config.chestPosition(zone: number): Vector3
	local angle = math.rad(({ 70, 250, 110, 290, 215, 330 })[zone % 6 + 1] + (zone * 37) % 19)
	return Config.zoneCenter(zone) + Vector3.new(math.sin(angle), 0, math.cos(angle)) * (Config.ZONE_RADIUS - 9)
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

-- weight: how often an egg gives that tier before luck, out of a million (keep the total at 1,000,000 so the shown percentages stay round). Everything above Epic is meant to be a real event.
Config.Rarities = {
	Common = { order = 1, weight = 599_994.6, power = 1, color = rgb(190, 200, 210) },
	Uncommon = { order = 2, weight = 280_000, power = 2, color = rgb(110, 220, 120) },
	Rare = { order = 3, weight = 100_000, power = 4, color = rgb(80, 160, 255) },
	Epic = { order = 4, weight = 18_000, power = 9, color = rgb(190, 100, 255) },
	Legendary = { order = 5, weight = 1_900, power = 25, color = rgb(255, 180, 50) },
	Mythic = { order = 6, weight = 100, power = 90, color = rgb(255, 80, 120) },
	Secret = { order = 7, weight = 5, power = 400, color = rgb(120, 255, 220) },
	Divine = { order = 8, weight = 0.4, power = 2000, color = rgb(255, 240, 170) },
	Exclusive = { order = 9, weight = 0, power = 45, color = rgb(120, 240, 255) },
}
Config.PITY = 400 -- a hatch this long after the last Legendary or better is guaranteed to be Legendary
Config.Variants = {
	Normal = { order = 0, power = 1, label = "" },
	Golden = { order = 1, power = 3, label = "Golden", chance = 0.01 },
	Rainbow = { order = 2, power = 9, label = "Rainbow", chance = 0.001 },
}
Config.FUSE_COUNT = 6
Config.Mutations = {
	Frozen = { power = 1.5, color = rgb(150, 225, 255), icon = "❄️" },
	Charged = { power = 2, color = rgb(255, 240, 90), icon = "⚡" },
	Celestial = { power = 4, color = rgb(210, 150, 255), icon = "🌟" },
}
Config.PET_ZONE_SCALE = 5 -- each island's pets are this many times stronger than the last
Config.PET_BASE = 4
Config.EXCLUSIVE_ZONE = 4 -- pets from no egg are at least as strong as this island's; they also keep up with their owner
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
Config.METEOR_PET_CHANCE = 0.12 -- also written on "Call a Meteor" in Catalog
Config.FRIEND_COINS = 0.1 -- extra coins for each friend in the server
Config.FRIEND_MAX = 3
Config.FREE_GIFT = { gems = 25 } -- once a day in the store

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
Config.BASE_SLOTS = 3
Config.BASE_STORAGE = 100
Config.BASE_SPEED = 22

Config.Rebirth = { cost = 5_000_000, growth = 5, bonus = 0.5, tokens = 5, gems = 100 }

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

-- since: the Config.VERSION that added a quest, so older saves keep their place in the list.
-- kind: which tracked action advances it. total=true compares against an all-time value.
Config.MainQuests = {
	{ text = "Break 10 crystals", kind = "break", goal = 10, gems = 10, hint = "Cross the bridge to Mossy Meadow. Your pet attacks by itself; tap crystals to help!" },
	{ text = "Hatch 2 eggs", kind = "hatch", goal = 2, gems = 15, hint = "Visit the glowing egg on the island." },
	{ text = "Equip 3 pets", kind = "equipped", goal = 3, total = true, gems = 15, hint = "Open Pets and press Equip Best." },
	{ text = "Build a Pebble Press", kind = "machines", goal = 1, total = true, gems = 15, hint = "Go to your Foundry from the menu. It earns coins while you're away!" },
	{ text = "Unlock Coral Cove", kind = "zone", goal = 2, total = true, gems = 25, hint = "Walk to the next gate or open Islands." },
	{ text = "Buy 2 gem upgrades", kind = "upgrade", goal = 2, gems = 20, potion = "coins" },
	{ text = "Hatch 15 eggs", kind = "hatch", goal = 15, gems = 30, potion = "luck" },
	{ text = "Fuse a Golden pet", kind = "fuse", goal = 1, gems = 40, hint = "6 identical pets make 1 Golden. Open Pets, then Fuse." },
	{ text = "Unlock Amber Dunes", kind = "zone", goal = 3, total = true, gems = 50, potion = "power" },
	{ text = "Break 250 crystals", kind = "break", goal = 250, gems = 50 },
	{ text = "Own 4 foundry machines", kind = "machines", goal = 4, total = true, gems = 60 },
	{ text = "Damage a Titan Meteor", kind = "meteor", goal = 1, gems = 75, hint = "It lands in the hub plaza every 8 minutes." },
	{ text = "Unlock Frostpeak", kind = "zone", goal = 4, total = true, gems = 80, potion = "luck" },
	{ text = "Discover 15 pets", kind = "index", goal = 15, total = true, gems = 100 },
	{ text = "Rebirth for the first time", kind = "rebirth", goal = 1, total = true, gems = 150, hint = "Rebirthing resets coins, islands and foundry, but multiplies everything." },
	{ text = "Learn 3 skills", kind = "talent", goal = 3, gems = 100 },
	{ text = "Unlock Ember Caldera", kind = "zone", goal = 5, total = true, gems = 150, potion = "power" },
	{ text = "Upgrade machines 60 times", kind = "machineLevel", goal = 60, gems = 150, since = 4 },
	{ text = "Hatch 200 eggs", kind = "hatch", goal = 200, gems = 200 },
	{ text = "Rebirth 3 times", kind = "rebirth", goal = 3, total = true, gems = 300 },
	{ text = "Break 25 Vaults", kind = "vault", goal = 25, gems = 200, hint = "Vaults are the biggest crystals. They drop the most gems.", since = 4 },
	{ text = "Unlock Glowcap Mire", kind = "zone", goal = 6, total = true, gems = 300 },
	{ text = "Damage 5 Titan Meteors", kind = "meteor", goal = 5, gems = 300, since = 4 },
	{ text = "Learn 12 skills", kind = "talent", goal = 12, gems = 300, since = 4 },
	{ text = "Discover 30 pets", kind = "index", goal = 30, total = true, gems = 400 },
	{ text = "Unlock Prism Hollow", kind = "zone", goal = 7, total = true, gems = 500 },
	{ text = "Rebirth 6 times", kind = "rebirth", goal = 6, total = true, gems = 600, since = 4 },
	{ text = "Break 5,000 crystals", kind = "break", goal = 5000, gems = 600, since = 4 },
	{ text = "Fuse 25 times", kind = "fuse", goal = 25, gems = 500 },
	{ text = "Unlock Sugar Summit", kind = "zone", goal = 8, total = true, gems = 1000 },
	{ text = "Upgrade machines 250 times", kind = "machineLevel", goal = 250, gems = 800, since = 4 },
	{ text = "Break 150 Vaults", kind = "vault", goal = 150, gems = 900, since = 4 },
	{ text = "Rebirth 10 times", kind = "rebirth", goal = 10, total = true, gems = 2500 },
	{ text = "Unlock Storm Spire", kind = "zone", goal = 9, total = true, gems = 1500 },
	{ text = "Damage 20 Titan Meteors", kind = "meteor", goal = 20, gems = 1200, since = 4 },
	{ text = "Hatch 500 eggs", kind = "hatch", goal = 500, gems = 1500, since = 4 },
	{ text = "Unlock Haunted Hollow", kind = "zone", goal = 10, total = true, gems = 2000 },
	{ text = "Rebirth 13 times", kind = "rebirth", goal = 13, total = true, gems = 2500, since = 4 },
	{ text = "Break 30,000 crystals", kind = "break", goal = 30000, gems = 2500, since = 4 },
	{ text = "Discover 45 pets", kind = "index", goal = 45, total = true, gems = 2500 },
	{ text = "Unlock Neon City", kind = "zone", goal = 11, total = true, gems = 3000 },
	{ text = "Damage 40 Titan Meteors", kind = "meteor", goal = 40, gems = 3000, since = 4 },
	{ text = "Break 600 Vaults", kind = "vault", goal = 600, gems = 3000, since = 4 },
	{ text = "Rebirth 16 times", kind = "rebirth", goal = 16, total = true, gems = 3500, since = 4 },
	{ text = "Unlock Celestial Reach", kind = "zone", goal = 12, total = true, gems = 5000 },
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
Config.INDEX_GEMS = 25 -- per pet of the milestone, plus 2 Star Tokens and +5% power forever
Config.IndexMilestones = {} :: { number }
for milestone = 4, 80, 4 do
	table.insert(Config.IndexMilestones, milestone)
end
Config.Codes = {
	STARFALL = { gems = 100 },
	RELEASE = { gems = 50, potion = "luck" },
	METEOR = { gems = 50, potion = "power" },
}

Config.DEV_USER_IDS = {} :: { number } -- your UserId here enables the dev panel in live servers

return Config
