-- The sculpted versions of the foundry's machines (src/shared/MachineModel.luau draws the simple ones). The front is at
-- -Z. Most are drawn anew; the others keep their drawing and get pipes, bolts and plates on top.
local roblox = require("@lune/roblox")
local Kit = require("./kit")
local CFrame, Vector3, Color3, Enum = roblox.CFrame, roblox.Vector3, roblox.Color3, roblox.Enum
local v, rgb, M = Vector3.new, Color3.fromRGB, Enum.Material
local fine, turn, vine, UP, WHITE = Kit.fine, Kit.turn, Kit.vine, Kit.UP, Kit.WHITE
local BLACK = Color3.new()
local STEEL, IRON, BRASS, COPPER = rgb(150, 156, 180), rgb(70, 72, 94), rgb(255, 200, 88), rgb(222, 132, 82)
local OAK, FIRE, GLOW = rgb(160, 106, 68), rgb(255, 142, 48), rgb(255, 226, 130)
local Machines = {}

local function at(x, y, z)
	return CFrame.new(x, y, z)
end
local function tilt(x, y, z)
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end
local function spin(n, fn) -- calls fn(turned cframe, i) n times around the middle
	for i = 0, n - 1 do
		fn(CFrame.Angles(0, i / n * math.pi * 2, 0), i)
	end
end
local FLAT = tilt(-90, 0, 0) -- lays an upright shape down
local function box(g, size, cf, color, material, form)
	fine(g, "Block", size, cf, color, material, form or "-")
end
local function ball(g, size, cf, color, material)
	fine(g, "Round", size, cf, color, material, "-")
end
local function octagon(r, cut)
	return `{-r + cut},{-r};{r - cut},{-r};{r},{-r + cut};{r},{r - cut};{r - cut},{r};{-r + cut},{r};{-r},{r - cut};{-r},{-r + cut}`
end
local function gear(g, cf, r, n, thick, color) -- a cog facing the viewer
	local text = {}
	for i = 0, n - 1 do
		for _, o in { { 0.14, 0.8 }, { 0.3, 1 }, { 0.7, 1 }, { 0.86, 0.8 } } do
			local t = (i + o[1]) / n * math.pi * 2
			table.insert(text, string.format("%.3f,%.3f", math.sin(t) * r * o[2], math.cos(t) * r * o[2]))
		end
	end
	box(g, v(1, 1, thick), cf, color, M.Metal, `cut {thick * 0.2} {table.concat(text, ";")}`)
	turn(g, cf * tilt(-90, 0, 0), { { 0, -thick * 0.5 }, { r * 0.42, -thick * 0.5 }, { r * 0.36, thick * 0.9 }, { 0, thick } }, color:Lerp(WHITE, 0.35), M.Metal, 14)
end
local function glass(g, cf, outline, color, clear)
	local text, wide, low, high = {}, 0, math.huge, -math.huge
	for _, o in outline do
		wide, low, high = math.max(wide, o[1]), math.min(low, o[2]), math.max(high, o[2])
	end
	for i, o in outline do
		text[i] = string.format("%.3f,%.3f,1", o[1], o[2] - (low + high) / 2)
	end
	fine(g, "Cylinder", v(high - low, wide * 2, wide * 2), cf * at(0, (low + high) / 2, 0) * UP, color, M.Glass, `turn 22 0 0 {table.concat(text, ";")}`, { Transparency = clear or 0.55 })
