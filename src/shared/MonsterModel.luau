--!strict
-- The monster of every island, drawn with the same kit as the pets. Each player's screen builds its own copies (see
-- MonsterFx), so the server only keeps track of one invisible part per monster.
local Sculpt = require(script.Parent.Sculpt)
local MonsterModel = {}

type Foe = { name: string, colors: string, draw: (any, any) -> number } -- draw returns the height of the head
local V = Vector3.new

-- A squishy dome with a shiny forehead. Most monsters start from it.
local function blob(k: any, face: any, w: number, h: number, color: Color3?): number
	local c = color or k.a
	k.o(0, -1 + h / 2, 0, w, h, w * 0.94, c)
	k.o(0, -0.9, 0, w * 1.12, 0.42, w * 1.04, k.dark(c, 0.16))
	k.o(0, -1 + h * 0.3, -w * 0.13, w * 0.76, h * 0.5, w * 0.72, k.light(c, 0.3))
	k.o(-w * 0.24, -1 + h * 0.83, -w * 0.2, w * 0.2, h * 0.1, w * 0.12, k.white, 20, 0, 24)
	k.face(0, -1 + h * 0.52, 0, w, h, w * 0.94, face)
	return -1 + h
end
-- A boxy body with a flat face.
local function crate(k: any, face: any, w: number, h: number, material: Enum.Material?): number
	k.box(0, -1 + h / 2, 0, w, h, w * 0.9, k.a, 0, 0, 0, material)
	k.face(0, -1 + h * 0.52, -w * 0.31, w, h * 1.2, w * 0.3, face)
	return -1 + h
end

