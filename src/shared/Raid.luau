--!strict
-- Rift Raids: numbers, the shapes that boss attacks come in, and how strong everyone is inside.
local Config = require(script.Parent.Config)

export type Shape = { k: string, x: number, z: number, r: number, inner: number?, a: number?, w: number? }
local Raid = {
	POS = Config.RAID_POS,
	RADIUS = 60, -- the floor
	EVERY = 420, -- seconds from one rift to the next
	LOBBY = 45, -- to step in
	LENGTH = 240, -- to win
	WAVES = 5, -- then the boss
	HEARTS = 4,
	BACK = 8, -- seconds on the balcony after losing the last heart
	BACK_HEARTS = 2,
	UNIT = 100, -- damage a second from a team that fits its owner's best island
	WAVE_SECONDS = { 9, 12, 15, 18, 22 },
	BOSS_SECONDS = 55,
	DEPTH_HP = 1.08, -- every depth is this much tougher
	DUST = 10, -- Rift Dust for a win; one for each wave when it is lost
	DUST_DEPTH = 2,
	DUST_MOST = 60,
	FLAWLESS = 1.5, -- times the dust, for not losing a heart
	GEMS = 60,
	COINS = 700, -- counted in Small monsters
	BLADE_WINS = 25, -- for the Rift Blade board
}
Raid.SPAWN = Raid.POS + Vector3.new(0, 1, -44)
Raid.STAND = Raid.POS + Vector3.new(0, 16, 82) -- the balcony

function Raid.dust(depth: number): number
	return math.min(Raid.DUST_MOST, Raid.DUST + (depth - 1) * Raid.DUST_DEPTH)
end
-- Everyone fights at about the same strength, however far they are: what counts is how good a team is for its island.
function Raid.strength(power: number, bestZone: number): number
	return math.clamp((power / Config.Zones[bestZone].hp) ^ 0.35, 0.5, 2.5)
end
function Raid.crewHp(crew: number, depth: number): number
	return Raid.UNIT * crew ^ 0.9 * Raid.DEPTH_HP ^ (depth - 1)
end

-- circle: within r. ring: between inner and r. bar: a beam of width w through (x, z) at angle a, r long each way.
function Raid.hits(shape: Shape, x: number, z: number, slack: number): boolean
	local dx, dz = x - shape.x, z - shape.z
	local d = math.sqrt(dx * dx + dz * dz)
	if shape.k == "circle" then
		return d < shape.r - slack
	elseif shape.k == "ring" then
		return d < shape.r - slack and d > (shape.inner :: number) + slack
	end
	local a = shape.a :: number
	local along, across = dx * math.sin(a) + dz * math.cos(a), dx * math.cos(a) - dz * math.sin(a)
	return math.abs(along) < shape.r and math.abs(across) < (shape.w :: number) / 2 - slack
end

local function spot(rng: Random, most: number): (number, number)
	local a, r = rng:NextNumber(0, math.pi * 2), math.sqrt(rng:NextNumber()) * most
	return Raid.POS.X + math.sin(a) * r, Raid.POS.Z + math.cos(a) * r
end
-- One attack: what it hits and how long the warning lasts. targets are the players' positions.
Raid.Patterns = {} :: { [string]: (Random, { Vector3 }, number) -> ({ Shape }, number) }
function Raid.Patterns.rain(rng, targets, count)
	local shapes = {}
	for _, at in targets do
		table.insert(shapes, { k = "circle", x = at.X, z = at.Z, r = 9 })
	end
	for _ = 1, count do
		local x, z = spot(rng, Raid.RADIUS - 6)
		table.insert(shapes, { k = "circle", x = x, z = z, r = rng:NextNumber(7, 11) })
	end
	return shapes, 1.7
end
function Raid.Patterns.donut()
	return { { k = "ring", x = Raid.POS.X, z = Raid.POS.Z, r = Raid.RADIUS + 6, inner = 20 } }, 2.3
end
function Raid.Patterns.stomp()
	return { { k = "circle", x = Raid.POS.X, z = Raid.POS.Z, r = 34 } }, 2
end
function Raid.Patterns.beams(rng, _, count)
	local shapes, turn = {}, rng:NextNumber(0, math.pi)
	local n = if count > 8 then 4 else 3
	for i = 0, n - 1 do
		table.insert(shapes, { k = "bar", x = Raid.POS.X, z = Raid.POS.Z, r = Raid.RADIUS + 6, a = turn + i / n * math.pi, w = 11 })
	end
	return shapes, 2
end
function Raid.Patterns.sweep(rng)
	local shapes, a = {}, rng:NextNumber(0, math.pi)
	for i = -1, 1 do -- three beams side by side, with safe lanes between
		local side = i * 38
		table.insert(shapes, { k = "bar", x = Raid.POS.X + math.cos(a) * side, z = Raid.POS.Z - math.sin(a) * side, r = Raid.RADIUS + 6, a = a, w = 20 })
	end
	return shapes, 2.1
end
Raid.ORDER = { "rain", "stomp", "beams", "rain", "donut", "sweep" }

return Raid
