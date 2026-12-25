-- What makes every island its own place at eye level: paving, lanterns, the backdrop of the pet stage, and the
-- patches, tufts and little hedges that keep the ground from looking empty.
local roblox = require("@lune/roblox")
local Kit = require("./kit")
local Scenery = require("./scenery")
local CFrame, Vector3, Color3, Enum = roblox.CFrame, roblox.Vector3, roblox.Color3, roblox.Enum
local v, rgb, M = Vector3.new, Color3.fromRGB, Enum.Material
local part, rod, rand, GHOST, SOFT, UP, WHITE = Kit.part, Kit.rod, Kit.rand, Kit.GHOST, Kit.SOFT, Kit.UP, Kit.WHITE
local D = Scenery.D
local BLACK = Color3.new()
local GOLD = rgb(255, 204, 82)
local fine, turn, vine, OFF = Kit.fine, Kit.turn, Kit.vine, Kit.SKIP
local Dressing = {}

-- a hanging lantern: cf is the middle of its light
local function lantern(g, cf, s, tone, metal)
	turn(g, cf, { { 0, -0.9 * s }, { 0.4 * s, -0.86 * s }, { 0.5 * s, -0.66 * s }, { 0.3 * s, -0.6 * s } }, metal, M.Metal, 8)
	turn(g, cf, { { 0, -0.64 * s }, { 0.46 * s, -0.64 * s }, { 0.66 * s, 0 }, { 0.5 * s, 0.6 * s }, { 0, 0.6 * s } }, tone, M.Neon, 8)
	turn(g, cf, { { 0.78 * s, 0.54 * s, 0.8 }, { 0.8 * s, 0.68 * s, 1.2 }, { 0.42 * s, 1 * s }, { 0.16 * s, 1.12 * s }, { 0.16 * s, 1.3 * s }, { 0, 1.34 * s } }, metal, M.Metal, 8)
	for i = 0, 3 do
		local t = i * math.pi / 2 + 0.4
		local x, z = math.cos(t), math.sin(t)
		vine(
			g,
			{ { cf * v(x * 0.5 * s, -0.7 * s, z * 0.5 * s), 0.09 * s }, { cf * v(x * 0.7 * s, 0, z * 0.7 * s), 0.09 * s }, { cf * v(x * 0.56 * s, 0.62 * s, z * 0.56 * s), 0.09 * s } },
			metal,
			M.Metal,
			4
		)
	end
end
-- a fluted column with a moulded foot and head
function Dressing.column(g, cf, height, radius, color, _, trim)
	local r = radius
	turn(g, cf, { { r * 1.34, 0 }, { r * 1.34, 0.3 }, { r * 1.22, 0.42 }, { r * 1.3, 0.62 }, { r * 1.1, 0.84 }, { r * 1.02, 1 } }, color, M.SmoothPlastic, 20)
	turn(g, cf * CFrame.new(0, 0.95, 0), { { r, 0, 0.94 }, { r * 1.02, height * 0.35 }, { r * 0.86, height - 2, 1.04 } }, color:Lerp(WHITE, 0.1), M.SmoothPlastic, 40, 10, 0.16)
	turn(g, cf * CFrame.new(0, height - 1.1, 0), { { r * 0.86, 0 }, { r * 0.98, 0.1 }, { r * 0.92, 0.24 } }, trim or color, M.Metal, 20)
	turn(g, cf * CFrame.new(0, height - 0.9, 0), { { r * 0.88, 0 }, { r * 1.3, 0.62 }, { r * 1.36, 0.9 } }, color, M.SmoothPlastic, 20)
end

