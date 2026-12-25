--!strict
--!native
--!optimize 2
-- The shape of the land: twelve islands and a hub or landing in every world, with beaches, mountains and a sea floor,
-- and small wild isles out at sea. The server turns it into terrain; the map baker stands trees and rocks on it.
local Config = require(script.Parent.Config)
local Landscape = {}

export type Island = {
	center: Vector3,
	zone: number, -- 0: the hub or a landing
	theme: number, -- the zone whose look it borrows
	world: number,
	reach: Vector2, -- half its length along x and z
	peak: number,
	style: string,
	top: Enum.Material,
	alt: Enum.Material?,
	track: Enum.Material,
	hot: boolean,
}
local M = Enum.Material
local rgb = Color3.fromRGB
local TOPS: { { any } } = {
	{ M.Grass, M.LeafyGrass },
	{ M.Sand, M.Salt },
	{ M.Sandstone, M.Sand },
	{ M.Snow, M.Ice },
	{ M.Basalt, M.CrackedLava },
	{ M.Mud, M.LeafyGrass },
	{ M.Glacier, nil },
	{ M.Pavement, M.Limestone },
	{ M.Concrete, M.Snow },
	{ M.Cobblestone, M.LeafyGrass },
	{ M.Asphalt, M.Brick },
	{ M.Slate, nil },
	-- Dreamtide
	{ M.Grass, M.Limestone },
	{ M.LeafyGrass, M.Mud },
	{ M.Sand, M.Salt },
	{ M.Pavement, M.Brick },
	{ M.Concrete, M.Slate },
	{ M.Sandstone, M.LeafyGrass },
	{ M.Asphalt, M.Brick },
	{ M.Glacier, M.Slate },
	{ M.Snow, M.Ice },
	{ M.Cobblestone, M.Grass },
	{ M.Basalt, M.CrackedLava },
	{ M.WoodPlanks, nil },
	-- The Beyond
	{ M.Concrete, M.Slate },
	{ M.Sandstone, M.Sand },
	{ M.Grass, M.LeafyGrass },
	{ M.Limestone, M.Pavement },
	{ M.Brick, M.Salt },
	{ M.Snow, M.Ice },
	{ M.Cobblestone, M.Sand },
	{ M.Basalt, M.CrackedLava },
	{ M.Asphalt, M.Cobblestone },
	{ M.Glacier, nil },
	{ M.WoodPlanks, nil },
	{ M.Mud, nil },
}
-- { mountain style, height, what the path is made of, colour of the cliffs, what the beach is made of (sand unless given) }
local LAND: { { any } } = {
	{ "hills", 38, M.Ground, rgb(128, 116, 104) },
	{ "hills", 20, M.Salt, rgb(222, 186, 140) },
	{ "dunes", 26, M.Sand, rgb(214, 128, 70) },
	{ "peaks", 72, M.Ice, rgb(132, 154, 194), M.Snow },
	{ "volcano", 70, M.Ground, rgb(62, 48, 54), M.Basalt },
	{ "hills", 18, M.Ground, rgb(70, 88, 78), M.Mud },
	{ "spires", 58, M.Ice, rgb(140, 96, 214), M.Glacier },
	{ "domes", 42, M.Limestone, rgb(160, 100, 78), M.Limestone },
	{ "peaks", 62, M.Slate, rgb(98, 114, 156), M.Concrete },
	{ "hills", 28, M.Ground, rgb(80, 66, 108), M.Cobblestone },
	{ "steps", 22, M.Brick, rgb(58, 52, 92), M.Asphalt },
	{ "mesa", 44, M.Brick, rgb(84, 86, 158), M.Slate },
	-- Dreamtide
	{ "hills", 34, M.Limestone, rgb(150, 112, 122) },
	{ "mesa", 52, M.Ground, rgb(120, 104, 78) },
	{ "hills", 24, M.Ground, rgb(164, 130, 96) },
	{ "steps", 26, M.Limestone, rgb(255, 176, 84), M.Pavement },
	{ "mesa", 30, M.Slate, rgb(128, 92, 64), M.Concrete },
	{ "hills", 24, M.Ground, rgb(168, 120, 72) },
	{ "domes", 22, M.Brick, rgb(70, 44, 104), M.Asphalt },
	{ "spires", 66, M.Slate, rgb(82, 118, 98), M.Glacier },
	{ "mesa", 58, M.Limestone, rgb(212, 206, 194) },
	{ "hills", 34, M.Ground, rgb(116, 92, 82) },
	{ "steps", 18, M.Slate, rgb(82, 88, 66), M.Basalt },
	{ "peaks", 64, M.Slate, rgb(74, 62, 76), M.WoodPlanks },
	-- The Beyond
	{ "craters", 26, M.Slate, rgb(148, 152, 170), M.Concrete },
	{ "mesa", 60, M.Sand, rgb(172, 80, 50), M.Sandstone },
	{ "dunes", 26, M.LeafyGrass, rgb(112, 84, 190), M.Grass },
	{ "peaks", 48, M.Pavement, rgb(232, 218, 200), M.Limestone },
	{ "domes", 26, M.Salt, rgb(168, 96, 62), M.Brick },
	{ "peaks", 72, M.Ice, rgb(98, 116, 136), M.Snow },
	{ "mesa", 30, M.Sand, rgb(196, 122, 64), M.Cobblestone },
	{ "spires", 60, M.Mud, rgb(62, 40, 108), M.Basalt },
	{ "mesa", 38, M.Cobblestone, rgb(152, 128, 92), M.Asphalt },
	{ "domes", 32, M.Salt, rgb(236, 220, 188), M.Glacier },
	{ "steps", 40, M.Mud, rgb(30, 78, 84), M.WoodPlanks },
	{ "spires", 48, M.Salt, rgb(104, 92, 196), M.Mud },
}
Landscape.Cliffs = {} :: { Color3 } -- [zone]; the server gives each its own terrain material
for index, land in LAND do
	Landscape.Cliffs[index] = land[4]
