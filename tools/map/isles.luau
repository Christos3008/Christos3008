-- The 36 islands, the two landings, the bridges between them and everything out at sea.
local roblox = require("@lune/roblox")
local Kit = require("./kit")
local Scenery = require("./scenery")
local Dressing = require("./dressing")
local Races = require("./races")
local Ships = require("./ships")
local Instance, CFrame, Vector3, Color3, Enum, UDim2 = roblox.Instance, roblox.CFrame, roblox.Vector3, roblox.Color3, roblox.Enum, roblox.UDim2
local v, rgb = Vector3.new, Color3.fromRGB
local M = Enum.Material
local Config, Landscape, D = Kit.Config, Kit.Landscape, Scenery.D
local part, rod, disc, group, rand, ring = Kit.part, Kit.rod, Kit.disc, Kit.group, Kit.rand, Kit.ring
local UP, GHOST, WHITE = Kit.UP, Kit.GHOST, Kit.WHITE
local fine, turn, vine, OFF = Kit.fine, Kit.turn, Kit.vine, Kit.SKIP
local BLACK = Color3.new()
local Isles = {}

-- the material and colours of what people built on each island: { gate, material, colour, trim }
local WOOD, DARKWOOD = rgb(168, 118, 76), rgb(112, 78, 56)
local GOLD = rgb(255, 204, 82)
local BUILT = {
	{ "log", M.Wood, rgb(150, 104, 70), rgb(116, 190, 92) },
	{ "log", M.Wood, rgb(222, 196, 150), rgb(255, 128, 150) },
	{ "stone", M.Sandstone, rgb(230, 178, 112), rgb(255, 196, 80) },
	{ "log", M.Wood, rgb(122, 92, 78), rgb(236, 246, 255) },
	{ "stone", M.Basalt, rgb(82, 66, 72), rgb(255, 112, 44) },
	{ "log", M.Wood, rgb(108, 84, 74), rgb(170, 255, 90) },
	{ "crystal", M.Glass, rgb(176, 128, 255), rgb(255, 160, 250) },
	{ "candy", M.SmoothPlastic, rgb(255, 250, 240), rgb(255, 96, 150) },
	{ "metal", M.Metal, rgb(96, 112, 150), rgb(255, 226, 80) },
	{ "castle", M.Slate, rgb(94, 80, 118), rgb(255, 138, 44) },
	{ "metal", M.Metal, rgb(52, 48, 84), rgb(0, 236, 255) },
	{ "crystal", M.Glass, rgb(96, 112, 232), rgb(255, 230, 130) },
	{ "torii", M.Wood, rgb(226, 66, 66), rgb(52, 40, 52) },
	{ "bone", M.SmoothPlastic, rgb(238, 226, 200), rgb(120, 190, 80) },
	{ "log", M.Wood, rgb(126, 88, 62), rgb(230, 60, 60) },
	{ "toy", M.SmoothPlastic, rgb(255, 92, 92), rgb(76, 160, 255) },
	{ "metal", M.Metal, rgb(176, 126, 74), rgb(255, 196, 96) },
	{ "log", M.Wood, rgb(156, 104, 64), rgb(250, 150, 60) },
	{ "toy", M.SmoothPlastic, rgb(255, 79, 139), rgb(255, 216, 92) },
	{ "torii", M.Slate, rgb(70, 160, 118), rgb(255, 210, 74) },
	{ "temple", M.Marble, rgb(246, 244, 240), rgb(255, 206, 96) },
	{ "log", M.Wood, rgb(134, 96, 70), rgb(190, 130, 255) },
	{ "metal", M.DiamondPlate, rgb(112, 122, 96), rgb(180, 255, 46) },
	{ "castle", M.Slate, rgb(116, 112, 130), rgb(220, 60, 50) },
	{ "metal", M.Metal, rgb(226, 230, 240), rgb(127, 216, 255) },
	{ "stone", M.Sandstone, rgb(196, 104, 66), rgb(125, 255, 176) },
	{ "toy", M.SmoothPlastic, rgb(120, 220, 200), rgb(255, 95, 168) },
	{ "torii", M.SmoothPlastic, rgb(255, 120, 106), rgb(255, 250, 240) },
	{ "candy", M.SmoothPlastic, rgb(255, 232, 190), rgb(255, 90, 70) },
	{ "log", M.Wood, rgb(116, 88, 68), rgb(255, 184, 74) },
	{ "bone", M.SmoothPlastic, rgb(240, 228, 206), rgb(255, 138, 60) },
	{ "crystal", M.Glass, rgb(110, 62, 190), rgb(200, 110, 255) },
	{ "temple", M.Sandstone, rgb(206, 184, 138), rgb(92, 224, 216) },
	{ "temple", M.Marble, rgb(255, 250, 238), rgb(255, 212, 92) },
	{ "metal", M.Metal, rgb(34, 40, 62), rgb(0, 255, 156) },
	{ "crystal", M.Glass, rgb(130, 190, 255), rgb(255, 200, 240) },
}
Isles.BUILT = BUILT
-- decks: planks everywhere except where people build in stone or metal
local DECK = { temple = M.Marble, metal = M.Metal, castle = M.Slate, crystal = M.Glacier, stone = M.Sandstone }

-- a lantern on a post
function Isles.lamp(g, at, tone, post, height, bright)
	local h = height or 8
	return Kit.prop(g, `lantern{h}{if bright then "b" else ""}:{Kit.hex(tone, post)}`, CFrame.new(at), 1, 1, function(group, cf)
		rod(group, cf * v(0, -1.5, 0), cf * v(0, h, 0), 0.55, post, M.Wood, OFF)
		part(group, "Block", v(2, 0.35, 2), cf * CFrame.new(0, h + 0.1, 0), post, M.Wood, OFF)
		local bulb = part(group, "Block", v(1.3, 1.7, 1.3), cf * CFrame.new(0, h + 1.1, 0), tone, M.Neon, OFF)
		part(group, "Block", v(2.2, 0.4, 2.2), cf * CFrame.new(0, h + 2.1, 0), post, M.Wood, OFF)
		part(group, "Block", v(1.2, 0.4, 1.2), cf * CFrame.new(0, h + 2.4, 0), post, M.Wood, OFF)
		-- cast iron: a foot with mouldings, a slim post, arms and a lantern with a little roof
		if h > 5 then
			turn(
				group,
				cf,
				{ { 0.9, -1 }, { 0.9, 0.3 }, { 0.72, 0.46 }, { 0.62, 0.9 }, { 0.74, 1.02 }, { 0.66, 1.2 }, { 0.36, 1.7 }, { 0.3, 2.4 }, { 0.42, 2.5 }, { 0.42, 2.66 }, { 0.28, 2.8 } },
				post,
				M.Metal,
				10
			)
		end
		turn(group, cf, { { 0.27, if h > 5 then 2.4 else -1.5 }, { 0.2, h - 0.9 }, { 0.36, h - 0.8 }, { 0.36, h - 0.6 }, { 0.2, h - 0.5 }, { 0.22, h - 0.1 } }, post, M.Metal, 9)
		for side = -1, 1, 2 do
			vine(group, { { cf * v(side * 0.2, h - 1.3, 0), 0.14 }, { cf * v(side * 0.86, h - 0.9, 0), 0.14 }, { cf * v(side * 0.8, h - 0.1, 0), 0.12 } }, post, M.Metal, 5)
		end
		turn(group, cf, { { 0.24, h - 0.1 }, { 1.02, h + 0.06 }, { 1.02, h + 0.26 }, { 0.86, h + 0.3 }, { 0, h + 0.3 } }, post, M.Metal, 6)
		turn(group, cf, { { 0, h + 0.28 }, { 0.62, h + 0.28 }, { 0.84, h + 1.86 }, { 0, h + 1.86 } }, tone, M.Neon, 6)
		for i = 0, 5 do
			local t = i / 6 * math.pi * 2
			vine(group, { { cf * v(math.cos(t) * 0.7, h + 0.26, math.sin(t) * 0.7), 0.13 }, { cf * v(math.cos(t) * 0.93, h + 1.9, math.sin(t) * 0.93), 0.13 } }, post, M.Metal, 4)
		end
		turn(group, cf, {
			{ 0, h + 1.8, 0.7 },
			{ 1.24, h + 1.8, 0.8 },
			{ 1.24, h + 1.98, 1.25 },
			{ 0.9, h + 2.2 },
			{ 0.42, h + 2.66 },
			{ 0.34, h + 2.96 },
			{ 0.46, h + 3.02 },
			{ 0.16, h + 3.2 },
			{ 0.2, h + 3.4 },
			{ 0, h + 3.6 },
		}, post, M.Metal, 6)
		if bright then
			Kit.glow(bulb, tone, 20, 0.9)
		end
	end)
