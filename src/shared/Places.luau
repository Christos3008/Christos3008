--!strict
-- The places expeditions sail to, each as a small scene that stands on a round piece of sea. Drawn with Sculpt; seen
-- from the front (-Z) and a little above. sky: the colours behind it, from top to bottom.
local Sculpt = require(script.Parent.Sculpt)
local v, rgb = Vector3.new, Color3.fromRGB
local METAL, GLASS, WOOD, STONE = Enum.Material.Metal, Enum.Material.Glass, Enum.Material.WoodPlanks, Enum.Material.Slate
local SAND, GRASS, ROCK, SNOW = rgb(246, 220, 160), rgb(108, 200, 92), rgb(136, 130, 150), rgb(244, 248, 255)
local TRUNK, LEAF, RED, GOLD, BROWN = rgb(150, 104, 66), rgb(84, 184, 88), rgb(236, 78, 78), rgb(255, 204, 82), rgb(112, 78, 56)

local Places = {}
local function sky(top: Color3, low: Color3): { Color3 }
	return { top, low }
end
local DAY, DUSK, NIGHT = sky(rgb(86, 176, 255), rgb(206, 240, 255)), sky(rgb(255, 128, 122), rgb(255, 222, 150)), sky(rgb(34, 30, 92), rgb(110, 92, 190))
local DREAM, SPACE = sky(rgb(166, 124, 255), rgb(255, 204, 236)), sky(rgb(18, 14, 52), rgb(92, 48, 140))

-- pieces that several places share -----------------------------------------------------------
local function sea(k: any, color: Color3, foam: Color3?)
	k.cyl(0, -1.35, 0, 7.4, 0.7, 7.4, k.dark(color, 0.3))
	k.cyl(0, -1.05, 0, 7.2, 0.3, 7.2, color)
	for i = 0, 6 do -- wavelets
		local t = i * 2.4
		local r = 2.5 + (i % 3) * 0.35
		k.o(math.cos(t) * r, -0.9, math.sin(t) * r, 0.8, 0.06, 0.14, foam or k.light(color, 0.6), 0, math.deg(-t) + 90)
	end
end
local function isle(k: any, x: number, z: number, w: number, d: number, tall: number, top: Color3, shore: Color3?)
	k.o(x, -0.95, z, w * 1.22, 0.5, d * 1.22, shore or SAND)
	k.o(x, -0.9, z, w, tall * 2, d, top)
end
local function palm(k: any, x: number, y: number, z: number, tall: number, lean: number)
	k.chain(5, v(x, y, z), v(x + lean * 0.2, y + tall * 0.6, z), v(x + lean, y + tall, z), 0.3, 0.22, { TRUNK, k.dark(TRUNK, 0.15) })
	for i = 0, 5 do
		local t = i / 6 * 360
		k.o(x + lean + math.cos(math.rad(t)) * 0.55, y + tall + 0.02, z + math.sin(math.rad(t)) * 0.55, 1.25, 0.12, 0.42, if i % 2 == 0 then LEAF else k.light(LEAF, 0.2), 0, -t, -18)
	end
	k.o(x + lean + 0.12, y + tall - 0.16, z - 0.14, 0.26, 0.26, 0.26, BROWN)
end
local function gull(k: any, x: number, y: number, z: number, s: number, color: Color3?)
	for side = -1, 1, 2 do
		k.o(x + side * 0.26 * s, y + 0.06 * s, z, 0.62 * s, 0.08 * s, 0.2 * s, color or k.white, 0, 0, side * 22)
	end
	k.o(x, y, z, 0.22 * s, 0.2 * s, 0.46 * s, color or k.white)
end
local function moon(k: any, x: number, y: number, z: number, s: number, color: Color3)
	k.o(x, y, z, s, s, s, color, 0, 0, 0, k.neon)
	k.o(x - s * 0.16, y + s * 0.12, z - s * 0.4, s * 0.22, s * 0.22, s * 0.16, k.dark(color, 0.14), 0, 0, 0, k.neon)
end
local function shard(k: any, x: number, y: number, z: number, w: number, tall: number, color: Color3, rx: number?, rz: number?, material: Enum.Material?, clear: number?)
	k.box(x, y, z, w, tall, w, color, rx, 45, rz, material or GLASS, clear)
end
local function dots(k: any, list: { { number } }, size: number, color: Color3) -- stars in the sky
	for _, at in list do
		k.o(at[1], at[2], at[3] or 2.4, size, size, size, color, 0, 0, 0, k.neon)
	end
end
local STARS = { { -2.6, 3 }, { -1.4, 3.9 }, { 0.7, 4.2 }, { 2.4, 3.5 }, { 2.9, 2.2 }, { -3, 1.7 } }