end
local HOT = { [5] = true, [23] = true, [32] = true } -- glowing rivers instead of water
Landscape.WATER_LEVEL = -4
Landscape.FLOOR = -28 -- how deep the sea is
Landscape.TOP = 88
Landscape.ROW = 240 -- one island per row
Landscape.WIDTH = 236 -- how far island land can reach to either side

Landscape.Islands = {} :: { Island } -- [world * 100 + row], row 0 is the hub or landing
local function add(world: number, row: number, theme: number, center: Vector3, reach: Vector2)
	Landscape.Islands[world * 100 + row] = {
		center = center,
		zone = if row == 0 then 0 else theme,
		theme = theme,
		world = world,
		reach = reach,
		style = LAND[theme][1],
		peak = LAND[theme][2] * (if row == 0 then 0.6 else 1),
		top = TOPS[theme][1],
		alt = TOPS[theme][2],
		track = LAND[theme][3],
		hot = HOT[theme] == true and row > 0,
	}
end
for world = 1, #Config.Worlds do
	local first = (world - 1) * Config.PER_WORLD
	add(world, 0, first + 1, if world == 1 then Vector3.zero else Config.arrivalCenter(world), if world == 1 then Vector2.new(262, 262) else Vector2.new(160, 62))
	for row = 1, Config.PER_WORLD do
		local index = first + row
		add(world, row, index, Config.zoneCenter(index), Vector2.new(176 + (index * 37) % 34, 95))
	end