-- lanterns: at is a point on the ground, tone the light, b the island's build style { kind, material, body, trim }
local LAMPS = {}
local function classic(g, at, tone, b, bright)
	local post = b[3]:Lerp(BLACK, 0.25)
	rod(g, at - v(0, 1.5, 0), at + v(0, 7, 0), 0.6, post, M.Wood, SOFT)
	rod(g, at + v(0, 6.6, 0), at + v(1.9, 7.4, 0), 0.45, post, M.Wood, GHOST)
	local bulb = part(g, "Round", v(1.7, 2.1, 1.7), CFrame.new(at + v(1.9, 5.7, 0)), tone, M.Neon, OFF)
	part(g, "Cylinder", v(0.4, 1.9, 1.9), CFrame.new(at + v(1.9, 6.8, 0)) * UP, post, M.Wood, OFF)
	lantern(g, CFrame.new(at + v(1.9, 5.6, 0)), 1.15, tone, rgb(70, 60, 74))
	vine(g, { { at + v(0, 5.4, 0), 0.3 }, { at + v(0.8, 6.3, 0), 0.26 }, { at + v(1.5, 7.1, 0), 0.24 } }, post, M.Wood, 6)
	turn(g, CFrame.new(at), { { 0.42, 5 }, { 0.5, 5.08 }, { 0.5, 5.3 }, { 0.42, 5.4 } }, rgb(236, 214, 168), M.Fabric, 10)
	fine(g, "Round", v(1.7, 0.9, 1.5), CFrame.new(at + v(0.2, 0.2, 0.3)), b[4]:Lerp(BLACK, 0.15), M.LeafyGrass, "leaf 0.45")
	return bulb
end
LAMPS.log = classic
function LAMPS.stone(g, at, tone, b)
	part(g, "Block", v(2.6, 1.4, 2.6), CFrame.new(at + v(0, 0.5, 0)), b[3]:Lerp(BLACK, 0.12), b[2], SOFT)
	part(g, "Block", v(1.7, 4.6, 1.7), CFrame.new(at + v(0, 3.2, 0)), b[3], b[2], SOFT)
	part(g, "Block", v(3, 0.7, 3), CFrame.new(at + v(0, 5.7, 0)), b[3]:Lerp(WHITE, 0.15), b[2], GHOST)
	return part(g, "Round", v(2, 2.6, 2), CFrame.new(at + v(0, 7, 0)), tone, M.Neon, Kit.as("flame", GHOST))
end
LAMPS.temple = LAMPS.stone
function LAMPS.castle(g, at, tone, b)
	rod(g, at - v(0, 1.5, 0), at + v(0, 6.4, 0), 0.7, rgb(50, 46, 62), M.Metal, SOFT)
	for i = 0, 3 do
		local t = i / 4 * math.pi * 2 + 0.4
		rod(g, at + v(math.sin(t) * 0.5, 5.6, math.cos(t) * 0.5), at + v(math.sin(t) * 1.3, 7.4, math.cos(t) * 1.3), 0.25, rgb(50, 46, 62), M.Metal, GHOST)
	end
	part(g, "Round", v(1.2, 2, 1.2), CFrame.new(at + v(0, 7.9, 0)), tone:Lerp(WHITE, 0.5), M.Neon, GHOST)
	return part(g, "Round", v(2, 2.4, 2), CFrame.new(at + v(0, 7.2, 0)), tone, M.Neon, GHOST)
end
function LAMPS.crystal(g, at, tone, b)
	part(g, "Round", v(3.6, 1.8, 3.2), CFrame.new(at + v(0, 0.2, 0)), b[3]:Lerp(BLACK, 0.45), M.Slate, SOFT)
	Scenery.shard(g, CFrame.new(at) * CFrame.Angles(0.24, 0.5, 0.2), 0.8, 3.2, b[4], M.Neon)
	return Scenery.shard(g, CFrame.new(at) * CFrame.Angles(0, 0.4, -0.06), 1.3, 6, tone, M.Neon) or part(g, "Ball", v(1, 1, 1), CFrame.new(at + v(0, 6, 0)), tone, M.Neon, GHOST)
end
function LAMPS.candy(g, at, tone, b)
	for i = 0, 4 do
		part(g, "Cylinder", v(1.5, 0.8, 0.8), CFrame.new(at + v(0, i * 1.4, 0)) * UP, if i % 2 == 0 then WHITE else b[4], nil, SOFT)
	end
	part(g, "Cylinder", v(0.9, 3.6, 3.6), CFrame.new(at + v(0, 8, 0)), b[4]:Lerp(WHITE, 0.2), nil, GHOST)
	return part(g, "Cylinder", v(1, 2.2, 2.2), CFrame.new(at + v(0, 8, 0)), tone, M.Neon, GHOST)
