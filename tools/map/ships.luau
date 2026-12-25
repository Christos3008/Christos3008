-- Everything that sails: the boats out at sea and in the harbour, and the ships of the expeditions. The bow points to -Z
-- and the water line is at y = 0. The simple parts are what is shown from far away.
local roblox = require("@lune/roblox")
local Kit = require("./kit")
local CFrame, Vector3, Color3, Enum = roblox.CFrame, roblox.Vector3, roblox.Color3, roblox.Enum
local v, rgb, M = Vector3.new, Color3.fromRGB, Enum.Material
local part, rod, fine, turn, vine, UP, SKIP, WHITE = Kit.part, Kit.rod, Kit.fine, Kit.turn, Kit.vine, Kit.UP, Kit.SKIP, Kit.WHITE
local BLACK = Color3.new()
local SPAR, ROPE, CANVAS, DECK = rgb(150, 104, 68), rgb(226, 200, 150), rgb(255, 250, 238), rgb(214, 164, 108)
local BRASS, DARK = rgb(255, 200, 88), rgb(92, 62, 48)
local Ships = {}

-- the shape that the "hull" form of tools/sculpt/scenery.cpp has, u = -1 at the bow … 1 at the stern
local function wide(u)
	return if u < 0 then math.max(0, 1 - (-u) ^ 2.3) ^ 0.75 else 1 - 0.38 * u ^ 2.6
end
local function rail(u)
	return 0.52 + 0.48 * math.abs(u) ^ 2.4 * (if u < 0 then 1 else 0.62)
end
-- a hull with its middle at cf; `at(u, x, y)` finds places on it: x = -1 … 1 across, y above the rail
local function hull(g, cf, size, color, stripe, seats)
	fine(g, "Round", size, cf, color, M.WoodPlanks, `hull {seats} {Kit.hex(stripe)}`)
	local h = size / 2
	return function(u, x, y)
		return (cf * CFrame.new(wide(u) * h.X * x, rail(u) * h.Y + (y or 0), u * h.Z)).Position
	end
end
-- boards lengthwise at height y, as wide as the hull is there
local function deck(g, cf, size, y, reach, color, from, to)
	local n = 7
	for i = 0, n - 1 do
		local x = (i + 0.5) / n * 2 - 1
		local f = math.min((math.abs(x) + 0.5 / n) * 1.1, 0.97)
		local bow = -((1 - f ^ (1 / 0.75)) ^ (1 / 2.3))
		local stern = if f < 0.7 then 0.93 else math.min(0.93, ((1 - f) / 0.38) ^ (1 / 2.6))
		bow, stern = math.max(bow, from or -1), math.min(stern, to or 1)
		if stern > bow then
			fine(
				g,
				"Block",
				v(size.X * reach / n * 0.95, 0.24, (stern - bow) * size.Z / 2 * 0.96),
				cf * CFrame.new(x * size.X / 2 * reach, y, (bow + stern) / 2 * size.Z / 2 * 0.96),
				color:Lerp(if i % 2 == 0 then BLACK else WHITE, 0.05),
				M.WoodPlanks,
				"boards z"
			)
		end
	end
end
local function ladder(g, foot, back, top, color) -- the rope ladder at the side of a mast
	vine(g, { { foot, 0.13 }, { foot:Lerp(top, 0.5), 0.12 }, { top, 0.11 } }, color, M.Fabric, 5)
	vine(g, { { back, 0.13 }, { back:Lerp(top, 0.5), 0.12 }, { top, 0.11 } }, color, M.Fabric, 5)
	for i = 1, 7 do
		local t = i / 8.6
		vine(g, { { foot:Lerp(top, t), 0.09 }, { back:Lerp(top, t), 0.09 } }, color, M.Fabric, 4)
	end
end
local function barrel(g, cf, s)
	fine(g, "Cylinder", v(2.4, 1.9, 1.9) * s, cf * CFrame.new(0, 1.2 * s, 0) * UP, rgb(160, 106, 68), M.Wood, "-")
	for _, y in { 0.5, 1.9 } do
		turn(g, cf, { { 0.94 * s, (y - 0.13) * s }, { 1.05 * s, (y - 0.13) * s }, { 1.05 * s, (y + 0.13) * s }, { 0.94 * s, (y + 0.13) * s } }, rgb(96, 92, 112), M.Metal, 14)
	end