end
-- Wild isles out at sea: nobody lives there, they fill the horizon.
export type Isle = { center: Vector3, radius: number, peak: number, theme: number, world: number, seed: number }
Landscape.Isles = {} :: { Isle }
for world = 1, #Config.Worlds do
	local seed = world * 7919
	local function rand(a: number, b: number): number
		seed = (seed * 16807) % 2147483647
		return a + (b - a) * (seed / 2147483647)
	end
	for k = 1, 22 do
		local row = (k - 1) % 11 + 1
		local side = if k <= 11 then 1 else -1
		local radius = rand(34, 74)
		table.insert(Landscape.Isles, {
			center = Vector3.new((world - 1) * Config.WORLD_GAP + side * rand(330 + radius, 560), 0, 60 + row * 262 + rand(-70, 70)),
			radius = radius,
			peak = rand(0.5, 1.3) * radius,
			theme = (world - 1) * Config.PER_WORLD + math.min(12, row),
			world = world,
			seed = k * 3.7,
		})
	end
	-- the great peak behind the hub, and one past the last island
	local x = (world - 1) * Config.WORLD_GAP
	table.insert(Landscape.Isles, { center = Vector3.new(x - 60, 0, -520), radius = 170, peak = 150, theme = (world - 1) * Config.PER_WORLD + 4, world = world, seed = 91.3 })
	table.insert(Landscape.Isles, { center = Vector3.new(x + 40, 0, 3260), radius = 150, peak = 130, theme = world * Config.PER_WORLD, world = world, seed = 47.9 })
end
-- Terrain has one colour per material, so every island of a world uses its own material, and each player's
-- screen repaints them all when changing worlds.
Landscape.Colors = {
	{
		[M.Grass] = Color3.fromRGB(98, 186, 78),
		[M.LeafyGrass] = Color3.fromRGB(78, 158, 78),
		[M.Sand] = Color3.fromRGB(246, 222, 164),
		[M.Salt] = Color3.fromRGB(255, 240, 206),
		[M.Sandstone] = Color3.fromRGB(230, 160, 86),
		[M.Snow] = Color3.fromRGB(240, 247, 255),
		[M.Ice] = Color3.fromRGB(176, 220, 250),
		[M.Basalt] = Color3.fromRGB(146, 112, 110),
		[M.CrackedLava] = Color3.fromRGB(255, 104, 34),
		[M.Mud] = Color3.fromRGB(116, 164, 116),
		[M.Glacier] = Color3.fromRGB(176, 142, 236),
		[M.Slate] = Color3.fromRGB(126, 134, 220),
		[M.Pavement] = Color3.fromRGB(255, 184, 216),
		[M.Limestone] = Color3.fromRGB(255, 244, 232),
		[M.Concrete] = Color3.fromRGB(124, 146, 184),
		[M.Cobblestone] = Color3.fromRGB(150, 128, 184),
		[M.Asphalt] = Color3.fromRGB(110, 106, 168),
		[M.Brick] = Color3.fromRGB(128, 118, 198),
		[M.Ground] = Color3.fromRGB(190, 150, 106),
		[M.Rock] = Color3.fromRGB(112, 104, 120),
	},
	{
		[M.Grass] = Color3.fromRGB(156, 208, 116),
		[M.Limestone] = Color3.fromRGB(255, 186, 212),
		[M.LeafyGrass] = Color3.fromRGB(70, 150, 62),
		[M.Mud] = Color3.fromRGB(152, 118, 82),
		[M.Sand] = Color3.fromRGB(246, 222, 158),
		[M.Salt] = Color3.fromRGB(255, 240, 204),
		[M.Pavement] = Color3.fromRGB(104, 190, 255),
		[M.Brick] = Color3.fromRGB(255, 96, 96),
		[M.Concrete] = Color3.fromRGB(186, 142, 90),
		[M.Slate] = Color3.fromRGB(144, 122, 110),
		[M.Sandstone] = Color3.fromRGB(236, 194, 94),
		[M.Asphalt] = Color3.fromRGB(152, 106, 194),
		[M.Glacier] = Color3.fromRGB(122, 216, 168),
		[M.Snow] = Color3.fromRGB(222, 216, 204),
		[M.Ice] = Color3.fromRGB(244, 214, 146),
		[M.Cobblestone] = Color3.fromRGB(190, 160, 220),
		[M.Basalt] = Color3.fromRGB(112, 122, 80),
		[M.CrackedLava] = Color3.fromRGB(160, 255, 40),
		[M.WoodPlanks] = Color3.fromRGB(146, 78, 70),
		[M.Ground] = Color3.fromRGB(196, 152, 118),
		[M.Rock] = Color3.fromRGB(116, 96, 116),
	},
	{
		[M.Concrete] = Color3.fromRGB(200, 204, 218),
		[M.Slate] = Color3.fromRGB(150, 154, 174),
		[M.Sandstone] = Color3.fromRGB(208, 106, 64),
		[M.Sand] = Color3.fromRGB(228, 146, 88),
		[M.Grass] = Color3.fromRGB(152, 118, 240),
		[M.LeafyGrass] = Color3.fromRGB(110, 214, 226),
		[M.Limestone] = Color3.fromRGB(234, 226, 212),
		[M.Pavement] = Color3.fromRGB(255, 150, 138),
		[M.Brick] = Color3.fromRGB(242, 152, 84),
		[M.Salt] = Color3.fromRGB(255, 232, 184),
		[M.Snow] = Color3.fromRGB(234, 243, 252),
		[M.Ice] = Color3.fromRGB(150, 204, 240),
		[M.Cobblestone] = Color3.fromRGB(234, 192, 84),
		[M.Basalt] = Color3.fromRGB(118, 92, 178),
		[M.CrackedLava] = Color3.fromRGB(176, 72, 255),
		[M.Asphalt] = Color3.fromRGB(196, 168, 122),
		[M.Glacier] = Color3.fromRGB(226, 224, 242),
		[M.WoodPlanks] = Color3.fromRGB(94, 126, 176),
		[M.Mud] = Color3.fromRGB(126, 114, 212),
		[M.Ground] = Color3.fromRGB(112, 92, 124),
		[M.Rock] = Color3.fromRGB(92, 86, 122),
	},
}