end

-- an arched bridge: planks, rope rails, posts down to the sea floor and lanterns
function Isles.bridge(home, from, to, width, built, tone)
	local length = (to - from).Magnitude
	local flat = CFrame.lookAt(from, to)
	local rise = math.min(3.2, length * 0.036)
	local function level(t)
		return 0.25 + math.sin(math.clamp(t, 0, 1) * math.pi) * rise
	end
	local stone = DECK[built[1]]
	local deck = if stone then built[3] else built[3]:Lerp(WOOD, 0.45)
	local g, lamps = home, {}
	local n = math.max(4, math.floor(length / (if stone then 5.2 else 3.1)))
	Kit.single(home, "Bridge", flat, function(group)
		g = group
		for i = 0, n - 1 do
			local t = (i + 0.5) / n
			local slope = (level(t + 0.02) - level(t - 0.02)) / (0.04 * length)
			part(
				g,
				"Block",
				v(width + (if stone then 0 else rand(-0.6, 0.6)), 0.7, length / n * (if stone then 1.01 else 0.94)),
				flat * CFrame.new(0, level(t) - 0.35, -t * length) * CFrame.Angles(math.atan(slope), 0, 0),
				deck:Lerp(if i % 2 == 0 then BLACK else WHITE, rand(0.02, 0.1)),
				stone or M.WoodPlanks
			)
		end
		local bents = math.max(2, math.floor(length / 11))
		local rope = if stone then built[4] else rgb(236, 214, 168)
		for side = -1, 1, 2 do
			local last
			for i = 0, bents do
				local t = 0.02 + i / bents * 0.96
				local foot = (flat * CFrame.new(side * (width / 2 + 0.2), 0, -t * length)).Position
				local head = foot + v(0, level(t) + 3.4, 0)
				rod(g, foot - v(0, if i == 0 or i == bents then 3 else 16, 0), head, 0.95, built[3]:Lerp(BLACK, 0.25), if stone then built[2] else M.Wood, Kit.SOFT)
				part(g, "Round", v(1.5, 1.1, 1.5), CFrame.new(head), if stone then built[4] else built[3], if stone then M.Neon else M.Wood, if stone then GHOST else OFF)
				for _, y in { 0.35, 1.55 } do -- the ropes are wound around the posts
					turn(g, CFrame.new(head - v(0, y, 0)), { { 0.46, -0.24 }, { 0.62, -0.2 }, { 0.56, -0.08 }, { 0.64, 0 }, { 0.56, 0.08 }, { 0.62, 0.2 }, { 0.46, 0.24 } }, rope, M.Fabric, 10)
				end
				if last then
					local dip = (last + head) / 2 - v(0, 1.1, 0)
					Kit.limb(g, { { last - v(0, 0.3, 0), 0.32 }, { dip, 0.32 }, { head - v(0, 0.3, 0), 0.32 } }, rope, M.Fabric, GHOST, 6)
					local low = v(0, 1.5, 0)
					vine(g, { { last - low, 0.24 }, { dip - low * 0.9, 0.24 }, { head - low, 0.24 } }, rope, M.Fabric, 6)
				end
				last = head
				if i == math.floor(bents / 2) or bents < 4 and i == 0 then
					table.insert(lamps, head - v(0, 2.4, 0))
				end
			end
		end
		for i = 0, 5 do -- long beams under the deck
			local a, b = i / 6, (i + 1) / 6
			for side = -1, 1, 2 do
				Kit.beam(
					g,
					(flat * CFrame.new(side * width * 0.36, level(a) - 1.2, -a * length)).Position,
					(flat * CFrame.new(side * width * 0.36, level(b) - 1.2, -b * length)).Position,
					1,
					1.1,
					built[3]:Lerp(BLACK, 0.35),
					if stone then built[2] else M.Wood,
					Kit.SOFT
				)
			end
		end
	end)
	for _, at in lamps do
		Isles.lamp(home, at, tone, built[3]:Lerp(BLACK, 0.3), 3.2)
	end
	return level
end

-- The gate of an island. Eight ways to build one, all with the same opening and sign.
local GATES = {}
function Isles.eaves(g, cf, half, depth, color) -- the curved roof of a torii
	local text = {}
	for i = 0, 10 do
		local x = -half + i * half / 5
		table.insert(text, { v(x * 0.965, math.abs(x / half) ^ 2.4 * 1.7, 0) })
	end
	for i = 10, 0, -1 do
		local x = -half + i * half / 5
		table.insert(text, { v(x, 1.35 + math.abs(x / half) ^ 2.4 * 2.1, 0) })
	end
	fine(g, "Block", v(half * 2, 2, depth), cf, color, nil, `cut 0.14 {Kit.path(text)}`)
end
local W = 12.6 -- half the distance between the posts
function GATES.log(g, cf, b, tone)
	for side = -1, 1, 2 do
		rod(g, (cf * CFrame.new(side * W, -9, 0)).Position, (cf * CFrame.new(side * W * 1.02, 18, 0)).Position, 2.4, b[3], b[2])
		rod(g, (cf * CFrame.new(side * (W + 2.2), -9, 0)).Position, (cf * CFrame.new(side * (W + 1.4), 13, 0)).Position, 1.5, b[3]:Lerp(BLACK, 0.12), b[2])
		for _, y in { 4, 12.6 } do
			part(g, "Cylinder", v(0.9, 2.9, 2.9), cf * CFrame.new(side * W, y, 0) * UP, rgb(236, 214, 168), M.Fabric, GHOST)
		end
		rod(g, (cf * CFrame.new(side * W, 12.5, 0)).Position, (cf * CFrame.new(side * (W - 4.6), 17, 0)).Position, 0.9, b[3]:Lerp(BLACK, 0.12), b[2], GHOST)
		for i = 0, 2 do -- something growing on top
			part(
				g,
				"Round",
				v(3.6 - i * 0.5, 2.4, 3.4 - i * 0.5),
				cf * CFrame.new(side * (W + 0.6 - i * 1.7), 19 + i * 0.5, i % 2 * 0.8 - 0.4),
				b[4]:Lerp(WHITE, i * 0.1),
				M.LeafyGrass,
				Kit.as("leaf 0.9", GHOST)
			)
		end
		for i = 0, 6 do -- and down the posts
			local t = i * 1.9
			fine(g, "Round", v(1.5, 1.2, 1.5), cf * CFrame.new(side * W + math.cos(t) * 1.1, 16.4 - i * 1.7, math.sin(t) * 1.1 - 0.3), b[4]:Lerp(BLACK, i * 0.04), M.LeafyGrass, "leaf 0.6")
		end
		vine(g, { { cf * v(side * (W - 3.4), 17, 0), 0.16 }, { cf * v(side * (W - 3.4), 15.2, -0.4), 0.14 } }, rgb(236, 214, 168), M.Fabric, 5)
		turn(g, cf * CFrame.new(side * (W - 3.4), 12.9, -0.4), { { 0, 0 }, { 0.62, 0.1 }, { 0.9, 1 }, { 0.7, 1.9 }, { 0, 2 } }, tone, M.Neon, 8)
		turn(g, cf * CFrame.new(side * (W - 3.4), 12.9, -0.4), { { 1.05, 1.84 }, { 1.05, 2 }, { 0.3, 2.5 }, { 0, 2.6 } }, b[3]:Lerp(BLACK, 0.3), M.Wood, 8)
	end
	rod(g, (cf * CFrame.new(-W - 3, 17.6, 0)).Position, (cf * CFrame.new(W + 3, 17.6, 0)).Position, 1.9, b[3]:Lerp(WHITE, 0.08), b[2], GHOST)
	for x = -1, 1, 2 do -- rope around the crossing of post and beam
		for i = 0, 3 do
			turn(g, cf * CFrame.new(x * W * 1.02 + (i - 1.5) * 0.34, 17.6, 0) * CFrame.Angles(0, 0, math.pi / 2), { { 0.9, -0.17 }, { 1.12, 0 }, { 0.9, 0.17 } }, rgb(236, 214, 168), M.Fabric, 12)
		end
	end
	return 13.6
