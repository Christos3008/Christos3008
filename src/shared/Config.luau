--!strict
-- Every balance number in the game lives here. Tune freely, then run `lune run tools/simulate`.
local Config = {}

Config.VERSION = 7
Config.MAX_PLAYERS = 12

export type Zone = {
	name: string,
	color: Color3,
	accent: Color3,
	rock: Color3,
	material: Enum.Material,
	cost: number, -- filled in from ZoneCosts
	hp: number, -- filled in from ZoneHp
	coins: number,
	water: Color3?, -- colour of the waterfall, if it isn't plain water
	blurb: string,
}
local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

-- Each island of worlds 2 and 3 is this many times richer than the one before it.
Config.LATE_COINS = 5
local lateCoins = 2.15e9
local function late(name: string, color: Color3, accent: Color3, rock: Color3, material: Enum.Material, blurb: string, water: Color3?): Zone
	lateCoins *= Config.LATE_COINS
	return { name = name, color = color, accent = accent, rock = rock, material = material, cost = 0, hp = 0, coins = lateCoins, blurb = blurb, water = water }
end

-- coins are for a SMALL monster; the other kinds multiply them. Prices and monster health are in ZoneCosts and ZoneHp below.
Config.Zones = {
	{
		name = "Mossy Meadow",
		color = rgb(104, 194, 92),
		accent = rgb(84, 150, 255),
		rock = rgb(120, 100, 84),
		material = Enum.Material.Grass,
		cost = 0,
		hp = 0,
		coins = 6,
		blurb = "Where every collector begins.",
	},
	{
		name = "Coral Cove",
		color = rgb(244, 220, 160),
		accent = rgb(255, 128, 150),
		rock = rgb(190, 160, 120),
		material = Enum.Material.Sand,
		cost = 0,
		hp = 0,
		coins = 42,
		blurb = "Warm sand and singing shells.",
	},
	{
		name = "Amber Dunes",
		color = rgb(232, 168, 88),
		accent = rgb(255, 190, 60),
		rock = rgb(170, 104, 60),
		material = Enum.Material.Sandstone,
		cost = 0,
		hp = 0,
		coins = 230,
		blurb = "Something old sleeps in the amber.",
	},
	{
		name = "Frostpeak",
		color = rgb(226, 240, 252),
		accent = rgb(120, 210, 255),
		rock = rgb(120, 140, 170),
		material = Enum.Material.Snow,
		cost = 0,
		hp = 0,
		coins = 1_250,
		blurb = "The aurora is brighter up here.",
	},
	{
		name = "Ember Caldera",
		color = rgb(74, 58, 62),
		accent = rgb(255, 106, 40),
		rock = rgb(50, 40, 46),
		water = rgb(255, 112, 30),
		material = Enum.Material.Basalt,
		cost = 0,
		hp = 0,
		coins = 7_000,
		blurb = "Mind the lava.",
	},
	{
		name = "Glowcap Mire",
		color = rgb(72, 110, 104),
		accent = rgb(170, 255, 90),
		rock = rgb(56, 66, 70),
		material = Enum.Material.Mud,
		cost = 0,
		hp = 0,
		coins = 40_000,
		blurb = "The mushrooms hum at night.",
	},
	{
		name = "Prism Hollow",
		color = rgb(168, 130, 226),
		accent = rgb(236, 130, 255),
		rock = rgb(92, 70, 140),
		material = Enum.Material.Glacier,
		cost = 0,
		hp = 0,
		coins = 245_000,
		blurb = "Light bends strangely here.",
	},
	{
		name = "Sugar Summit",
		color = rgb(255, 190, 220),
		accent = rgb(255, 104, 168),
		rock = rgb(196, 130, 100),
		material = Enum.Material.Pavement,
		cost = 0,
		hp = 0,
		coins = 1_500_000,
		water = rgb(255, 170, 214),
		blurb = "Please don't lick the scenery.",
	},
	{
		name = "Storm Spire",
		color = rgb(128, 150, 186),
		accent = rgb(255, 226, 80),
		rock = rgb(78, 92, 128),
		material = Enum.Material.Concrete,
		cost = 0,
		hp = 0,
		coins = 9_300_000,
		blurb = "Hold on to your hat.",
	},
	{
		name = "Haunted Hollow",
		color = rgb(96, 84, 122),
		accent = rgb(255, 138, 44),
		rock = rgb(58, 48, 78),
		material = Enum.Material.Cobblestone,
		cost = 0,
		hp = 0,
		coins = 57_000_000,
		water = rgb(140, 255, 150),
		blurb = "Nobody has lived here for years. Probably.",
	},
	{
		name = "Neon City",
		color = rgb(56, 54, 84),
		accent = rgb(0, 236, 255),
		rock = rgb(40, 38, 62),
		material = Enum.Material.Asphalt,
		cost = 0,
		hp = 0,
		coins = 350_000_000,
		water = rgb(0, 226, 255),
		blurb = "The lights never go out.",
	},
	{
		name = "Celestial Reach",
		color = rgb(58, 60, 112),
		accent = rgb(255, 230, 130),
		rock = rgb(36, 36, 74),
		material = Enum.Material.Slate,
		cost = 0,
		hp = 0,
		coins = 2_150_000_000,
		blurb = "The edge of the sky.",
	},
	-- Worlds 2 and 3. Their coins grow by Config.LATE_COINS.
	late("Blossom Court", rgb(255, 196, 216), rgb(255, 111, 159), rgb(140, 90, 94), Enum.Material.Grass, "Petals fall here all year round.", nil),
	late("Primal Jungle", rgb(95, 158, 74), rgb(255, 176, 46), rgb(107, 90, 68), Enum.Material.LeafyGrass, "Mind the footprints. They are fresh.", nil),
	late("Plunder Bay", rgb(232, 210, 154), rgb(255, 77, 77), rgb(122, 92, 72), Enum.Material.Sand, "X marks several spots.", rgb(47, 168, 184)),
	late("Toybox Town", rgb(111, 195, 255), rgb(255, 210, 63), rgb(224, 87, 79), Enum.Material.SmoothPlastic, "Wind it up and stand back.", rgb(255, 154, 208)),
	late("Clockwork Keep", rgb(166, 124, 82), rgb(255, 179, 71), rgb(90, 70, 54), Enum.Material.Metal, "Every hour, on the hour.", rgb(255, 217, 160)),
	late("Harvest Hills", rgb(217, 184, 74), rgb(232, 85, 47), rgb(138, 101, 64), Enum.Material.Ground, "Fresh air and very large vegetables.", nil),
	late("Midnight Carnival", rgb(74, 47, 110), rgb(255, 79, 139), rgb(51, 33, 77), Enum.Material.Pavement, "The show never closes.", rgb(255, 211, 92)),
	late("Jade Temple", rgb(79, 163, 122), rgb(255, 210, 74), rgb(74, 94, 88), Enum.Material.Cobblestone, "The idols moved. You are sure of it.", rgb(111, 255, 196)),
	late("Olympus Heights", rgb(238, 240, 246), rgb(111, 183, 255), rgb(185, 178, 160), Enum.Material.Marble, "Please wipe your sandals.", nil),
	late("Storybook Wood", rgb(123, 191, 106), rgb(176, 107, 255), rgb(110, 79, 58), Enum.Material.LeafyGrass, "Once upon a time, you arrived.", rgb(90, 74, 140)),
	late("Toxic Works", rgb(92, 102, 80), rgb(180, 255, 46), rgb(60, 66, 56), Enum.Material.Concrete, "The glowing puddles are not a drink.", rgb(157, 255, 58)),
	late("Dragonkeep", rgb(109, 116, 136), rgb(255, 90, 60), rgb(72, 76, 92), Enum.Material.Cobblestone, "Long live whoever is in charge.", nil),
	late("Lunar Base", rgb(201, 204, 216), rgb(127, 216, 255), rgb(139, 143, 158), Enum.Material.Concrete, "One small step for your pets.", rgb(184, 228, 255)),
	late("Rust Planet", rgb(194, 96, 58), rgb(125, 255, 176), rgb(125, 61, 40), Enum.Material.Sandstone, "The locals come in peace. Mostly.", rgb(125, 255, 176)),
	late("Melody Meadows", rgb(143, 214, 192), rgb(255, 95, 168), rgb(90, 74, 134), Enum.Material.Grass, "Everything here is in tune.", rgb(255, 159, 208)),
	late("Origami Vale", rgb(246, 239, 226), rgb(255, 107, 94), rgb(200, 183, 156), Enum.Material.Limestone, "Fold along the dotted line.", rgb(159, 216, 255)),
	late("Feast Street", rgb(255, 179, 92), rgb(255, 77, 61), rgb(140, 82, 54), Enum.Material.Brick, "Come hungry.", rgb(255, 207, 106)),
	late("Viking Fjord", rgb(159, 184, 200), rgb(255, 184, 74), rgb(94, 110, 124), Enum.Material.Snow, "Sing loudly. The mountains like it.", rgb(168, 220, 255)),
	late("Golden Savanna", rgb(224, 184, 88), rgb(255, 138, 60), rgb(147, 112, 63), Enum.Material.Grass, "Best seen at sunrise.", nil),
	late("Void Abyss", rgb(44, 33, 68), rgb(180, 92, 255), rgb(26, 18, 48), Enum.Material.Basalt, "It looks back.", rgb(154, 77, 255)),
	late("Chrono Ruins", rgb(184, 168, 120), rgb(92, 224, 216), rgb(110, 100, 80), Enum.Material.Sandstone, "You were here tomorrow.", rgb(143, 244, 236)),
	late("Heavenly Gates", rgb(255, 244, 216), rgb(255, 212, 92), rgb(216, 200, 160), Enum.Material.Marble, "Speak softly, sing sweetly.", rgb(255, 242, 176)),
	late("Glitch Zone", rgb(42, 42, 60), rgb(0, 255, 156), rgb(28, 28, 42), Enum.Material.Neon, "H?ve a n1ce d@y.", rgb(255, 46, 230)),
	late("Genesis Core", rgb(253, 246, 255), rgb(255, 159, 74), rgb(91, 74, 138), Enum.Material.Glacier, "Where everything started.", rgb(255, 233, 160)),
} :: { Zone }