local noise = math.noise
local function smooth(from: number, to: number, x: number): number
	local t = math.clamp((x - from) / (to - from), 0, 1)
	return t * t * (3 - 2 * t)
end
local function fbm(x: number, z: number, seed: number): number
	return noise(x, z, seed) + 0.5 * noise(x * 2.1, z * 2.1, seed + 7.7)
end
local function hash(a: number, b: number, seed: number): number
	return (math.sin(a * 127.1 + b * 311.7 + seed * 74.7) * 43758.5453) % 1
end

-- How mountains of each kind rise, 0 to about 1.2, from a point relative to the island's centre.
local STYLES: { [string]: (number, number, number) -> number } = {}
function STYLES.hills(x, z, seed)
	return math.max(0.12, 0.5 + 0.95 * fbm(x * 0.013, z * 0.013, seed))
end
function STYLES.peaks(x, z, seed)
	local ridge = math.max(0, 1 - math.abs(noise(x * 0.015, z * 0.015, seed)) * 2.6)
	return 0.16 + ridge ^ 1.5 * (0.72 + 0.7 * noise(x * 0.012, z * 0.012, seed + 20)) + 0.1 * noise(x * 0.06, z * 0.06, seed)
end
function STYLES.mesa(x, z, seed)
	local t = math.clamp(0.52 + 0.85 * fbm(x * 0.011, z * 0.011, seed), 0.02, 1.15) * 4
	return (math.floor(t) + smooth(0.6, 0.95, t % 1)) / 4 + 0.02 * noise(x * 0.09, z * 0.09, seed)
end
function STYLES.steps(x, z, seed)
	local a, b = x // 22, z // 22
	return math.floor(hash(a, b, seed) * 4) / 4 + 0.06
