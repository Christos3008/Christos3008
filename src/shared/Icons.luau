--!strict
-- Small 3D icons for the interface, built from parts and shown in ViewportFrames.
local Icons = {}
local rgb, v, at, turn = Color3.fromRGB, Vector3.new, CFrame.new, CFrame.Angles
local GOLD, WOOD = rgb(255, 200, 50), rgb(160, 104, 62)

type Add = (string, Vector3, CFrame, Color3, boolean?) -> BasePart
local function star(add: Add, color: Color3, size: number)
	for i = 0, 4 do
		local a = i / 5 * math.pi * 2
		for _, half in { -1, 1 } do
			add(
				"Wedge",
				v(0.5, 1.15, 0.42) * size,
				turn(0, 0, -a) * at(half * 0.21 * size, 0.72 * size, 0) * turn(0, -half * math.pi / 2, 0),
				if half == 1 then color else color:Lerp(rgb(255, 255, 255), 0.25)
			)
		end
	end
	add("Round", v(1.15, 1.15, 0.6) * size, at(), color)
end
local function flask(color: Color3): (Add) -> ()
	return function(add)
		add("Round", v(2, 1.9, 2), at(0, -0.45, 0), color)
		add("Round", v(1.3, 0.5, 0.6), at(-0.25, -0.1, -0.7), color:Lerp(rgb(255, 255, 255), 0.6))
		add("Cylinder", v(0.9, 0.75, 0.75), at(0, 0.7, 0) * turn(0, 0, math.pi / 2), rgb(220, 240, 255))
		add("Cylinder", v(0.25, 1, 1), at(0, 0.95, 0) * turn(0, 0, math.pi / 2), rgb(220, 240, 255))
		add("Cylinder", v(0.5, 0.65, 0.65), at(0, 1.25, 0) * turn(0, 0, math.pi / 2), WOOD)
	end
end
local function medal(color: Color3): (Add) -> ()
	return function(add)
		for _, side in { -1, 1 } do
			add("Block", v(0.56, 1.5, 0.14), at(side * 0.42, 0.85, 0.2) * turn(0, 0, side * 0.42), if side == 1 then rgb(255, 84, 110) else rgb(90, 130, 255))
		end
		add("Cylinder", v(0.34, 1.9, 1.9), at(0, -0.45, 0) * turn(0, math.pi / 2, 0), color:Lerp(rgb(60, 30, 40), 0.25))
		add("Cylinder", v(0.42, 1.55, 1.55), at(0, -0.45, 0) * turn(0, math.pi / 2, 0), color)
		star(function(shape, size, cf, tone)
			return add(shape, size, at(0, -0.45, -0.24) * cf, tone)
		end, color:Lerp(rgb(255, 255, 255), 0.55), 0.46)
	end
end
-- Charms: a jewel in a golden ring with a loop to hang it on.
local function jewel(ring: Color3, fn: (Add) -> ()): (Add) -> ()
	return function(add)
		for i = 0, 11 do
			local a = i / 12 * math.pi * 2
			add("Block", v(0.62, 0.3, 0.5), turn(0, 0, a) * at(0, 1.02, 0.1), if i % 2 == 0 then ring else ring:Lerp(rgb(255, 255, 255), 0.25))
		end
		add("Round", v(1.9, 1.9, 0.25), at(0, 0, 0.25), ring:Lerp(rgb(40, 24, 70), 0.72))
		add("Cylinder", v(0.3, 0.6, 0.6), at(0, 1.35, 0.1) * turn(0, math.pi / 2, 0), ring)
		fn(function(shape, size, cf, color, glow)
			return add(shape, size, at(0, 0, -0.16) * cf, color, glow)
		end)
	end