end
function LAMPS.metal(g, at, tone, b)
	part(g, "Cylinder", v(1, 2.4, 2.4), CFrame.new(at + v(0, 0.3, 0)) * UP, b[3]:Lerp(BLACK, 0.3), M.DiamondPlate, SOFT)
	rod(g, at, at + v(0, 8.4, 0), 0.55, b[3], M.Metal, SOFT)
	part(g, "Cylinder", v(0.5, 1.8, 1.8), CFrame.new(at + v(0, 8.6, 0)) * UP, b[3], M.Metal, GHOST)
	return part(g, "Cylinder", v(4.4, 1.1, 1.1), CFrame.new(at + v(0, 5.6, 0)) * UP, tone, M.Neon, GHOST)
end
function LAMPS.torii(g, at, tone, b)
	rod(g, at - v(0, 1.5, 0), at + v(0, 7.4, 0), 0.55, b[3], M.Wood, SOFT)
	part(g, "Block", v(3.4, 0.4, 0.6), CFrame.new(at + v(0.6, 7.4, 0)), b[3], M.Wood, GHOST)
	for _, y in { 4.6, 6.6 } do
		part(g, "Cylinder", v(0.22, 1.2, 1.2), CFrame.new(at + v(1.8, y, 0)) * UP, b[4], nil, GHOST)
	end
	turn(g, CFrame.new(at + v(1.8, 5.6, 0)), { { 0, -1 }, { 0.6, -0.96 }, { 0.98, -0.5 }, { 1.02, -0.3, 0.9 }, { 1.1, 0 }, { 1.02, 0.3 }, { 0.98, 0.5 }, { 0.6, 0.96 }, { 0, 1 } }, tone, M.Neon, 14)
	for i = -2, 2 do -- ribs of a paper lantern
		local w = 1.08 - math.abs(i) ^ 2 * 0.07
		turn(g, CFrame.new(at + v(1.8, 5.6 + i * 0.36, 0)), { { w, -0.03 }, { w + 0.06, 0 }, { w, 0.03 } }, b[4], nil, 14)
	end
	return part(g, "Round", v(2.1, 2, 2.1), CFrame.new(at + v(1.8, 5.6, 0)), tone, M.Neon, OFF)
end
function LAMPS.toy(g, at, tone, b)
	for i = 0, 2 do
		part(g, "Block", v(1.9, 1.9, 1.9), CFrame.new(at + v(0, 0.6 + i * 1.9, 0)) * CFrame.Angles(0, i * 0.4, 0), Scenery.TOY[(i + math.floor(at.Z)) % 5 + 1], nil, SOFT)
	end
	return part(g, "Ball", v(2.4, 2.4, 2.4), CFrame.new(at + v(0, 7, 0)), tone, M.Neon, GHOST)
end
function LAMPS.bone(g, at, tone, b)
	rod(g, at - v(0, 1.5, 0), at + v(0, 6, 0), 0.8, rgb(126, 88, 62), M.Wood, SOFT)
	for i = 0, 2 do
		local t = i / 3 * math.pi * 2
		rod(g, at + v(math.sin(t) * 0.4, 4.6, math.cos(t) * 0.4), at + v(math.sin(t) * 1.4, 7, math.cos(t) * 1.4), 0.42, b[3], nil, GHOST)
	end
	return part(g, "Round", v(1.8, 2.8, 1.8), CFrame.new(at + v(0, 7, 0)), tone, M.Neon, Kit.as("flame", GHOST))
end
function Dressing.lamp(parent, at, tone, b, bright)
	Kit.prop(parent, `lamp {b[1]}{if bright then "+" else ""}:{Kit.hex(tone, b[3], b[4])}`, CFrame.new(at), 1, 1, function(g, cf)
		local bulb = LAMPS[b[1]](g, cf.Position, tone, b)
		if bright then
			Kit.glow(bulb, tone, 30, 1.2)
		end
	end)
end