local FOES: { Foe } = {
	{
		name = "Mossling",
		colors = "7fd16a 4fa64a ffe27a 3c7a3c",
		draw = function(k, f)
			local top = blob(k, f, 2.9, 2.3)
			k.chain(3, V(0, top - 0.1, 0), V(0, top + 0.4, 0), V(0.1, top + 0.7, 0), 0.22, 0.18, k.d)
			k.oo(0.42, top + 0.85, 0, 0.9, 0.2, 0.5, k.b, 0, 0, 24)
			return top + 0.7
		end,
	},
	{
		name = "Shellkin",
		colors = "ff9a86 fff0d8 ffc2d6 e0604e",
		draw = function(k, f)
			local top = blob(k, f, 2.8, 2)
			for i = 0, 3 do
				k.o(0.1 * i, top + 0.1 + i * 0.42, 0.1, 1.9 - i * 0.45, 0.66, 1.9 - i * 0.45, if i % 2 == 0 then k.b else k.c, 0, 0, -6)
			end
			k.oo(1.75, -0.2, -0.6, 0.85, 0.7, 0.6, k.d, 0, 0, 20)
			return top + 1.6
		end,
	},
	{
		name = "Pricklepuff",
		colors = "8ec46a ff8fb0 fff3d0 5f9448",
		draw = function(k, f)
			k.o(0, 0.25, 0, 2.1, 2.6, 2, k.a)
			k.oo(1.2, 0.1, 0, 0.7, 1.3, 0.7, k.a, 0, 0, -10)
			for i = 0, 6 do
				local t = i / 7 * math.pi * 2 + 0.4
				k.o(math.cos(t) * 1.02, 0.35 + (i % 3) * 0.45, math.sin(t) * 0.98, 0.12, 0.12, 0.5, k.c, 0, -math.deg(t) + 90)
			end
			k.face(0, 0.2, 0, 2.1, 2.6, 2, f)
			k.flower(0, 1.6, 0, 1.6, k.b, 80)
			return 1.6
		end,
	},
	{
		name = "Frostbit",
		colors = "a8e4ff ffffff 5fb8f0 dff6ff",
		draw = function(k, f)
			local top = blob(k, f, 2.8, 2.1)
			for i, spot in { { 0, 1.5, 0 }, { 0.7, 1, 24 }, { -0.7, 1.1, -24 }, { 0.3, 0.8, 10 } } do
				k.box(spot[1], top + spot[2] * 0.3, 0.1 * i, 0.42, spot[2], 0.42, if i % 2 == 0 then k.b else k.c, 0, 45, -spot[3], Enum.Material.Glass, 0.1)
			end
			return top + 0.8
		end,
	},
	{
		name = "Cinder",
		colors = "5a4448 ff7a2a ffd24a 3a2c30",
		draw = function(k, f)
			f.glow = f.glow or k.c
			local top = blob(k, f, 2.8, 2.1)
			k.o(0, top + 0.4, 0, 1.3, 1.7, 1.2, k.b, 0, 0, 0, k.neon)
			k.o(0.05, top + 0.25, -0.2, 0.8, 1.1, 0.9, k.c, 0, 0, 0, k.neon)
			k.oo(0.62, top + 0.12, 0, 0.6, 1, 0.6, k.b, 0, 0, -16, k.neon)
			return top + 1.1
		end,
	},
	{
		name = "Sporeling",
		colors = "f4e6c8 c06ae0 8dff6a fff8e8",
		draw = function(k, f)
			k.o(0, -0.05, 0, 1.9, 2, 1.8, k.a)
			k.face(0, -0.1, 0, 1.9, 2, 1.8, f)
			k.o(0, 1.15, 0, 3.3, 1.5, 3.2, k.b)
			k.o(0, 0.72, 0, 2.7, 0.4, 2.6, k.d)
			for i = 0, 4 do
				local t = i / 5 * math.pi * 2
				k.o(math.cos(t) * 1.05, 1.55, math.sin(t) * 1.05, 0.6, 0.35, 0.6, k.c, 0, 0, 0, k.neon)
			end
			return 1.9
		end,
	},
	{
		name = "Prismite",
		colors = "d9a6ff ff9fe8 8fe0ff ffffff",
		draw = function(k, f)
			k.box(0, 0.45, 0.45, 1.6, 1.6, 1.6, k.a, 45, 0, 45, Enum.Material.Glass, 0.05)
			k.o(0, 0.35, 0, 1.9, 1.9, 1.9, k.b)
			k.face(0, 0.3, -0.1, 1.9, 1.9, 1.9, f)
			k.boxes(1.3, -0.4, 0.3, 0.5, 1.3, 0.5, k.c, 20, 45, -30, Enum.Material.Glass, 0.1)
			k.box(0, 1.8, 0, 0.5, 0.9, 0.5, k.c, 0, 45, 0, k.neon)
			return 1.8
		end,
	},
	{
		name = "Sugarpop",
		colors = "ff8fc4 fff2fa 7fe6d8 ffd76a",
		draw = function(k, f)
			local top = blob(k, f, 2.7, 2.4)
			for i = 0, 8 do
				local t = i * 2.4
				k.box(math.cos(t) * (0.5 + i * 0.09), top - 0.18 - i * 0.12, math.sin(t) * (0.5 + i * 0.09), 0.2, 0.2, 0.2, k.b, i * 30, i * 50)
			end
			k.o(0.2, top + 0.45, 0, 0.18, 1, 0.18, k.white, 0, 0, -12)
			k.o(0.34, top + 1.1, 0, 1.1, 1.1, 0.4, k.c, 0, 0, -12)
			k.o(0.34, top + 1.1, -0.1, 0.6, 0.6, 0.4, k.d, 0, 0, -12)
			return top + 1.4
		end,
	},
	{
		name = "Stormpuff",
		colors = "c4d2ec ffffff ffe14a 8fa2c8",
		draw = function(k, f)
			k.o(0, 0.3, 0, 2.6, 1.9, 2, k.a)
			k.oo(1.1, 0.1, 0.1, 1.5, 1.4, 1.5, k.b)
			k.o(0.2, 1.1, 0.2, 1.7, 1.3, 1.5, k.b)
			k.face(0, 0.25, -0.05, 2.6, 1.9, 2, f)
			for i = 0, 1 do
				k.box(0.18 - i * 0.24, -0.75 - i * 0.55, 0, 0.3, 0.7, 0.2, k.c, 0, 0, 28 - i * 4, k.neon)
			end
			k.oo(1.05, -0.85, 0.1, 0.24, 0.5, 0.24, Color3.fromRGB(110, 190, 255), 0, 0, 0, k.neon)
			return 1.6
		end,
	},
	{
		name = "Gourdling",
		colors = "ff9a3a ffc46a 5a8a3a 8a4a1a",
		draw = function(k, f)
			for i = 0, 4 do
				local x = (i - 2) * 0.5
				k.o(x, 0.1, 0, 1.3, 2.1 - math.abs(i - 2) * 0.14, 2.3 - math.abs(i - 2) * 0.35, if i % 2 == 0 then k.a else k.b)
			end
			f.glow = f.glow or Color3.fromRGB(255, 240, 120)
			k.face(0, 0.1, -0.05, 2.6, 2.1, 2.3, f)
			k.chain(3, V(0, 1.1, 0), V(0, 1.6, 0), V(0.4, 1.8, 0), 0.4, 0.25, k.c)
			k.o(-0.5, 1.2, -0.1, 0.9, 0.16, 0.6, k.c, 0, 0, 20)
			return 1.5
		end,
	},
	{
		name = "Bitbot",
		colors = "4a4f7a 27e0ff ff4fd0 1c1e36",
		draw = function(k, f)
			k.box(0, 0.2, 0, 2.4, 2, 2, k.a)
			k.box(0, 0.35, -1, 1.9, 1.1, 0.2, k.d)
			k.oo(0.45, 0.4, -1.12, 0.4, 0.55, 0.12, k.b, 0, 0, if f.lid then 22 else 0, k.neon)
			k.boxes(0.62, -0.95, 0, 0.7, 0.4, 1.4, k.c)
			k.boxes(1.35, 0.2, 0, 0.35, 0.9, 0.9, k.b, 0, 0, 0, k.neon)
			k.o(0, 1.5, 0, 0.14, 0.8, 0.14, k.white)
			k.o(0, 1.95, 0, 0.4, 0.4, 0.4, k.c, 0, 0, 0, k.neon)
			return 1.4
		end,
	},
	{
		name = "Stardrop",
		colors = "5a5fc8 ffe88a ffffff b8a0ff",
		draw = function(k, f)
			local top = blob(k, f, 2.6, 2.2)
			k.hoop(0, 0.35, 0, 1.75, 0.16, "flat", k.b, k.neon, CFrame.Angles(0.25, 0, 0.2), 12)
			k.box(0, top + 0.35, 0, 0.62, 0.62, 0.3, k.b, 0, 0, 0, k.neon)
			k.box(0, top + 0.35, 0, 0.62, 0.62, 0.3, k.b, 0, 0, 45, k.neon)
			return top + 0.6
		end,
	},
	{
		name = "Petalpuff",
		colors = "ffd9e6 ff7fae ffe08a ffffff",
		draw = function(k, f)
			k.ring(0, 0.4, 0.25, 1.25, 8, "front", function(x, y, z, angle, i)
				k.o(x, y, z, 1, 0.75, 0.4, if i % 2 == 0 then k.b else k.light(k.b, 0.35), 0, 0, angle)
			end)
			k.o(0, 0.4, 0, 2.1, 2, 1.9, k.a)
			k.face(0, 0.4, 0, 2.1, 2, 1.9, f)
			k.oo(0.5, -0.8, 0, 0.6, 0.4, 0.8, k.b)
			return 1.4
		end,
	},
	{
		name = "Eggasaur",
		colors = "8fcf6a fff4dc ff9a4a 5f9a4a",
		draw = function(k, f)
			k.o(0, 0.75, 0, 1.9, 1.9, 1.8, k.a)
			k.face(0, 0.85, 0, 1.9, 1.8, 1.8, f)
			k.o(0, -0.25, 0, 2.5, 1.7, 2.4, k.b)
			for i = 0, 7 do
				local t = i / 8 * math.pi * 2
				k.box(math.cos(t) * 1.08, 0.3, math.sin(t) * 1.04, 0.5, 0.5, 0.16, k.b, 0, -math.deg(t) + 90, 45)
			end
			k.o(0.6, -0.2, -1.02, 0.5, 0.4, 0.3, k.c)
			k.o(-0.5, -0.5, -1, 0.4, 0.3, 0.3, k.c)
			for i = 0, 2 do
				k.o(0, 1.65 - i * 0.35, 0.25 + i * 0.35, 0.24, 0.55, 0.42, k.c)
			end
			return 1.7
		end,
	},
	{
		name = "Barrelback",
		colors = "a86a3e e0b04a 2c2838 ff5a5a",
		draw = function(k, f)
			k.o(0, 0.2, 0, 2.5, 2.7, 2.4, k.a, 0, 0, 0, Enum.Material.Wood)
			k.hoop(0, 0.95, 0, 1.12, 0.24, "flat", k.b, Enum.Material.Metal, nil, 14)
			k.hoop(0, -0.55, 0, 1.14, 0.24, "flat", k.b, Enum.Material.Metal, nil, 14)
			k.face(0, 0.25, 0, 2.5, 2.7, 2.4, f)
			k.o(0, 1.55, 0, 2.5, 0.34, 1.5, k.c)
			k.o(0, 1.8, 0.1, 1.4, 0.8, 1.1, k.c)
			k.o(0, 1.8, -0.5, 0.4, 0.4, 0.2, k.white)
			return 2
		end,
	},
	{
		name = "Blockhead",
		colors = "ff5f5f ffd84a 4aa8ff 5fd46a",
		draw = function(k, f)
			local top = crate(k, f, 2.4, 2.1)
			for x = -1, 1, 2 do
				for z = -1, 1, 2 do
					k.o(x * 0.6, top, z * 0.55, 0.7, 0.4, 0.7, k.a)
				end
			end
			k.box(1.3, 0, 0, 0.24, 1, 1, k.b)
			k.box(-1.3, 0, 0, 0.24, 1, 1, k.c)
			k.boxes(0.6, -1, -0.1, 0.8, 0.3, 1.9, k.d)
			return top + 0.2
		end,
	},
	{
		name = "Cogling",
		colors = "d9a24a 8a5a30 fff0c0 b07a34",
		draw = function(k, f)
			k.ring(0, 0.45, 0.1, 1.42, 8, "front", function(x, y, z, angle)
				k.box(x, y, z, 0.6, 0.55, 0.8, k.b, 0, 0, angle, Enum.Material.Metal)
			end)
			k.o(0, 0.45, 0, 2.6, 2.6, 1.5, k.a)
			k.o(0, 0.45, -0.4, 1.9, 1.9, 1, k.c)
			k.face(0, 0.45, -0.35, 2, 1.9, 1.1, f)
			return 1.9
		end,
	},
	{
		name = "Haybale",
		colors = "f0cf6a c07a3a e0584a d8ac46",
		draw = function(k, f)
			local top = crate(k, f, 2.6, 1.9)
			k.box(0.75, -0.05, 0, 0.2, 1.95, 2.4, k.c)
			k.box(-0.75, -0.05, 0, 0.2, 1.95, 2.4, k.c)
			k.o(0, top + 0.08, 0, 2.6, 0.26, 2.5, k.b)
			k.o(0, top + 0.4, 0, 1.4, 1, 1.4, k.b)
			k.hoop(0, top + 0.24, 0, 0.7, 0.16, "flat", k.c, nil, nil, 10)
			for i = -1, 1 do
				k.oo(1.4, -0.3 + i * 0.3, 0.2, 0.8, 0.12, 0.12, k.d, 0, i * 20, i * 24)
			end
			return top + 0.8
		end,
	},
	{
		name = "Jestling",
		colors = "8a4ad0 ffca3a ff5f9a fff2e0",
		draw = function(k, f)
			k.o(0, 0.2, 0, 2.4, 2.3, 2.2, k.d)
			k.face(0, 0.15, 0, 2.4, 2.3, 2.2, f)
			k.chain(4, V(0.4, 1, 0), V(1.4, 2.1, 0), V(1.9, 1, 0), 0.95, 0.35, k.a)
			k.chain(4, V(-0.4, 1, 0), V(-1.4, 2.1, 0), V(-1.9, 1, 0), 0.95, 0.35, k.c)
			k.oo(1.95, 0.8, 0, 0.42, 0.42, 0.42, k.b, 0, 0, 0, Enum.Material.Metal)
			k.ring(0, -0.75, 0, 1.05, 8, "flat", function(x, y, z, angle, i)
				k.o(x, y, z, 0.7, 0.3, 0.7, if i % 2 == 0 then k.a else k.b, 0, angle)
			end)
			return 1.8
		end,
	},
	{
		name = "Jadekin",
		colors = "6fd8a6 2f8f68 ffd45c dffff0",
		draw = function(k, f)
			k.ring(0, 0.6, 0.35, 1.2, 9, "front", function(x, y, z)
				k.o(x, y, z, 0.85, 0.85, 0.7, k.b)
			end)
			local top = blob(k, f, 2.5, 2.3)
			k.chains(3, V(0.5, top - 0.2, 0), V(0.9, top + 0.4, 0), V(0.7, top + 0.9, 0), 0.32, 0.14, k.c)
			k.o(0, 0.95, -1, 0.34, 0.34, 0.2, k.c, 0, 0, 45, k.neon)
			return top + 0.6
		end,
	},
	{
		name = "Urnling",
		colors = "e08a4a 2c2a40 ffd98a c46a34",
		draw = function(k, f)
			k.o(0, 0.1, 0, 2.5, 2.2, 2.4, k.a)
			k.o(0, 1.3, 0, 1.1, 0.9, 1.1, k.d)
			k.o(0, 1.7, 0, 1.7, 0.32, 1.7, k.a)
			k.chains(4, V(0.55, 1.5, 0), V(1.8, 1.7, 0), V(1.15, 0.5, 0), 0.28, 0.28, k.d)
			k.hoop(0, 0.82, 0, 1.02, 0.2, "flat", k.b, nil, nil, 12)
			k.hoop(0, -0.55, 0, 1.02, 0.2, "flat", k.c, nil, nil, 12)
			k.face(0, 0.1, 0, 2.5, 2.2, 2.4, f)
			k.o(0, -0.95, 0, 1.4, 0.3, 1.4, k.d)
			return 1.8
		end,
	},
	{
		name = "Inkling Tome",
		colors = "7a4ab8 fff6e0 ffcf5a 4a2a80",
		draw = function(k, f)
			k.box(0, 0.35, 0, 2.3, 2.5, 0.9, k.b)
			k.box(0, 0.35, -0.5, 2.5, 2.7, 0.22, k.a)
			k.box(0, 0.35, 0.5, 2.5, 2.7, 0.22, k.a)
			k.box(-1.25, 0.35, 0, 0.24, 2.7, 1.2, k.d)
			k.face(0, 0.4, -0.5, 2.5, 3, 0.5, f)
			k.box(0.6, -0.95, -0.1, 0.3, 0.9, 0.12, Color3.fromRGB(255, 90, 110))
			k.boxes(1.05, 1.5, -0.55, 0.4, 0.4, 0.2, k.c, 0, 0, 0, Enum.Material.Metal)
			k.boxes(1.05, -0.8, -0.55, 0.4, 0.4, 0.2, k.c, 0, 0, 0, Enum.Material.Metal)
			return 1.7
		end,
	},
	{
		name = "Sludgeling",
		colors = "9ae03a 5a7a20 e8ff8a 4a4e40",
		draw = function(k, f)
			local top = blob(k, f, 2.9, 1.8)
			k.oo(1.2, -0.75, -0.7, 1, 0.5, 0.9, k.a)
			k.o(0.5, top + 0.1, 0.2, 0.6, 0.6, 0.6, k.c, 0, 0, 0, k.neon)
			k.o(-0.4, top + 0.3, 0, 0.4, 0.4, 0.4, k.c, 0, 0, 0, k.neon)
			k.o(0.1, top + 0.75, 0.1, 0.28, 0.28, 0.28, k.c, 0, 0, 0, k.neon)
			k.o(-0.85, top - 0.1, 0.6, 1.1, 1.2, 1.1, k.d, 14, 0, 18, Enum.Material.Metal)
			return top + 0.7
		end,
	},
	{
		name = "Drakeling",
		colors = "e0484a ffc46a 7a1f2e fff0d8",
		draw = function(k, f)
			local top = blob(k, f, 2.6, 2.2)
			k.chains(3, V(0.55, top - 0.25, 0), V(1, top + 0.3, 0.1), V(0.9, top + 0.85, 0.3), 0.36, 0.14, k.d)
			k.wings(1.1, 0.4, 0.5, 3, 1.5, 0.6, 40, 105, { k.c, k.b, k.c }, { sweep = 20 })
			k.chain(4, V(0, -0.6, 1), V(0, -0.8, 2), V(0, 0, 2.3), 0.6, 0.25, k.a)
			return top + 0.5
		end,
	},
	{
		name = "Craterling",
		colors = "d6dae8 a4aac0 7fe0ff f4f6ff",
		draw = function(k, f)
			k.o(0, 0.35, 0, 2.6, 2.6, 2.5, k.a)
			for i = 0, 5 do
				local t = i * 1.9 + 0.8
				k.o(math.cos(t) * 1.05, 0.5 + math.sin(i * 2.3) * 0.8, math.abs(math.sin(t)) * 0.95, 0.65, 0.65, 0.5, k.b)
			end
			k.face(0, 0.35, 0, 2.6, 2.6, 2.5, f)
			k.oo(0.5, 1.8, 0, 0.12, 0.9, 0.12, k.b, 0, 0, -18)
			k.oo(0.64, 2.25, 0, 0.36, 0.36, 0.36, k.c, 0, 0, 0, k.neon)
			return 1.7
		end,
	},
	{
		name = "Rustbug",
		colors = "c8683a 8a4a34 ffd24a 5a5668",
		draw = function(k, f)
			k.o(0, 0.2, 0.3, 2.9, 2.1, 2.6, k.a, 0, 0, 0, Enum.Material.Metal)
			k.box(0, 1.1, 0.3, 0.16, 0.5, 2, k.b)
			k.oo(0.8, 0.95, 0.4, 0.5, 0.3, 0.5, k.b)
			k.o(0, 0, -0.75, 1.9, 1.6, 1.3, k.d)
			k.face(0, 0, -0.75, 1.9, 1.6, 1.3, f)
			for i = -1, 1 do
				k.oo(1.45, -0.7, 0.3 + i * 0.75, 0.7, 0.3, 0.3, k.d, 0, i * 20, -26)
			end
			k.chains(3, V(0.3, 0.7, -1), V(0.5, 1.4, -1.2), V(0.9, 1.5, -1.5), 0.14, 0.12, k.c)
			return 1.3
		end,
	},
	{
		name = "Boombip",
		colors = "7a5af0 ff7fd0 2c2450 7fe8ff",
		draw = function(k, f)
			k.box(0, 0.35, 0, 2.3, 2.7, 1.8, k.a)
			k.o(0, -0.25, -0.9, 1.5, 1.5, 0.4, k.c)
			k.o(0, -0.25, -1.05, 0.7, 0.7, 0.3, k.b, 0, 0, 0, k.neon)
			k.face(0, 1.05, -0.65, 2.3, 1.7, 0.6, f)
			k.boxes(1.25, 0.9, 0, 0.3, 0.9, 0.9, k.d, 0, 0, 0, k.neon)
			k.hoop(0, 1.45, 0, 1.25, 0.2, "front", k.b, nil, nil, 16)
			return 2.2
		end,
	},
	{
		name = "Foldling",
		colors = "fff6ea ff8f86 7fc8ff ffd98a",
		draw = function(k, f)
			k.box(0, 0.1, 0, 1.75, 1.75, 1.7, k.a, 0, 0, 45)
			k.wedges(1.25, -0.2, 0, 1.6, 1.2, 1.5, k.b, 0, 90)
			k.face(0, 0.1, -0.6, 2.2, 2.2, 0.6, f)
			k.wedge(0, 1.55, 0.35, 1.5, 0.9, 0.8, k.c)
			k.wedge(0, 1.55, -0.45, 1.5, 0.9, 0.8, k.c, 0, 180)
			return 1.8
		end,
	},
	{
		name = "Dumplet",
		colors = "fff4e2 ffd0a0 ff9a5a 8fd67a",
		draw = function(k, f)
			k.o(0, 0, 0, 2.9, 2, 2.6, k.a)
			k.ring(0, 0.95, 0, 0.62, 7, "flat", function(x, y, z, angle)
				k.o(x, y, z, 0.75, 0.6, 0.36, k.a, 0, angle, 20)
			end)
			k.o(0, 1.15, 0, 0.7, 0.5, 0.7, k.b)
			k.face(0, 0, 0, 2.9, 2, 2.6, f)
			k.oo(1.2, -0.75, -0.4, 0.9, 0.24, 0.6, k.d, 0, 20)
			k.o(0.2, 1.75, 0, 0.2, 0.7, 0.2, k.white, 0, 0, 20, nil, 0.4)
			return 1.4
		end,
	},
	{
		name = "Runeling",
		colors = "a0a8bc 5fd0ff c8965a 767e94",
		draw = function(k, f)
			k.box(0, 0.25, 0, 2.2, 2.4, 1.8, k.a, 0, 8, 0, Enum.Material.Slate)
			k.box(0, 1.4, 0, 1.7, 0.7, 1.5, k.d, 0, -6, 6, Enum.Material.Slate)
			k.face(0, 0.4, -0.55, 2.2, 2.4, 0.7, f)
			k.box(0, -0.55, -0.98, 0.2, 0.8, 0.12, k.b, 0, 8, 0, k.neon)
			k.box(0.2, -0.4, -0.96, 0.5, 0.16, 0.12, k.b, 0, 8, 35, k.neon)
			k.chains(4, V(0.8, 1.5, 0), V(1.7, 1.5, 0), V(1.6, 2.4, 0), 0.4, 0.14, k.white)
			return 1.9
		end,
	},
	{
		name = "Tusklet",
		colors = "e8a84a 8a4a2a fff4d8 c4803a",
		draw = function(k, f)
			k.ring(0, 0.45, 0.4, 1.25, 10, "front", function(x, y, z, angle)
				k.o(x, y, z, 0.95, 0.6, 0.5, k.b, 0, 0, angle)
			end)
			local top = blob(k, f, 2.5, 2.3)
			k.chains(3, V(0.4, -0.25, -1.05), V(0.6, -0.4, -1.6), V(0.55, 0.15, -1.75), 0.26, 0.12, k.c)
			k.oo(0.85, top - 0.15, 0, 0.7, 0.8, 0.3, k.d, 0, 0, -22)
			return top + 0.2
		end,
	},
	{
		name = "Voidling",
		colors = "2a1a48 b04aff ff6ae8 120a22",
		draw = function(k, f)
			f.glow = f.glow or k.b
			local top = blob(k, f, 2.6, 2.4)
			for i = 0, 5 do
				local t = i / 6 * math.pi * 2 + 0.5
				local x, z = math.cos(t), math.sin(t)
				k.chain(3, V(x * 0.9, -0.6, z * 0.9), V(x * 1.8, -0.9, z * 1.8), V(x * 1.9, -0.2, z * 1.9), 0.5, 0.16, { k.a, k.a, k.b })
			end
			k.o(0, top + 0.4, 0, 0.5, 0.9, 0.5, k.b, 0, 0, 0, k.neon)
			return top + 0.6
		end,
	},
	{
		name = "Tick-Tock",
		colors = "ffe6b0 a0683a ffb84a fff8ea",
		draw = function(k, f)
			k.o(0, -0.85, 0, 2.5, 0.42, 2.4, k.b)
			k.o(0, 1.9, 0, 2.5, 0.42, 2.4, k.b)
			k.o(0, 0.02, 0, 2.2, 1.7, 2.1, k.a, 0, 0, 0, Enum.Material.Glass, 0.25)
			k.o(0, 1.15, 0, 2, 1.4, 1.9, k.a, 0, 0, 0, Enum.Material.Glass, 0.25)
			k.o(0, -0.2, 0, 1.8, 1, 1.7, k.c)
			k.face(0, 0.05, 0, 2.2, 1.7, 2.1, f)
			k.boxes(1.15, 0.5, 0.1, 0.2, 2.6, 0.2, k.b)
			return 2
		end,
	},
	{
		name = "Halolet",
		colors = "ffffff ffe89a cfe4ff ffd1e6",
		draw = function(k, f)
			k.o(0, 0.35, 0, 2.3, 2, 1.9, k.a)
			k.oo(1, 0, 0.1, 1.3, 1.1, 1.3, k.c)
			k.o(0, -0.4, 0.1, 1.8, 0.9, 1.5, k.c)
			k.face(0, 0.4, 0, 2.3, 2, 1.9, f)
			k.wings(1, 0.7, 0.6, 3, 1.5, 0.55, 30, 95, { k.a, k.c, k.a }, { sweep = 15, taper = 0.7 })
			k.hoop(0, 1.85, 0, 0.72, 0.18, "flat", k.b, k.neon, CFrame.Angles(0.2, 0, 0), 12)
			return 1.7
		end,
	},
	{
		name = "Glitchling",
		colors = "24e8b4 ff3fa8 2a2a4a f4ff5a",
		draw = function(k, f)
			k.box(0, -0.45, 0, 2.3, 1, 2, k.a)
			k.box(0.3, 0.4, -0.05, 2.3, 0.72, 2, k.c)
			k.box(-0.22, 1.15, 0, 2.3, 0.8, 2, k.a)
			k.box(-0.62, 0.42, -1.1, 0.6, 0.5, 0.12, k.d, 0, 0, 0, k.neon)
			k.box(0.72, 0.42, -1.1, 0.6, if f.lid then 0.2 else 0.5, 0.12, k.b, 0, 0, 0, k.neon)
			k.box(1.5, 1.3, 0.3, 0.45, 0.45, 0.45, k.b, 0, 0, 0, k.neon)
			k.box(-1.5, -0.2, -0.3, 0.36, 0.36, 0.36, k.d, 0, 0, 0, k.neon)
			k.box(0.6, 1.85, 0.2, 0.3, 0.3, 0.3, k.a, 0, 0, 0, k.neon)
			return 1.6
		end,
	},
	{
		name = "Protostar",
		colors = "fff0b8 ff8fe0 7fd8ff ffffff",
		draw = function(k, f)
			k.o(0, 0.45, 0, 2.1, 2.1, 2, k.a)
			k.o(0, 0.45, 0.15, 2.5, 2.5, 2.2, k.b, 0, 0, 0, k.neon, 0.55)
			k.face(0, 0.45, 0, 2.1, 2.1, 2, f)
			k.hoop(0, 0.45, 0, 1.65, 0.14, "flat", k.c, k.neon, CFrame.Angles(0.5, 0, 0.35), 12)
			k.hoop(0, 0.45, 0, 1.9, 0.12, "flat", k.b, k.neon, CFrame.Angles(-0.4, 0, -0.5), 12)
			return 1.6
		end,
	},
}