end
local function coil(g, cf, s) -- rope, laid down in rings
	for i = 0, 2 do
		local y, r = i * 0.24 * s, (0.8 - i * 0.05) * s
		turn(g, cf, { { r - 0.16 * s, y + 0.12 * s, 0.7 }, { r, y, 0.75 }, { r + 0.16 * s, y + 0.12 * s, 1 }, { r, y + 0.25 * s, 1.1 }, { r - 0.16 * s, y + 0.12 * s, 0.8 } }, ROPE, M.Fabric, 14)
	end
end
local function lantern(g, cf, s, tone)
	turn(g, cf, { { 0, 0 }, { 0.42 * s, 0 }, { 0.46 * s, 0.12 * s }, { 0.3 * s, 0.2 * s } }, BRASS, M.Metal, 8)
	turn(g, cf, { { 0, 0.18 * s }, { 0.3 * s, 0.18 * s }, { 0.38 * s, 0.55 * s }, { 0.28 * s, 0.95 * s }, { 0, 0.95 * s } }, tone, M.Neon, 8)
	turn(g, cf, { { 0.46 * s, 0.92 * s }, { 0.42 * s, 1.02 * s }, { 0.14 * s, 1.3 * s }, { 0.14 * s, 1.44 * s }, { 0, 1.48 * s } }, BRASS, M.Metal, 8)
end
local function flag(g, top, color, s) -- a pennant that flies to the stern
	Kit.sail(g, CFrame.new(top) * CFrame.Angles(0, math.pi / 2, 0), 0.35 * s, { { 0, -0.7 * s }, { -3.4 * s, 0.1 * s }, { 0, 0.7 * s } }, color)
end