-- behind the pet on its stage; cf stands on the stage's back edge and looks at the path
local BACKS = {}
function BACKS.log(g, cf, b, tone)
	for side = -1, 1, 2 do
		rod(g, cf * v(side * 9, -1, 0), cf * v(side * 7.4, 17, 0), 2.2, b[3], b[2], GHOST)
		for i = 0, 5 do
			local t = i / 5
			part(
				g,
				"Round",
				v(6.4 - i * 0.3, 4.6, 5),
				cf * CFrame.new(side * (8.6 - t * 8), 15 + math.sin(t * 1.5) * 5.4, 0.4),
				b[4]:Lerp(if i % 2 == 0 then WHITE else BLACK, 0.1),
				M.LeafyGrass,
				GHOST
			)
			part(g, "Ball", v(1.1, 1.1, 1.1), cf * CFrame.new(side * (7.6 - t * 7.4), 13 + math.sin(t * 1.5) * 5, -2.2), tone, M.Neon, GHOST)
		end
	end
end
function BACKS.stone(g, cf, b, tone)
	for i = -2, 2 do
		local tall = 21 - math.abs(i) * 4.2
		local at = cf * CFrame.new(i * 5.2, 0, math.abs(i) * -0.9) * CFrame.Angles(0, -i * 0.12, 0)
		part(g, "Block", v(4.2, tall, 2.6), at * CFrame.new(0, tall / 2, 0), b[3]:Lerp(if i % 2 == 0 then WHITE else BLACK, 0.1), b[2], GHOST)
		Kit.triangle(g, at * CFrame.new(0, tall, 0), 4.2, 2.6, 2.6, b[3]:Lerp(WHITE, 0.2), b[2], GHOST)
		for k = 0, 2 do
			part(g, "Block", v(if k % 2 == 0 then 2.2 else 1, 0.7, 0.4), at * CFrame.new(0, tall * (0.4 + k * 0.18), -1.3), b[4], M.Neon, GHOST)
		end
	end
end
function BACKS.castle(g, cf, b, tone)
	part(g, "Block", v(18, 12, 2.4), cf * CFrame.new(0, 6, 0.4), b[3], b[2], GHOST)
	for i = -4, 4, 2 do
		part(g, "Block", v(2.2, 2, 2.6), cf * CFrame.new(i * 1.9, 13, 0.4), b[3]:Lerp(WHITE, 0.1), b[2], GHOST)
	end
	for side = -1, 1, 2 do
		part(g, "Cylinder", v(19, 5, 5), cf * CFrame.new(side * 9.6, 9.5, 0.4) * UP, b[3]:Lerp(BLACK, 0.1), b[2], GHOST)
		for k = 0, 3 do -- a pointed roof
			part(g, "Cylinder", v(1.9, 6.4 - k * 1.6, 6.4 - k * 1.6), cf * CFrame.new(side * 9.6, 19.9 + k * 1.8, 0.4) * UP, b[4]:Lerp(BLACK, 0.12 + k * 0.03), M.Slate, OFF)
		end
		turn(
			g,
			cf * CFrame.new(side * 9.6, 18.8, 0.4),
			{ { 2.2, 0, 0.6 }, { 3.6, 0, 0.7 }, { 3.6, 0.3, 1.2 }, { 2.7, 2 }, { 1.7, 4.4 }, { 0.8, 7.2 }, { 0.16, 9.4 }, { 0.4, 9.6 }, { 0.4, 10 }, { 0, 10.3 } },
			b[4]:Lerp(BLACK, 0.12),
			M.SmoothPlastic,
			16
		)
		part(g, "Block", v(1.2, 2.6, 0.4), cf * CFrame.new(side * 9.6, 13, -2.2), tone, M.Neon, GHOST)
		part(g, "Block", v(3.4, 8.4, 0.3), cf * CFrame.new(side * 4.4, 6.4, -1.3), b[4], M.Fabric, GHOST)
	end
	Kit.star(g, cf * CFrame.new(0, 7.4, -1), 2.8, 0.5, tone, M.Neon, GHOST)
end
function BACKS.crystal(g, cf, b, tone)
	for i = -4, 4 do
		local tall, even = 22 - math.abs(i) * 3, i % 2 == 0
		Scenery.shard(
			g,
			cf * CFrame.new(i * 2.2, 0, math.abs(i) * -0.5) * CFrame.Angles(0, i, -i * 0.13),
			3 - math.abs(i) * 0.28,
			tall,
			if even then b[3]:Lerp(WHITE, 0.1) else b[4],
			if even then M.Glass else M.Neon
		)
	end