-- World layout shared by the map baker, server and client.
-- What each island costs, and the health of a Small monster there. `lune run tools/tune 120` works both out again for the
-- play time (in hours) you want.
Config.ZoneCosts = {
	0,
	27000,
	1e6,
	1.4e7,
	1.2e8,
	1.8e9,
	3.5e10,
	6e11,
	4.8e12,
	2.6e13,
	2.9e14,
	3.8e15,
	3.8e16,
	3.9e17,
	3.8e18,
	2.2e19,
	7.2e19,
	4.3e20,
	7.3e21,
	1.3e23,
	1.3e24,
	8.8e24,
	3.8e25,
	1.5e26,
	8.8e26,
	1.1e28,
	9.6e28,
	3.6e29,
	9.5e29,
	3e30,
	1.4e31,
	7.1e31,
	2.8e32,
	1e33,
	4.2e33,
	1.8e34,
}
Config.ZoneHp = {
	18,
	230,
	2900,
	37000,
	490000,
	6.8e6,
	9.2e7,
	1e9,
	9e9,
	8e10,
	7.3e11,
	7.3e12,
	9.1e13,
	1.1e15,
	1e16,
	7.6e16,
	5.4e17,
	3.8e18,
	2.3e19,
	1.3e20,
	8.4e20,
	5.4e21,
	3.1e22,
	1.7e23,
	1.2e24,
	8.6e24,
	5.7e25,
	3.9e26,
	2.8e27,
	1.9e28,
	1.2e29,
	7.1e29,
	3.6e30,
	1.8e31,
	1e32,
	5.8e32,
}
for index, cost in Config.ZoneCosts do
	Config.Zones[index].cost = cost
	Config.Zones[index].hp = Config.ZoneHp[index]
end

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
-- The way back, behind where you land.
function Config.returnPortal(world: number): CFrame
	local position = Config.arrivalCenter(world) + Vector3.new(0, 0, -40)
	return CFrame.lookAt(position, position + Vector3.zAxis)
end
Config.PORTAL_REACH = 7
-- The arena of the Rift Raids floats on its own, far from every world.
Config.RAID_POS = Vector3.new(-4000, 0, 0)
Config.RIFT_POS = Vector3.new(61, 0, 57) -- the way in, in the hub
Config.FORGE_POS = Vector3.new(-58, 0, 60) -- where charms are made
Config.RACE_POS = Vector3.new(-96, 0, 103) -- the race club
Config.TRIP_POS = Vector3.new(-60, 0, 114) -- where expeditions are planned
Config.PIER_LENGTH = 44
-- The two piers of the hub's bay; side is -1 (expeditions) or 1 (fishing). Looks out over the water.
function Config.pierCFrame(side: number): CFrame
	local from = Vector3.new(side * 38, 0, 126)
	return CFrame.lookAt(from, from + Vector3.new(side * 0.07, 0, 1))