-- a fishing boat with two sails
function Ships.sloop(g, cf, sail)
	-- what is seen from afar
	part(g, "Round", v(7, 5, 20), cf * CFrame.new(0, 0.2, 0), rgb(140, 92, 62), M.WoodPlanks, SKIP)
	part(g, "Block", v(6.4, 0.6, 16), cf * CFrame.new(0, 1.7, 0), rgb(186, 134, 88), M.WoodPlanks, SKIP)
	for side = -1, 1, 2 do
		part(g, "Block", v(0.6, 1.4, 14), cf * CFrame.new(side * 3.1, 2.4, 0), sail, nil, SKIP)
	end
	rod(g, cf * v(0, 1, -1), cf * v(0, 18, -1), 0.7, rgb(112, 78, 56), M.Wood, SKIP)
	Kit.triangle(g, cf * CFrame.new(0, 3.4, 3.4) * CFrame.Angles(0, math.pi / 2, 0), 8.4, 13.5, 0.3, CANVAS, M.Fabric, SKIP)
	Kit.triangle(g, cf * CFrame.new(0, 3.4, -4.6) * CFrame.Angles(0, math.pi / 2, 0), 5.6, 10, 0.3, sail, M.Fabric, SKIP)
	part(g, "Block", v(0.2, 1.4, 2.6), cf * CFrame.new(0, 17.8, 0.4), sail, nil, SKIP)
	-- the real one
	local size, at0 = v(7, 7, 20), cf * CFrame.new(0, 1.1, 0)
	local at = hull(g, at0, size, rgb(158, 102, 66), sail, 2)
	deck(g, at0, size, -1.1, 0.78, DECK, -0.8, 0.9)
	deck(g, at0, size, 1.5, 0.92, DECK:Lerp(WHITE, 0.1), -0.9, -0.56) -- the fore deck
	local mast = cf * v(0, 0, -2)
	local head = cf * v(0, 18.6, -1.6)
	vine(g, { { mast, 0.8 }, { mast:Lerp(head, 0.5), 0.66 }, { head, 0.36 } }, SPAR, M.Wood, 9)
	turn(g, CFrame.new(head), { { 0, 0 }, { 0.3, 0.05 }, { 0.42, 0.35 }, { 0.26, 0.66 }, { 0, 0.74 } }, BRASS, M.Metal, 10)
	-- boom and gaff swing out to one side with the wind
	local swing = cf * CFrame.new(0, 0, -1.6) * CFrame.Angles(0, 0.22, 0)
	vine(g, { { swing * v(0, 4.9, 0.2), 0.42 }, { swing * v(0, 5.1, 9.6), 0.3 } }, SPAR, M.Wood, 7)
	vine(g, { { swing * v(0, 13.4, 0.2), 0.36 }, { swing * v(0, 17, 6.2), 0.24 } }, SPAR, M.Wood, 7)
	Kit.sail(g, swing * CFrame.Angles(0, -math.pi / 2, 0), 1.5, { { 0.5, 5.3 }, { 9.2, 5.5 }, { 6, 16.6 }, { 0.5, 13.3 } }, CANVAS, sail)
	local sprit = cf * v(0, 6, -14)
	vine(g, { { at(-0.8, 0, 0.1), 0.5 }, { sprit, 0.26 } }, SPAR, M.Wood, 7)
	Kit.sail(g, cf * CFrame.new(0, 0, -2.2) * CFrame.Angles(0, -math.pi / 2, 0), 1.1, { { -1, 5 }, { -11, 5.9 }, { -0.5, 15.4 } }, sail)
	vine(g, { { sprit, 0.12 }, { cf * v(0, 17.6, -2), 0.12 } }, ROPE, M.Fabric, 5)
	vine(g, { { at(0.98, 0, 0.2), 0.12 }, { cf * v(0, 17.8, -1.4), 0.12 } }, ROPE, M.Fabric, 5)
	for side = -1, 1, 2 do
		ladder(g, at(-0.16, side, 0.1), at(0.08, side, 0.1), cf * v(side * 0.2, 15.6, -1.7), ROPE)
		for i = 0, 2 do -- fenders
			local spot = at(-0.36 + i * 0.4, side * 1.05, -0.7)
			vine(g, { { spot + v(0, 0.8, 0), 0.1 }, { spot, 0.1 } }, ROPE, M.Fabric, 4)
			turn(g, CFrame.new(spot - v(0, 1.3, 0)), { { 0, 0, 0.8 }, { 0.36, 0.2 }, { 0.46, 0.7 }, { 0.32, 1.2 }, { 0, 1.36 } }, WHITE, nil, 10)
		end
	end
	flag(g, head + v(0, -0.6, 0), sail, 1)
	-- rudder, a lantern at the stern and what a fisherman needs
	fine(g, "Block", v(0.36, 4.6, 2), cf * CFrame.new(0, 0.2, 10.6), DARK, M.WoodPlanks, "boards y")
	vine(g, { { cf * v(0, 3.7, 10.4), 0.3 }, { cf * v(0.3, 4.2, 7), 0.24 } }, SPAR, M.Wood, 6)
	local post = at(0.94, 0.7, 0)
	vine(g, { { post - v(0, 0.6, 0), 0.24 }, { post + v(0, 2, 0), 0.2 } }, DARK, M.Wood, 6)
	lantern(g, CFrame.new(post + v(0, 2, 0)), 1.3, rgb(255, 222, 130))
	barrel(g, cf * CFrame.new(1.2, 0.1, 3), 0.9)
	coil(g, cf * CFrame.new(-1.1, 0.2, 2.6), 1.1)
	fine(g, "Block", v(1.7, 1.4, 1.7), cf * CFrame.new(-0.9, 0.8, -0.2) * CFrame.Angles(0, 0.4, 0), rgb(176, 126, 82), M.WoodPlanks, "-")
	coil(g, cf * CFrame.new(0, 2.8, -7.2), 0.8)
end