end
function BACKS.candy(g, cf, b, tone)
	for side = -1, 1, 2 do -- two canes make a heart
		local last = cf * v(side * 0.2, 1, 0)
		for i = 1, 13 do
			local t = i / 13 * math.pi -- half a heart, from its foot to the dip in the middle
			local next = cf * v(side * 10.4 * math.sin(t) ^ 3, 10.4 - 7.4 * math.cos(t) - 3.2 * math.cos(2 * t) - 1.3 * math.cos(3 * t), 0)
			rod(g, last, next, 1.9, if i % 2 == 0 then WHITE else b[4], nil, GHOST)
			last = next
		end
	end
	for i = 0, 6 do
		part(g, "Ball", v(1.7, 1.7, 1.7), cf * CFrame.new((i - 3) * 3, 1.2, -0.6), Scenery.SWEETS[i % 5 + 1], nil, GHOST)
	end
	part(g, "Cylinder", v(0.8, 7, 7), cf * CFrame.new(0, 10, 0.6) * Kit.FACING, b[4]:Lerp(WHITE, 0.55), nil, GHOST)
	part(g, "Cylinder", v(0.9, 4.6, 4.6), cf * CFrame.new(0, 10, 0.5) * Kit.FACING, tone, M.Neon, GHOST)
end
function BACKS.metal(g, cf, b, tone)
	for side = -1, 1, 2 do
		part(g, "Block", v(3, 20, 3), cf * CFrame.new(side * 9.4, 10, 0), b[3], b[2], GHOST)
		part(g, "Block", v(3.2, 0.7, 3.2), cf * CFrame.new(side * 9.4, 6, 0), b[4], M.Neon, GHOST)
		part(g, "Block", v(3.2, 0.7, 3.2), cf * CFrame.new(side * 9.4, 14, 0), b[4], M.Neon, GHOST)
		part(g, "Block", v(8, 1.8, 2), cf * CFrame.new(side * 6, 20.4, 0) * CFrame.Angles(0, 0, side * 0.5), b[3]:Lerp(BLACK, 0.2), b[2], GHOST)
	end
	part(g, "Block", v(16.4, 11, 0.8), cf * CFrame.new(0, 11, 0.5), rgb(26, 24, 44), M.Metal, GHOST) -- a big screen
	for i = -3, 3 do
		local tall = 3 + (i * i * 5 % 7)
		part(g, "Block", v(1.5, tall, 0.4), cf * CFrame.new(i * 2.1, 6.4 + tall / 2, 0), if i % 2 == 0 then b[4] else tone, M.Neon, GHOST)
	end
end
function BACKS.torii(g, cf, b, tone)
	for side = -1, 1, 2 do
		rod(g, cf * v(side * 8.6, -1, 0), cf * v(side * 7.8, 17.6, 0), 2, b[3], b[2], GHOST)
		part(g, "Block", v(5, 1.4, 2.8), cf * CFrame.new(side * 9.8, 19, 0) * CFrame.Angles(0, 0, side * 0.2), b[4], nil, GHOST)
		for k = 0, 2 do
			part(g, "Round", v(1.9, 2.3, 1.9), cf * CFrame.new(side * (6 - k * 2.4), 12.6 - k * 0.7, -0.6), if k == 1 then tone else b[3]:Lerp(WHITE, 0.2), M.Neon, GHOST)
		end
	end
	part(g, "Block", v(16.6, 1.4, 2.8), cf * CFrame.new(0, 18.6, 0), b[4], nil, GHOST)
	part(g, "Block", v(18, 1.3, 1.9), cf * CFrame.new(0, 17.2, 0), b[3], b[2], GHOST)
	part(g, "Block", v(16, 1.1, 1.4), cf * CFrame.new(0, 14.4, 0), b[3], b[2], GHOST)
	part(g, "Cylinder", v(0.6, 11, 11), cf * CFrame.new(0, 8, 1.2) * Kit.FACING, tone:Lerp(WHITE, 0.5), M.Neon, GHOST) -- a rising sun