end
function GATES.stone(g, cf, b, tone)
	for side = -1, 1, 2 do
		for i = 0, 5 do
			local w = 5 - i * 0.28
			part(g, "Block", v(w, 3.5, w), cf * CFrame.new(side * W, -4 + i * 3.4, 0) * CFrame.Angles(0, rand(-0.09, 0.09), 0), b[3]:Lerp(if i % 2 == 0 then WHITE else BLACK, rand(0.03, 0.12)), b[2])
		end
		part(g, "Block", v(1, 6, 0.4), cf * CFrame.new(side * W, 7, -2.2), b[4], M.Neon, GHOST)
		part(g, "Block", v(5.6, 1.4, 5.6), cf * CFrame.new(side * W, 16.4, 0), b[3]:Lerp(BLACK, 0.15), b[2])
		part(g, "Block", v(2.6, 2.6, 2.6), cf * CFrame.new(side * W, 19, 0) * CFrame.Angles(0.6, 0.7, 0.4), b[4], M.Neon, GHOST)
	end
	for i = -4, 4 do -- a real arch, stone by stone
		local t = i / 4 * 0.62
		part(g, "Block", v(3.3, 3.4, 3.6), cf * CFrame.new(math.sin(t) * 21, 21 * math.cos(t) - 2.2, 0) * CFrame.Angles(0, 0, -t), b[3]:Lerp(if i % 2 == 0 then WHITE else BLACK, 0.08), b[2], GHOST)
	end
	return 13.4
end
function GATES.castle(g, cf, b, tone)
	for side = -1, 1, 2 do
		part(g, "Cylinder", v(28, 7.4, 7.4), cf * CFrame.new(side * (W + 1.6), 5, 0) * UP, b[3], b[2], { Form = "bricks 1.7 3 0.22" })
		part(g, "Cylinder", v(1.6, 8.8, 8.8), cf * CFrame.new(side * (W + 1.6), 19.4, 0) * UP, b[3]:Lerp(BLACK, 0.16), b[2])
		for i = 0, 7 do
			local t = i / 8 * math.pi * 2
			part(g, "Block", v(1.9, 2, 1.2), cf * CFrame.new(side * (W + 1.6) + math.sin(t) * 3.7, 21, math.cos(t) * 3.7) * CFrame.Angles(0, t, 0), b[3]:Lerp(WHITE, 0.06), b[2], GHOST)
		end
		part(g, "Block", v(1.3, 3, 0.4), cf * CFrame.new(side * (W + 1.6), 12, -3.7), rgb(255, 206, 110), M.Neon, GHOST)
		part(g, "Block", v(3, 8, 0.3), cf * CFrame.new(side * (W + 1.6), 4.6, -4.5), b[4], M.Fabric, GHOST)
		Kit.triangle(g, cf * CFrame.new(side * (W + 1.6), 0.6, -4.5) * CFrame.Angles(0, 0, math.pi), 3, 2.2, 0.3, b[4], M.Fabric, GHOST)
	end
	part(g, "Block", v(19, 4, 3.4), cf * CFrame.new(0, 18, 0), b[3]:Lerp(BLACK, 0.08), b[2], Kit.as("bricks 1.3 2.7 0.2", GHOST))
	for i = -3, 3 do
		part(g, "Block", v(1.7, 1.8, 3.4), cf * CFrame.new(i * 2.7, 20.9, 0), b[3], b[2], GHOST)
	end
	return 13.6
end
function GATES.crystal(g, cf, b, tone)
	for side = -1, 1, 2 do
		for i, o in { { 0, 0, 19, 3.6, 0.04 }, { 2.6, 1.6, 12, 2.6, 0.22 }, { -1.8, -1.9, 8, 2, -0.24 }, { 3, -2, 7, 1.8, 0.34 } } do
			local base = cf * CFrame.new(side * (W + o[1]), -5, o[2]) * CFrame.Angles(0, i, -side * o[5])
			part(
				g,
				"Block",
				v(o[4], o[3] + 5, o[4]),
				base * CFrame.new(0, (o[3] + 5) / 2, 0),
				if i % 2 == 1 then b[3] else b[4],
				if i % 2 == 1 then M.Glass else M.Neon,
				{ Transparency = if i % 2 == 1 then 0.12 else 0, CanCollide = i == 1, Form = "gem" }
			)
			part(
				g,
				"Block",
				Vector3.one * o[4] * 0.8,
				base * CFrame.new(0, o[3] + 5, 0) * CFrame.Angles(-0.6155, 0, 0) * CFrame.Angles(0, 0, math.pi / 4),
				if i % 2 == 1 then b[3] else b[4],
				if i % 2 == 1 then M.Glass else M.Neon,
				OFF
			)
		end
	end
	for i = -3, 3 do -- a crown of floating shards
		local t = i / 3 * 0.55
		part(
			g,
			"Block",
			v(1.4, 4.2 - math.abs(i) * 0.6, 1.4),
			cf * CFrame.new(math.sin(t) * 22, 22 * math.cos(t), 0) * CFrame.Angles(0, 0.785, -t),
			if i % 2 == 0 then b[4] else b[3],
			M.Neon,
			Kit.as("gem", GHOST)
		)
	end
	return 15
end
function GATES.candy(g, cf, b, tone)
	for side = -1, 1, 2 do
		local last = cf * v(side * W, -6, 0)
		for i = 1, 14 do
			local next
			if i <= 9 then
				next = cf * v(side * W, -6 + i * 2.6, 0)
			else
				local t = (i - 9) / 5 * math.pi * 0.95
				next = cf * v(side * (W - (1 - math.cos(t)) * 2.6), 17.4 + math.sin(t) * 3, 0)
			end
			rod(g, last, next, 2.2, if i % 2 == 0 then b[3] else b[4], nil, { CanCollide = i < 9 })
			last = next
		end
		part(g, "Round", v(7, 4.6, 7), cf * CFrame.new(side * W, -0.4, 0), b[4]:Lerp(WHITE, 0.3), nil, GHOST)
	end
	for i = -5, 5 do
		part(g, "Ball", Vector3.one * 2, cf * CFrame.new(i * 1.75, 16.4 - math.cos(i / 5 * 1.4) * 1.4 + 1.4, 0), Scenery.SWEETS[(i + 5) % 5 + 1], nil, GHOST)
	end
	return 12.4
end
function GATES.metal(g, cf, b, tone)
	for side = -1, 1, 2 do
		part(g, "Block", v(4, 26, 4), cf * CFrame.new(side * W, 5, 0), b[3], b[2])
		part(g, "Block", v(6, 5, 6), cf * CFrame.new(side * W, -1, 0), b[3]:Lerp(BLACK, 0.25), M.DiamondPlate)
		for _, x in { -1.4, 1.4 } do
			part(g, "Block", v(0.35, 14, 4.2), cf * CFrame.new(side * W + x, 9, 0), b[4], M.Neon, GHOST)
		end
		for i = 0, 3 do
			part(g, "Block", v(4.3, 0.5, 4.3), cf * CFrame.new(side * W, 3.4 + i * 4.4, 0), b[3]:Lerp(BLACK, 0.3), M.Metal, GHOST)
		end
		part(g, "Cylinder", v(3, 0.4, 0.4), cf * CFrame.new(side * W, 19.4, 0) * UP, b[3], M.Metal, GHOST)
		part(g, "Ball", Vector3.one * 1.2, cf * CFrame.new(side * W, 21.2, 0), b[4], M.Neon, GHOST)
	end
	for _, y in { 15.4, 17.4 } do
		part(g, "Block", v(W * 2 - 3, 0.8, 1.4), cf * CFrame.new(0, y, 0), b[3]:Lerp(BLACK, 0.12), b[2], GHOST)
	end
	for i = -5, 5 do
		part(g, "Block", v(0.5, 2.6, 0.9), cf * CFrame.new(i * 2, 16.4, 0) * CFrame.Angles(0, 0, if i % 2 == 0 then 0.7 else -0.7), b[3], b[2], GHOST)
	end
	return 11.6
end
function GATES.torii(g, cf, b, tone)
	for side = -1, 1, 2 do
		rod(g, (cf * CFrame.new(side * (W + 0.6), -9, 0)).Position, (cf * CFrame.new(side * (W - 0.6), 17.4, 0)).Position, 2.4, b[3], b[2])
		part(g, "Cylinder", v(2.4, 3.6, 3.6), cf * CFrame.new(side * (W + 0.4), 1, 0) * UP, b[4], M.Slate)
		part(g, "Block", v(6, 1.5, 3.2), cf * CFrame.new(side * (W + 2.2), 20.1, 0) * CFrame.Angles(0, 0, side * 0.2), b[4], nil, OFF) -- the lifted ends of the roof
		part(g, "Round", v(2.4, 3, 2.4), cf * CFrame.new(side * (W - 4.4), 13.6, 0), tone, M.Neon, GHOST)
		part(g, "Cylinder", v(1.2, 0.2, 0.2), cf * CFrame.new(side * (W - 4.4), 15.6, 0) * UP, b[4], nil, GHOST)
	end
	part(g, "Block", v(W * 2 + 2, 1.5, 3.2), cf * CFrame.new(0, 19.6, 0), b[4], nil, OFF)
	Isles.eaves(g, cf * CFrame.new(0, 19, 0), W + 5.4, 3.4, b[4])
	part(g, "Block", v(W * 2 + 3, 1.5, 2.2), cf * CFrame.new(0, 18.2, 0), b[3], b[2], GHOST)
	part(g, "Block", v(W * 2 + 1.6, 1.3, 1.6), cf * CFrame.new(0, 14.8, 0), b[3], b[2], GHOST)
	return 11.6