end
-- Where the boat of each expedition lies, along the western pier.
function Config.dockCFrame(dock: number): CFrame
	local side = if dock % 2 == 1 then -1 else 1
	local far = dock > 2
	return Config.pierCFrame(-1) * CFrame.new(side * (if far then 17.5 else 11), 0, if far then -46 else -24)
end
function Config.inRaid(position: Vector3): boolean
	return position.X < -3000
end

-- The world a point is in, and the island there (0 between islands and on the hub).
function Config.locate(position: Vector3): (number, number)
	local world = math.clamp(math.floor(position.X / Config.WORLD_GAP + 0.5) + 1, 1, #Config.Worlds)
	local row = math.floor((position.Z - 170) / 240) + 1
	local inside = row >= 1 and row <= Config.PER_WORLD and math.abs(position.X - (world - 1) * Config.WORLD_GAP) < 225
	return world, if inside then (world - 1) * Config.PER_WORLD + row else 0
end
-- Every island shows off its best pet on a stage. Walk up to it to see that island's odds.
function Config.stagePosition(zone: number): Vector3
	return Config.zoneCenter(zone) + Vector3.new(-46, 0, -42)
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
-- Lost stars: three on every island. The wild isles out at sea hold more (see LostStars).
function Config.starSpot(zone: number, index: number): Vector3
	local seed = zone * 53 + index * 131
	local angle = math.rad(({ 35, 160, 285 })[index] + seed % 40)
	local out = ({ Config.ZONE_RADIUS - 14, Config.ZONE_RADIUS + 34, Config.ZONE_RADIUS + 12 })[index]
	local offset = Vector3.new(math.sin(angle) * out, 0, math.cos(angle) * math.min(out, 78))
	return Config.zoneCenter(zone) + offset
end
function Config.plotCFrame(index: number): CFrame
	local angle = math.rad(42.5 + (index - 1) * 25) -- leaves the +Z side free for the island chain
	local pos = Vector3.new(math.sin(angle) * Config.PLOT_RING, 0, math.cos(angle) * Config.PLOT_RING)
	return CFrame.lookAt(pos, Vector3.zero) -- plot front (-Z) faces the hub
end

Config.Monsters = {
	Small = { label = "", weight = 62, hp = 1, coins = 1, gemChance = 0.03, gems = 1, potion = 0, scale = 1 },
	Brute = { label = "Big", weight = 27, hp = 3.2, coins = 3.6, gemChance = 0.08, gems = 2, potion = 0, scale = 1.5 },
	Captain = { label = "Captain", weight = 9, hp = 10, coins = 13, gemChance = 0.35, gems = 4, potion = 0.02, scale = 2 },
	Golden = { label = "Golden", weight = 2, hp = 36, coins = 60, gemChance = 1, gems = 12, potion = 0.2, scale = 2.4 },
}
Config.Combat = {
	TICK = 0.25,
	BASE_POWER = 3,
	TRAVEL_TIME = 0.35,
	REACH = 85,
	PATIENCE = 8, -- pets left to themselves avoid monsters that take longer than this many seconds
	MAX_TARGETS = 3,
	TAP_SHARE = 0.12,
	CRIT_MULT = 3,
	RESPAWN = 2.5,
	PER_ZONE = 20,
	PER_PLAYER = 6,
	ZONE_CAP = 48,
}
-- A giant visits every island that has players on it. hp and coins are counted in Small monsters.
Config.Boss = { EVERY = 300, LENGTH = 150, HP = 500, HP_PER_PLAYER = 300, COINS = 900, GEMS = 30, SHARDS = 4, PET_CHANCE = 0.03, MIN_SHARE = 0.03 }

-- Rolling is free. Everything here is about how fast and how lucky it gets.
Config.Roll = {
	COOLDOWN = 3, -- seconds between rolls before any roll speed
	FASTEST = 0.6,
	BONUS = { { every = 100, luck = 5, name = "RAINBOW ROLL" }, { every = 10, luck = 2, name = "LUCKY ROLL" } },
	ANNOUNCE = 25_000, -- pulls rarer than 1 in this many (as the player saw them) are announced to the server
}
-- Each island's pets are rarer than the last one's, and every new island you reach makes you luckier for good.
-- So the newest island is always a challenge, while going back makes an old island's rarest pets easy to finish.
Config.POOL_RARITY = 1.4
Config.ISLAND_LUCK = 1.3

-- weight: how often a roll on island 1 gives that tier before luck, out of a million (keep the total at 1,000,000 so the shown percentages stay round). Everything above Epic is meant to be a real event.
Config.Rarities = {
	Common = { order = 1, weight = 599_994.6, power = 1, color = rgb(214, 224, 236) },
	Uncommon = { order = 2, weight = 280_000, power = 2, color = rgb(96, 232, 104) },
	Rare = { order = 3, weight = 100_000, power = 4, color = rgb(64, 164, 255) },
	Epic = { order = 4, weight = 18_000, power = 9, color = rgb(196, 92, 255) },
	Legendary = { order = 5, weight = 1_900, power = 25, color = rgb(255, 184, 36) },
	Mythic = { order = 6, weight = 100, power = 90, color = rgb(255, 70, 110) },
	Secret = { order = 7, weight = 5, power = 400, color = rgb(80, 255, 214) },
	Divine = { order = 8, weight = 0.4, power = 2000, color = rgb(255, 244, 150) },
	Exclusive = { order = 9, weight = 0, power = 45, color = rgb(120, 240, 255) },
}
Config.PITY = 400 -- a pet this long after the last Legendary or better is guaranteed to be Legendary
-- A finish and a size are rolled separately for every pet, so a Huge Inverted pet multiplies both odds.
Config.Variants = {
	Normal = { order = 0, power = 1 },
	Shiny = { order = 1, power = 2, chance = 1 / 25, color = rgb(190, 240, 255) },
	Golden = { order = 2, power = 4, chance = 1 / 200, color = rgb(255, 206, 60) },
	Rainbow = { order = 3, power = 10, chance = 1 / 2_500, color = rgb(255, 120, 220) },
	Inverted = { order = 4, power = 40, chance = 1 / 100_000, color = rgb(150, 90, 255) },
}
Config.Sizes = {
	Big = { order = 1, power = 2, scale = 1.45, chance = 1 / 50, color = rgb(120, 230, 120) },
	Huge = { order = 2, power = 10, scale = 2.3, chance = 1 / 5_000, color = rgb(255, 120, 70) },
}
Config.FUSE_COUNT = 5
Config.FUSE_INTO = { Normal = "Shiny", Shiny = "Golden", Golden = "Rainbow" } -- Inverted can only be rolled
Config.Mutations = {
	Blossom = { power = 1.3, color = rgb(255, 170, 210), icon = "🌸" },
	Frozen = { power = 1.5, color = rgb(150, 225, 255), icon = "❄️" },
	Blazing = { power = 1.7, color = rgb(255, 130, 50), icon = "🔥" },
	Charged = { power = 2, color = rgb(255, 240, 90), icon = "⚡" },
	Toxic = { power = 2.3, color = rgb(150, 255, 70), icon = "☣️" },
	Shadow = { power = 3, color = rgb(120, 70, 190), icon = "🌑" },
	Celestial = { power = 4, color = rgb(210, 150, 255), icon = "🌟" },
	Glitched = { power = 6, color = rgb(60, 255, 200), icon = "👾" },
	Cosmic = { power = 10, color = rgb(110, 120, 255), icon = "🪐" },
}
Config.PET_ZONE_SCALE = 5 -- each island's pets are this many times stronger than the last
Config.PET_BASE = 4
Config.EXCLUSIVE_ZONE = 4 -- pets from no island are at least as strong as this island's; they also keep up with their owner
Config.PET_MAX_LEVEL = 50
Config.PET_LEVEL_POWER = 0.04

-- Enchants cost Boss Shards, which are only ever earned by beating giants. A roll picks a kind (all equally likely), then a level.
Config.ENCHANT_COST = 5
Config.EnchantLevels = { { roman = "I", chance = 0.5 }, { roman = "II", chance = 0.28 }, { roman = "III", chance = 0.15 }, { roman = "IV", chance = 0.06 }, { roman = "V", chance = 0.01 } }
Config.Enchants = { -- stat: what it adds to while the pet is equipped
	{ id = "Strength", stat = "own", text = "this pet's power", values = { 0.15, 0.3, 0.6, 1.2, 2.5 }, color = rgb(255, 92, 92) },
	{ id = "Greed", stat = "coins", text = "coins", values = { 0.04, 0.08, 0.14, 0.24, 0.4 }, color = rgb(255, 200, 64) },
	{ id = "Fortune", stat = "luck", text = "luck", values = { 0.03, 0.06, 0.1, 0.16, 0.3 }, color = rgb(96, 224, 112) },
	{ id = "Sparkle", stat = "gems", text = "gems", values = { 0.04, 0.08, 0.14, 0.24, 0.4 }, color = rgb(90, 200, 255) },
	{ id = "Haste", stat = "rollSpeed", text = "roll speed", values = { 0.02, 0.04, 0.07, 0.11, 0.18 }, color = rgb(255, 255, 255) },
	{ id = "Fury", stat = "critDamage", text = "crit damage", values = { 0.05, 0.1, 0.2, 0.35, 0.6 }, color = rgb(255, 140, 60) },
	{ id = "Scholar", stat = "xp", text = "pet XP", values = { 0.05, 0.1, 0.2, 0.35, 0.6 }, color = rgb(190, 140, 255) },
	{ id = "Slayer", stat = "boss", text = "damage to giants", values = { 0.05, 0.1, 0.2, 0.35, 0.6 }, color = rgb(255, 120, 190) },
}
-- Beat this many monsters on an island for its first, second and third star. Every star adds to coins and luck forever.
Config.Mastery = { stars = { 1_000, 10_000, 40_000 }, bonus = 0.02 }
function Config.chestGems(zone: number): number
	return 40 + zone * 15
end
Config.CHEST_PETS = { "Curio Mole", "Relic Armadillo", "Atlas Tapir" } -- for finding every hidden chest of a world

-- hatchChance: a pet rolled during the weather; fieldChance: an equipped pet, every ten seconds. weight: 1 unless given.
Config.Weather = {
	{ id = "Golden Hour", icon = "🌅", text = "2x coins from monsters!", coins = 2 },
	{ id = "Blizzard", icon = "❄️", text = "Pets can become FROZEN (x1.5)!", mutation = "Frozen", hatchChance = 0.12, fieldChance = 0.012 },
	{ id = "Thunderstorm", icon = "⛈️", text = "Pets can become CHARGED (x2)!", mutation = "Charged", hatchChance = 0.08, fieldChance = 0.008 },
	{ id = "Aurora", icon = "🌌", text = "2x luck!", luck = 2 },
	{ id = "Starfall", icon = "🌠", text = "2x gems, and pets can turn CELESTIAL (x4)!", gems = 2, mutation = "Celestial", hatchChance = 0.03, fieldChance = 0.003 },
	{ id = "Petal Drift", icon = "🌸", text = "Pets can become BLOSSOM (x1.3)!", mutation = "Blossom", hatchChance = 0.18, fieldChance = 0.018 },
	{ id = "Ember Storm", icon = "🔥", text = "Pets can become BLAZING (x1.7)!", mutation = "Blazing", hatchChance = 0.1, fieldChance = 0.01 },
	{ id = "Toxic Fog", icon = "☣️", text = "Pets can become TOXIC (x2.3)!", mutation = "Toxic", hatchChance = 0.07, fieldChance = 0.007 },
	{ id = "Tailwind", icon = "🌬️", text = "Roll 1.5x faster!", rollSpeed = 1.5 },
	{ id = "Rainbow Rain", icon = "🌈", text = "3x chance of special pets!", special = 3 },
	{ id = "Gem Shower", icon = "💎", text = "3x gems!", gems = 3 },
	{ id = "Pet Parade", icon = "🎉", text = "3x pet XP!", xp = 3 },
	{ id = "Crimson Moon", icon = "🌑", text = "Pets can become SHADOW (x3)!", mutation = "Shadow", hatchChance = 0.05, fieldChance = 0.005, weight = 0.6 },
	{ id = "Glitch Storm", icon = "👾", text = "Pets can become GLITCHED (x6)!", mutation = "Glitched", hatchChance = 0.02, fieldChance = 0.002, weight = 0.35 },
	{ id = "Eclipse", icon = "🪐", text = "3x luck, and pets can turn COSMIC (x10)!", luck = 3, mutation = "Cosmic", hatchChance = 0.01, fieldChance = 0.001, weight = 0.2 },
}
Config.WEATHER_CLEAR = 210
Config.WEATHER_LENGTH = 90
Config.METEOR_INTERVAL = 480
Config.METEOR_LENGTH = 150
Config.METEOR_PET_CHANCE = 0.12 -- also written on "Call a Meteor" in Catalog
Config.FRIEND_COINS = 0.1 -- extra coins for each friend in the server
Config.FRIEND_MAX = 3
Config.FREE_GIFT = { gems = 25 } -- once a day in the store

-- Bought with gems, kept forever. zone: the best island you need to have reached first.
Config.Upgrades = {
	{ id = "autoroll", name = "Auto Roll", icon = "dice", stat = "autoRoll", text = "Rolls for you, forever", step = 1, max = 1, cost = 20, growth = 1 },
	{ id = "rollspeed", name = "Quick Hands", icon = "arrow", stat = "rollSpeed", text = "+6% roll speed", step = 0.06, max = 20, cost = 15, growth = 1.35 },
	{ id = "luck", name = "Four-Leaf Charm", icon = "clover", stat = "luck", text = "+6% luck", step = 0.06, max = 25, cost = 20, growth = 1.32 },
	{ id = "hatch", name = "Extra Dice", icon = "dice", stat = "hatch", text = "+1 pet per roll", step = 1, max = 4, cost = 60, growth = 5 },
	{ id = "power", name = "Sharper Claws", icon = "sword", stat = "power", text = "+10% pet power", step = 0.10, max = 25, cost = 15, growth = 1.32 },
	{ id = "coins", name = "Coin Magnet", icon = "coin", stat = "coins", text = "+10% coins", step = 0.10, max = 25, cost = 15, growth = 1.32 },
	{ id = "special", name = "Pet Polish", icon = "star", stat = "special", text = "+10% special pet chance", step = 0.10, max = 20, cost = 25, growth = 1.36 },
	{ id = "slots", name = "Pet Handler", icon = "paw", stat = "slots", text = "+1 equipped pet", step = 1, max = 2, cost = 250, growth = 8 },
	{ id = "crit", name = "Weak Points", icon = "sword", stat = "crit", text = "+2% crit chance", step = 0.02, max = 15, cost = 20, growth = 1.4 },
	{ id = "tap", name = "Heavy Hands", icon = "sword", stat = "tap", text = "+25% tap damage", step = 0.25, max = 20, cost = 10, growth = 1.3 },
	{ id = "speed", name = "Swift Boots", icon = "arrow", stat = "speed", text = "+1.5 walk speed", step = 1.5, max = 10, cost = 20, growth = 1.45 },
	{ id = "storage", name = "Bigger Backpack", icon = "bag", stat = "storage", text = "+25 pet storage", step = 25, max = 12, cost = 20, growth = 1.4 },
	{ id = "power2", name = "Dragon Claws", icon = "sword", stat = "power", text = "+20% pet power", step = 0.2, max = 25, cost = 400, growth = 1.24, zone = 13 },
	{ id = "coins2", name = "Royal Mint", icon = "coin", stat = "coins", text = "+20% coins", step = 0.2, max = 25, cost = 400, growth = 1.24, zone = 13 },
	{ id = "luck2", name = "Dream Charm", icon = "clover", stat = "luck", text = "+8% luck", step = 0.08, max = 25, cost = 500, growth = 1.24, zone = 14 },
	{ id = "bonus", name = "Loaded Dice", icon = "dice", stat = "bonus", text = "+10% luck on bonus rolls", step = 0.1, max = 10, cost = 600, growth = 1.5, zone = 15 },
	{ id = "gems", name = "Gem Compass", icon = "gem", stat = "gems", text = "+5% gems", step = 0.05, max = 20, cost = 500, growth = 1.3, zone = 16 },
	{ id = "xp", name = "Training Ground", icon = "paw", stat = "xp", text = "+10% pet XP", step = 0.1, max = 20, cost = 300, growth = 1.3, zone = 17 },
	{ id = "foundry", name = "Steam Pipes", icon = "factory", stat = "foundry", text = "+15% foundry income", step = 0.15, max = 20, cost = 400, growth = 1.3, zone = 18 },
	{ id = "boss", name = "Giant Slayer", icon = "crown", stat = "boss", text = "+20% damage to giants", step = 0.2, max = 15, cost = 400, growth = 1.35, zone = 19 },
	{ id = "power3", name = "Titan Claws", icon = "sword", stat = "power", text = "+40% pet power", step = 0.4, max = 25, cost = 6_000, growth = 1.16, zone = 25 },
	{ id = "coins3", name = "Cosmic Mint", icon = "coin", stat = "coins", text = "+40% coins", step = 0.4, max = 25, cost = 6_000, growth = 1.16, zone = 25 },
	{ id = "luck3", name = "Fate's Charm", icon = "clover", stat = "luck", text = "+10% luck", step = 0.1, max = 25, cost = 7_000, growth = 1.16, zone = 26 },
	{ id = "rollspeed2", name = "Lightning Hands", icon = "arrow", stat = "rollSpeed", text = "+4% roll speed", step = 0.04, max = 20, cost = 7_000, growth = 1.2, zone = 27 },
	{ id = "critdamage", name = "Shatterpoint", icon = "sword", stat = "critDamage", text = "+10% crit damage", step = 0.1, max = 20, cost = 5_000, growth = 1.2, zone = 28 },
	{ id = "mutate", name = "Strange Skies", icon = "star", stat = "mutate", text = "+15% mutation chance", step = 0.15, max = 20, cost = 5_000, growth = 1.2, zone = 29 },
	{ id = "shards", name = "Shard Hunter", icon = "gem", stat = "shards", text = "+10% Boss Shards", step = 0.1, max = 10, cost = 8_000, growth = 1.4, zone = 30 },
}
Config.BASE_SLOTS = 3
Config.BASE_STORAGE = 100
Config.BASE_SPEED = 22

-- Rebirthing takes coins, the foundry and your last islands: you keep all but the newest LOSES (skills make that fewer).
Config.Rebirth = { cost = 5_000_000, growth = 5, bonus = 0.5, tokens = 5, gems = 100, LOSES = 6 }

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
	-- second deck
	{ name = "Petal Distillery", color = rgb(255, 160, 200) },
	{ name = "Fossil Crusher", color = rgb(196, 168, 120) },
	{ name = "Cannon Foundry", color = rgb(120, 140, 170) },
	{ name = "Toy Assembler", color = rgb(255, 96, 96) },
	{ name = "Clockwork Loom", color = rgb(220, 170, 80) },
	{ name = "Windmill Mill", color = rgb(240, 200, 120) },
	{ name = "Ticket Machine", color = rgb(200, 80, 220) },
	{ name = "Jade Polisher", color = rgb(70, 210, 150) },
	{ name = "Oracle Pool", color = rgb(130, 200, 255) },
	{ name = "Dragonfire Kiln", color = rgb(255, 80, 50) },
	-- third deck
	{ name = "Moon Drill", color = rgb(200, 206, 224) },
	{ name = "Scrap Colossus", color = rgb(190, 110, 70) },
	{ name = "Echo Organ", color = rgb(255, 120, 190) },
	{ name = "Paper Folder", color = rgb(250, 240, 225) },
	{ name = "Royal Oven", color = rgb(255, 170, 90) },
	{ name = "Rune Anvil", color = rgb(110, 190, 255) },
	{ name = "Void Pump", color = rgb(130, 60, 220) },
	{ name = "Hourglass Turbine", color = rgb(240, 210, 150) },
	{ name = "Halo Generator", color = rgb(255, 245, 190) },
	{ name = "Genesis Core", color = rgb(120, 255, 230) },
}
for index = 11, #Config.Machines do
	local machine = Config.Machines[index] :: any
	machine.cost = 140e9 * 9 ^ (index - 10)
	machine.income = 30e6 * 7 ^ (index - 10)
