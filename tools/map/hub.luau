-- The hub: a harbour town around the star fountain, the meteor crater, the portals and twelve foundry plots.
local roblox = require("@lune/roblox")
local Kit = require("./kit")
local Scenery = require("./scenery")
local Isles = require("./isles")
local Races = require("./races")
local Dressing = require("./dressing")
local Instance, CFrame, Vector3, Color3, Enum, UDim2 = roblox.Instance, roblox.CFrame, roblox.Vector3, roblox.Color3, roblox.Enum, roblox.UDim2
local v, rgb = Vector3.new, Color3.fromRGB
local M = Enum.Material
local Config, D = Kit.Config, Scenery.D
local part, rod, disc, group, rand, ring, triangle = Kit.part, Kit.rod, Kit.disc, Kit.group, Kit.rand, Kit.ring, Kit.triangle
local UP, GHOST, SOFT, WHITE = Kit.UP, Kit.GHOST, Kit.SOFT, Kit.WHITE
local fine, turn, vine, OFF = Kit.fine, Kit.turn, Kit.vine, Kit.SKIP
local BLACK = Color3.new()
local BEAM, PLASTER, WARM = rgb(104, 72, 56), rgb(255, 244, 222), rgb(255, 214, 120)
local GOLD = rgb(255, 204, 82)
local Hub = {}

local function polar(deg, r, y)
	local t = math.rad(deg)
	return v(math.sin(t) * r, y or 0, math.cos(t) * r)
end

-- a timber-framed house with a pitched roof; its door faces -Z
local drawHouse
function Hub.house(parent, cf, s, roof, wall, tall)
	Kit.single(parent, "House", cf, function(g)
		drawHouse(g, cf, s, roof, wall, tall)
	end)
end
function drawHouse(g, cf, s, roof, wall, tall)
	local w, d, h = 15 * s, 13 * s, (if tall then 15 else 9.5) * s
	part(g, "Block", v(w + 1.6, 2.4, d + 1.6), cf * CFrame.new(0, 0.2, 0), rgb(150, 142, 158), M.Cobblestone, { Form = "bricks 1.1 2 0.24 0" })
	fine(g, "Block", v(w + 1.5, 0.3, d + 1.5), cf * CFrame.new(0, 1.4, 0), rgb(176, 168, 186), M.Slate, "smooth")
	part(g, "Block", v(w, h, d), cf * CFrame.new(0, 1.2 + h / 2, 0), wall or PLASTER, M.SmoothPlastic)
	for x = -1, 1, 2 do -- the timber frame
		for z = -1, 1, 2 do
			part(g, "Block", v(1.1, h, 1.1) * v(s, 1, s), cf * CFrame.new(x * w / 2, 1.2 + h / 2, z * d / 2), BEAM, M.Wood, Kit.as("smooth", GHOST))
		end
		part(g, "Block", v(0.5, 0.9 * s, d), cf * CFrame.new(x * w / 2, 1.4 + h, 0), BEAM, M.Wood, Kit.as("smooth", GHOST))
		part(g, "Block", v(w, 0.9 * s, 0.5), cf * CFrame.new(0, 1.4 + h, x * d / 2), BEAM, M.Wood, Kit.as("smooth", GHOST))
		if tall then
			part(g, "Block", v(w + 0.5, 0.8 * s, 0.5), cf * CFrame.new(0, 1.2 + h * 0.52, x * d / 2), BEAM, M.Wood, Kit.as("smooth", GHOST))
			part(g, "Block", v(0.5, 0.8 * s, d + 0.5), cf * CFrame.new(x * w / 2, 1.2 + h * 0.52, 0), BEAM, M.Wood, Kit.as("smooth", GHOST))
		end
	end
	for x = -1, 1, 2 do -- braces between the beams
		for z = -1, 1, 2 do
			local face = cf * CFrame.new(x * w / 2, 1.2, z * d / 2)
			Kit.vine(g, { { face * v(-x * 0.2, h * 0.62, z * 0.12), 0.6 * s }, { face * v(-x * 2.6 * s, h * 0.98, z * 0.12), 0.6 * s } }, BEAM, M.Wood, 4)
			Kit.vine(g, { { face * v(x * 0.12, h * 0.62, -z * 0.2), 0.6 * s }, { face * v(x * 0.12, h * 0.98, -z * 2.6 * s), 0.6 * s } }, BEAM, M.Wood, 4)
		end
	end
	local top, rise = 1.2 + h, 8 * s
	triangle(g, cf * CFrame.new(0, top, 0), w, rise * 0.92, d * 0.98, wall or PLASTER, nil, SOFT) -- gable
	local slope = math.atan2(rise, w / 2)
	local long = math.sqrt(rise ^ 2 + (w / 2) ^ 2) + 2.6 * s
	for side = -1, 1, 2 do
		for i = 0, 2 do -- shingles in three rows
			local along = -long / 2 + (i + 0.5) * long / 3
			part(
				g,
				"Block",
				v(long / 3 + 0.7, 0.8 * s, d + 3.4 * s),
				cf * CFrame.new(side * w / 4, top + rise / 2, 0) * CFrame.Angles(0, 0, -side * slope) * CFrame.new(side * (along + 0.9 * s), 0.5 * s - i * 0.12, 0),
				roof:Lerp(if i % 2 == 0 then BLACK else WHITE, 0.08),
				M.WoodPlanks,
				{ CanCollide = i == 1, CanTouch = false, Form = "off" }
			)
		end
		fine(
			g,
			"Block",
			v(long + 0.4, 0.7 * s, d + 3.4 * s),
			cf * CFrame.new(side * w / 4, top + rise / 2, 0) * CFrame.Angles(0, 0, -side * slope) * CFrame.new(side * 0.9 * s, 0.2 * s, 0),
			roof,
			M.SmoothPlastic,
			`tiles {math.floor(long / 1.75)} {math.floor((d + 3.4 * s) / 1.7)} {-side}`
		)
	end
	for i = 0, 8 do -- round tiles on the ridge
		turn(
			g,
			cf * CFrame.new(0, top + rise + 0.62 * s, (i / 8 - 0.5) * (d + 2.6 * s)) * CFrame.Angles(math.pi / 2, 0, 0),
			{ { 0.62 * s, -1 * s, 0.7 }, { 0.72 * s, -0.94 * s }, { 0.6 * s, 0.9 * s }, { 0.5 * s, 0.98 * s, 0.6 } },
			roof:Lerp(BLACK, 0.12),
			M.SmoothPlastic,
			10
		)
	end
	for z = -1, 1, 2 do -- barge boards and a wooden star in the gable
		for side = -1, 1, 2 do
			local ridge, eave = cf * v(0, top + rise + 0.2 * s, z * (d / 2 + 1.5 * s)), cf * v(side * (w / 2 + 1.5 * s), top - 1.3 * s, z * (d / 2 + 1.5 * s))
			Kit.fine(g, "Block", v(0.4 * s, 1 * s, (ridge - eave).Magnitude), CFrame.lookAt((ridge + eave) / 2, eave), rgb(255, 244, 226), M.Wood, "boards z")
		end
		turn(
			g,
			cf * CFrame.new(0, top + rise * 0.36, z * d * 0.49) * CFrame.Angles(z * math.pi / 2, 0, 0),
			{ { 1.5 * s, 0 }, { 1.5 * s, 0.3 * s }, { 1.1 * s, 0.34 * s }, { 1.1 * s, 0.1 * s } },
			BEAM,
			M.Wood,
			16
		)
		turn(g, cf * CFrame.new(0, top + rise * 0.36, z * d * 0.49) * CFrame.Angles(z * math.pi / 2, 0, 0), { { 0, 0.14 * s }, { 1.15 * s, 0.14 * s } }, WARM, M.Neon, 16)
	end
	part(g, "Block", v(1.5 * s, 1 * s, d + 3.8 * s), cf * CFrame.new(0, top + rise + 0.7 * s, 0), roof:Lerp(BLACK, 0.25), M.Wood, OFF)
	part(g, "Block", v(2.6, 9, 2.6) * s, cf * CFrame.new(w * 0.27, top + rise * 0.78, d * 0.2), rgb(168, 104, 92), M.Brick, Kit.as("bricks 0.8 1.6 0.1 0", GHOST))
	for i = -1, 1, 2 do
		turn(
			g,
			cf * CFrame.new(w * 0.27 + i * 0.6 * s, top + rise * 0.78 + 4.9 * s, d * 0.2),
			{ { 0.46 * s, 0 }, { 0.36 * s, 1.1 * s }, { 0.48 * s, 1.2 * s }, { 0.48 * s, 1.4 * s }, { 0.3 * s, 1.4 * s, 0.4 }, { 0, 1.1 * s, 0.3 } },
			rgb(196, 110, 84),
			M.SmoothPlastic,
			10
		)
	end
	part(g, "Block", v(3.2, 0.9, 3.2) * s, cf * CFrame.new(w * 0.27, top + rise * 0.78 + 4.6 * s, d * 0.2), rgb(120, 112, 126), M.Slate, GHOST)
	-- door and windows
	part(g, "Block", v(4.4, 6.8, 0.8) * s, cf * CFrame.new(0, 1.2 + 3.2 * s, -d / 2), BEAM, M.Wood, Kit.as("smooth", GHOST))
	part(g, "Block", v(3.4, 6, 1) * s, cf * CFrame.new(0, 1.2 + 3 * s, -d / 2), roof:Lerp(BLACK, 0.2), M.WoodPlanks, GHOST)
	part(g, "Ball", Vector3.one * 0.5 * s, cf * CFrame.new(1.1 * s, 1.2 + 3 * s, -d / 2 - 0.6 * s), GOLD, M.Metal, GHOST)
	-- an arch over the door, steps, hinges and a lamp beside it
	local door = cf * CFrame.new(0, 1.2, -d / 2)
	for i = 0, 2 do
		fine(g, "Block", v(5.6 - i * 0.7, 0.5, 1.1) * s, door * CFrame.new(0, (-1 + i * 0.42) * s, (-2.6 + i * 0.75) * s), rgb(176, 168, 186), M.Slate, "smooth")
	end
	for i = -3, 3 do
		local t = i / 3 * 1.2
		fine(
			g,
			"Block",
			v(0.95, 1.1, 0.9) * s,
			door * CFrame.new(math.sin(t) * 2.5 * s, (4.9 + math.cos(t) * 2.1) * s, -0.2 * s) * CFrame.Angles(0, 0, -t * 0.9),
			rgb(206, 198, 214):Lerp(BLACK, i % 2 * 0.1),
			M.Slate,
			"smooth"
		)
	end
	for _, y in { 1.2, 4.6 } do
		fine(g, "Block", v(2.2, 0.34, 0.2) * s, door * CFrame.new(-0.5 * s, y * s, -0.56 * s), rgb(58, 52, 70), M.Metal, "smooth")
	end
	vine(g, { { door * v(3.4 * s, 5.6 * s, -0.2 * s), 0.18 * s }, { door * v(3.4 * s, 6.2 * s, -0.9 * s), 0.16 * s }, { door * v(3.4 * s, 5.8 * s, -1.3 * s), 0.14 * s } }, rgb(58, 52, 70), M.Metal, 5)
	turn(g, door * CFrame.new(3.4 * s, 4.4 * s, -1.3 * s), { { 0, 0 }, { 0.34 * s, 0.1 * s }, { 0.5 * s, 0.9 * s }, { 0, 0.94 * s } }, WARM, M.Neon, 6)
	turn(g, door * CFrame.new(3.4 * s, 4.4 * s, -1.3 * s), { { 0.64 * s, 0.86 * s }, { 0.6 * s, 1 * s }, { 0.14 * s, 1.4 * s }, { 0, 1.5 * s } }, rgb(58, 52, 70), M.Metal, 6)
	-- climbing ivy at one corner
	for i = 0, 7 do
		local side = if (i + math.floor(s * 100)) % 2 == 0 then 1 else -1
		fine(
			g,
			"Round",
			v(2.3 - i * 0.16, 1.5, 1) * s,
			cf * CFrame.new(-w / 2 + 0.6 + i % 3 * 0.7, 1.6 + i * 1.1 * s, -d / 2 - 0.2 + side * 0.1),
			rgb(86, 158, 84):Lerp(WHITE, i * 0.02),
			M.LeafyGrass,
			"leaf 0.55"
		)
	end
	local rows = if tall then 2 else 1
	for row = 1, rows do
		for side = -1, 1, 2 do
			local at = cf * CFrame.new(side * 5 * s, 1.2 + (if row == 1 then 4.4 else 11.4) * s, -d / 2)
			part(g, "Block", v(3, 3.4, 0.6) * s, at, BEAM, M.Wood, Kit.as("smooth", GHOST))
			part(g, "Block", v(2.3, 2.7, 0.8) * s, at, WARM, M.Neon, Kit.as("smooth", GHOST))
			part(g, "Block", v(0.25, 2.7, 0.95) * s, at, BEAM, M.Wood, Kit.as("smooth", GHOST))
			fine(g, "Block", v(2.3, 0.22, 0.95) * s, at * CFrame.new(0, 0.2 * s, 0), BEAM, M.Wood, "smooth")
			for x = -1, 1, 2 do -- shutters
				fine(g, "Block", v(1.3, 3, 0.24) * s, at * CFrame.new(x * 2.2 * s, 0, -0.32 * s) * CFrame.Angles(0, x * 0.16, 0), roof:Lerp(BLACK, 0.12), M.WoodPlanks, "boards y")
			end
			fine(g, "Round", v(3.2, 0.8, 1) * s, at * CFrame.new(0, -1.5 * s, -0.55 * s), rgb(92, 170, 88), M.LeafyGrass, "leaf 0.4")
			part(g, "Block", v(3.3, 0.9, 1.2) * s, at * CFrame.new(0, -2 * s, -0.5 * s), rgb(150, 104, 70), M.Wood, GHOST)
			for i = -1, 1 do
				part(g, "Round", v(1.2, 1, 1.1) * s, at * CFrame.new(i * s, -1.3 * s, -0.6 * s), Scenery.TOY[(i + row + 3) % 5 + 1]:Lerp(WHITE, 0.2), nil, Kit.as(`flower 6 ffe070`, GHOST))
			end
			local far = cf * CFrame.new(side * w / 2, 1.2 + (if row == 1 then 4.6 else 11.4) * s, 0)
			part(g, "Block", v(0.6, 3.4, 3) * s, far, BEAM, M.Wood, Kit.as("smooth", GHOST))
			part(g, "Block", v(0.8, 2.7, 2.3) * s, far, WARM, M.Neon, Kit.as("smooth", GHOST))
		end
	end
	if tall then
		part(g, "Block", v(3, 3.2, 0.8) * s, cf * CFrame.new(0, 1.2 + 11.4 * s, -d / 2), BEAM, M.Wood, Kit.as("smooth", GHOST))
		part(g, "Block", v(2.2, 2.4, 1) * s, cf * CFrame.new(0, 1.2 + 11.4 * s, -d / 2), WARM, M.Neon, Kit.as("smooth", GHOST))
	end
