--!strict
-- The monster of every island, drawn with the same kit as the pets. Each player's screen builds its own copies (see
-- MonsterFx), so the server only keeps track of one invisible part per monster.
local Sculpt = require(script.Parent.Sculpt)
local KEEP = { Eye = true, Glint = true, Mouth = true, Iris = true, Tongue = true, Outline = true } -- never gilded
local MonsterModel = {}

type Foe = { name: string, colors: string, draw: (any, any) -> number } -- draw returns the height of the head
local V = Vector3.new

-- A squishy dome with a shiny forehead. Most monsters start from it.
local function blob(k: any, face: any, w: number, h: number, color: Color3?): number
	local c = color or k.a
	k.o(0, -1 + h / 2, 0, w, h, w * 0.94, c)
	k.o(0, -0.9, 0, w * 1.12, 0.42, w * 1.04, k.dark(c, 0.16))
	k.paint(0, -1 + h * 0.2, -w * 0.2, w * 0.74, h * 0.46, w * 0.72, k.light(c, 0.35))
	k.o(-w * 0.24, -1 + h * 0.83, -w * 0.2, w * 0.2, h * 0.1, w * 0.12, k.white, 20, 0, 24)
	face.up = 0.08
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
		name = "Sproutling",
		colors = "ffd84f 56b848 ff9a5a 3c8a3c",
		draw = function(k, f)
			local top = blob(k, f, 2.9, 2.3)
			k.chain(3, V(0, top - 0.1, 0), V(0, top + 0.4, 0), V(0.1, top + 0.7, 0), 0.22, 0.18, k.d)
			k.oo(0.42, top + 0.85, 0, 0.9, 0.2, 0.5, k.b, 0, 0, 24)
			return top + 0.7
		end,
	},
	{
		name = "Shellkin",
		colors = "ff7f6b fff0d8 ffc2d6 d9483c",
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
		colors = "62bdff ffffff 2f8df0 dff6ff",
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
		colors = "e8452c ff9a2a ffe04a 5a1a20",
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
		colors = "ffc8f2 ff62c4 6fe6ff ffffff",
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
		colors = "6fdccb fff2fa ff6fae ffd76a",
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
		colors = "dfe8ff ffffff ffe14a 8fa2c8",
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
		colors = "f2f4ff 27e0ff ff4fd0 1c1e36",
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
		colors = "3a2f9c ffe88a ffffff b8a0ff",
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
		colors = "fff3c9 9a5cf0 ffe08a ffffff",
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
		colors = "46c0ae b5622c fff3cf 2a8a7c",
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
		colors = "ffdf6e b8692e 3f74dc e0a838",
		draw = function(k, f)
			local top = crate(k, f, 2.6, 1.9)
			k.box(0, -0.78, 0, 2.7, 0.52, 2.44, k.c) -- blue dungarees
			k.boxes(1.05, -0.05, 0, 0.24, 1.95, 2.42, k.c)
			k.oo(1.05, -0.45, -1.22, 0.24, 0.24, 0.1, k.white)
			k.o(0, top + 0.08, 0, 2.6, 0.26, 2.5, k.b)
			k.o(0, top + 0.4, 0, 1.4, 1, 1.4, k.b)
			k.hoop(0, top + 0.24, 0, 0.7, 0.16, "flat", Color3.fromRGB(224, 70, 70), nil, nil, 10)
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
		colors = "ffcb52 1f8f62 fff4dc dffff0",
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
		colors = "6d8bff 4f63d6 8ff0ff f4f6ff",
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
		colors = "2fae9c 1c766c ffd24a 45405c",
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
		colors = "ff5c9e 8ff0ff 2c2450 ffe05a",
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
		colors = "f2404f ffd15c 4fb0ff fff6ea",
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
		colors = "6a6fb8 6fe6ff c8965a 4a4f8e",
		draw = function(k, f)
			k.box(0, 0.25, 0, 2.2, 2.4, 1.8, k.a, 0, 0, 0, Enum.Material.Slate)
			k.box(0, 1.4, 0, 1.7, 0.7, 1.5, k.d, 0, -6, 6, Enum.Material.Slate)
			k.face(0, 0.4, -0.55, 2.2, 2.4, 0.7, f)
			for side = -1, 1, 2 do -- glowing runes on its cheeks
				k.box(side * 0.86, -0.42, -0.9, 0.12, 0.62, 0.1, k.b, 0, 0, 0, k.neon)
				k.box(side * 0.76, -0.34, -0.9, 0.34, 0.12, 0.1, k.b, 0, 0, side * 40, k.neon)
			end
			k.chains(4, V(0.8, 1.5, 0), V(1.7, 1.5, 0), V(1.6, 2.4, 0), 0.4, 0.14, k.white)
			return 1.9
		end,
	},
	{
		name = "Tusklet",
		colors = "a4502c ffdf9a fff8e8 7a3820",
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
		colors = "1c1236 c85cff ff6ae8 0c0618",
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
		colors = "9be8ff 8a4a2a ffcf5a fff8ea",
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
		colors = "6fbcff ffdf6a ffffff ffd1e6",
		draw = function(k, f)
			k.o(0, 0.35, 0, 2.3, 2, 1.9, k.a)
			k.oo(1, 0, 0.1, 1.3, 1.1, 1.3, k.c)
			k.o(0, -0.4, 0.1, 1.8, 0.9, 1.5, k.c)
			k.face(0, 0.4, 0, 2.3, 2, 1.9, f)
			k.wings(1, 0.7, 0.6, 3, 1.5, 0.55, 30, 95, { k.c, k.light(k.a, 0.6), k.c }, { sweep = 15, taper = 0.7 })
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
		colors = "ffab38 ff7fd6 6fd0ff ffffff",
		draw = function(k, f)
			k.o(0, 0.45, 0, 2.1, 2.1, 2, k.a)
			k.ring(0, 0.45, 0.35, 1.02, 10, "front", function(x, y, z, angle, i) -- flares
				k.o(x, y, z, if i % 2 == 0 then 0.9 else 0.62, 0.42, 0.36, if i % 2 == 0 then k.b else k.d, 0, 0, angle, k.neon)
			end)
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

-- where a line enters and leaves a part
local function through(part: BasePart, from: Vector3, way: Vector3): (number?, number)
	local half = part.Size / 2
	local o, d = part.CFrame:PointToObjectSpace(from) / half, part.CFrame:VectorToObjectSpace(way) / half
	if part:FindFirstChildOfClass("SpecialMesh") then -- a ball
		local a, b = d:Dot(d), o:Dot(d)
		local q = b * b - a * (o:Dot(o) - 1)
		if q <= 0 then
			return nil, 0
		end
		return (-b - math.sqrt(q)) / a, (-b + math.sqrt(q)) / a
	end
	local enter, leave = -math.huge, math.huge
	for _, axis in { { o.X, d.X }, { o.Y, d.Y }, { o.Z, d.Z } } do
		local speed = if math.abs(axis[2]) < 1e-6 then 1e-6 else axis[2]
		local a, b = (-1 - axis[1]) / speed, (1 - axis[1]) / speed
		enter, leave = math.max(enter, math.min(a, b)), math.min(leave, math.max(a, b))
	end
	return if leave > enter then enter else nil, leave
end
-- the parts that make up most of a creature, without horns, spikes and glows
local function bulky(model: Model, least: number): { BasePart }
	local function volume(part: BasePart): number
		return part.Size.X * part.Size.Y * part.Size.Z
	end
	local most, list = 0, {}
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") and part.Material ~= Enum.Material.Neon and not part:GetAttribute("Form") then
			most = math.max(most, volume(part))
		end
	end
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") and part.Material ~= Enum.Material.Neon and not part:GetAttribute("Form") and volume(part) > most * least then
			table.insert(list, part)
		end
	end
	return list
end
-- a red scarf that follows the body, with a knot and two loose ends
local function scarf(k: any, parts: { BasePart })
	local red = Color3.fromRGB(232, 48, 68)
	local low, high = math.huge, -math.huge
	for _, part in parts do
		local up = part.CFrame.UpVector.Y * part.Size.Y / 2
		low, high = math.min(low, part.CFrame.Position.Y - math.abs(up)), math.max(high, part.CFrame.Position.Y + math.abs(up))
	end
	low = math.max(low, -1)
	local y = low + (math.min(high, 1.4) - low) * 0.2
	local count = 32
	local far = {}
	for i = 1, count do
		local t = (i - 1) / count * math.pi * 2
		far[i] = 0.5
		for _, part in parts do
			local enter, leave = through(part, V(0, y, 0), V(math.sin(t), 0, -math.cos(t)))
			if enter then
				far[i] = math.max(far[i], leave)
			end
		end
	end
	local points = {}
	for i = 1, count do
		local t = (i - 1) / count * math.pi * 2
		local r = math.max(far[i], (far[i % count + 1] + far[(i - 2) % count + 1]) / 2) + 0.05
		points[i] = V(math.sin(t) * r, y, -math.cos(t) * r)
	end
	k.band(points, 0.32, red)
	local knot = points[3]
	local out = V(knot.X, 0, knot.Z).Unit
	knot += out * 0.12
	k.o(knot.X, y, knot.Z, 0.36, 0.36, 0.3, red)
	k.o(knot.X + 0.13, y - 0.32, knot.Z + out.Z * 0.02, 0.26, 0.64, 0.13, k.dark(red, 0.14), 0, 0, 18)
	k.o(knot.X - 0.13, y - 0.28, knot.Z + out.Z * 0.04, 0.24, 0.56, 0.13, red, 0, 0, -16)
end

local function gild(model: Model)
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") and not KEEP[part.Name] then
			local shade = part.Color.R * 0.3 + part.Color.G * 0.55 + part.Color.B * 0.15
			part.Color = Color3.fromRGB(196, 120, 16):Lerp(Color3.fromRGB(255, 236, 140), shade)
			part.Reflectance = if part.Material == Enum.Material.Neon then 0 else 0.2
		end
	end
end

-- The client's Meshes module puts in its own function: a sculpted model, or nil.
MonsterModel.sculpted = nil :: ((number, string) -> Model?)?

-- Small enough to stand on y = -1 like the pets; the caller scales it up.
function MonsterModel.build(zone: number, kind: string, recipe: boolean?): Model
	local ready = MonsterModel.sculpted and MonsterModel.sculpted(zone, kind)
	if ready then
		if kind == "Golden" then
			gild(ready)
		end
		return ready
	end
	local foe = FOES[zone]
	local colors = {}
	for _, hex in string.split(foe.colors, " ") do
		table.insert(colors, Color3.fromHex(hex))
	end
	local model = Instance.new("Model")
	model.Name = foe.name
	if recipe then
		model:SetAttribute("Recipe", true)
	end
	local k = Sculpt(model, colors)
	local angry = kind == "Brute" or kind == "Captain" or kind == "Giant"
	local top = foe.draw(k, { mouth = if angry then "fangs" else "smile", lid = if angry then k.dark(colors[1], 0.25) else nil, blush = not angry, eye = 1.1 })
	if kind == "Golden" then
		gild(model)
	elseif kind == "Captain" then
		scarf(k, bulky(model, 0.12))
	elseif kind == "Giant" then -- the crown fits around whatever grows on the head
		local rest = -1
		for _, part in bulky(model, 0.06) do
			for i = 0, 7 do
				local t = i * math.pi / 4
				local enter = through(part, V(math.cos(t) * 0.58, 9, math.sin(t) * 0.58), V(0, -1, 0))
				if enter then
					rest = math.max(rest, 9 - enter)
				end
			end
		end
		k.crown(0, (if rest > 0 then rest else top) + 0.14, 0, 1.6)
	end
	return model
end

MonsterModel.Count = #FOES
return MonsterModel
