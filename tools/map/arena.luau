-- The arena of the Rift Raids: a runed stone disc in a violet void, with a balcony for those who are out.
local roblox = require("@lune/roblox")
local Kit = require("./kit")
local CFrame, Vector3, Color3, Enum = roblox.CFrame, roblox.Vector3, roblox.Color3, roblox.Enum
local v, rgb, M = Vector3.new, Color3.fromRGB, Enum.Material
local part, rand, GHOST, SOFT, UP = Kit.part, Kit.rand, Kit.GHOST, Kit.SOFT, Kit.UP
local Arena = {}

local fine, turn, OFF = Kit.fine, Kit.turn, Kit.SKIP
local Dressing = require("./dressing")
local STONE, DARK, PALE = rgb(128, 114, 176), rgb(82, 68, 128), rgb(176, 160, 218)
local HOT, PINK, COLD = rgb(186, 84, 255), rgb(255, 96, 214), rgb(96, 214, 255)

local function crystal(g, at, height, width, color, lean)
	local cf = CFrame.new(at) * lean
	part(
		g,
		"Block",
		v(width, height, width),
		cf * CFrame.new(0, height / 2, 0) * CFrame.Angles(0, 0.8, 0),
		color,
		M.Glass,
		{ CanCollide = false, CanTouch = false, CastShadow = false, Transparency = 0.12, Reflectance = 0.08, Form = "gem" }
	)
	part(g, "Block", v(width * 0.7, width * 0.7, width * 0.7), cf * CFrame.new(0, height, 0) * CFrame.Angles(0.78, 0.8, 0.6), color:Lerp(Kit.WHITE, 0.4), M.Neon, OFF)
	part(g, "Block", v(width * 0.4, height * 0.84, width * 0.4), cf * CFrame.new(0, height / 2, 0) * CFrame.Angles(0, 0.8, 0), color:Lerp(Kit.WHITE, 0.2), M.Neon, OFF)
end