-- an expedition ship: { sail, stripe, hull, trim }, with a deck for the crew and room for a chest
function Ships.explorer(g, colors, cargo)
	local cf = CFrame.new()
	local canvas, stripe, wood, trim = colors[1], colors[2], colors[3], colors[4]
	local size, at0 = v(7.4, 8.2, 20), CFrame.new(0, 1.1, 0.3)
	local at = hull(g, at0, size, wood, trim, 0)
	deck(g, at0, size, 0.6, 0.93, DECK)
	-- a railing: posts in the shape of skittles and a round rail
	for side = -1, 1, 2 do
		local line = {}
		for i = 0, 10 do
			local u = -0.93 + i * 0.189
			local foot = at(u, side * 0.97, 0)
			table.insert(line, { foot + v(0, 1.25, 0), 0.3 })
			turn(g, CFrame.new(foot), { { 0.17, 0 }, { 0.17, 0.12 }, { 0.09, 0.25 }, { 0.16, 0.6 }, { 0.09, 0.95 }, { 0.14, 1.1 }, { 0.14, 1.2 } }, CANVAS, nil, 7)
		end
		vine(g, line, trim, nil, 7)
		for i = 0, 1 do -- windows in the side
			local spot = at(0.28 + i * 0.26, side * 0.9, -1.5)
			turn(g, CFrame.new(spot) * CFrame.Angles(0, 0, -side * math.pi / 2), { { 0, 0.3 }, { 0.62, 0.3 }, { 0.62, 0.5 }, { 0.46, 0.58 }, { 0.42, 0.46 }, { 0, 0.46 } }, BRASS, M.Metal, 14)
		end
	end
	-- the bow: a sprit and a golden star
	local tip = v(0, 6.4, -13.6)
	vine(g, { { at(-0.82, 0, 0), 0.6 }, { tip, 0.3 } }, SPAR, M.Wood, 8)
	Kit.star(g, CFrame.new(0, 4.6, -10.6) * CFrame.Angles(0.3, 0, 0), 1.05, 0.5, BRASS, M.Metal, Kit.GHOST)
	-- mast, yards and a big square sail
	local mast, head = v(0, 0, 0.6), v(0, 17.4, 0.6)
	vine(g, { { mast, 0.95 }, { mast:Lerp(head, 0.5), 0.8 }, { head, 0.44 } }, SPAR, M.Wood, 10)
	for _, y in { 2, 5.6, 13.9 } do
		turn(g, CFrame.new(0, y, 0.6), { { 0.46, 0 }, { 0.6, 0 }, { 0.6, 0.34 }, { 0.46, 0.34 } }, BRASS, M.Metal, 12)
	end
	vine(g, { { v(-4.6, 13.6, 0.2), 0.24 }, { v(0, 13.8, 0), 0.5 }, { v(4.6, 13.6, 0.2), 0.24 } }, SPAR, M.Wood, 8)
	vine(g, { { v(-4, 5.4, 0.2), 0.22 }, { v(0, 5.5, 0), 0.4 }, { v(4, 5.4, 0.2), 0.22 } }, SPAR, M.Wood, 8)
	Kit.sail(g, CFrame.new(0, 0, -0.2) * CFrame.Angles(0, math.pi, 0), 1.9, { { -3.9, 5.6 }, { 3.9, 5.6 }, { 4.4, 13.5 }, { -4.4, 13.5 } }, canvas, stripe)
	Kit.star(g, CFrame.new(0, 9.7, -2.2), 1.5, 0.3, BRASS, M.Metal, Kit.GHOST)
	Kit.sail(g, CFrame.new() * CFrame.Angles(0, -math.pi / 2, 0), 0.9, { { -2, 6.2 }, { -13, 6.7 }, { -0.6, 15.6 } }, canvas)
	turn(g, CFrame.new(0, 14.7, 0.6), { { 0.5, 0 }, { 1.1, 0.2 }, { 1.35, 1.2 }, { 1.22, 1.24 }, { 1, 0.34 }, { 0, 0.3 } }, wood, M.Wood, 12) -- the crow's nest
	turn(g, CFrame.new(head), { { 0, 0 }, { 0.34, 0.05 }, { 0.46, 0.4 }, { 0.28, 0.74 }, { 0, 0.82 } }, BRASS, M.Metal, 10)
	flag(g, head - v(0, 0.1, 0), trim, 1)
	vine(g, { { tip, 0.13 }, { v(0, 16.4, 0.3), 0.13 } }, ROPE, M.Fabric, 5)
	vine(g, { { at(0.98, 0, 0.4), 0.13 }, { v(0, 16.6, 0.9), 0.13 } }, ROPE, M.Fabric, 5)
	for side = -1, 1, 2 do
		ladder(g, at(-0.05, side, 0.9), at(0.2, side, 0.9), v(side * 0.5, 14.4, 0.7), ROPE)
	end
	-- the cabin with a rounded roof, a door and warm windows
	local cabin = CFrame.new(0, 1.8, 5.6)
	fine(g, "Block", v(4.2, 3, 3.6), cabin * CFrame.new(0, 1.5, 0), rgb(255, 244, 222), M.WoodPlanks, "boards y")
	for i = -2, 2 do
		fine(
			g,
			"Block",
			v(1.12, 0.3, 4.6),
			cabin * CFrame.new(i * 1.02, 3.42 - i * i * 0.13, 0) * CFrame.Angles(0, 0, -i * 0.24),
			trim:Lerp(if i % 2 == 0 then BLACK else WHITE, 0.06),
			M.WoodPlanks,
			"boards z"
		)
	end
	fine(g, "Block", v(1.3, 2.4, 0.3), cabin * CFrame.new(-0.9, 1.3, -1.84), DARK, M.WoodPlanks, "boards y")
	fine(g, "Ball", v(0.24, 0.24, 0.24), cabin * CFrame.new(-0.5, 1.3, -2.06), BRASS, M.Metal, "-")
	for _, spot in { { 1, -1.8, 0 }, { 2.1, 0, math.pi / 2 }, { -2.1, 0, math.pi / 2 } } do
		local face = cabin * CFrame.new(spot[1], 1.8, spot[2]) * CFrame.Angles(0, spot[3], 0) * CFrame.Angles(math.pi / 2, 0, 0)
		turn(g, face, { { 0.42, -0.12 }, { 0.62, -0.12 }, { 0.62, 0.12 }, { 0.42, 0.12 } }, BRASS, M.Metal, 14)
		turn(g, face, { { 0, -0.06 }, { 0.44, -0.06 }, { 0.44, 0.06 }, { 0, 0.06 } }, rgb(255, 228, 140), M.Neon, 14)
	end
	-- a wheel to steer with
	local wheel = CFrame.new(0, 3.5, 2.9)
	local loop = {}
	for i = 0, 12 do
		local t = i / 12 * math.pi * 2
		table.insert(loop, { wheel * v(math.sin(t) * 0.9, math.cos(t) * 0.9, 0), 0.2 })
	end
	vine(g, loop, SPAR, M.Wood, 6)
	for i = 0, 3 do
		local way = v(math.sin(i * math.pi / 4), math.cos(i * math.pi / 4), 0) * 1.25
		vine(g, { { wheel * -way, 0.13 }, { wheel * way, 0.13 } }, SPAR, M.Wood, 5)
	end
	fine(g, "Block", v(0.5, 1.9, 0.5), CFrame.new(0, 2.6, 3.2), DARK, M.Wood, "-")
	-- lantern, barrels, ropes, a life ring and the rudder
	local post = at(0.94, 0.72, 0)
	vine(g, { { post, 0.26 }, { post + v(0, 3, 0), 0.22 } }, DARK, M.Wood, 6)
	lantern(g, CFrame.new(post + v(0, 3, 0)), 1.5, rgb(255, 222, 130))
	barrel(g, CFrame.new(-2.1, 1.8, 2.9), 0.8)
	coil(g, CFrame.new(2, 1.85, 2.5), 1)
	turn(g, CFrame.new(at(0.42, 1.02, -0.1)) * CFrame.Angles(0, 0, -math.pi / 2), { { 0.5, 0 }, { 0.72, -0.16 }, { 0.94, 0 }, { 0.72, 0.18 }, { 0.5, 0 } }, WHITE, nil, 16)
	fine(g, "Block", v(0.4, 5.4, 2.2), CFrame.new(0, 0.6, 10.9), DARK, M.WoodPlanks, "boards y")
	if cargo then -- a chest full of gold
		local chest = CFrame.new(0, 1.85, -2.7)
		fine(g, "Block", v(3.4, 1.6, 2.2), chest * CFrame.new(0, 0.8, 0), rgb(168, 98, 58), M.WoodPlanks, "boards x")
		for _, x in { -1.45, 0, 1.45 } do
			fine(g, "Block", v(0.34, 1.7, 2.34), chest * CFrame.new(x, 0.82, 0), BRASS, M.Metal, "smooth")
			fine(g, "Block", v(0.34, 2.3, 0.4), chest * CFrame.new(x, 2.45, 1.45) * CFrame.Angles(0.5, 0, 0), BRASS, M.Metal, "smooth")
		end
		fine(g, "Block", v(3.4, 2.2, 0.36), chest * CFrame.new(0, 2.45, 1.4) * CFrame.Angles(0.5, 0, 0), rgb(168, 98, 58), M.WoodPlanks, "boards x")
		fine(g, "Round", v(3, 1.5, 1.9), chest * CFrame.new(0, 1.6, 0), rgb(255, 196, 66), M.Metal, "-")
		for i = 0, 15 do -- coins
			local t = i * 2.4
			local r = 0.2 + i / 15 * 1.05
			turn(
				g,
				chest * CFrame.new(math.cos(t) * r, 2.3 - r * 0.3, math.sin(t) * r * 0.62) * CFrame.Angles(math.sin(i * 3) * 0.7, 0, math.cos(i * 5) * 0.7),
				{ { 0, -0.05 }, { 0.3, -0.05 }, { 0.3, 0.06 }, { 0.22, 0.06 }, { 0.2, 0.03 }, { 0, 0.03 } },
				rgb(255, 214, 92),
				M.Metal,
				10
			)
		end
		for i, color in { rgb(110, 224, 255), rgb(255, 120, 190), rgb(150, 240, 130) } do
			fine(g, "Block", v(0.44, 0.66, 0.44), chest * CFrame.new((i - 2) * 0.9, 2, -0.5 + i % 2 * 0.5) * CFrame.Angles(0.4, i, 0.5), color, M.Neon, "gem")
		end
	end