function MonsterModel.name(zone: number, kind: string?): string
	local name = FOES[zone].name
	if kind == "Giant" then
		return `King {name}`
	end
	return if kind == "Golden" then `Golden {name}` elseif kind == "Captain" then `Captain {name}` elseif kind == "Brute" then `Big {name}` else name
end

-- Small enough to stand on y = -1 like the pets; the caller scales it up.
function MonsterModel.build(zone: number, kind: string): Model
	local foe = FOES[zone]
	local colors = {}
	for _, hex in string.split(foe.colors, " ") do
		table.insert(colors, Color3.fromHex(hex))
	end
	local model = Instance.new("Model")
	model.Name = foe.name
	local k = Sculpt(model, colors)
	local angry = kind == "Brute" or kind == "Captain" or kind == "Giant"
	local top = foe.draw(k, { mouth = if angry then "fangs" else "smile", lid = if angry then k.dark(colors[1], 0.25) else nil, blush = not angry, eye = 1.1 })
	if kind == "Golden" then
		for _, part in model:GetChildren() do
			if part:IsA("BasePart") and part.Name ~= "Eye" and part.Name ~= "Glint" and part.Name ~= "Mouth" then
				local shade = part.Color.R * 0.3 + part.Color.G * 0.55 + part.Color.B * 0.15
				part.Color = Color3.fromRGB(196, 120, 16):Lerp(Color3.fromRGB(255, 236, 140), shade)
				part.Reflectance = if part.Material == Enum.Material.Neon then 0 else 0.2
			end
		end
	elseif kind == "Captain" then -- a red scarf
		k.hoop(0, -0.45, 0, 1.3, 0.34, "flat", Color3.fromRGB(230, 50, 70), nil, nil, 12)
	elseif kind == "Giant" then
		k.crown(0, top + 0.2, 0, 1.7)
	end
	return model
end

MonsterModel.Count = #FOES
return MonsterModel