end
function STYLES.dunes(x, z, seed)
	local wave = math.sin(x * 0.052 + z * 0.021 + 3.4 * noise(x * 0.01, z * 0.01, seed))
	return 0.2 + (1 - math.abs(wave)) ^ 1.3 * (0.72 + 0.5 * noise(x * 0.012, z * 0.012, seed + 4))
end
local function scatter(x: number, z: number, seed: number, size: number, shape: (number, number, number) -> number): number
	local best = 0
	local a, b = x // size, z // size
	for i = a - 1, a + 1 do
		for j = b - 1, b + 1 do
			local px, pz = (i + 0.2 + hash(i, j, seed) * 0.6) * size, (j + 0.2 + hash(j, i, seed + 3) * 0.6) * size
			best = math.max(best, shape(math.sqrt((x - px) ^ 2 + (z - pz) ^ 2), hash(i, j, seed + 6), hash(i, j, seed + 9)))
		end
	end
	return best
end
function STYLES.domes(x, z, seed)
	return 0.1 + scatter(x, z, seed, 58, function(d, a, b)
		local r = 22 + a * 18
		return math.sqrt(math.max(0, 1 - (d / r) ^ 2)) * (0.45 + b * 0.6)
	end)
end
function STYLES.spires(x, z, seed)
	return 0.14 + 0.12 * noise(x * 0.03, z * 0.03, seed) + scatter(x, z, seed, 38, function(d, a, b)
		local r = 6 + a * 9
		return smooth(r + 7, r - 3, d) * (0.22 + b ^ 1.6 * 0.95)
	end)
end
function STYLES.craters(x, z, seed)
	return 0.3
		+ 0.35 * fbm(x * 0.016, z * 0.016, seed)
		+ scatter(x, z, seed, 64, function(d, a, b)
			local r = 13 + a * 13
			return if d < r then 0.45 * (d / r) ^ 2 - 0.1 * b else 0.45 * smooth(r + 12, r, d)
		end)
end
STYLES.volcano = function(x, z, seed)
	local d = math.sqrt((x + 142) ^ 2 + (z * 1.05) ^ 2) + 5 * noise(x * 0.05, z * 0.05, seed)
	local cone = math.max(0, 1.12 - d / 66)
	if d < 17 then
		cone = 0.62 -- the lava lake
	end
	return math.max(cone, x < 0 and 0.1 or 0.12 + 0.5 * math.max(0, fbm(x * 0.014, z * 0.014, seed) + 0.35))
end

local RIVER = (Config.pondPosition(1) - Config.zoneCenter(1)).Unit
Landscape.RIVER = RIVER -- direction every river flows, from the island's centre to the sea

-- studs from the shore along a ray from the island's centre: positive on land
local function inland(island: Island, dx: number, dz: number): number
	local r = math.max(0.01, math.sqrt(dx * dx + dz * dz))
	local far
	if island.zone == 0 and island.world == 1 then -- the hub: a big round island with a bay towards the first bridge
		local angle = math.abs(math.deg(math.atan2(dx, dz)))
		far = 136 + (island.reach.X - 136) * smooth(17, 31, angle)
		far += (noise(dx * 0.02, dz * 0.02, 3.1) * 22) * smooth(20, 60, angle)
	else
		far = 1 / math.sqrt((dx / r / island.reach.X) ^ 2 + (dz / r / island.reach.Y) ^ 2)
		-- a ragged coast, but steady where the bridges land
		far += (noise(dx * 0.014, dz * 0.014, island.theme + 0.5) * 34 + noise(dx * 0.05, dz * 0.05, island.theme + 9.5) * 11) * smooth(30, 95, math.abs(dx))
	end
	return far - r
end
local function beach(s: number): number -- the slope from dry land to the sea floor
	if s >= 15 then
		return 0
	elseif s >= 0 then
		return -4 * (1 - smooth(0, 15, s))
	end
	return -4 - 21 * smooth(0, 46, -s) - 3 * smooth(30, 90, -s)