end
function GATES.toy(g, cf, b, tone)
	for side = -1, 1, 2 do
		for i = 0, 4 do -- a tower of building blocks
			local size = if i == 0 then 5.2 else 4.4
			local c = Scenery.TOY[(i + (if side > 0 then 2 else 0)) % 5 + 1]
			part(g, "Block", v(size, 4.3, size), cf * CFrame.new(side * W, -2 + i * 4.3, 0) * CFrame.Angles(0, (i - 2) * 0.13, 0), c)
			for k = 0, 1 do
				part(
					g,
					"Cylinder",
					v(0.3, 2, 2),
					cf * CFrame.new(side * W, -2 + i * 4.3, 0) * CFrame.Angles(0, (i - 2) * 0.13 + k * math.pi, 0) * CFrame.new(0, 0, -size / 2) * Kit.FACING,
					c:Lerp(WHITE, 0.55),
					nil,
					GHOST
				)
			end
		end
		Kit.triangle(g, cf * CFrame.new(side * W, 17.4, 0), 5, 4, 4.4, b[4])
	end
	for i = -5, 5 do -- a string of flags
		local y = 17 - math.cos(i / 5 * 1.5) * 2
		Kit.triangle(g, cf * CFrame.new(i * 1.9, y + 1, 0) * CFrame.Angles(0, 0, math.pi), 1.7, 2.3, 0.2, Scenery.TOY[(i + 5) % 5 + 1], nil, GHOST)
	end
	return 11.4
end
function GATES.temple(g, cf, b, tone)
	for side = -1, 1, 2 do
		for _, z in { -2.2, 2.2 } do
			part(g, "Cylinder", v(24, 2.9, 2.9), cf * CFrame.new(side * W, 4, z) * UP, b[3], b[2], { Form = "off" })
			Dressing.column(g, cf * CFrame.new(side * W, 1.2, z), 14.8, 1.5, b[3], b[2], b[4])
			for i = 0, 5 do
				local t = i / 6 * math.pi * 2
				part(g, "Cylinder", v(15, 0.55, 0.55), cf * CFrame.new(side * W + math.cos(t) * 1.4, 8, z + math.sin(t) * 1.4) * UP, b[3]:Lerp(WHITE, 0.4), b[2], OFF)
			end
			part(g, "Block", v(3.8, 1.1, 3.8), cf * CFrame.new(side * W, 16.4, z), b[3], b[2], GHOST)
			part(g, "Block", v(4, 1.6, 4), cf * CFrame.new(side * W, 0.6, z), b[3]:Lerp(BLACK, 0.06), b[2])
		end
	end
	part(g, "Block", v(W * 2 + 5, 2, 8.4), cf * CFrame.new(0, 18, 0), b[3], b[2], GHOST)
	part(g, "Block", v(W * 2 + 5.4, 0.5, 8.8), cf * CFrame.new(0, 19.2, 0), b[4], M.Metal, GHOST)
	Kit.triangle(g, cf * CFrame.new(0, 19.4, 0), W * 2 + 5, 6.4, 7.6, b[3]:Lerp(WHITE, 0.1), b[2], GHOST)
	Kit.star(g, cf * CFrame.new(0, 21.8, -3.9), 1.9, 0.5, b[4], M.Neon, GHOST)
	return 13.2
end
function GATES.bone(g, cf, b, tone)
	for side = -1, 1, 2 do -- two great tusks
		local last = cf * v(side * (W + 1), -7, 0)
		local line = { { last, 3.3 } }
		for i = 1, 9 do
			local t = i / 9
			local next = cf * v(side * (W + 1 + math.sin(t * math.pi) * 2.4 - t ^ 3 * 9), -7 + t * 30, 0)
			rod(g, last, next, 3.3 - t * 2.3, b[3]:Lerp(BLACK, 0.03 * (i % 2)), nil, { CanCollide = i < 6, Form = "off" })
			last = next
			table.insert(line, { next, 3.4 - t * 2.7 })
		end
		vine(g, line, b[3], nil, 12)
		for i = 2, 6, 2 do
			turn(
				g,
				CFrame.new(line[i][1]) * CFrame.Angles(0, 0, side * -0.1),
				{ { line[i][2] * 0.46, -0.5 }, { line[i][2] * 0.6, -0.3 }, { line[i][2] * 0.6, 0.3 }, { line[i][2] * 0.46, 0.5 } },
				if i == 4 then b[4] else GOLD,
				M.Metal,
				14
			)
		end
		part(g, "Round", v(7, 3.4, 6), cf * CFrame.new(side * (W + 1), 0.2, 0), rgb(120, 110, 100), M.Slate)
		for i = 0, 2 do
			part(g, "Round", v(3, 1.1, 3), cf * CFrame.new(side * (W + 2.6 - i * 1.4), 2 + i * 3.6, 1.6 - i) * CFrame.Angles(0.3, 0, side * 0.4), b[4], M.LeafyGrass, GHOST)
		end
	end
	rod(g, (cf * CFrame.new(-W, 15.4, 0)).Position, (cf * CFrame.new(W, 15.4, 0)).Position, 1.3, WOOD, M.Wood, GHOST)
	return 11.4
end

-- What people see first: the sign, and the curtain that is gone once the island is unlocked.
local function gate(g, X, z, floor, zone, index)
	local built, pale = BUILT[index], zone.accent:Lerp(WHITE, 0.35)
	local cf = CFrame.new(X, floor, z)
	local signY
	Kit.single(g, "GateWay", cf, function(group)
		signY = GATES[built[1]](group, cf, built, pale)
		for _, y in { -2.5, 2.5 } do
			part(group, "Block", v(19.4, 0.5, 1.2), cf * CFrame.new(0, signY + y, -2.2), built[4], if built[1] == "metal" or built[1] == "crystal" then M.Neon else M.SmoothPlastic, GHOST)
		end
		for side = -1, 1, 2 do
			part(group, "Block", v(0.5, 5.4, 1.2), cf * CFrame.new(side * 9.5, signY, -2.2), built[4], nil, GHOST)
			rod(group, (cf * CFrame.new(side * 7.6, signY + 2.4, -2.2)).Position, (cf * CFrame.new(side * 7.6, signY + 5, -0.6)).Position, 0.25, rgb(70, 60, 70), M.Metal, GHOST)
			for y = -1, 1, 2 do -- bolts at the corners of the sign
				turn(
					group,
					cf * CFrame.new(side * 9.5, signY + y * 2.5, -2.8) * CFrame.Angles(-math.pi / 2, 0, 0),
					{ { 0, 0 }, { 0.5, 0 }, { 0.46, 0.2 }, { 0.24, 0.36 }, { 0, 0.4 } },
					GOLD,
					M.Metal,
					10
				)
			end
		end
	end)
	local board = part(g, "Block", v(18.6, 4.8, 0.9), cf * CFrame.new(0, signY, -2.2), rgb(54, 40, 66):Lerp(built[3], 0.12), M.WoodPlanks, { Name = "Arch", CanCollide = false })
	Kit.text(Kit.surface(board, Enum.NormalId.Front), { Name = "Label", Size = UDim2.fromScale(0.94, 0.8), Position = UDim2.fromScale(0.03, 0.1), Text = zone.name, TextColor3 = pale })
	if index > 1 then
		part(g, "Block", v(W * 2 - 2.6, 9.6, 0.5), cf * CFrame.new(0, 4.8, 0), zone.accent, M.ForceField, { Name = "Gate", CastShadow = false, Transparency = 0.2 })
	end
end