end
function BACKS.toy(g, cf, b, tone)
	for i = 0, 10 do -- a rainbow out of bricks
		local t = (i / 10 - 0.5) * math.pi
		for ring = 0, 2 do
			local r = 10.6 - ring * 1.9
			part(g, "Block", v(3.5 - ring * 0.6, 1.9, 2.2), cf * CFrame.new(math.sin(t) * r, 6 + math.cos(t) * r, 0) * CFrame.Angles(0, 0, -t), Scenery.TOY[(ring * 2 + 1) % 5 + 1], nil, GHOST)
		end
	end
	for side = -1, 1, 2 do
		for k = 0, 2 do
			part(g, "Block", v(6.4, 2.2, 2.2), cf * CFrame.new(side * 8.7, 1 + k * 2.1, 0), Scenery.TOY[(k + (if side > 0 then 1 else 3)) % 5 + 1], nil, GHOST)
		end
	end
end
function BACKS.temple(g, cf, b, tone)
	for i = -1.5, 1.5 do
		part(g, "Cylinder", v(15, 2.2, 2.2), cf * CFrame.new(i * 5.4, 7.5, 0) * UP, b[3], b[2], OFF)
		Dressing.column(g, cf * CFrame.new(i * 5.4, 0.9, 0), 14, 1.1, b[3], b[2], b[4])
		part(g, "Block", v(3, 0.9, 3), cf * CFrame.new(i * 5.4, 15.2, 0), b[3]:Lerp(BLACK, 0.05), b[2], GHOST)
		part(g, "Block", v(3, 1, 3), cf * CFrame.new(i * 5.4, 0.5, 0), b[3]:Lerp(BLACK, 0.08), b[2], GHOST)
	end
	part(g, "Block", v(20.4, 1.7, 3.6), cf * CFrame.new(0, 16.5, 0), b[3], b[2], GHOST)
	part(g, "Block", v(20.8, 0.5, 3.8), cf * CFrame.new(0, 17.5, 0), b[4], M.Metal, GHOST)
	Kit.triangle(g, cf * CFrame.new(0, 17.7, 0), 20.4, 5.2, 3.2, b[3]:Lerp(WHITE, 0.15), b[2], GHOST)
	Kit.star(g, cf * CFrame.new(0, 19.6, -1.7), 1.6, 0.4, tone, M.Neon, GHOST)
end
function BACKS.bone(g, cf, b, tone)
	for side = -1, 1, 2 do
		for k = 0, 2 do -- ribs
			local last = cf * v(side * (10 - k * 1.4), 0, k * 1.6)
			local line = { { last, 1.8 } }
			for i = 1, 6 do
				local t = i / 6
				local next = cf * v(side * (10 - k * 1.4 + math.sin(t * math.pi) * 1.6 - t ^ 2.4 * 7.4), t * (20 - k * 1.5), k * 1.6)
				rod(g, last, next, 1.7 - t * 1.1, b[3]:Lerp(BLACK, k * 0.06), nil, OFF)
				last = next
				table.insert(line, { next, 1.8 - t * 1.3 })
			end
			vine(g, line, b[3]:Lerp(BLACK, k * 0.06), nil, 9)
		end
	end
	part(g, "Round", v(6, 5.4, 4.6), cf * CFrame.new(0, 19, 0.6), b[3], nil, GHOST) -- a skull above it all
	part(g, "Round", v(4, 2.6, 3), cf * CFrame.new(0, 16.8, -0.7), b[3]:Lerp(WHITE, 0.1), nil, GHOST)
	for side = -1, 1, 2 do
		part(g, "Round", v(1.5, 1.7, 1), cf * CFrame.new(side * 1.3, 19.1, -1.5), tone, M.Neon, GHOST)
	end
end
function Dressing.back(g, cf, b, tone)
	BACKS[b[1]](g, cf, b, tone)
end

-- the winding path is paved: slabs, planks or tiles, each a little askew
function Dressing.path(parent, c, b, zone, bend)
	Kit.single(parent, "Path", CFrame.new(c), function(g)
		Dressing.slabs(g, c, b, zone, bend)
	end)