end

-- Degrees from the nearest foundry street of the hub.
local function streetGap(angle: number): number
	return math.abs((angle % 360 - 42.5 + 12.5) % 25 - 12.5)
end

-- Height of the island's land at a point, how far it is from the shore, and whether it is part of its pond or river.
function Landscape.surface(island: Island, x: number, z: number): (number, number, boolean)
	local dx, dz = x - island.center.X, z - island.center.Z
	local s = inland(island, dx, dz)
	local base = beach(s)
	if s < -10 then
		return base, s, false
	elseif island.zone == 0 and island.world == 1 then -- flat town, with grassy knolls between the foundries
		local r = math.sqrt(dx * dx + dz * dz)
		local street = streetGap(math.deg(math.atan2(dx, dz))) * r * math.pi / 180
		local knoll = smooth(32, 46, street) * smooth(184, 214, r) * smooth(4, 30, s) * smooth(24, 34, math.abs(math.deg(math.atan2(dx, dz))))
		return base + knoll * (9 + 5 * noise(dx * 0.03, dz * 0.03, 2.4)), s, false
	end
	local side = math.abs(dx)
	local r = math.sqrt(dx * dx + dz * dz)
	local play = if island.zone == 0 then 40 else Config.ZONE_RADIUS
	-- low hills around the clearing, mountains beyond them
	local rim = smooth(play - 17, play - 2, r) * (3.6 + noise(dx * 0.035, dz * 0.035, island.theme * 7.3) * 8)
	local rise = STYLES[island.style](dx, dz, island.theme * 1.37) * island.peak
	local far = smooth(play - 4, play + 34, r) * smooth(play * 0.62, play * 1.2, side)
	local hill = math.max(0, rim) + (math.max(0, rise) - math.max(0, rim)) * far
	hill *= smooth(26, 50, side) * smooth(1, if island.style == "peaks" or island.style == "mesa" or island.style == "steps" then 13 else 34, s)
	if island.zone == 0 then
		return base + hill, s, false
	end
	local stage = Config.stagePosition(island.zone)
	hill *= smooth(16, 27, math.sqrt((x - stage.X) ^ 2 + (z - stage.Z) ^ 2))
	local along = dx * RIVER.X + dz * RIVER.Z
	local across = math.abs(dx * RIVER.Z - dz * RIVER.X)
	local pond = Config.pondPosition(island.zone)
	local bowl = smooth(Config.POND_RADIUS + 2, Config.POND_RADIUS - 7, math.sqrt((x - pond.X) ^ 2 + (z - pond.Z) ^ 2))
	if along > 60 then
		bowl = math.max(bowl, smooth(9, 3.5, across + 2 * noise(along * 0.05, 1.5, island.theme)))
		hill *= smooth(8, 34, across) -- the valley the river cut
	end
	local depth = if island.hot then -4.4 else -10
	return (base + hill) * (1 - bowl) + math.min(depth, base) * bowl, s, bowl > 0.3
end
local function isleSurface(isle: Isle, x: number, z: number): (number, number)
	local dx, dz = x - isle.center.X, z - isle.center.Z
	local r = math.sqrt(dx * dx + dz * dz)
	local s = isle.radius * (1 + 0.55 * noise(dx * 0.012, dz * 0.012, isle.seed) + 0.2 * noise(dx * 0.04, dz * 0.04, isle.seed)) - r
	local ridge = math.max(0, 1 - math.abs(noise(dx * 0.014, dz * 0.014, isle.seed + 5)) * 2.2)
	local up = math.max(0, s / isle.radius) ^ 1.15 * isle.peak * (0.55 + 0.6 * ridge) + smooth(0, 9, s) * 3 * (1 + noise(dx * 0.06, dz * 0.06, isle.seed))
	return beach(s) + up, s
end