end
local SILVER = rgb(206, 214, 236)
local BUILD: { [string]: (Add) -> () } = {
	coin = function(add)
		local face = turn(0, math.pi / 2, 0)
		add("Cylinder", v(0.5, 2.5, 2.5), face, rgb(226, 150, 24))
		add("Cylinder", v(0.6, 2.1, 2.1), face, GOLD)
		for _, half in { -1, 1 } do
			add("Block", v(0.34, 0.95, 0.2), at(half * 0.24, 0, -0.32) * turn(0, 0, half * 0.75), rgb(255, 240, 170))
		end
	end,
	gem = function(add)
		local c = rgb(64, 176, 255)
		for i = 0, 1 do
			add("Block", v(1.45, 1.45, 1.45), turn(0.6155, 0, 0) * turn(0, 0, math.pi / 4) * at(), if i == 0 then c else c)
		end
		add("Block", v(1.2, 1.2, 1.5), at(0, 0.1, -0.25) * turn(0, 0, math.pi / 4), rgb(150, 224, 255))
		add("Block", v(0.24, 0.9, 0.2), at(-0.3, 0.3, -1.05) * turn(0, 0, -0.7), rgb(255, 255, 255), true)
	end,
	sword = function(add)
		local t = turn(0, 0, -math.pi / 4)
		add("Block", v(0.5, 2, 0.24), t * at(0, 0.6, 0), rgb(222, 232, 246))
		add("Block", v(0.36, 0.36, 0.22), t * at(0, 1.6, 0) * turn(0, 0, math.pi / 4), rgb(222, 232, 246))
		add("Block", v(1.4, 0.34, 0.44), t * at(0, -0.55, 0), GOLD)
		add("Block", v(0.32, 0.9, 0.32), t * at(0, -1.1, 0), rgb(150, 70, 60))
		add("Round", v(0.5, 0.5, 0.5), t * at(0, -1.6, 0), rgb(255, 80, 100))
	end,
	paw = function(add)
		local c = rgb(255, 240, 246)
		add("Round", v(1.6, 1.35, 0.7), at(0, -0.5, 0), c)
		for i, x in { -0.95, -0.35, 0.35, 0.95 } do
			add("Round", v(0.62, 0.85, 0.6), at(x, if i == 1 or i == 4 then 0.35 else 0.85, 0) * turn(0, 0, -x * 0.35), c)
		end
	end,
	island = function(add)
		add("Round", v(2.7, 1, 2), at(0, -0.8, 0), rgb(96, 204, 96))
		add("Round", v(2, 1.3, 1.5), at(0, -1.15, 0.1), rgb(150, 106, 74))
		add("Block", v(0.24, 1.5, 0.24), at(0.1, 0.2, 0) * turn(0, 0, -0.18), WOOD)
		for i = 0, 5 do
			add("Round", v(1.3, 0.26, 0.42), at(0.24, 0.95, 0) * turn(0, i * math.pi / 3 + 0.3, -0.35) * at(0.55, 0, 0), rgb(56, 180, 90))
		end
	end,
	arrow = function(add)
		local c = rgb(110, 230, 110)
		for _, half in { -1, 1 } do
			add("Wedge", v(0.7, 1.25, 1.2), at(half * 0.6, 0.6, 0) * turn(0, -half * math.pi / 2, 0), c)
		end
		add("Block", v(0.95, 1.4, 0.7), at(0, -0.7, 0), c)
	end,
	star = function(add)
		star(add, rgb(255, 206, 60), 1)
	end,
	tree = function(add) -- skill tree: linked orbs
		for _, p in { { 0, -1.15, 0.8, rgb(255, 206, 60) }, { -0.95, 0.15, 0.75, rgb(255, 100, 110) }, { 0.95, 0.15, 0.75, rgb(90, 180, 255) }, { 0, 1.1, 0.9, rgb(180, 120, 255) } } do
			add("Round", Vector3.one * (p[3] :: number), at(p[1] :: number, p[2] :: number, -0.1), p[4] :: Color3)
		end
		for _, side in { -1, 1 } do
			add("Block", v(0.2, 1.5, 0.2), at(side * 0.48, -0.5, 0.1) * turn(0, 0, -side * 0.63), rgb(235, 230, 255))
			add("Block", v(0.2, 1.3, 0.2), at(side * 0.48, 0.65, 0.1) * turn(0, 0, side * 0.78), rgb(235, 230, 255))
		end
	end,
	factory = function(add)
		add("Block", v(2.5, 1.2, 1.4), at(0, -0.65, 0), rgb(236, 120, 74))
		for i = -1, 1 do
			add("Wedge", v(1.4, 0.6, 0.82), at(i * 0.83, 0.25, 0) * turn(0, math.pi / 2, 0), rgb(255, 156, 96))
			add("Block", v(0.46, 0.4, 0.1), at(i * 0.76, -0.6, -0.72), rgb(255, 236, 140), true)
		end
		add("Cylinder", v(1.6, 0.5, 0.5), at(0.9, 0.7, 0.3) * turn(0, 0, math.pi / 2), rgb(120, 110, 140))
		add("Round", v(0.8, 0.6, 0.6), at(0.75, 1.6, 0.3), rgb(240, 240, 250))
	end,
	gift = function(add)
		add("Block", v(2, 1.5, 2), at(0, -0.45, 0), rgb(240, 74, 96))
		add("Block", v(2.2, 0.5, 2.2), at(0, 0.45, 0), rgb(255, 104, 122))
		add("Block", v(0.45, 2.02, 2.24), at(0, -0.17, 0), GOLD)
		add("Block", v(2.24, 2.02, 0.45), at(0, -0.17, 0), GOLD)
		for _, side in { -1, 1 } do
			add("Round", v(0.95, 0.55, 0.45), at(side * 0.45, 1, 0) * turn(0, 0, side * 0.45), GOLD)
		end
	end,
	book = function(add)
		add("Block", v(1.9, 2.4, 0.7), at(), rgb(70, 180, 110))
		add("Block", v(1.75, 2.2, 0.5), at(0.14, 0, 0), rgb(250, 245, 230))
		add("Block", v(1.9, 2.4, 0.12), at(0, 0, -0.34), rgb(84, 206, 128))
		add("Block", v(0.7, 0.7, 0.1), at(0.05, 0.25, -0.42) * turn(0, 0, math.pi / 4), GOLD)
	end,
	trade = function(add)
		for _, s in { -1, 1 } do
			local c = if s == 1 then rgb(244, 250, 255) else rgb(255, 180, 70)
			add("Block", v(1.5, 0.5, 0.5), at(-s * 0.3, s * 0.6, 0), c)
			for _, half in { -1, 1 } do
				add("Wedge", v(0.5, 0.85, 0.6), at(s * 0.85, s * 0.6, 0) * turn(0, 0, -s * math.pi / 2) * at(half * 0.3, 0, 0) * turn(0, -half * math.pi / 2, 0), c)
			end
		end
	end,
	board = function(add) -- hover board with speed lines
		local t = turn(0.25, 0.5, 0.35)
		add("Block", v(1.2, 0.26, 2.6), t * at(0, 0, 0), rgb(64, 210, 230))
		add("Cylinder", v(0.26, 1.2, 1.2), t * at(0, 0, 1.3) * turn(0, 0, math.pi / 2), rgb(64, 210, 230))
		add("Cylinder", v(0.26, 1.2, 1.2), t * at(0, 0, -1.3) * turn(0, 0, math.pi / 2), rgb(64, 210, 230))
		add("Block", v(0.3, 0.3, 3.2), t * at(0, 0.02, 0), GOLD)
		add("Round", v(0.6, 0.5, 0.6), t * at(0, -0.32, 1.1), rgb(170, 246, 255), true)
		add("Round", v(0.6, 0.5, 0.6), t * at(0, -0.32, -1.1), rgb(170, 246, 255), true)
	end,
	fish = function(add)
		add("Round", v(2.3, 1.5, 0.9), at(-0.2, 0, 0), rgb(70, 190, 255))
		add("Round", v(1.6, 0.8, 0.94), at(-0.4, -0.25, 0), rgb(210, 242, 255))
		for _, y in { -1, 1 } do
			add("Wedge", v(0.3, 0.9, 0.9), at(1.15, y * 0.42, 0) * turn(0, math.pi / 2, 0) * turn(if y > 0 then 0 else math.pi, 0, 0), rgb(255, 176, 60))
		end
		add("Wedge", v(0.3, 0.6, 1), at(-0.1, 0.85, 0) * turn(0, -math.pi / 2, 0), rgb(255, 176, 60))
		add("Round", v(0.42, 0.42, 0.3), at(-0.85, 0.15, -0.42), rgb(255, 255, 255))
		add("Round", v(0.24, 0.24, 0.2), at(-0.9, 0.15, -0.54), rgb(24, 18, 40))
	end,
	swirl = function(add) -- a rift
		for i = 0, 9 do
			local a = i * 0.72
			local r = 0.25 + i * 0.105
			add("Round", v(0.42 + i * 0.05, 0.42 + i * 0.05, 0.5), at(math.cos(a) * r, math.sin(a) * r, 0), if i % 2 == 0 then rgb(180, 84, 255) else rgb(255, 110, 210), i < 5)
		end
	end,
	charm = function(add) -- a jewel on a ring
		for i = 0, 7 do
			local a = i / 8 * math.pi * 2
			add("Round", v(0.5, 0.5, 0.4), at(math.cos(a) * 0.95, math.sin(a) * 0.95 - 0.2, 0), GOLD)
		end
		add("Block", v(0.95, 0.95, 0.7), at(0, 0.85, -0.1) * turn(0, 0, math.pi / 4), rgb(255, 86, 140))
		add("Block", v(0.5, 0.5, 0.8), at(-0.05, 0.92, -0.16) * turn(0, 0, math.pi / 4), rgb(255, 190, 214))
	end,
	trophy = function(add)
		add("Cylinder", v(0.3, 1.7, 1.7), at(0, 0.95, 0) * turn(0, 0, math.pi / 2), GOLD)
		add("Round", v(1.6, 1.9, 1.5), at(0, 0.45, 0), GOLD)
		for _, x in { -1, 1 } do
			add("Round", v(0.35, 1, 0.35), at(x * 1.05, 0.5, 0), rgb(226, 150, 24))
		end
		add("Cylinder", v(0.9, 0.36, 0.36), at(0, -0.75, 0) * turn(0, 0, math.pi / 2), rgb(226, 150, 24))
		add("Block", v(1.5, 0.5, 1), at(0, -1.3, 0), rgb(110, 70, 160))
		add("Round", v(0.5, 0.5, 0.2), at(0, 0.5, -0.75), rgb(255, 246, 200))
	end,
	heart = function(add)
		for _, side in { -1, 1 } do
			add("Cylinder", v(0.7, 1.4, 1.4), at(side * 0.5, 0.4, 0) * turn(0, math.pi / 2, 0), rgb(255, 64, 104))
		end
		add("Block", v(1.4, 1.4, 0.7), at(0, -0.1, 0) * turn(0, 0, math.pi / 4), rgb(255, 64, 104))
		add("Round", v(0.45, 0.3, 0.3), at(-0.6, 0.72, -0.42) * turn(0, 0, 0.5), rgb(255, 214, 224), true)
	end,
	flag = function(add) -- a chequered flag
		add("Cylinder", v(2.9, 0.24, 0.24), at(-0.95, -0.15, 0) * turn(0, 0, math.pi / 2), WOOD)
		add("Round", v(0.42, 0.42, 0.42), at(-0.95, 1.35, 0), GOLD)
		for x = 0, 3 do
			for y = 0, 2 do
				add("Block", v(0.52, 0.52, 0.14), at(-0.55 + x * 0.51, 1 - y * 0.51 + math.sin(x * 1.2) * 0.1, 0), if (x + y) % 2 == 0 then rgb(38, 34, 56) else rgb(255, 255, 255))
			end
		end
	end,
	medal1 = medal(rgb(222, 140, 84)),
	medal2 = medal(rgb(206, 218, 240)),
	medal3 = medal(rgb(255, 204, 64)),
	medal4 = medal(rgb(110, 236, 255)),
	glass = function(add) -- sea glass: smooth pebbles
		add("Round", v(1.9, 1.3, 1), at(-0.3, -0.45, 0) * turn(0, 0, 0.3), rgb(92, 220, 196))
		add("Round", v(1.4, 1.1, 0.9), at(0.65, 0.05, 0.3) * turn(0, 0, -0.5), rgb(90, 180, 255))
		add("Round", v(1.1, 0.9, 0.8), at(-0.1, 0.65, 0.1) * turn(0, 0, 0.2), rgb(160, 250, 220))
		add("Round", v(0.7, 0.2, 0.2), at(-0.6, -0.15, -0.44) * turn(0, 0, 0.4), rgb(236, 255, 250), true)
	end,
	dust = function(add) -- a jar of rift dust
		add("Round", v(1.9, 1.8, 1.9), at(0, -0.35, 0), rgb(150, 70, 226))
		add("Round", v(1.5, 0.7, 1.5), at(0, 0.1, -0.1), rgb(220, 140, 255), true)
		add("Cylinder", v(0.35, 1.2, 1.2), at(0, 0.7, 0) * turn(0, 0, math.pi / 2), rgb(226, 214, 246))
		add("Cylinder", v(0.4, 0.95, 0.95), at(0, 1, 0) * turn(0, 0, math.pi / 2), WOOD)
		for i, p in { { -0.9, 1 }, { 0.95, 0.75 }, { 0.7, 1.3 } } do
			add("Round", v(0.24, 0.24, 0.24), at(p[1], p[2], -0.2 * i), rgb(255, 150, 240), true)
		end
	end,
	bits = function(add) -- broken stars
		star(function(shape, size, cf, color)
			return add(shape, size, at(-0.35, 0.25, 0) * turn(0, 0, 0.3) * cf, color)
		end, GOLD, 0.62)
		star(function(shape, size, cf, color)
			return add(shape, size, at(0.8, -0.65, -0.2) * turn(0, 0, -0.4) * cf, color)
		end, rgb(255, 150, 70), 0.4)
		add("Round", v(0.3, 0.3, 0.3), at(0.95, 0.75, 0), rgb(255, 246, 190), true)
		add("Round", v(0.24, 0.24, 0.24), at(-0.95, -0.9, 0), rgb(255, 246, 190), true)
	end,
	teeth = function(add) -- a giant's tooth
		add("Round", v(1.7, 1.2, 1.2), at(0, 0.6, 0), rgb(255, 250, 236))
		for _, side in { -1, 1 } do
			add("Round", v(0.75, 1.9, 0.8), at(side * 0.45, -0.35, 0) * turn(0, 0, side * 0.16), rgb(246, 234, 206))
		end
		add("Round", v(0.6, 0.35, 0.3), at(-0.35, 0.85, -0.5), rgb(255, 255, 255), true)
	end,
	c_clover = jewel(GOLD, function(add)
		for i = 0, 3 do
			add("Round", v(0.68, 0.68, 0.4), turn(0, 0, i * math.pi / 2 + math.pi / 4) * at(0, 0.38, 0), if i % 2 == 0 then rgb(70, 206, 92) else rgb(120, 240, 130))
		end
	end),
	c_fang = jewel(rgb(214, 120, 70), function(add)
		for i = 0, 3 do
			add("Round", v(0.62 - i * 0.13, 0.6, 0.45), at(-0.18 + i * i * 0.05, 0.5 - i * 0.36, 0) * turn(0, 0, i * 0.16), rgb(255, 96, 60):Lerp(rgb(255, 224, 120), i / 3), i > 1)
		end
	end),
	c_whistle = jewel(GOLD, function(add)
		add("Round", v(1, 1, 0.6), at(-0.15, -0.1, 0), rgb(255, 214, 80))
		add("Block", v(0.95, 0.34, 0.42), at(0.35, 0.25, 0), rgb(255, 230, 130))
		add("Round", v(0.42, 0.42, 0.2), at(-0.15, -0.1, -0.28), rgb(120, 70, 20))
	end),
	c_prism = jewel(SILVER, function(add)
		add("Block", v(0.8, 0.8, 0.5), turn(0, 0, math.pi / 4), rgb(80, 190, 255))
		add("Block", v(0.45, 0.45, 0.6), at(-0.04, 0.05, 0) * turn(0, 0, math.pi / 4), rgb(200, 240, 255), true)
	end),
	c_feather = jewel(SILVER, function(add)
		for i = 0, 4 do
			add("Round", v(0.72 - math.abs(i - 1.6) * 0.14, 0.36, 0.3), at(0.06, 0.6 - i * 0.28, 0) * turn(0, 0, 0.55), if i % 2 == 0 then rgb(150, 240, 255) else rgb(220, 252, 255))
		end
		add("Block", v(0.09, 1.7, 0.34), turn(0, 0, -0.16), rgb(255, 255, 255))
	end),
	c_scarab = jewel(GOLD, function(add)
		add("Round", v(0.95, 1.15, 0.6), at(0, -0.12, 0), rgb(255, 176, 40))
		add("Round", v(0.62, 0.42, 0.5), at(0, 0.58, 0), rgb(120, 66, 160))
		add("Block", v(0.06, 1, 0.64), at(0, -0.15, 0), rgb(150, 80, 20))
		for _, side in { -1, 1 } do
			for k = 0, 1 do
				add("Block", v(0.4, 0.1, 0.12), at(side * 0.6, 0.12 - k * 0.45, 0.05) * turn(0, 0, side * (0.4 - k * 0.8)), rgb(120, 66, 160))
			end
		end
	end),
	c_knuckle = jewel(rgb(196, 132, 90), function(add)
		for i = -1, 1 do
			add("Round", v(0.44, 0.62, 0.55), at(i * 0.4, 0.26, 0), rgb(236, 190, 150))
		end
		add("Round", v(1.2, 0.85, 0.55), at(0, -0.24, 0.02), rgb(214, 160, 120))
		add("Round", v(0.38, 0.7, 0.5), at(0.5, -0.2, -0.16) * turn(0, 0, 0.9), rgb(236, 190, 150))
	end),
	c_echo = jewel(rgb(150, 90, 214), function(add)
		for i = 0, 7 do
			local a, r = i * 0.78, 0.1 + i * 0.085
			add("Round", v(0.26 + i * 0.03, 0.26 + i * 0.03, 0.35), at(math.cos(a) * r, math.sin(a) * r, 0), if i % 2 == 0 then rgb(190, 90, 255) else rgb(255, 130, 230), i < 5)
		end
	end),
	c_hook = jewel(rgb(110, 200, 190), function(add)
		add("Block", v(0.17, 0.95, 0.24), at(0.22, 0.2, 0), rgb(230, 240, 250))
		for i = 0, 5 do
			local a = -i / 5 * math.pi
			add("Round", v(0.24, 0.24, 0.24), at(-0.12 + math.cos(a) * 0.34, -0.28 + math.sin(a) * 0.34, 0), rgb(230, 240, 250))
		end
		add("Round", v(0.3, 0.3, 0.3), at(0.22, 0.7, 0), rgb(255, 100, 90))
		add("Round", v(0.2, 0.36, 0.2), at(-0.44, -0.1, 0), rgb(230, 240, 250))
	end),
	c_comet = jewel(rgb(230, 140, 80), function(add)
		add("Round", v(0.72, 0.72, 0.5), at(-0.26, -0.26, 0), rgb(255, 120, 50))
		add("Round", v(0.42, 0.42, 0.5), at(-0.3, -0.3, -0.08), rgb(255, 236, 150), true)
		for i = 1, 3 do
			add("Round", v(0.5 - i * 0.1, 0.5 - i * 0.1, 0.3), at(-0.26 + i * 0.27, -0.26 + i * 0.27, 0.05), rgb(255, 170, 80):Lerp(rgb(255, 90, 120), i / 3), true)
		end
	end),
	c_bell = jewel(GOLD, function(add)
		add("Round", v(0.86, 0.95, 0.6), at(0, 0.12, 0), rgb(255, 150, 200))
		add("Block", v(1.12, 0.24, 0.55), at(0, -0.34, 0), rgb(255, 186, 220))
		add("Round", v(0.3, 0.3, 0.3), at(0, -0.55, 0), GOLD)
	end),
	c_anklet = jewel(SILVER, function(add)
		for k = 0, 2 do
			add("Round", v(1 - k * 0.18, 0.18, 0.3), at(0.08 * k - 0.05, 0.35 - k * 0.34, 0) * turn(0, 0, 0.12), if k == 1 then rgb(220, 255, 236) else rgb(110, 240, 170))
			add("Round", v(0.26, 0.3, 0.3), at(0.46 - k * 0.02, 0.45 - k * 0.34, 0), rgb(150, 250, 200))
		end
	end),
	pearl = function(add)
		add("Round", v(2.3, 0.7, 1.7), at(0, -0.9, 0) * turn(0.2, 0, 0), rgb(255, 150, 190))
		add("Round", v(2.3, 1.7, 0.6), at(0, 0.1, 0.75) * turn(-0.2, 0, 0), rgb(255, 186, 212))
		add("Round", v(1.15, 1.15, 1.15), at(0, -0.25, -0.2), rgb(250, 246, 255))
		add("Round", v(0.35, 0.35, 0.2), at(-0.25, 0.05, -0.68), rgb(255, 255, 255), true)
	end,
	gear = function(add)
		local c = rgb(190, 200, 222)
		for i = 0, 3 do
			add("Block", v(0.55, 2.6, 0.5), turn(0, 0, i * math.pi / 4), c)
		end
		add("Cylinder", v(0.56, 1.9, 1.9), turn(0, math.pi / 2, 0), c)
		add("Cylinder", v(0.66, 0.9, 0.9), turn(0, math.pi / 2, 0), rgb(70, 76, 110))
	end,
	cart = function(add) -- store: shopping bag
		add("Block", v(2, 1.9, 1), at(0, -0.4, 0), rgb(255, 110, 170))
		add("Block", v(2.05, 0.35, 1.05), at(0, 0.45, 0), rgb(255, 150, 196))
		for _, side in { -1, 1 } do
			add("Block", v(0.18, 0.8, 0.18), at(side * 0.45, 0.95, -0.2), rgb(255, 240, 250))
		end
		add("Block", v(1.08, 0.18, 0.18), at(0, 1.3, -0.2), rgb(255, 240, 250))
		star(function(shape, size, cf, color)
			return add(shape, size, at(0, -0.45, -0.55) * cf, color)
		end, GOLD, 0.38)
	end,
	clover = function(add)
		for i = 0, 3 do
			add("Round", v(1.15, 1.15, 0.5), turn(0, 0, i * math.pi / 2 + math.pi / 4) * at(0, 0.68, 0), if i % 2 == 0 then rgb(80, 210, 100) else rgb(104, 230, 120))
		end
		add("Block", v(0.2, 1.2, 0.2), at(0.35, -1.1, 0.1) * turn(0, 0, 0.4), rgb(60, 160, 80))
	end,
	crown = function(add)
		add("Block", v(2.3, 0.7, 0.6), at(0, -0.65, 0), GOLD)
		for i = -1, 1 do
			for _, half in { -1, 1 } do
				add("Wedge", v(0.6, 1.2, 0.4), at(i * 0.77 + half * 0.19, 0.25, 0) * turn(0, -half * math.pi / 2, 0), GOLD)
			end
			add("Round", v(0.36, 0.36, 0.36), at(i * 0.77, 0.95, 0), rgb(255, 80, 110))
		end
	end,
	dice = function(add)
		local tilt = turn(0.42, 0.7, 0)
		add("Block", v(2, 2, 2), tilt, rgb(250, 250, 255))
		add("Round", v(0.62, 0.62, 0.16), tilt * at(0, 0, -1), rgb(255, 70, 100))
		for _, p in { { -0.55, -0.55 }, { 0.55, 0.55 }, { 0, 0 } } do
			add("Round", v(0.16, 0.42, 0.42), tilt * at(1, p[1], p[2]), rgb(50, 46, 84))
			add("Round", v(0.16, 0.42, 0.42), tilt * at(-1, p[1], p[2]), rgb(50, 46, 84))
		end
		for _, x in { -0.5, 0.5 } do
			for _, z in { -0.5, 0.5 } do
				add("Round", v(0.42, 0.16, 0.42), tilt * at(x, 1, z), rgb(50, 46, 84))
			end
		end
	end,
	chest = function(add)
		add("Block", v(2.3, 1.2, 1.5), at(0, -0.5, 0), WOOD)
		add("Cylinder", v(2.3, 1.5, 1.5), at(0, 0.15, 0), rgb(176, 116, 66))
		for _, x in { -0.8, 0.8 } do
			add("Block", v(0.3, 1.3, 1.62), at(x, -0.45, 0), GOLD)
			add("Cylinder", v(0.3, 1.62, 1.62), at(x, 0.15, 0), GOLD)
		end
		add("Block", v(0.55, 0.6, 0.2), at(0, 0, -0.82), GOLD)
	end,
	bag = function(add)
		add("Round", v(2, 2.2, 1.3), at(0, -0.15, 0), rgb(214, 130, 74))
		add("Block", v(1.3, 0.8, 0.4), at(0, -0.55, -0.55), rgb(240, 166, 100))
		add("Block", v(0.3, 0.3, 0.2), at(0, -0.35, -0.8), GOLD)
		add("Round", v(1, 0.6, 0.4), at(0, 1.1, 0), rgb(150, 86, 50))
	end,
	home = function(add)
		add("Block", v(1.8, 1.4, 1.4), at(0, -0.6, 0), rgb(255, 238, 214))
		for _, half in { -1, 1 } do
			add("Wedge", v(1.7, 1.1, 1.25), at(half * 0.62, 0.62, 0) * turn(0, -half * math.pi / 2, 0), rgb(240, 90, 90))
		end
		add("Block", v(0.5, 0.85, 0.1), at(0, -0.85, -0.72), WOOD)
	end,
	boat = function(add)
		add("Round", v(2.7, 1.5, 1.2), at(0, -0.75, 0), rgb(196, 92, 62))
		add("Block", v(2.5, 0.36, 1.1), at(0, -0.42, 0), rgb(244, 192, 124))
		add("Block", v(2.7, 0.22, 1.24), at(0, -0.3, 0), rgb(160, 72, 52))
		add("Cylinder", v(2.5, 0.18, 0.18), at(0, 0.6, 0) * turn(0, 0, math.pi / 2), WOOD)
		add("Wedge", v(0.14, 1.75, 1.2), at(-0.7, 0.75, 0) * turn(0, math.pi / 2, 0), rgb(255, 255, 255))
		add("Wedge", v(0.14, 1.35, 0.85), at(0.52, 0.55, 0) * turn(0, -math.pi / 2, 0), rgb(255, 92, 92))
		add("Round", v(0.5, 0.5, 0.2), at(-0.44, 0.42, -0.12), GOLD)
	end,
	mail = function(add) -- a postcard
		local t = turn(0, 0, 0.14)
		add("Block", v(2.8, 2, 0.16), t, rgb(255, 250, 238))
		add("Block", v(1.5, 1.6, 0.1), t * at(0.48, 0, -0.08), rgb(104, 196, 255))
		add("Round", v(1.3, 0.8, 0.1), t * at(0.5, -0.5, -0.12), rgb(92, 206, 104))
		add("Round", v(0.42, 0.42, 0.1), t * at(0.85, 0.42, -0.12), rgb(255, 214, 70), true)
		add("Block", v(0.62, 0.7, 0.1), t * at(-0.88, 0.46, -0.08), rgb(255, 92, 110))
		add("Round", v(0.34, 0.34, 0.1), t * at(-0.88, 0.46, -0.14), rgb(255, 255, 255))
		for i = 0, 2 do
			add("Block", v(0.72, 0.13, 0.06), t * at(-0.86, -0.18 - i * 0.27, -0.09), rgb(150, 144, 176))
		end
	end,
	clock = function(add)
		local face = turn(0, math.pi / 2, 0)
		add("Cylinder", v(0.5, 2.5, 2.5), face, rgb(90, 96, 190))
		add("Cylinder", v(0.6, 2, 2), face, rgb(255, 252, 244))
		add("Block", v(0.2, 0.85, 0.1), at(0, 0.34, -0.33), rgb(44, 38, 70))
		add("Block", v(0.18, 0.62, 0.1), at(-0.26, -0.05, -0.33) * turn(0, 0, 1.25), rgb(255, 92, 92))
		add("Round", v(0.3, 0.3, 0.14), at(0, 0, -0.35), rgb(44, 38, 70))
		for _, side in { -1, 1 } do
			add("Round", v(0.7, 0.5, 0.5), at(side * 0.85, 1.2, 0) * turn(0, 0, side * -0.7), GOLD)
		end
	end,
	t_fly = function(add) -- what pets are good at: a wing
		for i = 0, 3 do
			add("Round", v(2.5 - i * 0.44, 0.66, 0.4), at(0.24 - i * 0.16, 0.62 - i * 0.44, -i * 0.08) * turn(0, 0, 0.62 - i * 0.2), if i % 2 == 0 then rgb(255, 255, 255) else rgb(150, 220, 255))
		end
		add("Round", v(0.8, 1.5, 0.5), at(-0.85, -0.42, 0) * turn(0, 0, -0.3), rgb(150, 220, 255))
	end,
	t_swim = function(add) -- a drop and a wave
		local blue = rgb(52, 150, 255)
		add("Round", v(1.7, 1.7, 1.2), at(0, 0.05, 0), blue)
		add("Block", v(0.86, 0.86, 0.7), at(0, 0.66, 0) * turn(0, 0, math.pi / 4), blue)
		add("Round", v(0.42, 0.7, 0.2), at(0.4, 0.1, -0.56) * turn(0, 0, 0.3), rgb(200, 236, 255), true)
		for i = -1, 1 do
			add("Round", v(1.05, 0.62, 0.8), at(i * 0.85, -1, -0.2), if i == 0 then rgb(236, 250, 255) else rgb(120, 206, 255))
		end
	end,
	t_dig = function(add) -- a shovel
		local t = turn(0, 0, -0.7)
		add("Cylinder", v(2, 0.28, 0.28), t * at(0, 0.45, 0) * turn(0, 0, math.pi / 2), WOOD)
		add("Block", v(1, 0.3, 0.34), t * at(0, 1.45, 0), rgb(214, 96, 70))
		add("Block", v(1.15, 0.9, 0.24), t * at(0, -0.75, 0), rgb(196, 206, 226))
		add("Round", v(1.15, 1.3, 0.24), t * at(0, -1.15, 0), rgb(196, 206, 226))
		add("Block", v(0.2, 1.1, 0.3), t * at(0, -0.8, -0.03), rgb(236, 242, 252))
	end,
	t_run = function(add) -- a bolt
		local c = rgb(255, 204, 46)
		add("Block", v(0.85, 1.7, 0.5), at(-0.16, 0.7, 0) * turn(0, 0, -0.42), c)
		add("Block", v(1.7, 0.6, 0.5), at(0, 0, 0) * turn(0, 0, 0.12), c)
		add("Wedge", v(0.5, 1.7, 0.95), at(0.3, -0.85, 0) * turn(0, 0, -0.42) * turn(math.pi, math.pi / 2, 0), c)
		add("Block", v(0.24, 1.2, 0.1), at(0, 0.85, -0.28) * turn(0, 0, -0.42), rgb(255, 244, 170), true)
	end,
	t_lift = function(add) -- a dumbbell
		local t = turn(0, 0, 0.35)
		add("Cylinder", v(2.4, 0.34, 0.34), t, rgb(196, 206, 226))
		for _, side in { -1, 1 } do
			add("Cylinder", v(0.5, 1.7, 1.7), t * at(side * 0.75, 0, 0), rgb(255, 92, 84))
			add("Cylinder", v(0.42, 1.2, 1.2), t * at(side * 1.2, 0, 0), rgb(206, 58, 66))
		end
	end,
	t_think = function(add) -- a bulb
		add("Round", v(2, 2, 1.8), at(0, 0.45, 0), rgb(255, 224, 96), true)
		add("Round", v(0.6, 0.8, 0.3), at(0.45, 0.75, -0.8) * turn(0, 0, 0.4), rgb(255, 255, 236), true)
		add("Cylinder", v(0.5, 1, 1), at(0, -0.6, 0) * turn(0, 0, math.pi / 2), rgb(255, 196, 76))
		for i = 0, 1 do
			add("Cylinder", v(0.26, 1.04 - i * 0.2, 1.04 - i * 0.2), at(0, -0.92 - i * 0.3, 0) * turn(0, 0, math.pi / 2), if i == 0 then rgb(170, 176, 206) else rgb(126, 130, 166))
		end
	end,
	potionCoins = flask(rgb(255, 196, 40)),
	potionLuck = flask(rgb(80, 220, 110)),
	potionPower = flask(rgb(255, 80, 90)),
	meteor = function(add)
		add("Round", v(1.7, 1.7, 1.7), at(-0.4, -0.4, 0), rgb(110, 96, 140))
		add("Round", v(0.5, 0.5, 0.3), at(-0.7, -0.2, -0.75), rgb(80, 68, 106))
		for i = 0, 2 do
			add("Round", v(0.7 - i * 0.12, 1.7, 0.6), at(0.5 + i * 0.18, 0.55 + (1 - i) * 0.32, 0.2) * turn(0, 0, -0.8), if i == 1 then rgb(255, 220, 90) else rgb(255, 120, 60), true)
		end
	end,
	lock = function(add)
		add("Block", v(1.8, 1.5, 0.8), at(0, -0.5, 0), GOLD)
		add("Block", v(0.3, 1.1, 0.35), at(-0.55, 0.65, 0), rgb(200, 206, 224))
		add("Block", v(0.3, 1.1, 0.35), at(0.55, 0.65, 0), rgb(200, 206, 224))
		add("Block", v(1.4, 0.3, 0.35), at(0, 1.15, 0), rgb(200, 206, 224))
		add("Round", v(0.45, 0.6, 0.2), at(0, -0.45, -0.42), rgb(90, 60, 30))
	end,
}

-- painted icons that have no model of their own
local ALIAS =
	{ auto = "dice", dice2 = "dice", bolt = "t_run", boot = "t_run", fist = "t_lift", magnet = "coin", compass = "gem", polish = "star", target = "t_fly", eye = "t_think", fire = "meteor" } :: { [string]: string }
function Icons.build(name: string): Model
	local model = Instance.new("Model")
	local make = BUILD[name] or BUILD[ALIAS[name]] or BUILD.star
	make(function(shape: string, size: Vector3, cf: CFrame, color: Color3, neon: boolean?): BasePart
		local part: BasePart = if shape == "Wedge" then Instance.new("WedgePart") else Instance.new("Part")
		if shape == "Cylinder" then
			(part :: Part).Shape = Enum.PartType.Cylinder
		elseif shape == "Round" then
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = part
		end
		part.Size = size
		part.CFrame = cf
		part.Color = color
		part.Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
		part.Anchored = true
		part.Parent = model
		return part
	end)
	return model
end
Icons.Names = BUILD

return Icons