function Arena.build(map)
	Kit.reseed(5150)
	local home = Kit.group("Arena", map)
	local o = Kit.Config.RAID_POS
	local R = 60
	local function piece(name, at, make)
		Kit.single(home, name, CFrame.new(at), make)
	end
	-- the disc, in layers, and what holds it up
	piece("ArenaFloor", o, function(g)
		Kit.disc(g, o, R + 4, 0, 5, STONE, M.Slate, { Form = "bricks 1.5 5 0.3" })
		for i, ring in { { 57, 44, 7.6 }, { 48, 36, 7.8 }, { 39, 30, 7.4 } } do -- laid in rings of slabs
			Kit.ring(o, ring[1] - 4, ring[2], function(cf, k)
				fine(
					g,
					"Block",
					v((ring[1] - 4) * math.pi * 2 / ring[2] * 0.96, 0.5, ring[3]),
					cf * CFrame.new(0, -0.12, 0),
					rgb(142, 126, 192):Lerp(if (k + i) % 2 == 0 then DARK else PALE, 0.08 + k % 3 * 0.05),
					M.Slate,
					"smooth"
				)
			end)
		end
		Kit.disc(g, o, R + 7, -1.2, 6, DARK, M.Slate)
		Kit.disc(g, o, R - 4, 0.06, 0.4, rgb(142, 126, 192), M.Cobblestone, SOFT)
		Kit.disc(g, o, 34, 0.1, 0.4, rgb(112, 96, 164), M.Slate, SOFT)
		Kit.disc(g, o, 19, 0.14, 0.4, rgb(156, 138, 206), M.Marble, SOFT)
		for i = 0, 5 do
			Kit.disc(g, o, R - 4 - i * 9, -7 - i * 8, 9, DARK:Lerp(rgb(20, 12, 44), i / 6), M.Slate, SOFT)
		end
		-- glowing rings and runes on the floor
		for _, ring in { { 34, 60, HOT, 1 }, { 19, 36, COLD, 0.8 }, { R - 4, 90, PINK, 1.1 } } do
			Kit.ring(o, ring[1], ring[2], function(cf)
				part(g, "Block", v(ring[1] * math.pi * 2 / ring[2] * 0.86, 0.3, ring[4]), cf * CFrame.new(0, 0.1, 0), ring[3], M.Neon, GHOST)
			end)
		end
		for i = 0, 7 do
			local cf = CFrame.new(o) * CFrame.Angles(0, i / 8 * math.pi * 2, 0)
			part(g, "Block", v(0.9, 0.3, 20), cf * CFrame.new(0, 0.12, -45), HOT, M.Neon, GHOST)
			for k = 0, 2 do
				part(g, "Block", v(4.4 - k * 1.2, 0.3, 0.8), cf * CFrame.new(0, 0.12, -38 - k * 5), HOT, M.Neon, GHOST)
			end
			part(g, "Cylinder", v(0.3, 5, 5), cf * CFrame.Angles(0, 0.39, 0) * CFrame.new(0, 0.12, -26.5) * UP, COLD, M.Neon, GHOST)
			part(g, "Cylinder", v(0.34, 3.4, 3.4), cf * CFrame.Angles(0, 0.39, 0) * CFrame.new(0, 0.14, -26.5) * UP, DARK, M.Slate, GHOST)
		end
		Kit.star(g, CFrame.new(o + v(0, 0.2, 0)) * CFrame.Angles(-math.pi / 2, 0, 0), 13, 0.3, HOT, M.Neon, GHOST)
	end)
	piece("ArenaEdge", o, function(g)
		-- a broken kerb, pillars and torches around the edge
		Kit.ring(o, R + 3, 44, function(cf, i)
			if i % 7 ~= 3 then
				part(
					g,
					"Block",
					v(7.4, rand(2, 3.6), 3),
					cf * CFrame.new(0, 1, 0) * CFrame.Angles(0, rand(-0.05, 0.05), rand(-0.04, 0.04)),
					if i % 2 == 0 then STONE else PALE,
					M.Slate,
					{ CastShadow = false }
				)
			end
		end)
		Kit.ring(o, R + 12, 14, function(cf, i)
			local tall = if i % 3 == 0 then rand(9, 15) else rand(22, 34)
			part(g, "Cylinder", v(3, 9, 9), cf * CFrame.new(0, -1.5, 0) * UP, DARK, M.Slate, SOFT)
			part(g, "Cylinder", v(26, 7, 7), cf * CFrame.new(0, -15, 0) * UP, DARK, M.Slate, GHOST)
			part(g, "Cylinder", v(tall, 5.4, 5.4), cf * CFrame.new(0, tall / 2, 0) * UP, STONE, M.Marble, Kit.as("off", SOFT))
			Dressing.column(g, cf, tall, 2.5, STONE, nil, HOT)
			for k = 1, math.floor(tall / 8) do
				part(g, "Cylinder", v(0.7, 5.9, 5.9), cf * CFrame.new(0, k * 7.4, 0) * UP, HOT, M.Neon, GHOST)
			end
			if i % 3 == 0 then
				part(g, "Block", v(4.4, 3, 4.4), cf * CFrame.new(0.6, tall + 0.6, 0) * CFrame.Angles(0.4, 0.3, 0.5), PALE, M.Marble, GHOST)
			else
				part(g, "Cylinder", v(1.8, 8.4, 8.4), cf * CFrame.new(0, tall + 0.8, 0) * UP, PALE, M.Marble, OFF)
				turn(g, cf * CFrame.new(0, tall - 0.2, 0), { { 1.6, 0 }, { 2, 0.4 }, { 3.6, 1.2 }, { 4.4, 2.2 }, { 4.4, 2.6 }, { 3.8, 2.6 }, { 0, 1.8, 0.6 } }, PALE, M.SmoothPlastic, 20)
				local flame = part(g, "Round", v(3.6, 5.6, 3.6), cf * CFrame.new(0, tall + 4.4, 0), PINK, M.Neon, Kit.as("flame", GHOST))
				part(g, "Round", v(5, 3.4, 5), cf * CFrame.new(0, tall + 2.6, 0), HOT, M.Neon, Kit.as("flame", GHOST))
				if i % 3 == 1 then
					Kit.glow(flame, HOT, 60, 2)
				end
			end
		end, 0.2)
	end)
	-- crystals and rocks adrift in the void
	for i = 1, 26 do
		local a, r = i * 2.4, rand(92, 210)
		local at = o + v(math.sin(a) * r, rand(-22, -6), math.cos(a) * r)
		local s = rand(12, 30)
		piece("Drift", at, function(g)
			part(g, "Round", v(s * 1.7, s * 0.9, s * 1.5), CFrame.new(at) * CFrame.Angles(rand(-0.2, 0.2), rand(0, 3), rand(-0.2, 0.2)), DARK:Lerp(STONE, rand(0, 0.7)), M.Slate, GHOST)
			for k = 1, 3 do
				local lean = CFrame.Angles(rand(-0.4, 0.4), rand(0, 3), rand(-0.4, 0.4))
				crystal(g, at + v(rand(-s, s) * 0.4, s * 0.3, rand(-s, s) * 0.4), rand(9, 26), rand(2.4, 5), ({ HOT, PINK, COLD })[(i + k) % 3 + 1], lean)
			end
		end)
	end
	for i = 1, 30 do
		local a, r = i * 1.9, rand(86, 240)
		local s = rand(3, 12)
		local tone = DARK:Lerp(PALE, i % 4 * 0.2)
		Kit.prop(home, `asteroid:{Kit.hex(tone)}`, CFrame.new(o + v(math.sin(a) * r, rand(8, 78), math.cos(a) * r)) * CFrame.Angles(rand(0, 3), rand(0, 3), 0), s, 3, function(g, cf, k)
			part(g, "Round", v(k * 1.4, k, k * 1.2), cf, tone, M.Slate, GHOST)
		end)
	end
	-- the rift itself: a spiral of light behind the arena
	local g = home
	local eye = o + v(0, 62, 230)
	for arm = 0, 2 do
		for i = 0, 26 do
			local a = arm * 2.09 + i * 0.2
			local r = 9 + i * 2.9
			part(
				g,
				"Round",
				v(6 + i * 0.6, 4 + i * 0.3, 3),
				CFrame.new(eye + v(math.cos(a) * r, math.sin(a) * r, i * 0.5)) * CFrame.Angles(0, 0, a + 1.75),
				({ HOT, PINK, COLD })[arm + 1]:Lerp(DARK, i / 46),
				M.Neon,
				GHOST
			)
		end
	end
	part(g, "Ball", v(26, 26, 26), CFrame.new(eye), Kit.WHITE, M.Neon, GHOST)
	-- the void: a dark sea without a horizon
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			part(g, "Block", v(1400, 4, 1400), CFrame.new(o + v(x * 700, -46, z * 700)), rgb(46, 20, 88), M.SmoothPlastic, GHOST)
		end
	end
	Kit.ring(o + v(0, -42, 0), 150, 40, function(cf, i)
		part(g, "Block", v(18, 0.6, 2.4), cf * CFrame.new(0, 0, (i % 5) * 9), if i % 2 == 0 then HOT else rgb(110, 50, 190), M.Neon, GHOST)
	end)
	-- the balcony
	piece("Balcony", require("./kit").load("Raid").STAND, function(g)
		local stand = require("./kit").load("Raid").STAND
		Kit.disc(g, stand, 13, 0 + stand.Y, 3, STONE, M.Slate)
		Kit.disc(g, stand, 11, 0.2 + stand.Y, 0.4, rgb(98, 84, 148), M.Marble, SOFT)
		Kit.disc(g, stand, 7, stand.Y - 3, 9, DARK, M.Slate, GHOST)
		Kit.disc(g, stand, 3.4, stand.Y - 12, 34, DARK, M.Slate, GHOST)
		Kit.ring(stand, 12.2, 22, function(cf, i)
			part(g, "Block", v(3.7, 0.7, 0.9), cf * CFrame.new(0, 3.4, 0), PALE, M.Marble, SOFT)
			part(g, "Cylinder", v(3.4, 0.9, 0.9), cf * CFrame.new(1.7, 1.7, 0) * UP, PALE, M.Marble, OFF)
			turn(g, cf * CFrame.new(1.7, 0, 0), { { 0.6, 0 }, { 0.6, 0.3 }, { 0.3, 0.6 }, { 0.62, 1.4 }, { 0.5, 2 }, { 0.26, 2.6 }, { 0.5, 3 }, { 0.5, 3.2 } }, PALE, M.SmoothPlastic, 10)
			if i % 5 == 0 then
				part(g, "Ball", v(1.7, 1.7, 1.7), cf * CFrame.new(1.7, 4.6, 0), COLD, M.Neon, GHOST)
			end
		end)
	end)
	local stand = require("./kit").load("Raid").STAND
	part(g, "Block", v(25, 14, 1), CFrame.new(stand + v(0, 7, -12.4)), DARK, nil, { Transparency = 1, CanTouch = false, CastShadow = false })
end

return Arena