end
-- a dragon ship pulled up on the beach
function Ships.longship(g, at, s)
	local cf = at
	local red, gold, dark = rgb(222, 70, 66), rgb(255, 204, 82), rgb(112, 74, 50)
	local size, at0 = v(5, 5, 15) * s, cf * CFrame.new(0, 1.7 * s, 0)
	local spot = hull(g, at0, size, rgb(150, 98, 62), red, 3)
	deck(g, at0, size, 0.1 * s, 0.86, rgb(196, 146, 96))
	-- both ends sweep up; the bow ends in a dragon's head
	local neck = { { at0 * v(0, 0.4 * s, -7 * s), 1.2 * s }, { cf * v(0, 5.4 * s, -8.6 * s), 1 * s }, { cf * v(0, 8 * s, -8.4 * s), 0.9 * s }, { cf * v(0, 9 * s, -9 * s), 1 * s } }
	vine(g, neck, dark, M.Wood, 9)
	fine(g, "Block", v(0.95, 0.9, 1.9) * s, cf * CFrame.new(0, 9.1 * s, -9.9 * s) * CFrame.Angles(-0.2, 0, 0), dark, M.Wood, "smooth")
	fine(g, "Block", v(0.8, 0.3, 1.6) * s, cf * CFrame.new(0, 8.45 * s, -9.7 * s) * CFrame.Angles(0.1, 0, 0), dark, M.Wood, "smooth")
	for side = -1, 1, 2 do
		fine(g, "Ball", Vector3.one * 0.34 * s, cf * CFrame.new(side * 0.46 * s, 9.4 * s, -9.7 * s), gold, M.Neon, "-")
		vine(g, { { cf * v(side * 0.3 * s, 9.4 * s, -9.1 * s), 0.34 * s }, { cf * v(side * 0.7 * s, 10.2 * s, -8.5 * s), 0.1 * s } }, gold, M.Metal, 6)
	end
	for i = 0, 4 do -- a crest down the neck
		fine(g, "Block", v(0.16, 0.8, 0.8) * s, cf * CFrame.new(0, (5 + i * 0.9) * s, (-7.9 + math.abs(i - 2) * 0.1) * s) * CFrame.Angles(0.8, 0, 0), red, nil, "smooth")
	end
	vine(g, {
		{ at0 * v(0, 0.5 * s, 7 * s), 1 * s },
		{ cf * v(0, 5.2 * s, 8.2 * s), 0.8 * s },
		{ cf * v(0, 7 * s, 7.6 * s), 0.6 * s },
		{ cf * v(0, 7.2 * s, 6.7 * s), 0.4 * s },
		{ cf * v(0, 6.4 * s, 6.6 * s), 0.24 * s },
	}, dark, M.Wood, 8)
	-- mast, yard and a striped sail
	local head = cf * v(0, 13 * s, 0.4 * s)
	vine(g, { { cf * v(0, 1.4 * s, 0.4 * s), 0.6 * s }, { head, 0.34 * s } }, SPAR, M.Wood, 8)
	turn(g, CFrame.new(head), { { 0, 0 }, { 0.36 * s, 0.1 * s }, { 0.36 * s, 0.4 * s }, { 0, 0.7 * s } }, gold, M.Metal, 8)
	vine(g, { { cf * v(-4.4 * s, 11.8 * s, 0), 0.26 * s }, { cf * v(0, 12 * s, 0), 0.4 * s }, { cf * v(4.4 * s, 11.8 * s, 0), 0.26 * s } }, SPAR, M.Wood, 7)
	Kit.sail(g, cf * CFrame.new(0, 0, -0.2 * s) * CFrame.Angles(0, math.pi, 0), 1.5 * s, { { -3.6 * s, 5 * s }, { 3.6 * s, 5 * s }, { 4.1 * s, 11.7 * s }, { -4.1 * s, 11.7 * s } }, CANVAS, red)
	for side = -1, 1, 2 do
		vine(g, { { head, 0.1 * s }, { spot(0.5, side, 0), 0.1 * s } }, ROPE, M.Fabric, 4)
		for i = 0, 5 do -- round shields along the rail
			local place = spot(-0.52 + i * 0.2, side * 1.05, -0.35 * s)
			turn(
				g,
				CFrame.new(place) * cf.Rotation * CFrame.Angles(0, 0, -side * math.pi / 2),
				{ { 0.86 * s, 0 }, { 0.9 * s, 0.1 * s }, { 0.78 * s, 0.2 * s }, { 0, 0.24 * s } },
				if i % 3 == 0 then red elseif i % 3 == 1 then gold else rgb(70, 130, 190),
				M.Wood,
				14
			)
			turn(g, CFrame.new(place) * cf.Rotation * CFrame.Angles(0, 0, -side * math.pi / 2), { { 0.28 * s, 0.18 * s }, { 0.2 * s, 0.4 * s }, { 0, 0.46 * s } }, rgb(196, 200, 214), M.Metal, 8)
		end
	end