type Def = { id: string, name: string, line: string, sky: { Color3 }, main: string, side: string, potion: string, draw: (any) -> () }
Places.List = {
	-- Starfall Isles
	{
		id = "gull",
		name = "Gull Rock",
		line = "The gulls ate our lunch. We named one Kevin.",
		sky = DAY,
		main = "glass",
		side = "bits",
		potion = "coins",
		draw = function(k)
			sea(k, rgb(64, 176, 214))
			k.o(0.1, -0.5, 0.3, 3.6, 1.5, 3, ROCK, 0, 0, 0, STONE)
			k.o(-0.3, 0.5, 0.5, 2.4, 2, 2, k.light(ROCK, 0.12), 0, 0, 8, STONE)
			k.o(0.4, 1.4, 0.6, 1.5, 1.6, 1.3, k.light(ROCK, 0.24), 0, 0, -10, STONE)
			k.o(0.4, 2.12, 0.5, 1, 0.24, 0.9, k.white)
			for _, at in { { 0.4, 2.5, 0.4 }, { -0.9, 1.5, -0.2 }, { 1.3, 0.5, -0.8 } } do
				k.o(at[1], at[2], at[3], 0.6, 0.5, 0.85, k.white)
				k.o(at[1], at[2] + 0.36, at[3] - 0.34, 0.38, 0.38, 0.38, k.white)
				k.o(at[1], at[2] + 0.32, at[3] - 0.6, 0.12, 0.1, 0.3, rgb(255, 170, 50))
				k.o(at[1] - 0.1, at[2] + 0.42, at[3] - 0.5, 0.08, 0.09, 0.06, k.black)
				k.o(at[1] + 0.1, at[2] + 0.42, at[3] - 0.5, 0.08, 0.09, 0.06, k.black)
				k.o(at[1], at[2] + 0.02, at[3] + 0.14, 0.64, 0.28, 0.7, rgb(176, 186, 204))
			end
			gull(k, -2, 2.9, 0.6, 1.4)
			gull(k, 2.1, 3.3, 1, 1.1)
		end,
	},
	{
		id = "light",
		name = "Old Lighthouse",
		line = "The lamp still works. So does the spooky staircase.",
		sky = DUSK,
		main = "bits",
		side = "glass",
		potion = "luck",
		draw = function(k)
			sea(k, rgb(58, 142, 196))
			isle(k, 0.2, 0.3, 4, 3.2, 0.4, GRASS, ROCK)
			for i = 0, 4 do
				local w = 1.6 - i * 0.18
				k.cyl(0.5, 0 + i * 0.72, 0.5, w, 0.74, w, if i % 2 == 0 then k.white else RED)
			end
			k.cyl(0.5, 3.34, 0.5, 1.25, 0.14, 1.25, rgb(62, 56, 80), 0, 0, 0, METAL)
			k.cyl(0.5, 3.68, 0.5, 0.62, 0.6, 0.62, rgb(255, 236, 150), 0, 0, 0, k.neon)
			k.o(0.5, 4.1, 0.5, 1.05, 0.72, 1.05, RED)
			k.o(-1.2, 3.7, 0.4, 2.8, 0.7, 0.5, rgb(255, 236, 150), 0, 0, -4, k.neon, 0.7)
			k.box(0.5, 0.02, -0.34, 0.42, 0.7, 0.12, BROWN)
			k.box(-1.2, -0.1, 0.5, 1.2, 0.8, 1, k.white)
			k.wedge(-1.2, 0.5, 0.25, 1.4, 0.5, 0.55, RED)
			k.wedge(-1.2, 0.5, 0.78, 1.4, 0.5, 0.55, RED, 0, 180)
			k.box(-1.2, -0.02, -0.02, 0.32, 0.32, 0.06, rgb(255, 226, 130), 0, 0, 0, k.neon)
			for i = 0, 3 do
				k.o(-1.9 + i * 1.25, -0.85, -1.5 - (i % 2) * 0.3, 0.7, 0.5, 0.6, ROCK, 0, i * 40, 0, STONE)
			end
		end,
	},
	{
		id = "whale",
		name = "Whale Shallows",
		line = "A whale said hi. We said hi back, for an hour.",
		sky = DAY,
		main = "glass",
		side = "teeth",
		potion = "power",
		draw = function(k)
			sea(k, rgb(54, 168, 206))
			local blue, pale = rgb(74, 116, 190), rgb(226, 240, 252)
			k.o(0.2, -0.35, 0.1, 4, 2.2, 2.4, blue, 0, 18)
			k.o(-0.5, -0.7, -0.6, 2.8, 1.4, 1.6, pale, 0, 18)
			k.chain(4, v(1.9, -0.3, 0.8), v(2.7, 0.2, 1.1), v(2.8, 1.4, 1.2), 1, 0.36, blue)
			k.o(2.4, 1.75, 1.1, 1, 0.24, 0.6, blue, 0, 0, 26)
			k.o(3.2, 1.75, 1.3, 1, 0.24, 0.6, blue, 0, 0, -26)
			k.o(-1.2, 0.05, -0.75, 0.2, 0.26, 0.16, k.black)
			k.o(-1.24, 0.1, -0.84, 0.08, 0.1, 0.06, k.white, 0, 0, 0, k.neon)
			for i = -1, 1 do -- its fountain
				k.chain(4, v(-0.1, 0.8, 0.1), v(-0.1 + i * 0.2, 2.4, 0.1), v(-0.1 + i * 0.9, 1.9 + (1 - math.abs(i)) * 0.7, 0.1), 0.22, 0.34, rgb(210, 244, 255), GLASS)
			end
			isle(k, -2.3, 1.6, 1.3, 1.2, 0.25, SAND)
			palm(k, -2.3, -0.7, 1.6, 1.9, 0.4)
			gull(k, 1.4, 3.3, 0.8, 1.2)
		end,
	},
	{
		id = "cove",
		name = "Smuggler's Cove",
		line = "Found a secret door. Behind it: more secret doors.",
		sky = NIGHT,
		main = "dust",
		side = "glass",
		potion = "coins",
		draw = function(k)
			sea(k, rgb(44, 104, 160))
			local cliff = rgb(96, 90, 126)
			k.o(0, 0.6, 1.3, 5.4, 4.2, 2.6, cliff, 0, 0, 0, STONE)
			k.o(-2, 0, 0.6, 2, 2.6, 2, k.light(cliff, 0.1), 0, 0, 0, STONE)
			k.o(2.1, -0.1, 0.5, 1.9, 2.3, 2, k.light(cliff, 0.1), 0, 0, 0, STONE)
			k.o(0, 0.1, 0.18, 2.3, 2.7, 0.9, rgb(24, 18, 44))
			k.o(0, -0.3, -0.05, 1.5, 1.4, 0.7, rgb(255, 176, 74), 0, 0, 0, k.neon, 0.35)
			k.o(0, -0.92, -0.5, 2.9, 0.3, 1.8, SAND)
			k.box(0.1, -0.5, -0.55, 0.95, 0.5, 0.6, BROWN, 0, 14, 0, WOOD)
			k.box(0.1, -0.12, -0.42, 0.95, 0.2, 0.6, BROWN, -40, 14, 0, WOOD)
			k.o(0.1, -0.24, -0.55, 0.8, 0.3, 0.46, GOLD, 0, 14, 0, METAL)
			k.o(-0.7, -0.7, -0.9, 0.24, 0.24, 0.1, GOLD, 40, 0, 0, METAL)
			for side = -1, 1, 2 do
				k.box(side * 1.25, 0, -0.5, 0.12, 1.1, 0.12, BROWN)
				k.o(side * 1.25, 0.7, -0.5, 0.36, 0.5, 0.36, rgb(255, 150, 50), 0, 0, 0, k.neon)
			end
			k.o(0, 2.7, 1.2, 2.4, 0.7, 1.4, LEAF)
			moon(k, 2.3, 3.6, 2, 1, rgb(255, 246, 206))
			dots(k, { { -2.4, 3.4 }, { -0.9, 4 }, { 0.9, 3.7 } }, 0.14, rgb(255, 250, 220))
		end,
	},
	{
		id = "bell",
		name = "Sunken Bell Tower",
		line = "The bell rings at noon, even under water.",
		sky = DAY,
		main = "dust",
		side = "bits",
		potion = "luck",
		draw = function(k)
			sea(k, rgb(52, 158, 176))
			local stone = rgb(214, 204, 186)
			k.box(0.2, 0.1, 0.4, 2, 2.4, 2, stone, 0, 20, 7, STONE)
			for _, c in { { -0.6, -0.5 }, { 0.9, -0.7 }, { -0.4, 1 }, { 1.2, 0.8 } } do
				k.box(c[1] - 0.08, 2, c[2] + 0.3, 0.42, 1.7, 0.42, k.light(stone, 0.2), 0, 20, 7, STONE)
			end
			k.box(0.02, 2.95, 0.4, 2.3, 0.3, 2.3, stone, 0, 20, 7, STONE)
			k.o(-0.04, 3.45, 0.4, 1.9, 1.2, 1.9, rgb(86, 168, 158), 0, 0, 7)
			k.o(-0.12, 4.15, 0.4, 0.22, 0.6, 0.22, GOLD, 0, 0, 7, METAL)
			k.o(0.1, 2.1, 0.35, 0.95, 1.05, 0.95, GOLD, 0, 0, -6, METAL)
			k.cyl(0.05, 1.68, 0.35, 1.15, 0.2, 1.15, k.dark(GOLD, 0.15), 0, 0, -6, METAL)
			k.o(0.02, 1.5, 0.35, 0.3, 0.3, 0.3, BROWN)
			k.o(0.1, 0.3, -0.62, 0.7, 1, 0.2, rgb(60, 70, 96), 0, 20, 7)
			for i = 0, 3 do
				k.chain(3, v(-1.6 + i * 1.1, -0.9, -1.1), v(-1.7 + i * 1.1, -0.4, -1.1), v(-1.5 + i * 1.1, 0.1 + i % 2 * 0.2, -1.1), 0.24, 0.12, rgb(70, 170, 120))
			end
			k.o(-2.3, -0.6, 0.9, 1, 1, 0.9, stone, 20, 30, 24, STONE)
			k.o(2.4, 0.2, -0.6, 0.62, 0.34, 0.22, rgb(255, 150, 60), 0, 0, 24)
			k.o(2.78, 0.06, -0.6, 0.24, 0.34, 0.1, rgb(255, 150, 60), 0, 0, 24)
		end,
	},
	{
		id = "atoll",
		name = "Palm Atoll",
		line = "Coconut count: 41. Hammock count: 1. Big problem.",
		sky = DAY,
		main = "bits",
		side = "teeth",
		potion = "coins",
		draw = function(k)
			sea(k, rgb(70, 206, 214))
			k.ring(0, -0.85, 0.2, 2.3, 16, "flat", function(x, y, z, angle)
				if z > -1.7 then
					k.o(x, y, z, 1.2, 0.7, 1.3, SAND, 0, angle)
				end
			end)
			k.cyl(0, -0.86, 0.2, 3.6, 0.14, 3.6, rgb(140, 236, 226))
			palm(k, -1.7, -0.6, 1, 2.6, -0.5)
			palm(k, 1.6, -0.6, 1.1, 3, 0.5)
			palm(k, 0.1, -0.6, 2.2, 2, 0.2)
			k.chain(7, v(-1.8, 0.7, 0.9), v(0, -0.4, 0.8), v(1.8, 0.8, 1), 0.34, 0.34, { RED, k.white })
			k.o(0.05, 0.42, 0.8, 0.95, 0.36, 0.5, rgb(255, 190, 90))
			k.o(-0.5, 0.56, 0.75, 0.42, 0.42, 0.42, rgb(255, 190, 90))
			for i, at in { { 1.5, -1.1 }, { 1.9, -0.8 }, { 1.7, -0.95 } } do
				k.o(at[1], -0.35 + (if i == 3 then 0.3 else 0), at[2], 0.36, 0.36, 0.36, BROWN)
			end
		end,
	},
	{
		id = "cape",
		name = "Thunder Cape",
		line = "Lightning hits the rock every minute. Great haircuts!",
		sky = sky(rgb(52, 58, 96), rgb(150, 160, 200)),
		main = "dust",
		side = "teeth",
		potion = "power",
		draw = function(k)
			sea(k, rgb(56, 100, 140))
			local dark = rgb(90, 92, 118)
			k.o(0.2, -0.4, 0.4, 3.6, 1.6, 3, dark, 0, 0, 0, STONE)
			k.o(0.4, 0.8, 0.6, 1.9, 3, 1.7, k.light(dark, 0.1), 0, 0, -6, STONE)
			k.o(0.1, 2.1, 0.6, 0.9, 1.4, 0.9, k.light(dark, 0.2), 0, 0, 8, STONE)
			for i, c in { { -1.5, 3.9, 1.7 }, { -0.4, 4.2, 2.2 }, { 1, 4.1, 2 }, { 2.1, 3.8, 1.5 } } do
				k.o(c[1], c[2], 0.7, c[3], 1, 1.4, if i % 2 == 0 then rgb(118, 124, 160) else rgb(94, 98, 134))
			end
			local spark = rgb(255, 240, 110)
			k.box(0.42, 3.35, 0.2, 0.2, 0.8, 0.12, spark, 0, 0, -28, k.neon)
			k.box(0.28, 2.85, 0.2, 0.5, 0.16, 0.12, spark, 0, 0, 10, k.neon)
			k.box(0.2, 2.5, 0.2, 0.18, 0.8, 0.12, spark, 0, 0, -28, k.neon)
			k.box(-1.6, 3, 0.4, 0.14, 0.7, 0.1, spark, 0, 0, -28, k.neon)
			k.box(-1.7, 2.5, 0.4, 0.14, 0.6, 0.1, spark, 0, 0, -20, k.neon)
			for i = 0, 5 do
				k.box(-2.4 + i * 0.95, 1.6 + (i * 7 % 5) * 0.3, -0.7 + i % 2, 0.05, 0.6, 0.05, rgb(170, 210, 255), 0, 0, -14, GLASS)
			end
			k.chain(5, v(-2.6, -0.8, -1), v(-1.9, 0.4, -0.9), v(-1.1, -0.2, -0.8), 0.5, 0.36, rgb(214, 238, 255))
		end,
	},
	{
		id = "foot",
		name = "Giant's Footprint",
		line = "It took us all day to walk around one toe.",
		sky = DUSK,
		main = "teeth",
		side = "glass",
		potion = "power",
		draw = function(k)
			sea(k, rgb(66, 160, 190))
			k.o(0, -0.95, 0.3, 6.6, 0.5, 5.6, SAND)
			k.o(0, -0.9, 0.4, 5.6, 2.9, 4.6, rgb(150, 196, 92)) -- a hill, so the print shows
			local mud = rgb(126, 92, 70)
			local function press(x: number, z: number, w: number, d: number, color: Color3, up: number?)
				local y = -0.9 + 1.45 * math.sqrt(1 - (x / 2.8) ^ 2 - ((z - 0.4) / 2.3) ^ 2)
				k.o(x, y + (up or 0), z, w, 0.22, d, color, -math.deg(math.atan(0.4 * (0.4 - z) / (y + 0.9))), 0, math.deg(math.atan(-0.27 * x / (y + 0.9))))
			end
			press(0, 0.7, 1.2, 1.3, mud)
			press(0.2, 0, 1, 1.4, mud)
			press(0.05, -0.75, 1.8, 1.1, mud)
			for i = 0, 4 do
				press(-0.85 + i * 0.43, -1.48 + math.abs(i - 1) * 0.09, 0.44 - i * 0.035, 0.42 - i * 0.03, mud)
			end
			press(0, 0.7, 0.85, 0.85, rgb(104, 200, 222), 0.03)
			for _, at in { { -1.9, 0.8, 1.1 }, { 1.9, 0.9, 1.3 }, { 0.7, 2.1, 1.1 } } do
				k.cyl(at[1], 0.3, at[2], 0.2, 1.1, 0.2, TRUNK)
				k.o(at[1], 1 * at[3], at[2], 0.95 * at[3], 0.95 * at[3], 0.95 * at[3], LEAF)
			end
			k.box(-1.9, 0, -0.9, 0.1, 1.1, 0.1, BROWN)
			k.box(-1.9, 0.5, -0.96, 0.8, 0.42, 0.08, rgb(226, 180, 120), 0, 0, 5, WOOD)
			k.box(-1.9, 0.5, -1.02, 0.5, 0.08, 0.04, BROWN, 0, 0, 5)
		end,
	},
	-- Dreamtide
	{
		id = "paper",
		name = "Paper Harbour",
		line = "Every ship here is folded by hand. Please don't sneeze.",
		sky = sky(rgb(255, 176, 190), rgb(255, 244, 226)),
		main = "glass",
		side = "dust",
		potion = "coins",
		draw = function(k)
			sea(k, rgb(150, 214, 240), k.white)
			local function ship(x: number, z: number, s: number, color: Color3, turn: number)
				k.wedge(x - 0.62 * s, -0.55, z, 0.8 * s, 0.7 * s, 1.24 * s, color, 180, 90 + turn)
				k.wedge(x + 0.62 * s, -0.55, z, 0.8 * s, 0.7 * s, 1.24 * s, k.dark(color, 0.08), 180, -90 + turn)
				k.wedge(x - 0.4 * s, 0.35 * s, z, 0.12, 1.2 * s, 0.8 * s, k.white, 0, -90 + turn)
				k.wedge(x + 0.4 * s, 0.35 * s, z, 0.12, 1.2 * s, 0.8 * s, k.light(color, 0.5), 0, 90 + turn)
			end
			ship(-0.2, -0.4, 1.5, rgb(255, 120, 130), 0)
			ship(-2, 1.3, 0.9, rgb(110, 180, 255), 14)
			ship(2, 1, 1, rgb(255, 206, 90), -12)
			k.box(0.6, -0.5, 2.2, 5, 0.3, 0.8, rgb(250, 240, 220))
			for i = 0, 3 do
				local tone = ({ rgb(255, 150, 120), rgb(130, 200, 255), rgb(160, 220, 140), rgb(255, 210, 110) })[i + 1]
				k.box(-1.4 + i * 1.25, 0.2 + i % 2 * 0.2, 2.4, 1, 1.3 + i % 2 * 0.4, 0.8, k.light(tone, 0.5))
				k.wedge(-1.4 + i * 1.25, 1.1 + i % 2 * 0.4, 2.15, 1.16, 0.5, 0.5, tone)
				k.wedge(-1.4 + i * 1.25, 1.1 + i % 2 * 0.4, 2.65, 1.16, 0.5, 0.5, tone, 0, 180)
			end
			gull(k, 1.6, 2.9, 0.4, 1.4)
			gull(k, -1.4, 3.3, 0.9, 1.1)
		end,
	},
	{
		id = "lantern",
		name = "Lantern Reef",
		line = "At night the whole reef glows. We forgot to sleep.",
		sky = NIGHT,
		main = "bits",
		side = "glass",
		potion = "luck",
		draw = function(k)
			sea(k, rgb(40, 84, 150), rgb(150, 220, 255))
			for i, at in { { -2, 0.8, 1.6 }, { -0.7, -0.6, 1.1 }, { 0.8, 0.9, 2.1 }, { 2.1, -0.3, 1.4 }, { 0.6, -1.7, 0.8 } } do
				local tone = ({ rgb(255, 120, 150), rgb(255, 170, 90), rgb(180, 120, 255), rgb(90, 220, 210), rgb(255, 214, 100) })[i]
				for b = -1, 1 do
					k.chain(3, v(at[1], -0.95, at[2]), v(at[1] + b * 0.25, -0.95 + at[3] * 0.5, at[2]), v(at[1] + b * 0.55, -0.95 + at[3] * (1 - math.abs(b) * 0.25), at[2]), 0.36, 0.2, tone)
				end
				local top = -0.55 + at[3]
				k.o(at[1], top + 0.36, at[2], 0.7, 0.8, 0.7, k.light(tone, 0.5), 0, 0, 0, k.neon)
				k.cyl(at[1], top + 0.78, at[2], 0.42, 0.1, 0.42, BROWN)
				k.cyl(at[1], top - 0.04, at[2], 0.42, 0.1, 0.42, BROWN)
			end
			for i, at in { { -1.4, 2.6 }, { 0, 3.5 }, { 1.6, 3 } } do
				k.o(at[1], at[2], 0.8, 0.46, 0.56, 0.46, if i == 2 then rgb(255, 180, 110) else rgb(255, 226, 140), 0, 0, 0, k.neon)
			end
			k.o(-2.2, -0.3, -1.3, 0.6, 0.34, 0.24, rgb(120, 240, 255), 0, 0, 12, k.neon)
			k.o(-1.84, -0.24, -1.3, 0.22, 0.32, 0.1, rgb(120, 240, 255), 0, 0, 12, k.neon)
			dots(k, STARS, 0.12, rgb(255, 250, 220))
		end,
	},
	{
		id = "orchard",
		name = "Cloud Orchard",
		line = "The apples float up when they're ripe. Bring a net.",
		sky = DREAM,
		main = "bits",
		side = "dust",
		potion = "luck",
		draw = function(k)
			sea(k, rgb(150, 190, 250), k.white)
			for _, c in { { -1.5, 0.1, 0.4, 2.4 }, { 0, -0.1, 0, 3 }, { 1.5, 0.1, 0.5, 2.4 }, { 0.2, 0.2, 1.2, 2.8 } } do
				k.o(c[1], c[2], c[3], c[4], 1.3, 2.2, k.white)
				k.o(c[1], c[2] - 0.4, c[3], c[4] * 0.96, 1, 2.1, rgb(224, 214, 250))
			end
			for i, at in { { -1.4, 0.5, 1.2 }, { 0.3, 0.9, 1.4 }, { 1.7, 0.4, 1.1 } } do
				k.chain(3, v(at[1], 0.6, at[2]), v(at[1] + 0.1, 1.2, at[2]), v(at[1], 1.7, at[2]), 0.32, 0.24, rgb(196, 150, 130))
				k.o(at[1], 1.6 + at[3] * 0.7, at[2], 1.5 * at[3], 1.2 * at[3], 1.4 * at[3], rgb(255, 196, 226))
				k.o(at[1] - 0.4, 1.4 + at[3] * 0.7, at[2] - 0.3, 1 * at[3], 0.8 * at[3], 0.9 * at[3], rgb(255, 222, 240))
				for a = 0, 2 do
					k.o(at[1] - 0.4 + a * 0.4, 1.35 + at[3] * 0.7 + (a * i) % 2 * 0.3, at[2] - 0.72, 0.26, 0.26, 0.26, RED)
				end
			end
			for i, at in { { -0.6, 3.6 }, { 1, 3.9 }, { 2.4, 3 } } do
				k.o(at[1], at[2], 0.2, 0.34, 0.34, 0.34, if i == 2 then GOLD else RED)
				k.o(at[1] + 0.08, at[2] + 0.22, 0.2, 0.2, 0.06, 0.1, LEAF, 0, 0, 24)
			end
		end,
	},
	{
		id = "giant",
		name = "Sleeping Colossus",
		line = "Shhh. He rolls over every hundred years.",
		sky = DUSK,
		main = "teeth",
		side = "dust",
		potion = "power",
		draw = function(k)
			sea(k, rgb(70, 140, 180))
			local moss, stone = rgb(112, 172, 96), rgb(150, 146, 140)
			k.o(0.9, -0.2, 0.9, 4.4, 2, 2.6, stone, 0, 0, 0, STONE)
			k.o(0.9, 0.3, 1, 4, 1.6, 2.3, moss)
			k.o(-1.5, 0.2, -0.1, 2.3, 2.3, 2, stone, 0, 0, 0, STONE)
			k.o(-1.5, 1, 0.1, 2.2, 1, 1.9, moss)
			for side = -1, 1, 2 do -- closed eyes
				k.chain(3, v(-1.5 + side * 0.65, 0.4, -0.98), v(-1.5 + side * 0.45, 0.2, -1.1), v(-1.5 + side * 0.22, 0.38, -1.12), 0.12, 0.12, rgb(70, 62, 74))
			end
			k.o(-1.5, 0.05, -1.14, 0.5, 0.62, 0.5, k.light(stone, 0.1), 0, 0, 0, STONE)
			k.chain(3, v(-1.8, -0.4, -1.02), v(-1.5, -0.52, -1.12), v(-1.2, -0.4, -1.02), 0.11, 0.11, rgb(70, 62, 74))
			k.chain(4, v(0, -0.2, -0.4), v(-0.4, -0.3, -1.4), v(-1.6, -0.75, -1.6), 0.95, 0.8, stone, STONE)
			for _, at in { { 0.4, 1.1, 0.8 }, { 1.7, 1.2, 1 }, { 2.4, 0.9, 0.8 } } do
				k.cyl(at[1], at[2] + 0.1, at[3], 0.14, 0.6, 0.14, TRUNK)
				k.o(at[1], at[2] + 0.6, at[3], 0.8, 0.9, 0.8, LEAF)
			end
			for i = 0, 2 do -- z z z
				local s, x, y = 0.34 + i * 0.12, -0.6 + i * 0.62, 2.2 + i * 0.62
				k.box(x, y + s * 0.5, -0.3, s, 0.1, 0.1, k.white, 0, 0, 0, k.neon)
				k.box(x, y, -0.3, s * 1.2, 0.1, 0.1, k.white, 0, 0, 45, k.neon)
				k.box(x, y - s * 0.5, -0.3, s, 0.1, 0.1, k.white, 0, 0, 0, k.neon)
			end
		end,
	},
	{
		id = "music",
		name = "Music Box Island",
		line = "The island plays one song. We know all the words now.",
		sky = DREAM,
		main = "dust",
		side = "glass",
		potion = "coins",
		draw = function(k)
			sea(k, rgb(120, 170, 236), k.white)
			local case, pink = rgb(120, 72, 150), rgb(255, 160, 200)
			k.box(0, -0.35, 0.4, 3.6, 1.2, 2.8, case)
			k.box(0, 0.28, 0.4, 3.8, 0.16, 3, GOLD, 0, 0, 0, METAL)
			k.box(0, 1.5, 1.95, 3.6, 2.6, 0.24, case, 12)
			k.box(0, 1.55, 1.78, 3.1, 2.1, 0.1, rgb(200, 230, 255), 12, 0, 0, GLASS)
			for i = -1, 1 do
				k.o(i * 1.1, -0.35, -1.02, 0.5, 0.5, 0.1, GOLD, 0, 0, 0, METAL)
			end
			k.cyl(0, 0.44, 0.2, 1.5, 0.2, 1.5, pink)
			k.o(0, 1.05, 0.2, 0.95, 0.6, 0.95, k.white) -- the dancer
			k.o(0, 1.5, 0.2, 0.42, 0.7, 0.36, pink)
			k.o(0, 2.05, 0.2, 0.5, 0.52, 0.48, rgb(255, 222, 196))
			k.o(0, 2.24, 0.26, 0.54, 0.4, 0.5, BROWN)
			k.o(0, 2.56, 0.26, 0.26, 0.26, 0.26, BROWN)
			k.chains(3, v(0.2, 1.7, 0.2), v(0.62, 2, 0.2), v(0.3, 2.8, 0.2), 0.14, 0.12, rgb(255, 222, 196))
			k.cyl(0, 0.7, 0.2, 0.12, 0.5, 0.12, rgb(255, 222, 196))
			k.o(2.1, -0.2, 0.4, 0.7, 0.24, 0.24, GOLD, 0, 0, 0, METAL)
			k.hoop(2.6, -0.2, 0.4, 0.34, 0.14, "front", GOLD, METAL, nil, 9)
			for _, at in { { -2.2, 2.2 }, { 2.1, 2.7 }, { -1.5, 3.5 } } do
				k.o(at[1], at[2], 0, 0.36, 0.28, 0.2, GOLD, 0, 0, 20, k.neon)
				k.box(at[1] + 0.15, at[2] + 0.4, 0, 0.08, 0.8, 0.08, GOLD, 0, 0, 0, k.neon)
			end
		end,
	},
	{
		id = "dunes",
		name = "Velvet Dunes",
		line = "Softest sand ever. We slid down 600 times.",
		sky = sky(rgb(255, 146, 170), rgb(255, 226, 190)),
		main = "teeth",
		side = "glass",
		potion = "power",
		draw = function(k)
			sea(k, rgb(120, 180, 220))
			local velvet = rgb(214, 96, 150)
			for i, d in { { -1.3, 1, 3.4, 1.7 }, { 1.4, 1.2, 3.2, 2.3 }, { 0, -0.2, 4.6, 1.2 }, { 2, -0.6, 2, 0.8 } } do
				k.o(d[1], -0.95, d[2], d[3], d[4] * 2, 2.4, velvet:Lerp(k.white, 0.1 + i % 3 * 0.12), 0, i * 20)
			end
			k.chain(8, v(1.5, 1.1, 0.9), v(0.6, 0.6, -0.4), v(-0.8, 0.1, -1.1), 0.2, 0.2, rgb(255, 214, 226), nil, 0.4)
			k.box(-0.95, 0.16, -1.2, 0.75, 0.1, 0.5, rgb(90, 190, 255), 8, 34)
			k.o(-0.95, 0.44, -1.2, 0.46, 0.46, 0.46, GOLD)
			k.o(-0.95, 0.82, -1.24, 0.42, 0.4, 0.4, GOLD)
			k.o(-2.2, 0.3, 0.8, 0.5, 1.7, 0.5, rgb(90, 190, 130))
			k.o(-2.55, 0.5, 0.75, 0.55, 0.3, 0.34, rgb(90, 190, 130), 0, 0, 30)
			k.o(-2.75, 0.8, 0.75, 0.3, 0.6, 0.3, rgb(90, 190, 130))
			k.o(-2.2, 1.2, 0.7, 0.36, 0.26, 0.36, rgb(255, 240, 120))
			k.o(2.2, 3.4, 2, 1.3, 1.3, 1.3, rgb(255, 236, 170), 0, 0, 0, k.neon)
		end,
	},
	{
		id = "mirror",
		name = "Upside-Down Lake",
		line = "Swam up. Fell into the sky. Would do it again.",
		sky = DREAM,
		main = "glass",
		side = "dust",
		potion = "luck",
		draw = function(k)
			sea(k, rgb(110, 160, 230), k.white)
			local lake = rgb(120, 226, 240)
			isle(k, 0, 0.3, 3.4, 2.8, 0.4, GRASS)
			for _, x in { -1, 0.9 } do
				k.cyl(x, 0, 0.5, 0.2, 0.7, 0.2, TRUNK)
				k.o(x, 0.75, 0.5, 0.9, 1.2, 0.9, LEAF)
			end
			-- the same island, hanging from the sky
			k.o(0, 4, 0.3, 4.4, 0.5, 3.6, SAND)
			k.cyl(0, 4.14, 0.3, 5, 0.3, 4.2, lake, 0, 0, 0, GLASS)
			k.o(0, 3.9, 0.3, 3.4, 0.7, 2.8, GRASS)
			for _, x in { -1, 0.9 } do
				k.cyl(x, 3.2, 0.5, 0.2, 0.7, 0.2, TRUNK)
				k.o(x, 2.45, 0.5, 0.9, 1.2, 0.9, LEAF)
			end
			for i = 0, 4 do
				k.o(-0.05 + math.sin(i * 2) * 0.3, 0.2 + i * 0.7, -1, 0.2 + i % 2 * 0.1, 0.32, 0.2 + i % 2 * 0.1, lake, 0, 0, 0, GLASS, 0.15)
			end
			k.o(1.9, 2, -0.8, 0.62, 0.34, 0.24, rgb(255, 150, 90), 0, 0, 70)
			k.o(2.02, 1.64, -0.8, 0.3, 0.3, 0.1, rgb(255, 150, 90), 0, 0, 70)
		end,
	},
	{
		id = "kite",
		name = "Kite Festival",
		line = "Our kite won third prize. It was a sock.",
		sky = DAY,
		main = "bits",
		side = "teeth",
		potion = "coins",
		draw = function(k)
			sea(k, rgb(74, 180, 220))
			isle(k, 0, 0.4, 5, 3.6, 0.7, GRASS)
			for i, at in { { -1.7, 3, 0.9 }, { 0.2, 3.9, 1.2 }, { 1.9, 2.8, 0.8 } } do
				local tone = ({ RED, rgb(164, 96, 240), rgb(255, 204, 70) })[i]
				local x, y, s = at[1], at[2], at[3]
				k.box(x, y, 0.2, s, s, 0.1, tone, 0, 0, 45)
				k.box(x, y, 0.13, s * 0.5, s * 0.5, 0.06, k.light(tone, 0.5), 0, 0, 45)
				k.chain(5, v(x, y - s * 0.7, 0.2), v(x + 0.5, y - s * 1.2, 0.2), v(x - 0.2, y - s * 1.9, 0.2), 0.16, 0.16, { tone, k.white })
				k.chain(6, v(x, y, 0.3), v(x * 0.6, y * 0.4, 0.4), v(-1.2 + i * 0.6, 0.2, 0.4), 0.05, 0.05, k.white)
			end
			for i = 0, 2 do
				local x = -1 + i * 0.95
				local tone = ({ rgb(255, 170, 90), rgb(190, 140, 255), rgb(120, 220, 160) })[i + 1]
				k.o(x, 0.1, -0.2, 0.55, 0.62, 0.5, tone)
				k.o(x, 0.6, -0.24, 0.6, 0.55, 0.52, tone)
				k.o(x - 0.12, 0.64, -0.5, 0.08, 0.12, 0.06, k.black)
				k.o(x + 0.12, 0.64, -0.5, 0.08, 0.12, 0.06, k.black)
			end
			k.box(2, 0, -0.1, 1, 0.6, 0.6, rgb(255, 250, 240))
			k.box(2, 0.62, -0.1, 1.2, 0.2, 0.9, RED, 12)
		end,
	},
	-- The Beyond
	{
		id = "crater",
		name = "Crater Bay",
		line = "Jumped once. Came down after lunch.",
		sky = SPACE,
		main = "bits",
		side = "teeth",
		potion = "power",
		draw = function(k)
			sea(k, rgb(60, 60, 130), rgb(160, 150, 230))
			local dust = rgb(196, 196, 214)
			isle(k, 0, 0.3, 5.6, 4.6, 0.6, dust, k.dark(dust, 0.2))
			for _, c in { { -1.2, 0.2, 1.5 }, { 1.2, -0.3, 1.1 }, { 0.3, 1.3, 1.2 }, { 2, 0.9, 0.8 } } do
				k.hoop(c[1], -0.3, c[2], c[3] / 2, 0.3, "flat", k.light(dust, 0.3), nil, nil, 12)
				k.cyl(c[1], -0.36, c[2], c[3] * 0.9, 0.16, c[3] * 0.9, k.dark(dust, 0.35))
			end
			k.box(0, 0.5, 0.2, 0.08, 1.7, 0.08, k.white, 0, 0, 0, METAL)
			k.box(0.5, 1.12, 0.2, 0.95, 0.55, 0.06, rgb(90, 190, 255))
			k.o(0.45, 1.12, 0.14, 0.3, 0.3, 0.06, GOLD)
			k.o(-2, 1.9, -0.4, 0.7, 0.8, 0.7, k.white) -- someone who jumped
			k.o(-2, 2.5, -0.4, 0.85, 0.8, 0.8, k.white)
			k.o(-2, 2.5, -0.72, 0.6, 0.5, 0.3, rgb(70, 110, 190), 0, 0, 0, GLASS)
			k.chain(3, v(-1.7, 2, -0.4), v(-1.3, 2.2, -0.4), v(-1.2, 2.7, -0.4), 0.24, 0.24, k.white)
			k.chain(3, v(-2.3, 2, -0.4), v(-2.7, 2.1, -0.4), v(-2.8, 2.6, -0.4), 0.24, 0.24, k.white)
			k.o(2.2, 3.4, 2, 1.7, 1.7, 1.7, rgb(80, 160, 240))
			k.o(2, 3.6, 1.3, 0.8, 0.6, 0.5, rgb(110, 210, 130))
			dots(k, STARS, 0.14, k.white)
		end,
	},
	{
		id = "wreck",
		name = "Shipwreck Nebula",
		line = "An old starship, full of old star snacks.",
		sky = SPACE,
		main = "dust",
		side = "bits",
		potion = "coins",
		draw = function(k)
			sea(k, rgb(96, 50, 150), rgb(220, 150, 255))
			local hull = rgb(150, 156, 186)
			k.o(0.3, 0.2, 0.3, 4.2, 1.7, 1.9, hull, 0, 20, 18, METAL)
			k.o(0.2, 0.6, 0.1, 3.6, 1, 1.5, k.light(hull, 0.3), 0, 20, 18, METAL)
			k.o(-1.1, 0.5, -0.65, 1.1, 0.8, 0.7, rgb(120, 236, 255), 0, 20, 18, GLASS)
			k.box(1.7, 1.3, 0.9, 1.3, 1.6, 0.2, RED, 0, 20, 40)
			k.box(0.9, -0.3, -0.9, 1.7, 0.16, 1.2, RED, 0, 20, 18)
			for i = 0, 3 do
				k.o(-0.2 + i * 0.62, 0.55 + i * 0.2, -0.8 + i * 0.16, 0.26, 0.26, 0.14, if i == 2 then rgb(80, 70, 110) else rgb(255, 226, 130), 0, 0, 0, if i == 2 then nil else k.neon)
			end
			k.o(0.6, 1, -0.5, 0.7, 0.5, 0.3, rgb(50, 44, 76), 0, 20, 30)
			for _, c in { { -2.2, 2.7, 1.4, rgb(255, 120, 200) }, { 1.6, 3.3, 1.8, rgb(150, 110, 255) }, { 0, 3.7, 1.4, rgb(110, 180, 255) } } do
				k.o(c[1], c[2], 1.6, c[3] * 1.6, c[3] * 0.7, 0.8, c[4], 0, 0, 12, k.neon, 0.55)
			end
			k.o(-2.3, -0.6, -0.9, 0.7, 0.6, 0.7, ROCK, 0, 0, 20, STONE)
			dots(k, STARS, 0.13, k.white)
		end,
	},
	{
		id = "ring",
		name = "Ringside Harbour",
		line = "We parked on a planet's ring. No tickets so far.",
		sky = SPACE,
		main = "dust",
		side = "glass",
		potion = "luck",
		draw = function(k)
			sea(k, rgb(70, 60, 150), rgb(190, 170, 255))
			k.o(0, 1.5, 0.6, 3, 3, 3, rgb(255, 176, 110))
			for i = 0, 2 do
				k.o(0, 0.9 + i * 0.66, 0.6, 3.04 - math.abs(i - 1) * 0.28, 0.3, 3.04 - math.abs(i - 1) * 0.28, rgb(255, 214, 160))
			end
			local lean = CFrame.Angles(0.2, 0, -0.32)
			k.hoop(0, 1.5, 0.6, 2.5, 0.62, "flat", rgb(196, 160, 255), nil, lean, 26)
			k.hoop(0, 1.5, 0.6, 3.1, 0.3, "flat", rgb(130, 220, 255), nil, lean, 30)
			k.o(-1.7, 2.86, -1.3, 1.15, 0.5, 0.6, RED, 0, 10, -18)
			k.box(-1.66, 3.06, -1.3, 0.74, 0.14, 0.44, rgb(230, 190, 140), 0, 10, -18)
			k.box(-1.5, 3.7, -1.3, 0.09, 1.2, 0.09, BROWN, 0, 0, -18)
			k.wedge(-1.12, 3.6, -1.3, 0.07, 0.95, 0.62, k.white, 0, -90, 0)
			dots(k, STARS, 0.14, k.white)
		end,
	},
	{
		id = "mono",
		name = "Echo Monolith",
		line = "It repeats everything we say. Everything we say.",
		sky = NIGHT,
		main = "teeth",
		side = "dust",
		potion = "power",
		draw = function(k)
			sea(k, rgb(50, 60, 120), rgb(150, 160, 240))
			isle(k, 0, 0.4, 5, 3.8, 0.4, rgb(110, 104, 150), rgb(80, 74, 116))
			k.box(0, 1.4, 0.5, 1.7, 4, 0.8, rgb(36, 32, 60), 0, 12)
			local glow = rgb(110, 255, 226)
			for i = 0, 4 do
				k.box(-0.1 + (i % 2) * 0.2, 0.3 + i * 0.66, 0.02, 0.9 - (i % 3) * 0.24, 0.12, 0.1, glow, 0, 12, 0, k.neon)
			end
			k.o(0.02, 3, 0, 0.5, 0.5, 0.14, glow, 0, 12, 0, k.neon)
			for i = 1, 3 do -- its echo
				k.hoop(0, 1.5, 0.3 - i * 0.12, 1 + i * 0.62, 0.08, "front", glow:Lerp(rgb(90, 80, 200), i * 0.28), k.neon, nil, 22)
			end
			for i, at in { { -1.8, -0.4 }, { -1.1, -0.9 }, { 1.7, -0.5 } } do
				local tone = ({ rgb(255, 170, 90), rgb(120, 200, 255), rgb(255, 140, 190) })[i]
				k.o(at[1], -0.2, at[2], 0.5, 0.55, 0.46, tone)
				k.o(at[1], 0.24, at[2], 0.52, 0.48, 0.46, tone)
			end
			dots(k, STARS, 0.13, k.white)
		end,
	},
	{
		id = "nest",
		name = "Comet Nest",
		line = "The eggs are warm and hum when you hug them.",
		sky = SPACE,
		main = "bits",
		side = "dust",
		potion = "luck",
		draw = function(k)
			sea(k, rgb(56, 70, 150), rgb(160, 200, 255))
			k.o(0, -0.4, 0.4, 3.6, 2, 3, rgb(84, 78, 124), 0, 0, 0, STONE)
			local straw = rgb(255, 206, 110)
			for ring = 0, 1 do
				k.ring(0, 0.5 + ring * 0.34, 0.3, 1.5 + ring * 0.2, 11, "flat", function(x, y, z, angle, i)
					k.o(x, y, z, 0.34, 0.3, 1.1, if i % 2 == ring then straw else k.dark(straw, 0.2), 0, angle, (i % 3 - 1) * 14)
				end)
			end
			for i, at in { { -0.6, 0.1 }, { 0.55, 0 }, { 0, 0.8 } } do
				local tone = ({ rgb(120, 220, 255), rgb(255, 150, 210), rgb(190, 150, 255) })[i]
				k.o(at[1], 1.15, at[2], 0.95, 1.25, 0.95, tone, 0, 0, i * 8 - 16)
				k.o(at[1] - 0.16, 1.45, at[2] - 0.4, 0.26, 0.26, 0.12, k.white, 0, 0, 0, k.neon)
				k.o(at[1] + 0.18, 1.05, at[2] - 0.44, 0.18, 0.18, 0.1, k.white, 0, 0, 0, k.neon)
			end
			k.o(1.7, 3.3, 0.6, 0.8, 0.8, 0.8, rgb(255, 244, 190), 0, 0, 0, k.neon)
			k.chain(6, v(1.8, 3.4, 0.7), v(2.5, 3.9, 1), v(3.2, 4.3, 1.2), 0.75, 0.16, { rgb(255, 170, 90), rgb(120, 220, 255) }, k.neon)
			dots(k, STARS, 0.13, k.white)
		end,
	},
	{
		id = "clock",
		name = "Frozen Clock",
		line = "It's always five to twelve here. Never lunchtime.",
		sky = sky(rgb(110, 180, 255), rgb(236, 248, 255)),
		main = "dust",
		side = "teeth",
		potion = "coins",
		draw = function(k)
			sea(k, rgb(110, 180, 226), k.white)
			k.o(0, -0.9, 0.4, 5, 0.9, 4, SNOW)
			local wood = rgb(120, 82, 64)
			k.box(0, 1, 0.6, 1.8, 3.4, 1.2, wood, 0, 0, 5, WOOD)
			k.box(-0.14, 2.7, 0.6, 2.2, 0.3, 1.5, k.dark(wood, 0.2), 0, 0, 5, WOOD)
			k.wedge(-0.7, 3.13, 0.6, 1.4, 0.7, 1.04, wood, 0, 90, 0)
			k.wedge(0.32, 3.13, 0.6, 1.4, 0.7, 1.04, wood, 0, -90, 0)
			k.o(-0.06, 1.9, -0.06, 1.4, 1.4, 0.2, rgb(255, 250, 236))
			k.hoop(-0.06, 1.9, -0.08, 0.72, 0.16, "front", GOLD, METAL, nil, 14)
			k.box(-0.06, 2.12, -0.2, 0.08, 0.5, 0.05, k.black)
			k.box(-0.2, 2.16, -0.2, 0.07, 0.62, 0.05, k.black, 0, 0, 28)
			k.box(0.05, 0.4, -0.02, 1, 1.1, 0.1, rgb(190, 230, 250), 0, 0, 5, GLASS)
			k.o(0.05, 0.2, -0.12, 0.42, 0.42, 0.12, GOLD, 0, 0, 0, METAL)
			for i, at in { { -1.5, -0.3, 1.6 }, { 1.5, -0.2, 2 }, { 1.1, -0.9, 1.1 }, { -1, -1, 0.9 } } do
				shard(k, at[1], -0.6 + at[3] * 0.4, at[2], 0.42, at[3], rgb(180, 236, 255), 0, (i % 2 * 2 - 1) * -14, GLASS)
			end
			for i = 0, 6 do
				k.o(-2.6 + i * 0.86, 3.6 - (i * 5 % 4) * 0.62, -0.6 + i % 2, 0.14, 0.14, 0.14, k.white, 0, 0, 0, k.neon)
			end
		end,
	},
	{
		id = "glass",
		name = "Glass Forest",
		line = "The leaves chime in the wind. Shoes strongly advised.",
		sky = sky(rgb(60, 40, 130), rgb(120, 220, 230)),
		main = "glass",
		side = "bits",
		potion = "luck",
		draw = function(k)
			sea(k, rgb(80, 120, 200), rgb(190, 255, 250))
			isle(k, 0, 0.3, 5.4, 4.2, 0.4, rgb(150, 170, 230), rgb(190, 200, 240))
			for i, at in { { -1.8, 0.6, 1.5 }, { -0.4, 1.1, 2.1 }, { 1.1, 0.4, 1.8 }, { 2.1, 1, 1.3 }, { 0.2, -0.8, 1 } } do
				local tone = ({ rgb(120, 236, 255), rgb(190, 140, 255), rgb(255, 150, 220), rgb(130, 255, 210), rgb(255, 230, 140) })[i]
				local tall = at[3]
				k.box(at[1], -0.5 + tall * 0.4, at[2], 0.2, tall, 0.2, k.light(tone, 0.6), 0, 45, 0, GLASS)
				for b = 0, 4 do
					local t = b / 5 * math.pi * 2 + i
					shard(
						k,
						at[1] + math.cos(t) * 0.36,
						-0.2 + tall + (b % 2) * 0.26,
						at[2] + math.sin(t) * 0.36,
						0.36,
						0.95,
						tone,
						math.deg(math.sin(t) * 0.5),
						math.deg(-math.cos(t) * 0.5),
						GLASS,
						0.1
					)
				end
				shard(k, at[1], 0.3 + tall, at[2], 0.42, 1.1, k.light(tone, 0.3), 0, 0, GLASS)
			end
			k.chain(4, v(-0.8, -0.5, -1.6), v(-0.2, -0.5, -0.6), v(0.6, -0.5, 0.4), 0.36, 0.3, rgb(236, 240, 255), nil, 0.3)
			dots(k, STARS, 0.12, k.white)
		end,
	},
	{
		id = "edge",
		name = "Edge of the Map",
		line = "There's a sign. It says: well done.",
		sky = sky(rgb(14, 12, 40), rgb(255, 170, 120)),
		main = "teeth",
		side = "bits",
		potion = "power",
		draw = function(k)
			sea(k, rgb(60, 130, 190))
			for i = 0, 6 do -- the sea falls off
				local x = -2.7 + i * 0.9
				k.o(x, -2, -2.6 - math.cos(x * 0.5) * 0.7, 0.9, 2.6, 0.5, if i % 2 == 0 then rgb(120, 200, 236) else rgb(200, 240, 255))
			end
			isle(k, 0, 0.4, 3.8, 3, 0.5, GRASS)
			k.box(0, 0.6, 0.1, 0.2, 2, 0.2, BROWN)
			k.box(0, 1.5, -0.04, 2.5, 1, 0.16, rgb(236, 192, 130), 0, 0, 3, WOOD)
			k.box(0, 1.66, -0.15, 1.7, 0.12, 0.05, BROWN, 0, 0, 3)
			k.box(-0.2, 1.36, -0.15, 1.2, 0.12, 0.05, BROWN, 0, 0, 3)
			for i = 0, 4 do
				local t = math.rad(i * 72)
				k.o(1 + math.sin(t) * 0.22, 2.24 + math.cos(t) * 0.22, -0.14, 0.24, 0.56, 0.14, GOLD, 0, 0, -i * 72, k.neon)
			end
			palm(k, -1.4, -0.5, 0.9, 2, -0.4)
			k.o(1.5, -0.1, -0.4, 0.62, 0.62, 0.62, RED)
			k.o(1.5, 0.1, -0.4, 0.66, 0.2, 0.66, k.white)
			k.o(0, 3.2, 2.4, 2, 2, 0.6, rgb(255, 214, 140), 0, 0, 0, k.neon, 0.2)
			dots(k, { { -2.7, 3.5 }, { -1.8, 4.2 }, { 1.9, 4.1 }, { 2.8, 3.2 } }, 0.15, k.white)
		end,
	},
} :: { Def }

function Places.build(id: string): Model
	local model = Instance.new("Model")
	model.Name = id
	for _, def in Places.List do
		if def.id == id then
			def.draw(Sculpt(model, { SAND, GRASS, ROCK, RED }))
		end
	end
	return model
end
return Places