end
function Dressing.slabs(g, c, b, zone, bend)
	local style = b[1]
	local base = b[3]:Lerp(zone.color, 0.35)
	base = base:Lerp(WHITE, math.clamp(0.95 - (base.R + base.G + base.B) / 2.2, 0.12, 0.5)) -- paths shine a little on dark islands
	local mat = if style == "log" then M.WoodPlanks elseif style == "candy" or style == "toy" then M.SmoothPlastic else b[2]
	if style == "crystal" then
		mat = M.Marble
	end
	for k = 0, 27 do
		local z = -86 + k * 6.4
		if math.abs(z) > 17 then
			local x, ahead = bend(z), bend(z + 1) - bend(z)
			local cf = CFrame.new(c.X + x, 0, c.Z + z) * CFrame.Angles(0, math.atan(ahead), 0)
			local tone = base:Lerp(if k % 2 == 0 then WHITE else BLACK, rand(0.03, 0.13))
			if style == "log" then
				for side = -1, 1, 2 do
					part(g, "Block", v(rand(4.2, 5), 0.5, 2.7), cf * CFrame.new(rand(-0.3, 0.3), 0.08, side * 1.55) * CFrame.Angles(0, rand(-0.05, 0.05), 0), tone, mat, GHOST)
				end
			elseif style == "toy" or style == "candy" then
				part(
					g,
					"Block",
					v(4.6, 0.5, 4.6),
					cf * CFrame.new(0, 0.08, 0) * CFrame.Angles(0, if k % 2 == 0 then 0.785 else 0, 0),
					(if style == "toy" then Scenery.TOY else Scenery.SWEETS)[k % 5 + 1]:Lerp(WHITE, 0.3),
					mat,
					GHOST
				)
			else
				for side = -1, 1, 2 do
					local wide = rand(2.6, 4)
					part(
						g,
						"Block",
						v(wide, 0.5, rand(4.6, 5.8)),
						cf * CFrame.new(side * (wide / 2 + 0.2), 0.08, rand(-0.4, 0.4)) * CFrame.Angles(0, rand(-0.06, 0.06), 0),
						tone:Lerp(WHITE, side * 0.05 + 0.05),
						mat,
						if mat == M.Metal then GHOST else Kit.as("flags 2", GHOST)
					)
				end
			end
		end
	end
end

-- wide, flat patches of colour on the open ground, with something growing on their edges
function Dressing.patches(g, c, zone, open, grow)
	local tones = { zone.accent:Lerp(zone.color, 0.62), zone.color:Lerp(WHITE, 0.3), zone.color:Lerp(zone.rock, 0.22) }
	local done = 0
	for _ = 1, 60 do
		if done >= 9 then
			break
		end
		local t, r = rand(0, 6.28), rand(26, 82)
		local at = c + v(math.sin(t) * r, 0, math.cos(t) * r)
		if open(at, 19) then
			done += 1
			local w, d, turn = rand(15, 27), rand(12, 20), rand(0, 3.1)
			local cf = CFrame.new(at.X, 0, at.Z) * CFrame.Angles(0, turn, 0)
			local green = zone.material == M.Grass or zone.material == M.LeafyGrass
			local tone = tones[done % 3 + 1]
			Kit.single(g, "Patch", cf, function(group)
				local props = if green then OFF else Kit.as("smooth", GHOST)
				part(group, "Round", v(w, 0.8, d), cf * CFrame.new(0, -0.12, 0), tone, zone.material, props)
				part(group, "Round", v(w * 0.6, 0.8, d * 0.66), cf * CFrame.new(w * 0.34, -0.14, d * 0.28), tone:Lerp(WHITE, 0.07), zone.material, props)
				if green then -- a carpet of clover and small blossoms
					fine(group, "Round", v(w, 0.5, d), cf, tone:Lerp(BLACK, 0.12), zone.material, `cover {math.floor(w * d / 4.4)} {Kit.hex(zone.accent:Lerp(WHITE, 0.55))}`)
				end
			end)
			for k = 0, 6 do
				local a = k * 0.9 + rand(-0.3, 0.3)
				grow(done * 7 + k, cf * CFrame.new(math.sin(a) * w * rand(0.3, 0.5), 0.15, math.cos(a) * d * rand(0.3, 0.5)) * CFrame.Angles(0, rand(0, 6), 0))
			end
		end
	end
end

return Dressing