end

-- the front half of a ship that ran aground
function Ships.wreck(g, at, s)
	local cf = at * CFrame.new(0, 1.2 * s, 1.5 * s) * CFrame.Angles(0.24, 0, 0.2)
	local size = v(6.4, 7, 17) * s
	local wood = rgb(128, 92, 66)
	hull(g, cf, size, wood, rgb(92, 128, 128), 0)
	deck(g, cf, size, 0.9 * s, 0.9, rgb(168, 126, 88), -0.86, 0.2)
	for i = 0, 3 do -- bare ribs where the planks are gone
		local z = (2.6 + i * 1.6) * s
		for side = -1, 1, 2 do
			vine(
				g,
				{ { cf * v(side * 1.2 * s, -2.6 * s, z), 0.5 * s }, { cf * v(side * 3 * s, -0.4 * s, z), 0.46 * s }, { cf * v(side * 3.3 * s, (2 + i % 2) * s, z), 0.3 * s } },
				wood:Lerp(BLACK, 0.2),
				M.Wood,
				6
			)
		end
	end
	local head = cf * v(0.4 * s, 13 * s, -0.6 * s)
	vine(g, { { cf * v(0, 0, -1 * s), 0.8 * s }, { cf * v(0.1 * s, 7 * s, -0.8 * s), 0.7 * s }, { head, 0.44 * s } }, SPAR:Lerp(BLACK, 0.12), M.Wood, 8)
	vine(g, { { cf * v(-3.4 * s, 10.2 * s, -1 * s), 0.24 * s }, { cf * v(0.2 * s, 10.8 * s, -1.1 * s), 0.4 * s }, { cf * v(3.7 * s, 11.8 * s, -1 * s), 0.24 * s } }, SPAR:Lerp(BLACK, 0.12), M.Wood, 7)
	Kit.sail(g, cf * CFrame.new(0, 0, -1.4 * s) * CFrame.Angles(0, math.pi, 0), 1.1 * s, { { -2.4 * s, 5.2 * s }, { 2.6 * s, 3.8 * s }, { 3 * s, 10 * s }, { -3.4 * s, 11.4 * s } }, rgb(74, 66, 88))
	vine(g, { { cf * v(0, 3 * s, -7.8 * s), 0.6 * s }, { cf * v(0, 5.4 * s, -12.6 * s), 0.3 * s } }, SPAR, M.Wood, 7)
	vine(g, { { cf * v(0, 5.4 * s, -12.6 * s), 0.12 * s }, { cf * v(0.1 * s, 7 * s, -7 * s), 0.12 * s }, { head, 0.12 * s } }, ROPE, M.Fabric, 4)
	coil(g, at * CFrame.new(4.2 * s, 0.1 * s, -2 * s), 1.2 * s)
	barrel(g, at * CFrame.new(-4.2 * s, 0, -2.6 * s) * CFrame.Angles(0, 0, 0.12), 1.1 * s)
	for i = 0, 2 do -- seaweed on the wood
		fine(g, "Round", v(1.6, 0.7, 1.2) * s, cf * CFrame.new((i - 1) * 1.5 * s, 1.3 * s, (-3.6 + i * 1.7) * s), rgb(92, 158, 106), M.LeafyGrass, "leaf 0.4")
	end
end
return Ships