local function islandAt(world: number, z: number): Island
	local row = math.clamp(math.floor((z - 170) / Landscape.ROW) + 1, 0, Config.PER_WORLD)
	return Landscape.Islands[world * 100 + row]
end
-- The land anywhere in a world: height, distance from the shore, wet, the island it belongs to, and the isle if it is one.
function Landscape.land(world: number, x: number, z: number, isles: { Isle }?): (number, number, boolean, Island, Isle?)
	local island = islandAt(world, z)
	local height, s, wet = Landscape.surface(island, x, z)
	if z > 90 and z < 300 then -- the hub or landing and the first island share this stretch of sea
		local other = Landscape.Islands[world * 100 + (if island.zone == 0 then 1 else 0)]
		local h2, s2, w2 = Landscape.surface(other, x, z)
		if h2 > height then
			height, s, wet, island = h2, s2, w2, other
		end
	end
	local found: Isle? = nil
	for _, isle in isles or Landscape.Isles do
		if isle.world == world and math.abs(x - isle.center.X) < isle.radius * 1.7 + 50 and math.abs(z - isle.center.Z) < isle.radius * 1.7 + 50 then
			local h2, s2 = isleSurface(isle, x, z)
			if h2 > height then
				height, s, wet, found = h2, s2, false, isle
			end
		end
	end
	return math.min(height, if found then 170 else Landscape.TOP - 2), s, wet, island, found