end
local function pipe(g, w, color, points)
	local list = {}
	for i, p in points do
		list[i] = { v(p[1], p[2], p[3]), w }
	end
	vine(g, list, color, M.Metal, 10)
	for _, k in { 1, #points } do -- collars at both ends
		local p, q = points[k], points[if k == 1 then 2 else k - 1]
		local a, b = v(p[1], p[2], p[3]), v(q[1], q[2], q[3])
		local cf = CFrame.lookAt(a, b, if math.abs((b - a).Unit.Y) > 0.9 then v(1, 0, 0) else v(0, 1, 0)) * tilt(-90, 0, 0)
		turn(g, cf, { { 0, 0 }, { w * 0.86, 0 }, { w * 0.86, w * 0.42 }, { 0, w * 0.42 } }, color:Lerp(WHITE, 0.25), M.Metal, 10)
	end
end
local function dial(g, cf, r, color) -- a gauge
	turn(g, cf * FLAT, { { 0, 0 }, { r, 0 }, { r, r * 0.4 }, { r * 0.82, r * 0.5 }, { r * 0.8, r * 0.36 }, { 0, r * 0.36 } }, BRASS, M.Metal, 16)
	turn(g, cf * FLAT, { { 0, 0 }, { r * 0.8, 0 }, { r * 0.8, r * 0.4 }, { 0, r * 0.4 } }, rgb(255, 250, 236), nil, 16)
	box(g, v(r * 0.14, r * 0.7, r * 0.12), cf * CFrame.new(0, 0, -r * 0.44) * tilt(0, 0, 38) * at(0, r * 0.25, 0), color, nil, "smooth")
end
local function stack(g, cf, r, h, color, trim) -- a chimney
	turn(g, cf, {
		{ r * 1.3, 0, 0.8 },
		{ r * 1.3, h * 0.08 },
		{ r, h * 0.14 },
		{ r * 0.9, h * 0.8 },
		{ r * 1.25, h * 0.88 },
		{ r * 1.35, h },
		{ r * 0.95, h },
		{ r * 0.9, h * 0.86, 0.3 },
		{ 0, h * 0.84, 0.2 },
	}, color, M.Metal, 16)
	turn(g, cf, { { r * 0.94, h * 0.44 }, { r * 1.12, h * 0.46 }, { r * 1.12, h * 0.56 }, { r * 0.92, h * 0.58 } }, trim, M.Metal, 16)
end
local function door(g, cf, w, h, frame) -- an arched opening with a fire inside
	box(
		g,
		v(1, 1, 0.5),
		cf,
		frame,
		M.Metal,
		`cut 0.12 {-w - 0.35},{-h / 2 - 0.2};{w + 0.35},{-h / 2 - 0.2};{w + 0.35},{h * 0.18};{w * 0.75},{h * 0.52};0,{h * 0.66};{-w * 0.75},{h * 0.52};{-w - 0.35},{h * 0.18}`
	)
	box(g, v(1, 1, 0.5), cf * at(0, 0, -0.08), FIRE, M.Neon, `cut 0.05 {-w},{-h / 2};{w},{-h / 2};{w},{h * 0.12};{w * 0.6},{h * 0.38};0,{h * 0.48};{-w * 0.6},{h * 0.38};{-w},{h * 0.12}`)
	fine(g, "Round", v(w * 1.1, h * 0.8, 0.5), cf * at(0, -h * 0.06, -0.24), GLOW, M.Neon, "flame")
	for i = -1, 1 do
		box(g, v(0.14, h * 0.72, 0.16), cf * at(i * w * 0.55, -h * 0.14, -0.42), IRON, M.Metal, "smooth")
	end
end
local function ray(g, from, to, w, color)
	box(g, v(w, w, (to - from).Magnitude), CFrame.lookAt((from + to) / 2, to), color, M.Neon, "smooth")
end
local function gem(g, cf, w, h, color, material)
	fine(g, "Block", v(w, h, w), cf * at(0, h / 2, 0), color, material or M.Glass, "gem")
end
local function star(g, cf, size, thick, color, material)
	local text = {}
	for i = 0, 9 do
		local t, r = i * math.pi / 5, if i % 2 == 0 then size else size * 0.5
		text[i + 1] = string.format("%.3f,%.3f", math.sin(t) * r, math.cos(t) * r)
	end
	box(g, v(1, 1, thick), cf, color, material, `cut {thick * 0.32} {table.concat(text, ";")}`)
end
-- the platform under every machine: a stepped metal plate with bolts, a coloured edge and a small lamp at the front
local function plinth(g, c)
	box(g, v(1, 1, 0.7), at(0, 0.35, 0) * FLAT, IRON, M.Metal, `cut 0.12 {octagon(3.6, 0.9)}`)
	box(g, v(1, 1, 0.22), at(0, 0.78, 0) * FLAT, c, nil, `cut 0.08 {octagon(3.42, 0.86)}`)
	box(g, v(1, 1, 0.3), at(0, 0.98, 0) * FLAT, rgb(104, 108, 134), M.Metal, `cut 0.1 {octagon(3.2, 0.8)}`)
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			turn(g, at(x * 2.72, 1.12, z * 2.72), { { 0.26, 0 }, { 0.26, 0.14 }, { 0.15, 0.24 }, { 0, 0.25 } }, BRASS, M.Metal, 6)
		end
	end
end

local OWN = {}
OWN[1] = function(g, c) -- pebble press: a stone hammer that comes down on pebbles
	for x = -1, 1, 2 do
		box(g, v(0.9, 6.6, 1.3), at(x * 2.5, 4.3, 0.2), OAK, M.Wood)
		for _, y in { 2, 5.6 } do
			box(g, v(1.06, 0.4, 1.46), at(x * 2.5, y, 0.2), IRON, M.Metal, "smooth")
		end
	end
	box(g, v(6.8, 1.3, 1.9), at(0, 7.8, 0.2), OAK:Lerp(BLACK, 0.12), M.Wood)
	gear(g, at(0, 7.8, -1.05), 1.35, 10, 0.4, BRASS)
	turn(g, at(0, 5, 0.2), { { 0.42, 0 }, { 0.42, 2.4 } }, STEEL, M.Metal, 12)
	box(g, v(3.5, 1.9, 2.7), at(0, 4.7, 0.2), c, M.Slate, "rough")
	box(g, v(3.7, 0.34, 2.9), at(0, 5.6, 0.2), IRON, M.Metal, "smooth")
	turn(g, at(0, 1.1, 0), { { 2, 0, 0.8 }, { 2.3, 0.5 }, { 2.3, 0.9 }, { 1.95, 0.95 }, { 1.8, 0.6, 0.5 }, { 0, 0.5, 0.5 } }, rgb(116, 122, 146), M.Slate, 18)
	for i, p in { { 0, 0 }, { 1, 0.5 }, { -1, 0.4 }, { 0.5, -0.9 }, { -0.7, -0.9 }, { 0.2, 1 } } do
		ball(g, v(0.95, 0.7, 0.85), at(p[1], 1.95, p[2]) * tilt(i * 9, i * 50, 0), c:Lerp(WHITE, i % 3 * 0.22), M.Slate)
	end
	dial(g, at(2.5, 3.9, -0.5), 0.55, rgb(230, 70, 70))
end
OWN[2] = function(g, c) -- copper smelter: a brick oven with a copper hood
	for i, w in { 5.4, 5.3, 4.9, 4.2 } do
		fine(g, "Cylinder", v(1.15, w, w), at(0, 0.6 + i * 1.1, 0.4) * UP, rgb(196, 120, 98), M.Brick, "bricks 0.55 1.2 0.1")
	end
	turn(g, at(0, 5.4, 0.4), { { 2.3, 0, 0.7 }, { 2.4, 0.3 }, { 1.9, 0.9 }, { 1.1, 1.6 }, { 0.9, 2 }, { 0, 2 } }, c, M.Metal, 20)
	stack(g, at(0, 7.1, 0.4), 0.8, 3.2, c, BRASS)
	door(g, at(0, 2.6, -2.15), 1.15, 2.4, IRON)
	pipe(g, 0.6, c, { { 2.2, 2, 1.4 }, { 3, 2.4, 1.4 }, { 3.05, 5, 1.4 }, { 2.4, 6.3, 1 }, { 1, 6.6, 0.6 } })
	for i = 0, 2 do -- ingots
		box(g, v(1.5, 0.5, 0.7), at(-2.3 + i % 2 * 0.2, 1.38 + i * 0.5, -2) * tilt(0, i * 24 - 12, 0), c:Lerp(WHITE, 0.2), M.Metal, "smooth")
	end
	dial(g, at(2.1, 4.5, -1.5) * tilt(0, -48, 0), 0.5, rgb(230, 70, 70))
end
OWN[3] = function(g, c) -- shell grinder: a drum with ribs, turned by cogs, and a giant shell as its funnel
	for x = -1, 1, 2 do
		box(g, v(1, 1, 0.9), at(x * 2.3, 2.4, 0) * tilt(0, 90, 0), IRON, M.Metal, "cut 0.12 -2,-1.4;2,-1.4;1.1,0.6;0.7,1.5;-0.7,1.5;-1.1,0.6")
	end
	turn(g, at(-1.8, 3.8, 0) * tilt(0, 0, -90), {
		{ 0, 0 },
		{ 1.7, 0 },
		{ 2, 0.3 },
		{ 2, 0.7 },
		{ 1.86, 0.8, 0.8 },
		{ 1.86, 1.4, 0.8 },
		{ 2, 1.5 },
		{ 2, 2.1 },
		{ 1.86, 2.2, 0.8 },
		{ 1.86, 2.8, 0.8 },
		{ 2, 2.9 },
		{ 2, 3.3 },
		{ 1.7, 3.6 },
		{ 0, 3.6 },
	}, c, nil, 24)
	gear(g, at(2.75, 3.8, 0) * tilt(0, -90, 0), 1.7, 12, 0.44, BRASS)
	gear(g, at(2.75, 1.9, -1.7) * tilt(0, -90, 0), 0.85, 8, 0.44, COPPER)
	turn(g, at(0, 5.5, 0), { { 0.6, 0 }, { 0.7, 0.5 }, { 1.6, 1.6, 1 }, { 2.1, 2.9, 1.1 }, { 1.9, 2.9, 0.6 }, { 0.6, 1, 0.3 }, { 0, 0.9, 0.3 } }, rgb(255, 224, 204), nil, 40, 9, 0.1)
	for i, p in { { 0.4, 0.3 }, { -0.7, -0.2 }, { 0.1, -0.8 } } do
		ball(g, v(1, 1, 1) * (1.1 - i * 0.1), at(p[1], 8, p[2]), rgb(255, 244, 250), M.Marble)
	end
	turn(g, at(0, 1.1, -2.2), { { 0.9, 0 }, { 1.15, 0.7 }, { 1, 0.7 }, { 0.8, 0.45, 0.6 }, { 0, 0.45, 0.8 } }, OAK, M.Wood, 14)
	ball(g, v(1.6, 0.8, 1.6), at(0, 1.6, -2.2), rgb(255, 226, 232))
end
OWN[4] = function(g, c) -- amber refinery: honey-coloured amber in a big flask, with copper coils
	turn(g, at(0, 1.1, 0.2), { { 2.5, 0, 0.8 }, { 2.5, 0.5 }, { 2.1, 0.9 }, { 1.7, 1.1 }, { 0, 1.1 } }, COPPER, M.Metal, 22)
	glass(g, at(0, 2.1, 0.2), { { 1.4, 0 }, { 2.2, 0.7 }, { 2.5, 1.9 }, { 2.2, 3.1 }, { 1.2, 4 }, { 0.8, 4.6 }, { 0.8, 5.3 }, { 0, 5.3 } }, rgb(255, 232, 180), 0.62)
	turn(g, at(0, 2.2, 0.2), { { 0, 0 }, { 1.3, 0 }, { 2.05, 0.7 }, { 2.3, 1.8, 1.05 }, { 2.2, 2.3, 1.15 }, { 0, 2.4, 1.2 } }, c, M.Neon, 22)
	for i, p in { { 0.8, 4.9, -0.4 }, { -0.6, 5.2, 0.4 }, { 0.1, 5.7, 0 } } do
		ball(g, v(1, 1, 1) * (0.62 - i * 0.1), at(p[1], p[2], p[3]), GLOW, M.Neon)
	end
	turn(g, at(0, 7.3, 0.2), { { 1.05, 0 }, { 1.05, 0.5 }, { 0.7, 0.7 }, { 0.5, 1.2 }, { 0, 1.2 } }, COPPER, M.Metal, 16)
	pipe(g, 0.44, COPPER, { { 0.3, 8.2, 0.2 }, { 1.6, 8.7, 0.2 }, { 2.9, 8, 0.2 }, { 3, 6.6, 0.5 }, { 2.8, 5.4, 0.2 }, { 3.1, 4.4, -0.2 }, { 2.8, 3.2, 0.1 }, { 2.9, 2, -0.4 }, { 2.9, 1.1, -0.5 } })
	gem(g, at(-2.3, 1.1, -2) * tilt(6, 20, 14), 0.9, 1.7, c)
	gem(g, at(-1.5, 1.1, -2.5) * tilt(-8, 60, -12), 0.7, 1.1, GLOW)
	gem(g, at(1.4, 1.1, -2.5) * tilt(-6, 10, 10), 0.6, 1, c)
end
OWN[5] = function(g, c) -- cryo condenser: an ice crystal held by four frosty arms
	turn(g, at(0, 1.1, 0), { { 2.7, 0, 0.8 }, { 2.7, 0.7 }, { 2.3, 1 }, { 2.3, 1.5 }, { 1.6, 1.9 }, { 0, 1.9 } }, rgb(226, 238, 252), M.Metal, 24)
	turn(g, at(0, 1.9, 0), { { 2.34, 0 }, { 2.5, 0.1 }, { 2.5, 0.3 }, { 2.34, 0.4 } }, c, M.Neon, 24)
	gem(g, at(0, 2.8, 0), 2.4, 6, c)
	gem(g, at(1, 2.8, 0.5) * tilt(8, 40, -24), 1.2, 3, c:Lerp(WHITE, 0.4))
	gem(g, at(-0.9, 2.8, -0.6) * tilt(-14, 0, 20), 1.1, 2.6, c:Lerp(WHITE, 0.6))
	spin(4, function(cf)
		cf *= CFrame.Angles(0, math.pi / 4, 0)
		vine(g, { { cf * v(2.5, 1.2, 0), 0.8 }, { cf * v(3.1, 3.4, 0), 0.62 }, { cf * v(2.9, 5.6, 0), 0.5 }, { cf * v(2, 7, 0), 0.36 } }, STEEL, M.Metal, 8)
		ball(g, v(0.8, 0.8, 0.8), cf * at(1.95, 7.1, 0), c, M.Neon)
		for i = 0, 1 do -- icicles
			turn(g, cf * at(2.95 - i * 0.5, 5.4 + i * 1.1, 0) * tilt(180, 0, 0), { { 0.22, 0 }, { 0.12, 0.6 }, { 0, 1.1 } }, rgb(236, 250, 255), M.Ice, 7)
		end
		ball(g, v(1.7, 0.6, 1.5), cf * at(2.6, 1.2, 0), WHITE, M.Snow)
	end)
end
OWN[6] = function(g, c) -- magma engine: a boiler of black rock with glowing cracks and two pistons
	turn(g, at(0, 1.1, 0.2), { { 2.4, 0, 0.7 }, { 2.7, 0.8 }, { 2.6, 2.4 }, { 2, 3.6 }, { 1.5, 4 }, { 1.3, 3.8, 0.6 }, { 0, 3.7 } }, rgb(74, 62, 78), M.Slate, 18, 7, 0.05)
	turn(g, at(0, 4.6, 0.2), { { 0, 0 }, { 1.4, 0 }, { 1.3, 0.4 }, { 0, 0.6 } }, c, M.Neon, 16)
	for i, p in { { -0.6, 5.6, 0.4, 1.1 }, { 0.5, 6.4, 0, 0.8 }, { -0.1, 7.3, 0.3, 0.55 } } do
		ball(g, v(1, 1, 1) * p[4], at(p[1], p[2], p[3]), if i % 2 == 0 then GLOW else FIRE, M.Neon)
	end
	for i = 0, 6 do -- lava runs down
		local cf = at(0, 0, 0.2) * CFrame.Angles(0, i / 7 * math.pi * 2 + 0.2, 0)
		vine(
			g,
			{ { cf * v(0, 5, -1.5), 0.42 }, { cf * v(0.1, 4.3, -2.14), 0.36 }, { cf * v(-0.1, 3.2 - i % 3 * 0.3, -2.6), 0.3 }, { cf * v(0.05, 2.2 - i % 2 * 0.5, -2.72), 0.14 } },
			if i % 2 == 0 then FIRE else c,
			M.Neon,
			6
		)
	end
	for x = -1, 1, 2 do -- pistons
		turn(
			g,
			at(x * 2.75, 1.1, 1.6),
			{ { 0.95, 0, 0.8 }, { 0.95, 3 }, { 1.1, 3.1 }, { 1.1, 3.5 }, { 0.4, 3.7 }, { 0.36, 5.6 + x * 0.6 }, { 0.8, 5.7 + x * 0.6 }, { 0.8, 6.2 + x * 0.6 }, { 0, 6.3 + x * 0.6 } },
			STEEL,
			M.Metal,
			14
		)
		turn(g, at(x * 2.75, 2, 1.6), { { 0.98, 0 }, { 1.06, 0.1 }, { 1.06, 0.4 }, { 0.98, 0.5 } }, c, M.Neon, 14)
	end
	pipe(g, 0.5, IRON, { { -2.7, 2.6, 0.7 }, { -3, 2.4, -0.6 }, { -2.6, 1.9, -2 }, { -1.6, 1.4, -2.7 } })
end
OWN[7] = function(g, c) -- spore reactor: a giant glowing mushroom in a tank
	turn(g, at(0, 1.1, 0), { { 2.9, 0, 0.8 }, { 2.9, 0.7 }, { 2.6, 1 }, { 2.6, 1.3 }, { 0, 1.3 } }, IRON, M.Metal, 22)
	turn(g, at(0, 1.5, 0), { { 2.92, 0 }, { 3.04, 0.06 }, { 3.04, 0.26 }, { 2.92, 0.32 } }, c, M.Neon, 22)
	glass(g, at(0, 2.3, 0), { { 2.5, 0 }, { 2.6, 0.6 }, { 2.6, 3.6 }, { 2.2, 5 }, { 1.2, 5.8 }, { 0, 6 } }, rgb(214, 255, 210), 0.72)
	ball(g, v(4.4, 1.1, 4.4), at(0, 2.4, 0), rgb(110, 86, 74), M.Ground)
	turn(g, at(0, 2.6, 0), { { 0.8, 0 }, { 0.55, 0.9 }, { 0.6, 2.4 }, { 0, 2.6 } }, rgb(244, 236, 214), nil, 12)
	turn(g, at(0, 4.3, 0), { { 0.5, 0.3, 0.5 }, { 1.9, 0, 0.7 }, { 2.05, 0.5 }, { 1.6, 1.5 }, { 0.8, 2.1 }, { 0, 2.3 } }, c, nil, 22)
	for i, p in { { 0, 1.6, -1.4 }, { 1.1, 1.1, -1.4 }, { -1.2, 1.2, -1.2 }, { 0.5, 2, -0.7 }, { -0.5, 2.1, -0.4 } } do
		ball(g, v(0.62, 0.4, 0.62) * (1 + i % 2 * 0.3), at(p[1], 4.36 + p[2] * 0.96, p[3]) * tilt(-38, p[1] * -30, 0), rgb(252, 255, 214), M.Neon)
	end
	for i, p in { { 1.5, -1, 0.7 }, { -1.5, -0.8, 0.85 }, { -0.8, 1.6, 0.6 }, { 1.4, 1.2, 0.8 } } do
		turn(
			g,
			at(p[1], 2.6, p[2]),
			{ { 0.2, 0 }, { 0.16, p[3] * 1.4 }, { 0.62 * p[3], p[3] * 1.3 }, { 0.5 * p[3], p[3] * 1.8 }, { 0, p[3] * 2.1 } },
			if i % 2 == 0 then rgb(255, 120, 170) else rgb(120, 220, 255),
			nil,
			12
		)
	end
	turn(g, at(0, 8.2, 0), { { 0.9, 0 }, { 0.9, 0.4 }, { 0.5, 0.6 }, { 0.4, 1.2 }, { 0, 1.3 } }, STEEL, M.Metal, 14)
	pipe(g, 0.5, STEEL, { { 0, 9, 0 }, { 1.6, 9.2, 0.6 }, { 2.9, 8, 1.2 }, { 3.1, 5, 1.4 }, { 3, 2, 1.3 } })
end
OWN[8] = function(g, c) -- prism splitter: light goes in white and comes out in colours
	box(g, v(4.6, 1.3, 3.4), at(0, 1.75, 0), rgb(236, 232, 250), nil)
	box(g, v(4.8, 0.3, 3.6), at(0, 2.4, 0), BRASS, M.Metal, "smooth")
	for x = -1, 1, 2 do
		vine(g, { { v(x * 1.9, 2.3, 0), 0.5 }, { v(x * 2.6, 4.4, 0), 0.44 }, { v(x * 2.1, 6.8, 0), 0.36 }, { v(x * 0.9, 8.1, 0), 0.3 } }, BRASS, M.Metal, 8)
	end
	box(g, v(1, 1, 2.2), at(0, 5, 0), c:Lerp(WHITE, 0.35), M.Glass, "cut 0.2 -2,-1.7;2,-1.7;0,2.1")
	box(g, v(1, 1, 1.4), at(0, 4.8, 0), c, M.Neon, "cut 0.1 -1.1,-1;1.1,-1;0,1.1")
	turn(g, at(0, 7.9, 0), { { 0.3, 0 }, { 0.8, 0.3 }, { 0.8, 0.7 }, { 0, 1.2 } }, BRASS, M.Metal, 12)
	for i, color in { rgb(255, 96, 110), rgb(255, 186, 70), rgb(110, 236, 130), rgb(90, 180, 255), rgb(196, 120, 255) } do
		ray(g, v(0.9, 5, -0.3), v(3.5, 5.9 - i * 0.72, -1.2 + i * 0.1), 0.3, color)
	end
	ray(g, v(-3.4, 5.6, -0.4), v(-0.9, 5, -0.2), 0.34, WHITE)
	dial(g, at(-1.3, 1.75, -1.75), 0.44, c)
	dial(g, at(1.3, 1.75, -1.75), 0.44, c)
end
OWN[9] = function(g, c) -- gravity forge: rocks float around a dark star inside tilted rings
	turn(g, at(0, 1.1, 0), { { 2.6, 0, 0.7 }, { 2.7, 0.5 }, { 1.7, 1 }, { 1.2, 1.7 }, { 1.5, 2.1 }, { 1.3, 2.2 }, { 0, 1.8 } }, IRON, M.Metal, 20)
	turn(g, at(0, 2.9, 0), { { 0, 0 }, { 1.2, 0 }, { 0.9, 0.24 }, { 0, 0.3 } }, c, M.Neon, 16)
	ball(g, v(2.7, 2.7, 2.7), at(0, 6, 0), rgb(40, 32, 84), M.Metal)
	ball(g, v(1.4, 1.4, 1.4), at(-0.35, 6.4, -0.75), c:Lerp(WHITE, 0.3), M.Neon)
	for i, ring in { { 2.5, 16, 24, c }, { 3.2, -22, -16, BRASS } } do
		turn(
			g,
			at(0, 6, 0) * tilt(ring[2], 0, ring[3]),
			{ { ring[1] - 0.16, 0 }, { ring[1], -0.16 }, { ring[1] + 0.18, 0 }, { ring[1], 0.16 }, { ring[1] - 0.16, 0 } },
			ring[4],
			if i == 1 then M.Neon else M.Metal,
			34
		)
	end
	for i, p in { { 2.7, 3.9, -1 }, { -2.8, 4.6, -0.6 }, { 2.2, 8.2, 0.8 }, { -1.9, 8.4, -0.4 }, { 0.5, 3.7, -2.4 } } do
		box(g, v(0.95, 0.8, 0.85) * (0.8 + i % 3 * 0.24), at(p[1], p[2], p[3]) * tilt(i * 33, i * 57, i * 21), rgb(126, 124, 164), M.Slate, "rough")
	end
end
OWN[10] = function(g, c) -- star harvester: a dish that catches falling stars
	turn(g, at(0, 1.1, 0), { { 2.5, 0, 0.8 }, { 2.5, 0.6 }, { 1.4, 1.2 }, { 0.8, 2.2 }, { 0.7, 3.4 }, { 1, 3.8 }, { 0, 3.9 } }, rgb(92, 84, 150), M.Metal, 20)
	spin(3, function(cf)
		vine(g, { { cf * v(0.6, 3.4, 0), 0.4 }, { cf * v(1.9, 2.5, 0), 0.36 }, { cf * v(2.6, 1.1, 0), 0.42 } }, BRASS, M.Metal, 7)
	end)
	turn(
		g,
		at(0, 4.7, 0) * tilt(-20, 0, 0),
		{ { 0, 0, 0.7 }, { 1.2, 0.1 }, { 2.4, 0.7 }, { 3.3, 1.8, 1.1 }, { 3.15, 1.9, 1.1 }, { 2.2, 0.95, 0.9 }, { 1, 0.4, 0.75 }, { 0, 0.3, 0.7 } },
		rgb(236, 236, 252),
		M.Metal,
		26
	)
	turn(g, at(0, 4.7, 0) * tilt(-20, 0, 0), { { 3.16, 1.76 }, { 3.36, 1.7 }, { 3.44, 1.86 }, { 3.3, 1.98 }, { 3.16, 1.92 } }, BRASS, M.Metal, 26)
	star(g, at(0, 7.4, -0.9) * tilt(-10, 0, 8), 1.7, 0.8, c, M.Neon)
	for i, p in { { 2.4, 8.6, 0.2, 0.55 }, { -2.3, 9, -0.4, 0.7 }, { -2.9, 6.9, 0.3, 0.4 }, { 1.6, 9.9, 0, 0.35 } } do
		star(g, at(p[1], p[2], p[3]) * tilt(0, 0, i * 27), p[4], 0.3, GLOW, M.Neon)
	end
	for i = 0, 2 do -- jars full of light
		local x = -1.5 + i * 1.5
		glass(g, at(x, 1.15, -2.6), { { 0.5, 0 }, { 0.55, 0.2 }, { 0.55, 0.9 }, { 0.36, 1.1 }, { 0, 1.1 } }, WHITE, 0.6)
		ball(g, v(0.62, 0.62, 0.62), at(x, 1.65, -2.6), c, M.Neon)
		turn(g, at(x, 2.2, -2.6), { { 0.42, 0 }, { 0.42, 0.24 }, { 0, 0.26 } }, OAK, M.Wood, 10)
	end
end

local function ring(g, cf, r, w, color, material) -- a hoop lying flat on cf
	turn(g, cf, { { r - w, 0 }, { r, -w }, { r + w, 0 }, { r, w }, { r - w, 0 } }, color, material, 32)
end
local function petals(g, cf, n, size, reach, lift, color) -- petals around cf
	for i = 0, n - 1 do
		fine(g, "Round", v(size, size * 0.34, size * 1.7), cf * CFrame.Angles(0, i / n * math.pi * 2, 0) * at(0, 0, -reach) * tilt(lift, 0, 0), color:Lerp(WHITE, i % 2 * 0.18), nil, "-")
	end
end
OWN[11] = function(g, c) -- petal distillery: a flask of rose water under an open blossom
	turn(g, at(0, 1.1, 0), { { 2.2, 0, 0.8 }, { 2.2, 0.4 }, { 1.7, 0.8 }, { 1.5, 1.2 }, { 0, 1.2 } }, BRASS, M.Metal, 20)
	glass(g, at(0, 2, 0), { { 1.3, 0 }, { 2.3, 1 }, { 2.4, 2 }, { 1.8, 3.2 }, { 0.8, 4 }, { 0.7, 5.2 }, { 0, 5.2 } }, rgb(255, 226, 240), 0.62)
	turn(g, at(0, 2.1, 0), { { 0, 0 }, { 1.2, 0 }, { 2.1, 1 }, { 2.2, 1.7, 1.1 }, { 0, 1.8, 1.2 } }, c, M.Neon, 20)
	turn(g, at(0, 7, 0), { { 0.9, 0 }, { 0.9, 0.4 }, { 0.5, 0.7 }, { 0, 0.8 } }, BRASS, M.Metal, 14)
	petals(g, at(0, 7.9, 0), 8, 1.3, 1.6, 22, c)
	petals(g, at(0, 8.2, 0), 6, 1, 0.95, 46, c:Lerp(WHITE, 0.35))
	ball(g, v(1.1, 0.8, 1.1), at(0, 8.4, 0), GLOW, M.Neon)
	pipe(g, 0.4, BRASS, { { 1.8, 3.1, 0.9 }, { 2.9, 3.4, 1 }, { 3, 2, 0.4 }, { 2.6, 1.7, -1 }, { 2.4, 1.3, -1.9 } })
	glass(g, at(2.2, 1.12, -2.2), { { 0.6, 0 }, { 0.7, 0.3 }, { 0.6, 0.9 }, { 0.3, 1.2 }, { 0.3, 1.5 }, { 0, 1.5 } }, c, 0.3)
	petals(g, at(-2.2, 1.35, -2.2), 5, 0.7, 0.6, 14, c)
	ball(g, v(0.5, 0.4, 0.5), at(-2.2, 1.45, -2.2), GLOW, M.Neon)
end
OWN[12] = function(g, c) -- fossil crusher: the skull of a dinosaur bites on rocks
	local bone = rgb(246, 236, 212)
	box(g, v(1, 1, 4.6), at(0, 2.1, 0.3) * tilt(0, 0, 0), IRON, M.Metal, "cut 0.16 -3,-1;3,-1;2.5,0.5;-2.5,0.5")
	box(g, v(1, 1, 1), at(0, 2.9, -0.4) * FLAT, bone, nil, "cut 0.3 -2.1,-2;2.1,-2;1.7,1.6;0.9,2.5;-0.9,2.5;-1.7,1.6")
	fine(g, "Round", v(4.6, 3.4, 4.2), at(0, 6.5, 0.9), bone, nil, "-")
	fine(g, "Round", v(3.6, 2, 3.8), at(0, 5.7, -1.2), bone, nil, "-")
	for x = -1, 1, 2 do
		ball(g, v(1.2, 1.2, 0.9), at(x * 1.25, 6.8, -0.9), rgb(52, 40, 58))
		ball(g, v(0.6, 0.6, 0.6), at(x * 1.25, 6.8, -1.2), FIRE, M.Neon)
		ball(g, v(0.36, 0.5, 0.3), at(x * 0.4, 6.2, -2.9), rgb(52, 40, 58))
		vine(g, { { v(x * 1.9, 7.5, 1.4), 0.9 }, { v(x * 2.6, 8.6, 1.3), 0.6 }, { v(x * 2.7, 9.6, 0.6), 0.12 } }, bone:Lerp(OAK, 0.25), nil, 8)
		turn(g, at(x * 2.5, 3, 1.4), { { 0.5, 0 }, { 0.5, 1.6 }, { 0.34, 1.7 }, { 0.3, 3.4 } }, STEEL, M.Metal, 12)
		gear(g, at(x * 3, 3.4, 0.6) * tilt(0, -90 * x, 0), 1.1, 9, 0.4, BRASS)
	end
	for i = -2, 2 do
		local z = -2.6 + math.abs(i) * 0.36
		turn(g, at(i * 0.72, 5.3, z) * tilt(180, 0, 0), { { 0.32, 0 }, { 0.26, 0.4 }, { 0, 1.05 } }, WHITE, nil, 7)
		turn(g, at(i * 0.7 + 0.3, 3.3, z + 0.3), { { 0.3, 0 }, { 0.24, 0.36 }, { 0, 0.9 } }, WHITE, nil, 7)
	end
	for i, p in { { 0, 3.8, -0.8 }, { 1, 3.7, -0.4 }, { -0.9, 3.7, -0.3 } } do
		box(g, v(1, 0.8, 0.9), at(p[1], p[2], p[3]) * tilt(i * 20, i * 60, 0), c, M.Slate, "rough")
	end
end
OWN[13] = function(g, c) -- cannon foundry: a real cannon on wheels, still glowing
	local aim = at(0, 4.3, 0.8) * tilt(-68, 0, 0)
	turn(g, aim * at(0, -2.6, 0), {
		{ 0, -0.7 },
		{ 0.34, -0.6 },
		{ 0.34, -0.2 },
		{ 1, 0 },
		{ 1.5, 0.3 },
		{ 1.62, 0.9 },
		{ 1.62, 1.3 },
		{ 1.4, 1.4 },
		{ 1.34, 2.8 },
		{ 1.5, 2.9 },
		{ 1.5, 3.3 },
		{ 1.24, 3.4 },
		{ 1.14, 5.6 },
		{ 1.5, 6 },
		{ 1.62, 6.5 },
		{ 1.4, 6.7 },
		{ 0.95, 6.7 },
		{ 0.9, 6.2, 0.5 },
		{ 0, 6.1, 0.4 },
	}, c:Lerp(BLACK, 0.3), M.Metal, 22)
	for _, y in { -1.5, 0.5 } do
		turn(g, aim * at(0, y, 0), { { 1.4, -0.14 }, { 1.7, -0.14 }, { 1.7, 0.14 }, { 1.4, 0.14 } }, BRASS, M.Metal, 22)
	end
	turn(g, aim * at(0, 3.62, 0), { { 0, 0 }, { 0.88, 0 }, { 0.6, 0.3 }, { 0, 0.4 } }, FIRE, M.Neon, 14)
	for x = -1, 1, 2 do
		box(g, v(1, 1, 0.5), at(x * 1.75, 2.7, 0.7) * tilt(0, 90, 0), OAK, M.Wood, "cut 0.1 -2.4,-0.9;2.3,-0.9;1.9,0.4;0.6,1.3;-0.7,1.3;-2.4,0")
		turn(g, at(x * 2.6, 2.6, 0.4) * tilt(0, 0, 90), { { 1.16, -0.24 }, { 1.52, -0.24 }, { 1.52, 0.24 }, { 1.16, 0.24 }, { 1.16, -0.24 } }, OAK:Lerp(BLACK, 0.2), M.Wood, 20)
		turn(g, at(x * 2.6, 2.6, 0.4) * tilt(0, 0, 90), { { 0, -0.36 }, { 0.4, -0.36 }, { 0.4, 0.36 }, { 0, 0.36 } }, BRASS, M.Metal, 12)
		for i = 0, 3 do
			box(g, v(0.2, 2.5, 0.26), at(x * 2.6, 2.6, 0.4) * tilt(i * 45 + 10, 0, 0), OAK, M.Wood, "smooth")
		end
	end
	for i, p in { { -0.9, 0, -2.5 }, { 0.1, 0, -2.6 }, { -0.4, 0.8, -2.5 } } do
		ball(g, v(0.96, 0.96, 0.96), at(p[1] + 1.6, 1.6 + p[2], p[3]), if i == 3 then FIRE else IRON, if i == 3 then M.Neon else M.Metal)
	end
end
OWN[14] = function(g, c) -- toy assembler: building bricks, a crane and a wind-up key
	local colors = { c, rgb(70, 160, 255), rgb(255, 210, 70), rgb(96, 214, 110) }
	for i, b in { { -1.4, 2.1, 0.4, 2.7, 2 }, { 1.45, 2.1, 0.4, 2.7, 2 }, { 0, 4.1, 0.4, 3.3, 2 }, { -0.3, 6.1, 0.4, 2, 2 } } do
		box(g, v(b[4], b[5], 2.6), at(b[1], b[2], b[3]), colors[i])
		local n = if b[4] > 3 then 3 else 2
		for k = 0, n - 1 do
			for z = -1, 1, 2 do
				turn(
					g,
					at(b[1] + ((k + 0.5) / n - 0.5) * b[4], b[2] + b[5] / 2, b[3] + z * 0.66),
					{ { 0.4, -0.02 }, { 0.42, 0.28 }, { 0.36, 0.36 }, { 0, 0.36 } },
					colors[i]:Lerp(WHITE, 0.12),
					nil,
					14
				)
			end
		end
	end
	for x = -1, 1, 2 do -- a friendly face
		ball(g, v(0.5, 0.7, 0.3), at(-0.3 + x * 0.46, 6.2, -0.95), rgb(48, 40, 70))
		ball(g, v(0.18, 0.2, 0.2), at(-0.22 + x * 0.46, 6.36, -1.08), WHITE)
	end
	vine(g, { { v(-0.75, 5.62, -0.93), 0.14 }, { v(-0.3, 5.46, -0.96), 0.16 }, { v(0.15, 5.62, -0.93), 0.14 } }, rgb(48, 40, 70), nil, 5)
	vine(g, { { v(0.6, 6.1, 0.4), 0.36 }, { v(1.4, 6.1, 0.4), 0.36 } }, BRASS, M.Metal, 8)
	for y = -1, 1, 2 do
		ring(g, at(2.1, 6.1 + y * 0.62, 0.4) * tilt(90, 0, 0), 0.52, 0.2, BRASS, M.Metal)
	end
	turn(g, at(-2.6, 1.1, 2.3), { { 0.4, 0 }, { 0.3, 0.5 }, { 0.26, 7.4 }, { 0, 7.6 } }, rgb(255, 170, 60), nil, 10)
	vine(g, { { v(-2.6, 8.4, 2.3), 0.34 }, { v(-1.2, 9.4, 1.2), 0.34 }, { v(0.2, 9.3, 0.3), 0.3 } }, rgb(255, 170, 60), nil, 8)
	vine(g, { { v(0.2, 9.3, 0.3), 0.1 }, { v(0.2, 8.6, 0.3), 0.1 } }, IRON, M.Metal, 5)
	star(g, at(0.2, 8.1, 0.3), 0.62, 0.36, GLOW, M.Neon)
end
OWN[15] = function(g, c) -- clockwork loom: a tall clock whose cogs pull golden threads
	box(g, v(1, 1, 2.4), at(0, 4.8, 0.7), OAK, M.Wood, "cut 0.18 -2.4,-3.6;2.4,-3.6;2.4,2.2;1.6,3.2;0.7,3.7;0,3.9;-0.7,3.7;-1.6,3.2;-2.4,2.2")
	box(g, v(5.6, 0.8, 3), at(0, 1.6, 0.7), OAK:Lerp(BLACK, 0.25), M.Wood)
	local face = at(0, 6, -0.6)
	turn(g, face * FLAT, { { 0, 0 }, { 2, 0 }, { 2, 0.4 }, { 1.7, 0.5 }, { 1.66, 0.3 }, { 0, 0.3 } }, BRASS, M.Metal, 28)
	turn(g, face * FLAT, { { 0, 0 }, { 1.66, 0 }, { 1.66, 0.34 }, { 0, 0.34 } }, rgb(255, 250, 232), nil, 28)
	for i = 0, 11 do
		box(g, v(if i % 3 == 0 then 0.2 else 0.12, if i % 3 == 0 then 0.4 else 0.24, 0.14), face * tilt(0, 0, i * 30) * at(0, 1.34, -0.38), rgb(70, 52, 66), nil, "smooth")
	end
	box(g, v(0.2, 1.3, 0.14), face * at(0, 0, -0.46) * tilt(0, 0, 24) * at(0, 0.5, 0), rgb(70, 52, 66), nil, "smooth")
	box(g, v(0.24, 0.9, 0.14), face * at(0, 0, -0.46) * tilt(0, 0, -76) * at(0, 0.36, 0), rgb(70, 52, 66), nil, "smooth")
	gear(g, at(-2.6, 3.2, -1), 1.3, 10, 0.4, c)
	gear(g, at(2.7, 7.6, -0.3), 1, 8, 0.4, COPPER)
	gear(g, at(2.6, 2.6, -1), 0.8, 8, 0.4, BRASS)
	vine(g, { { v(0, 3.8, -0.7), 0.12 }, { v(0.3, 2.6, -0.8), 0.12 } }, BRASS, M.Metal, 5) -- the pendulum
	ball(g, v(0.8, 0.8, 0.3), at(0.36, 2.4, -0.85), BRASS, M.Metal)
	for i = 0, 5 do
		vine(g, { { v(-1.7 + i * 0.2, 3.1, -1.2), 0.07 }, { v(-0.2 + i * 0.44, 1.7, -2.4), 0.07 } }, GLOW, M.Neon, 4)
	end
	fine(g, "Cylinder", v(3.4, 0.7, 0.7), at(0.9, 1.5, -2.4), rgb(236, 96, 120), M.Fabric, "-")
end
OWN[16] = function(g, c) -- windmill mill: a stone tower with a thatched cap and cloth sails
	turn(g, at(0, 1.1, 0.7), { { 2.4, 0, 0.8 }, { 2.4, 0.4 }, { 2.1, 0.5 }, { 1.6, 4.6 }, { 1.8, 4.7 }, { 1.8, 5 }, { 0, 5 } }, rgb(250, 244, 232), nil, 18)
	fine(g, "Cylinder", v(1.1, 4.9, 4.9), at(0, 1.6, 0.7) * UP, rgb(168, 160, 172), M.Slate, "bricks 0.5 1.1 0.1")
	turn(g, at(0, 6, 0.7), { { 1.8, 0, 0.6 }, { 2.3, 0.1 }, { 1.9, 0.9 }, { 1.2, 1.9 }, { 0.4, 2.7 }, { 0, 2.9 } }, c:Lerp(rgb(220, 120, 60), 0.4), nil, 20, 10, 0.05)
	ball(g, v(0.5, 0.5, 0.5), at(0, 9, 0.7), BRASS, M.Metal)
	door(g, at(0, 2.3, -1.45), 0.7, 1.7, OAK)
	fine(g, "Cylinder", v(0.3, 1, 1), at(0, 4.5, -1.1) * CFrame.Angles(0, math.pi / 2, 0), GLOW, M.Neon, "-")
	turn(g, at(0, 6.6, -1) * FLAT, { { 0.3, -1 }, { 0.3, 0.9 }, { 0.6, 0.9 }, { 0.6, 1.3 }, { 0, 1.6 } }, BRASS, M.Metal, 12)
	for i = 0, 3 do
		local arm = at(0, 6.6, -2.1) * tilt(0, 0, i * 90 + 22)
		box(g, v(0.22, 3.9, 0.2), arm * at(0, 2, 0), OAK, M.Wood, "smooth")
		Kit.sail(g, arm * at(0.62, 2.4, -0.04), 0.16, { { -0.5, -1.4 }, { 0.5, -1.4 }, { 0.5, 1.4 }, { -0.5, 1.4 } }, WHITE, if i % 2 == 0 then c else rgb(236, 110, 96))
		for k = 0, 2 do
			box(g, v(1.1, 0.1, 0.12), arm * at(0.6, 1 + k * 1.4, 0.06), OAK, M.Wood, "smooth")
		end
	end
	for x = -1, 1, 2 do -- sacks of flour
		turn(g, at(x * 2.3, 1.1, -2), { { 0.6, 0, 0.7 }, { 0.8, 0.5 }, { 0.6, 1.1 }, { 0.26, 1.3 }, { 0.42, 1.6 }, { 0, 1.6 } }, rgb(232, 212, 172), M.Fabric, 12, 6, 0.05)
	end
end
OWN[17] = function(g, c) -- ticket machine: a carnival booth with a striped awning and light bulbs
	box(g, v(5.2, 5.4, 3.6), at(0, 3.8, 0.6), c:Lerp(BLACK, 0.12))
	box(g, v(5.6, 0.7, 4), at(0, 1.4, 0.6), BRASS, M.Metal)
	box(g, v(5.6, 0.5, 4), at(0, 6.6, 0.6), BRASS, M.Metal)
	for i = 0, 6 do
		box(g, v(0.84, 0.26, 2), at((i - 3) * 0.84, 6, -1.8) * tilt(-24, 0, 0), if i % 2 == 0 then c else WHITE, M.Fabric, "smooth")
		ball(g, v(0.84, 0.8, 0.3), at((i - 3) * 0.84, 5.45, -2.7), if i % 2 == 0 then c else WHITE, M.Fabric)
	end
	box(g, v(3.4, 1.7, 0.3), at(0, 4.2, -1.3), rgb(46, 34, 72), nil)
	box(g, v(3, 1.3, 0.2), at(0, 4.2, -1.42), rgb(255, 240, 160), M.Neon, "smooth")
	star(g, at(0, 4.2, -1.6), 0.52, 0.2, c, nil)
	box(g, v(2.2, 0.34, 0.5), at(0, 2.9, -1.3), IRON, M.Metal)
	vine(g, { { v(0, 2.9, -1.5), 0.1 }, { v(0, 2.7, -2), 0.1 } }, WHITE, nil, 4)
	for i = 0, 3 do -- the paper strip
		box(g, v(1.5, 0.1, 0.8), at(0, 2.72 - i * 0.42, -1.75 - i * 0.42 - (i % 2) * 0.08) * tilt(-46 + i * 10, 0, 0), if i % 2 == 0 then rgb(255, 214, 90) else rgb(255, 240, 200), nil, "smooth")
	end
	box(g, v(1, 1, 0.7), at(0, 8, 0.4), c, nil, "cut 0.14 -2.4,-1.2;2.4,-1.2;2.2,0;1.3,0.9;0,1.3;-1.3,0.9;-2.2,0")
	star(g, at(0, 8, -0.06), 0.9, 0.4, GLOW, M.Neon)
	for i = -4, 4 do
		local t = i / 4 * 1.25
		ball(g, v(0.32, 0.32, 0.32), at(math.sin(t) * 2.2, 6.95 + math.cos(t) * 2.1, 0), if i % 2 == 0 then GLOW else WHITE, M.Neon)
	end
end
OWN[18] = function(g, c) -- jade polisher: two grindstones turn a big jade
	for x = -1, 1, 2 do
		turn(g, at(x * 2.2, 4.1, 0) * tilt(0, 0, 90), { { 0, -0.6 }, { 1.9, -0.6 }, { 2.1, -0.4 }, { 2.1, 0.4 }, { 1.9, 0.6 }, { 0, 0.6 } }, rgb(180, 176, 188), M.Slate, 22)
		turn(g, at(x * 2.2, 4.1, 0) * tilt(0, 0, 90), { { 0, -0.86 }, { 0.8, -0.86 }, { 0.9, -0.6 }, { 0.9, 0.6 }, { 0.8, 0.86 }, { 0, 0.86 } }, BRASS, M.Metal, 16)
		box(g, v(1, 1, 0.5), at(x * 3.05, 2.8, 0) * tilt(0, 90, 0), OAK, M.Wood, "cut 0.1 -1.7,-1.7;1.7,-1.7;0.6,1.8;-0.6,1.8")
	end
	gem(g, at(0, 2.5, 0) * tilt(0, 30, 6), 1.8, 4, c)
	gem(g, at(0, 5.6, 0) * tilt(180, 30, 6), 1.7, 2.6, c)
	ring(g, at(0, 4.3, 0), 1.2, 0.12, GLOW, M.Neon)
	box(g, v(1, 1, 1.4), at(0, 8.1, 0), c:Lerp(BLACK, 0.2), nil, "cut 0.12 -3.4,0.5;-2.6,-0.2;-1,-0.5;1,-0.5;2.6,-0.2;3.4,0.5;1.6,0.4;0,0.9;-1.6,0.4")
	for x = -1, 1, 2 do
		turn(g, at(x * 1.9, 5.8, 1.2), { { 0.26, -4.7 }, { 0.26, 2 } }, rgb(200, 60, 60), nil, 10)
		vine(g, { { v(x * 2.9, 8.2, 0), 0.06 }, { v(x * 2.9, 7.4, 0), 0.06 } }, BRASS, M.Metal, 4)
		ball(g, v(0.7, 0.9, 0.7), at(x * 2.9, 7, 0), rgb(255, 110, 80), M.Neon)
	end
	turn(g, at(0, 1.1, -2.2), { { 0.8, 0 }, { 1.2, 0.5 }, { 1.1, 0.6 }, { 0.7, 0.3, 0.6 }, { 0, 0.3, 0.6 } }, rgb(200, 60, 60), nil, 16)
	for i = 0, 2 do
		gem(g, at(i * 0.5 - 0.5, 1.4, -2.2) * tilt(i * 20 - 20, i * 40, 0), 0.5, 0.8, c)
	end
end
OWN[20] = function(g, c) -- dragonfire kiln: a dragon's head made of bricks
	for i, w in { 5.6, 6, 5.8, 5, 3.6 } do
		fine(g, "Cylinder", v(1.05, w, w), at(0, 0.62 + i * 1, 0.9) * UP, c:Lerp(BLACK, 0.14), M.Brick, "bricks 0.5 1.15 0.1")
	end
	fine(g, "Round", v(4.2, 2.2, 3.8), at(0, 4.6, -1.3), c, nil, "-") -- snout
	fine(g, "Round", v(3.8, 1.3, 3.4), at(0, 1.9, -1.4), c:Lerp(BLACK, 0.1), nil, "-") -- jaw
	fine(g, "Round", v(3, 1.9, 2), at(0, 3.1, -1.5), FIRE, M.Neon, "-")
	fine(g, "Round", v(1.7, 2, 0.8), at(0, 3, -2.5), GLOW, M.Neon, "flame")
	for x = -1, 1, 2 do
		ball(g, v(1.3, 1.3, 1), at(x * 1.35, 5.8, -0.9), c:Lerp(BLACK, 0.2))
		ball(g, v(0.9, 0.9, 0.7), at(x * 1.4, 5.85, -1.3), GLOW, M.Neon)
		box(g, v(0.2, 0.8, 0.16), at(x * 1.42, 5.85, -1.66), rgb(50, 30, 40), nil, "smooth")
		ball(g, v(0.44, 0.34, 0.4), at(x * 0.6, 5.2, -2.95), rgb(70, 24, 34))
		vine(g, { { v(x * 1.2, 6.2, 0.8), 0.8 }, { v(x * 2.1, 7.6, 1.6), 0.56 }, { v(x * 2, 9, 1.5), 0.1 } }, rgb(255, 240, 214), nil, 8)
		for i = 0, 2 do
			turn(g, at(x * (0.5 + i * 0.55), 4, -2.9 + i * 0.44) * tilt(180, 0, 0), { { 0.24, 0 }, { 0.2, 0.3 }, { 0, 0.9 } }, WHITE, nil, 7)
			turn(g, at(x * (0.4 + i * 0.5), 2.2, -2.9 + i * 0.44), { { 0.22, 0 }, { 0.18, 0.24 }, { 0, 0.7 } }, WHITE, nil, 7)
		end
	end
	for i = 0, 2 do
		box(g, v(1, 1, 0.3), at(0, 6.4 - i * 0.7, 1.6 + i * 1) * tilt(0, 90, 0) * tilt(0, 0, 16), GLOW:Lerp(FIRE, 0.5), nil, "cut 0.08 -0.6,-0.6;0.6,-0.6;0.3,0.9")
	end
	stack(g, at(0, 5.8, 1.3), 0.7, 3, IRON, c)
end
OWN[21] = function(g, c) -- moon drill: a rocket-like drill on three legs that digs up cheese-yellow moon rock
	turn(g, at(0, 4.7, 0), { { 1, 0, 0.8 }, { 1.4, 0.3 }, { 1.5, 2.6 }, { 1.2, 3.7 }, { 0.5, 4.6 }, { 0.16, 5 }, { 0, 5.4 } }, rgb(240, 242, 252), M.Metal, 20)
	turn(g, at(0, 7.1, 0), { { 1.48, 0 }, { 1.58, 0.06 }, { 1.5, 0.5 }, { 1.36, 0.6 } }, rgb(255, 110, 96), nil, 20)
	turn(g, at(0, 6.2, -1.36) * FLAT, { { 0, 0 }, { 0.62, 0 }, { 0.62, 0.24 }, { 0.44, 0.3 }, { 0, 0.3 } }, BRASS, M.Metal, 16)
	ball(g, v(0.86, 0.86, 0.4), at(0, 6.2, -1.6), rgb(120, 220, 255), M.Neon)
	turn(
		g,
		at(0, 1.6, 0),
		{ { 0, 0 }, { 0.3, 0.6 }, { 0.5, 0.7 }, { 0.42, 1 }, { 0.7, 1.3 }, { 0.86, 1.4 }, { 0.74, 1.8 }, { 1, 2.1 }, { 1.16, 2.2 }, { 1.02, 2.6 }, { 1.2, 2.8 }, { 1.2, 3.1 }, { 0, 3.1 } },
		BRASS,
		M.Metal,
		18,
		3,
		0.08
	)
	spin(3, function(cf)
		vine(g, { { cf * v(0, 6.4, 1.2), 0.5 }, { cf * v(0, 5, 2.3), 0.44 }, { cf * v(0, 1.4, 2.9), 0.4 } }, STEEL, M.Metal, 8)
		turn(g, cf * at(0, 1.1, 2.9), { { 0.7, 0 }, { 0.6, 0.3 }, { 0, 0.4 } }, IRON, M.Metal, 12)
		vine(g, { { cf * v(0, 3.6, 2.5), 0.2 }, { cf * v(0, 4.3, 0.9), 0.2 } }, STEEL, M.Metal, 6)
	end)
	ball(g, v(2.6, 0.9, 2.6), at(0, 1.3, 0), rgb(214, 208, 222), M.Slate)
	for i, p in { { 1.5, -1.8, 1.1 }, { -1.6, -2, 0.9 }, { 0.2, -2.5, 0.7 } } do
		box(g, v(1, 0.8, 1) * p[3], at(p[1], 1.4, p[2]) * tilt(i * 12, i * 50, 0), if i == 2 then GLOW else rgb(214, 208, 222), M.Slate, "rough")
	end
end
OWN[19] = function(g, c) -- oracle pool: an eye in a golden ring sees the future in the water
	turn(g, at(0, 1.1, 0), { { 2.6, 0, 0.8 }, { 2.9, 0.3 }, { 2.4, 0.7 }, { 2.3, 1.1 }, { 3, 1.7 }, { 3, 2.1 }, { 2.6, 2.1 }, { 2.4, 1.7, 0.7 }, { 0, 1.6, 0.7 } }, rgb(246, 244, 252), M.Marble, 26)
	turn(g, at(0, 2.7, 0), { { 0, 0 }, { 2.6, 0 }, { 2.6, 0.28 }, { 0, 0.28 } }, c, M.Neon, 26)
	for i, r in { 0.9, 1.6 } do
		ring(g, at(0, 3.02, 0), r, 0.06, WHITE, M.Neon)
	end
	spin(4, function(cf)
		cf *= CFrame.Angles(0, math.pi / 4, 0)
		turn(g, cf * at(0, 1.1, 3), { { 0.55, 0 }, { 0.55, 0.3 }, { 0.36, 0.5 }, { 0.32, 4 }, { 0.5, 4.3 }, { 0.55, 4.6 }, { 0, 4.6 } }, rgb(246, 244, 252), M.Marble, 14, 7, 0.06)
		fine(g, "Round", v(0.6, 1, 0.6), cf * at(0, 6.2, 3), c, M.Neon, "flame")
	end)
	ball(g, v(2.5, 2.5, 2.5), at(0, 6.6, 0), WHITE)
	ball(g, v(1.5, 1.5, 0.9), at(0, 6.6, -0.98), c:Lerp(BLACK, 0.2))
	ball(g, v(0.8, 0.9, 0.5), at(0, 6.6, -1.34), rgb(46, 34, 72))
	ball(g, v(0.34, 0.34, 0.2), at(-0.24, 6.9, -1.52), WHITE, M.Neon)
	ring(g, at(0, 6.6, 0) * tilt(90, 0, 0), 1.75, 0.14, BRASS, M.Metal)
	for i = -2, 2 do
		vine(g, { { at(0, 6.6, 0) * tilt(0, 0, i * 26) * v(0, 1.8, 0), 0.24 }, { at(0, 6.6, 0) * tilt(0, 0, i * 26) * v(0, 2.7 - math.abs(i) * 0.2, 0), 0.06 } }, BRASS, M.Metal, 6)
	end
end
OWN[22] = function(g, c) -- scrap colossus: a robot that chews scrap metal
	box(g, v(1, 1, 3), at(0, 2.9, 0.4), c, M.Metal, "cut 0.3 -2.2,-1.8;2.2,-1.8;2.7,-0.2;2.5,1.5;1.7,2;-1.7,2;-2.5,1.5;-2.7,-0.2")
	door(g, at(0, 2.8, -1.2), 0.8, 1.5, IRON)
	turn(g, at(0, 4.8, 0.3), { { 0.8, 0 }, { 0.8, 0.3 }, { 0.6, 0.5 }, { 0.8, 0.7 }, { 0, 0.7 } }, IRON, M.Metal, 14)
	box(g, v(1, 1, 2.8), at(0, 6.7, 0.2), c:Lerp(WHITE, 0.2), M.Metal, "cut 0.3 -1.9,-1.3;1.9,-1.3;2.1,0.4;1.6,1.4;-1.6,1.4;-2.1,0.4")
	for x = -1, 1, 2 do
		turn(g, at(x * 0.85, 7, -1.16) * FLAT, { { 0, 0 }, { 0.7, 0 }, { 0.7, 0.3 }, { 0.54, 0.36 }, { 0.5, 0.2 }, { 0, 0.2 } }, IRON, M.Metal, 16)
		ball(g, v(1, 1, 0.5), at(x * 0.85, 7, -1.36), GLOW, M.Neon)
		ball(g, v(0.4, 0.44, 0.3), at(x * 0.78, 7, -1.56), rgb(60, 40, 50))
		turn(g, at(x * 2.05, 6.9, 0.2) * tilt(0, 0, x * -90), { { 0.6, 0 }, { 0.6, 0.3 }, { 0.3, 0.5 }, { 0, 0.5 } }, BRASS, M.Metal, 12)
		ball(g, v(1.5, 1.5, 1.5), at(x * 2.75, 4.2, 0.2), IRON, M.Metal)
		vine(g, { { v(x * 2.85, 4, 0.1), 0.8 }, { v(x * 3.2, 2.8, -0.4), 0.7 }, { v(x * 2.6, 2.2, -1.9), 0.62 } }, STEEL, M.Metal, 10)
		for k = -1, 1, 2 do
			vine(g, { { v(x * 2.6, 2.2, -1.9), 0.4 }, { v(x * 2.6 + k * 0.5, 2.4, -2.5), 0.3 }, { v(x * 2.6 + k * 0.2, 2.5, -3), 0.12 } }, BRASS, M.Metal, 6)
		end
	end
	box(g, v(2.2, 0.7, 0.4), at(0, 5.85, -1.2), IRON, M.Metal)
	for i = -2, 2 do
		box(g, v(0.3, 0.4, 0.2), at(i * 0.4, 5.85, -1.4), WHITE, nil, "smooth")
	end
	vine(g, { { v(0.5, 8, 0.3), 0.16 }, { v(0.7, 9.2, 0.3), 0.12 } }, IRON, M.Metal, 6)
	ball(g, v(0.5, 0.5, 0.5), at(0.72, 9.4, 0.3), rgb(255, 90, 80), M.Neon)
	stack(g, at(-1.4, 4.6, 1.8), 0.4, 3.4, IRON, c)
	for i, p in { { 0.2, 1.4, -2.6 }, { -1, 1.4, -2.9 }, { 1.2, 1.35, -2.9 } } do
		gear(g, at(p[1], p[2], p[3]) * tilt(70 + i * 12, i * 40, 0), 0.5, 7, 0.24, if i % 2 == 0 then COPPER else STEEL)
	end
end
OWN[28] = function(g, c) -- hourglass turbine: sand of light runs through a turned frame
	for _, y in { 1.1, 8 } do
		turn(g, at(0, y, 0), { { 2.6, 0, 0.8 }, { 2.8, 0.2 }, { 2.8, 0.5 }, { 2.4, 0.7 }, { 2.2, 0.9 }, { 0, 0.9 } }, OAK, M.Wood, 24)
		ring(g, at(0, y + 0.36, 0), 2.8, 0.1, BRASS, M.Metal)
	end
	glass(g, at(0, 2, 0), { { 1.5, 0 }, { 2, 0.7 }, { 1.9, 1.7 }, { 1, 2.6 }, { 0.3, 3 }, { 1, 3.4 }, { 1.9, 4.3 }, { 2, 5.3 }, { 1.5, 6 } }, WHITE, 0.66)
	turn(g, at(0, 2.02, 0), { { 0, 0 }, { 1.4, 0 }, { 1.8, 0.6 }, { 1.4, 1.1 }, { 0.4, 1.7 }, { 0, 1.8 } }, c, M.Neon, 18)
	turn(g, at(0, 5.1, 0), { { 0.18, 0 }, { 0.86, 0.4 }, { 1.7, 1.3 }, { 1.72, 1.5 }, { 0, 1.2 } }, c, M.Neon, 18)
	turn(g, at(0, 3.6, 0), { { 0.09, 0 }, { 0.12, 1.6 } }, GLOW, M.Neon, 8)
	ring(g, at(0, 5, 0), 0.5, 0.2, BRASS, M.Metal)
	spin(4, function(cf)
		cf *= CFrame.Angles(0, math.pi / 4, 0)
		turn(g, cf * at(0, 1.9, 2.3), { { 0.3, 0 }, { 0.2, 0.5 }, { 0.34, 1.2 }, { 0.18, 2 }, { 0.4, 3 }, { 0.4, 3.2 }, { 0.18, 4.2 }, { 0.34, 5 }, { 0.2, 5.7 }, { 0.3, 6.2 } }, BRASS, M.Metal, 10)
	end)
	for x = -1, 1, 2 do
		gear(g, at(x * 2.9, 4.9, 0) * tilt(0, x * -90, 0), 0.9, 9, 0.3, COPPER)
	end
end
OWN[23] = function(g, c) -- echo organ: polished pipes with mouths, a carved case and glowing keys
	for i = -3, 3 do
		local high = 7.6 - math.abs(i) * 1.05
		turn(
			g,
			at(i * 0.86, 2.4, 1.2),
			{ { 0.2, 0 }, { 0.38, 0.9 }, { 0.38, high - 2.4 }, { 0.44, high - 2.3 }, { 0.44, high - 2 }, { 0.3, high - 2 }, { 0.28, high - 2.5, 0.3 }, { 0, high - 2.5, 0.3 } },
			if i % 2 == 0 then BRASS else rgb(255, 224, 150),
			M.Metal,
			14
		)
		ball(g, v(0.44, 0.3, 0.16), at(i * 0.86, 3.7, 0.84), rgb(70, 40, 60))
	end
	box(g, v(1, 1, 1.4), at(0, 2.5, 1.2), c, nil, "cut 0.14 -3.3,-1.4;3.3,-1.4;3.3,0.3;2.4,0;1.2,0.5;0,0.2;-1.2,0.5;-2.4,0;-3.3,0.3")
	for x = -1, 1, 2 do
		turn(g, at(x * 3.05, 1.1, 1.2), { { 0.44, 0 }, { 0.34, 0.4 }, { 0.3, 4 }, { 0.5, 4.3 }, { 0, 4.6 } }, OAK, M.Wood, 12)
		ball(g, v(0.7, 0.7, 0.7), at(x * 3.05, 5.9, 1.2), c:Lerp(WHITE, 0.3), M.Neon)
	end
	box(g, v(5.4, 1.4, 2.2), at(0, 1.9, -0.8), c:Lerp(BLACK, 0.16))
	box(g, v(5.2, 0.3, 1.5), at(0, 2.74, -1.2) * tilt(-6, 0, 0), WHITE, nil)
	for i = 0, 8 do
		box(g, v(0.05, 0.1, 1.4), at(-2.1 + i * 0.52, 2.92, -1.2) * tilt(-6, 0, 0), rgb(150, 140, 170), nil, "smooth")
		if i % 7 ~= 2 and i % 7 ~= 6 then
			box(g, v(0.28, 0.24, 0.8), at(-2.1 + i * 0.52, 3, -0.9) * tilt(-6, 0, 0), rgb(48, 40, 66), nil, "smooth")
		end
	end
	for i, p in { { -1.8, 8.9, 0.3 }, { 1.7, 9.4, 0.4 }, { 2.7, 7.8, 0 } } do -- notes in the air
		ball(g, v(0.6, 0.46, 0.4), at(p[1], p[2], p[3]) * tilt(0, 0, 20), if i % 2 == 0 then GLOW else c, M.Neon)
		vine(g, { { v(p[1] + 0.24, p[2] + 0.06, p[3]), 0.12 }, { v(p[1] + 0.26, p[2] + 1.2, p[3]), 0.12 }, { v(p[1] + 0.7, p[2] + 0.9, p[3]), 0.1 } }, if i % 2 == 0 then GLOW else c, M.Neon, 5)
	end
end
OWN[24] = function(g, c) -- paper folder: a folded crane over a stack of coloured paper
	local red, blue = rgb(255, 120, 110), rgb(120, 190, 255)
	for i = 0, 4 do
		box(g, v(4.4, 0.24, 4), at(0, 1.26 + i * 0.26, 0) * tilt(0, i * 9 - 18, 0), ({ red, WHITE, blue, rgb(255, 214, 100), WHITE })[i + 1], nil, "smooth")
	end
	turn(g, at(0, 2.4, 0.3), { { 0.24, 0 }, { 0.16, 1.6 } }, BRASS, M.Metal, 8)
	local body = at(0, 4.9, 0.2)
	box(g, v(1, 1, 1.2), body * tilt(0, 90, 0), c, nil, "cut 0.05 -1.9,0.1;0,-1.2;1.9,0.1;0,0.9")
	box(g, v(1, 1, 0.34), body * at(0, 1.6, -2.1) * tilt(0, 90, 0), c, nil, "cut 0.04 -0.5,-1.6;0.5,-1.5;1.3,1.5;1,2.1") -- neck
	box(g, v(1, 1, 0.3), body * at(0, 3.4, -3.2) * tilt(0, 90, 0), red, nil, "cut 0.04 -0.6,0.36;0.5,0.5;0.4,-0.1;-0.9,-0.5")
	box(g, v(1, 1, 0.34), body * at(0, 1.4, 2.2) * tilt(0, 90, 0), c, nil, "cut 0.04 0.4,-1.6;-0.6,-1.5;-1.7,1.9") -- tail
	for x = -1, 1, 2 do
		local wing = body * at(x * 0.3, 0.6, 0) * tilt(0, 0, x * 32)
		Kit.sail(g, wing, 0, { { 0, 0, -1.6 }, { x * 4.2, 0.6, -0.5 }, { x * 3.4, 0.4, 1 }, { 0, 0, 1.6 } }, c)
		Kit.sail(g, wing * at(0, 0.05, 0), 0, { { x * 2.4, 0.36, -1 }, { x * 4.25, 0.64, -0.5 }, { x * 3.45, 0.44, 1 }, { x * 2.2, 0.3, 1.24 } }, red)
	end
	for i, p in { { 2.6, 1.2, -2.4, blue }, { -2.6, 1.2, -2.3, red } } do -- little boats
		box(g, v(1, 1, 0.5), at(p[1], p[2] + 0.4, p[3]) * tilt(0, i * 30, 0), p[4], nil, "cut 0.04 -0.9,0.2;-0.5,-0.4;0.5,-0.4;0.9,0.2;0.3,0.1;0,0.8;-0.3,0.1")
	end
end
OWN[25] = function(g, c) -- royal oven: a tiled oven with a three-storey cake and candles
	box(g, v(5.4, 3.9, 4.2), at(0, 3, 0.3), c)
	box(g, v(5.9, 0.5, 4.7), at(0, 5, 0.3), rgb(255, 246, 232), nil)
	box(g, v(5.8, 0.5, 4.6), at(0, 1.3, 0.3), BRASS, M.Metal)
	door(g, at(0, 2.9, -1.85), 1.3, 2.3, rgb(255, 246, 232))
	for x = -1, 1, 2 do
		turn(g, at(x * 2.2, 4.3, -1.8) * FLAT, { { 0.3, 0 }, { 0.3, 0.2 }, { 0.18, 0.36 }, { 0, 0.36 } }, rgb(255, 90, 100), nil, 12)
	end
	local cream, rose = rgb(255, 250, 240), rgb(255, 176, 200)
	for i, w in { { 2, 1.5, rose }, { 1.4, 1.2, cream }, { 0.85, 0.9, rose } } do
		local y = ({ 5.2, 6.7, 7.9 })[i]
		turn(g, at(0, y, 0.3), { { w[1], 0, 0.8 }, { w[1], w[2] - 0.2 }, { w[1] - 0.2, w[2] }, { 0, w[2] } }, w[3], nil, 24)
		turn(g, at(0, y + w[2] - 0.34, 0.3), { { w[1] + 0.04, 0 }, { w[1] + 0.16, 0.14 }, { w[1], 0.4 }, { 0, 0.44 } }, if i == 2 then rgb(255, 120, 160) else cream, nil, 40, 10, 0.05)
		for k = 0, 7 do
			local t = k / 8 * math.pi * 2
			ball(g, v(0.34, 0.34, 0.34), at(math.sin(t) * w[1], y + 0.14, 0.3 + math.cos(t) * w[1]), if i == 2 then rose else cream, nil)
		end
	end
	ball(g, v(0.9, 0.86, 0.9), at(0, 9.15, 0.3), rgb(240, 46, 70))
	vine(g, { { v(0, 9.4, 0.3), 0.08 }, { v(0.2, 9.9, 0.3), 0.08 }, { v(0.5, 10.1, 0.3), 0.06 } }, rgb(90, 170, 80), nil, 5)
	for k = 0, 4 do
		local t = k / 5 * math.pi * 2 + 0.3
		local spot = at(math.sin(t) * 1.68, 6.7, 0.3 + math.cos(t) * 1.68)
		turn(g, spot, { { 0.1, 0 }, { 0.1, 0.7 }, { 0, 0.7 } }, rgb(120, 200, 255), nil, 7)
		ball(g, v(0.2, 0.36, 0.2), spot * at(0, 0.9, 0), FIRE, M.Neon)
	end
end
OWN[26] = function(g, c) -- rune anvil: a dwarven anvil between rune stones, the hammer hovers above
	fine(g, "Cylinder", v(1.3, 3.6, 3.6), at(0, 1.6, 0) * UP, OAK, M.Wood, "-")
	turn(g, at(0, 1.6, 0), { { 1.8, 0 }, { 1.94, 0.04 }, { 1.94, 0.34 }, { 1.8, 0.38 } }, IRON, M.Metal, 18)
	box(g, v(1, 1, 2.1), at(-0.2, 3.5, 0), rgb(112, 116, 148), M.Metal, "cut 0.12 -2.6,1.1;-2.6,0.2;-1.4,-0.1;-0.9,-0.6;-1.5,-1.2;1.5,-1.2;0.9,-0.6;1.2,0;2.6,0.3;3.6,0.95;3.5,1.1")
	box(g, v(1.5, 0.12, 1.2), at(-0.3, 4.64, 0), c, M.Neon, "smooth")
	local hammer = at(0.3, 7.6, -0.2) * tilt(0, 0, 20)
	box(g, v(1, 1, 1.9), hammer, rgb(176, 182, 206), M.Metal, "cut 0.16 -1.9,-0.7;-1.6,-1;1.6,-1;1.9,-0.7;1.9,0.7;1.6,1;-1.6,1;-1.9,0.7")
	for x = -1, 1, 2 do
		box(g, v(0.36, 2.2, 2.1), hammer * at(x * 1.15, 0, 0), BRASS, M.Metal, "smooth")
	end
	star(g, hammer * at(0, 0, -1), 0.6, 0.2, c, M.Neon)
	vine(g, { { hammer * v(0, 0.9, 0), 0.5 }, { hammer * v(0, 3.4, 0), 0.46 } }, OAK, M.Wood, 9)
	turn(g, hammer * at(0, 3.3, 0), { { 0.4, 0 }, { 0.5, 0.3 }, { 0, 0.6 } }, BRASS, M.Metal, 10)
	for x = -1, 1, 2 do
		box(g, v(1.3, 4 + x * 0.4, 0.9), at(x * 2.8, 2.9, 2.1) * tilt(4, x * -16, x * 4), rgb(136, 140, 166), M.Slate, "rough")
		for i = 0, 2 do
			box(g, v(0.16, 0.7, 0.14), at(x * 2.75, 4 - i * 0.9, 1.6) * tilt(4, x * -16, (i % 2 * 2 - 1) * 34), c, M.Neon, "smooth")
		end
	end
	for i, p in { { -1.6, 5.4, -0.8 }, { 1.7, 5.7, -0.4 }, { -0.8, 6, 0.9 }, { 0.8, 5.2, -1.3 } } do
		star(g, at(p[1], p[2], p[3]) * tilt(0, 0, i * 25), 0.24 + i % 2 * 0.1, 0.14, GLOW, M.Neon)
	end
end
OWN[27] = function(g, c) -- void pump: a black hole that pulls light into itself
	turn(g, at(0, 1.1, 0), { { 2.7, 0, 0.7 }, { 2.5, 0.7 }, { 1.5, 1.1 }, { 1.2, 1.9 }, { 1.7, 2.5 }, { 1.5, 2.5 }, { 0, 1.9, 0.4 } }, IRON, M.Metal, 20)
	turn(g, at(0, 3.1, 0), { { 0, 0 }, { 1.3, 0.2 }, { 0.9, 0.5 }, { 0, 0.6 } }, c, M.Neon, 16)
	local eye = at(0, 6, 0) * tilt(24, 0, 14)
	ball(g, v(2.8, 2.8, 2.8), eye, rgb(12, 6, 24), nil)
	ring(g, eye * tilt(66, 0, 0), 1.5, 0.12, WHITE, M.Neon)
	for i, r in { 1.9, 2.35, 2.85, 3.3 } do
		turn(g, eye, { { r - 0.2, 0 }, { r, -0.05 }, { r + 0.2, 0 }, { r, 0.05 }, { r - 0.2, 0 } }, ({ GLOW, rgb(255, 150, 220), c, c:Lerp(BLACK, 0.3) })[i], M.Neon, 34)
	end
	spin(3, function(cf)
		cf *= tilt(0, 60, 0)
		vine(g, { { cf * v(0, 1.2, 2.7), 0.7 }, { cf * v(0, 3.4, 3.3), 0.5 }, { cf * v(0, 5.4, 3.5), 0.12 } }, rgb(96, 84, 136), M.Metal, 7)
		ball(g, v(0.7, 0.7, 0.7), cf * at(0, 2.3, 3.2), c, M.Neon)
	end)
	for i, p in { { 2.3, 8.6, -0.6 }, { -2.6, 8.2, 0.4 }, { -1.2, 9.2, -0.5 }, { 2.9, 4, -1.2 } } do
		box(g, v(0.6, 0.5, 0.5) * (0.8 + i % 2 * 0.4), at(p[1], p[2], p[3]) * tilt(i * 40, i * 30, 0), rgb(110, 96, 150), M.Slate, "rough")
	end
end
OWN[29] = function(g, c) -- halo generator: an orb with feathered wings under a golden halo, on clouds
	turn(g, at(0, 1.1, 0), { { 2.2, 0, 0.8 }, { 2.2, 0.5 }, { 1.5, 0.8 }, { 1.2, 1.8 }, { 1.7, 2.3 }, { 1.4, 2.4 }, { 0, 2.1 } }, rgb(250, 248, 255), M.Marble, 22)
	ring(g, at(0, 1.9, 0), 1.6, 0.16, BRASS, M.Metal)
	ball(g, v(2.9, 2.9, 2.9), at(0, 4.9, 0), c, M.Neon)
	ring(g, at(0, 4.9, 0) * tilt(12, 0, 0), 1.7, 0.1, BRASS, M.Metal)
	ring(g, at(0, 8.4, 0) * tilt(10, 0, 0), 1.7, 0.24, BRASS:Lerp(WHITE, 0.2), M.Neon)
	for x = -1, 1, 2 do
		for i = 0, 4 do -- two rows of feathers
			local a = 62 - i * 23
			fine(g, "Round", v(3.1 - i * 0.34, 0.8, 0.3), at(x * 1.3, 5.2, 0.5) * tilt(0, 0, x * a) * at(x * (1.5 - i * 0.12), 0, 0), WHITE, nil, "-")
			if i < 4 then
				fine(g, "Round", v(1.7 - i * 0.16, 0.7, 0.4), at(x * 1.3, 5.2, 0.34) * tilt(0, 0, x * (a - 10)) * at(x * 0.86, 0, 0), rgb(255, 240, 206), nil, "-")
			end
		end
	end
	for i, p in { { 2, -1.6, 1.7 }, { 2.7, -0.6, 1.2 }, { -2, -1.7, 1.5 }, { -2.8, -0.5, 1.3 }, { 0.6, -2.4, 1.3 }, { -0.8, -2.5, 1.1 }, { 2.2, 1.9, 1.6 }, { -2.2, 1.9, 1.6 } } do
		ball(g, v(p[3], p[3] * 0.72, p[3]), at(p[1], 1.2 + i % 2 * 0.1, p[2]), WHITE, M.Snow)
	end
end
OWN[30] = function(g, c) -- genesis core: a newborn universe with planets on three rings
	turn(g, at(0, 1.1, 0), { { 2.8, 0, 0.7 }, { 2.8, 0.5 }, { 2.2, 0.9 }, { 1.5, 1.1 }, { 1, 1.9 }, { 1.4, 2.2 }, { 0, 2.1 } }, rgb(84, 78, 140), M.Metal, 24)
	ring(g, at(0, 1.75, 0), 2.6, 0.12, c, M.Neon)
	ring(g, at(0, 3.3, 0), 1.2, 0.12, BRASS, M.Metal)
	spin(8, function(cf)
		ball(g, v(0.3, 0.3, 0.3), cf * at(0, 2.1, 1.9), GLOW, M.Neon)
	end)
	local heart = at(0, 6.5, 0)
	ball(g, v(2.1, 2.1, 2.1), heart, WHITE, M.Neon)
	for i = 0, 5 do -- a burst of light
		ray(g, (heart * tilt(0, 0, i * 30)) * v(0, -1.7, 0), (heart * tilt(0, 0, i * 30)) * v(0, 1.7, 0), 0.14, GLOW)
	end
	for i, o in { { 1.9, tilt(66, 0, 10), c, rgb(110, 190, 255) }, { 2.7, tilt(20, 0, 34), rgb(255, 140, 220), rgb(255, 150, 90) }, { 3.4, tilt(-18, 0, -14), BRASS, rgb(130, 230, 140) } } do
		ring(g, heart * o[2], o[1], 0.11, o[3], if i == 3 then M.Metal else M.Neon)
		for k = 0, 1 do
			local place = heart * o[2] * CFrame.Angles(0, i * 1.7 + k * 2.6, 0) * at(0, 0, -o[1])
			ball(g, Vector3.one * (0.9 - k * 0.36), place, o[4]:Lerp(WHITE, k * 0.4), nil)
			if k == 0 and i == 2 then
				ring(g, place * tilt(20, 0, 20), 0.7, 0.08, rgb(255, 236, 190), nil)
			end
		end
	end
end

-- what the others get on top of their drawing
local function extras(g, index, c)
	local side = if index % 2 == 0 then 1 else -1
	if index % 3 == 0 then
		pipe(g, 0.5, if index % 2 == 0 then COPPER else BRASS, { { side * 3, 1.1, 2.6 }, { side * 3.1, 3.2, 2.5 }, { side * 2.6, 4.4, 2 }, { side * 1.6, 4.6, 1.6 } })
		dial(g, at(-side * 2.5, 1.7, -2.9), 0.5, c)
	elseif index % 3 == 1 then
		gear(g, at(side * 2.7, 1.9, 2.9), 1.1, 9, 0.4, BRASS)
		gear(g, at(side * 1.3, 1.5, 2.95), 0.7, 7, 0.4, COPPER)
	else
		stack(g, at(side * 2.6, 1.1, 2.6), 0.42, 2.6, STEEL, c)
		dial(g, at(-side * 2.5, 1.7, -2.9), 0.5, c)
	end
	for x = -1, 1, 2 do -- small lamps at the front corners
		turn(g, at(x * 2.1, 1.12, -3), { { 0.24, 0 }, { 0.24, 0.12 }, { 0, 0.14 } }, IRON, M.Metal, 8)
		ball(g, v(0.36, 0.36, 0.36), at(x * 2.1, 1.36, -3), c, M.Neon)
	end
end

-- coins, gems and stars that fall out of beaten monsters (src/client/Controllers/Drops.luau): one piece each,
-- drawn in the air so that no ground darkens them
local function loot()
	Kit.named("loot/coin", function(g)
		turn(
			g,
			at(0, 3, 0) * tilt(0, 0, 90),
			{ { 0, -0.11 }, { 0.58, -0.11 }, { 0.62, -0.18 }, { 0.74, -0.18 }, { 0.82, -0.09 }, { 0.82, 0.09 }, { 0.74, 0.18 }, { 0.62, 0.18 }, { 0.58, 0.11 }, { 0, 0.11 } },
			rgb(255, 196, 40),
			M.Metal,
			24
		)
		for x = -1, 1, 2 do
			star(g, at(x * 0.13, 3, 0) * tilt(0, 90, 0), 0.46, 0.12, rgb(255, 232, 130), M.Metal)
		end
	end)
	Kit.named("loot/gem", function(g)
		turn(g, at(0, 3, 0), { { 0, -0.85 }, { 0.7, 0.16 }, { 0.5, 0.52 }, { 0, 0.52 } }, rgb(70, 190, 255), M.Metal, 6)
		turn(g, at(0, 3.5, 0), { { 0.36, 0 }, { 0.36, 0.06 }, { 0, 0.06 } }, rgb(206, 244, 255), M.Metal, 6)
	end)
	Kit.named("loot/star", function(g)
		star(g, at(0, 3, 0), 0.95, 0.5, rgb(255, 220, 70), M.Metal)
	end)
end

function Machines.build()
	loot()
	local Model = Kit.load("MachineModel")
	for index, def in Kit.Config.Machines do
		Kit.named(`machine/{index}`, function(g)
			local simple = Model.build(index, CFrame.new())
			for _, p in simple:GetChildren() do
				if p == simple.PrimaryPart then
					continue
				end
				p.Name = "Part"
				if OWN[index] or p.Size == v(7, 1, 7) then
					p:SetAttribute("Form", "off")
				elseif p.Material == M.Neon and p.Shape == Enum.PartType.Block then
					p:SetAttribute("Form", "smooth")
				end
				p.Parent = g
			end
			plinth(g, def.color)
			if OWN[index] then
				OWN[index](g, def.color)
			else
				extras(g, index, def.color)
			end
		end)
	end
end
return Machines