-- a round stage with a halo behind it; the game shows the island's best pet on it
local function stage(g, i, zone)
	local e, built = Config.stagePosition(i), BUILT[i]
	local pale = zone.accent:Lerp(WHITE, 0.35)
	local home = CFrame.lookAt(e, v(Config.zoneCenter(i).X, 0, Config.zoneCenter(i).Z))
	local base = group("Stage", g)
	Kit.single(base, "Stand", CFrame.new(e), function(stand)
		local rock = zone.rock:Lerp(WHITE, 0.4)
		disc(stand, e, 15, 0.7, 2.4, zone.rock:Lerp(BLACK, 0.1), M.Slate, { Form = "bricks 1.15 3.4 0.25" })
		disc(stand, e, 13.6, 1.05, 1.4, zone.accent, M.Neon, GHOST)
		disc(stand, e, 13.1, 1.6, 2, rock, M.Marble, { Form = "off" })
		disc(stand, e, 10.4, 2.5, 1.6, rock:Lerp(WHITE, 0.25), M.Marble, { Form = "off" })
		turn(stand, CFrame.new(e.X, 0, e.Z), { { 12.8, 0.6 }, { 12.8, 1.3 }, { 13.2, 1.42 }, { 13.2, 1.62 }, { 13, 1.7, 1.1 }, { 9.8, 1.7 } }, rock, M.SmoothPlastic, 56)
		turn(stand, CFrame.new(e.X, 0, e.Z), { { 10.1, 1.6 }, { 10.1, 2.2 }, { 10.5, 2.32 }, { 10.5, 2.5 }, { 10.3, 2.58, 1.1 }, { 0, 2.58 } }, rock:Lerp(WHITE, 0.25), M.SmoothPlastic, 52)
		for k = 0, 23 do -- tiles set into the step
			local t = k / 24 * math.pi * 2
			fine(
				stand,
				"Block",
				v(2.7, 0.3, 1.9),
				CFrame.new(e.X, 1.66, e.Z) * CFrame.Angles(0, t, 0) * CFrame.new(0, 0, 11.7),
				if k % 2 == 0 then built[4]:Lerp(WHITE, 0.2) else rock:Lerp(BLACK, 0.12),
				nil,
				"smooth"
			)
		end
		disc(stand, e, 7.6, 2.75, 0.6, built[4], M.SmoothPlastic, GHOST)
		disc(stand, e, 6.8, 2.9, 0.6, zone.accent:Lerp(WHITE, 0.2), M.Neon, GHOST)
		Dressing.back(stand, home * CFrame.new(0, 1.4, 7.4), built, pale)
		for k = 0, 3 do -- fire bowls
			local side, front = if k % 2 == 0 then 1 else -1, if k < 2 then 1 else -1
			local at = home * CFrame.new(side * (if front > 0 then 11.4 else 11.2), 1.6, if front > 0 then -5.6 else 4.4)
			part(stand, "Cylinder", v(3.4, 1.4, 1.4), at * CFrame.new(0, 1.7, 0) * UP, built[3], built[2], OFF)
			turn(stand, at, {
				{ 1.3, 0 },
				{ 1.3, 0.3 },
				{ 0.8, 0.7 },
				{ 0.46, 1.4 },
				{ 0.62, 1.9 },
				{ 0.46, 2.3 },
				{ 0.7, 2.9 },
				{ 1.5, 3.3 },
				{ 1.86, 4 },
				{ 1.96, 4.4 },
				{ 1.7, 4.4 },
				{ 1.4, 4, 0.7 },
				{ 0, 3.8, 0.6 },
			}, built[3]:Lerp(BLACK, 0.12), M.Metal, 16)
			turn(stand, at, { { 1.9, 3.94 }, { 2.04, 4.02 }, { 2.04, 4.24 }, { 1.9, 4.3 } }, GOLD, M.Metal, 16)
			part(stand, "Round", v(3.4, 1.8, 3.4), at * CFrame.new(0, 3.9, 0), built[3]:Lerp(BLACK, 0.12), M.Slate, OFF)
			local flame = part(stand, "Round", v(2.2, 2.6, 2.2), at * CFrame.new(0, 5.1, 0), pale, M.Neon, Kit.as("flame", GHOST))
			if front > 0 then
				Kit.glow(flame, zone.accent, 18, 0.8)
			end
		end
	end)
	local tag = Kit.anchor(base, e + v(0, 26.5, 0), "Tag")
	Kit.text(Kit.billboard(tag, v(22, 6.4, 0), Vector3.zero, 220), { Name = "Label", Size = UDim2.fromScale(1, 1), Text = `{zone.name} pets`, TextColor3 = pale })
end

function Isles.stone(g, cf, s, tone, soft)
	Kit.prop(g, `{if soft then "pebble" else "stone"}:{Kit.hex(tone)}`, cf, s, 4, function(group, at, size)
		part(group, "Round", v(1.1, 0.68, 0.94) * size, at, tone, M.Slate, if soft then GHOST else nil)
	end)
end
local function searock(g, at, s, tone) -- a rock with its feet in the water
	if Races.crosses(at, 16 + 9 * s) then
		return
	end
	Kit.prop(g, `searock:{Kit.hex(tone)}`, CFrame.new(at.X, -5, at.Z) * CFrame.Angles(0, rand(0, 6), 0), s, 3, function(group, cf, size)
		part(group, "Round", v(9, 11, 8) * size, cf * CFrame.Angles(0.2, 0, 0.15), tone, M.Slate)
		part(group, "Round", v(6, 6.4, 6) * size, cf * CFrame.new(4.6 * size, 0.4 * size, 1.6 * size) * CFrame.Angles(0.1, 1, 0.3), tone:Lerp(WHITE, 0.1), M.Slate)
		fine(group, "Round", v(3.4, 3.2, 3) * size, cf * CFrame.new(-4.2 * size, 0.2 * size, 2.4 * size), tone:Lerp(BLACK, 0.1), M.Slate, "-")
		fine(group, "Round", v(4.4, 1, 4) * size, cf * CFrame.new(-0.6 * size, 5.1 * size, 0.2 * size) * CFrame.Angles(0.2, 0, 0.15), rgb(116, 168, 92), M.LeafyGrass, "leaf 0.8")
	end)
	disc(g, v(at.X + 1.4 * s, 0, at.Z), 7.4 * s, -3.86, 0.12, rgb(255, 255, 255), nil, { CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false, Transparency = 0.62 })
end

local function plant(g, entry, at, s, zone)
	local kind = entry[1]
	D[kind](g, at, s, entry[2] or zone.accent, entry[3] or zone.color:Lerp(zone.rock, 0.3), zone.rock)
end

