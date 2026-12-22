--!strict
-- The shape of every island. The server turns it into smooth terrain; the map baker uses it to stand trees on the hills.
local Config = require(script.Parent.Config)
local Landscape = {}

export type Island = { center: Vector3, radius: number, zone: number, top: Enum.Material, alt: Enum.Material?, liquid: Enum.Material }
local M = Enum.Material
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
}
Landscape.WATER_LEVEL = -1
Landscape.Islands = { { center = Vector3.zero, radius = Config.HUB_RADIUS, zone = 0, top = M.Grass, alt = M.LeafyGrass, liquid = M.Water } } :: { Island }
for index in Config.Zones do
	table.insert(Landscape.Islands, {
		center = Config.zoneCenter(index),
		radius = Config.ZONE_RADIUS,
		zone = index,
		top = TOPS[index][1],
		alt = TOPS[index][2],
		liquid = if index == 5 then M.CrackedLava else M.Water,
	})
end
-- Terrain colours are per material, so every island uses its own material.
Landscape.Colors = {
	[M.Grass] = Color3.fromRGB(98, 186, 78),
	[M.LeafyGrass] = Color3.fromRGB(78, 158, 78),
	[M.Sand] = Color3.fromRGB(246, 222, 164),
	[M.Salt] = Color3.fromRGB(255, 240, 206),
	[M.Sandstone] = Color3.fromRGB(230, 160, 86),
	[M.Snow] = Color3.fromRGB(240, 247, 255),
	[M.Ice] = Color3.fromRGB(176, 220, 250),
	[M.Basalt] = Color3.fromRGB(70, 58, 64),
	[M.CrackedLava] = Color3.fromRGB(255, 104, 34),
	[M.Mud] = Color3.fromRGB(76, 88, 82),
	[M.Glacier] = Color3.fromRGB(176, 142, 236),
	[M.Slate] = Color3.fromRGB(70, 72, 128),
	[M.Pavement] = Color3.fromRGB(255, 184, 216),
	[M.Limestone] = Color3.fromRGB(255, 244, 232),
	[M.Concrete] = Color3.fromRGB(124, 146, 184),
	[M.Cobblestone] = Color3.fromRGB(94, 82, 122),
	[M.Asphalt] = Color3.fromRGB(50, 48, 78),
	[M.Brick] = Color3.fromRGB(78, 70, 122),
	[M.Ground] = Color3.fromRGB(134, 100, 76),
	[M.Rock] = Color3.fromRGB(112, 104, 120),
}

local function smooth(from: number, to: number, x: number): number
	local t = math.clamp((x - from) / (to - from), 0, 1)
	return t * t * (3 - 2 * t)
end
local RIVER = (Config.pondPosition(1) - Config.zoneCenter(1)).Unit
Landscape.RIVER = RIVER -- direction every river flows, from the island's centre

-- Surface height at a point, how solid the edge is there (0..1), and whether it is part of a pond or river.
function Landscape.surface(island: Island, x: number, z: number): (number, number, boolean)
	local dx, dz = x - island.center.X, z - island.center.Z
	local distance = math.sqrt(dx * dx + dz * dz)
	local edge = island.radius + math.noise(dx * 0.045, dz * 0.045, island.zone + 0.5) * 7
	local bridge = smooth(24, 12, math.abs(dx)) -- keep the shore still where the bridges land
	edge += (island.radius + 2 - edge) * (if island.zone == 0 then 1 else bridge)
	local solid = math.clamp((edge - distance) / 4 + 0.5, 0, 1)
	if island.zone == 0 then
		return 0, solid, false
	end
	local hill = smooth(island.radius - 17, island.radius - 5, distance) * (3.5 + math.noise(dx * 0.035, dz * 0.035, island.zone * 7.3) * 9)
	hill *= smooth(16, 30, math.abs(dx))
	local egg = Config.eggPosition(island.zone)
	hill *= smooth(15, 26, math.sqrt((x - egg.X) ^ 2 + (z - egg.Z) ^ 2))
	local along = dx * RIVER.X + dz * RIVER.Z
	local across = math.abs(dx * RIVER.Z - dz * RIVER.X)
	local pond = Config.pondPosition(island.zone)
	local bowl = smooth(Config.POND_RADIUS + 1, Config.POND_RADIUS - 7, math.sqrt((x - pond.X) ^ 2 + (z - pond.Z) ^ 2))
	if along > 60 then
		bowl = math.max(bowl, smooth(7, 3.5, across) * 0.85)
		hill *= smooth(6, 15, across)
	end
	return math.max(0, hill) * (1 - bowl) - 5.5 * bowl, solid, bowl > 0.12
end
function Landscape.height(x: number, z: number): number?
	for _, island in Landscape.Islands do
		if (Vector3.new(x, 0, z) - island.center).Magnitude < island.radius + 8 then
			local height, solid = Landscape.surface(island, x, z)
			return if solid > 0.5 then height else nil
		end
	end
	return nil
end
function Landscape.bottom(island: Island, x: number, z: number): number
	local dx, dz = x - island.center.X, z - island.center.Z
	local t = math.clamp(math.sqrt(dx * dx + dz * dz) / island.radius, 0, 1)
	return -8 - island.radius * 0.62 * (1 - t ^ 1.4) - math.noise(dx * 0.07, dz * 0.07, 3.7) * 16 * (1.1 - t)
end
return Landscape