end
-- Ground height for standing things on, or nil out at sea.
function Landscape.height(x: number, z: number): number?
	if x < -3000 then -- the arena of the raids is a flat disc
		return if (Vector3.new(x, 0, z) - Config.RAID_POS).Magnitude < 66 then 0 else nil
	end
	local world = math.clamp(math.floor(x / Config.WORLD_GAP + 0.5) + 1, 1, #Config.Worlds)
	local height = Landscape.land(world, x, z)
	return if height > Landscape.WATER_LEVEL + 0.6 then height else nil
end

local function segment(px: number, pz: number, bx: number, bz: number): number -- distance from a point to the line 0..b
	local t = math.clamp((px * bx + pz * bz) / (bx * bx + bz * bz), 0, 1)
	return math.sqrt((px - bx * t) ^ 2 + (pz - bz * t) ^ 2)
end
-- Floors of the hub and the landings, where no grass may grow through: { x, z, radius } or { x, z, x, z, half the width }
local Floors: { [number]: { { number } } } = {}
local function floorsOf(island: Island): { { number } }
	local key = island.world * 100
	local list = Floors[key]
	if not list then
		list = {}
		local function round(at: Vector3, radius: number)
			table.insert(list, { at.X, at.Z, radius })
		end
		if island.world == 1 then
			round(Vector3.new(0, 0, -62), 32) -- the crater
			round(Config.RIFT_POS, 13)
			round(Config.RACE_POS, 13)
			round(Config.FORGE_POS, 13)
			for world = 2, #Config.Worlds do
				round(Config.portalCFrame(world).Position, 13)
			end
			round(Config.TRIP_POS, 12)
			for side = -1, 1, 2 do -- the piers, and the walks that lead to them
				local pier = Config.pierCFrame(side)
				local from, to = pier.Position, (pier * CFrame.new(0, 0, -20)).Position
				table.insert(list, { from.X, from.Z - 4, to.X, to.Z, 8.5 })
				table.insert(list, { from.X, from.Z - 3, side * 9, 108, 4 })
				table.insert(list, { from.X, from.Z - 3, side * 90, 110, 4 })
			end
		else
			round(island.center, 28)
			table.insert(list, { island.center.X, island.center.Z, island.center.X, island.center.Z + 70, 10 }) -- to the first bridge
			round(Config.returnPortal(island.world).Position, 13)
		end
		Floors[key] = list
	end
	return list
end
local function onFloor(island: Island, x: number, z: number, rough: number): boolean
	for _, floor in floorsOf(island) do
		if #floor == 3 then
			if (x - floor[1]) ^ 2 + (z - floor[2]) ^ 2 < (floor[3] + rough) ^ 2 then
				return true
			end
		elseif segment(x - floor[1], z - floor[2], floor[3] - floor[1], floor[4] - floor[2]) < floor[5] + rough then
			return true
		end
	end
	return false
end

-- What the ground is made of. cliff is the zone whose cliff colour to use instead of the material.
function Landscape.paint(x: number, z: number, height: number, s: number, wet: boolean, steep: number, island: Island, isle: Isle?): (Enum.Material, number?)
	local theme = if isle then isle.theme else island.theme
	local shore: Enum.Material = LAND[theme][5] or M.Sand
	if wet then
		return if island.hot then M.CrackedLava else M.Sand, nil
	elseif height < Landscape.WATER_LEVEL - 9 then
		return M.Sand, nil
	elseif steep > (if height > 5 then 1.25 else 2.2) then
		return M.Rock, theme
	elseif height < 1 and s < 11 + 5 * noise(x * 0.04, z * 0.04, 2.2) then
		return shore, nil
	end
	local patch = noise(x * 0.034, z * 0.034, 9.1) + 0.35 * noise(x * 0.11, z * 0.11, 4.4)
	if isle then
		return if patch > 0.34 and TOPS[theme][2] then TOPS[theme][2] else TOPS[theme][1], nil
	end
	local dx, dz = x - island.center.X, z - island.center.Z
	if island.style == "volcano" and island.zone > 0 and height > island.peak * 0.4 and (dx + 142) ^ 2 + dz * dz < 17 ^ 2 then
		return M.CrackedLava, nil
	end
	if island.zone > 0 and height < 1.5 then -- worn paths: along the island, and to the stage
		local wave = 6 * math.sin(dz * 0.05) * smooth(88, 60, math.abs(dz))
		local rough = 1.6 * noise(x * 0.16, z * 0.16, 6.6)
		local stage = Config.stagePosition(island.zone) - island.center
		local r = math.sqrt(dx * dx + dz * dz)
		local toStage = math.sqrt((dx - stage.X) ^ 2 + (dz - stage.Z) ^ 2)
		if math.abs(dx - wave) < 6 + rough or r < 17 + rough or toStage < 17.5 + rough or segment(dx, dz, stage.X, stage.Z) < 4 + rough or math.abs(dz) > 72 and math.abs(dx) < 11 + rough then
			return island.track, nil
		end
	elseif island.zone == 0 and height < 1.5 and onFloor(island, x, z, noise(x * 0.16, z * 0.16, 6.6)) then
		return if island.world == 1 then M.Ground else island.track, nil
	end
	if island.zone == 0 and island.world == 1 and height < 0.6 then -- the streets of the town
		local r = math.sqrt(dx * dx + dz * dz)
		local angle = math.deg(math.atan2(dx, dz)) % 360
		local rough = 1.2 * noise(x * 0.16, z * 0.16, 6.6)
		local street = angle > 28 and angle < 332 and r < 182 and streetGap(angle) * r * math.pi / 180 < 6.4 + rough
		local onPlot = false -- grass must not grow through the foundry floors
		if r > 160 then
			local spot = Config.plotCFrame(math.clamp(math.floor((angle - 42.5) / 25 + 0.5) + 1, 1, Config.MAX_PLAYERS)):PointToObjectSpace(Vector3.new(x, 0, z))
			onPlot = math.abs(spot.X) < 32 and math.abs(spot.Z) < 32
		end
		if r < 66 or onPlot or street or math.abs(r - 91) < 5 + rough or math.abs(dx) < 11 + rough and dz > 0 then
			return M.Ground, nil
		end
	end
	local alt = island.alt
	if alt and (if alt == M.CrackedLava then math.abs(patch) < 0.035 else patch > 0.3) then
		return alt, nil
	end
	return island.top, nil
end
return Landscape