local function islands(map)
	local zones = group("Zones", map)
	for i, zone in Config.Zones do
		Kit.reseed(7001 + i * 977)
		local g = group(`Zone{i}`, zones)
		local detail = group("Detail", g) -- hidden while the player is far away
		local c, R = Config.zoneCenter(i), Config.ZONE_RADIUS
		local X, world, built = c.X, Config.worldOf(i), BUILT[i]
		local theme, wild = Scenery.THEMES[i], Scenery.WILD[i]
		local pale = zone.accent:Lerp(WHITE, 0.35)
		local e, pond, flow = Config.stagePosition(i), Config.pondPosition(i), Landscape.RIVER
		local home = Landscape.Islands[world * 100 + (i - 1) % Config.PER_WORLD + 1]

		local prevEdge = if i == 1 then v(0, 0, 118) elseif i % Config.PER_WORLD == 1 then Config.arrivalCenter(world) + v(0, 0, 45) else Config.zoneCenter(i - 1) + v(0, 0, R - 12)
		local edge = c - v(0, 0, R - 12)
		local level = Isles.bridge(g, prevEdge, edge, 18, built, pale)
		local gateZ = c.Z - R - 3
		gate(g, X, gateZ, level((gateZ - prevEdge.Z) / (edge.Z - prevEdge.Z)), zone, i)
		stage(g, i, zone)

		-- the path: lanterns, and pebbles along the edge
		for k = -3, 3 do
			local z = c.Z + k * 22 + 6
			local wave = 6 * math.sin((z - c.Z) * 0.05)
			for side = -1, 1, 2 do
				if (k + (side + 1) / 2) % 2 == 0 and math.abs(k) > 0 then
					Dressing.lamp(detail, v(X + wave + side * 9.4, 0, z), pale, built, k == 1 or k == -1)
				end
			end
		end
		for k = 0, 21 do
			local z = c.Z - 74 + k * 7 + rand(-1, 1)
			local side = if k % 2 == 0 then 1 else -1
			if math.abs(z - c.Z) > 19 then
				Isles.stone(detail, CFrame.new(X + 6 * math.sin((z - c.Z) * 0.05) + side * rand(6.6, 7.8), 0.1, z) * CFrame.Angles(0, rand(0, 6), 0), rand(1.3, 2.3), zone.rock:Lerp(WHITE, 0.32), true)
			end
		end
		Kit.prop(detail, `ring:{Kit.hex(zone.rock, zone.accent)}`, CFrame.new(c), 1, 1, function(group, cf)
			for k = 0, 11 do -- a ring of stones where giants land
				local at = cf * CFrame.Angles(0, k / 12 * math.pi * 2, 0) * CFrame.new(0, 0, 15.6)
				part(group, "Block", v(3.6, 0.7, 2.2), at, zone.rock:Lerp(WHITE, 0.3 + k % 2 * 0.1), M.Slate, GHOST)
				if k % 3 == 0 then
					part(group, "Block", v(1.6, 0.8, 0.8), at * CFrame.new(0, 0.1, 0), zone.accent, M.Neon, GHOST)
				end
			end
			for k = 0, 47 do -- and a fine circle of cobbles
				fine(group, "Block", v(1.5, 0.5, 0.9), cf * CFrame.Angles(0, (k + 0.5) / 48 * math.pi * 2, 0) * CFrame.new(0, -0.1, 13.4), zone.rock:Lerp(WHITE, 0.2 + k % 3 * 0.1), M.Slate, "-")
			end
		end)

		-- coloured water where the island asks for it
		if zone.water and not home.hot then
			local tint = { CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false, Transparency = 0.38 }
			disc(g, pond, Config.POND_RADIUS - 1.6, -3.7, 0.3, zone.water, M.Neon, tint)
			for k = 0, 3 do
				local at = pond + flow * (17 + k * 9)
				part(
					g,
					"Block",
					v(9.4, 0.28, 9.4),
					CFrame.lookAt(v(at.X, -3.86, at.Z), v(at.X, -3.86, at.Z) + flow),
					zone.water,
					M.Neon,
					{ CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false, Transparency = 0.4 + k * 0.14 }
				)
			end
		end
		for k = 0, 11 do -- stones around the pond, open towards the river
			local t = k / 12 * math.pi * 2
			local way = v(math.cos(t), 0, math.sin(t))
			if way:Dot(flow) < 0.78 then
				local at = pond + way * (Config.POND_RADIUS + 1.4)
				Isles.stone(g, CFrame.new(at.X, -0.7, at.Z) * CFrame.Angles(0, t, 0), rand(3, 4.8), zone.rock:Lerp(WHITE, 0.2))
			end
		end
		if i <= 2 or i == 6 or i == 13 or i == 14 or i == 22 then
			for k = 0, 5 do
				D.lily(detail, CFrame.new(pond + v(math.cos(k * 1.9) * (3 + k * 1.4), -3.85, math.sin(k * 1.9) * (3 + k * 1.4))) * CFrame.Angles(0, k, 0), rand(1, 1.5))
			end
		end

		local function clear(at, gap)
			local dx = at.X - X
			local off = v(at.X - c.X, 0, at.Z - c.Z)
			local along = off:Dot(flow)
			local across = (off - flow * along).Magnitude
			return (v(at.X, 0, at.Z) - e).Magnitude > gap + 10 and math.abs(dx) > gap and (v(at.X, 0, at.Z) - pond).Magnitude > Config.POND_RADIUS + 6 and not (along > 60 and across < 13)
		end
		local green = if i == 1 then rgb(74, 164, 84) elseif i == 6 then rgb(74, 128, 98) else zone.accent
		local second = if i == 1 then rgb(146, 212, 104) else zone.color:Lerp(zone.rock, 0.3)

		-- a landmark on the best hilltop of each side
		for side = -1, 1, 2 do
			local best, ground = -math.huge, nil
			for _ = 1, 40 do
				local at = v(X + side * rand(96, 140), 0, c.Z + rand(-46, 46))
				local spot = clear(at, 30) and Kit.grounded(at)
				local steep = spot and Kit.steep(at)
				if spot and steep < 5 then
					local score = spot.Y * 0.6 - steep * 3 - math.abs(at.Z - c.Z) * 0.1
					if score > best then
						best, ground = score, spot
					end
				end
			end
			if ground then
				D[Scenery.LANDMARKS[i]](g, CFrame.lookAt(ground, v(c.X, ground.Y, c.Z)), if side > 0 then 2.9 else 2.4, green, second, zone.rock)
			end
		end
		-- the island's own scenery around the clearing
		local ringCount = if world == 1 then 30 else 26
		for k = 0, ringCount - 1 do
			local t = k / ringCount * math.pi * 2 + rand(-0.07, 0.07)
			local r = rand(R - 13, R + 2)
			local at = c + v(math.sin(t) * r, 0, math.cos(t) * r)
			local ground = clear(at, 17) and Kit.grounded(at)
			if ground and ground.Y > -1 then
				local kind = theme[math.floor(rand(1, 5.999))]
				D[kind](g, CFrame.new(ground) * CFrame.Angles(0, rand(0, 6), 0), rand(1.05, 1.75), if kind == "mushroom" then zone.accent else green, second, zone.rock)
			end
		end
		-- forests, rocks or towers on the mountains
		local placed, spots = 0, {}
		for _ = 1, 260 do
			if placed >= 46 then
				break
			end
			local at = v(X + (if rand(0, 1) < 0.5 then -1 else 1) * rand(88, 206), 0, c.Z + rand(-90, 90))
			local ground = clear(at, 17) and Kit.grounded(at)
			if ground and ground.Y > 0.4 and Kit.steep(at) < 8.5 then
				local s = rand(1.05, 1.9)
				local crowded = false
				for _, other in spots do
					if (other - at).Magnitude < 9.5 then
						crowded = true
						break
					end
				end
				if not crowded then
					placed += 1
					table.insert(spots, at)
					plant(g, wild[math.floor(rand(1, #wild + 0.999))], CFrame.new(ground) * CFrame.Angles(0, rand(0, 6), 0), s, zone)
				end
			end
		end
		-- the paved path, and patches of colour on the open ground
		Dressing.path(detail, c, built, zone, function(z)
			return 6 * math.sin(z * 0.05)
		end)
		Dressing.patches(detail, c, zone, function(at, gap)
			return clear(at, gap) and (Kit.grounded(at) or Vector3.zero).Y > -0.6 and Kit.steep(at) < 0.8
		end, function(k, cf)
			Isles.trinket(detail, i, k, cf, rand(0.9, 1.4), zone, pale)
		end)
		-- small things to look at in the middle
		for k = 1, 26 do
			local t, r = rand(0, 6.28), rand(18, R - 14)
			local at = c + v(math.sin(t) * r, 0, math.cos(t) * r)
			local ground = clear(at, 11) and Kit.grounded(at)
			if ground then
				Isles.trinket(detail, i, k, CFrame.new(ground) * CFrame.Angles(0, rand(0, 6), 0), rand(0.8, 1.35), zone, pale)
			end
		end
		-- rocks along the shore
		local rocks = 0
		for _ = 1, 80 do
			local t = rand(0, 6.28)
			local at = c + v(math.sin(t) * rand(100, 225), 0, math.cos(t) * rand(84, 116))
			local height, s = Landscape.land(world, at.X, at.Z)
			local bay = i == 1 and at.Z < 245 and math.abs(at.X) < 175 -- boats come and go there
			if rocks < 9 and s < -5 and s > -24 and height < -5 and math.abs(at.X - X) > 26 and not bay then
				rocks += 1
				searock(g, at, rand(0.6, 1.5), Landscape.Cliffs[i]:Lerp(WHITE, 0.1))
			end
		end
	end
end

-- flowers, sweets, scraps: what lies around on each island
function Isles.trinket(g, i, k, cf, s, zone, pale)
	local SWEETS, TOY, NEONS = Scenery.SWEETS, Scenery.TOY, Scenery.NEONS
	if i == 13 or i == 22 then
		D[if k % 3 == 0 then "tuft" else "flower"](g, cf, s, TOY[k % 5 + 1]:Lerp(WHITE, 0.3))
	elseif i == 16 or i == 19 or i == 28 or i == 29 then -- toys, confetti, paper scraps, sprinkles
		part(g, "Block", v(1.5, 1.5, 1.5) * s, cf * CFrame.new(0, 0.4 * s, 0) * CFrame.Angles(0.5, 0, 0.3), TOY[k % 5 + 1], nil, GHOST)
	elseif i == 34 then
		part(g, "Round", v(4, 1.8, 3.4) * s, cf * CFrame.new(0, 0.4, 0), WHITE, nil, GHOST)
	elseif i == 35 then
		part(g, "Block", v(1.6, 1.6, 1.6) * s, cf * CFrame.new(0, rand(0.6, 4), 0), if k % 2 == 0 then zone.accent else rgb(255, 63, 168), M.Neon, GHOST)
	elseif i == 1 then
		if k % 7 == 0 then
			D.bush(g, cf, s, rgb(84, 172, 88))
		else
			D[if k % 3 == 0 then "tuft" else "flower"](g, cf, s * 1.2, ({ rgb(255, 130, 170), rgb(255, 255, 255), rgb(170, 140, 255), rgb(255, 214, 90) })[k % 4 + 1])
		end
	elseif i == 2 then
		if k % 4 == 0 then -- a starfish
			Kit.star(g, cf * CFrame.new(0, 0.35, 0) * CFrame.Angles(math.pi / 2, 0, 0), 1.3 * s, 0.4, rgb(255, 140, 90), nil, GHOST)
		elseif k % 4 == 1 then -- a shell
			part(g, "Round", v(1.7, 0.9, 1.4) * s, cf * CFrame.new(0, 0.4, 0) * CFrame.Angles(0.3, 0, 0), rgb(255, 214, 220), nil, GHOST)
			part(g, "Round", v(1, 0.7, 0.8) * s, cf * CFrame.new(0.5 * s, 0.6, 0), rgb(255, 170, 190), nil, GHOST)
		else
			D.tuft(g, cf, s, rgb(170, 206, 120))
		end
	elseif i == 8 then
		if k % 3 == 0 then
			part(g, "Round", v(2, 1.7, 2) * s, cf * CFrame.new(0, 0.4 * s, 0), SWEETS[k % 5 + 1], nil, GHOST)
		else
			D.flower(g, cf, s, SWEETS[k % 5 + 1])
		end
	elseif i == 9 and k % 3 > 0 then
		Scenery.cloud(g, cf, 0.42 * s, rgb(232, 240, 252))
	elseif i == 11 then
		part(g, "Block", v(3, 0.2, 3) * s, cf * CFrame.new(0, 0.2, 0), NEONS[k % 4 + 1], M.Neon, GHOST)
		part(g, "Block", v(2.4, 0.3, 2.4) * s, cf * CFrame.new(0, 0.2, 0), rgb(40, 36, 70), M.Metal, GHOST)
	elseif i >= 4 and k % 3 == 0 and i ~= 18 and i ~= 31 then
		Scenery.shard(g, cf * CFrame.new(0, -0.3, 0) * CFrame.Angles(0.2, 0, 0.25), 0.7 * s, 1.6 * s, pale, M.Neon)
	elseif k % 5 == 1 then
		Isles.stone(g, cf * CFrame.new(0, 0.3, 0), 2.2 * s, zone.rock:Lerp(WHITE, 0.32), true)
	else
		D.tuft(g, cf, s * 1.2, zone.accent:Lerp(zone.color, 0.4))
	end
end

-- a portal: a stone ring on steps with a glowing pool standing in it
function Isles.portal(parent, cf, name, color, label)
	local g = group(name, parent)
	local stone = rgb(120, 110, 154)
	local whole = g
	Kit.single(whole, "Ring", cf, function(g)
		disc(g, cf.Position, 11.5, 0.7, 2, stone:Lerp(BLACK, 0.2), M.Slate, { Form = "bricks 1 2.6 0.2" })
		disc(g, cf.Position, 9.6, 1.05, 1.6, stone, M.Slate)
		disc(g, cf.Position, 8, 1.2, 0.6, color, M.Neon, GHOST)
		for i = 0, 17 do
			local t = i / 18 * math.pi * 2
			part(g, "Block", v(2.5, 3.2, 3), cf * CFrame.new(math.cos(t) * 7.7, 8.9 + math.sin(t) * 7.7, 0) * CFrame.Angles(0, 0, t), stone:Lerp(if i % 2 == 0 then BLACK else WHITE, 0.1), M.Slate)
			part(g, "Block", v(0.5, 2.3, 3.3), cf * CFrame.new(math.cos(t) * 6.4, 8.9 + math.sin(t) * 6.4, 0) * CFrame.Angles(0, 0, t), color, M.Neon, GHOST)
			if i % 3 == 0 then
				part(g, "Block", v(0.9, 0.9, 3.4), cf * CFrame.new(math.cos(t) * 8, 8.9 + math.sin(t) * 8, 0) * CFrame.Angles(0, 0, t + 0.785), color:Lerp(WHITE, 0.4), M.Neon, GHOST)
			end
		end
		for side = -1, 1, 2 do
			for i, o in { { 10.6, 0, 7, 1.7 }, { 12.4, 1.2, 4.4, 1.3 }, { 10, 2.2, 3.4, 1.1 } } do
				Scenery.shard(
					g,
					cf * CFrame.new(side * o[1], -0.6, o[2]) * CFrame.Angles(0, i, -side * 0.14 * i),
					o[4],
					o[3],
					if i == 2 then color:Lerp(WHITE, 0.45) else color,
					if i == 2 then M.Neon else M.Glass
				)
			end
		end
		for i = 0, 5 do -- a glowing sign on every third stone, and moss at the foot
			local t = i / 6 * math.pi * 2 + 0.52
			Kit.star(g, cf * CFrame.new(math.cos(t) * 7.7, 8.9 + math.sin(t) * 7.7, -1.5) * CFrame.Angles(0, 0, t), 0.8, 0.3, color:Lerp(WHITE, 0.5), M.Neon, GHOST)
		end
		for side = -1, 1, 2 do
			fine(g, "Round", v(4, 1.8, 3), cf * CFrame.new(side * 8.4, 1.4, 0.6), rgb(108, 150, 104), M.LeafyGrass, "leaf 0.7")
		end
	end)
	part(g, "Cylinder", v(0.5, 12.4, 12.4), cf * CFrame.new(0, 8.9, 0) * Kit.FACING, color, M.ForceField, { Name = "Swirl", CanCollide = false, CanTouch = false, CastShadow = false })
	local pool = part(
		g,
		"Cylinder",
		v(0.3, 12, 12),
		cf * CFrame.new(0, 8.9, 0) * Kit.FACING,
		color:Lerp(WHITE, 0.35),
		M.Neon,
		{ Name = "Pool", CanCollide = false, CanTouch = false, CastShadow = false, Transparency = 0.45 }
	)
	Kit.glow(pool, color, 26, 1.2)
	local sparks = Instance.new("ParticleEmitter")
	sparks.Color = roblox.ColorSequence.new(color:Lerp(WHITE, 0.4))
	sparks.LightEmission = 0.8
	sparks.Size = roblox.NumberSequence.new(0.5, 0)
	sparks.Lifetime = roblox.NumberRange.new(1, 2)
	sparks.Speed = roblox.NumberRange.new(2, 5)
	sparks.SpreadAngle = roblox.Vector2.new(180, 180)
	sparks.Rate = 10
	sparks.Parent = pool
	local tag = Kit.anchor(g, (cf * CFrame.new(0, 21, 0)).Position, "Tag")
	Kit.text(Kit.billboard(tag, v(24, 7, 0), Vector3.zero, 320), { Name = "Label", Size = UDim2.fromScale(1, 1), Text = label, TextColor3 = color:Lerp(WHITE, 0.3) })
	return g
end

local function landings(map) -- where the portals lead
	local arrivals = group("Arrivals", map)
	for world = 2, #Config.Worlds do
		Kit.reseed(4400 + world)
		local def = Config.Worlds[world]
		local c, g = Config.arrivalCenter(world), group(`World{world}`, arrivals)
		local index = (world - 1) * Config.PER_WORLD + 1
		local first, built, glow = Config.Zones[index], BUILT[index], def.color
		Kit.single(g, "Landing", CFrame.new(c), function(g)
			disc(g, c, 27, 0.4, 2.4, first.rock:Lerp(BLACK, 0.1), M.Slate, { Form = "bricks 1.1 3.6 0.25" })
			disc(g, c, 25.6, 0.7, 1.6, first.color:Lerp(WHITE, 0.55), M.Marble)
			ring(c + v(0, 0.35, 0), 20.5, 28, function(cf, i)
				part(g, "Block", v(4.3, 0.9, 6), cf, if i % 2 == 0 then glow:Lerp(WHITE, 0.55) else first.color:Lerp(WHITE, 0.35), M.Marble, GHOST)
			end)
			disc(g, c, 14, 0.95, 0.6, glow, M.Neon, GHOST)
			disc(g, c, 13, 1.1, 1, first.color:Lerp(WHITE, 0.65), M.Marble)
			Kit.star(g, CFrame.new(c + v(0, 1.15, 0)) * CFrame.Angles(-math.pi / 2, 0, 0), 9.6, 0.3, glow, M.Neon, GHOST)
		end)
		Isles.portal(g, Config.returnPortal(world), "Return", Config.Worlds[1].color, "BACK TO THE HUB")
		local title = Kit.anchor(g, c + v(0, 24, 20), "Title")
		Kit.text(Kit.billboard(title, v(36, 9, 0), Vector3.zero, 420), { Name = "Label", Size = UDim2.fromScale(1, 1), Text = string.upper(def.name), TextColor3 = glow:Lerp(WHITE, 0.3) })
		ring(c, 29, 8, function(cf, i)
			Isles.lamp(g, cf.Position, glow:Lerp(WHITE, 0.3), built[3]:Lerp(BLACK, 0.2), 8, i % 2 == 0)
		end, math.pi / 8)
		local theme, wild = Scenery.THEMES[index], Scenery.WILD[index]
		for i = 0, 21 do
			local side = if i % 2 == 0 then 1 else -1
			local at = c + v(side * rand(38, 132), 0, rand(-44, 44))
			local ground = Kit.grounded(at)
			if ground and ground.Y > -0.6 and Kit.steep(at) < 8 then
				if i % 3 == 0 then
					D[theme[i % 5 + 1]](g, CFrame.lookAt(ground, v(c.X, ground.Y, c.Z)), rand(1, 1.5), first.accent, first.color:Lerp(first.rock, 0.3), first.rock)
				else
					plant(g, wild[i % #wild + 1], CFrame.new(ground) * CFrame.Angles(0, rand(0, 6), 0), rand(1.1, 1.8), first)
				end
			end
		end
	end
end

-- out at sea --------------------------------------------------------------------------
function Isles.boat(g, at, turn, sail)
	Kit.prop(g, `boat:{Kit.hex(sail)}`, CFrame.new(at.X, -3.95, at.Z) * CFrame.Angles(0, turn, 0), 1, 1, function(group, cf)
		Ships.sloop(group, cf, sail)
	end)
end
function Isles.lighthouse(home, at, s)
	local base = CFrame.new(at)
	Kit.single(home, "Lighthouse", base, function(g)
		local red, iron = rgb(232, 74, 74), rgb(62, 56, 80)
		turn(g, base, { { 4.4 * s, 34 * s }, { 5.6 * s, 36.6 * s }, { 5.6 * s, 37.4 * s, 1.2 }, { 0, 37.5 * s } }, iron, M.Metal, 20)
		for i = 0, 11 do
			local t = i / 12 * math.pi * 2
			local foot, next = base * v(math.cos(t) * 5.3 * s, 37.4 * s, math.sin(t) * 5.3 * s), base * v(math.cos(t + 0.5236) * 5.3 * s, 37.4 * s, math.sin(t + 0.5236) * 5.3 * s)
			vine(g, { { foot, 0.2 * s }, { foot + v(0, 2 * s, 0), 0.2 * s } }, iron, M.Metal, 5)
			vine(g, { { foot + v(0, 2 * s, 0), 0.24 * s }, { next + v(0, 2 * s, 0), 0.24 * s } }, iron, M.Metal, 5)
			if i % 2 == 0 then
				vine(
					g,
					{ { base * v(math.cos(t) * 2.3 * s, 38 * s, math.sin(t) * 2.3 * s), 0.3 * s }, { base * v(math.cos(t) * 2.3 * s, 42.6 * s, math.sin(t) * 2.3 * s), 0.3 * s } },
					iron,
					M.Metal,
					5
				)
			end
		end
		turn(
			g,
			base,
			{ { 3.6 * s, 42.4 * s, 0.8 }, { 3.7 * s, 42.8 * s, 1.1 }, { 2.4 * s, 44.4 * s }, { 0.7 * s, 45.4 * s }, { 0.5 * s, 46 * s }, { 0.8 * s, 46.5 * s }, { 0, 47.2 * s } },
			red,
			M.Metal,
			16
		)
		for i = 0, 2 do -- windows on the way up
			local face = base * CFrame.Angles(0, i * 2.2 + 0.6, 0) * CFrame.new(0, (12 + i * 8) * s, -(3.72 - i * 0.5) * s)
			fine(g, "Block", v(1.7, 2.5, 0.6) * s, face, iron, M.Wood, "smooth")
			fine(g, "Block", v(1.1, 1.9, 0.7) * s, face, rgb(255, 226, 150), M.Neon, "smooth")
		end
		disc(g, at, 7 * s, at.Y + 2 * s, 8 * s, rgb(150, 144, 156), M.Slate, { Form = "bricks 1.3 2.8 0.25" })
		for i = 0, 5 do
			local w = (8.4 - i * 0.75) * s
			part(g, "Cylinder", v(6.1 * s, w, w), base * CFrame.new(0, (4.4 + i * 6) * s, 0) * UP, if i % 2 == 0 then rgb(250, 248, 244) else rgb(232, 74, 74), M.SmoothPlastic)
		end
		part(g, "Cylinder", v(1 * s, 8 * s, 8 * s), base * CFrame.new(0, 38 * s, 0) * UP, rgb(62, 56, 80), M.Metal)
		local light = part(g, "Cylinder", v(4 * s, 4 * s, 4 * s), base * CFrame.new(0, 40.4 * s, 0) * UP, rgb(255, 232, 150), M.Neon, GHOST)
		Kit.glow(light, rgb(255, 226, 150), 40, 1.4)
		part(g, "Round", v(6, 4.6, 6) * s, base * CFrame.new(0, 43 * s, 0), rgb(232, 74, 74), nil, OFF)
		part(g, "Block", v(2.6, 4.4, 0.6) * s, base * CFrame.new(0, 4 * s, -4.1 * s), rgb(112, 78, 56), M.WoodPlanks, GHOST)
	end)
end

local FARSEA = { rgb(52, 148, 196), rgb(92, 176, 196), rgb(46, 26, 104) }
local function horizon(map)
	local skies = group("Skies", map)
	for world = 1, #Config.Worlds do
		Kit.reseed(900 + world * 31)
		local g = group(`Sky{world}`, skies)
		local x = (world - 1) * Config.WORLD_GAP
		local far = group(`Sea{world}`, skies)
		-- the sea goes on past the real water, down to the horizon
		for _, plate in { { x - 4768, 1280, 8000, 14000 }, { x + 4768, 1280, 8000, 14000 }, { x, -4024, 1536, 6000 }, { x, 6584, 1536, 6000 } } do
			local p = part(far, "Block", v(100, 1, 100), CFrame.new(plate[1], -4.7, plate[2]), FARSEA[world], M.SmoothPlastic, { Name = "FarSea", CanQuery = false, CastShadow = false })
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Brick
			mesh.Scale = v(plate[3] / 100, 1, plate[4] / 100)
			mesh.Parent = p
		end
		for k, isle in Landscape.Isles do
			if isle.world == world then
				local index = isle.theme
				local zone, wild = Config.Zones[index], Scenery.WILD[index]
				for _ = 1, if isle.radius > 100 then 26 else 9 do
					local t, r = rand(0, 6.28), math.sqrt(rand(0, 1)) * isle.radius * 0.9
					local at = isle.center + v(math.sin(t) * r, 0, math.cos(t) * r)
					local ground = Kit.grounded(at)
					if ground and ground.Y > 0.5 and Kit.steep(at) < 9 then
						plant(g, wild[math.floor(rand(1, #wild + 0.999))], CFrame.new(ground) * CFrame.Angles(0, rand(0, 6), 0), rand(1.6, 2.6), zone)
					end
				end
				for _ = 1, 2 do
					local t = rand(0, 6.28)
					local at = isle.center + v(math.sin(t), 0, math.cos(t)) * (isle.radius + 14)
					searock(g, at, rand(1.2, 2.4), Landscape.Cliffs[index]:Lerp(WHITE, 0.1))
				end
				if k % 7 == 3 and world < 3 then
					local top = Kit.grounded(isle.center)
					if top then
						Isles.lighthouse(g, top - v(0, 2, 0), 1.1)
					end
				end
			end
		end
		if world < 3 then
			for k = 1, 13 do -- sails on the water
				local side = if k % 2 == 0 then 1 else -1
				local at = v(x + side * rand(255, 330), 0, 40 + k * 232 + rand(-40, 40))
				if Landscape.land(world, at.X, at.Z) < -14 and not Races.crosses(at, 30) then
					Isles.boat(g, at, rand(0, 6), ({ rgb(232, 74, 74), rgb(255, 196, 70), rgb(76, 160, 255), rgb(190, 120, 255) })[k % 4 + 1])
				end
			end
		else -- planets over a sea of night
			for k = 1, 9 do
				local size = rand(70, 210)
				local at = v(x + (if k % 2 == 0 then 1 else -1) * rand(480, 820), rand(150, 420), k * 360 - 200)
				local tone = Color3.fromHSV(rand(0, 1), 0.5, 0.95)
				part(g, "Round", Vector3.one * size, CFrame.new(at), tone, nil, GHOST)
				part(g, "Round", v(size * 1.01, size * 0.18, size * 1.01), CFrame.new(at + v(0, size * 0.1, 0)), tone:Lerp(WHITE, 0.35), nil, GHOST)
				part(g, "Round", v(size * 1.005, size * 0.1, size * 1.005), CFrame.new(at - v(0, size * 0.18, 0)), tone:Lerp(BLACK, 0.2), nil, GHOST)
				if k % 2 == 1 then
					for j = 0, 23 do
						local t = j / 24 * math.pi * 2
						part(
							g,
							"Block",
							v(size * 0.12, size * 0.015, size * 0.21),
							CFrame.new(at) * CFrame.Angles(0.4, 0, 0.3) * CFrame.Angles(0, t, 0) * CFrame.new(size * 0.76, 0, 0),
							tone:Lerp(WHITE, 0.55),
							M.Neon,
							GHOST
						)
					end
				end
			end
		end
	end
end

function Isles.build(map)
	islands(map)
	landings(map)
	horizon(map)
	Races.build(map)
end
return Isles