end

-- a market stall with a striped awning
local drawStall
function Hub.stall(parent, cf, color, goods)
	Kit.single(parent, "Stall", cf, function(g)
		drawStall(g, cf, color, goods)
	end)
end
function drawStall(g, cf, color, goods)
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			rod(g, (cf * CFrame.new(x * 5, -0.6, z * 3)).Position, (cf * CFrame.new(x * 5, if z < 0 then 7.4 else 9.4, z * 3)).Position, 0.6, BEAM, M.Wood, SOFT)
		end
	end
	for i = 0, 6 do
		local stripe = if i % 2 == 0 then color else rgb(255, 252, 244)
		part(g, "Block", v(1.72, 0.4, 8.6), cf * CFrame.new((i - 3) * 1.7, 8.7, -0.4) * CFrame.Angles(-0.3, 0, 0), stripe, M.Fabric, Kit.as("smooth", GHOST))
		part(
			g,
			"Round",
			v(1.72, 1.8, 0.6),
			cf * CFrame.new((i - 3) * 1.7, 7.2, -4.5),
			stripe,
			M.Fabric,
			Kit.as("cut 0.06 -0.86,0.9;-0.86,-0.2;-0.62,-0.66;-0.3,-0.86;0,-0.9;0.3,-0.86;0.62,-0.66;0.86,-0.2;0.86,0.9", GHOST)
		)
		turn(g, cf * CFrame.new((i - 3) * 1.7, 6.1, -4.5), { { 0, 0 }, { 0.2, 0.08 }, { 0.24, 0.24 }, { 0, 0.42 } }, GOLD, M.Metal, 8)
	end
	part(g, "Block", v(10.4, 3.2, 3), cf * CFrame.new(0, 1.5, -2.2), rgb(172, 122, 80), M.WoodPlanks, { Form = "boards y" })
	for i = -1, 1 do -- crates for the goods, a little tilted towards the people
		fine(g, "Block", v(3.3, 0.8, 2.6), cf * CFrame.new(i * 3.5, 3.9, -2.2) * CFrame.Angles(-0.12, 0, 0), rgb(196, 146, 96), M.WoodPlanks, "boards x")
	end
	for i = 0, 4 do -- bunting between the posts
		triangle(g, cf * CFrame.new((i - 2) * 1.9, 6.9, 3) * CFrame.Angles(0, 0, math.pi), 1.3, 1.5, 0.1, Scenery.TOY[i % 5 + 1], M.Fabric, GHOST)
	end
	part(g, "Block", v(11, 0.5, 3.6), cf * CFrame.new(0, 3.3, -2.2), rgb(206, 156, 106), M.WoodPlanks)
	for i = 0, 8 do
		local at = cf * CFrame.new((i % 5 - 2) * 2, 4.1 + (i // 5) * 0.3, -2.8 + (i // 5) * 1.3)
		part(
			g,
			if goods == "crystal" then "Block" else "Round",
			v(1.3, 1.3, 1.3),
			at * CFrame.Angles(0.6, i, 0.4),
			Scenery.TOY[i % 5 + 1]:Lerp(WHITE, 0.12),
			if goods == "crystal" then M.Neon else nil,
			GHOST
		)
	end
	part(g, "Block", v(3.2, 3.2, 3.2), cf * CFrame.new(-6.8, 1.2, 1.4) * CFrame.Angles(0, 0.3, 0), rgb(160, 114, 76), M.WoodPlanks)
	part(g, "Cylinder", v(3.6, 2.8, 2.8), cf * CFrame.new(7, 1.4, 1.2) * UP, rgb(142, 98, 66), M.Wood)
	part(g, "Cylinder", v(0.4, 3, 3), cf * CFrame.new(7, 2.2, 1.2) * UP, rgb(84, 80, 96), M.Metal, GHOST)
end

local drawBench
local function bench(parent, cf)
	Kit.prop(parent, "bench", cf, 1, 1, function(g, at)
		drawBench(g, at)
	end)
end
function drawBench(g, cf)
	for i = -1, 1 do
		part(g, "Block", v(6, 0.35, 0.8), cf * CFrame.new(0, 1.7, i * 0.9), rgb(176, 126, 82), M.WoodPlanks, SOFT)
	end
	part(g, "Block", v(6, 1.4, 0.35), cf * CFrame.new(0, 3, 1.5) * CFrame.Angles(0.15, 0, 0), rgb(176, 126, 82), M.WoodPlanks, SOFT)
	for x = -1, 1, 2 do
		part(g, "Block", v(0.5, 1.8, 2.6), cf * CFrame.new(x * 2.5, 0.8, 0.2), rgb(70, 66, 92), M.Metal, OFF)
		local iron = rgb(70, 66, 92)
		vine(
			g,
			{ { cf * v(x * 2.5, 0, -1.3), 0.3 }, { cf * v(x * 2.5, 0.9, -0.9), 0.26 }, { cf * v(x * 2.5, 1.45, -0.2), 0.26 }, { cf * v(x * 2.5, 0.9, 0.9), 0.26 }, { cf * v(x * 2.5, 0, 1.4), 0.3 } },
			iron,
			M.Metal,
			6
		)
		vine(g, { { cf * v(x * 2.5, 1.5, 0.9), 0.24 }, { cf * v(x * 2.5, 2.6, 1.5), 0.24 }, { cf * v(x * 2.5, 3.8, 1.75), 0.2 } }, iron, M.Metal, 6)
		vine(g, { { cf * v(x * 2.5, 2.9, 1.4), 0.24 }, { cf * v(x * 2.5, 2.9, -0.6), 0.24 }, { cf * v(x * 2.5, 2.3, -1.1), 0.22 }, { cf * v(x * 2.5, 1.6, -0.9), 0.2 } }, iron, M.Metal, 6)
	end
end

local drawBed
local function flowerbed(parent, cf, w, d, tones)
	Kit.single(parent, "Flowerbed", cf, function(g)
		drawBed(g, cf, w, d, tones)
	end)
end
function drawBed(g, cf, w, d, tones)
	part(g, "Block", v(w, 1.4, d), cf * CFrame.new(0, 0.5, 0), rgb(214, 206, 226), M.Marble, { Form = "bricks 0.72 2 0.12" })
	part(g, "Block", v(w - 1, 1.5, d - 1), cf * CFrame.new(0, 0.55, 0), rgb(110, 78, 60), M.Ground)
	local n = math.floor(w * d / 7)
	for i = 0, n - 1 do
		part(
			g,
			"Round",
			v(2, 1.8, 2),
			cf * CFrame.new(rand(-0.5, 0.5) * (w - 2), 1.7, rand(-0.5, 0.5) * (d - 2)),
			if i % 3 == 0 then rgb(96, 184, 92) else tones[i % #tones + 1],
			if i % 3 == 0 then M.LeafyGrass else nil,
			if i % 3 == 0 then Kit.as("leaf 0.55", GHOST) else OFF
		)
	end
	for i = 0, n * 3 do
		local s = rand(1.1, 1.7)
		fine(
			g,
			"Round",
			v(s, rand(1, 1.6), s),
			cf * CFrame.new(rand(-0.5, 0.5) * (w - 1.8), 1.9, rand(-0.5, 0.5) * (d - 1.8)) * CFrame.Angles(rand(-0.2, 0.2), rand(0, 6), rand(-0.2, 0.2)),
			tones[i % #tones + 1]:Lerp(WHITE, rand(0, 0.2)),
			nil,
			`flower {5 + i % 3} ffd650`
		)
	end
end

local drawMill, drawSails
local function windmill(parent, cf)
	Kit.single(parent, "Windmill", cf, function(g)
		drawMill(g, cf)
	end)
	local hub = cf * CFrame.new(0, 22, -5.6)
	Kit.single(parent, "Sails", hub, function(g) -- turned by the game
		drawSails(g, hub)
	end)
end
function drawMill(g, cf)
	for i = 0, 4 do
		local w = 13 - i * 1.4
		part(g, "Cylinder", v(5.2, w, w), cf * CFrame.new(0, 1 + i * 5, 0) * UP, if i == 0 then rgb(150, 142, 158) else PLASTER, if i == 0 then M.Cobblestone else M.SmoothPlastic)
		if i > 0 then
			part(g, "Cylinder", v(0.8, w + 0.9, w + 0.9), cf * CFrame.new(0, i * 5 - 1.4, 0) * UP, BEAM, M.Wood, GHOST)
		end
	end
	for i = 0, 3 do
		local w = 9.6 - i * 2.4
		part(g, "Cylinder", v(2, w, w), cf * CFrame.new(0, 24.4 + i * 1.8, 0) * UP, rgb(214, 84, 78):Lerp(BLACK, i % 2 * 0.1), M.WoodPlanks, OFF)
	end
	for i = 0, 6 do -- a round roof in rows of shingles
		local a, b = 5.2 * math.cos(i / 7 * 1.5), 5.2 * math.cos((i + 1) / 7 * 1.5)
		turn(
			g,
			cf * CFrame.new(0, 23.4 + math.sin(i / 7 * 1.5) * 6, 0),
			{ { a + 0.1, -0.24, 0.6 }, { a + 0.34, -0.2, 0.8 }, { a + 0.3, 0.06, 1.2 }, { b + 0.1, 1.3, 0.92 } },
			rgb(222, 88, 80):Lerp(BLACK, i % 2 * 0.07),
			M.SmoothPlastic,
			36,
			18,
			0.05
		)
	end
	turn(g, cf * CFrame.new(0, 29.2, 0), { { 0.6, 0 }, { 0.3, 0.6 }, { 0.5, 1 }, { 0.24, 1.5 }, { 0, 2.6 } }, GOLD, M.Metal, 10)
	turn(g, cf, { { 7.2, 5.2, 0.7 }, { 7.9, 5.4 }, { 7.9, 5.8, 1.2 }, { 5.6, 5.9 } }, BEAM, M.Wood, 20) -- a gallery
	for i = 0, 15 do
		local t, u = i / 16 * math.pi * 2, (i + 1) / 16 * math.pi * 2
		local a, b = cf * v(math.cos(t) * 7.6, 5.8, math.sin(t) * 7.6), cf * v(math.cos(u) * 7.6, 5.8, math.sin(u) * 7.6)
		vine(g, { { a, 0.26 }, { a + v(0, 1.9, 0), 0.26 } }, rgb(255, 244, 226), M.Wood, 4)
		vine(g, { { a + v(0, 1.9, 0), 0.3 }, { b + v(0, 1.9, 0), 0.3 } }, rgb(255, 244, 226), M.Wood, 4)
	end
	part(g, "Block", v(3.6, 6.2, 0.8), cf * CFrame.new(0, 3.2, -6.5), rgb(150, 72, 66), M.WoodPlanks, GHOST)
	part(g, "Block", v(2, 2.4, 0.8), cf * CFrame.new(0, 13, -5.1), WARM, M.Neon, GHOST)
end
function drawSails(sails, hub)
	turn(sails, hub * CFrame.Angles(-math.pi / 2, 0, 0), { { 1.2, -1.6 }, { 1.2, 1 }, { 1, 1.7 }, { 0.5, 2.1 }, { 0, 2.2 } }, GOLD, M.Metal, 14)
	part(sails, "Cylinder", v(3, 2.2, 2.2), hub * Kit.FACING, BEAM, M.Wood, { Name = "Hub", CanCollide = false, CanTouch = false })
	for i = 0, 3 do
		local arm = hub * CFrame.new(0, 0, -1) * CFrame.Angles(0, 0, i * math.pi / 2 + 0.4)
		part(sails, "Block", v(0.7, 15, 0.7), arm * CFrame.new(0, 8, 0), BEAM, M.Wood, GHOST)
		part(sails, "Block", v(4, 11.4, 0.25), arm * CFrame.new(2.1, 9.4, 0), rgb(252, 248, 238), M.Fabric, Kit.as("cloth 0.8", GHOST))
		for _, x in { 0.2, 2.1, 4.1 } do
			fine(sails, "Block", v(0.24, 11.6, 0.3), arm * CFrame.new(x, 9.4, 0.2), BEAM, M.Wood, "smooth")
		end
		for k = 0, 3 do
			part(sails, "Block", v(4.4, 0.3, 0.5), arm * CFrame.new(2.1, 4.6 + k * 3.2, 0), BEAM, M.Wood, GHOST)
		end
	end
end

local drawBanner
local function banner(parent, at, color, toward)
	Kit.single(parent, "Banner", CFrame.new(at), function(g)
		drawBanner(g, at, color, toward)
	end)
end
function drawBanner(g, at, color, toward)
	rod(g, at - v(0, 1.4, 0), at + v(0, 17, 0), 0.7, rgb(240, 232, 246), M.Metal, SOFT)
	part(g, "Round", Vector3.one * 1.7, CFrame.new(at + v(0, 17.6, 0)), GOLD, M.Neon, GHOST)
	local cf = CFrame.lookAt(at + v(0, 11.4, 0), v(toward.X, at.Y + 11.4, toward.Z))
	rod(g, (cf * CFrame.new(0, 4.6, 0)).Position, (cf * CFrame.new(4.8, 4.6, 0)).Position, 0.4, GOLD, M.Metal, GHOST)
	part(g, "Block", v(4, 8.4, 0.25), cf * CFrame.new(2.6, 0.2, 0), color, M.Fabric, OFF)
	Kit.sail(g, cf * CFrame.new(2.6, 0, 0) * CFrame.Angles(0, math.pi, 0), 0.5, { { -2, -4.6 }, { 0, -6.4 }, { 2, 4.5 }, { -2, 4.5 } }, color)
	Kit.sail(g, cf * CFrame.new(2.6, 0, 0) * CFrame.Angles(0, math.pi, 0), 0.5, { { 0, -6.4 }, { 2, -4.6 }, { 2, 4.5 }, { -2, 4.5 } }, color)
	turn(g, CFrame.new(at), { { 1.1, -0.6 }, { 1.1, 0.4 }, { 0.8, 0.7 }, { 0.5, 1.6 }, { 0.62, 1.8 }, { 0.4, 2 } }, rgb(150, 138, 186), M.Slate, 12)
	triangle(g, cf * CFrame.new(2.6, -4, 0) * CFrame.Angles(0, 0, math.pi), 4, 2.4, 0.25, color, M.Fabric, OFF)
	Kit.star(g, cf * CFrame.new(2.6, 0.8, -0.62), 1.5, 0.25, WARM, M.Neon, GHOST)
end

local LIGHT, MID, DARK = rgb(234, 222, 232), rgb(168, 152, 202), rgb(108, 94, 150)
local drawFloor, drawFountain
local function plaza(hub)
	Kit.single(hub, "Floor", CFrame.new(), drawFloor)
	Kit.single(hub, "Fountain", CFrame.new(), drawFountain)
	local pool = disc(hub, Vector3.zero, 14.8, 2.9, 0.5, rgb(96, 208, 255), M.Glass, { Name = "FountainWater", CanCollide = false, Transparency = 0.25, CastShadow = false })
	local spray = Instance.new("ParticleEmitter")
	spray.Name = "Spray"
	spray.Color = roblox.ColorSequence.new(rgb(220, 246, 255))
	spray.Size = roblox.NumberSequence.new(0.6, 1.8)
	spray.Transparency = roblox.NumberSequence.new(0.5, 1)
	spray.Lifetime = roblox.NumberRange.new(0.8, 1.5)
	spray.Speed = roblox.NumberRange.new(5, 9)
	spray.SpreadAngle = roblox.Vector2.new(50, 50)
	spray.Acceleration = v(0, -16, 0)
	spray.Rate = 24
	spray.LightEmission = 0.3
	spray.Parent = pool
	Kit.single(hub, "HubStar", CFrame.new(0, 21.4, 0), function(g) -- the star everything is named after, turned by the game
		local star = { CanCollide = false, CanTouch = false, CastShadow = false }
		Kit.star(g, CFrame.new(0, 21.4, 0), 8, 2.6, GOLD:Lerp(WHITE, 0.12), M.Neon, star)
		Kit.star(g, CFrame.new(0, 21.4, 0), 5.4, 3.4, rgb(255, 246, 206), M.Neon, star)
		local core = part(g, "Ball", Vector3.one * 3, CFrame.new(0, 21.4, 0), rgb(255, 250, 225), M.Neon, star)
		Kit.glow(core, rgb(255, 226, 140), 46, 1.6)
		for k = 0, 2 do -- rings of light around it
			local tilt = CFrame.new(0, 21.4, 0) * CFrame.Angles(0.5 + k * 0.5, k * 1.1, 0)
			for i = 0, 19 do
				if i % 5 < 3 then
					part(
						g,
						"Block",
						v(3.2, 0.35, 0.5),
						tilt * CFrame.Angles(0, i / 20 * math.pi * 2, 0) * CFrame.new(0, 0, -10 - k * 0.8),
						if k == 1 then rgb(130, 220, 255) else rgb(255, 236, 170),
						M.Neon,
						star
					)
				end
			end
		end
	end)
	Kit.text(
		Kit.billboard(Kit.anchor(hub, v(0, 35, 0), "Title"), v(36, 8.4, 0), Vector3.zero, 420),
		{ Name = "Label", Size = UDim2.fromScale(1, 1), Text = "STARFALL ISLES", TextColor3 = rgb(255, 232, 130) }
	)
end
function drawFloor(hub)
	disc(hub, Vector3.zero, 66, 0.35, 2, DARK, M.Cobblestone, { Form = "smooth" })
	disc(hub, Vector3.zero, 63.5, 0.6, 2, MID, M.Pavement)
	-- rings of real tiles
	for _, def in
		{
			{ 59.5, 7, 46, LIGHT, rgb(206, 190, 220) },
			{ 50.5, 6, 38, rgb(212, 196, 226), rgb(228, 214, 232) },
			{ 43, 5, 34, rgb(255, 222, 140), rgb(250, 206, 110) },
			{ 35, 6.6, 26, LIGHT, rgb(206, 190, 224) },
			{ 27, 6, 20, rgb(186, 170, 216), rgb(222, 208, 232) },
		}
	do
		ring(v(0, 0.45, 0), def[1], def[3], function(cf, i)
			part(hub, "Block", v(def[1] * math.pi * 2 / def[3] - 0.45, 0.62, def[2]), cf, if i % 2 == 0 then def[4] else def[5], M.Marble, GHOST)
		end)
	end
	for i = 0, 7 do -- star rays pointing out of the fountain
		local at = CFrame.new(0, 0.72, 0) * CFrame.Angles(0, i * math.pi / 4, 0) * CFrame.new(0, 0, -20) * CFrame.Angles(-math.pi / 2, 0, 0)
		triangle(hub, at, 9, if i % 2 == 0 then 22 else 13, 0.3, if i % 2 == 0 then rgb(150, 130, 220) else GOLD, M.Marble, GHOST)
	end
end
function drawFountain(hub)
	-- the fountain
	disc(hub, Vector3.zero, 19.5, 1, 1.4, DARK:Lerp(WHITE, 0.2), M.Marble)
	disc(hub, Vector3.zero, 16.5, 2.4, 2.4, LIGHT, M.Marble, { Form = "off" })
	turn(hub, CFrame.new(), { { 17.4, 0.9 }, { 17.4, 1.3 }, { 16.6, 1.6 }, { 16.2, 2.4 }, { 16.8, 2.9 }, { 16.8, 3.2 } }, LIGHT, M.SmoothPlastic, 64)
	ring(v(0, 2.9, 0), 15.6, 24, function(cf, i)
		part(hub, "Block", v(4.2, 1.6, 2.2), cf, if i % 4 == 0 then GOLD else LIGHT:Lerp(DARK, 0.12), M.Marble)
		if i % 4 == 0 then
			Kit.star(hub, cf * CFrame.new(0, 0.86, 0) * CFrame.Angles(math.pi / 2, 0, 0), 0.8, 0.24, WHITE, M.Neon, GHOST)
		end
	end)
	disc(hub, Vector3.zero, 14.6, 2.55, 0.2, rgb(60, 150, 230), M.Neon, GHOST)
	disc(hub, Vector3.zero, 6.6, 6.4, 5, LIGHT, M.Marble, { Form = "off" })
	disc(hub, Vector3.zero, 8, 6.9, 0.9, GOLD, M.Marble, OFF)
	-- two bowls like open flowers on turned feet
	turn(
		hub,
		CFrame.new(),
		{ { 4.6, 1.6 }, { 4.6, 2.2 }, { 3.6, 2.8 }, { 2.6, 3.8 }, { 3.2, 4.4 }, { 2.8, 4.9 }, { 5, 5.6 }, { 7.6, 6.4 }, { 8.7, 7.3, 1.1 }, { 8.4, 7.5, 1.15 }, { 7.6, 7.1, 0.9 }, { 0, 6.4, 0.8 } },
		LIGHT,
		M.SmoothPlastic,
		72,
		12,
		0.07
	)
	turn(hub, CFrame.new(), { { 2.9, 4.2 }, { 3.5, 4.3 }, { 3.5, 4.6 }, { 2.9, 4.7 } }, GOLD, M.Metal, 32)
	turn(
		hub,
		CFrame.new(),
		{ { 2.2, 6.6 }, { 2.4, 7.4 }, { 1.5, 8.2 }, { 1.1, 9.4 }, { 1.5, 10.2 }, { 1.2, 10.8 }, { 2.6, 11.4 }, { 4, 12 }, { 4.7, 12.7, 1.1 }, { 4.5, 12.86, 1.15 }, { 4, 12.6, 0.9 }, { 0, 12.1, 0.8 } },
		LIGHT,
		M.SmoothPlastic,
		60,
		10,
		0.08
	)
	turn(hub, CFrame.new(), { { 1.5, 9.9 }, { 1.9, 10 }, { 1.9, 10.3 }, { 1.5, 10.4 } }, GOLD, M.Metal, 24)
	turn(hub, CFrame.new(), { { 0, 12.5 }, { 3.9, 12.6 } }, rgb(96, 208, 255), M.Neon, 32)
	disc(hub, Vector3.zero, 7.2, 7.1, 0.4, rgb(96, 208, 255), M.Neon, GHOST)
	disc(hub, Vector3.zero, 3.4, 12, 5.6, LIGHT, M.Marble, { Form = "off" })
	disc(hub, Vector3.zero, 4.4, 12.6, 0.9, GOLD, M.Marble, OFF)
	for i = 0, 7 do -- arcs of water
		local dir = CFrame.Angles(0, i * math.pi / 4 + 0.39, 0)
		local last
		local line = {}
		for k = 0, 5 do
			local t = k / 5
			local at = dir * v(0, 7 + 9 * t - 13.4 * t * t, -(7 + t * 5.6))
			if last then
				rod(hub, last, at, 0.75 - t * 0.25, rgb(190, 236, 255), M.Glass, { CanCollide = false, CanTouch = false, CastShadow = false, Transparency = 0.25, Form = "off" })
			end
			last = at
			table.insert(line, { at + v(0, 0.3, 0), 0.9 - t * 0.3 })
		end
		vine(hub, line, rgb(190, 236, 255), M.Glass, 7)
		part(hub, "Round", v(2.2, 0.5, 2.2), CFrame.new(last), WHITE, nil, { CanCollide = false, CanTouch = false, CastShadow = false, Transparency = 0.35 })
	end
end

local function boards(hub)
	local set = group("Boards", hub)
	for i, def in { { "Rarest", "✨ RAREST ROLLS" }, { "Rolls", "🎲 MOST ROLLS" }, { "Coins", "🪙 TOP COLLECTORS" }, { "Rebirths", "🌟 TOP REBIRTHS" } } do
		local cf = CFrame.lookAt(polar(-62 - (i - 1) * 24, 77, 10.6), v(0, 10.6, 0))
		local board = part(set, "Block", v(18, 17, 1), cf, rgb(40, 32, 66), M.SmoothPlastic, { Name = def[1] })
		local town = hub
		Kit.single(town, "BoardFrame", cf, function(hub)
			part(hub, "Block", v(24, 3, 6), cf * CFrame.new(0, -10, 0), rgb(206, 196, 228), M.Marble)
			part(hub, "Block", v(21, 1.4, 4.4), cf * CFrame.new(0, -8.4, 0), rgb(242, 236, 250), M.Marble)
			for side = -1, 1, 2 do
				part(hub, "Cylinder", v(19, 2, 2), cf * CFrame.new(side * 10.2, 0.8, 0) * UP, rgb(242, 236, 250), M.Marble, { Form = "off" })
				Dressing.column(hub, cf * CFrame.new(side * 10.2, -8, 0), 18.2, 1.05, rgb(242, 236, 250), nil, GOLD)
				part(hub, "Block", v(3, 1.1, 3), cf * CFrame.new(side * 10.2, 10.6, 0), GOLD, M.Metal, GHOST)
				part(hub, "Round", Vector3.one * 2.2, cf * CFrame.new(side * 10.2, 12.2, 0), WARM, M.Neon, GHOST)
			end
			part(hub, "Block", v(22.6, 1.3, 2.4), cf * CFrame.new(0, 9.5, 0), GOLD, M.Metal, GHOST)
			triangle(hub, cf * CFrame.new(0, 10.1, 0), 19, 5.6, 2, rgb(242, 236, 250), M.Marble, GHOST)
			Kit.star(hub, cf * CFrame.new(0, 12, -1.1), 1.8, 0.5, GOLD, M.Neon, GHOST)
		end)
		local gui = Kit.surface(board, Enum.NormalId.Front)
		Kit.text(gui, { Name = "Title", Size = UDim2.fromScale(0.94, 0.13), Position = UDim2.fromScale(0.03, 0.02), Text = def[2], TextColor3 = rgb(255, 226, 120) })
		local list = Instance.new("Frame")
		list.Name, list.BackgroundTransparency = "List", 1
		list.Size, list.Position = UDim2.fromScale(0.92, 0.82), UDim2.fromScale(0.04, 0.16)
		list.Parent = gui
		for row = 1, 10 do
			local frame = Instance.new("Frame")
			frame.Name = `Row{row}`
			frame.Size, frame.Position = UDim2.fromScale(1, 0.092), UDim2.fromScale(0, (row - 1) * 0.1)
			frame.BackgroundColor3 = if row == 1
				then rgb(214, 158, 42)
				elseif row == 2 then rgb(128, 134, 166)
				elseif row == 3 then rgb(168, 104, 66)
				elseif row % 2 == 0 then rgb(60, 50, 96)
				else rgb(74, 62, 114)
			frame.BorderSizePixel = 0
			frame.Parent = list
			local corner = Instance.new("UICorner")
			corner.CornerRadius = roblox.UDim.new(0.24, 0)
			corner.Parent = frame
			Kit.text(frame, { Name = "Player", Size = UDim2.fromScale(0.62, 0.8), Position = UDim2.fromScale(0.03, 0.1), Text = `{row}.`, TextXAlignment = Enum.TextXAlignment.Left })
			Kit.text(
				frame,
				{ Name = "Value", Size = UDim2.fromScale(0.29, 0.8), Position = UDim2.fromScale(0.68, 0.1), Text = "", TextColor3 = rgb(255, 235, 150), TextXAlignment = Enum.TextXAlignment.Right }
			)
		end
	end
end

local function crater(hub) -- where the Titan Meteor comes down
	local home = hub
	Kit.single(home, "Crater", CFrame.new(Config.METEOR_POS), function(hub)
		local arena = Config.METEOR_POS
		disc(hub, arena, 31, 0.62, 2, rgb(70, 60, 96), M.Slate)
		disc(hub, arena, 28.6, 0.8, 1.4, rgb(54, 46, 78), M.Basalt)
		disc(hub, arena, 20, 0.95, 1.2, rgb(90, 240, 255), M.Neon, GHOST)
		disc(hub, arena, 19.4, 1, 1.2, rgb(62, 54, 88), M.Basalt)
		for i = 0, 8 do -- glowing cracks
			local dir = CFrame.new(arena + v(0, 1, 0)) * CFrame.Angles(0, i * 0.698 + 0.3, 0)
			part(hub, "Block", v(0.7, 0.2, 8), dir * CFrame.new(0, 0, -6), rgb(110, 236, 255), M.Neon, GHOST)
			part(hub, "Block", v(0.6, 0.2, 6), dir * CFrame.new(1.6, 0, -12) * CFrame.Angles(0, 0.5, 0), rgb(110, 236, 255), M.Neon, GHOST)
			part(hub, "Block", v(0.5, 0.2, 5), dir * CFrame.new(-1.2, 0, -13) * CFrame.Angles(0, -0.45, 0), rgb(110, 236, 255), M.Neon, GHOST)
		end
		ring(arena, 29.6, 12, function(cf, i)
			local tall = 6 + i % 3 * 2.4
			local lean = cf * CFrame.new(0, tall / 2 - 0.6, 0) * CFrame.Angles(0.16, i * 0.3, 0)
			part(hub, "Block", v(3.4, tall, 3), lean, rgb(88, 76, 120), M.Slate)
			part(hub, "Block", v(3.6, 0.6, 3.2), lean * CFrame.new(0, tall * 0.2, 0), rgb(90, 240, 255), M.Neon, GHOST)
			Scenery.shard(hub, cf * CFrame.new(2.6, -0.4, 0.8) * CFrame.Angles(0.2, i, 0.2), 1, 3.4, rgb(120, 240, 255), M.Neon)
		end)
	end)
	Kit.text(
		Kit.billboard(Kit.anchor(hub, Config.METEOR_POS + v(0, 24, 0), "MeteorTimer"), v(26, 6, 0), Vector3.zero, 260),
		{ Name = "Label", Size = UDim2.fromScale(1, 1), Text = "☄️ Titan Meteor", TextColor3 = rgb(140, 240, 255) }
	)
end

local ROOFS = { rgb(222, 88, 80), rgb(76, 132, 206), rgb(94, 158, 104), rgb(226, 150, 62), rgb(146, 104, 200), rgb(70, 160, 164) }
local function town(hub)
	local walls = { PLASTER, rgb(255, 232, 206), rgb(232, 240, 250), rgb(250, 226, 226) }
	for k = 0, 10 do -- a quarter between every two streets
		local deg = 55 + k * 25
		local function facing(d, r, turn)
			local at = polar(d, r)
			return CFrame.lookAt(at, Vector3.zero) * CFrame.Angles(0, turn or 0, 0)
		end
		if k == 5 then
			windmill(hub, facing(deg, 134))
			D.tree(hub, facing(deg - 5.5, 116), 1.2, rgb(84, 176, 88), rgb(150, 214, 104))
			D.tree(hub, facing(deg + 6, 118), 1.1, rgb(74, 160, 84), rgb(140, 206, 104))
		else
			Hub.house(hub, facing(deg, 134, (k % 3 - 1) * 0.1), 1.05 + k % 3 * 0.08, ROOFS[k % 6 + 1], walls[k % 4 + 1], k % 2 == 0)
			if k % 2 == 1 then
				Hub.house(hub, facing(deg + 0.6, 160, math.pi), 0.92, ROOFS[(k + 3) % 6 + 1], walls[(k + 1) % 4 + 1], false)
			end
		end
		for side = -1, 1, 2 do -- gardens
			local kind = if (k + side) % 3 == 0 then "blossom" else "tree"
			D[kind](hub, facing(deg + side * 5.4, 151 + side * 4), rand(1.15, 1.45), rgb(80, 170, 86), rgb(146, 212, 104))
			D.bush(hub, facing(deg + side * 4.8, 122), rand(1.1, 1.4), rgb(84, 172, 88))
			flowerbed(hub, facing(deg + side * 5.6, 106), 9, 4, { Scenery.TOY[k % 5 + 1]:Lerp(WHITE, 0.25), rgb(255, 255, 255) })
		end
	end
	local stalls = { { 66, rgb(232, 74, 74), "fruit" }, { 89, rgb(76, 160, 255), "crystal" }, { 113, rgb(255, 170, 60), "fruit" }, { 138, rgb(150, 104, 220), "crystal" } }
	for _, def in stalls do
		Hub.stall(hub, CFrame.lookAt(polar(def[1], 81), Vector3.zero), def[2], def[3])
	end
	for k = 0, 11 do -- street lamps where each foundry street starts, benches between them
		local deg = 42.5 + k * 25
		for side = -1, 1, 2 do
			Isles.lamp(hub, polar(deg + side * 6, 90), WARM, rgb(74, 66, 104), 9, side > 0)
			Isles.lamp(hub, polar(deg + side * 3.2, 168), WARM, rgb(74, 66, 104), 8)
		end
	end
	for k = 0, 7 do
		local deg = 22.5 + k * 45
		Isles.lamp(hub, polar(deg, 64), WARM, rgb(74, 66, 104), 10, k % 2 == 0)
		if k ~= 3 and k ~= 4 then
			bench(hub, CFrame.lookAt(polar(deg + 12, 58), Vector3.zero))
		end
	end
	for k = 0, 23 do -- trees and hedges outside the streets
		local deg = 30 + k * 13
		local at = polar(deg, 246 + k % 2 * 6)
		local onStreet = math.abs((deg - 42.5 + 12.5) % 25 - 12.5)
		local ground = onStreet > 6.5 and Kit.grounded(at)
		if ground then
			D[if k % 3 == 0 then "palmlet" else "treelet"](hub, CFrame.new(ground), rand(1.2, 1.7), rgb(74, 160, 84), rgb(136, 208, 104))
		end
	end
	for _ = 1, 90 do
		local deg, r = rand(28, 332), rand(92, 240)
		local street = math.abs((deg - 42.5 + 12.5) % 25 - 12.5) * r * math.pi / 180
		local at = polar(deg, r)
		local ground = (if r > 172 then street > 33 else street > 9) and Kit.grounded(at)
		if ground then
			D[if rand(0, 1) > 0.3 then "flower" else "tuft"](
				hub,
				CFrame.new(ground),
				rand(0.9, 1.5),
				({ rgb(255, 130, 170), rgb(255, 224, 120), rgb(170, 140, 255), rgb(255, 255, 255) })[math.floor(rand(1, 4.99))]
			)
		end
	end
end

local function boulevard(hub) -- from the plaza to the first bridge
	local home = hub
	Kit.single(home, "Boulevard", CFrame.new(0, 0, 92), function(hub)
		for i = 0, 9 do
			for x = -1, 1 do
				part(
					hub,
					"Block",
					v(6, 0.8, 5.2),
					CFrame.new(x * 6.3, 0.12, 67 + i * 5.6),
					if (i + x) % 2 == 0 then rgb(236, 228, 246) else rgb(208, 198, 230),
					M.Pavement,
					Kit.as(`flags {1 + (i * 3 + x) % 3}`, GHOST)
				)
			end
		end
		for side = -1, 1, 2 do
			part(hub, "Block", v(1.4, 1.2, 56), CFrame.new(side * 10.4, 0.2, 92), rgb(150, 138, 186), M.Slate, SOFT)
		end
	end)
	for side = -1, 1, 2 do
		for i = 0, 2 do
			local z = 72 + i * 19
			Isles.lamp(home, v(side * 12.6, 0, z), WARM, rgb(74, 66, 104), 10, true)
			banner(home, v(side * 14.4, 0, z + 9), ({ rgb(120, 96, 230), rgb(236, 92, 140), rgb(70, 160, 230) })[i + 1], v(side * 14.4, 0, z + 60))
		end
		flowerbed(home, CFrame.new(side * 17.4, 0, 78) * CFrame.Angles(0, math.pi / 2, 0), 12, 4, { rgb(255, 150, 190), rgb(255, 226, 120) })
	end
end

local PILE, HEMP = rgb(116, 82, 60), rgb(236, 214, 168)
local function harbour(hub) -- two piers in the bay, with boats, crates and nets
	for side = -1, 1, 2 do
		local cf = Config.pierCFrame(side)
		local tip = cf * CFrame.new(0, 0, -Config.PIER_LENGTH + 4)
		Kit.single(hub, "Pier", cf, function(g)
			for i = -1, 12 do
				local tone = rgb(178, 130, 86):Lerp(if i % 2 == 0 then BLACK else WHITE, rand(0.02, 0.1))
				local at = cf * CFrame.new(rand(-0.3, 0.3), 0.1, -i * 3.1)
				part(g, "Block", v(11, 0.7, 2.9), at, tone, M.WoodPlanks, { Form = "boards x" })
			end
			for x = -1, 1, 2 do
				fine(g, "Block", v(0.8, 1, 42), cf * CFrame.new(x * 4, -0.7, -17), PILE, M.Wood, "smooth")
				local heads = {}
				for i = 0, 3 do
					local at = (cf * CFrame.new(x * 5.6, 0, -1 - i * 10.4)).Position
					rod(g, at - v(0, 22, 0), at + v(0, 2.6, 0), 1.5, PILE, M.Wood, SOFT)
					part(g, "Cylinder", v(0.8, 1.9, 1.9), CFrame.new(at + v(0, 1.6, 0)) * UP, HEMP, M.Fabric, OFF)
					for k = 0, 2 do -- three turns of rope
						turn(g, CFrame.new(at + v(0, 1.2 + k * 0.32, 0)), { { 0.74, -0.18 }, { 0.98, 0 }, { 0.74, 0.18 } }, HEMP, M.Fabric, 12)
					end
					turn(g, CFrame.new(at + v(0, 2.5, 0)), { { 0.94, 0 }, { 0.94, 0.22 }, { 0.5, 0.5 }, { 0, 0.56 } }, rgb(96, 92, 116), M.Metal, 12)
					table.insert(heads, at + v(0, 1.7, 0))
				end
				for i = 1, 3 do -- the ropes in between hang through
					local a, b = heads[i], heads[i + 1]
					vine(
						g,
						{ { a, 0.26 }, { a:Lerp(b, 0.25) - v(0, 0.75, 0), 0.26 }, { a:Lerp(b, 0.5) - v(0, 1, 0), 0.26 }, { a:Lerp(b, 0.75) - v(0, 0.75, 0), 0.26 }, { b, 0.26 } },
						HEMP,
						M.Fabric,
						6
					)
				end
			end
		end)
		Kit.single(hub, "PierHead", tip, function(g)
			part(g, "Block", v(24, 0.8, 16), tip * CFrame.new(0, 0.1, -4), rgb(172, 124, 82), M.WoodPlanks, { Form = "boards x" })
			for x = -1, 1, 2 do
				for z = -1, 1, 2 do
					local at = (tip * CFrame.new(x * 11, 0, -4 + z * 7)).Position
					rod(g, at - v(0, 22, 0), at + v(0, 3.4, 0), 1.7, PILE, M.Wood, SOFT)
					turn(g, CFrame.new(at + v(0, 3.3, 0)), { { 1.06, 0 }, { 1.06, 0.24 }, { 0.6, 0.56 }, { 0, 0.62 } }, rgb(96, 92, 116), M.Metal, 12)
					for k = 0, 2 do
						turn(g, CFrame.new(at + v(0, 1.6 + k * 0.32, 0)), { { 0.84, -0.18 }, { 1.08, 0 }, { 0.84, 0.18 } }, HEMP, M.Fabric, 12)
					end
				end
				-- cast iron bollards to tie the boats to
				turn(
					g,
					tip * CFrame.new(x * 11, 0.5, -4),
					{ { 0.8, 0 }, { 0.8, 0.2 }, { 0.46, 0.4 }, { 0.4, 1 }, { 0.72, 1.3 }, { 0.72, 1.6 }, { 0.4, 1.8 }, { 0, 1.84 } },
					rgb(74, 70, 96),
					M.Metal,
					14
				)
				-- a red and white lifebelt on the corner post
				local belt = tip * CFrame.new(x * 11, 2.2, 1.9)
				for k = 0, 7 do
					local a, b = k / 8 * math.pi * 2, (k + 1) / 8 * math.pi * 2
					local line = {}
					for n = 0, 3 do
						local t = a + (b - a) * n / 3
						table.insert(line, { belt * v(math.cos(t) * 1.15, math.sin(t) * 1.15, 0), 0.56 })
					end
					vine(g, line, if k % 2 == 0 then rgb(236, 74, 70) else WHITE, nil, 9)
				end
			end
			for i = 0, 3 do
				part(g, "Block", v(3, 3, 3), tip * CFrame.new(-8 + i % 2 * 3.4, 2 + i // 2 * 3, 1.4 - i * 0.2) * CFrame.Angles(0, i * 0.4, 0), rgb(176, 126, 82), M.WoodPlanks)
			end
			part(g, "Cylinder", v(3.6, 3, 3), tip * CFrame.new(8, 2.2, 1) * UP, rgb(142, 98, 66), M.Wood)
			for k = 0, 2 do -- a coil of rope
				turn(
					g,
					tip * CFrame.new(4.4, 0.5 + k * 0.42, 1.4),
					{ { 1.5 - k * 0.1, 0 }, { 1.24 - k * 0.1, 0.24, 0.7 }, { 1.5 - k * 0.1, 0.5 }, { 1.78 - k * 0.1, 0.24 }, { 1.5 - k * 0.1, 0, 0.7 } },
					HEMP,
					M.Fabric,
					18
				)
			end
		end)
		for x = -1, 1, 2 do
			Isles.lamp(hub, (tip * CFrame.new(x * 9.6, 0.5, -10)).Position, WARM, rgb(98, 70, 54), 7, x > 0)
		end
		if side > 0 then -- the boats at the other pier belong to the expeditions
			Isles.boat(hub, (tip * CFrame.new(11, 0, 19)).Position, 0.06, rgb(232, 74, 74))
			Isles.boat(hub, (tip * CFrame.new(17.5, 0, -4)).Position, 3.2, rgb(255, 196, 70))
		end
	end
end

-- where expeditions are planned: a lookout with a big telescope, and a table with the map of the world
local function tripOffice(hub)
	local home = group("TripOffice", hub)
	local cf = CFrame.lookAt(Config.TRIP_POS, Config.pierCFrame(-1).Position + v(4, 0, -6))
	local navy, brass, wood = rgb(44, 84, 150), rgb(236, 178, 84), rgb(176, 126, 82)
	Kit.single(home, "Lookout", cf, function(g)
		disc(g, cf.Position, 11, 0.5, 2.2, rgb(150, 138, 186), M.Slate, { Form = "bricks 1 2.6 0.2" })
		disc(g, cf.Position, 10, 0.75, 1.6, rgb(232, 224, 210), M.Pavement)
		-- the round tower, white with blue bands
		local tower = cf * CFrame.new(0, 0, 5)
		for i = 0, 3 do
			part(g, "Cylinder", v(3.4, 9.6 - i * 0.7, 9.6 - i * 0.7), tower * CFrame.new(0, 2.2 + i * 3.4, 0) * UP, if i % 2 == 0 then PLASTER else navy, M.SmoothPlastic)
		end
		part(g, "Block", v(3.2, 5.4, 0.8), tower * CFrame.new(0, 3.2, -4.6), rgb(112, 78, 56), M.WoodPlanks, Kit.as("boards y", GHOST))
		part(g, "Round", v(3.2, 2.4, 0.8), tower * CFrame.new(0, 5.9, -4.56), rgb(112, 78, 56), M.WoodPlanks, GHOST)
		part(g, "Ball", v(0.6, 0.6, 0.6), tower * CFrame.new(1, 3.2, -5.1), brass, M.Metal, GHOST)
		for side = -1, 1, 2 do
			part(g, "Cylinder", v(0.7, 2.2, 2.2), tower * CFrame.Angles(0, side * 0.75, 0) * CFrame.new(0, 8.6, -4.3) * Kit.FACING, brass, M.Metal, GHOST)
			part(g, "Cylinder", v(0.8, 1.6, 1.6), tower * CFrame.Angles(0, side * 0.75, 0) * CFrame.new(0, 8.6, -4.34) * Kit.FACING, rgb(255, 226, 140), M.Neon, GHOST)
		end
		disc(g, tower.Position, 6, 15.2, 0.9, wood, M.WoodPlanks) -- the balcony
		turn(g, tower, { { 5.3, 0.4 }, { 5.3, 1 }, { 4.9, 1.3 } }, rgb(150, 138, 186), M.Slate, 24)
		turn(g, tower, { { 3.5, 13.4, 0.7 }, { 4.2, 13.8 }, { 4.2, 14.1 }, { 5.6, 14.5 }, { 5.6, 14.8 }, { 6.2, 14.9 }, { 6.2, 15.24, 1.2 }, { 5.8, 15.26 } }, WHITE, M.SmoothPlastic, 28)
		for _, y in { 3.9, 7.3, 10.7 } do
			turn(g, tower, { { 4.4, y - 0.24 }, { 4.98 - y * 0.05, y - 0.2 }, { 4.98 - y * 0.05, y + 0.2 }, { 4.2, y + 0.24 } }, brass, M.Metal, 28)
		end
		for i = 0, 1 do
			fine(g, "Block", v(4.4 - i * 0.8, 0.5, 1.2), tower * CFrame.new(0, 0.9 + i * 0.42, -5.9 + i * 0.7), rgb(196, 188, 214), M.Slate, "smooth")
		end
		for i = 0, 11 do
			local at = tower * CFrame.Angles(0, i * math.pi / 6, 0) * CFrame.new(0, 0, 5.4)
			rod(g, (at * CFrame.new(0, 15, 0)).Position, (at * CFrame.new(0, 17.2, 0)).Position, 0.4, WHITE, nil, GHOST)
			part(g, "Block", v(3, 0.4, 0.4), at * CFrame.new(0, 17.2, 0), WHITE, nil, GHOST)
		end
		-- a brass telescope looks out over the bay
		local eye = tower * CFrame.new(0, 18.4, 0) * CFrame.Angles(0.32, 0, 0)
		rod(g, (tower * CFrame.new(0, 15, 0)).Position, (tower * CFrame.new(0, 18.4, 0)).Position, 0.9, rgb(84, 74, 118), M.Metal, GHOST)
		for i, def in { { 2.6, 1.7, 2.4 }, { 3, 2.2, -0.3 }, { 3, 2.8, -3.2 } } do
			part(g, "Cylinder", v(def[1], def[2], def[2]), eye * CFrame.new(0, 0, def[3]) * Kit.FACING, if i == 2 then navy else brass, M.Metal, GHOST)
		end
		turn(g, eye * CFrame.Angles(math.pi / 2, 0, 0), { { 0, 4.4 }, { 0.5, 4.3 }, { 0.62, 3.8 }, { 0.4, 3.5 }, { 0.85, 3.3 } }, brass, M.Metal, 16)
		part(g, "Cylinder", v(0.5, 3.3, 3.3), eye * CFrame.new(0, 0, -4.8) * Kit.FACING, brass, M.Metal, GHOST)
		part(g, "Cylinder", v(0.3, 2.6, 2.6), eye * CFrame.new(0, 0, -5) * Kit.FACING, rgb(150, 230, 255), M.Neon, GHOST)
		-- the map: sea, isles, a dotted route and pins
		local map = cf * CFrame.new(-6.4, 3.3, -3) * CFrame.Angles(0, -0.5, 0) * CFrame.Angles(0.5, 0, 0)
		for x = -1, 1, 2 do
			rod(g, (map * CFrame.new(x * 3, 0, 0)).Position, (map * CFrame.new(x * 3, 0, 0)).Position - v(0, 3.4, 0), 0.6, rgb(112, 78, 56), M.Wood, GHOST)
		end
		part(g, "Block", v(8.6, 0.5, 5.8), map, rgb(112, 78, 56), M.WoodPlanks, SOFT)
		part(g, "Block", v(8, 0.5, 5.2), map * CFrame.new(0, 0.1, 0), rgb(240, 220, 172), M.Fabric, GHOST)
		part(g, "Block", v(7.4, 0.5, 4.6), map * CFrame.new(0, 0.14, 0), rgb(92, 186, 214), nil, GHOST)
		for i, isle in { { -2.4, -1, 1.7 }, { 0.6, 0.9, 1.4 }, { 2.4, -0.9, 1.9 }, { -1.6, 1.4, 1 } } do
			part(g, "Round", v(isle[3], 0.4, isle[3] * 0.8), map * CFrame.new(isle[1], 0.4, isle[2]), Scenery.TOY[i % 5 + 1]:Lerp(rgb(120, 200, 100), 0.6), nil, GHOST)
		end
		for i = 0, 6 do
			part(g, "Block", v(0.44, 0.1, 0.16), map * CFrame.new(-2.2 + i * 0.7, 0.45, math.sin(i * 0.9) * 0.9) * CFrame.Angles(0, math.cos(i * 0.9), 0), rgb(232, 74, 74), nil, GHOST)
		end
		for i, pin in { { -2.4, -1 }, { 2.4, -0.9 } } do
			rod(g, (map * CFrame.new(pin[1], 0.4, pin[2])).Position, (map * CFrame.new(pin[1], 1.5, pin[2])).Position, 0.14, WHITE, nil, GHOST)
			part(g, "Ball", v(0.6, 0.6, 0.6), map * CFrame.new(pin[1], 1.6, pin[2]), if i == 1 then rgb(74, 218, 86) else rgb(232, 74, 74), nil, GHOST)
		end
		-- luggage that is ready to go
		for i, def in { { 5.4, 1.6, -3.4, 2.6, wood }, { 7.6, 1.6, -1.6, 2.4, rgb(196, 92, 84) }, { 6.2, 3.7, -2.8, 1.8, rgb(84, 150, 170) } } do
			part(g, "Block", v(def[4] * 1.3, def[4] * 0.9, def[4]), cf * CFrame.new(def[1], def[2], def[3]) * CFrame.Angles(0, i * 0.7, 0), def[5], M.Fabric, SOFT)
			part(g, "Block", v(def[4] * 0.3, def[4] * 0.94, def[4] * 1.04), cf * CFrame.new(def[1], def[2], def[3]) * CFrame.Angles(0, i * 0.7, 0), rgb(96, 66, 52), M.Fabric, GHOST)
		end
		-- a mast with signal flags
		rod(g, (tower * CFrame.new(3.4, 15, 0)).Position, (tower * CFrame.new(3.4, 27, 0)).Position, 0.5, WHITE, nil, GHOST)
		part(g, "Ball", v(1.1, 1.1, 1.1), tower * CFrame.new(3.4, 27.2, 0), brass, M.Metal, GHOST)
		for i = 0, 3 do
			Kit.triangle(g, tower * CFrame.new(3.4 - 1.6, 25.8 - i * 2.2, 0) * CFrame.Angles(0, 0, math.pi / 2), 1.9, 3, 0.16, Scenery.TOY[i + 1], M.Fabric, GHOST)
		end
	end)
	local top = (cf * CFrame.new(0, 27, 5)).Position
	local spot = Kit.anchor(home, (cf * CFrame.new(0, 3.6, -5)).Position, "Spot")
	Kit.text(Kit.billboard(spot, v(16, 4.4, 0), v(0, top.Y - 0.6, 0), 170), { Name = "Label", Size = UDim2.fromScale(1, 1), Text = "EXPEDITIONS", TextColor3 = rgb(150, 224, 255) })
end

-- an open workshop where charms are made: anvil, kiln and a cloth roof, on a round stone floor
local function forge(hub)
	local home = group("Forge", hub)
	local cf = CFrame.lookAt(Config.FORGE_POS, Vector3.zero)
	local stone, dark, copper = rgb(150, 138, 186), rgb(84, 74, 118), rgb(224, 140, 88)
	Kit.single(home, "Workshop", cf, function(g)
		disc(g, cf.Position, 11, 0.7, 2.4, stone:Lerp(BLACK, 0.2), M.Slate, { Form = "bricks 1 2.6 0.2" })
		disc(g, cf.Position, 9.4, 1, 1.6, stone:Lerp(WHITE, 0.2), M.Pavement)
		Kit.star(g, cf * CFrame.new(0, 1.06, -4.4) * CFrame.Angles(-math.pi / 2, 0, 0), 2.8, 0.2, rgb(214, 140, 255), M.Neon, GHOST)
		-- kiln with a chimney
		part(g, "Round", v(8.4, 9, 7.4), cf * CFrame.new(0, 3.4, 5.4), rgb(190, 116, 96), M.Brick, Kit.as("off", SOFT))
		for i, w in { 8.6, 8.4, 7.6, 6, 4.2 } do -- a beehive of bricks
			fine(g, "Cylinder", v(1.7, w, w), cf * CFrame.new(0, 1.2 + i * 1.5 - 0.7, 5.6) * UP, rgb(196, 120, 98), M.Brick, "bricks 0.8 1.6 0.14")
		end
		for i = -4, 4 do -- the arch around the fire
			local t = i / 4 * 1.5
			fine(g, "Block", v(1.05, 1.2, 1.4), cf * CFrame.new(math.sin(t) * 2.35, 2.7 + math.cos(t) * 2.3, 1.7) * CFrame.Angles(0, 0, -t), stone:Lerp(BLACK, 0.1 + i % 2 * 0.1), M.Slate, "-")
		end
		part(g, "Cylinder", v(9, 2.8, 2.8), cf * CFrame.new(0, 9.4, 6) * UP, rgb(172, 102, 86), M.Brick, Kit.as("bricks 0.7 1.4 0.12", SOFT))
		part(g, "Cylinder", v(0.9, 3.8, 3.8), cf * CFrame.new(0, 14, 6) * UP, dark, M.Slate, GHOST)
		part(g, "Round", v(4.2, 4.4, 1.4), cf * CFrame.new(0, 3, 2.1), dark, M.Slate, GHOST)
		local fire = part(g, "Round", v(3.2, 3.4, 1.5), cf * CFrame.new(0, 2.8, 1.9), rgb(255, 150, 60), M.Neon, Kit.as("flame", GHOST))
		part(g, "Round", v(1.8, 2.2, 1.6), cf * CFrame.new(0, 2.5, 1.7), rgb(255, 232, 140), M.Neon, Kit.as("flame", GHOST))
		Kit.glow(fire, rgb(255, 160, 80), 26, 1.8)
		-- anvil on a tree stump, with a hammer
		part(g, "Block", v(2.2, 1.6, 2), cf * CFrame.new(0, 1.8, -1.6), dark, M.Metal, Kit.as("off", SOFT))
		part(g, "Block", v(4, 1.1, 1.9), cf * CFrame.new(0, 3, -1.6), rgb(116, 112, 146), M.Metal, Kit.as("off", SOFT))
		part(g, "Wedge", v(1.4, 0.9, 1.7), cf * CFrame.new(2.7, 3.1, -1.6) * CFrame.Angles(math.pi, math.pi / 2, 0), rgb(116, 112, 146), M.Metal, OFF)
		fine(g, "Cylinder", v(1.3, 2.9, 2.9), cf * CFrame.new(0, 1.6, -1.6) * UP, rgb(142, 98, 66), M.Wood, "-")
		fine(g, "Block", v(6, 2, 1.7), cf * CFrame.new(0.2, 2.85, -1.6), rgb(116, 112, 146), M.Metal, "cut 0.1 -2.2,1;-2.2,0.1;-1.2,-0.1;-0.8,-0.5;-1.3,-1;1.3,-1;0.8,-0.5;1,0;2.2,0.3;3,0.86;2.9,1")
		vine(g, { { cf * v(1.7, 3.7, -2.3), 0.28 }, { cf * v(0.3, 4.4, -1.2), 0.26 } }, BEAM, M.Wood, 6)
		fine(g, "Block", v(0.9, 0.9, 1.7), cf * CFrame.new(0.2, 4.4, -1.1) * CFrame.Angles(0, 0.6, 0.4), rgb(150, 146, 176), M.Metal, "smooth")
		Scenery.shard(g, cf * CFrame.new(-0.3, 3.5, -1.6) * CFrame.Angles(0.1, 0.4, 0.2), 0.5, 1.7, rgb(214, 120, 255), M.Neon)
		-- posts, beams and a striped cloth roof
		for x = -1, 1, 2 do
			rod(g, (cf * CFrame.new(x * 7.4, 0, -4)).Position, (cf * CFrame.new(x * 7.4, 9.4, -4)).Position, 0.9, BEAM, M.Wood, SOFT)
			rod(g, (cf * CFrame.new(x * 7.4, 0, 5)).Position, (cf * CFrame.new(x * 7.4, 11.4, 5)).Position, 0.9, BEAM, M.Wood, SOFT)
			part(g, "Ball", v(1.5, 1.5, 1.5), cf * CFrame.new(x * 7.4, 9.9, -4), copper, M.Metal, GHOST)
		end
		for i = 0, 8 do
			if math.abs(i - 4) > 0.5 then
				part(
					g,
					"Block",
					v(1.86, 0.4, 11),
					cf * CFrame.new((i - 4) * 1.84, 10.6, 0.2) * CFrame.Angles(-0.2, 0, 0),
					if i % 2 == 0 then rgb(150, 92, 226) else rgb(255, 246, 236),
					M.Fabric,
					Kit.as("smooth", GHOST)
				)
			else
				part(g, "Block", v(1.86, 0.4, 7), cf * CFrame.new(0, 10.2, -1.8) * CFrame.Angles(-0.2, 0, 0), rgb(150, 92, 226), M.Fabric, GHOST)
			end
			part(
				g,
				"Round",
				v(1.84, 1.9, 0.6),
				cf * CFrame.new((i - 4) * 1.84, 8.9, -5.2),
				if i % 2 == 0 then rgb(150, 92, 226) else rgb(255, 246, 236),
				M.Fabric,
				Kit.as("cut 0.06 -0.92,0.95;-0.92,-0.2;-0.66,-0.7;-0.32,-0.9;0,-0.95;0.32,-0.9;0.66,-0.7;0.92,-0.2;0.92,0.95", GHOST)
			)
		end
		-- jars and crystals on a side table
		part(g, "Block", v(2.6, 2.6, 6), cf * CFrame.new(-6.4, 2.2, 0.6), rgb(172, 122, 80), M.WoodPlanks, SOFT)
		for i, color in { rgb(120, 236, 214), rgb(196, 110, 255), rgb(255, 214, 90) } do
			part(g, "Cylinder", v(1.4, 1.2, 1.2), cf * CFrame.new(-6.4, 4.2, -2.6 + i * 1.6) * UP, color, M.Glass, { CanCollide = false, CanTouch = false, CastShadow = false, Transparency = 0.2 })
			part(g, "Ball", v(0.8, 0.8, 0.8), cf * CFrame.new(-6.4, 4.1, -2.6 + i * 1.6), color:Lerp(WHITE, 0.4), M.Neon, GHOST)
		end
		part(g, "Cylinder", v(2.6, 2.8, 2.8), cf * CFrame.new(6.2, 2.2, 0.8) * UP, rgb(142, 98, 66), M.Wood, SOFT)
		part(g, "Cylinder", v(0.3, 2.3, 2.3), cf * CFrame.new(6.2, 3.45, 0.8) * UP, rgb(96, 190, 236), M.Glass, GHOST)
	end)
	local spot = Kit.anchor(home, (cf * CFrame.new(0, 3.4, -3.4)).Position, "Spot")
	Kit.text(Kit.billboard(spot, v(16, 4.6, 0), v(0, 13.4, 0), 170), { Name = "Label", Size = UDim2.fromScale(1, 1), Text = "CHARM FORGE", TextColor3 = rgb(226, 178, 255) })
end
local function baitShop(hub) -- where the eastern pier begins
	local home = group("BaitShop", hub)
	local cf = CFrame.lookAt(v(58, 0, 116), v(36, 0, 124))
	Hub.stall(home, cf, rgb(48, 168, 196), "fruit")
	Kit.single(home, "Rods", cf, function(g)
		for i = 0, 2 do -- rods in a rack
			rod(
				g,
				(cf * CFrame.new(-8.6 - i * 0.7, 0, 0.6)).Position,
				(cf * CFrame.new(-7.6 - i * 1.2, 9.5, 2)).Position,
				0.24,
				({ rgb(226, 160, 90), rgb(90, 200, 160), rgb(230, 96, 120) })[i + 1],
				M.Wood,
				GHOST
			)
		end
		local fish = cf * CFrame.new(0, 13, -1.6)
		part(g, "Round", v(6, 3.4, 1.4), fish, rgb(66, 176, 255), nil, GHOST)
		part(g, "Round", v(4.6, 1.6, 1.44), fish * CFrame.new(-0.2, -0.7, 0), rgb(226, 246, 255), nil, GHOST)
		Kit.triangle(g, fish * CFrame.new(4.4, 0, 0) * CFrame.Angles(0, 0, math.pi / 2) * CFrame.new(0, -1.6, 0), 3.2, 2.6, 0.9, rgb(255, 170, 60), nil, GHOST)
		part(g, "Ball", v(0.9, 0.9, 0.9), fish * CFrame.new(-1.9, 0.5, -0.5), WHITE, nil, GHOST)
		part(g, "Ball", v(0.5, 0.5, 0.5), fish * CFrame.new(-2, 0.5, -0.86), BLACK, nil, GHOST)
	end)
	local spot = Kit.anchor(home, (cf * CFrame.new(0, 3.6, -5)).Position, "Spot")
	Kit.text(Kit.billboard(spot, v(14, 4, 0), v(0, 14.6, 0), 150), { Name = "Label", Size = UDim2.fromScale(1, 1), Text = "BAIT & RODS", TextColor3 = rgb(170, 230, 255) })
end

local function plots(map)
	local all = group("Plots", map)
	local s = Config.PLOT_SIZE
	for i = 1, Config.MAX_PLAYERS do
		local plot = group(`Plot{i}`, all)
		local cf = Config.plotCFrame(i)
		local home = plot
		Kit.single(home, "Yard", cf, function(plot)
			part(plot, "Block", v(s, 3, s), cf * CFrame.new(0, -1, 0), rgb(84, 88, 122), M.Concrete, { Form = "smooth" })
			part(plot, "Block", v(s - 4, 0.2, s - 4), cf * CFrame.new(0, 0.52, 0), rgb(120, 124, 158), M.DiamondPlate)
			part(plot, "Block", v(s - 16, 0.2, s - 16), cf * CFrame.new(0, 0.58, 0), rgb(98, 102, 136), M.Concrete, GHOST)
			for k = 0, 3 do -- rounded corner towers with a light on top
				local x, z = if k % 2 == 0 then -1 else 1, if k < 2 then -1 else 1
				local at = cf * CFrame.new(x * (s / 2 - 1.6), 0, z * (s / 2 - 1.6))
				part(plot, "Cylinder", v(6, 4.4, 4.4), at * CFrame.new(0, 1.4, 0) * UP, rgb(66, 68, 100), M.Metal, { Form = "off" })
				turn(plot, at, { { 2.7, -1.5 }, { 2.7, 0.9 }, { 2.4, 1.1 }, { 2.1, 1.5 }, { 2.05, 3 }, { 2.5, 3.4 }, { 2.6, 3.8 } }, rgb(78, 80, 116), M.Metal, 20)
				turn(plot, at, { { 1.9, 4.5 }, { 2, 4.7 }, { 0.5, 6.1 }, { 0.36, 6.5 }, { 0, 6.8 } }, rgb(206, 150, 78), M.Metal, 20)
				part(plot, "Cylinder", v(0.8, 4.8, 4.8), at * CFrame.new(0, 4.2, 0) * UP, rgb(255, 190, 80), M.Neon, GHOST)
				part(plot, "Round", v(3.6, 2.6, 3.6), at * CFrame.new(0, 4.9, 0), rgb(255, 214, 120), M.Neon, OFF)
			end
			for side = -1, 1, 2 do -- open on every side: a glowing kerb instead of a fence
				part(plot, "Block", v(0.9, 0.5, s - 7), cf * CFrame.new(side * (s / 2 - 0.8), 0.6, 0), rgb(255, 190, 80), M.Neon, GHOST)
				part(plot, "Block", v(2, 14, 2), cf * CFrame.new(side * 13.6, 7, -s / 2 + 1.5), rgb(66, 68, 100), M.Metal)
				part(plot, "Block", v(0.5, 12, 2.2), cf * CFrame.new(side * 12.5, 7, -s / 2 + 1.5), rgb(255, 190, 80), M.Neon, GHOST)
				part(plot, "Cylinder", v(9, 3, 3), cf * CFrame.new(side * 17, 4.4, -s / 2 + 1.8) * UP, rgb(150, 98, 82), M.Brick, Kit.as("bricks 0.9 1.8 0.14", GHOST))
				turn(plot, cf * CFrame.new(side * 17, 8.6, -s / 2 + 1.8), { { 1.5, 0 }, { 2, 0.3 }, { 2, 0.8 }, { 1.4, 1 }, { 1.2, 0.8, 0.3 }, { 0, 0.7, 0.2 } }, rgb(66, 68, 100), M.Metal, 16)
			end
			part(plot, "Block", v(s - 7, 0.5, 0.9), cf * CFrame.new(0, 0.6, s / 2 - 0.8), rgb(255, 190, 80), M.Neon, GHOST)
			part(plot, "Block", v(31, 6.8, 1.6), cf * CFrame.new(0, 15.4, -s / 2 + 1.8), rgb(66, 68, 100), M.Metal, GHOST)
			for k = -4, 4 do -- light bulbs along the top
				part(plot, "Ball", Vector3.one * 1.1, cf * CFrame.new(k * 3.4, 19.2, -s / 2 + 1.4), rgb(255, 232, 150), M.Neon, GHOST)
			end
			for side = -1, 1, 2 do -- a gear on each end of the sign
				local gear = cf * CFrame.new(side * 16.6, 15.4, -s / 2 + 1.2)
				part(plot, "Cylinder", v(1.2, 5.2, 5.2), gear * Kit.FACING, rgb(206, 150, 78), M.Metal, OFF)
				for t = 0, 5 do
					part(plot, "Block", v(1.5, 6.8, 1.1), gear * CFrame.Angles(0, 0, t * math.pi / 6), rgb(190, 136, 70), M.Metal, OFF)
				end
				part(plot, "Cylinder", v(1.4, 1.8, 1.8), gear * Kit.FACING, rgb(66, 68, 100), M.Metal, GHOST)
				local teeth = {}
				for t = 0, 11 do
					for k, def in { { -0.19, 2.7 }, { -0.12, 3.4 }, { 0.12, 3.4 }, { 0.19, 2.7 } } do
						local a = t / 12 * math.pi * 2 + def[1]
						table.insert(teeth, { v(math.cos(a) * def[2], math.sin(a) * def[2], 0) })
					end
				end
				fine(plot, "Block", v(6.8, 6.8, 1.1), gear, rgb(214, 156, 82), M.Metal, `cut 0.12 {Kit.path(teeth)}`)
				turn(plot, gear * CFrame.Angles(-math.pi / 2, 0, 0), { { 2.2, 0.5 }, { 2.2, 0.72 }, { 1.9, 0.78 }, { 1.8, 0.5 } }, rgb(166, 114, 62), M.Metal, 24)
			end
			part(plot, "Cylinder", v(0.5, 12.4, 12.4), cf * CFrame.new(0, 0.72, -14) * UP, rgb(66, 68, 100), M.Metal, GHOST)
		end)
		local sign = part(plot, "Block", v(28, 5.2, 1), cf * CFrame.new(0, 15.4, -s / 2 + 1), rgb(44, 36, 78), nil, { Name = "Sign", CanCollide = false })
		Kit.text(
			Kit.surface(sign, Enum.NormalId.Front),
			{ Name = "Label", Size = UDim2.fromScale(0.94, 0.8), Position = UDim2.fromScale(0.03, 0.1), Text = "Empty Foundry", TextColor3 = rgb(255, 226, 120) }
		)
		local collector = part(plot, "Cylinder", v(0.6, 10, 10), cf * CFrame.new(0, 0.8, -14) * UP, rgb(120, 255, 150), M.Neon, { Name = "Collector", CanCollide = false })
		Kit.text(Kit.billboard(collector, v(14, 5, 0), v(0, 6, 0), 110), { Name = "Label", Size = UDim2.fromScale(1, 1), Text = "", TextColor3 = rgb(255, 235, 130) })
	end
end

function Hub.build(map)
	Kit.reseed(20262)
	local hub = group("Hub", map)
	plaza(hub)
	local spawn = Instance.new("SpawnLocation")
	spawn.Size, spawn.CFrame = v(12, 0.6, 12), CFrame.new(Config.SPAWN_POS.X, 0.55, Config.SPAWN_POS.Z) * CFrame.Angles(0, math.pi, 0)
	spawn.Anchored, spawn.Neutral, spawn.Duration = true, true, 0
	spawn.Transparency, spawn.CanCollide = 1, false
	spawn.TopSurface = Enum.SurfaceType.Smooth
	spawn.Parent = hub
	disc(hub, v(Config.SPAWN_POS.X, 0, Config.SPAWN_POS.Z), 7, 0.92, 0.5, rgb(150, 230, 255), M.Neon, GHOST)
	disc(hub, v(Config.SPAWN_POS.X, 0, Config.SPAWN_POS.Z), 6.4, 0.96, 0.5, rgb(246, 242, 255), M.Marble, GHOST)
	Kit.star(hub, CFrame.new(Config.SPAWN_POS.X, 1, Config.SPAWN_POS.Z) * CFrame.Angles(-math.pi / 2, 0, 0), 4.8, 0.2, rgb(150, 230, 255), M.Neon, GHOST)
	crater(hub)
	boards(hub)
	boulevard(hub)
	town(hub)
	harbour(hub)
	tripOffice(hub)
	forge(hub)
	baitShop(hub)
	Races.club(hub)
	Isles.portal(hub, CFrame.lookAt(Config.RIFT_POS, Vector3.zero), "Rift", rgb(190, 80, 255), "THE RIFT")
	for world = 2, #Config.Worlds do
		Isles.portal(hub, Config.portalCFrame(world), `Portal{world}`, Config.Worlds[world].color, string.upper(Config.Worlds[world].name))
	end
	plots(map)
end
return Hub