end
Config.Foundry = { DECK = 10, LEVEL_COST = 0.55, LEVEL_GROWTH = 1.3, MILESTONE = 10, MAX_LEVEL = 60, OFFLINE_HOURS = 2, OFFLINE_RATE = 0.5 }

Config.Potions = {
	coins = { name = "Coin Potion", icon = "🟡", text = "2x coins", seconds = 600 },
	luck = { name = "Luck Potion", icon = "🟢", text = "2x luck", seconds = 600 },
	power = { name = "Power Potion", icon = "🔴", text = "2x pet power", seconds = 600 },
}

-- since: the Config.VERSION that added a quest, so older saves keep their place in the list (see MIGRATIONS in Data).
-- kind: which tracked action advances it. Kinds in TOTAL compare against an all-time value instead of counting from zero.
Config.MainQuests = {} :: { { text: string, kind: string, goal: number, total: boolean?, gems: number, potion: string?, hint: string?, since: number? } }
do
	local TOTAL =
		{ equipped = true, machines = true, zone = true, index = true, rebirth = true, mastery = true, chest = true, stars = true, fishkinds = true, charms = true, medals = true, cards = true }
	local since: number? = nil
	local function q(text: string, kind: string, goal: number, gems: number, potion: string?, hint: string?)
		table.insert(Config.MainQuests, { text = text, kind = kind, goal = goal, total = TOTAL[kind], gems = gems, potion = potion, hint = hint, since = since })
	end
	local function island(zone: number, gems: number, potion: string?, hint: string?)
		q(`Unlock {Config.Zones[zone].name}`, "zone", zone, gems, potion, hint)
	end
	local function new(version: number?)
		since = version
	end
	new(5)
	q("Press ROLL 3 times", "throw", 3, 10, nil, "Rolling is free! The big button at the bottom gives you a random pet.")
	new()
	q("Beat 10 monsters", "break", 10, 15, nil, "Cross the bridge to Mossy Meadow. Your pets fight by themselves; tap monsters to help!")
	new(5)
	q("Buy Auto Roll", "upgrade", 1, 10, nil, "Open Upgrades. It costs 20 gems and rolls for you, forever.")
	new()
	q("Roll 20 pets", "hatch", 20, 15, nil, "Pets keep coming even while you explore.")
	q("Equip 3 pets", "equipped", 3, 15, nil, "Open Pets and press Equip Best.")
	new(6)
	q("Ride your hover board", "ride", 1, 15, nil, "Press Q, or the board button. It glides over water too!")
	new()
	q("Build a Pebble Press", "machines", 1, 15, nil, "Go to your Foundry from the menu. It earns coins while you're away!")
	island(2, 25, nil, "Walk to the next gate or open Islands.")
	q("Buy 2 gem upgrades", "upgrade", 2, 20, "coins")
	new(6)
	q("Find a lost star", "stars", 1, 30, nil, "Three hide on every island. Follow the beams of light.")
	new()
	q("Roll 100 pets", "hatch", 100, 30, "luck")
	q("Fuse a Shiny pet", "fuse", 1, 40, nil, "5 identical pets make 1 Shiny. Open Pets, then Fuse All.")
	new(5)
	q("Find a hidden chest", "chest", 1, 50, nil, "Every island hides one treasure chest near its edge.")
	new()
	island(3, 50, "power")
	q("Beat 250 monsters", "break", 250, 50)
	new(6)
	q("Catch 3 fish", "fish", 3, 50, nil, "Stand by the sea and press the fishing rod.")
	new()
	new(5)
	q("Help beat a giant", "boss", 1, 60, nil, "Giants visit every few minutes. They drop Boss Shards for enchants.")
	new()
	q("Own 4 foundry machines", "machines", 4, 60)
	q("Damage a Titan Meteor", "meteor", 1, 75, nil, "It lands in the hub plaza every 8 minutes.")
	new(5)
	q("Enchant a pet", "enchant", 1, 60, nil, "Open Pets, pick a pet and press Enchant. It costs 5 Boss Shards.")
	new()
	island(4, 80, "luck")
	new(6)
	q("Win a Rift Raid", "raid", 1, 80, nil, "The rift on the hub opens every 7 minutes. Bring friends!")
	new(7)
	q("Send pets on an expedition", "sail", 1, 80, nil, "Open Expeditions. Spare pets sail out and bring parts for charms.")
	new(6)
	q("Forge a charm", "charm", 1, 80, nil, "Open Charms. Fish, raids, stars and giants give the parts.")
	new()
	q("Discover 15 pets", "index", 15, 100)
	q("Rebirth for the first time", "rebirth", 1, 150, nil, "Rebirthing takes your coins, foundry and newest islands, but multiplies everything.")
	q("Learn 3 skills", "talent", 3, 100)
	new(6)
	q("Finish a board race", "race", 1, 120, nil, "Open Races. Ride through all rings, and grab the orbs for a boost!")
	new()
	new(5)
	q("Earn 2 mastery stars", "mastery", 2, 100, nil, "Beat 1,000 monsters on one island for its first star. Stars add coins and luck forever.")
	new()
	island(5, 150, "power")
	new(6)
	q("Find 12 lost stars", "stars", 12, 150)
	new()
	new(4)
	q("Upgrade machines 60 times", "machineLevel", 60, 150)
	new()
	q("Roll 1,500 pets", "hatch", 1500, 200)
	new(5)
	q("Roll a Big pet", "big", 1, 150, "luck", "1 in 50 pets are Big. Big pets are twice as strong.")
	new()
	q("Rebirth 3 times", "rebirth", 3, 300)
	new(4)
	q("Beat 25 Golden monsters", "vault", 25, 200, nil, "They sparkle, and drop the most gems.")
	new()
	island(6, 300)
	new(4)
	q("Damage 5 Titan Meteors", "meteor", 5, 300)
	q("Learn 12 skills", "talent", 12, 300)
	new()
	q("Discover 30 pets", "index", 30, 400)
	new(6)
	q("Catch 8 kinds of fish", "fishkinds", 8, 300, nil, "Every world has its own fish. Better rods reach rarer ones.")
	new(7)
	q("Collect 4 postcards", "cards", 4, 300, nil, "Every new place that your boats visit sends one.")
	new()
	new(5)
	q("Find 5 hidden chests", "chest", 5, 300)
	new()
	island(7, 500)
	new(4)
	q("Rebirth 6 times", "rebirth", 6, 600)
	q("Beat 5,000 monsters", "break", 5000, 600)
	new(6)
	q("Win 6 race medals", "medals", 6, 600, nil, "A gold counts as three. Every world has three courses.")
	new()
	q("Fuse 100 times", "fuse", 100, 500)
	new(6)
	q("Win 3 Rift Raids", "raid", 3, 500)
	new(7)
	q("Welcome 5 expeditions back", "trip", 5, 600)
	new()
	new(5)
	q("Beat 10 giants", "boss", 10, 600)
	new()
	island(8, 1000)
	new(4)
	q("Upgrade machines 250 times", "machineLevel", 250, 800)
	q("Beat 150 Golden monsters", "vault", 150, 900)
	new()
	q("Rebirth 10 times", "rebirth", 10, 2500)
	island(9, 1500)
	new(6)
	q("Own 10 charm levels", "charms", 10, 1000)
	new(7)
	q("Collect 8 postcards", "cards", 8, 1200)
	new()
	new(4)
	q("Damage 20 Titan Meteors", "meteor", 20, 1200)
	q("Roll 10,000 pets", "hatch", 10000, 1500)
	new()
	island(10, 2000)
	new(4)
	q("Rebirth 12 times", "rebirth", 12, 2500)
	q("Beat 30,000 monsters", "break", 30000, 2500)
	new()
	q("Discover 45 pets", "index", 45, 2500)
	new(6)
	q("Find 45 lost stars", "stars", 45, 2000, nil, "Small islands far out at sea hide one each.")
	new()
	island(11, 3000)
	new(4)
	q("Damage 40 Titan Meteors", "meteor", 40, 3000)
	q("Beat 600 Golden monsters", "vault", 600, 3000)
	q("Rebirth 14 times", "rebirth", 14, 3500)
	new()
	island(12, 5000)

	new(5) -- worlds 2 and 3
	q("Find 12 hidden chests", "chest", 12, 3000)
	island(13, 5000, "luck", "Step through the pink portal on the hub.")
	q("Enchant pets 10 times", "enchant", 10, 2500)
	q("Learn 10 more skills", "talent", 10, 3000, nil, "The skill tree has a second page now.")
	island(14, 4000)
	new(6)
	q("Win 5 more Rift Raids", "raid", 5, 3000)
	new(5)
	q("Own 12 foundry machines", "machines", 12, 3000, nil, "The foundry grows a second deck.")
	q("Beat 12 giants", "boss", 12, 3500)
	q("Roll 3 Golden pets", "golden", 3, 3500, nil, "1 in 200 pets are Golden. Fused ones don't count!")
	island(15, 4500, "power")
	q("Discover 75 pets", "index", 75, 4000)
	new(6)
	q("Catch 24 kinds of fish", "fishkinds", 24, 3500)
	new(5)
	q("Earn 15 mastery stars", "mastery", 15, 4000)
	q("Upgrade machines 600 times", "machineLevel", 600, 3500)
	island(16, 5000)
	new(6)
	q("Finish 5 board races", "race", 5, 4000)
	new(5)
	q("Rebirth 19 times", "rebirth", 19, 5000)
	q("Damage 8 more Titan Meteors", "meteor", 8, 4000)
	q("Roll 40,000 pets", "hatch", 40000, 5000)
	island(17, 5500, "coins")
	q("Beat 400 Golden monsters", "vault", 400, 5000)
	q("Fuse 400 times", "fuse", 400, 5000)
	q("Find 18 hidden chests", "chest", 18, 5000)
	island(18, 6000)
	new(6)
	q("Own 30 charm levels", "charms", 30, 5000)
	new(7)
	q("Collect 13 postcards", "cards", 13, 5000)
	new(5)
	q("Enchant pets 20 times", "enchant", 20, 5000)
	q("Beat 15 giants", "boss", 15, 6000)
	q("Discover 100 pets", "index", 100, 6000)
	island(19, 6500, "luck")
	q("Roll a Rainbow pet", "rainbow", 1, 6000, nil, "1 in 2,500 pets are Rainbow.")
	q("Own 17 foundry machines", "machines", 17, 5500)
	q("Rebirth 22 times", "rebirth", 22, 7000)
	island(20, 7000)
	q("Beat 30,000 more monsters", "break", 30000, 7000)
	q("Earn 30 mastery stars", "mastery", 30, 7000)
	q("Learn 12 more skills", "talent", 12, 6500)
	island(21, 7500, "power")
	new(6)
	q("Find 80 lost stars", "stars", 80, 6000)
	new(7)
	q("Welcome 12 expeditions back", "trip", 12, 6000)
	new(5)
	q("Upgrade machines 900 times", "machineLevel", 900, 7000)
	q("Damage 10 more Titan Meteors", "meteor", 10, 7000)
	q("Discover 130 pets", "index", 130, 8000)
	island(22, 8000)
	q("Roll 300 Big pets", "big", 300, 7500)
	q("Fuse 800 times", "fuse", 800, 7500)
	q("Beat 18 giants", "boss", 18, 8000)
	island(23, 8500, "coins")
	q("Rebirth 25 times", "rebirth", 25, 9000)
	q("Own 20 foundry machines", "machines", 20, 8000)
	q("Find 24 hidden chests", "chest", 24, 8500)
	island(24, 9000, "luck")
	q("Roll 50,000 pets", "hatch", 50000, 9000)
	island(25, 12000, "luck", "The violet portal is open. Welcome to The Beyond.")
	q("Discover 160 pets", "index", 160, 10000)
	q("Enchant pets 30 times", "enchant", 30, 9000)
	q("Learn 8 more skills", "talent", 8, 9500, nil, "Page three of the skill tree is open.")
	island(26, 10000)
	new(6)
	q("Win 10 more Rift Raids", "raid", 10, 8000)
	new(7)
	q("Collect 18 postcards", "cards", 18, 8000)
	new(5)
	q("Beat 600 more Golden monsters", "vault", 600, 10000)
	q("Rebirth 27 times", "rebirth", 27, 11000)
	island(27, 10500, "power")
	q("Own 23 foundry machines", "machines", 23, 10000)
	q("Beat 20 giants", "boss", 20, 10500)
	island(28, 11000)
	q("Discover 185 pets", "index", 185, 12000)
	q("Earn 50 mastery stars", "mastery", 50, 11500)
	island(29, 11500, "coins")
	new(6)
	q("Own 60 charm levels", "charms", 60, 10000)
	new(5)
	q("Roll 100 Golden pets", "golden", 100, 11000)
	q("Damage 12 more Titan Meteors", "meteor", 12, 11500)
	island(30, 12000)
	q("Beat 40,000 more monsters", "break", 40000, 12500)
	q("Rebirth 29 times", "rebirth", 29, 13000)
	island(31, 12500, "luck")
	new(6)
	q("Finish 10 board races", "race", 10, 11000)
	new(5)
	q("Upgrade machines 1,200 times", "machineLevel", 1200, 12500)
	q("Roll 20 Rainbow pets", "rainbow", 20, 13000)
	island(32, 13000)
	q("Discover 215 pets", "index", 215, 14000)
	q("Find 33 hidden chests", "chest", 33, 13500)
	island(33, 14000, "power")
	new(6)
	q("Find 120 lost stars", "stars", 120, 12000)
	new(7)
	q("Collect 22 postcards", "cards", 22, 12000)
	new(5)
	q("Own 28 foundry machines", "machines", 28, 14000)
	q("Beat 25 giants", "boss", 25, 14500)
	island(34, 15000)
	q("Rebirth 31 times", "rebirth", 31, 16000)
	q("Earn 75 mastery stars", "mastery", 75, 16000)
	island(35, 17000, "luck")
	q("Find every hidden chest", "chest", 36, 18000)
	q("Roll 80,000 pets", "hatch", 80000, 18000)
	island(36, 25000)
	q("Discover 250 pets", "index", 250, 20000)
	q("Own all 30 foundry machines", "machines", 30, 20000)
	q("Earn 90 mastery stars", "mastery", 90, 25000)
end
Config.DailyQuests = {
	{ text = "Beat %d monsters", kind = "break", goal = 200, gems = 40 },
	{ text = "Roll %d pets", kind = "hatch", goal = 300, gems = 40 },
	{ text = "Damage %d Titan Meteors", kind = "meteor", goal = 2, gems = 60 },
	{ text = "Collect the foundry %d times", kind = "collect", goal = 5, gems = 30 },
	{ text = "Fuse %d pets", kind = "fuse", goal = 5, gems = 50 },
	{ text = "Upgrade machines %d times", kind = "machineLevel", goal = 15, gems = 40 },
	{ text = "Beat %d Golden monsters", kind = "vault", goal = 3, gems = 50 },
	{ text = "Beat %d giants", kind = "boss", goal = 2, gems = 60 },
	{ text = "Get %d Lucky Rolls", kind = "lucky", goal = 20, gems = 45 },
	{ text = "Roll %d Shiny pets", kind = "shiny", goal = 8, gems = 50 },
	{ text = "Roll %d Big pets", kind = "big", goal = 4, gems = 55 },
	{ text = "Beat %d monsters", kind = "break", goal = 1500, gems = 80 },
	{ text = "Roll %d pets", kind = "hatch", goal = 1500, gems = 80 },
	{ text = "Collect the foundry %d times", kind = "collect", goal = 12, gems = 50 },
	{ text = "Enchant %d pet", kind = "enchant", goal = 1, gems = 60 },
	{ text = "Drink %d potions", kind = "potion", goal = 1, gems = 40 },
	{ text = "Buy %d gem upgrades", kind = "upgrade", goal = 2, gems = 40 },
	{ text = "Roll %d Epic or better pets", kind = "epic", goal = 5, gems = 60 },
	{ text = "Tap monsters %d times", kind = "tap", goal = 150, gems = 40 },
	{ text = "Beat %d Captains", kind = "captain", goal = 20, gems = 50 },
	{ text = "Get %d Rainbow Rolls", kind = "rainbowroll", goal = 3, gems = 60 },
	{ text = "Catch %d fish", kind = "fish", goal = 6, gems = 50 },
	{ text = "Catch %d big fish", kind = "bigfish", goal = 1, gems = 60 },
	{ text = "Win %d Rift Raid", kind = "raid", goal = 1, gems = 70 },
	{ text = "Finish %d board races", kind = "race", goal = 2, gems = 60 },
	{ text = "Forge %d charm level", kind = "charm", goal = 1, gems = 50 },
	{ text = "Welcome %d expeditions back", kind = "trip", goal = 2, gems = 60 },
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
	{ minutes = 100, gems = 175, potion = "coins" },
	{ minutes = 130, gems = 200, potion = "luck" },
	{ minutes = 180, gems = 300, potion = "power" },
}
Config.INDEX_GEMS = 25 -- per pet of the milestone, plus 2 Star Tokens and the bonuses below, forever
Config.INDEX_POWER = 0.05
Config.INDEX_LUCK = 0.02
Config.IndexMilestones = {} :: { number }
for milestone = 4, 80, 4 do
	table.insert(Config.IndexMilestones, milestone)
end
for milestone = 85, 280, 5 do
	table.insert(Config.IndexMilestones, milestone)
end
Config.Codes = {
	STARFALL = { gems = 100 },
	RELEASE = { gems = 50, potion = "luck" },
	METEOR = { gems = 50, potion = "power" },
	ROLL = { gems = 75, potion = "luck" },
	DREAMTIDE = { gems = 100, potion = "coins" },
	BEYOND = { gems = 150 },
}
-- Paste your own uploaded track ids here (numbers) to replace the built-in tune of each world. 0 keeps the built-in one.
-- Songs from the Roblox library (by APM Music) that games may use; each world has its own list. Empty lists are silent.
Config.Music = {
	{ 1839620279, 1837779005, 9046862738, 1848354536, 9039520885 },
	{ 1840485563, 9047105702, 1844592165, 9043887091, 1840890454 },
	{ 9043619812, 1839847683, 1839824117, 1838499484 },
}
Config.BossMusic = { 1842568619, 9046504664 }

Config.DEV_USER_IDS = {} :: { number } -- your UserId here enables the dev panel in live servers

return Config
