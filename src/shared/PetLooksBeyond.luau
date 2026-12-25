-- World 3, The Beyond: how the pets of islands 25 to 36 are drawn, then the newer exclusives. See PetRig for the shared bodies.
local R = require(script.Parent.PetRig)
local v, rgb = Vector3.new, Color3.fromRGB
local METAL, GLASS, WOOD, STONE = Enum.Material.Metal, Enum.Material.Glass, Enum.Material.Wood, Enum.Material.Slate
local L = {}

-- 25 Lunar Base
L["Moon Mouse"] = function(k)
	local h = R.biped(k, {
		girth = 1.3,
		tall = 1.2,
		leg = 0.4,
		legw = 0.5,
		armw = 0.46,
		suit = k.b,
		belly = k.b,
		feet = k.c,
		hand = k.c,
		head = 1.35,
		ears = "round",
		snout = "cat",
		arms = "up",
		tail = "tuft",
		tip = k.a,
	})
	k.o(0, h.y + 0.1, h.z, 2, 1.95, 1.8, rgb(170, 220, 255), 0, 0, 0, GLASS, 0.72)
	k.o(0, h.y - 0.72, h.z, 1.35, 0.26, 1.25, k.c, 0, 0, 0, METAL)
	k.box(0, 0.42, -0.5, 0.62, 0.42, 0.16, k.c)
	k.o(-0.15, 0.45, -0.6, 0.15, 0.15, 0.1, rgb(255, 90, 90), 0, 0, 0, k.neon)
	k.o(0.12, 0.45, -0.6, 0.15, 0.15, 0.1, rgb(110, 230, 140), 0, 0, 0, k.neon)
	k.box(0, 0.45, 0.85, 0.95, 1.1, 0.42, k.a)
	k.wedge(1.1, 1.75, -0.3, 0.42, 0.62, 0.8, k.d, 0, 90)
end
L["Crater Crab"] = function(k)
	k.o(0, 0, 0.1, 2.5, 1.5, 1.95, k.a, 0, 0, 0, STONE)
	for i, p in { v(0.5, 0.65, 0.1), v(-0.55, 0.6, 0.35), v(0.05, 0.66, 0.65), v(-0.05, 0.75, -0.2) } do
		k.o(p.X, p.Y, p.Z, 0.62 - i * 0.05, 0.2, 0.6 - i * 0.05, k.c)
	end
	k.face(0, 0, 0.1, 2.5, 1.5, 1.95, { eye = 1.05 })
	k.chains(3, v(1.1, 0, -0.3), v(1.8, 0.1, -0.6), v(1.75, 0.6, -0.9), 0.34, 0.34, k.a)
	k.oo(1.6, 1.1, -1, 0.46, 0.95, 0.5, k.b, 0, 0, 14)
	k.oo(2.05, 1.05, -1, 0.36, 0.85, 0.46, k.b, 0, 0, -16)
	for i = 0, 2 do
		k.chains(3, v(0.95, -0.35, 0 + i * 0.3), v(1.7, 0, i * 0.5), v(1.65, -0.95, i * 0.55), 0.26, 0.16, k.c)
	end
	k.box(0, 1.35, 0.3, 0.08, 1.2, 0.08, k.b, 0, 0, 0, METAL)
	k.box(0.36, 1.7, 0.3, 0.66, 0.42, 0.05, k.d)
	R.star(k, 0.36, 1.7, 0.24, 0.3, k.white)
end
L["Rocket Pug"] = function(k)
	k.o(0, 0.35, 0.35, 1.5, 1.5, 3, k.b, -24)
	k.o(0, 0.35, 0.35, 1.53, 1.53, 0.42, k.d, -24)
	k.o(0, 0.9, -0.85, 1.3, 1.3, 0.9, k.d, -24)
	local h = R.head(k, 0, 1.35, -1.15, 1.45, { ears = "flop", ear = k.black, snout = "dog", pale = k.black })
	R.goggles(k, h, rgb(120, 230, 255), k.c, 0.38)
	k.oo(0.95, 0.05, 1, 0.2, 0.95, 0.95, k.c, -40, 0, -24)
	k.o(0, 1.05, 1.15, 0.2, 1, 0.9, k.c, -30)
	k.o(0, -0.3, 1.75, 0.95, 0.95, 0.42, k.c, -24, 0, 0, METAL)
	R.flame(k, 0, -0.7, 2.1, 1.1, { k.d, rgb(255, 170, 60), rgb(255, 236, 130) })
	k.oo(0.75, 0.7, 0.15, 0.13, 0.36, 0.36, rgb(120, 230, 255), 0, 0, 0, k.neon)
	k.oo(0.5, 0, -0.75, 0.42, 0.36, 0.55, k.a)
end
L["Lunar Rover"] = function(k)
	k.box(0, 0.2, 0.3, 1.7, 0.75, 2.4, k.a)
	k.box(0, 0.02, 0.3, 1.8, 0.24, 2.5, k.c, 0, 0, 0, METAL)
	for side = -1, 1, 2 do
		for i = 0, 2 do
			k.o(side * 1.1, -0.45, -0.65 + i * 0.95, 0.46, 1.05, 1.05, k.b)
			k.o(side * 1.25, -0.45, -0.65 + i * 0.95, 0.3, 0.5, 0.5, k.c, 0, 0, 0, METAL)
		end
	end
	k.box(0, 0.95, -0.4, 0.24, 0.95, 0.24, k.b, 0, 0, 0, METAL)
	k.box(0, 1.65, -0.5, 1.6, 0.85, 0.75, k.a) -- a camera for a face
	k.oo(0.38, 1.68, -0.86, 0.66, 0.66, 0.24, k.b)
	k.oo(0.38, 1.68, -0.96, 0.46, 0.46, 0.17, k.d, 0, 0, 0, k.neon)
	k.oo(0.42, 1.74, -1.04, 0.2, 0.24, 0.1, k.black)
	k.boxes(0.38, 2.12, -0.8, 0.55, 0.1, 0.24, k.c, 0, 0, 10)
	k.box(0, 0.75, 1, 2.6, 0.08, 1, rgb(60, 90, 190), -14)
	for i = -2, 2 do
		k.box(i * 0.5, 0.8, 1, 0.04, 0.05, 1, k.a, -14)
	end
	k.box(0.6, 1.15, 0.45, 0.08, 1.2, 0.08, k.b, 0, 0, 0, METAL)
	k.o(0.6, 1.95, 0.45, 0.95, 0.95, 0.26, k.a, -30)
	k.o(0.6, 1.98, 0.32, 0.2, 0.2, 0.2, rgb(255, 90, 90), 0, 0, 0, k.neon)
	k.chain(4, v(-0.75, 0.3, -0.9), v(-1.2, 0.7, -1.4), v(-0.8, 0.2, -1.7), 0.2, 0.17, k.b, METAL)
	k.o(-0.8, 0.02, -1.75, 0.42, 0.42, 0.42, rgb(150, 154, 170), 0, 0, 0, STONE)
end
L["Moon Moth"] = function(k)
	k.o(0, 0.35, 0.35, 0.95, 1.6, 0.95, k.b)
	for i = 0, 2 do
		k.o(0, 0.65 - i * 0.42, 0.35, 1 - i * 0.1, 0.2, 1 - i * 0.1, k.a)
	end
	k.wings(0.35, 0.8, 0.55, 5, 2.3, 0.95, 42, 96, { k.a, k.light(k.c, 0.5), k.a }, { sweep = 18, taper = 0.75, tip = k.c, tipMaterial = k.neon })
	k.wings(0.35, 0.3, 0.6, 3, 1.7, 0.75, 105, 150, { k.c, k.a }, { sweep = 18, tip = k.d, tipMaterial = k.neon })
	for i = -2, 2 do
		k.o(i * 0.2, 1.1, 0.1 + math.abs(i) * 0.08, 0.5, 0.5, 0.5, k.b)
	end
	local h = R.head(k, 0, 1.6, 0, 1.35, { skin = k.b, snout = "none", face = { iris = k.c } })
	k.chains(5, v(0.3, h.top - 0.12, -0.1), v(0.55, h.top + 0.45, -0.1), v(0.95, h.top + 0.95, -0.1), 0.1, 0.06, k.a)
	for side = -1, 1, 2 do
		for i = 0, 4 do -- feathery antennae
			k.o(side * (0.38 + i * 0.13), h.top + 0.1 + i * 0.2, -0.1, 0.4 - i * 0.04, 0.13, 0.1, k.a, 0, 0, side * -20)
		end
	end
	for i = -4, 4 do -- a crescent on its brow
		local t = math.rad(-90 + i * 17)
		k.o(math.cos(t) * 0.24, h.y + 0.55 + math.sin(t) * 0.24, h.front + 0.16, 0.12, 0.12 - math.abs(i) * 0.012, 0.1, k.d, 0, 0, 0, k.neon)
	end
end
L["Eclipse Wolf"] = function(k)
	local h = R.beast(k, {
		girth = 1.4,
		len = 2.1,
		leg = 0.85,
		legw = 0.42,
		neck = 0.95,
		reach = 0.2,
		head = 1.5,
		ears = "cat",
		inner = k.b,
		snout = "dog",
		pale = k.c,
		tail = "bushy",
		tip = k.b,
		face = { glow = k.b, lid = k.a, blush = false },
	})
	for i = 0, 8 do
		local t = math.rad(-90 + i * 22.5)
		k.o(math.sin(t) * 0.75, h.y - 0.2 + math.cos(t) * 0.75, h.z + 0.55, 0.5, 0.85, 0.36, if i % 2 == 0 then k.c else k.a, 0, 0, -math.deg(t))
	end
	k.o(0, 2.9, 1.1, 2, 2, 0.3, k.a)
	k.o(0, 2.9, 1.2, 2.5, 2.5, 0.2, k.b, 0, 0, 0, k.neon)
	k.ring(0, 2.9, 1.25, 1.4, 12, "front", function(x, y, z, a, i)
		k.o(x, y, z, 0.62 + i % 2 * 0.36, 0.17, 0.12, if i % 2 == 0 then k.d else k.b, 0, 0, a, k.neon)
	end)
	k.o(0, h.y + 0.5, h.front + 0.17, 0.3, 0.3, 0.13, k.b, 0, 0, 0, k.neon)
	for i = 0, 2 do
		k.oo(0.68, 0.55, 0 + i * 0.5, 0.13, 0.42, 0.14, k.d, 24, 0, 0, k.neon)
	end
end
L["Satellite Sentinel"] = function(k)
	k.o(0, 0.9, 0.2, 1.7, 1.9, 1.5, k.a, 0, 0, 0, METAL)
	k.box(0, 0.75, -0.52, 0.95, 0.62, 0.2, k.d, 0, 0, 0, METAL)
	k.box(0, 0.75, -0.64, 0.75, 0.42, 0.1, k.c, 0, 0, 0, k.neon)
	k.o(0, 0, 0.2, 1.2, 0.5, 1.1, k.d, 0, 0, 0, METAL)
	R.flame(k, 0, -0.45, 0.2, 0.85, { k.b, rgb(150, 220, 255) })
	local h = R.head(k, 0, 2.2, 0, 1.4, { snout = "none", face = { glow = k.b, mouth = "none", blush = false } })
	k.o(0, h.y - 0.02, h.front + 0.05, 1.1, 0.62, 0.36, k.black, 0, 0, 0, GLASS)
	k.oo(0.26, h.y, h.front - 0.12, 0.3, 0.3, 0.12, rgb(110, 220, 255), 0, 0, 0, k.neon)
	for side = -1, 1, 2 do
		k.box(side * 1.15, 1.15, 0.3, 0.75, 0.13, 0.13, k.d, 0, 0, 0, METAL)
		k.box(side * 2.3, 1.15, 0.3, 1.7, 1.35, 0.1, k.b, 0, side * -14)
		for i = 0, 2 do
			k.box(side * (1.72 + i * 0.58), 1.15, 0.26, 0.06, 1.4, 0.12, k.a, 0, side * -14)
		end
		k.box(side * 2.3, 1.15, 0.26, 1.72, 0.06, 0.12, k.a, 0, side * -14)
	end
	k.o(0, h.top + 0.36, 0.1, 1.5, 0.36, 1.5, k.a, -26)
	k.box(0, h.top + 0.62, -0.05, 0.08, 0.75, 0.08, k.d, -26, 0, 0, METAL)
	k.o(0, h.top + 1, -0.22, 0.26, 0.26, 0.26, rgb(255, 80, 80), 0, 0, 0, k.neon)
	for i = 0, 2 do
		k.hoop(0, h.top + 1.05 + i * 0.36, -0.3 - i * 0.14, 0.3 + i * 0.2, 0.07, "flat", k.c, k.neon, CFrame.Angles(-0.45, 0, 0), 10)
	end
end
L["Queen Selene"] = function(k)
	local h = R.spirit(k, { w = 1.45, skin = k.c, sleeve = k.a, hand = k.b, head = 1.4, hem = 8, snout = "none", pale = k.a, face = { glow = k.d, mouth = "none", blush = false } })
	k.o(0, h.y, h.z - 0.02, h.w * 0.98, h.h * 1.02, h.d * 1.02, k.a)
	k.face(0, h.y, h.z - 0.02, h.w * 0.98, h.h * 1.02, h.d * 1.02, { iris = k.c, sleepy = k.c })
	k.chains(6, v(0.55, h.y + 0.4, 0.1), v(1.1, h.y - 0.4, 0.4), v(0.9, h.y - 2, 0.6), 0.75, 0.3, { k.b, k.a })
	k.chain(5, v(0, h.top - 0.1, 0.25), v(0, h.y, 1), v(0, h.y - 1.8, 1), 1.15, 0.7, { k.b, k.a })
	for i = -7, 7 do -- the moon behind her
		local t = math.rad(-90 + i * 17)
		k.o(math.cos(t) * 1.95, 1.7 + math.sin(t) * 1.95, 1, 0.75 - math.abs(i) * 0.04, 0.75 - math.abs(i) * 0.035, 0.3, k.d, 0, 0, i * 17, k.neon)
	end
	k.fan(0, h.top - 0.05, 0, 5, 0.75, 0.2, -50, 50, { k.d, k.b }, { material = METAL })
	k.o(0, h.top + 0.05, h.front + 0.36, 0.26, 0.34, 0.17, rgb(130, 200, 255), 0, 0, 0, k.neon)
	R.staff(k, 1.22, 0.55, -0.95, 3, k.b, k.d)
	k.wings(0.5, 1.2, 0.55, 5, 1.9, 0.5, 50, 128, { k.b, k.a, k.c }, { sweep = 22, taper = 0.6, clear = 0.25, material = GLASS })
	R.orbit(k, 0.4, 2, 9, 0.2, { k.b, k.d }, 0.4)
end

-- 26 Rust Planet
L["Martian Pup"] = function(k)
	local h = R.beast(k, { girth = 1.3, len = 1.6, leg = 0.45, head = 1.8, snout = "dog", nose = k.c, ears = "none", tail = "tuft", tip = k.d, face = { eye = 0.01 } })
	for i = -1, 1 do
		k.o(i * 0.48, h.y + 0.12 + (if i == 0 then 0.24 else 0), h.front + 0.22 - (if i == 0 then 0.06 else 0), 0.46, 0.56, 0.24, k.black)
		k.o(i * 0.48 + 0.08, h.y + 0.24 + (if i == 0 then 0.24 else 0), h.front + 0.09, 0.16, 0.2, 0.1, k.white, 0, 0, 0, k.neon)
	end
	k.chains(4, v(0.36, h.top - 0.05, h.z), v(0.46, h.top + 0.4, h.z), v(0.75, h.top + 0.7, h.z - 0.1), 0.15, 0.12, k.a)
	k.oo(0.78, h.top + 0.8, h.z - 0.1, 0.36, 0.36, 0.36, k.d, 0, 0, 0, k.neon)
	k.oo(0.8, h.y - 0.05, h.z + 0.1, 0.24, 0.6, 0.5, k.c, 0, 0, 14)
	k.oo(0.5, 0.45, 0.6, 0.26, 0.26, 0.3, k.c)
end
L["Dust Devil"] = function(k)
	for i = 0, 7 do -- a small tornado
		local w = 0.5 + i * 0.28
		k.o(math.sin(i * 1.1) * 0.2, -0.85 + i * 0.36, 0.2 + math.cos(i * 1.1) * 0.13, w, 0.5, w, if i % 2 == 0 then k.a else k.b, i % 2 * 8, 0, 8)
	end
	k.face(0.1, 1.15, 0.2, 2.2, 1.7, 2.1, { glow = k.d, lid = k.c, mouth = "fangs", eye = 1.2, blush = false })
	k.chain(5, v(0.2, 1.8, 0.2), v(0.1, 2.5, 0.3), v(0.75, 2.6, 0.1), 0.9, 0.2, k.b)
	k.chains(4, v(1, 0.95, 0.1), v(1.8, 0.8, -0.1), v(1.7, 1.45, -0.5), 0.46, 0.3, k.a)
	for i = 0, 6 do
		local t = i / 7 * math.pi * 2
		k.box(math.cos(t) * 1.6, -0.5 + i * 0.36, 0.2 + math.sin(t) * 1.4, 0.26, 0.24, 0.24, k.c, i * 30, i * 50, 0, STONE)
	end
end
L["Tripod Walker"] = function(k)
	k.o(0, 1.85, 0.1, 2.5, 1.05, 2.4, k.a, 0, 0, 0, METAL)
	k.o(0, 2.2, 0.1, 1.5, 0.95, 1.5, k.b, 0, 0, 0, GLASS, 0.15)
	k.o(0, 1.75, 0.1, 2.6, 0.24, 2.5, k.c, 0, 0, 0, METAL)
	k.o(0, 1.65, -1.05, 0.95, 0.75, 0.42, k.c, 0, 0, 0, METAL)
	k.o(0, 1.65, -1.22, 0.62, 0.52, 0.3, k.d, 0, 0, 0, k.neon)
	k.o(0, 1.65, -1.36, 0.26, 0.34, 0.13, k.black)
	for i = 0, 2 do
		local t = math.rad(90 + i * 120)
		local x, z = math.cos(t), math.sin(t)
		k.chain(6, v(x * 0.7, 1.45, 0.1 + z * 0.7), v(x * 2.1, 1.6, 0.1 + z * 1.9), v(x * 1.6, -0.8, 0.1 + z * 1.5), 0.36, 0.22, { k.a, k.c }, METAL)
		k.o(x * 1.6, -0.85, 0.1 + z * 1.5, 0.55, 0.3, 0.55, k.c, 0, 0, 0, METAL)
	end
	k.oo(0.85, 1.85, -0.75, 0.24, 0.24, 0.2, k.b, 0, 0, 0, k.neon)
	k.chains(4, v(0.5, 1.35, -0.7), v(0.75, 0.7, -1.1), v(0.4, 0.45, -1), 0.17, 0.12, k.c, METAL)
	k.o(0, 0.95, 0.1, 0.75, 0.75, 0.75, k.b, 0, 0, 0, k.neon, 0.4)
end
L["Sandworm"] = function(k)
	k.ring(0, -0.85, 0.7, 1.15, 9, "flat", function(x, y, z, _, i)
		k.o(x, y, z, 1, 0.5, 0.9, if i % 2 == 0 then k.dark(k.a, 0.15) else k.a)
	end)
	k.chain(9, v(0, -0.7, 0.7), v(0, 1.8, 1.7), v(0, 1.9, -0.3), 1.55, 1.5, { k.a, k.c })
	k.chain(5, v(0, 0.2, 0.55), v(0, 1.4, 0.75), v(0, 1.5, 0), 1, 1, k.b)
	k.o(0, 1.85, -0.75, 1.75, 1.75, 0.62, k.c)
	k.o(0, 1.85, -0.9, 1.4, 1.4, 0.5, k.d)
	k.ring(0, 1.85, -1.05, 0.62, 12, "front", function(x, y, z, a)
		k.o(x, y, z, 0.42, 0.17, 0.17, k.white, 0, 0, a)
	end)
	k.ring(0, 1.85, -1, 0.34, 8, "front", function(x, y, z, a)
		k.o(x, y, z, 0.3, 0.13, 0.13, k.white, 0, 0, a)
	end)
	k.oo(0.62, 2.7, -0.45, 0.46, 0.5, 0.42, k.white)
	k.oo(0.64, 2.72, -0.63, 0.24, 0.3, 0.15, k.black)
	for i = 0, 3 do
		k.o(0, 2.75 - i * 0.55, 0.4 + i * 0.36, 0.2, 0.5, 0.42, k.c, 30)
	end
end
L["Crystal Rhino"] = function(k)
	local h = R.beast(k, {
		girth = 1.85,
		len = 2.4,
		leg = 0.6,
		legw = 0.6,
		neck = 0.45,
		reach = 0.5,
		head = 1.5,
		ears = "cat",
		ear = k.a,
		inner = k.d,
		snout = "dog",
		nose = k.d,
		tail = "tuft",
		tip = k.d,
		hoof = k.d,
		face = { glow = k.c, lid = k.d, blush = false },
	})
	for i = 0, 2 do
		k.box(0, h.y + 0.24 + i * 0.36, h.front - 0.62 - i * 0.12, 0.5 - i * 0.14, 0.5, 0.5 - i * 0.14, k.c, -20, 45, 0, GLASS)
	end
	k.box(0, h.y + 0.62, h.front + 0.1, 0.24, 0.62, 0.24, k.c, -14, 45, 0, GLASS)
	for i, p in { v(0.3, 1.35, 0.1), v(-0.36, 1.4, 0.5), v(0.36, 1.35, 1), v(-0.24, 1.2, 1.4), v(0, 1.6, 0.75) } do
		k.box(p.X, p.Y, p.Z, 0.42 - i % 2 * 0.1, 1.05 - i % 3 * 0.2, 0.42 - i % 2 * 0.1, k.c, 14 * (i % 3 - 1), i * 30, -p.X * 60, if i % 2 == 0 then k.neon else GLASS)
	end
	k.oo(0.85, 0.75, 0, 0.42, 0.95, 0.75, k.d)
	k.oo(0.88, 0.7, 1.05, 0.42, 0.95, 0.75, k.d)
end
L["Martian Emperor"] = function(k)
	local h = R.biped(k, {
		girth = 1.15,
		tall = 1.45,
		leg = 0.5,
		suit = k.c,
		belly = k.d,
		legs = k.c,
		feet = k.d,
		hand = k.a,
		head = 1.9,
		oval = 0.95,
		snout = "none",
		arms = "hold",
		face = { eye = 0.01, blush = false, mouth = "none" },
	})
	k.oo(0.44, h.y - 0.06, h.front + 0.16, 0.75, 0.95, 0.3, k.black, 0, 0, -24)
	k.oo(0.52, h.y + 0.17, h.front + 0.03, 0.2, 0.24, 0.12, k.white, 0, 0, 0, k.neon)
	k.box(0, h.y - 0.62, h.front + 0.34, 0.36, 0.06, 0.1, k.dark(k.a, 0.5))
	k.o(0, h.top - 0.15, h.z + 0.24, 1.6, 0.95, 1.5, k.a) -- a very large brain
	for i = 0, 5 do
		k.o(math.sin(i * 1.4) * 0.45, h.top + 0.2, h.z + 0.24 + math.cos(i * 1.4) * 0.45, 0.62, 0.3, 0.24, k.light(k.a, 0.3), 0, i * 50)
	end
	k.crown(0, h.top + 0.42, h.z + 0.2, 1.15, nil, k.c)
	for i = 0, 6 do -- a high collar
		local t = math.rad(-90 + i * 30)
		k.o(math.sin(t) * 0.95, h.y - 0.45 + math.cos(t) * 0.36, 0.55, 0.5, 1.15, 0.14, if i % 2 == 0 then k.d else k.c, 0, 0, -math.deg(t) * 0.7)
	end
	R.cape(k, 1, 2, 1.9, k.c, k.dark(k.c))
	R.staff(k, 1, 0.45, -0.9, 2.6, k.d, rgb(125, 255, 176))
	k.oo(0.8, 1.1, 0.1, 0.62, 0.24, 0.62, k.d, 0, 0, -10, METAL)
end
L["Mothership"] = function(k)
	k.o(0, 1.7, 0.2, 4, 0.85, 4, k.a, 0, 0, 0, METAL)
	k.o(0, 1.5, 0.2, 3.1, 0.8, 3.1, k.b, 0, 0, 0, METAL)
	k.o(0, 2.05, 0.2, 2.5, 0.62, 2.5, k.a, 0, 0, 0, METAL)
	k.o(0, 2.4, 0.2, 1.75, 1.5, 1.75, k.c, 0, 0, 0, GLASS, 0.45)
	k.o(0, 2.4, 0.2, 1, 1.05, 0.95, rgb(110, 220, 130)) -- the pilot
	k.face(0, 2.42, 0.2, 1, 1.05, 0.95, { eye = 0.75 })
	k.ring(0, 1.7, 0.2, 1.95, 12, "flat", function(x, y, z, _, i)
		k.o(x, y, z, 0.36, 0.36, 0.36, ({ k.c, k.d, rgb(255, 226, 90) })[i % 3 + 1], 0, 0, 0, k.neon)
	end)
	for i = 0, 5 do -- the tractor beam
		k.o(0, 0.95 - i * 0.36, 0.2, 1.1 + i * 0.24, 0.26, 1.1 + i * 0.24, k.c, 0, 0, 0, k.neon, 0.55 + i * 0.05)
	end
	k.o(0, -0.05, 0.1, 0.95, 0.75, 1.25, k.white) -- somebody's cow
	k.o(0, 0.1, -0.6, 0.6, 0.55, 0.55, k.white)
	k.o(0.24, 0.12, 0.2, 0.55, 0.42, 0.5, k.black)
	k.o(0, 0, -0.85, 0.42, 0.3, 0.24, k.pink)
	k.oo(0.17, 0.2, -0.84, 0.1, 0.14, 0.08, k.black)
	for _, z in { -0.2, 0.5 } do
		k.oo(0.3, -0.42, z, 0.2, 0.42, 0.2, k.white, 14)
	end
	k.box(0, 3.4, 0.2, 0.08, 0.62, 0.08, k.b, 0, 0, 0, METAL)
	k.o(0, 3.75, 0.2, 0.34, 0.34, 0.34, k.d, 0, 0, 0, k.neon)
end
L["Phobos Titan"] = function(k)
	k.o(0, 0.9, 0.2, 2.2, 2, 1.8, k.a, 0, 0, 0, STONE)
	for i, p in { v(0.55, 1.3, -0.6), v(-0.6, 0.6, -0.62), v(0.2, 0.3, -0.7) } do
		k.o(p.X, p.Y, p.Z, 0.62 - i * 0.08, 0.6 - i * 0.08, 0.2, k.c)
	end
	k.box(-0.1, 1.05, -0.72, 0.14, 1.2, 0.15, k.b, 0, 0, 24, k.neon)
	k.box(0.24, 0.62, -0.7, 0.13, 0.85, 0.15, k.b, 0, 0, -34, k.neon)
	k.oo(0.6, -0.5, 0.15, 0.85, 1, 0.95, k.c, 0, 0, 0, STONE)
	for side = -1, 1, 2 do -- arms of floating rock
		k.o(side * 1.55, 1.5, 0.1, 0.95, 0.9, 0.95, k.a, 0, 0, 20, STONE)
		k.o(side * 1.85, 0.75, -0.05, 0.75, 0.75, 0.75, k.c, 0, 30, 0, STONE)
		k.o(side * 1.95, -0.05, -0.3, 1.1, 1.05, 1.1, k.a, 0, 0, 10, STONE)
		k.o(side * 1.7, 1.12, 0.05, 0.36, 0.36, 0.36, k.b, 0, 0, 0, k.neon)
		k.o(side * 1.92, 0.36, -0.15, 0.36, 0.36, 0.36, k.b, 0, 0, 0, k.neon)
	end
	k.o(0, 2.3, 0, 1.5, 1.3, 1.35, k.a, 0, 0, 0, STONE)
	k.oo(0.32, 2.35, -0.58, 0.42, 0.3, 0.2, k.b, 0, 0, 16, k.neon)
	k.box(0, 1.95, -0.62, 0.75, 0.13, 0.15, k.b, 0, 0, 0, k.neon)
	k.o(0.3, 2.8, -0.2, 0.55, 0.24, 0.5, k.c)
	k.hoop(0, 1.3, 0.2, 2.7, 0.2, "flat", k.d, k.neon, CFrame.Angles(0.3, 0, -0.25), 22)
	for i = 0, 6 do
		local t = i / 7 * math.pi * 2
		k.o(math.cos(t) * 2.7, 1.3 - math.sin(t) * 0.75 - math.cos(t) * 0.65, 0.2 + math.sin(t) * 2.5, 0.5 + i % 3 * 0.13, 0.42, 0.5, k.c, 0, i * 40, 0, STONE)
	end
end

-- 27 Melody Meadows
L["Kazoo Canary"] = function(k)
	local h = R.bird(k, { size = 1.65, wing = { k.dark(k.a, 0.1), k.b }, legs = k.c, tail = 3, head = 1.45, nose = k.c })
	k.o(0, h.y - 0.15, h.front - 0.75, 0.42, 0.42, 1.25, k.d)
	k.o(0, h.y + 0.1, h.front - 0.75, 0.3, 0.24, 0.3, k.c, 0, 0, 0, METAL)
	k.fan(0, h.top - 0.1, h.z, 4, 0.75, 0.2, -30, 40, { k.a, k.c })
	k.o(0, h.top - 0.1, h.z, h.w * 1.06, 0.17, 0.24, k.d)
	k.oo(h.w * 0.52, h.y + 0.05, h.z, 0.36, 0.62, 0.62, k.c)
	R.note(k, 1.05, 2.4, -0.6, 0.75, k.c)
	R.note(k, -1.1, 1.9, -0.7, 0.6, rgb(110, 210, 255))
end
L["Bongo Bear"] = function(k)
	R.biped(k, { girth = 1.6, tall = 1.45, leg = 0.4, armw = 0.5, legw = 0.6, head = 1.65, ears = "round", inner = k.b, snout = "dog", arms = "hold" })
	for side = -1, 1, 2 do
		local s = if side == 1 then 1 else 0.85
		for i = -1, 1 do
			k.o(side * 0.5, -0.15 + i * 0.3, -1.05, (0.95 - math.abs(i) * -0.05) * s, 0.42, 0.95 * s, if i == 0 then k.d else k.c)
		end
		k.o(side * 0.5, 0.28, -1.05, 1 * s, 0.14, 1 * s, rgb(255, 246, 226))
	end
	k.o(0, 2.32, 0.02, 1.35, 0.4, 1.25, k.c)
	k.o(0, 2.2, 0.02, 1.4, 0.17, 1.3, k.d)
	R.note(k, 1.35, 1.95, -0.6, 0.8, k.d)
end
L["Banjo Beaver"] = function(k)
	local h = R.biped(k, { girth = 1.5, tall = 1.35, leg = 0.35, legw = 0.55, head = 1.6, ears = "round", snout = "dog", arms = "hold" })
	k.box(0, h.y - 0.55, h.front - 0.24, 0.34, 0.36, 0.1, k.d)
	k.box(0, h.y - 0.55, h.front - 0.3, 0.03, 0.36, 0.05, k.dark(k.a, 0.4))
	k.o(0, -0.55, 1.35, 1.2, 0.24, 1.75, k.dark(k.a, 0.3), 16)
	k.o(-0.35, 0.3, -0.9, 1.25, 1.25, 0.3, k.d)
	k.hoop(-0.35, 0.3, -0.95, 0.62, 0.14, "front", k.c, METAL, nil, 14)
	k.box(0.75, 0.95, -0.95, 1.9, 0.2, 0.15, k.dark(k.a, 0.35), 0, 0, 30, WOOD)
	k.box(1.65, 1.48, -0.95, 0.5, 0.36, 0.17, k.c, 0, 0, 30, WOOD)
	for i = -1, 1 do
		k.box(0.4 - i * 0.02, 0.74 + i * 0.05, -1.07, 2.5, 0.025, 0.03, k.white, 0, 0, 30, METAL)
	end
	R.brim(k, h, k.c, 1.35)
	k.o(0, h.top + 0.14, h.z, 1.05, 0.62, 1, k.c)
	k.o(0, h.top + 0.08, h.z, 1.1, 0.15, 1.05, rgb(214, 70, 70))
end
L["Trumpet Elephant"] = function(k)
	local h = R.beast(k, { girth = 1.65, len = 1.8, leg = 0.55, legw = 0.58, head = 1.7, snout = "none", tail = "tuft", tip = k.c, hoof = k.b, face = { mouth = "none" } })
	k.oo(1.05, h.y + 0.05, h.z + 0.2, 1.2, 1.4, 0.24, k.a, 0, -20, 10)
	k.oo(1.05, h.y + 0.05, h.z + 0.1, 0.85, 1.05, 0.2, k.d, 0, -20, 10)
	k.chain(5, v(0, h.y - 0.15, h.front), v(0, h.y - 0.6, h.front - 0.55), v(0, h.y - 0.1, h.front - 0.95), 0.5, 0.36, k.a)
	k.chain(4, v(0, h.y - 0.05, h.front - 1), v(0, h.y + 0.2, h.front - 1.3), v(0, h.y + 0.5, h.front - 1.6), 0.36, 0.5, k.c, METAL)
	k.o(0, h.y + 0.66, h.front - 1.78, 1.05, 1.05, 0.36, k.c, 36, 0, 0, METAL)
	k.o(0, h.y + 0.72, h.front - 1.86, 0.75, 0.75, 0.3, k.dark(k.c, 0.35), 36)
	for i = -1, 1 do
		k.box(i * 0.17, h.y + 0.36, h.front - 1.2, 0.1, 0.36, 0.1, k.white, 0, 0, 0, METAL)
	end
	k.o(0, h.top + 0.05, h.z, 0.95, 0.42, 0.95, k.d)
	k.o(0, h.top + 0.3, h.z, 0.34, 0.34, 0.34, k.c)
	R.note(k, 0.75, h.y + 1.3, h.front - 1.5, 0.75, k.d)
end
L["Accordion Crocodile"] = function(k)
	for i = 0, 7 do -- the bellows
		k.box(0, 0.15 + i % 2 * 0.05, -0.15 + i * 0.26, 1.65 - i % 2 * 0.24, 1.35 - i % 2 * 0.2, 0.2, if i % 2 == 0 then k.c else k.d)
	end
	k.box(0, 0.15, -0.5, 1.75, 1.5, 0.46, k.a)
	k.box(0, 0.15, 2, 1.75, 1.5, 0.42, k.a)
	for i = 0, 4 do
		k.box(-0.62 + i * 0.31, 0.95, -0.5, 0.26, 0.13, 0.46, k.d)
		if i < 4 then
			k.box(-0.46 + i * 0.31, 1.03, -0.42, 0.15, 0.1, 0.3, k.black)
		end
	end
	k.legs(0.62, -0.45, 1.95, 0.45, 0.45, k.a)
	k.chain(5, v(0, 0.1, 2.2), v(0, 0.1, 3), v(0.8, 0.2, 3.3), 0.75, 0.2, { k.a, k.dark(k.a) })
	local h = R.head(k, 0, 0.75, -1.25, 1.45, { snout = "croc", pale = k.b, face = { iris = k.b, sleepy = k.dark(k.a) } })
	R.brim(k, h, k.c, 1.1)
	k.o(0, h.top + 0.15, h.z, 0.95, 0.42, 0.95, k.c)
	R.note(k, 1.2, 2.1, 0.4, 0.85, k.c)
end
L["DJ Flamingo"] = function(k)
	local h = R.bird(k, {
		size = 1.35,
		lift = 1.35,
		wing = { k.a, k.b },
		legs = k.a,
		tail = 4,
		tailColor = { k.a, k.b },
		head = 1.05,
		neck = 1.35,
		bend = 0.5,
		snout = "bill",
		nose = k.c,
		face = { eye = 0.01, blush = false, mouth = "none" },
	})
	k.box(0, h.y + 0.08, h.front + 0.02, 1.05, 0.34, 0.2, k.c)
	k.boxes(0.26, h.y + 0.1, h.front - 0.1, 0.4, 0.2, 0.05, k.d, 0, 0, 0, k.neon)
	k.o(0, h.top + 0.02, h.z, h.w * 1.1, 0.2, 0.26, k.c)
	k.oo(h.w * 0.55, h.y + 0.05, h.z, 0.34, 0.62, 0.62, k.c)
	k.oo(h.w * 0.64, h.y + 0.05, h.z, 0.24, 0.36, 0.36, k.d, 0, 0, 0, k.neon)
	k.box(0, -0.35, -1.35, 2.5, 0.42, 0.95, k.c) -- the decks
	k.boxes(1.05, -0.75, -1.35, 0.16, 0.5, 0.8, k.c)
	k.oo(0.72, -0.1, -1.35, 0.85, 0.13, 0.85, k.black)
	k.oo(0.72, -0.05, -1.35, 0.3, 0.12, 0.3, k.a, 0, 0, 0, k.neon)
	for i = -2, 2 do
		k.box(i * 0.4, -0.35 + math.abs(i % 2) * 0.05, -1.85, 0.24, 0.15 + math.abs(i % 2) * 0.13, 0.06, if i % 2 == 0 then k.d else k.a, 0, 0, 0, k.neon)
	end
	R.note(k, 1.4, 1.9, -0.7, 0.8, k.d)
	R.note(k, -1.4, 2.6, -0.5, 0.7, k.a)
end
L["Piano Panther"] = function(k)
	local h = R.beast(k, {
		girth = 1.45,
		len = 2.4,
		leg = 0.75,
		legw = 0.42,
		head = 1.55,
		ears = "cat",
		inner = k.d,
		snout = "cat",
		pale = k.c,
		tail = "long",
		tip = k.d,
		face = { glow = k.d, lid = k.a, blush = false },
	})
	for i = 0, 8 do -- keys down its back
		local z = -0.4 + i * 0.24
		k.box(0, 1.02 - (i - 4) ^ 2 * 0.014, z, 1.35, 0.13, 0.21, k.b)
		if i % 7 ~= 2 and i % 7 ~= 6 then
			k.box(-0.24, 1.12 - (i - 4) ^ 2 * 0.014, z + 0.12, 0.8, 0.13, 0.13, k.black)
		end
	end
	k.wedge(0, 1.75, 0.95, 1.6, 1.3, 1.9, k.a, 0, 180)
	k.box(0, 1.65, 0.5, 1.5, 0.06, 1.7, k.gold, -34, 0, 0, METAL)
	k.oo(0.24, h.y - 0.72, h.front + 0.3, 0.42, 0.3, 0.17, k.d, 0, 0, 14)
	k.o(0, h.y - 0.72, h.front + 0.24, 0.17, 0.2, 0.17, k.b)
	R.note(k, 1.2, 2.3, 0, 0.85, k.d)
	R.note(k, -1.15, 2.5, 0.5, 0.75, k.b)
end
L["The Maestro"] = function(k)
	local h = R.biped(k, {
		girth = 1.25,
		tall = 1.65,
		leg = 0.7,
		skin = k.b,
		suit = k.a,
		belly = k.b,
		legs = k.a,
		feet = k.black,
		hand = k.white,
		head = 1.45,
		snout = "none",
		arms = "up",
		face = { glow = k.c, lid = k.white },
	})
	k.oo(0.2, 1.35, -0.55, 0.36, 0.24, 0.15, k.c, 0, 0, 14)
	for i = 0, 1 do
		k.o(0, 0.95 - i * 0.36, -0.52, 0.13, 0.13, 0.1, k.d, 0, 0, 0, METAL)
	end
	k.oo(0.36, -0.35, 0.65, 0.42, 1.4, 0.2, k.a, 14, 0, 6)
	for i = 0, 8 do -- wild white hair
		local t = math.rad(-110 + i * 27)
		k.o(math.sin(t) * 0.75, h.y + 0.2 + math.cos(t) * 0.62, h.z + 0.2, 0.62, 0.75, 0.62, if i % 2 == 0 then k.white else rgb(224, 224, 240), 0, 0, -math.deg(t))
	end
	k.box(1.15, 2.1, -0.75, 0.07, 1.5, 0.07, k.white, -36, 0, -20)
	k.o(1.4, 2.72, -1.2, 0.26, 0.26, 0.26, k.d, 0, 0, 0, k.neon)
	for i = 0, 11 do -- a stave winding around the whole pet
		local t = i / 12 * math.pi * 2
		for line = -1, 1 do
			k.box(math.cos(t) * 2.1, 0.9 + math.sin(t * 2) * 0.3 + line * 0.24, 0.2 + math.sin(t) * 1.8, 0.05, 0.06, 1.05, k.d, 0, -math.deg(t), 0, k.neon)
		end
	end
	for i, p in { v(1.9, 1.7, -0.9), v(-1.95, 0.9, -0.95), v(-0.4, 0.4, -1.7), v(1.9, 1.4, 1), v(-1.7, 2.6, 0.4) } do
		R.note(k, p.X, p.Y, p.Z, 0.95, ({ k.c, rgb(110, 220, 255), k.d })[i % 3 + 1])
	end
end

-- 28 Origami Vale. Everything here is folded from flat sheets.
local function sheet(k, x, y, z, w, h, d, color, rx, ry, rz)
	k.wedge(x, y, z, w, h, d, color, rx, ry, rz)
end
L["Paper Shiba"] = function(k)
	k.box(0, 0.1, 0.6, 1.1, 1.05, 1.7, k.a, 0, 0, 45)
	k.box(0, -0.1, 0.35, 0.85, 0.85, 1.5, k.b, 0, 0, 45)
	for _, z in { 0, 1.2 } do
		k.wedges(0.42, -0.6, z, 0.36, 0.85, 0.5, k.c, 0, 180)
	end
	k.box(0, 1.35, -0.35, 1.25, 1.25, 0.95, k.a, 0, 0, 45)
	k.box(0, 1.1, -0.72, 0.75, 0.75, 0.7, k.b, 0, 0, 45)
	k.wedges(0.55, 2.2, -0.3, 0.3, 0.85, 0.62, k.a, 0, -90)
	k.wedges(0.52, 2.12, -0.5, 0.1, 0.55, 0.42, k.b, 0, -90)
	k.boxes(0.36, 1.45, -0.86, 0.16, 0.36, 0.1, k.d, 0, 0, 14)
	k.box(0, 1.15, -1.1, 0.24, 0.24, 0.1, k.d, 0, 0, 45)
	sheet(k, 0, 0.9, 1.6, 0.24, 0.95, 0.9, k.a, 0, 180)
	sheet(k, 0, 1.15, 1.4, 0.2, 0.55, 0.55, k.b, 0, 0)
end
L["Paper Plane Finch"] = function(k)
	sheet(k, 0, 0.75, 0.3, 0.24, 0.85, 3, k.c)
	for side = -1, 1, 2 do
		k.box(side * 0.75, 1.15, 0.65, 1.5, 0.06, 2.1, k.a, 0, side * 24, side * 8)
		k.box(side * 0.36, 1.2, -0.15, 0.62, 0.06, 1.7, k.b, 0, side * 16, side * 8)
		k.box(side * 1.6, 1.36, 1.3, 0.5, 0.06, 1.1, k.b, 0, side * 24, side * 34)
	end
	k.o(0, 1.15, -0.95, 1.15, 1.05, 1.1, k.a)
	k.face(0, 1.15, -0.95, 1.15, 1.05, 1.1, { eye = 0.85, mouth = "none" })
	sheet(k, 0, 1.05, -1.7, 0.3, 0.3, 0.62, k.d)
	k.fan(0, 1.6, -0.9, 3, 0.6, 0.2, -20, 40, k.b, { shape = "Block", thick = 0.05 })
	for i = 0, 3 do
		k.box(-0.3 + i * 0.05, 0.6 - i * 0.2, 2 + i * 0.36, 0.3, 0.05, 0.14, k.b, 0, i * 20)
	end
end
L["Origami Frog"] = function(k)
	k.box(0, 0, 0.3, 1.9, 0.6, 1.9, k.a, 0, 45)
	k.box(0, -0.3, 0.3, 1.6, 0.4, 1.6, k.b, 0, 45)
	sheet(k, 0, 0.55, 0.3, 1.5, 0.75, 1.6, k.a, 0, 0)
	k.wedges(0.55, 0.95, -0.5, 0.62, 0.62, 0.62, k.a, 0, 180)
	k.boxes(0.55, 1, -0.84, 0.42, 0.42, 0.08, k.white, 0, 0, 45)
	k.boxes(0.55, 1, -0.9, 0.2, 0.36, 0.06, k.black)
	k.box(0, 0.36, -0.95, 0.85, 0.07, 0.24, k.c)
	k.boxes(1.2, -0.55, 0.95, 0.75, 0.2, 1.2, k.c, 0, 35, 0)
	k.boxes(1.35, -0.85, 0.3, 0.5, 0.1, 0.95, k.a, 0, -20, 0)
	k.boxes(0.85, -0.6, -0.8, 0.3, 0.75, 0.24, k.c, 0, 0, 24)
	k.boxes(1, -0.92, -0.95, 0.55, 0.08, 0.5, k.a, 0, 20)
	k.box(0, 0.95, 0.35, 0.4, 0.05, 0.4, k.d, 24, 45)
end
L["Fan Peacock"] = function(k)
	k.fan(0, 0.5, 0.8, 11, 2.7, 0.62, -80, 80, { k.a, k.b, k.c }, { shape = "Block", thick = 0.06, tip = k.d, tipMaterial = k.neon })
	k.fan(0, 0.5, 0.62, 9, 1.7, 0.5, -72, 72, { k.d, k.a }, { shape = "Block", thick = 0.06 })
	k.box(0, 0.1, 0.25, 1.1, 1.1, 1.2, k.a, 0, 0, 45)
	k.box(0, 0, -0.05, 0.8, 0.8, 1, k.b, 0, 0, 45)
	k.boxes(0.28, -0.72, 0.2, 0.1, 0.6, 0.1, k.d)
	k.boxes(0.28, -0.96, 0.05, 0.34, 0.06, 0.5, k.d)
	sheet(k, 0, 1.15, -0.2, 0.42, 1.2, 0.5, k.a, 0, 180)
	k.box(0, 1.85, -0.35, 0.85, 0.85, 0.8, k.a, 0, 0, 45)
	k.boxes(0.27, 1.92, -0.78, 0.18, 0.36, 0.08, k.black)
	sheet(k, 0, 1.75, -1, 0.3, 0.3, 0.5, k.d)
	k.fan(0, 2.35, -0.35, 3, 0.75, 0.2, -28, 28, { k.c, k.d }, { shape = "Block", thick = 0.05 })
end
L["Pinwheel Stag"] = function(k)
	k.box(0, 0.45, 0.6, 1, 1, 1.9, k.a, 0, 0, 45)
	k.box(0, 0.3, 0.5, 0.75, 0.75, 1.75, k.b, 0, 0, 45)
	for _, z in { -0.1, 1.25 } do
		k.wedges(0.4, -0.45, z, 0.26, 1.15, 0.42, k.a, 0, 180)
	end
	sheet(k, 0, 1.3, -0.25, 0.5, 1.3, 0.75, k.a, 0, 180)
	k.box(0, 2, -0.55, 0.9, 0.9, 0.9, k.a, 0, 0, 45)
	sheet(k, 0, 1.8, -1.2, 0.5, 0.42, 0.75, k.b)
	k.boxes(0.3, 2.1, -1.02, 0.16, 0.36, 0.08, k.black)
	k.boxes(0.75, 2.25, -0.45, 0.62, 0.1, 0.3, k.a, 0, 0, -20)
	for side = -1, 1, 2 do -- pinwheels for antlers
		k.box(side * 0.5, 2.85, -0.45, 0.1, 1.1, 0.1, k.b, 0, 0, side * -24)
		local x, y = side * 0.95, 3.55
		for i = 0, 3 do
			local t = math.rad(i * 90 + 45)
			k.wedge(x + math.cos(t) * 0.42, y + math.sin(t) * 0.42, -0.55, 0.08, 0.72, 0.72, if i % 2 == 0 then k.c else k.d, 0, 90, 0)
		end
		k.o(x, y, -0.65, 0.24, 0.24, 0.2, k.gold)
	end
	sheet(k, 0, 0.95, 1.6, 0.24, 0.5, 0.5, k.d, 0, 180)
end
L["Paper Tiger"] = function(k)
	k.box(0, 0.35, 0.7, 1.3, 1.25, 2.1, k.a)
	k.box(0, -0.1, 0.65, 1.32, 0.42, 1.9, k.b)
	for i = 0, 3 do
		k.boxes(0.67, 0.6, -0.05 + i * 0.5, 0.05, 0.75, 0.2, k.c, 14)
		k.box(0, 0.99, -0.05 + i * 0.5, 0.75, 0.05, 0.2, k.c)
	end
	for _, z in { 0, 1.4 } do
		k.boxes(0.42, -0.55, z, 0.46, 0.9, 0.5, k.a)
		k.boxes(0.42, -0.9, z - 0.1, 0.5, 0.2, 0.62, k.b)
	end
	k.box(0, 1.35, -0.55, 1.75, 1.4, 1.1, k.a)
	k.boxes(0.75, 2.2, -0.45, 0.5, 0.5, 0.2, k.a, 0, 0, 45)
	k.boxes(0.75, 2.2, -0.57, 0.3, 0.3, 0.1, k.d, 0, 0, 45)
	k.box(0, 1.05, -1.2, 0.95, 0.62, 0.36, k.b)
	k.box(0, 1.28, -1.4, 0.36, 0.2, 0.1, k.d)
	k.boxes(0.3, 0.75, -1.36, 0.17, 0.36, 0.1, k.white, 0, 0, 45)
	k.boxes(0.42, 1.55, -1.12, 0.36, 0.3, 0.08, k.d, 0, 0, 0, k.neon)
	k.boxes(0.42, 1.55, -1.17, 0.14, 0.3, 0.06, k.black)
	k.boxes(0.42, 1.78, -1.15, 0.55, 0.12, 0.1, k.c, 0, 0, 18)
	for i = -1, 1 do
		k.box(i * 0.24, 1.92, -1.12, 0.12, 0.3, 0.06, k.c)
		k.boxes(0.89, 1.35 + i * 0.3, -0.6, 0.05, 0.13, 0.75, k.c, 14)
	end
	for i = 0, 4 do
		k.box(0, 0.75 + i * 0.36, 1.85 + math.sin(i) * 0.2, 0.3, 0.42, 0.3, if i % 2 == 0 then k.a else k.c, 0, i * 20)
	end
end
L["Lantern Serpent"] = function(k)
	for i = 0, 9 do -- a chain of paper lanterns
		local t = i / 9
		local x, y, z = math.sin(t * 7) * 1.35, 2.2 - t * 2.7, -0.4 + t * 1.8
		local s = 1.15 - t * 0.55
		k.o(x, y, z, s, s * 0.95, s, if i % 2 == 0 then k.a else k.c)
		k.o(x, y, z, s * 1.05, s * 0.2, s * 1.05, k.d, 0, 0, 0, k.neon)
		if i % 3 == 1 then
			k.box(x, y - s * 0.75, z, 0.1, 0.55, 0.1, k.c)
		end
	end
	local h = R.head(k, 0, 2.35, -0.85, 1.45, { snout = "croc", face = { glow = k.d, lid = k.c, blush = false } })
	R.mane(k, h, { k.c, k.b }, 1.1, 12)
	k.chains(5, v(0.3, h.top - 0.1, -0.7), v(0.6, h.top + 0.6, -0.5), v(1.1, h.top + 0.8, -0.2), 0.2, 0.1, k.c)
	k.chains(5, v(0.42, h.y - 0.1, -1.9), v(1.3, h.y + 0.3, -2.1), v(1.7, h.y - 0.6, -1.7), 0.1, 0.07, k.b)
	for i = -1, 1 do
		k.box(i * 0.42, h.top + 0.36, -0.75, 0.42, 0.5, 0.05, k.b, 0, 0, -i * 24)
	end
end
L["Thousandfold Phoenix"] = function(k)
	k.box(0, 0.75, 0.3, 1.1, 1.1, 1.5, k.a, 0, 0, 45)
	k.box(0, 0.65, 0, 0.8, 0.8, 1.3, k.b, 0, 0, 45)
	k.wings(0.42, 0.95, 0.4, 8, 2.9, 0.55, 18, 112, { k.a, k.c, k.d, k.b }, { sweep = 22, taper = 0.5, shape = "Block", thick = 0.06, tip = k.b })
	k.wings(0.42, 0.95, 0.3, 5, 1.6, 0.46, 24, 96, { k.b, k.c }, { sweep = 22, taper = 0.6, shape = "Block", thick = 0.06 })
	k.fan(0, 0.45, 1, 7, 2.9, 0.42, 130, 230, { k.a, k.c, k.d }, { sweep = 0, shape = "Block", thick = 0.06, tip = k.c, tipMaterial = k.neon })
	k.chain(4, v(0, 1.2, -0.1), v(0, 1.8, -0.2), v(0, 2.1, -0.5), 0.6, 0.55, k.a)
	k.box(0, 2.35, -0.7, 0.85, 0.85, 0.85, k.a, 0, 0, 45)
	k.boxes(0.28, 2.42, -1.15, 0.2, 0.34, 0.08, k.d, 0, 0, 20, k.neon)
	sheet(k, 0, 2.25, -1.4, 0.34, 0.34, 0.62, k.c)
	k.fan(0, 2.85, -0.6, 5, 1.05, 0.24, -40, 40, { k.d, k.c, k.b }, { shape = "Block", thick = 0.05 })
	for i = 0, 9 do -- a flock of tiny cranes
		local t = i / 10 * math.pi * 2
		local x, y, z = math.cos(t) * 2.4, 0.2 + i * 0.3, 0.3 + math.sin(t) * 1.8
		local tone = ({ k.b, k.c, k.d })[i % 3 + 1]
		k.box(x - 0.13, y, z, 0.3, 0.05, 0.2, tone, 0, i * 36, 34)
		k.box(x + 0.13, y, z, 0.3, 0.05, 0.2, tone, 0, i * 36, -34)
	end
end

-- 29 Feast Street
L["Sushi Cat"] = function(k)
	k.o(0, -0.35, 0.4, 1.9, 1.2, 2.5, k.a)
	for i = 0, 7 do
		k.o(math.sin(i * 2.3) * 0.85, -0.45 + i % 3 * 0.24, 0.4 + math.cos(i * 1.7) * 1.05, 0.36, 0.26, 0.42, k.light(k.a, 0.5), 0, i * 40)
	end
	k.o(0, 0.35, 0.5, 1.95, 0.55, 2.7, k.b)
	for i = 0, 3 do
		k.box(0, 0.6 - (i - 1.5) ^ 2 * 0.03, -0.15 + i * 0.5, 1.5, 0.08, 0.13, k.light(k.b, 0.5), 0, 14)
	end
	k.box(0, 0, 0.75, 2, 1.4, 0.55, k.c)
	local h = R.head(k, 0, 0.75, -0.75, 1.5, { ears = "cat", inner = k.d, skin = k.a })
	k.o(0.2, h.top + 0.05, h.z, 0.55, 0.36, 0.5, rgb(120, 200, 80))
	k.chain(5, v(0, 0.1, 1.6), v(0, 0.3, 2.2), v(0.3, 1.1, 2), 0.34, 0.28, k.a)
	k.oo(0.5, -0.75, -0.75, 0.42, 0.36, 0.46, k.a)
end
L["Burger Bulldog"] = function(k)
	k.o(0, -0.35, 0.3, 2.4, 0.75, 2.2, k.a)
	k.o(0, -0.02, 0.3, 2.55, 0.46, 2.35, k.b)
	k.box(0, 0.2, 0.3, 1.9, 0.08, 1.9, rgb(255, 204, 60), 0, 20)
	k.ring(0, 0.3, 0.3, 1, 11, "flat", function(x, y, z, _, i)
		k.o(x, y + i % 2 * 0.08, z, 0.75, 0.2, 0.7, k.c)
	end)
	k.o(0, 0.42, 0.3, 2.2, 0.24, 2.05, k.d)
	k.o(0, 0.95, 0.35, 2.45, 1.4, 2.25, k.a)
	for i = 0, 8 do
		k.o(math.sin(i * 2.4) * 0.72, 1.5 - (i % 3) * 0.12, 0.45 + math.cos(i * 2.4) * 0.62, 0.15, 0.1, 0.24, rgb(255, 244, 214), 0, i * 40)
	end
	local h = R.head(k, 0, 0.95, -0.85, 1.45, { ears = "flop", ear = k.b, snout = "dog", pale = rgb(255, 238, 214), oval = 0.8 })
	k.oo(0.3, h.y - 0.36, h.front - 0.1, 0.55, 0.42, 0.42, rgb(255, 238, 214))
	k.oo(0.24, h.y - 0.36, h.front - 0.32, 0.14, 0.26, 0.12, k.white)
	k.legs(0.75, -0.3, 1, 0.42, 0.46, k.a)
end
L["Taco Turtle"] = function(k)
	k.o(0, -0.35, 0.4, 1.7, 0.75, 2.3, k.b)
	for side = -1, 1, 2 do -- the folded shell
		k.o(side * 0.5, 0.65, 0.5, 0.26, 2.1, 2.8, k.a, 0, 0, side * -16)
		for i = 0, 3 do
			k.o(side * 0.68, 0.4 + i % 2 * 0.62, -0.2 + i * 0.46, 0.13, 0.17, 0.2, k.dark(k.a, 0.2))
		end
	end
	for i = 0, 6 do
		k.o((i % 2 - 0.5) * 0.5, 1.45 - (i - 3) ^ 2 * 0.07, -0.45 + i * 0.32, 0.6, 0.5, 0.5, ({ k.b, k.c, k.d })[i % 3 + 1])
	end
	for i = 0, 3 do
		k.box((i % 2 - 0.5) * 0.4, 1.72 - (i - 1.5) ^ 2 * 0.1, 0 + i * 0.34, 0.09, 0.09, 0.5, rgb(255, 226, 110), 0, i * 60)
	end
	for _, z in { -0.4, 1.2 } do
		k.oo(0.75, -0.7, z, 0.5, 0.55, 0.55, k.b)
	end
	R.head(k, 0, 0.25, -1.15, 1.3, { skin = k.b, snout = "none" })
	k.o(0, 0.98, -1.05, 1.5, 0.15, 1.35, k.c)
	k.o(0, 1.15, -1.05, 0.8, 0.42, 0.75, k.c)
	k.o(0, 1.06, -1.05, 0.85, 0.13, 0.8, rgb(255, 214, 80))
end
L["Pizza Ray"] = function(k)
	k.wedge(0.75, 0.75, 0.3, 0.3, 1.5, 2.8, k.a, 0, 0, 90) -- two halves of one slice
	k.wedge(-0.75, 0.75, 0.3, 0.3, 1.5, 2.8, k.a, 0, 0, -90)
	k.o(0, 0.72, 1.7, 3.3, 0.62, 0.62, k.c)
	k.oo(1.45, 0.72, 1.65, 0.7, 0.6, 0.6, k.dark(k.c, 0.15))
	for i, p in { v(0.75, 0.95, 1.05), v(-0.8, 0.95, 0.95), v(0.05, 0.95, 0.55), v(-0.3, 0.95, 1.35) } do
		k.o(p.X, p.Y, p.Z, 0.62 - i * 0.03, 0.17, 0.62 - i * 0.03, k.b)
	end
	k.o(0.55, 0.95, 0.3, 0.42, 0.13, 0.24, k.d, 0, 30)
	k.o(-0.45, 0.95, 0.2, 0.42, 0.13, 0.24, k.d, 0, -40)
	local h = R.head(k, 0, 0.8, -0.55, 1.25, { skin = k.a, snout = "none", oval = 0.7 })
	k.oo(0.42, h.top + 0.02, h.z, 0.36, 0.36, 0.36, k.a)
	k.chain(6, v(0, 0.7, 1.9), v(0, 0.7, 2.8), v(0.5, 1.3, 3.2), 0.24, 0.1, k.c)
	for i, x in { -1.1, 0.3, 1.1 } do
		k.o(x, 0.3 - i % 2 * 0.15, 0.95, 0.2, 0.85, 0.2, k.light(k.a, 0.2))
	end
end
L["Noodle Dragon"] = function(k)
	k.o(0, -0.35, 0.5, 2.9, 1.3, 2.9, k.b) -- the bowl it lives in
	k.o(0, 0.1, 0.5, 2.95, 0.3, 2.95, k.c)
	k.o(0, 0.2, 0.5, 2.6, 0.3, 2.6, rgb(226, 150, 70))
	k.o(0, -0.92, 0.5, 1.5, 0.24, 1.5, k.c)
	for i = 0, 5 do
		k.hoop(math.sin(i * 1.3) * 0.62, 0.36, 0.5 + math.cos(i * 1.3) * 0.6, 0.46, 0.16, "flat", k.a, nil, nil, 9)
	end
	k.o(0.85, 0.45, 0.9, 0.75, 0.3, 0.62, k.white, 0, 0, 14)
	k.o(0.85, 0.58, 0.88, 0.36, 0.2, 0.36, rgb(255, 170, 50))
	k.oo(0.9, 0.55, -0.1, 0.2, 0.36, 0.2, k.d)
	for i = -1, 1 do
		k.chain(7, v(i * 0.24, 0.4, 0.8), v(i * 0.3 + 0.2, 1.9, 1.4), v(i * 0.24, 2.2, -0.1), 0.36, 0.36, if i == 0 then k.light(k.a, 0.3) else k.a)
	end
	local h = R.head(k, 0, 2.5, -0.55, 1.35, { snout = "dog", face = { iris = k.b } })
	k.chains(6, v(0.42, h.y - 0.15, h.front - 0.35), v(1.3, h.y + 0.1, h.front - 0.5), v(1.5, h.y - 0.9, h.front - 0.1), 0.13, 0.1, k.c)
	k.chains(5, v(0.3, h.top - 0.1, -0.5), v(0.75, h.top + 0.7, -0.4), v(0.5, h.top + 1, 0.1), 0.2, 0.13, k.b)
	for i = 0, 3 do
		k.o(0, h.top + 0.05 - i * 0.36, -0.3 + i * 0.22, 0.42, 0.36, 0.36, k.d)
	end
	k.box(-1.3, 0.95, 0.4, 0.1, 2.3, 0.1, rgb(150, 84, 50), 14, 0, 24, WOOD)
	k.box(-1.45, 0.95, 0.65, 0.1, 2.3, 0.1, rgb(150, 84, 50), 14, 0, 30, WOOD)
end
L["Hot Pot Octopus"] = function(k)
	for i = 0, 7 do
		local t = (i + 0.5) / 8 * math.pi * 2
		k.chain(
			5,
			v(math.cos(t) * 0.7, 0.75, 0.2 + math.sin(t) * 0.7),
			v(math.cos(t) * 1.9, 0.9, 0.2 + math.sin(t) * 1.7),
			v(math.cos(t) * 1.75, -0.8, 0.2 + math.sin(t) * 1.6),
			0.46,
			0.22,
			{ k.a, k.light(k.a, 0.15) }
		)
	end
	k.o(0, -0.05, 0.2, 2.2, 1.3, 2.2, k.c, 0, 0, 0, METAL)
	k.o(0, 0.45, 0.2, 2.3, 0.26, 2.3, k.dark(k.c), 0, 0, 0, METAL)
	k.oo(1.3, 0.15, 0.2, 0.42, 0.2, 0.62, k.d)
	k.o(0, 1.5, 0.2, 2, 1.9, 1.9, k.a)
	k.face(0, 1.45, 0.2, 2, 1.9, 1.9, { eye = 1.2 })
	k.o(0, 2.35, 0.25, 1.6, 0.3, 1.6, k.c, 0, 0, 0, METAL)
	k.o(0, 2.52, 0.25, 1.1, 0.3, 1.1, k.c, 0, 0, 0, METAL)
	k.o(0, 2.78, 0.25, 0.34, 0.34, 0.34, k.d)
	for i = -1, 1 do
		k.chain(3, v(i * 0.75, 2.8, 0.3), v(i * 0.75 + 0.2, 3.1, 0.3), v(i * 0.75, 3.4, 0.3), 0.2, 0.13, k.white)
	end
	R.flame(k, 0.42, -0.85, -0.85, 0.5, { rgb(255, 120, 40), rgb(255, 220, 90) })
	R.flame(k, -0.42, -0.85, -0.85, 0.5, { rgb(255, 120, 40), rgb(255, 220, 90) })
end
L["Bento Golem"] = function(k)
	k.box(0, 0.75, 0.2, 2.3, 1.7, 0.95, k.a)
	k.box(0, 0.75, -0.28, 2.1, 1.5, 0.08, rgb(214, 60, 60))
	k.box(0.08, 0.75, -0.34, 0.08, 1.5, 0.1, k.a)
	k.box(0.6, 0.75, -0.34, 1, 0.08, 0.1, k.a)
	k.o(-0.5, 0.8, -0.38, 0.95, 1.3, 0.34, k.c)
	k.o(-0.5, 0.8, -0.56, 0.3, 0.3, 0.13, rgb(226, 50, 60))
	k.o(0.36, 1.15, -0.4, 0.42, 0.42, 0.3, k.b)
	k.o(0.8, 1.15, -0.4, 0.42, 0.42, 0.3, k.b)
	k.o(0.4, 0.35, -0.4, 0.5, 0.42, 0.3, k.d)
	k.o(0.8, 0.35, -0.4, 0.36, 0.5, 0.3, rgb(255, 214, 80))
	k.boxes(1.5, 1.2, 0.15, 0.75, 0.75, 0.8, k.a)
	k.oo(1.6, 0.55, 0.05, 0.62, 0.95, 0.62, k.c)
	k.oo(1.6, 0.55, 0.05, 0.66, 0.36, 0.66, rgb(40, 70, 56))
	k.oo(1.62, -0.05, -0.1, 0.75, 0.75, 0.75, k.b)
	k.boxes(0.6, -0.5, 0.15, 0.8, 0.9, 0.85, k.a)
	k.o(0, 2.2, 0.05, 1.75, 1.35, 1.35, k.c)
	k.box(0, 1.78, -0.15, 0.95, 0.62, 1.15, rgb(40, 70, 56))
	k.face(0, 2.3, 0.05, 1.75, 1.35, 1.35, { eye = 1 })
	k.boxes(0.24, 3.15, 0.1, 0.1, 0.95, 0.1, rgb(150, 84, 50), 0, 0, -10, WOOD)
end
L["The Great Chef"] = function(k)
	local h = R.biped(k, {
		girth = 1.85,
		tall = 1.65,
		leg = 0.45,
		armw = 0.55,
		legw = 0.6,
		skin = k.a,
		suit = k.b,
		belly = k.b,
		legs = k.black,
		feet = k.d,
		hand = k.a,
		head = 1.5,
		snout = "none",
		arms = "up",
		face = { iris = k.c, lid = k.d },
	})
	for i = 0, 6 do -- the hat
		local t = i / 7 * math.pi * 2
		k.o(math.cos(t) * 0.5, h.top + 0.75, h.z + math.sin(t) * 0.5, 0.95, 0.85, 0.95, if i % 2 == 0 then k.b else rgb(236, 238, 246))
	end
	k.o(0, h.top + 0.2, h.z, 1.4, 0.75, 1.35, k.b)
	k.o(0, h.top + 0.02, h.z, 1.46, 0.17, 1.4, k.c)
	k.oo(0.34, h.y - 0.24, h.front - 0.05, 0.75, 0.24, 0.24, k.d, 0, 0, -14)
	k.oo(0.7, h.y - 0.1, h.front + 0.05, 0.24, 0.34, 0.2, k.d, 0, 0, -24)
	for i = 0, 2 do
		k.oo(0.3, 0.85 - i * 0.36, -0.72 + i * 0.02, 0.17, 0.17, 0.13, k.c)
	end
	k.o(0, 1.22, -0.35, 0.95, 0.3, 0.75, k.c)
	k.box(-1.75, 2.2, -0.45, 0.14, 1.2, 0.14, k.dark(k.d), 0, 0, 0, WOOD) -- a flaming pan and a cleaver
	k.o(-1.75, 2.9, -0.45, 1.5, 0.3, 1.5, k.black, 0, 0, 0, METAL)
	R.flame(k, -1.75, 3.2, -0.45, 0.95, { k.c, rgb(255, 160, 50), rgb(255, 230, 110) })
	k.box(1.75, 1.95, -0.45, 0.2, 0.75, 0.2, k.d, 0, 0, 0, WOOD)
	k.box(1.95, 2.75, -0.45, 0.85, 1.1, 0.1, rgb(226, 234, 246), 0, 0, 0, METAL)
	local dishes = { k.c, rgb(255, 214, 80), rgb(127, 214, 90), k.b, rgb(255, 140, 90), rgb(240, 200, 150) }
	k.ring(0, 0.1, 0.2, 2.3, 9, "flat", function(x, y, z, _, i)
		k.o(x, y + i % 2 * 0.3, z, 0.75, 0.14, 0.75, k.b)
		k.o(x, y + 0.2 + i % 2 * 0.3, z, 0.46, 0.36, 0.46, dishes[i % 6 + 1])
	end)
end

-- 30 Viking Fjord
L["Fjord Puffin"] = function(k)
	local h = R.bird(k, { size = 1.65, wing = { k.a, k.dark(k.a) }, legs = k.c, tail = 3, head = 1.4, snout = "none", face = { mouth = "none" } })
	k.o(0, h.y, h.front + 0.36, 1.15, 0.95, 0.85, k.b)
	k.face(0, h.y, h.front + 0.36, 1.15, 0.95, 0.85, { eye = 0.8, mouth = "none" })
	k.o(0, h.y - 0.12, h.front - 0.2, 0.36, 0.62, 0.62, k.c)
	k.o(0, h.y - 0.08, h.front - 0.05, 0.4, 0.6, 0.2, k.d)
	k.o(0, h.y - 0.1, h.front - 0.42, 0.28, 0.46, 0.3, rgb(255, 210, 90))
	k.o(0, h.top - 0.08, h.z, 1.2, 0.62, 1.15, rgb(150, 158, 172), 0, 0, 0, METAL)
	k.oo(0.62, h.top + 0.1, h.z, 0.26, 0.75, 0.26, rgb(255, 244, 220), 0, 0, -30)
end
L["Shield Boar"] = function(k)
	local h = R.beast(k, {
		girth = 1.65,
		len = 2,
		leg = 0.45,
		legw = 0.46,
		head = 1.55,
		reach = 0.25,
		ears = "cat",
		ear = k.a,
		inner = k.b,
		snout = "pig",
		pale = k.b,
		tail = "stub",
		face = { lid = k.dark(k.a, 0.4), blush = false },
	})
	k.chains(4, v(0.36, h.y - 0.42, h.front), v(0.62, h.y - 0.4, h.front - 0.3), v(0.55, h.y + 0.1, h.front - 0.36), 0.2, 0.1, k.white)
	for i = 0, 5 do
		k.o(0, 1.2 - (i - 2) ^ 2 * 0.03, -0.5 + i * 0.36, 0.3, 0.55, 0.36, k.dark(k.a, 0.45), 24)
	end
	for side = -1, 1, 2 do
		k.o(side * 0.92, 0.4, 0.55, 0.2, 1.35, 1.35, k.c)
		for i = 0, 3 do
			k.box(side * 1.02, 0.4, 0.55, 0.06, 1.3, 0.16, k.d, i * 45)
		end
		k.o(side * 1.02, 0.4, 0.55, 0.26, 0.42, 0.42, rgb(176, 184, 198), 0, 0, 0, METAL)
	end
end
L["Rune Raven"] = function(k)
	local h = R.bird(
		k,
		{ size = 1.5, spread = "open", span = 2.2, feathers = 7, wing = { k.a, k.b }, legs = k.b, tail = 5, tailLong = 1.1, head = 1.3, nose = k.b, pale = k.b, face = { glow = k.c, blush = false } }
	)
	k.oo(0.95, 1.75, 0.25, 0.13, 0.62, 0.1, k.c, 0, 0, -45, k.neon)
	k.oo(1.35, 1.35, 0.25, 0.13, 0.5, 0.1, k.c, 0, 0, -20, k.neon)
	k.box(0, h.body.y + 0.05, -0.72, 0.12, 0.62, 0.1, k.c, 0, 0, 0, k.neon)
	k.box(0.12, h.body.y + 0.2, -0.72, 0.12, 0.36, 0.1, k.c, 0, 0, 45, k.neon)
	k.box(0, h.y + 0.42, h.front + 0.1, 0.1, 0.3, 0.1, k.c, 0, 0, 0, k.neon)
	for i, p in { v(1.3, 0.05, -0.6), v(-1.35, 0.4, -0.55), v(0.95, 2.8, 0) } do
		k.o(p.X, p.Y, p.Z, 0.5, 0.62, 0.26, rgb(130, 138, 152), 0, 0, i * 14, STONE)
		k.box(p.X, p.Y, p.Z - 0.13, 0.08, 0.36, 0.06, k.d, 0, 0, i * 20, k.neon)
	end
end
L["Berserker Bear"] = function(k)
	local h = R.biped(k, {
		girth = 1.85,
		tall = 1.65,
		leg = 0.45,
		armw = 0.58,
		legw = 0.66,
		head = 1.6,
		ears = "round",
		inner = k.b,
		snout = "dog",
		arms = "up",
		face = { glow = k.d, lid = k.dark(k.a, 0.4), blush = false },
	})
	k.o(0, h.top - 0.1, h.z + 0.05, 1.45, 0.62, 1.4, k.c, 0, 0, 0, METAL)
	R.horns(k, h, "bull", rgb(255, 244, 220), 1.05)
	k.oo(0.2, h.y - 0.42, h.front - 0.25, 0.15, 0.3, 0.13, k.white)
	k.o(0, 1.05, 0.15, 2.05, 0.75, 1.65, k.b)
	k.o(0, -0.2, 0.13, 1.95, 0.36, 1.6, k.dark(k.a, 0.45))
	k.o(0, -0.2, -0.68, 0.5, 0.5, 0.17, k.gold, 0, 0, 0, METAL)
	k.boxes(0.45, h.y - 0.12, h.front + 0.02, 0.13, 0.5, 0.08, k.d, 0, 0, 14)
	R.axe(k, 1.85, 1.75, -0.45, 1.15, k.c)
	R.axe(k, -1.85, 1.75, -0.45, 1.15, k.c)
end
L["Valkyrie Lynx"] = function(k)
	local h = R.biped(k, { girth = 1.2, tall = 1.5, leg = 0.65, suit = k.c, belly = k.b, legs = k.b, feet = k.c, head = 1.5, ears = "cat", snout = "cat", arms = "hold", face = { iris = k.d } })
	k.oo(0.62, h.top + 0.62, h.z, 0.12, 0.42, 0.12, k.black, 0, 0, -16)
	k.o(0, h.top - 0.15, h.z + 0.03, 1.2, 0.42, 1.2, k.c, 0, 0, 0, METAL)
	k.wings(0.62, h.top - 0.05, h.z + 0.1, 4, 0.95, 0.24, 14, 66, { k.b, k.d }, { sweep = 24 })
	k.wings(0.42, 0.95, 0.5, 7, 2.3, 0.42, 26, 118, { k.b, k.light(k.d, 0.6) }, { sweep = 24, taper = 0.55 })
	k.o(0, 0.05, 0.13, 1.35, 0.55, 1.15, k.d)
	k.box(1, 1.25, -0.85, 0.14, 3.2, 0.14, rgb(130, 90, 56), 0, 0, 0, WOOD)
	k.box(1, 3.05, -0.85, 0.36, 0.36, 0.13, rgb(226, 234, 246), 0, 0, 45, METAL)
	R.shield(k, -0.95, 0.65, -1, 1.05, k.d, k.c)
	k.chains(5, v(0.62, h.y - 0.2, 0.1), v(0.85, h.y - 0.7, 0), v(0.6, h.y - 1.2, -0.3), 0.3, 0.2, k.a)
end
L["Fenrir"] = function(k)
	local h = R.beast(k, {
		girth = 1.75,
		len = 2.5,
		leg = 0.85,
		legw = 0.52,
		neck = 0.85,
		reach = 0.35,
		head = 1.75,
		ears = "cat",
		inner = k.c,
		snout = "dog",
		pale = k.b,
		tail = "bushy",
		tip = k.b,
		legs = k.c,
		face = { glow = k.d, lid = k.c, blush = false },
	})
	for i = 0, 10 do
		local t = math.rad(-120 + i * 24)
		k.o(math.sin(t) * 0.95, h.y - 0.1 + math.cos(t) * 0.85, h.z + 0.5, 0.55, 1.1, 0.5, if i % 2 == 0 then k.a else k.c, 0, 0, -math.deg(t))
	end
	for i = -2, 2 do
		k.o(i * 0.17, h.y - 0.58, h.front - 0.62 + math.abs(i) * 0.12, 0.14, 0.36, 0.14, k.white)
	end
	for i = 0, 3 do
		k.o(0, 1.35 - i * 0.06, 0 + i * 0.5, 0.42, 0.75, 0.55, k.b, 34)
		k.oo(0.88, 0.55, 0 + i * 0.42, 0.1, 0.5, 0.12, k.d, if i % 2 == 0 then 24 else -24, 0, 0, k.neon)
	end
	k.hoop(0, h.y - 0.75, h.z + 0.55, 0.72, 0.24, "flat", rgb(120, 126, 140), METAL, CFrame.Angles(-0.4, 0, 0), 12)
	for i = 0, 3 do -- the broken chain
		k.hoop(0.62 + i * 0.24, h.y - 1.05 - i * 0.36, h.z - 0.05, 0.16, 0.08, if i % 2 == 0 then "front" else "flat", rgb(150, 158, 172), METAL, nil, 7)
	end
	R.orbit(k, 1.8, 2.2, 7, 0.2, { k.d, k.b }, 0.5)
end
L["Jormungandr"] = function(k)
	for i = 0, 17 do -- round and round the world
		local t = i / 18 * math.pi * 2.1
		local r = 1.95
		k.o(math.cos(t) * r, 0.75 + math.sin(t) * r * 0.42, 0.6 + math.sin(t) * r * 0.8, 1.05 - i * 0.03, 0.95 - i * 0.03, 1.05 - i * 0.03, if i % 3 == 0 then k.d else k.a, 0, -math.deg(t))
		if i % 2 == 0 then
			k.o(math.cos(t) * r, 1.3 + math.sin(t) * r * 0.42, 0.6 + math.sin(t) * r * 0.8, 0.2, 0.55, 0.42, k.c, 0, -math.deg(t))
		end
	end
	k.o(0, 0.95, 0.55, 1.9, 1.9, 1.9, rgb(74, 150, 226))
	for i, p in { v(0.4, 0.42, -0.75), v(-0.5, 0, -0.75), v(0.3, -0.5, -0.7), v(-0.2, 0.8, -0.3) } do
		k.o(p.X, 0.95 + p.Y, 0.55 + p.Z, 0.75 - i * 0.07, 0.5, 0.36, rgb(110, 196, 110), 0, -p.X * 40)
	end
	k.chain(4, v(1.9, 0.9, 0.2), v(1.8, 1.9, -0.5), v(0.8, 2.6, -0.8), 1, 0.95, k.a)
	local h = R.head(k, 0.4, 2.85, -1.05, 1.5, { snout = "croc", face = { glow = k.c, lid = k.d, mouth = "none", blush = false } })
	k.chain(5, v(0.8, h.top - 0.1, -0.8), v(1.1, h.top + 0.6, -0.5), v(1.2, h.top + 0.7, 0.2), 0.26, 0.1, k.c)
	k.chain(5, v(0, h.top - 0.1, -0.8), v(-0.3, h.top + 0.6, -0.5), v(-0.4, h.top + 0.7, 0.2), 0.26, 0.1, k.c)
	k.chain(4, v(0.4, h.y - 0.25, h.front - 1.2), v(0.4, h.y - 0.25, h.front - 1.7), v(0.2, h.y - 0.6, h.front - 1.9), 0.13, 0.08, rgb(255, 80, 110))
end
L["Odin, Allfather"] = function(k)
	local h = R.biped(k, {
		girth = 1.65,
		tall = 1.75,
		leg = 0.55,
		armw = 0.52,
		legw = 0.55,
		skin = k.a,
		suit = k.c,
		belly = rgb(176, 184, 198),
		legs = k.c,
		feet = k.dark(k.c),
		hand = k.a,
		head = 1.5,
		headz = -0.1,
		snout = "none",
		arms = "hold",
		face = { glow = rgb(120, 230, 255), lid = k.b, mouth = "none", blush = false },
	})
	R.beard(k, h, k.b, 5)
	R.eyepatch(k, h, k.black)
	k.o(0, h.top - 0.08, h.z, 1.45, 0.62, 1.4, k.d, 0, 0, 0, METAL)
	k.box(0, h.top - 0.02, h.front + 0.12, 0.2, 0.75, 0.17, k.light(k.d), -10, 0, 0, METAL)
	k.wings(0.62, h.top - 0.05, h.z + 0.15, 5, 1.35, 0.3, 6, 62, { k.d, k.b }, { sweep = 24, taper = 0.7 })
	R.cape(k, 1.25, 2.3, 2.1, k.c, k.dark(k.c))
	k.ring(0, 1.3, 0.15, 0.95, 11, "flat", function(x, y, z)
		k.o(x, y, z, 0.62, 0.42, 0.55, rgb(150, 126, 104))
	end)
	k.box(1.25, 1.3, -0.95, 0.15, 3.6, 0.15, rgb(130, 90, 56), 0, 0, 0, WOOD)
	k.box(1.25, 3.4, -0.95, 0.46, 0.46, 0.14, rgb(110, 230, 255), 0, 0, 45, k.neon)
	k.box(1.25, 2.98, -0.95, 0.75, 0.13, 0.17, k.d, 0, 0, 0, METAL)
	for side = -1, 1, 2 do -- Thought and Memory
		local x, y = side * 1.75, 2.35
		k.o(x, y, 0.2, 0.55, 0.55, 0.85, k.black, 14)
		k.o(x, y + 0.36, -0.15, 0.42, 0.42, 0.42, k.black)
		k.o(x, y + 0.32, -0.42, 0.13, 0.13, 0.3, rgb(120, 126, 140))
		k.o(x + 0.1, y + 0.42, -0.33, 0.1, 0.1, 0.08, rgb(110, 230, 255), 0, 0, 0, k.neon)
		k.o(x + side * 0.42, y + 0.2, 0.36, 0.85, 0.14, 0.5, k.black, 0, 0, side * 34)
	end
	k.ring(0, 1.6, 0.95, 2, 9, "front", function(x, y, z, a, i)
		k.box(x, y, z, 0.42, 0.1, 0.08, rgb(110, 230, 255), 0, 0, a + 45 * (i % 2), k.neon)
	end)
end

-- 31 Golden Savanna
L["Meerkat Scout"] = function(k)
	local h = R.biped(
		k,
		{
			girth = 1.05,
			tall = 2,
			leg = 0.4,
			armw = 0.32,
			legw = 0.46,
			head = 1.35,
			ears = "round",
			ear = k.c,
			inner = k.b,
			snout = "dog",
			arms = "hold",
			tail = "long",
			tip = k.c,
			face = { patch = { k.c, 0.56, 0.66 } },
		}
	)
	k.o(0, h.top - 0.02, h.z, 1.5, 0.15, 1.5, k.d)
	k.o(0, h.top + 0.18, h.z, 1, 0.55, 1, k.d)
	k.boxes(0.17, 0.75, -0.85, 0.24, 0.24, 0.5, k.black)
	k.oo(0.17, 0.75, -1.12, 0.26, 0.26, 0.1, rgb(130, 220, 255), 0, 0, 0, k.neon)
end
L["Zebra Foal"] = function(k)
	local h = R.beast(
		k,
		{ girth = 1.2, len = 1.7, leg = 0.95, legw = 0.3, neck = 1.2, reach = 0.2, head = 1.25, ears = "cat", inner = k.c, snout = "dog", pale = k.b, nose = k.c, tail = "tuft", tip = k.b, hoof = k.b }
	)
	for i = 0, 4 do
		k.o(0, 0.62, -0.1 + i * 0.32, 1.24 - (i - 2) ^ 2 * 0.04, 1.18 - (i - 2) ^ 2 * 0.04, 0.12, k.b, 6)
		k.o(0, h.top - 0.02 - i * 0.26, h.z + 0.22 + i * 0.15, 0.26, 0.46, 0.4, if i % 2 == 0 then k.b else k.a)
	end
	for i = 0, 2 do
		k.oo(0.44, h.y + 0.36 - i * 0.24, h.z + 0.16, 0.42, 0.1, 0.46, k.b, 0, 0, 24)
	end
	for _, z in { 0, 1 } do
		k.oo(0.36, -0.2, z, 0.34, 0.1, 0.34, k.b)
		k.oo(0.36, -0.5, z, 0.34, 0.1, 0.34, k.b)
	end
	k.o(0, h.y - 0.55, h.z + 0.25, 0.75, 0.2, 0.75, k.d)
end
L["Tall Giraffe"] = function(k)
	local h = R.beast(
		k,
		{ girth = 1.15, len = 1.6, leg = 1.1, legw = 0.28, neck = 2.6, reach = 0.15, head = 1.15, ears = "leaf", ear = k.a, inner = k.b, snout = "dog", tail = "tuft", tip = k.d, hoof = k.d }
	)
	for i, p in { v(0.5, 0.95, 0.2), v(0.55, 0.6, 0.6), v(0.45, 0.95, 0.95), v(0.24, 1.9, 0.02), v(0.26, 2.5, -0.1), v(0.26, 1.5, 0.1) } do
		k.oo(p.X, p.Y, p.Z, 0.26, 0.42 - i * 0.02, 0.42 - i * 0.02, k.c)
	end
	k.boxes(0.24, h.top + 0.17, h.z, 0.12, 0.42, 0.12, k.a)
	k.oo(0.24, h.top + 0.42, h.z, 0.24, 0.24, 0.24, k.d)
	for i = 0, 5 do
		k.o(0, h.y - 0.1 - i * 0.36, h.z + 0.5 + i * 0.05, 0.16, 0.36, 0.26, k.c)
	end
	k.chain(3, v(0.1, h.y - 0.25, h.front - 0.35), v(0.5, h.y - 0.2, h.front - 0.6), v(0.8, h.y, h.front - 0.5), 0.1, 0.1, rgb(110, 170, 80))
	k.o(0.9, h.y + 0.08, h.front - 0.48, 0.42, 0.17, 0.24, rgb(110, 190, 80), 0, 0, 30)
end
L["Hippo Bather"] = function(k)
	k.o(0, -0.05, 0.6, 2.1, 1.7, 2.4, k.a)
	local h = R.head(k, 0, 0.75, -0.6, 1.65, { snout = "none", ears = "round", inner = k.b, face = { up = 0.2, mouth = "none" } })
	k.o(0, h.y - 0.36, h.front - 0.1, 1.7, 0.95, 1.05, k.a)
	k.o(0, h.y - 0.5, h.front - 0.16, 1.55, 0.6, 0.95, k.b)
	k.oo(0.36, h.y - 0.02, h.front - 0.42, 0.24, 0.2, 0.17, k.c)
	k.oo(0.42, h.y - 0.62, h.front - 0.6, 0.2, 0.3, 0.17, k.white)
	k.ring(0, -0.75, 0.5, 1.65, 11, "flat", function(x, y, z, _, i)
		k.o(x, y, z, 0.95, 0.55 + i % 2 * 0.14, 0.95, if i % 3 == 0 then k.d else k.light(k.d, 0.7), 0, 0, 0, GLASS, 0.1)
	end)
	k.o(0.1, h.top + 0.24, h.z, 0.75, 0.55, 0.95, rgb(255, 220, 60)) -- a rubber duck
	k.o(0.1, h.top + 0.62, h.z - 0.3, 0.5, 0.5, 0.5, rgb(255, 220, 60))
	k.o(0.1, h.top + 0.58, h.z - 0.6, 0.26, 0.13, 0.24, rgb(255, 140, 50))
	k.o(0.24, h.top + 0.7, h.z - 0.5, 0.1, 0.13, 0.08, k.black)
	k.o(-0.04, h.top + 0.7, h.z - 0.5, 0.1, 0.13, 0.08, k.black)
end
L["Cheetah Flash"] = function(k)
	local h = R.beast(k, {
		girth = 1.15,
		len = 2.2,
		leg = 0.85,
		legw = 0.34,
		neck = 0.75,
		reach = 0.35,
		head = 1.4,
		ears = "round",
		inner = k.c,
		snout = "cat",
		tail = "long",
		tip = k.c,
		face = { iris = k.d, lid = k.c, blush = false },
	})
	k.oo(0.2, h.y - 0.2, h.front + 0.06, 0.08, 0.5, 0.1, k.c, 0, 0, 10)
	for i = 0, 6 do
		k.oo(0.5, 0.75 - (i % 3) * 0.24, -0.1 + i * 0.24, 0.2, 0.2, 0.2, k.c)
	end
	R.goggles(k, h, k.d, k.black, 0.42)
	for i = 0, 3 do -- speed lines
		k.oo(0.75 + i % 2 * 0.2, 0.15 + i * 0.3, 2 + i % 2 * 0.36, 0.1, 0.1, 1.6 - i * 0.2, if i % 2 == 0 then k.d else k.a, 0, 0, 0, k.neon)
	end
	for _, z in { -0.25, 1.3 } do
		R.flame(k, 0.36, -0.85, z + 0.24, 0.4, { k.d, k.a })
		R.flame(k, -0.36, -0.85, z + 0.24, 0.4, { k.d, k.a })
	end
end
L["Ostrich Racer"] = function(k)
	local h = R.bird(
		k,
		{ size = 1.7, lift = 1.25, skin = k.a, pale = k.a, wing = { k.a, k.c }, legs = k.b, tail = 5, tailLong = 0.95, tailColor = { k.c, k.a }, head = 0.95, neck = 1.65, bend = 0.1, nose = k.d }
	)
	k.chain(6, v(0, 1.35, -0.25), v(0, 1.9, 0.2), v(0, h.y - 0.2, h.z + 0.05), 0.42, 0.46, k.b)
	k.o(0, h.y, h.z, h.w * 1.02, h.h * 1.02, h.d * 0.98, k.b)
	k.face(0, h.y, h.z, h.w * 1.02, h.h * 1.02, h.d * 0.98, { eye = 0.85, mouth = "none" })
	k.o(0, h.top + 0.02, h.z + 0.08, 1.05, 0.55, 1.05, k.d)
	k.box(0, h.top + 0.05, h.z + 0.05, 0.2, 0.6, 1.05, k.c)
	k.box(0, 0.85, -0.62, 0.75, 0.75, 0.1, k.c)
	k.box(-0.1, 0.85, -0.68, 0.12, 0.5, 0.06, k.d, 0, 0, 0)
	k.box(0.14, 0.85, -0.68, 0.3, 0.12, 0.06, k.d)
	for i = 0, 5 do
		k.oo(0.75, 1 - i % 3 * 0.24, 0.1 + i * 0.17, 0.5, 0.36, 0.5, if i % 2 == 0 then k.c else k.a)
	end
	k.o(0, h.y - 0.75, h.z + 0.06, 0.62, 0.24, 0.62, k.d)
end
L["Baobab Elephant"] = function(k)
	local h = R.beast(k, {
		girth = 1.95,
		len = 2.3,
		leg = 0.65,
		legw = 0.68,
		neck = 0.5,
		reach = 0.2,
		head = 1.7,
		snout = "none",
		tail = "tuft",
		tip = k.d,
		hoof = k.b,
		legs = k.c,
		face = { mouth = "none", iris = k.d },
	})
	k.oo(1.05, h.y, h.z + 0.24, 1.2, 1.5, 0.24, k.a, 0, -20, 10)
	k.chain(6, v(0, h.y - 0.2, h.front + 0.1), v(0, h.y - 1.4, h.front - 0.4), v(0, h.y - 1.1, h.front - 0.95), 0.55, 0.3, k.a)
	k.chains(4, v(0.36, h.y - 0.4, h.front + 0.1), v(0.5, h.y - 0.85, h.front - 0.3), v(0.42, h.y - 0.5, h.front - 0.85), 0.24, 0.12, k.white)
	k.chain(4, v(0, 1.2, 0.6), v(0.1, 1.9, 0.7), v(0, 2.6, 0.6), 1.1, 0.62, k.c, WOOD) -- a tree growing on its back
	for i = 0, 6 do
		local t = i / 7 * math.pi * 2
		k.chain(3, v(0, 2.5, 0.6), v(math.cos(t) * 0.6, 2.9, 0.6 + math.sin(t) * 0.6), v(math.cos(t) * 1.1, 3.1, 0.6 + math.sin(t) * 1.1), 0.3, 0.17, k.c)
		k.o(math.cos(t) * 1.25, 3.3, 0.6 + math.sin(t) * 1.25, 1.15, 0.62, 1.15, if i % 2 == 0 then k.d else k.light(k.d, 0.2))
	end
	k.o(0, 3.5, 0.6, 1.6, 0.75, 1.6, k.d)
	k.o(0.8, 3.7, 0.2, 0.34, 0.34, 0.5, rgb(255, 110, 80))
	k.o(0.8, 3.92, 0.02, 0.24, 0.24, 0.24, rgb(255, 110, 80))
end
L["Sun Lion"] = function(k)
	local h = R.beast(k, {
		girth = 1.5,
		len = 2.2,
		leg = 0.8,
		legw = 0.48,
		neck = 0.9,
		reach = 0.2,
		head = 1.7,
		ears = "round",
		snout = "dog",
		tail = "tuft",
		tip = k.c,
		face = { iris = k.c, lid = k.c, blush = false },
	})
	k.ring(0, h.y, h.z + 0.42, 1, 14, "front", function(x, y, z, a, i)
		k.o(x, y, z, 0.95, 0.55, 0.42, if i % 2 == 0 then k.c else k.a, 0, 0, a)
	end)
	k.ring(0, h.y, h.z + 0.55, 1.62, 12, "front", function(x, y, z, a, i)
		k.o(x, y, z, if i % 2 == 0 then 1.2 else 0.75, 0.3, 0.2, if i % 2 == 0 then k.d else k.c, 0, 0, a, k.neon)
	end)
	k.hoop(0, h.y, h.z + 0.6, 1.32, 0.13, "front", k.d, k.neon, nil, 18)
	k.crown(0, h.top + 0.1, h.z, 1, nil, k.c)
	k.o(0, h.y + 0.45, h.front + 0.17, 0.34, 0.34, 0.15, k.c, 0, 0, 0, k.neon)
	R.flame(k, 0.32, 1.1, 1.75, 0.75, { k.c, k.a, k.d })
	for _, z in { -0.15, 1.2 } do
		k.oo(0.46, -0.55, z, 0.6, 0.17, 0.6, k.d, 0, 0, 0, k.neon)
	end
end

-- 32 Void Abyss
L["Void Wisp"] = function(k)
	k.o(0, 0.8, 0, 1.9, 1.85, 1.8, k.a)
	k.o(0, 0.72, -0.05, 1.5, 1.4, 1.65, k.c)
	k.face(0, 0.75, -0.05, 1.5, 1.4, 1.65, { glow = k.b, eye = 1.1, mouth = "smile", blush = false })
	k.chain(6, v(0, 1.4, 0.1), v(0.1, 2.4, 0.2), v(0.7, 2.5, 0.1), 1.1, 0.2, { k.a, k.d })
	k.chain(5, v(0, 0.1, 0.3), v(0.1, -0.5, 0.7), v(-0.35, -0.9, 0.5), 1, 0.2, k.a)
	k.oo(1.05, 0.55, -0.2, 0.36, 0.36, 0.36, k.d, 0, 0, 0, k.neon)
	R.orbit(k, 0.7, 1.45, 5, 0.24, { k.d, k.b }, 0.4)
end
L["Shade Cat"] = function(k)
	local h = R.beast(k, { girth = 1.05, len = 1.6, leg = 0.55, head = 1.75, pale = k.a, ears = "cat", inner = k.c, snout = "none", tail = "none", face = { glow = k.c, eye = 1.3, blush = false } })
	k.chain(7, v(-0.2, 0.3, 1.2), v(-0.9, 0.6, 2), v(-0.7, 1.9, 1.5), 0.36, 0.2, { k.a, k.b })
	k.chain(7, v(0.2, 0.3, 1.2), v(0.9, 0.6, 2), v(0.7, 1.9, 1.5), 0.36, 0.2, { k.a, k.b })
	k.oo(0.7, 2, 1.45, 0.34, 0.34, 0.34, k.c, 0, 0, 0, k.neon)
	k.ring(0, -0.88, 0.4, 0.9, 7, "flat", function(x, y, z)
		k.o(x, y, z, 1, 0.24, 0.85, k.b, 0, 0, 0, GLASS, 0.35)
	end)
	for i = -1, 1 do
		k.oo(0.85, h.y - 0.2 + i * 0.13, h.front + 0.2, 0.75, 0.05, 0.05, k.d, 0, 14, i * 10)
	end
	k.o(0, h.y + 0.46, h.front + 0.16, 0.24, 0.34, 0.12, k.c, 0, 0, 0, k.neon)
end
L["Eye Bat"] = function(k)
	k.o(0, 0.9, 0, 2, 2, 1.9, k.a)
	k.o(0, 0.9, -0.36, 1.55, 1.55, 1.4, k.b)
	k.o(0, 0.9, -0.95, 0.95, 0.95, 0.36, k.c, 0, 0, 0, k.neon)
	k.o(0, 0.9, -1.1, 0.36, 0.75, 0.24, k.black)
	k.o(0.24, 1.15, -1.15, 0.24, 0.26, 0.12, k.white, 0, 0, 0, k.neon)
	k.o(0, 1.45, -0.55, 1.6, 0.62, 1.1, k.a, -14)
	for i = -1, 1 do
		k.box(i * 0.5, 0.75 + math.abs(i) * 0.24, -1, 0.42, 0.04, 0.04, k.c, 0, i * 24, i * 24)
	end
	k.batwings(0.75, 1.1, 0.3, 1.9, k.d, k.a, 14)
	k.ears(0.5, 2, 0, 0.8, k.a, k.c)
	k.oo(0.3, -0.2, 0, 0.17, 0.42, 0.17, k.d)
	k.oo(0.3, -0.42, -0.1, 0.36, 0.13, 0.36, k.d)
	k.chain(4, v(0, 0, 0.5), v(0, -0.6, 0.8), v(0.4, -0.8, 0.8), 0.3, 0.13, k.a)
end
L["Tentacle Horror"] = function(k)
	k.o(0, 1.35, 0.2, 2.2, 1.9, 2, k.a)
	for i = 0, 8 do
		local t = i / 9 * math.pi * 2
		k.chain(
			6,
			v(math.cos(t) * 0.7, 0.75, 0.2 + math.sin(t) * 0.6),
			v(math.cos(t) * 1.5, -0.7, 0.2 + math.sin(t) * 1.3),
			v(math.cos(t + 0.5) * 2, -0.6 + i % 3 * 0.5, 0.2 + math.sin(t + 0.5) * 1.7),
			0.55,
			0.17,
			{ k.a, k.b }
		)
	end
	for i, p in { v(0, 1.6, -0.95), v(0.62, 1.85, -0.7), v(-0.6, 1.9, -0.72), v(0.75, 1.25, -0.62), v(-0.72, 1.3, -0.65), v(0.1, 2.15, -0.45) } do
		local s = if i == 1 then 0.75 else 0.42
		k.o(p.X, p.Y, p.Z, s, s, 0.3, k.d, 0, 0, 0, k.neon)
		k.o(p.X, p.Y, p.Z - 0.13, s * 0.3, s * 0.75, 0.13, k.black)
	end
	k.o(0, 0.95, -0.72, 1.1, 0.5, 0.42, k.c)
	for i = -2, 2 do
		k.o(i * 0.2, 1.05, -0.92, 0.14, 0.26, 0.12, k.white)
		k.o((i + 0.5) * 0.19, 0.84, -0.92, 0.12, 0.22, 0.12, k.white)
	end
	k.chains(4, v(0.5, 2.1, 0.2), v(0.8, 2.9, 0.2), v(1.4, 2.8, 0), 0.36, 0.13, k.b)
end
L["Void Stalker"] = function(k)
	k.o(0, 0.9, 0.5, 1.1, 1, 2, k.a)
	for i = 0, 2 do -- long blade legs
		k.chains(5, v(0.42, 0.9, -0.1 + i * 0.6), v(1.7, 2.3, -0.5 + i * 0.95), v(1.75, -0.95, -0.9 + i * 1.25), 0.3, 0.12, { k.a, k.a, k.b })
	end
	k.chain(4, v(0, 1.1, -0.3), v(0, 1.6, -0.5), v(0, 1.7, -0.9), 0.62, 0.62, k.a)
	k.o(0, 1.8, -1.05, 1.05, 0.85, 1.6, k.a)
	for i = 0, 2 do
		k.oo(0.24 + i * 0.09, 2 - i * 0.17, -1.55 + i * 0.3, 0.24, 0.2, 0.24, k.d, 0, 0, 0, k.neon)
	end
	for i = -2, 2 do
		k.o(i * 0.15, 1.5, -1.65 + math.abs(i) * 0.1, 0.1, 0.36, 0.1, k.c, 0, 0, 0, k.neon)
	end
	k.chain(9, v(0, 0.95, 1.4), v(0, 1.7, 3), v(0, 3.4, 0.9), 0.46, 0.17, { k.a, k.b })
	k.o(0, 3.4, 0.6, 0.24, 0.3, 0.95, k.c, 14, 0, 0, k.neon)
	for i = 0, 3 do
		k.o(0, 1.45, 0 + i * 0.36, 0.17, 0.62 - i * 0.06, 0.24, k.c, 24, 0, 0, k.neon)
	end
	k.chains(3, v(0.36, 0.7, -0.4), v(0.75, 0.3, -0.8), v(0.5, 0.36, -1.3), 0.24, 0.1, k.b)
end
L["Soul Reaper"] = function(k)
	local h = R.spirit(k, { w = 1.55, skin = k.a, hand = k.d, head = 1.55, hem = 9, snout = "none", face = { eye = 0.01, blush = false, mouth = "none" } })
	k.o(0, h.y - 0.08, h.front + 0.36, 1.05, 1.05, 0.62, k.d)
	k.oo(0.24, h.y - 0.02, h.front + 0.03, 0.34, 0.42, 0.2, k.black)
	k.oo(0.24, h.y - 0.02, h.front - 0.05, 0.17, 0.2, 0.13, k.c, 0, 0, 0, k.neon)
	k.box(0, h.y - 0.24, h.front, 0.1, 0.15, 0.1, k.black)
	for i = -1, 1 do
		k.box(i * 0.15, h.y - 0.46, h.front + 0.08, 0.04, 0.17, 0.08, k.black)
	end
	k.o(0, h.top, h.z + 0.4, 1.05, 0.95, 1, k.a, -30)
	k.box(1.32, 1.25, -0.9, 0.14, 4, 0.14, k.b, 0, 0, -4, WOOD)
	k.chain(9, v(1.45, 3.1, -0.9), v(0.4, 4.1, -0.9), v(-0.75, 2.75, -0.9), 0.5, 0.12, k.c, k.neon)
	k.o(1.45, 3.15, -0.9, 0.42, 0.42, 0.42, k.b, 0, 0, 0, METAL)
	for i = 0, 3 do -- souls
		local t = i / 4 * math.pi * 2 + 0.5
		local x, y, z = math.cos(t) * 1.95, 0.6 + i * 0.55, 0.2 + math.sin(t) * 1.4
		k.o(x, y, z, 0.42, 0.46, 0.42, k.c, 0, 0, 0, k.neon, 0.15)
		k.chain(3, v(x, y - 0.1, z), v(x, y - 0.42, z + 0.1), v(x + 0.24, y - 0.62, z), 0.3, 0.1, k.c, k.neon)
		k.o(x - 0.08, y + 0.03, z - 0.2, 0.08, 0.13, 0.06, k.black)
		k.o(x + 0.08, y + 0.03, z - 0.2, 0.08, 0.13, 0.06, k.black)
	end
	k.hoop(0, 0.55, 0.2, 0.85, 0.13, "flat", k.b, METAL, CFrame.Angles(0.2, 0, 0.2), 12)
end
L["Black Hole"] = function(k)
	k.o(0, 1.2, 0, 2, 2, 2, k.a)
	k.o(0, 1.2, 0.1, 2.3, 2.3, 1.7, k.d, 0, 0, 0, k.neon, 0.35)
	k.face(0, 1.2, 0, 2, 2, 2, { glow = k.d, eye = 1.2, mouth = "smile", blush = false })
	for ring = 0, 2 do
		local r = 1.65 + ring * 0.42
		for i = 0, 17 do
			local t = i / 18 * math.pi * 2 + ring * 0.2
			local spin = CFrame.new(0, 1.2, 0) * CFrame.Angles(0.42, 0, 0.3) * CFrame.new(math.cos(t) * r, 0, math.sin(t) * r)
			local rx, ry, rz = (spin * CFrame.Angles(0, -t, 0)):ToEulerAnglesXYZ()
			k.o(spin.X, spin.Y, spin.Z, 0.36, 0.13, 0.95 - ring * 0.1, ({ k.d, k.b, k.c })[ring + 1], math.deg(rx), math.deg(ry), math.deg(rz), k.neon)
		end
	end
	k.chain(6, v(0, 2.2, 0), v(0.1, 3.4, 0), v(0.3, 4, 0), 0.5, 0.1, { k.c, k.d }, k.neon)
	k.chain(6, v(0, 0.2, 0), v(-0.1, -0.5, 0), v(-0.2, -0.95, 0), 0.5, 0.1, { k.c, k.d }, k.neon)
end
L["The Nameless"] = function(k)
	k.o(0, 1.3, 0.3, 2.1, 2.5, 1.6, k.a)
	k.ring(0, 0.2, 0.4, 0.8, 8, "flat", function(x, y, z, _, i)
		k.chain(6, v(x, y + 0.2, z), v(x * 2, -0.3, z * 1.8 - 0.3), v(x * 2.6, -0.8 + i % 3 * 0.42, z * 2.4 - 0.5), 0.62, 0.15, { k.a, k.b })
	end)
	k.o(0, 1.5, -0.42, 1.35, 0.75, 0.42, k.d) -- one great eye
	k.o(0, 1.5, -0.6, 0.62, 0.7, 0.24, k.c, 0, 0, 0, k.neon)
	k.o(0, 1.5, -0.72, 0.17, 0.62, 0.13, k.black)
	k.o(0, 1.92, -0.42, 1.5, 0.42, 0.5, k.a, 14)
	for i, p in { v(0.75, 2.2, -0.24), v(-0.75, 2.2, -0.24), v(0.62, 0.85, -0.42), v(-0.62, 0.85, -0.42), v(0, 0.55, -0.45) } do
		k.o(p.X, p.Y, p.Z, 0.42 - i * 0.03, 0.3, 0.24, k.d)
		k.o(p.X, p.Y, p.Z - 0.1, 0.17, 0.26, 0.13, k.b, 0, 0, 0, k.neon)
	end
	k.fan(0, 2.1, 0.3, 7, 1.7, 0.26, -75, 75, { k.a, k.b }, { tip = k.c, tipMaterial = k.neon })
	k.wings(0.75, 1.6, 0.75, 6, 2.6, 0.42, 24, 128, { k.a, k.b, k.c }, { sweep = 18, taper = 0.5 })
	k.hoop(0, 2.4, 0.9, 1.3, 0.13, "front", k.c, k.neon, nil, 16)
	R.orbit(k, 1.2, 2.5, 9, 0.24, { k.c, k.b, k.d }, 0.7)
end

-- 33 Chrono Ruins
L["Hourglass Hare"] = function(k)
	k.o(0, -0.8, 0.2, 1.9, 0.36, 1.9, k.c, 0, 0, 0, WOOD)
	k.o(0, -0.2, 0.2, 1.6, 1.2, 1.6, k.b, 0, 0, 0, GLASS, 0.35)
	k.o(0, -0.42, 0.2, 1.3, 0.62, 1.3, k.a)
	k.o(0, 0.75, 0.2, 1.6, 1.2, 1.6, k.b, 0, 0, 0, GLASS, 0.35)
	k.o(0, 0.6, 0.2, 1.1, 0.5, 1.1, k.a)
	k.o(0, 0.1, 0.2, 0.13, 0.75, 0.13, k.a)
	k.boxes(0.85, 0.3, 0.2, 0.15, 2.2, 0.15, k.c, 0, 0, 0, WOOD)
	k.o(0, 1.4, 0.2, 1.9, 0.36, 1.9, k.c, 0, 0, 0, WOOD)
	local h = R.head(k, 0, 2, 0, 1.45, { skin = k.a, ears = "long", inner = k.d, snout = "cat" })
	k.oo(0.62, 1.55, -0.62, 0.36, 0.3, 0.42, k.a)
	k.oo(0.62, -0.82, -0.62, 0.42, 0.3, 0.85, k.a)
	k.o(0, h.y - 0.62, h.front + 0.36, 0.3, 0.3, 0.2, k.d, 0, 0, 0, k.neon)
end
L["Sundial Snail"] = function(k)
	k.o(0, -0.7, 0.4, 1.2, 0.6, 3, k.b)
	k.chain(4, v(0, -0.5, -0.7), v(0, 0, -1.2), v(0, 0.6, -0.95), 0.85, 0.75, k.b)
	local h = R.head(k, 0, 0.9, -1, 1.2, { skin = k.b, snout = "none" })
	k.chains(3, v(0.24, h.top - 0.05, -1), v(0.36, h.top + 0.4, -1.1), v(0.5, h.top + 0.62, -1.1), 0.15, 0.13, k.b)
	k.oo(0.52, h.top + 0.72, -1.1, 0.26, 0.26, 0.26, k.d, 0, 0, 0, k.neon)
	k.o(0, 0.45, 0.75, 1.5, 1.7, 1.9, k.a, 0, 0, 0, STONE)
	k.o(0, 1.3, 0.75, 2.5, 0.3, 2.5, k.a, -14, 0, 0, STONE)
	k.o(0, 1.42, 0.72, 2.1, 0.2, 2.1, k.c, -14, 0, 0, STONE)
	for i = 0, 11 do
		local t = i / 12 * math.pi * 2
		k.box(math.cos(t) * 0.85, 1.53 + math.sin(t) * 0.2, 0.7 + math.sin(t) * 0.82, 0.24, 0.05, 0.1, if i % 3 == 0 then k.d else k.b, -14, -math.deg(t), 0, if i % 3 == 0 then k.neon else nil)
	end
	k.wedge(0, 1.95, 0.75, 0.13, 0.95, 1.1, k.d, 0, 0, 0, METAL)
	k.box(0.4, 1.58, 0.75, 0.75, 0.04, 0.17, k.black, -14, 24)
end
L["Paradox Cat"] = function(k)
	-- half the cat is here and half is a moment ahead
	for side = -1, 1, 2 do
		local tone, other = if side == 1 then k.a else k.b, if side == 1 then k.b else k.a
		local lift = side * 0.18
		k.o(side * 0.36, 0.1 + lift, 0.6, 0.85, 1.15, 1.7, tone)
		k.o(side * 0.42, -0.6, 0, 0.42, 0.85, 0.42, tone)
		k.o(side * 0.42, -0.6, 1.1, 0.42, 0.85, 0.42, tone)
		k.o(side * 0.42, 1.35 + lift, -0.3, 1, 1.5, 1.45, tone)
		k.o(side * 0.42, 1.42 + lift, -1, 0.42, 0.55, 0.24, other)
		k.o(side * 0.42, 1.42 + lift, -1.1, 0.24, 0.4, 0.13, if side == 1 then k.c else k.d, 0, 0, 0, k.neon)
		k.wedge(side * 0.55, 2.25 + lift, -0.25, 0.24, 0.75, 0.62, tone, 0, side * 90)
	end
	k.o(0, 1.15, -1.05, 0.4, 0.3, 0.24, k.a)
	k.o(0, 1.22, -1.17, 0.17, 0.13, 0.1, k.pink)
	k.box(0, 1.1, -0.1, 0.1, 2.7, 1.9, k.c, 0, 0, 0, k.neon)
	k.chain(6, v(0.1, 0.3, 1.4), v(0.4, 0.4, 2.2), v(0.6, 1.4, 2), 0.3, 0.24, { k.a, k.b })
	k.chain(6, v(-0.1, 0.3, 1.4), v(-0.4, 0.2, 2.2), v(-0.7, 1, 2.2), 0.3, 0.24, { k.b, k.a })
	R.gear(k, 0, 3, 0, 0.42, k.d, k.c)
end
L["Cuckoo Captain"] = function(k)
	k.box(0, 0.35, 0.35, 1.9, 1.9, 1.1, k.a, 0, 0, 0, WOOD)
	k.wedge(0, 1.65, 0.85, 2.3, 0.85, 1.05, k.c, 0, 180)
	k.wedge(0, 1.65, -0.15, 2.3, 0.85, 1.05, k.c)
	k.o(0, 0.15, -0.22, 1.35, 1.35, 0.17, k.b)
	k.hoop(0, 0.15, -0.28, 0.68, 0.13, "front", k.gold, METAL, nil, 12)
	k.box(0.1, 0.3, -0.36, 0.08, 0.42, 0.05, k.black, 0, 0, -24)
	k.box(0.15, 0.08, -0.36, 0.07, 0.36, 0.05, k.black, 0, 0, 65)
	k.box(0, 1.5, -0.7, 0.24, 0.17, 1.1, k.gold, 0, 0, 0, METAL)
	k.o(0, 1.95, -1.1, 0.95, 0.95, 1.2, k.d) -- the bird
	k.oo(0.5, 1.9, -0.95, 0.24, 0.55, 0.85, k.dark(k.d), -14)
	local h = R.head(k, 0, 2.6, -1.35, 1.05, { skin = k.d, snout = "beak", nose = k.gold })
	k.o(0, h.top + 0.05, h.z, 1.1, 0.3, 0.95, k.black)
	k.o(0, h.top + 0.24, h.z + 0.05, 0.75, 0.36, 0.7, k.black)
	k.o(0, h.top + 0.17, h.front + 0.03, 0.24, 0.24, 0.12, k.gold)
	for side = -1, 1, 2 do
		k.box(side * 0.55, -1, 0.1, 0.05, 0.95, 0.05, k.gold, 0, 0, 0, METAL)
		k.o(side * 0.55, -1.45 - side * 0.2, 0.1, 0.3, 0.62, 0.3, k.dark(k.a), 0, 0, 0, WOOD)
	end
	k.oo(0.95, 1.05, -0.15, 0.5, 0.24, 0.13, rgb(110, 170, 80), 0, 0, -30)
end
L["Time Thief"] = function(k)
	local h = R.biped(k, {
		girth = 1.25,
		tall = 1.4,
		leg = 0.5,
		suit = k.c,
		belly = k.dark(k.c, 0.1),
		legs = k.c,
		feet = k.black,
		head = 1.6,
		ears = "round",
		ear = k.a,
		inner = k.c,
		snout = "dog",
		arms = "hold",
		tail = "bushy",
		tip = k.c,
		skin = k.a,
		face = { iris = k.d },
	})
	k.box(0, h.y + 0.06, h.front + 0.17, 1.5, 0.5, 0.36, k.c)
	k.oo(0.36, h.y + 0.06, h.front - 0.03, 0.4, 0.36, 0.1, k.white)
	k.oo(0.36, h.y + 0.06, h.front - 0.09, 0.2, 0.3, 0.08, k.d, 0, 0, 0, k.neon)
	k.o(0, h.top - 0.1, h.z, 1.35, 0.55, 1.3, k.c)
	for i = 0, 2 do
		k.o(0, 0.15 - i * 0.26 + 0.35, 0.14, 1.28, 0.13, 1.05, k.b)
	end
	k.o(1.15, 0.55, 0.95, 1.5, 1.6, 1.35, rgb(160, 126, 90)) -- the swag
	k.o(1.15, 1.45, 0.75, 0.42, 0.5, 0.42, rgb(160, 126, 90))
	for i, p in { v(0.75, 1.3, 0.5), v(1.65, 1.2, 0.6) } do
		k.o(p.X, p.Y, p.Z, 0.62, 0.62, 0.2, k.gold, 0, i * 30, 0, METAL)
		k.o(p.X, p.Y, p.Z - 0.08, 0.46, 0.46, 0.15, k.white, 0, i * 30)
	end
	k.o(-0.75, 0.62, -0.95, 0.62, 0.62, 0.2, k.gold, 0, 0, 0, METAL)
	k.o(-0.75, 0.62, -1.03, 0.46, 0.46, 0.13, k.white)
	k.box(-0.7, 0.7, -1.11, 0.05, 0.2, 0.04, k.black, 0, 0, -24)
	k.chain(5, v(-0.75, 0.3, -0.95), v(-0.6, -0.2, -0.95), v(-0.2, 0.1, -0.62), 0.1, 0.1, k.gold, METAL)
end
L["Epoch Mammoth"] = function(k)
	local h = R.beast(k, {
		girth = 2,
		len = 2.4,
		leg = 0.7,
		legw = 0.7,
		neck = 0.6,
		reach = 0.25,
		head = 1.75,
		skin = k.a,
		snout = "none",
		tail = "tuft",
		tip = k.dark(k.a),
		hoof = k.b,
		face = { glow = k.d, mouth = "none", blush = false },
	})
	k.oo(0.95, h.y + 0.05, h.z + 0.24, 0.75, 0.95, 0.24, k.a, 0, -20, 14)
	k.o(0, h.top + 0.05, h.z + 0.1, 1.15, 0.75, 1.15, k.dark(k.a))
	k.chain(6, v(0, h.y - 0.2, h.front + 0.1), v(0, h.y - 1.4, h.front - 0.4), v(0, h.y - 1.2, h.front - 1), 0.62, 0.3, k.a)
	k.chains(8, v(0.42, h.y - 0.42, h.front + 0.1), v(1.3, h.y - 1.6, h.front - 0.8), v(0.5, h.y + 0.1, h.front - 1.7), 0.36, 0.13, k.b)
	for i = -3, 3 do
		k.oo(0.85, 0.05 - math.abs(i) % 2 * 0.17, 0.55 + i * 0.3, 0.42, 1, 0.42, if i % 2 == 0 then k.dark(k.a, 0.2) else k.a)
	end
	k.o(0, 1.75, 0.6, 1.9, 1.9, 0.42, k.c, 0, 0, 0, METAL) -- a clock on its back
	k.o(0, 1.75, 0.4, 1.6, 1.6, 0.26, k.white)
	for i = 0, 3 do
		k.box(math.sin(i * math.pi / 2) * 0.62, 1.75 + math.cos(i * math.pi / 2) * 0.62, 0.26, 0.12, 0.2, 0.06, k.black, 0, 0, i * 90)
	end
	k.box(0.15, 2, 0.24, 0.1, 0.62, 0.05, k.d, 0, 0, -30, k.neon)
	k.box(-0.15, 1.72, 0.24, 0.08, 0.42, 0.05, k.d, 0, 0, 80, k.neon)
end
L["Ouroboros"] = function(k)
	for i = 0, 21 do
		local t = math.rad(70 + i * 15)
		local s = 0.98 - i * 0.03
		k.o(math.cos(t) * 1.65, 1.35 + math.sin(t) * 1.65, 0.2, s, s * 1.15, s, ({ k.a, k.a, k.c })[i % 3 + 1], 0, 0, math.deg(t))
		if i % 2 == 0 then
			k.o(math.cos(t) * 2.15, 1.35 + math.sin(t) * 2.15, 0.2, 0.55, 0.3, 0.2, k.d, 0, 0, math.deg(t) + 14)
		end
		if i % 3 == 0 then
			k.o(math.cos(t) * 1.25, 1.35 + math.sin(t) * 1.25, 0.05, 0.5, 0.62, 0.62, k.b, 0, 0, math.deg(t))
		end
	end
	local h = R.head(k, 1.15, 2.75, -0.05, 1.3, { snout = "croc", face = { glow = k.d, lid = k.c, blush = false } })
	k.chain(4, v(1.5, h.top - 0.1, 0), v(1.8, h.top + 0.4, 0.2), v(2, h.top + 0.6, 0.5), 0.24, 0.1, k.b)
	k.chain(4, v(0.8, h.top - 0.1, 0), v(0.7, h.top + 0.5, 0.2), v(0.8, h.top + 0.7, 0.5), 0.24, 0.1, k.b)
	k.o(0, 1.35, 0.2, 0.95, 0.95, 0.95, rgb(92, 224, 216), 0, 0, 0, k.neon, 0.1) -- eternity in the middle
	R.gear(k, 0, 1.35, 0.2, 0.85, k.b)
	k.box(0, 1.35, -0.36, 0.1, 0.85, 0.08, k.b, 0, 0, -30, METAL)
	k.box(0, 1.35, -0.36, 0.08, 0.6, 0.08, k.b, 0, 0, 60, METAL)
end
L["Father Time"] = function(k)
	local h = R.spirit(k, { w = 1.65, skin = k.c, hand = k.a, head = 1.45, hem = 8, snout = "none", face = { eye = 0.01, blush = false, mouth = "none" } })
	k.o(0, h.y, h.front + 0.4, 1.2, 1.15, 0.75, k.a)
	k.face(0, h.y, h.front + 0.4, 1.2, 1.15, 0.75, { iris = rgb(92, 224, 216), lid = k.b, mouth = "none" })
	k.o(0, h.top, h.z + 0.3, 1.1, 0.8, 1, k.c, -30)
	R.beard(k, { x = 0, y = h.y, z = h.z, w = h.w * 0.95, h = h.h, front = h.front }, k.b, 7)
	k.ring(0, 1.75, 1, 1.95, 12, "front", function(x, y, z, a, i) -- the great clock
		k.box(x, y, z, 0.55, if i % 3 == 0 then 0.24 else 0.12, 0.13, if i % 3 == 0 then k.d else k.b, 0, 0, a, if i % 3 == 0 then k.neon else nil)
	end)
	k.hoop(0, 1.75, 1.05, 2.3, 0.24, "front", k.d, METAL, nil, 20)
	k.box(0.5, 2.55, 1.02, 0.17, 1.9, 0.1, k.d, 0, 0, -32, METAL)
	k.box(-0.75, 1.95, 1.02, 0.17, 1.4, 0.1, k.d, 0, 0, 74, METAL)
	R.staff(k, 1.4, 0.55, -0.95, 3, nil, rgb(92, 224, 216))
	k.o(-1.35, 1.25, -0.95, 0.75, 0.62, 0.75, k.white, 0, 0, 0, GLASS, 0.4) -- an hourglass in the other hand
	k.o(-1.35, 0.72, -0.95, 0.75, 0.62, 0.75, k.white, 0, 0, 0, GLASS, 0.4)
	k.o(-1.35, 0.6, -0.95, 0.55, 0.36, 0.55, k.d, 0, 0, 0, k.neon)
	k.o(-1.35, 1.58, -0.95, 0.85, 0.15, 0.85, k.d, 0, 0, 0, METAL)
	k.o(-1.35, 0.4, -0.95, 0.85, 0.15, 0.85, k.d, 0, 0, 0, METAL)
	R.orbit(k, 0.3, 2.1, 8, 0.2, { k.d, rgb(92, 224, 216) }, 0.5)
end

-- 34 Heavenly Gates
L["Cherub Chick"] = function(k)
	k.o(0, 0.3, 0.1, 1.95, 1.9, 1.85, k.a)
	k.o(0, 0.05, -0.1, 1.5, 1.3, 1.6, k.b)
	k.face(0, 0.5, 0.1, 1.95, 1.8, 1.85, { eye = 1.2, mouth = "none" })
	k.o(0, 0.35, -0.92, 0.36, 0.26, 0.36, k.d)
	k.wings(0.8, 0.5, 0.5, 4, 1.05, 0.36, 30, 110, { k.b, k.light(k.c, 0.5) }, { sweep = 20, taper = 0.7 })
	k.hoop(0, 1.65, 0.1, 0.55, 0.13, "flat", k.d, k.neon, CFrame.Angles(0.15, 0, 0.1), 14)
	k.oo(0.36, -0.85, -0.05, 0.42, 0.24, 0.62, k.d)
	k.hoop(-1, 0.25, -0.75, 0.55, 0.1, "front", rgb(170, 110, 60), WOOD, nil, 10) -- a tiny bow
	k.box(-0.95, 0.25, -0.95, 0.07, 0.07, 1.2, k.d)
	k.o(-1.05, 0.3, -1.6, 0.24, 0.3, 0.17, k.c, 0, 0, 24)
	k.o(-0.87, 0.3, -1.6, 0.24, 0.3, 0.17, k.c, 0, 0, -24)
end
L["Cloud Ram"] = function(k)
	k.legs(0.46, 0, 1.05, 0.5, 0.3, k.c, k.dark(k.c))
	for i, p in { v(0, 0.4, 0.5), v(0.7, 0.35, 0.1), v(-0.7, 0.35, 0.1), v(0.65, 0.4, 1), v(-0.65, 0.4, 1), v(0, 0.95, 0.35), v(0.1, 0.8, 1), v(0, 0.3, 1.45), v(0.95, 0.2, 0.6), v(-0.95, 0.2, 0.6) } do
		k.o(p.X, p.Y, p.Z, 1.3 - i * 0.03, 1.05, 1.2, if i % 3 == 0 then k.b else k.a)
	end
	local h = R.head(k, 0, 0.95, -0.75, 1.35, { skin = k.light(k.d, 0.6), snout = "cat", pale = k.white, face = { iris = k.d } })
	R.horns(k, h, "ram", k.c, 1.15)
	for i = -1, 1 do
		k.o(i * 0.36, h.top + 0.02, h.z + 0.1, 0.62, 0.5, 0.62, k.a)
	end
	R.halo(k, h, k.c, 0.75)
	for i = -1, 1 do
		k.o(i * 0.5, -0.75 - math.abs(i) * 0.1, 0.5, 0.13, 0.42, 0.13, k.d, 0, 0, 14, k.neon)
	end
end
L["Harp Dove"] = function(k)
	local h = R.bird(k, { size = 1.4, spread = "open", span = 1.9, feathers = 7, wing = { k.a, k.b }, legs = k.d, tail = 5, tailLong = 1.1, tailColor = { k.a, k.b }, head = 1.2, nose = k.d })
	k.chain(6, v(1, -0.8, -0.75), v(1.9, 0.6, -0.75), v(1.5, 1.6, -0.75), 0.24, 0.24, k.c, METAL)
	k.chain(5, v(1, -0.8, -0.75), v(0.6, 0.4, -0.75), v(0.75, 1.3, -0.75), 0.24, 0.2, k.c, METAL)
	k.chain(5, v(0.75, 1.3, -0.75), v(1.1, 1, -0.75), v(1.5, 1.6, -0.75), 0.24, 0.24, k.c, METAL)
	for i = 0, 4 do
		k.box(0.88 + i * 0.15, 0.4 + i * 0.05, -0.75, 0.03, 1.4 - math.abs(i - 1.5) * 0.24, 0.03, rgb(170, 230, 255), 0, 0, 0, k.neon)
	end
	R.halo(k, h, k.c, 0.36)
	R.note(k, -1.1, 0.3, -0.7, 0.7, k.c)
	k.o(0, h.y - 0.5, h.front + 0.36, 0.3, 0.3, 0.2, k.c, 0, 0, 0, METAL)
end
L["Halo Husky"] = function(k)
	local h = R.beast(
		k,
		{ girth = 1.45, len = 1.8, leg = 0.65, legw = 0.42, head = 1.7, ears = "cat", ear = k.c, inner = k.b, snout = "dog", tail = "curl", hoof = k.b, face = { iris = rgb(110, 200, 255) } }
	)
	k.o(0, h.y + 0.3, h.z + 0.08, h.w * 0.98, h.h * 0.75, h.d * 0.98, k.c)
	k.oo(0.3, h.y + 0.42, h.front + 0.12, 0.34, 0.2, 0.15, k.b, 0, 0, 14)
	k.o(0, h.y + 0.35, h.front + 0.02, 0.17, 0.62, 0.17, k.b)
	R.halo(k, h, k.d, 0.62, 1.2)
	k.wings(0.6, 0.85, 0.6, 5, 1.35, 0.36, 30, 105, { k.b, k.a }, { sweep = 28, taper = 0.65 })
	k.o(0, 0.95, 0.6, 0.95, 0.36, 1.6, k.c)
	k.o(0, h.y - 0.75, h.z + 0.1, 1.1, 0.24, 1.05, k.d, 0, 0, 0, METAL)
	R.star(k, 0, h.y - 0.95, h.front + 0.3, 0.42, k.d)
end
L["Bell Angel"] = function(k)
	for i = 0, 4 do -- the bell is its dress
		local w = ({ 2.5, 2.15, 1.8, 1.55, 1.2 })[i + 1]
		k.o(0, -0.4 + i * 0.36, 0.2, w, 0.75, w, if i == 0 then k.c else k.a, 0, 0, 0, METAL)
	end
	k.o(0, -0.85, 0.2, 0.55, 0.55, 0.55, k.c, 0, 0, 0, METAL)
	k.o(0, 0.35, 0.2, 1.9, 0.15, 1.9, k.b)
	local h = R.head(k, 0, 1.85, 0, 1.45, { skin = k.b, snout = "none", face = { sleepy = k.b } })
	k.oo(0.62, h.y + 0.1, h.z + 0.15, 0.6, 0.95, 0.75, k.a)
	k.o(0, h.top - 0.12, h.z + 0.15, 1.35, 0.6, 1.25, k.a)
	R.halo(k, h, k.d, 0.55, 1.15)
	k.wings(0.5, 1.15, 0.65, 7, 2.1, 0.42, 26, 118, { k.d, k.b }, { sweep = 22, taper = 0.55 })
	k.chains(3, v(0.55, 1.15, 0), v(0.95, 0.9, -0.3), v(0.36, 0.95, -0.85), 0.3, 0.24, k.b)
	k.o(0, 0.98, -0.92, 0.42, 0.42, 0.34, k.a, 0, 0, 0, METAL)
end
L["Archangel Lion"] = function(k)
	local h = R.beast(k, {
		girth = 1.5,
		len = 2.1,
		leg = 0.8,
		legw = 0.48,
		neck = 0.85,
		reach = 0.15,
		head = 1.6,
		ears = "round",
		inner = k.c,
		snout = "dog",
		pale = k.b,
		tail = "tuft",
		tip = k.c,
		face = { iris = k.d, lid = k.c, blush = false },
	})
	R.mane(k, h, { k.c, k.b, k.light(k.c) }, 1.2, 15)
	k.wings(0.55, 1.05, 0.5, 8, 2.8, 0.46, 14, 104, { k.b, k.a }, { sweep = 22, taper = 0.55 })
	k.wings(0.55, 0.85, 0.62, 5, 2, 0.42, 70, 140, { k.b, k.light(k.d, 0.5) }, { sweep = 26, taper = 0.7 })
	R.halo(k, h, k.c, 0.7, 1.35)
	k.o(0, 0.5, -0.32, 1.2, 1, 0.55, k.c, 0, 0, 0, METAL)
	k.o(0, 0.55, -0.6, 0.36, 0.36, 0.2, k.d, 0, 0, 0, k.neon)
	k.box(0, 3.85, 0.5, 0.24, 2, 0.13, k.d, 0, 0, 0, k.neon)
	k.box(0, 2.85, 0.5, 0.85, 0.17, 0.24, k.c, 0, 0, 0, METAL)
	k.box(0, 2.55, 0.5, 0.17, 0.5, 0.17, k.c, 0, 0, 0, METAL)
end
L["Gatekeeper"] = function(k)
	for side = -1, 1, 2 do -- a living gate
		k.box(side * 1.35, 1, 0.3, 0.75, 3.7, 0.75, k.a, 0, 0, 0, Enum.Material.Marble)
		k.box(side * 1.35, -0.75, 0.3, 1, 0.36, 1, k.c, 0, 0, 0, Enum.Material.Marble)
		k.box(side * 1.35, 2.85, 0.3, 1, 0.3, 1, k.b, 0, 0, 0, METAL)
		k.o(side * 1.35, 3.25, 0.3, 0.55, 0.62, 0.55, k.d, 0, 0, 0, k.neon)
		for i = 0, 2 do
			k.box(side * (0.24 + i * 0.3), 0.55 - i * 0.05, 0.3, 0.1, 2.6 - i * 0.24, 0.1, k.b, 0, 0, 0, METAL)
			k.o(side * (0.24 + i * 0.3), 1.95 - i * 0.17, 0.3, 0.17, 0.36, 0.17, k.b, 0, 0, 0, METAL)
		end
	end
	k.box(0, 0, 0.3, 1.95, 0.13, 0.13, k.b, 0, 0, 0, METAL)
	k.box(0, 1.2, 0.3, 1.95, 0.13, 0.13, k.b, 0, 0, 0, METAL)
	for i = 0, 8 do
		local t = math.rad(i * 22.5)
		k.box(math.cos(t) * 1.35, 3 + math.sin(t) * 1.05, 0.3, 0.55, 0.42, 0.62, if i % 2 == 0 then k.a else k.b, 0, 0, math.deg(t), Enum.Material.Marble)
	end
	k.o(0, 3.05, 0.1, 1.5, 1.4, 0.85, k.a)
	k.face(0, 3.05, 0.1, 1.5, 1.4, 0.85, { glow = k.d, lid = k.b, mouth = "none", blush = false })
	k.o(0, 0.62, 0.05, 0.75, 0.75, 0.26, k.b, 0, 0, 0, METAL)
	k.o(0, 0.7, -0.1, 0.2, 0.2, 0.1, k.black)
	k.box(0, 0.55, -0.1, 0.1, 0.26, 0.1, k.black)
	k.wings(1.7, 1.9, 0.5, 6, 2, 0.46, 24, 112, { k.white, k.light(k.d, 0.6) }, { sweep = 14, taper = 0.6 })
	R.halo(k, { x = 0, z = 0.3, w = 1.7, top = 4.05 }, k.b, 0.55, 1.2)
end
L["Morning Star"] = function(k)
	k.o(0, 1.5, 0.2, 1.75, 1.75, 1.6, k.a)
	k.face(0, 1.5, 0.2, 1.75, 1.75, 1.6, { iris = k.b, sleepy = k.a, eye = 1.05 })
	for i = 0, 7 do -- eight points of light
		local t = i / 8 * math.pi * 2
		local long = if i % 2 == 0 then 2.6 else 1.5
		k.o(math.sin(t) * (0.7 + long * 0.36), 1.5 + math.cos(t) * (0.7 + long * 0.36), 0.36, 0.55, long, 0.36, if i % 2 == 0 then k.b else k.c, 0, 0, -math.deg(t), k.neon)
	end
	k.wings(0.75, 1.4, 0.75, 7, 2.9, 0.5, 20, 84, { k.white, k.c, k.d }, { sweep = 18, taper = 0.7 })
	k.wings(0.75, 1.3, 0.85, 6, 2.5, 0.5, 92, 158, { k.d, k.white, k.c }, { sweep = 18, taper = 0.75 })
	k.hoop(0, 1.5, 0.95, 2.1, 0.15, "front", k.b, k.neon, nil, 22)
	k.hoop(0, 1.5, 0.2, 1.65, 0.1, "flat", k.d, k.neon, CFrame.Angles(0.42, 0, 0.3), 18)
	k.crown(0, 2.45, 0.1, 0.95, nil, k.c)
	k.oo(0.95, 0.9, -0.42, 0.36, 0.36, 0.36, k.a)
	R.orbit(k, 0.6, 2.5, 9, 0.22, { k.b, k.c, k.d }, 0.7)
end

-- 35 Glitch Zone. Hard edges, wrong colours, pieces out of place.
L["Missing Texture"] = function(k)
	for x = 0, 2 do -- the famous chequered cube
		for y = 0, 2 do
			local tone = if (x + y) % 2 == 0 then k.a else k.b
			k.box(-0.65 + x * 0.65, -0.35 + y * 0.65, -0.95, 0.65, 0.65, 0.06, tone)
			k.box(0.95, -0.35 + y * 0.65, -0.65 + x * 0.65, 0.06, 0.65, 0.65, if tone == k.a then k.b else k.a)
			k.box(-0.65 + x * 0.65, 1.25, -0.65 + y * 0.65, 0.65, 0.06, 0.65, if tone == k.a then k.b else k.a)
		end
	end
	k.box(0, 0.3, 0, 1.88, 1.88, 1.88, k.b)
	k.boxes(0.42, 0.55, -1.02, 0.42, 0.5, 0.08, k.white)
	k.boxes(0.42, 0.5, -1.08, 0.2, 0.3, 0.06, k.black)
	k.box(0, -0.02, -1.02, 0.55, 0.13, 0.08, k.white)
	k.boxes(0.55, -0.82, -0.1, 0.42, 0.36, 0.62, k.a)
	k.box(1.35, 1.65, -0.3, 0.3, 0.3, 0.3, k.a)
	k.box(-1.4, 1.1, 0.2, 0.24, 0.24, 0.24, k.d, 0, 0, 0, k.neon)
end
L["Pixel Slime"] = function(k)
	local rows = { { 2.4, 0 }, { 2.4, 0.4 }, { 2, 0.8 }, { 1.6, 1.2 }, { 0.8, 1.6 } }
	for i, row in rows do
		k.box(0, -0.8 + row[2], 0.1, row[1], 0.4, row[1], if i == 1 then k.c else k.a, 0, 0, 0, GLASS, 0.08)
	end
	k.box(0, 0, 0.1, 1.2, 1.2, 1.2, k.c)
	k.box(-0.6, 0.2, -0.95, 0.2, 0.4, 0.1, k.b, 0, 0, 0, k.neon)
	k.boxes(0.4, 0, -1.1, 0.4, 0.4, 0.1, k.d)
	k.boxes(0.5, 0.1, -1.15, 0.2, 0.2, 0.1, k.white)
	k.box(0, -0.4, -1.12, 0.4, 0.2, 0.1, k.d)
	k.boxes(0.75, -0.3, -1.12, 0.2, 0.13, 0.08, k.pink)
	for i, p in { v(1.6, -0.8, -0.4), v(-1.6, -0.8, 0.2), v(0.8, 1.5, 0.2), v(-0.6, 1.9, 0) } do
		k.box(p.X, p.Y, p.Z, 0.4 - i % 2 * 0.1, 0.4 - i % 2 * 0.1, 0.4 - i % 2 * 0.1, k.a)
	end
end
L["Software Bug"] = function(k)
	k.box(0, 0.1, 0.6, 1.6, 0.8, 1.9, k.a)
	k.box(0, 0.55, 0.6, 1.2, 0.3, 1.5, k.a)
	k.box(0, 0.45, 0.6, 0.1, 0.62, 1.95, k.b)
	for i, p in { v(0.45, 0.72, 0.2), v(0.45, 0.72, 0.9), v(0.62, 0.55, 0.55) } do
		k.boxes(p.X, p.Y, p.Z, 0.34, 0.1, 0.34, if i % 2 == 0 then k.b else k.d)
	end
	k.box(0, 0.2, -0.65, 1.2, 0.85, 0.75, k.b)
	k.boxes(0.3, 0.3, -1.05, 0.36, 0.36, 0.08, k.c, 0, 0, 0, k.neon)
	k.box(0, -0.02, -1.05, 0.5, 0.1, 0.08, k.c, 0, 0, 0, k.neon)
	for i = 0, 2 do -- circuit legs
		k.boxes(1.05, 0, 0 + i * 0.6, 0.62, 0.13, 0.13, k.c, 0, 0, 0, k.neon)
		k.boxes(1.35, -0.45, 0 + i * 0.6, 0.13, 0.95, 0.13, k.b)
		k.boxes(1.5, -0.9, 0 + i * 0.6, 0.42, 0.13, 0.2, k.c, 0, 0, 0, k.neon)
	end
	k.boxes(0.3, 0.95, -0.7, 0.1, 0.75, 0.1, k.b)
	k.boxes(0.45, 1.35, -0.7, 0.36, 0.1, 0.1, k.b)
	k.boxes(0.62, 1.42, -0.7, 0.2, 0.24, 0.2, k.d, 0, 0, 0, k.neon)
	k.box(1.2, 2, -0.2, 0.85, 0.62, 0.1, k.white)
	k.box(1.2, 2.24, -0.24, 0.85, 0.15, 0.1, rgb(80, 120, 230))
	k.box(1.2, 1.95, -0.28, 0.1, 0.26, 0.05, k.a)
	k.box(1.2, 1.76, -0.28, 0.1, 0.08, 0.05, k.a)
end
L["Laggy Ghost"] = function(k)
	for i = 0, 2 do -- it leaves copies of itself behind
		local x, z = i * 0.62, i * 0.62
		local tone, clear = ({ k.a, k.c, k.d })[i + 1], i * 0.28
		k.box(x, 0.9, z, 1.6, 1.7, 1.3, tone, 0, 0, 0, if i == 0 then nil else GLASS, clear)
		k.box(x, 1.85, z, 1.2, 0.3, 1, tone, 0, 0, 0, if i == 0 then nil else GLASS, clear)
		for j = -1, 1 do
			k.box(x + j * 0.55, -0.15 - j % 2 * 0.17, z, 0.42, 0.62, 1.1, tone, 0, 0, 0, if i == 0 then nil else GLASS, clear)
		end
	end
	k.boxes(0.36, 1.1, -0.68, 0.34, 0.55, 0.1, k.b)
	k.boxes(0.42, 1.24, -0.74, 0.14, 0.17, 0.06, k.white, 0, 0, 0, k.neon)
	k.box(0, 0.6, -0.68, 0.34, 0.34, 0.1, k.b)
	k.boxes(1, 0.75, -0.24, 0.42, 0.36, 0.36, k.a)
	for i = 0, 7 do -- the loading circle
		local t = i / 8 * math.pi * 2
		k.o(math.cos(t) * 0.42, 2.75 + math.sin(t) * 0.42, 0, 0.2, 0.2, 0.17, k.b:Lerp(k.white, i / 8), 0, 0, 0, k.neon)
	end
end
L["Error Golem"] = function(k)
	R.golem(k, { material = Enum.Material.SmoothPlastic, stone = k.dark(k.a, 0.35), glow = k.b, eye = k.c, angry = true, head = 1.3 })
	k.box(0, 0.95, -0.62, 1.5, 1, 0.1, k.white)
	k.box(0, 1.36, -0.66, 1.5, 0.24, 0.1, k.c)
	k.box(0.6, 1.36, -0.73, 0.15, 0.15, 0.05, k.white)
	k.wedge(-0.45, 0.9, -0.72, 0.06, 0.42, 0.42, k.d, 0, 90)
	k.box(0.24, 1.02, -0.7, 0.62, 0.08, 0.05, k.a)
	k.box(0.17, 0.84, -0.7, 0.5, 0.08, 0.05, k.a)
	k.box(0.36, 0.6, -0.7, 0.42, 0.17, 0.05, k.b)
	for i, p in { v(1.9, 1.95, 0.1), v(-1.6, 2.2, 0.3), v(2.1, 0.7, 0.5), v(-2.05, 0.75, 0.4), v(0.7, 2.95, 0.2), v(-0.5, 3.1, 0.1) } do
		k.box(p.X, p.Y, p.Z, 0.34 - i % 3 * 0.06, 0.34 - i % 3 * 0.06, 0.34 - i % 3 * 0.06, ({ k.b, k.c, k.d })[i % 3 + 1], 0, 0, 0, k.neon)
	end
end
L["Corrupted Clone"] = function(k)
	for i = 0, 2 do -- one body in three misprinted colours
		local dx, dz = (i - 1) * 0.24, i * 0.17
		local tone = ({ k.c, k.a, k.b })[i + 1]
		k.box(dx, 0.75, dz, 1.2, 1.3, 0.7, tone, 0, 0, 0, nil, if i == 0 then 0 else 0.35)
		k.box(dx, 1.95, dz, 1.15, 1.05, 0.95, tone, 0, 0, 0, nil, if i == 0 then 0 else 0.35)
		k.box(dx - 0.85, 0.9 + i * 0.1, dz, 0.42, 1.2, 0.5, tone, 0, 0, 0, nil, if i == 0 then 0 else 0.35)
		k.box(dx + 0.85, 0.9 - i * 0.1, dz, 0.42, 1.2, 0.5, tone, 0, 0, 0, nil, if i == 0 then 0 else 0.35)
		k.box(dx - 0.32, -0.45, dz, 0.5, 1.1, 0.55, tone, 0, 0, 0, nil, if i == 0 then 0 else 0.35)
		k.box(dx + 0.32, -0.45, dz, 0.5, 1.1, 0.55, tone, 0, 0, 0, nil, if i == 0 then 0 else 0.35)
	end
	k.box(-0.5, 2.1, -0.52, 0.3, 0.3, 0.08, k.a, 0, 0, 0, k.neon)
	k.box(0.05, 2, -0.52, 0.3, 0.42, 0.08, k.b, 0, 0, 0, k.neon)
	k.box(-0.24, 1.66, -0.52, 0.62, 0.1, 0.08, k.d, 0, 0, 0, k.neon)
	for i = 0, 3 do -- slices that slipped sideways
		k.box(-0.24 + (i % 2 * 2 - 1) * 0.42, 0.24 + i * 0.6, -0.1, 1.1, 0.13, 1, ({ k.a, k.b })[i % 2 + 1], 0, 0, 0, k.neon)
	end
	for i, p in { v(1.6, 2.4, 0), v(-1.7, 1.7, 0.2), v(1.5, 0.1, 0.3), v(-1.5, 0, -0.1), v(0.8, 2.9, 0.3) } do
		k.box(p.X, p.Y, p.Z, 0.42 - i * 0.04, 0.13, 0.24, if i % 2 == 0 then k.a else k.b, 0, 0, 0, k.neon)
	end
end
L["Firewall Dragon"] = function(k)
	local B = Enum.Material.Brick
	k.box(0, 0.4, 0.7, 1.7, 1.5, 2, k.a, 0, 0, 0, B)
	k.box(0, 0.1, -0.3, 1.2, 0.95, 0.2, k.b, 0, 0, 0, B)
	k.boxes(0.75, -0.55, 0, 0.6, 0.9, 0.62, k.c, 0, 0, 0, B)
	k.boxes(0.75, -0.55, 1.3, 0.6, 0.9, 0.62, k.c, 0, 0, 0, B)
	k.box(0, 1.5, -0.2, 0.95, 1.3, 0.85, k.a, 0, 0, 0, B)
	k.box(0, 2.45, -0.5, 1.4, 1, 1.2, k.a, 0, 0, 0, B)
	k.box(0, 2.2, -1.4, 1.1, 0.55, 0.8, k.a, 0, 0, 0, B)
	k.box(0, 1.9, -1.3, 1, 0.2, 0.75, k.c)
	for i = -1, 1 do
		k.box(i * 0.36, 1.98, -1.78, 0.17, 0.2, 0.08, k.white)
	end
	k.boxes(0.42, 2.62, -1.12, 0.36, 0.26, 0.08, k.d, 0, 0, 0, k.neon)
	k.boxes(0.5, 3.25, -0.2, 0.24, 0.75, 0.24, k.b, -14)
	for side = -1, 1, 2 do -- wings made of brick courses
		for i = 0, 3 do
			k.box(side * (1.2 + i * 0.5), 1.7 + i * 0.3, 0.7, 0.46, 1.7 - i * 0.24, 0.24, if i % 2 == 0 then k.a else k.b, 0, 0, side * -8, B)
			R.flame(k, side * (1.2 + i * 0.5), 2.75 + i * 0.2, 0.7, 0.5, { k.a, k.b })
		end
	end
	for i = 0, 4 do
		k.box(math.sin(i * 0.7) * 0.36, 0.3 + i * 0.13, 1.95 + i * 0.42, 0.75 - i * 0.12, 0.62 - i * 0.09, 0.42, if i % 2 == 0 then k.a else k.c, 0, 0, 0, B)
	end
	k.box(0, 0.5, -0.44, 0.62, 0.55, 0.12, k.d, 0, 0, 0, k.neon) -- a padlock
	k.hoop(0, 0.85, -0.42, 0.2, 0.1, "front", k.d, k.neon, nil, 8)
	R.flame(k, 0, 1.95, -2, 0.75, { k.a, k.b, k.d })
end
L["Root Access"] = function(k)
	k.box(0, 1.5, 0.2, 2.6, 2, 0.5, k.a) -- a terminal that wears a crown
	k.box(0, 1.5, -0.08, 2.35, 1.75, 0.08, rgb(4, 30, 22))
	for i = 0, 5 do
		k.box(-0.35 + (i * 7 % 3) * 0.1 - (i % 2) * 0.17, 2.2 - i * 0.13, -0.14, 1 - (i * 5 % 4) * 0.17, 0.06, 0.04, k.b, 0, 0, 0, k.neon)
	end
	k.boxes(0.55, 1.32, -0.16, 0.42, 0.5, 0.06, k.b, 0, 0, 0, k.neon)
	k.box(0, 0.86, -0.16, 0.95, 0.13, 0.06, k.b, 0, 0, 0, k.neon)
	k.boxes(0.55, 0.96, -0.16, 0.13, 0.2, 0.06, k.b, 0, 0, 0, k.neon)
	k.hoop(0, 1.5, 0.15, 1.75, 0.13, "front", k.c, k.neon, CFrame.Angles(0, 0, math.rad(45)), 4)
	k.crown(0, 2.85, 0.2, 1.35, k.b, k.c)
	k.box(0, 0.2, 0.2, 0.62, 0.62, 0.42, k.a)
	for i = -3, 3 do -- cable roots
		k.chain(
			6,
			v(i * 0.13, 0.1, 0.2),
			v(i * 0.36, -0.75, 0.2 - (i % 2) * 0.6),
			v(i * 0.75, -0.95, 0.1 + (i % 3 - 1) * 0.95),
			0.24,
			0.17,
			if i % 2 == 0 then k.b else k.a,
			if i % 2 == 0 then k.neon else nil
		)
	end
	for side = -1, 1, 2 do
		k.chain(5, v(side * 1.3, 1.5, 0.2), v(side * 2.1, 1.9, 0.1), v(side * 2, 0.95, -0.5), 0.26, 0.24, k.a)
		k.box(side * 2, 0.75, -0.6, 0.55, 0.55, 0.55, k.c, 0, 0, 0, k.neon)
	end
	for i = 0, 11 do -- falling code
		local t = i / 12 * math.pi * 2
		k.box(math.cos(t) * 2.35, 0.4 + (i * 5 % 7) * 0.42, 0.4 + math.sin(t) * 1.7, 0.17, 0.42 + i % 3 * 0.2, 0.06, if i % 4 == 0 then k.c else k.b, 0, 0, 0, k.neon)
	end
end

-- 36 Genesis Core
L["First Spark"] = function(k)
	R.flame(k, 0, 0.6, 0.1, 2.4, { k.c, k.a, k.b })
	k.o(0, 0.35, -0.1, 1.6, 1.55, 1.5, k.b)
	k.face(0, 0.35, -0.1, 1.6, 1.55, 1.5, { eye = 1.15 })
	k.oo(0.75, 0.95, 0.15, 0.42, 0.95, 0.42, k.a, 0, 0, -14, k.neon)
	k.oo(0.95, 0.1, -0.24, 0.36, 0.3, 0.36, k.a)
	k.oo(0.36, -0.75, -0.1, 0.42, 0.36, 0.5, k.c)
	R.orbit(k, 0.8, 1.6, 6, 0.24, { k.d, k.a }, 0.6)
end
L["Seed of Life"] = function(k)
	k.o(0, 0.2, 0.1, 1.9, 1.95, 1.8, k.b)
	k.o(0, 0.75, 0.1, 1.98, 1.1, 1.88, k.c)
	k.ring(0, 0.62, 0.1, 0.95, 8, "flat", function(x, y, z)
		k.o(x, y, z, 0.42, 0.42, 0.42, k.c)
	end)
	k.face(0, 0.1, 0.1, 1.9, 1.95, 1.8, { eye = 1.2 })
	k.chain(5, v(0, 1.2, 0.1), v(0, 1.8, 0.1), v(0.2, 2.2, 0), 0.24, 0.17, k.a)
	k.oo(0.5, 2, 0.1, 0.95, 0.24, 0.55, k.a, 0, 0, 24)
	k.flower(0.24, 2.45, -0.05, 1.5, k.d, -14)
	k.ring(0, -0.85, 0.1, 1.1, 9, "flat", function(x, y, z, _, i)
		k.o(x, y, z, 0.62, 0.36, 0.55, if i % 2 == 0 then k.a else k.c)
	end)
	k.oo(0.42, -0.72, -0.62, 0.42, 0.42, 0.5, k.b)
end
L["Primordial Fish"] = function(k)
	local f = R.fish(k, { size = 1.8, len = 2.6, fins = { k.c, k.d }, y = 0.75, face = { eye = 1.15, wide = 0.6 } })
	for i = 0, 3 do
		k.o(0, f.y + 0.05, -0.3 + i * 0.42, 1.83 - (i - 1) ^ 2 * 0.08, 1.68 - (i - 1) ^ 2 * 0.08, 0.17, k.c)
	end
	k.fan(0, f.top - 0.1, 0.5, 6, 0.95, 0.26, 20, 120, { k.d, k.c }, { sweep = 90 })
	k.chains(4, v(0.62, 0.15, -0.3), v(0.95, -0.4, -0.4), v(0.75, -0.85, -0.6), 0.42, 0.34, k.a) -- its first legs
	k.chains(4, v(0.5, 0.2, 0.95), v(0.75, -0.4, 1), v(0.62, -0.85, 0.8), 0.36, 0.3, k.a)
	k.oo(0.78, -0.88, -0.75, 0.55, 0.17, 0.55, k.c)
	k.oo(0.64, -0.88, 0.7, 0.5, 0.17, 0.5, k.c)
	k.chain(5, v(0, f.top, -0.5), v(0, f.top + 1, -1), v(0, f.top + 0.5, -1.9), 0.17, 0.12, k.c)
	k.o(0, f.top + 0.42, -1.95, 0.46, 0.46, 0.46, k.d, 0, 0, 0, k.neon)
end
L["Elemental Fox"] = function(k)
	local h = R.beast(k, { girth = 1.3, len = 1.8, leg = 0.65, legw = 0.36, head = 1.65, ears = "cat", inner = k.b, snout = "dog", pale = k.b, tail = "none", hoof = k.b, face = { iris = k.c } })
	local tails = { k.a, k.c, k.d, rgb(214, 170, 110) }
	for i = 0, 3 do -- fire, water, leaf, stone
		local x = -1.2 + i * 0.8
		k.chain(6, v(x * 0.17, 0.3, 1.3), v(x * 0.9, 0.5, 2.4), v(x * 1.15, 2.2 - math.abs(x) * 0.3, 1.9), 0.34, 0.75, tails[i + 1])
		k.o(x * 1.17, 2.6 - math.abs(x) * 0.3, 1.85, 0.5, 0.75, 0.5, k.light(tails[i + 1], 0.4), 0, 0, 0, k.neon)
	end
	k.o(0, h.y + 0.48, h.front + 0.15, 0.24, 0.24, 0.13, k.d, 0, 0, 0, k.neon)
	k.oo(0.24, h.y + 0.5, h.front + 0.2, 0.17, 0.17, 0.1, k.c, 0, 0, 0, k.neon)
	R.flame(k, 0.36, -0.75, -0.05, 0.42, { k.a, rgb(255, 220, 90) })
	k.o(-0.4, -0.75, -0.1, 0.55, 0.42, 0.55, k.c, 0, 0, 0, GLASS, 0.15)
	k.o(0.4, -0.78, 1.05, 0.55, 0.3, 0.55, k.d)
	k.o(-0.4, -0.78, 1.05, 0.55, 0.36, 0.55, tails[4], 0, 0, 0, STONE)
	k.ring(0, 0.95, h.z + 0.4, 0.75, 8, "flat", function(x, y, z, _, i)
		k.o(x, y, z, 0.36, 0.36, 0.36, tails[i % 4 + 1])
	end)
end
L["Twin Suns"] = function(k)
	for side = -1, 1, 2 do
		local x, y = side * 1.05, 1.1 + side * 0.36
		local tone = if side == 1 then k.a else k.b
		k.o(x, y, 0, 1.6, 1.6, 1.5, tone)
		k.face(x, y, 0, 1.6, 1.6, 1.5, if side == 1 then { eye = 1 } else { sleepy = k.b, eye = 1 })
		k.ring(x, y, 0.24, 1.05, 9, "front", function(px, py, pz, a, i)
			k.o(px, py, pz, if i % 2 == 0 then 0.75 else 0.46, 0.3, 0.24, if i % 2 == 0 then tone else k.c, 0, 0, a, k.neon)
		end)
	end
	k.chain(9, v(1.05, 2.1, 0.4), v(0.6, 3.4, 0.5), v(-1.05, 1.9, 0.5), 0.3, 0.17, { k.a, k.c }, k.neon)
	k.chain(9, v(-1.05, -0.2, 0.4), v(-0.4, -1.3, 0.5), v(1.05, 0.4, 0.5), 0.3, 0.17, { k.b, k.c }, k.neon)
	k.hoop(0, 1.1, 0.5, 2.35, 0.12, "flat", k.d, METAL, CFrame.Angles(0.36, 0, 0.42), 22)
	k.o(2.2, 2, 0.6, 0.55, 0.55, 0.55, k.d)
	k.o(-2.15, 0.15, 0.6, 0.42, 0.42, 0.42, rgb(110, 200, 255))
end
L["World Weaver"] = function(k)
	k.o(0, 1, 1, 1.9, 1.8, 2.2, k.a)
	k.o(0, 1.5, 1.2, 1.1, 0.9, 1.4, k.c)
	for i, p in { v(0.5, 1.6, 0.5), v(-0.55, 1.5, 0.7), v(0.3, 1.75, 1.5), v(-0.4, 1.7, 1.7), v(0.75, 1.1, 1.3), v(-0.8, 1, 1.2) } do
		k.o(p.X, p.Y, p.Z, 0.24, 0.24, 0.24, if i % 2 == 0 then k.b else k.d, 0, 0, 0, k.neon)
	end
	for i = 0, 3 do
		k.chains(6, v(0.5, 0.85, -0.1 + i * 0.24), v(2.1, 2.5 - i * 0.2, -0.75 + i * 0.75), v(2.1, -0.95, -1 + i * 0.95), 0.3, 0.13, { k.a, k.a, k.c })
	end
	local h = R.head(k, 0, 1.15, -0.55, 1.5, { snout = "none", face = { iris = k.d, eye = 1.1 } })
	k.oo(0.24, h.y + 0.55, h.front + 0.17, 0.24, 0.26, 0.15, k.d, 0, 0, 0, k.neon)
	k.oo(0.55, h.y + 0.46, h.front + 0.36, 0.2, 0.22, 0.15, k.d, 0, 0, 0, k.neon)
	k.oo(0.17, h.y - 0.55, h.front + 0.13, 0.17, 0.34, 0.17, k.b, 0, 0, 8)
	k.crown(0, h.top + 0.08, h.z, 0.85, k.c, k.d)
	k.o(0, 3.3, 0.3, 1.1, 1.1, 1.1, rgb(79, 150, 226)) -- the world it is weaving
	k.o(0.3, 3.45, -0.17, 0.5, 0.42, 0.24, rgb(110, 200, 110))
	k.o(-0.24, 3.15, -0.2, 0.42, 0.36, 0.2, rgb(110, 200, 110))
	for i = 0, 5 do
		local t = i / 6 * math.pi * 2
		k.box(math.cos(t) * 0.75, 2.5, 0.3 + math.sin(t) * 0.5, 0.05, 1.5, 0.05, k.d, 0, 0, math.cos(t) * 30, k.neon)
	end
	k.hoop(0, 3.3, 0.3, 0.85, 0.08, "flat", k.d, k.neon, CFrame.Angles(0.3, 0, 0.3), 14)
end
L["Cosmic Egg"] = function(k)
	k.o(0, 1, 0, 2.5, 3.1, 2.4, k.a)
	for i, p in { v(0.6, 1.9, -0.75), v(-0.7, 1.5, -0.85), v(0.85, 0.75, -0.8), v(-0.5, 2.15, -0.6), v(-0.95, 0.75, -0.65), v(0.3, 0, -0.85), v(-0.36, 0.2, -0.95), v(0, 2.42, -0.3) } do
		k.o(p.X, p.Y, p.Z, 0.24 - i % 3 * 0.05, 0.24 - i % 3 * 0.05, 0.2, if i % 2 == 0 then k.b else k.d, 0, 0, 0, k.neon)
	end
	k.o(0.55, 1.3, -0.35, 1.5, 0.36, 1.85, k.c, 0, 0, 24, k.neon, 0.35)
	k.o(-0.4, 0.55, -0.35, 1.7, 0.3, 1.8, k.d, 0, 0, 24, k.neon, 0.35)
	k.face(0, 1.05, 0, 2.5, 3.1, 2.4, { glow = k.b, eye = 1.25, wide = 0.36, blush = false })
	for i = -3, 3 do -- a crack with light behind it
		k.box(i * 0.32, 2.05 + (i % 2) * 0.24, -0.95 + math.abs(i) * 0.17, 0.42, 0.1, 0.1, k.b, 0, 0, if i % 2 == 0 then 36 else -36, k.neon)
	end
	k.ring(0, -0.6, 0, 1.4, 11, "flat", function(x, y, z, _, i) -- a nest of nebula
		k.o(x, y, z, 1.05, 0.62, 0.95, ({ k.c, k.d, k.a })[i % 3 + 1])
	end)
	k.hoop(0, 1, 0, 2.05, 0.15, "flat", k.c, k.neon, CFrame.Angles(0.36, 0, 0.36), 22)
	k.hoop(0, 1, 0, 2.35, 0.1, "flat", k.d, k.neon, CFrame.Angles(-0.3, 0, -0.42), 22)
	k.o(1.9, 2, -0.4, 0.42, 0.42, 0.42, k.c)
	k.o(-2.2, 0.36, -0.36, 0.5, 0.5, 0.5, k.d)
end
L["Genesis"] = function(k)
	k.o(0, 1, 0.3, 1.5, 1.9, 1.3, k.a)
	k.o(0, 1.05, -0.05, 0.75, 0.75, 0.75, k.b, 0, 0, 0, k.neon)
	k.ring(0, 0.2, 0.3, 0.5, 8, "flat", function(x, y, z, _, i)
		k.chain(4, v(x, y + 0.2, z), v(x * 1.7, y - 0.4, z * 1.5 - 0.15), v(x * 1.4, y - 1.05, z * 1.4 - 0.1), 0.62, 0.15, ({ k.a, k.c, k.d, k.b })[i % 4 + 1])
	end)
	local h = R.head(k, 0, 2.45, 0.05, 1.5, { snout = "none", face = { glow = k.b, mouth = "smile", blush = false } })
	k.fan(0, h.top - 0.12, h.z, 7, 1.5, 0.26, -80, 80, { k.b, k.c, k.d }, { taper = 1, tip = k.white, tipMaterial = k.neon })
	k.wings(0.5, 1.5, 0.6, 8, 3.1, 0.5, 10, 88, { k.a, k.b, k.c, k.d }, { sweep = 16, taper = 0.7 })
	k.wings(0.5, 1.2, 0.75, 7, 2.6, 0.5, 90, 156, { k.d, k.a, k.c }, { sweep = 16, taper = 0.75 })
	k.hoop(0, 1.8, 0.95, 2, 0.17, "front", k.b, k.neon, nil, 16)
	k.chains(4, v(0.6, 1.5, 0.2), v(1.3, 1.1, -0.1), v(0.62, 0.95, -0.95), 0.36, 0.3, k.a)
	k.o(0, 1.05, -1.1, 0.75, 0.75, 0.75, k.d, 0, 0, 0, k.neon) -- a new star in its hands
	k.hoop(0, 1.05, -1.1, 0.62, 0.07, "flat", k.b, k.neon, CFrame.Angles(0.42, 0, 0.3), 14)
end

-- Exclusives added with worlds 2 and 3
L["Ninja Otter"] = function(k)
	local h =
		R.biped(k, { girth = 1.15, tall = 1.5, leg = 0.45, suit = k.c, belly = k.c, legs = k.c, feet = k.a, head = 1.55, ears = "round", inner = k.b, snout = "dog", arms = "hold", tail = "thick" })
	k.o(0, h.y - 0.24, h.z - 0.02, h.w * 1.05, h.h * 0.62, h.d * 1.08, k.c)
	k.o(0, h.y + 0.42, h.z, h.w * 1, 0.3, h.d * 1.03, k.d)
	k.chain(4, v(0.3, h.y + 0.4, 0.62), v(0.9, h.y + 0.5, 1.1), v(1.5, h.y + 0.1, 1.3), 0.24, 0.2, k.d)
	k.chain(4, v(0.3, h.y + 0.4, 0.62), v(0.7, h.y + 0.1, 1.2), v(1.1, h.y - 0.5, 1.4), 0.24, 0.2, k.d)
	k.o(0, 0.1, 0.13, 1.25, 0.26, 1.05, k.d)
	k.box(-0.3, 1.5, 0.75, 0.12, 2.6, 0.12, k.black, 0, 0, 38, METAL)
	k.box(0.3, 1.5, 0.8, 0.12, 2.6, 0.12, k.black, 0, 0, -38, METAL)
	for i = 0, 3 do
		k.box(0.9, 0.62, -1.1, 0.24, 0.8, 0.07, rgb(200, 208, 222), 0, 0, i * 45, METAL)
	end
	k.o(0.9, 0.62, -1.16, 0.17, 0.17, 0.08, k.black)
end
L["Disco Sloth"] = function(k)
	local h = R.biped(k, {
		girth = 1.45,
		tall = 1.45,
		leg = 0.5,
		armw = 0.44,
		legw = 0.55,
		suit = k.a,
		belly = k.b,
		legs = k.c,
		feet = k.white,
		head = 1.65,
		snout = "none",
		arms = "up",
		face = { eye = 0.01, blush = false, mouth = "none" },
	})
	k.o(0, h.y - 0.02, h.front + 0.24, 1.3, 1.1, 0.62, k.b)
	k.o(0, h.y - 0.12, h.front - 0.05, 0.3, 0.2, 0.17, k.black)
	k.box(0.08, h.y - 0.36, h.front + 0.02, 0.36, 0.06, 0.08, k.black, 0, 0, 14)
	k.oo(0.34, h.y + 0.1, h.front - 0.05, 0.62, 0.55, 0.17, k.c, 0, 0, 10)
	k.oo(0.34, h.y + 0.1, h.front - 0.12, 0.42, 0.36, 0.13, k.d, 0, 0, 10, k.neon)
	for i = 0, 8 do
		local t = math.rad(-100 + i * 25)
		k.o(math.sin(t) * 0.75, h.y + 0.36 + math.cos(t) * 0.62, h.z + 0.12, 0.85, 0.85, 0.85, k.dark(k.a, 0.45))
	end
	k.oo(0.42, 0.55, -0.42, 0.42, 1, 0.36, k.white, 0, 0, 14)
	k.o(0, 0.55, -0.66, 0.36, 0.36, 0.13, k.gold, 0, 0, 0, METAL)
	k.o(1.25, 2.6, -0.24, 0.95, 0.95, 0.95, rgb(200, 208, 222), 0, 0, 0, METAL) -- the ball
	for i = 0, 8 do
		local t = i / 9 * math.pi * 2
		k.box(1.25 + math.cos(t) * 0.36, 2.6 + math.sin(t) * 0.36, -0.6, 0.17, 0.17, 0.08, ({ k.c, k.d, k.gold })[i % 3 + 1], 0, 0, 0, k.neon)
	end
	for i = 0, 5 do
		k.box(-1.25 + i * 0.5, -0.97, 0, 0.46, 0.06, 1.7, ({ k.c, k.d, k.gold })[i % 3 + 1], 0, 0, 0, k.neon)
	end
end
L["Vampire Bunny"] = function(k)
	local h = R.biped(k, {
		girth = 1.15,
		tall = 1.3,
		leg = 0.45,
		suit = k.b,
		belly = k.white,
		legs = k.b,
		feet = k.b,
		hand = k.a,
		head = 1.65,
		ears = "long",
		inner = k.d,
		snout = "cat",
		pale = k.white,
		arms = "out",
		face = { iris = k.c, mouth = "fangs" },
	})
	R.cape(k, 0.95, 1.7, 1.9, k.b, k.c)
	for i = -2, 2 do
		if i ~= 0 then
			k.o(i * 0.42, h.y - 0.45, 0.42, 0.55, 1.05, 0.14, k.b, -10, 0, -i * 14)
			k.o(i * 0.42, h.y - 0.45, 0.34, 0.42, 0.85, 0.12, k.c, -10, 0, -i * 14)
		end
	end
	k.oo(0.24, 0.98, -0.5, 0.36, 0.26, 0.15, k.c, 0, 0, 14)
	k.o(0, 0.98, -0.52, 0.2, 0.24, 0.17, k.gold, 0, 0, 0, METAL)
	k.o(0, h.top - 0.14, h.front + 0.4, 0.62, 0.36, 0.42, k.b, 24)
	k.o(1.4, 1.5, -0.55, 0.42, 0.5, 0.42, k.c, 0, 0, 0, GLASS, 0.1)
	k.box(1.4, 1.1, -0.55, 0.08, 0.42, 0.08, k.white)
	k.oo(1.7, 2.3, 0.2, 0.36, 0.3, 0.36, k.b) -- two little bats
	k.oo(1.35, 2.4, 0.2, 0.46, 0.1, 0.3, k.b, 0, 0, -24)
	k.oo(2.05, 2.4, 0.2, 0.46, 0.1, 0.3, k.b, 0, 0, 24)
end
L["Bubble Dragon"] = function(k)
	local h = R.dragon(k, { girth = 1.45, neck = 0.3, head = 1.6, wings = "none", spikes = k.c, snout = "dog", face = { iris = k.c, eye = 1.1 } })
	for side = -1, 1, 2 do
		for i, p in { v(0.95, 1.3, 0.9), v(1.5, 1.8, 1), v(2, 2.3, 1.1), v(1.55, 1.1, 1.05), v(2.15, 1.5, 1.15) } do
			k.o(side * p.X, p.Y, p.Z, 0.95 - i * 0.07, 0.95 - i * 0.07, 0.6, if i % 2 == 0 then k.c else k.d, 0, 0, 0, GLASS, 0.3)
			k.o(side * p.X - 0.14, p.Y + 0.17, p.Z - 0.3, 0.17, 0.2, 0.1, k.white, 0, 0, 0, k.neon)
		end
	end
	for i, p in { v(0.2, h.y - 0.36, h.front - 0.95), v(-0.3, h.y - 0.1, h.front - 1.5), v(0.42, h.y + 0.3, h.front - 1.8) } do
		k.o(p.X, p.Y, p.Z, 0.36 + i * 0.13, 0.36 + i * 0.13, 0.36 + i * 0.13, k.a, 0, 0, 0, GLASS, 0.4)
	end
	k.oo(0.42, h.top + 0.17, h.z, 0.36, 0.36, 0.36, k.c, 0, 0, 0, GLASS, 0.15)
	k.oo(0.55, h.top + 0.46, h.z + 0.1, 0.26, 0.26, 0.26, k.d, 0, 0, 0, GLASS, 0.15)
end
L["Volcano Gorilla"] = function(k)
	k.o(0, 0.75, 0.3, 2.1, 1.9, 1.7, k.a, 0, 0, 0, STONE)
	k.o(0, 0.6, -0.36, 1.2, 1.2, 0.62, k.c, 0, 0, 0, STONE)
	k.oo(0.62, -0.6, 0.55, 0.75, 0.85, 0.85, k.c, 0, 0, 0, STONE)
	k.chains(5, v(0.95, 1.35, 0.1), v(2, 0.7, 0), v(1.45, -0.55, -0.5), 0.75, 0.75, k.a, STONE)
	k.oo(1.45, -0.7, -0.6, 0.95, 0.62, 0.95, k.c, 0, 0, 0, STONE)
	local h = R.head(k, 0, 1.75, -0.5, 1.4, { snout = "none", face = { glow = k.d, lid = k.a, mouth = "none", blush = false } })
	k.o(0, h.y - 0.3, h.front - 0.02, 0.95, 0.62, 0.5, k.c)
	k.box(0, h.y - 0.36, h.front - 0.26, 0.55, 0.09, 0.08, k.b, 0, 0, 0, k.neon)
	for i = 0, 2 do -- the volcano on its back
		k.o(0, 1.7 + i * 0.36, 0.85, 1.7 - i * 0.36, 0.75, 1.5 - i * 0.3, k.a, 0, 0, 0, STONE)
	end
	k.o(0, 2.72, 0.85, 0.75, 0.24, 0.7, k.b, 0, 0, 0, k.neon)
	R.flame(k, 0, 3.1, 0.85, 1.05, { k.b, rgb(255, 160, 50), k.d })
	for i, p in { v(0.42, 2.2, 0.36), v(-0.5, 1.75, 0.1), v(0.62, 1.2, -0.42), v(-0.55, 0.4, -0.55) } do
		k.o(p.X, p.Y, p.Z, 0.2, 0.85 - i * 0.08, 0.2, k.b, 0, 0, p.X * 24, k.neon)
	end
	k.oo(1.75, 0.5, -0.2, 0.17, 0.75, 0.2, k.b, 0, 0, 14, k.neon)
end
L["Ice Queen Swan"] = function(k)
	local h = R.bird(k, {
		size = 1.75,
		lift = 0.15,
		wing = { k.a, k.b },
		legs = k.c,
		tail = 5,
		tailColor = { k.a, k.b },
		head = 1.05,
		neck = 1.75,
		bend = 0.75,
		snout = "bill",
		nose = k.c,
		face = { iris = k.c, sleepy = k.b },
	})
	k.wings(0.7, 0.75, 0.5, 8, 2.3, 0.44, 6, 82, { k.a, k.b, k.white }, { sweep = 40, taper = 0.55, tip = k.c, tipMaterial = k.neon })
	k.fan(0, h.top - 0.1, h.z + 0.05, 7, 0.95, 0.17, -60, 60, { k.b, k.c }, { shape = "Block", material = GLASS })
	k.o(0, h.top + 0.05, h.z - 0.24, 0.26, 0.3, 0.17, k.c, 0, 0, 0, k.neon)
	for i = 0, 7 do
		local t = i / 8 * math.pi * 2
		k.box(math.cos(t) * 1.5, -0.7, 0.3 + math.sin(t) * 1.5, 0.36, 0.95 + i % 3 * 0.24, 0.36, if i % 2 == 0 then k.b else k.c, math.sin(t) * 24, i * 30, -math.cos(t) * 24, GLASS, 0.15)
	end
	k.o(0, -0.88, 0.3, 2.9, 0.24, 2.9, k.b, 0, 0, 0, Enum.Material.Ice)
	R.orbit(k, 1.2, 2.1, 7, 0.2, { k.white, k.b }, 0.5)
end
L["Diamond Panther"] = function(k)
	local G = GLASS
	k.box(0, 0.45, 0.7, 1.2, 1.2, 2, k.a, 0, 0, 45, G)
	k.box(0, 0.45, 0.7, 0.85, 0.85, 2.05, k.c, 0, 0, 45, k.neon, 0.3)
	for _, z in { -0.1, 1.45 } do
		k.boxes(0.55, -0.35, z, 0.42, 1.2, 0.42, k.a, 0, 45, 0, G)
		k.boxes(0.55, -0.88, z - 0.1, 0.5, 0.24, 0.62, k.b)
	end
	k.box(0, 1.55, -0.6, 1.45, 1.35, 1.3, k.a, 0, 0, 0, G)
	k.box(0, 1.55, -0.6, 1.2, 1.2, 1.45, k.b, 0, 0, 45, G)
	k.box(0, 1.25, -1.35, 0.75, 0.5, 0.42, k.b)
	k.box(0, 1.42, -1.58, 0.26, 0.17, 0.08, k.d, 0, 0, 0, k.neon)
	k.boxes(0.4, 1.75, -1.36, 0.42, 0.24, 0.08, k.d, 0, 0, 14, k.neon)
	k.wedges(0.5, 2.55, -0.5, 0.3, 0.85, 0.62, k.a, 0, -90, 0, G)
	k.wedges(0.48, 2.45, -0.68, 0.1, 0.5, 0.42, k.d, 0, -90, 0, k.neon)
	for i = 0, 5 do
		k.box(math.sin(i * 0.7) * 0.36, 0.55 + i * 0.36, 1.95 + math.sin(i * 0.6) * 0.62, 0.36, 0.5, 0.36, if i % 2 == 0 then k.a else k.c, 0, i * 30, 45, G)
	end
	for i, p in { v(0, 1.55, 0.2), v(0.2, 1.6, 0.75), v(-0.2, 1.5, 1.2) } do
		k.box(p.X, p.Y, p.Z, 0.34, 0.95 - i * 0.13, 0.34, if i == 2 then k.d else k.c, 14, 45, -p.X * 90, k.neon)
	end
	R.orbit(k, 0.9, 1.95, 7, 0.2, { k.white, k.c, k.d }, 0.5)
end
L["Celestial Hydra"] = function(k)
	k.o(0, 0.1, 0.8, 2.2, 1.8, 2.3, k.a)
	k.o(0, 0, 0.3, 1.6, 1.5, 1.9, k.b)
	k.legs(0.85, 0, 1.5, 0.5, 0.6, k.a, k.d)
	k.chain(8, v(0, 0.1, 1.8), v(0, 0, 3.2), v(1.3, 0.9, 3.2), 0.95, 0.17, { k.a, k.c })
	local spots = { v(0, 3.1, -0.75), v(1.35, 2.45, -0.6), v(-1.35, 2.45, -0.6), v(2, 1.35, -0.4), v(-2, 1.35, -0.4) }
	for i, p in spots do
		k.chain(6, v(p.X * 0.24, 0.6, 0.3), v(p.X * 0.9, p.Y * 0.7, 0.75), v(p.X, p.Y - 0.2, p.Z + 0.3), 0.62, 0.42, { k.a, k.light(k.a, 0.12) })
		k.o(p.X, p.Y, p.Z, 0.85, 0.75, 0.85, k.a)
		k.o(p.X, p.Y - 0.12, p.Z - 0.5, 0.5, 0.36, 0.55, k.b)
		for side = -1, 1, 2 do
			k.o(p.X + side * 0.22, p.Y + 0.12, p.Z - 0.36, 0.24, 0.22, 0.15, k.d, 0, 0, side * 20, k.neon)
			k.o(p.X + side * 0.24, p.Y + 0.55, p.Z + 0.2, 0.15, 0.62, 0.17, k.c, 24, 0, -side * 20)
		end
		if i == 1 then
			k.crown(p.X, p.Y + 0.5, p.Z, 0.7, nil, k.c)
		end
	end
	k.batwings(0.75, 1, 1.1, 2.2, k.d, k.c, 26)
	for i, p in { v(0.5, 0.5, -0.45), v(-0.5, 0.2, -0.55), v(0.1, -0.2, -0.62) } do
		k.o(p.X, p.Y, p.Z, 0.24 - i * 0.03, 0.24 - i * 0.03, 0.13, k.d, 0, 0, 0, k.neon)
	end
end
L["Rubble Pup"] = function(k)
	k.box(0, 0.1, 0.6, 1.3, 1.1, 1.7, k.a, 0, 0, 6, STONE)
	k.box(0.3, 0.72, 0.4, 0.75, 0.42, 0.75, k.c, 0, 24, 14, STONE)
	for _, z in { 0, 1.2 } do
		k.boxes(0.46, -0.65, z, 0.46, 0.62, 0.5, k.c, 0, 14, 0, STONE)
	end
	local h = R.head(k, 0, 1.05, -0.6, 1.6, { ears = "flop", ear = k.c, snout = "dog", face = { eye = 1.15 } })
	k.box(0.42, h.top - 0.12, h.z, 0.62, 0.36, 0.55, k.c, 0, 24, -20, STONE)
	k.box(-0.2, h.y + 0.46, h.front + 0.17, 0.42, 0.1, 0.1, k.d, 0, 0, 30, k.neon)
	k.box(0.67, 0.2, 0.6, 0.08, 0.75, 0.1, k.d, 24, 0, 0, k.neon)
	k.box(-0.67, 0.1, 0.9, 0.08, 0.62, 0.1, k.d, -30, 0, 0, k.neon)
	k.box(0, 0.55, 1.65, 0.36, 0.75, 0.36, k.a, -24, 0, 14, STONE)
end
L["Colossus Cub"] = function(k)
	R.biped(
		k,
		{ girth = 1.95, tall = 1.65, leg = 0.5, armw = 0.8, legw = 0.75, head = 1.55, ears = "round", inner = k.d, snout = "dog", arms = "out", face = { glow = k.d, lid = k.c, blush = false } }
	)
	k.oo(1.05, 1.35, 0.15, 1.05, 0.75, 1, k.c, 0, 0, -10, STONE)
	k.oo(1.05, 1.72, 0.15, 0.85, 0.24, 0.8, rgb(120, 190, 90))
	k.o(0, 1.2, 0.62, 1.5, 1.4, 0.75, k.c, 0, 0, 0, STONE)
	k.o(0, 0.55, -0.68, 0.55, 0.55, 0.2, k.d, 0, 0, 0, k.neon)
	k.oo(0.62, 0.15, -0.55, 0.13, 0.62, 0.13, k.d, 0, 0, 20, k.neon)
	k.oo(2.3, 0.75, -0.3, 0.95, 0.95, 0.95, k.c, 0, 0, 0, STONE)
	k.chain(3, v(0.2, 2, 0.7), v(0.3, 2.6, 0.7), v(0.2, 3, 0.6), 0.24, 0.17, rgb(130, 90, 56), WOOD)
	k.o(0.2, 3.2, 0.6, 0.95, 0.75, 0.95, rgb(120, 190, 90))
end
L["Kaiju"] = function(k)
	k.o(0, 0.7, 0.5, 2, 2.2, 1.9, k.a)
	k.o(0, 0.55, 0.05, 1.5, 1.8, 1.4, k.b)
	k.oo(0.7, -0.55, 0.35, 0.95, 0.95, 1.1, k.a)
	k.oo(0.72, -0.88, 0, 0.95, 0.26, 1.2, k.c)
	k.chains(4, v(0.85, 1.2, 0.1), v(1.5, 0.8, -0.2), v(1.15, 0.85, -0.85), 0.5, 0.42, k.a)
	k.chain(9, v(0, -0.1, 1.3), v(0, -0.6, 3), v(1.7, 0.2, 3), 1.2, 0.24, { k.a, k.c })
	local h = R.head(k, 0, 2.25, -0.15, 1.65, { snout = "croc", face = { glow = k.d, lid = k.c, blush = false } })
	for row = -1, 1 do
		for i = 0, 4 do
			local size = (if row == 0 then 1.15 else 0.7) - math.abs(i - 1.6) * 0.14
			k.box(row * 0.5, 2.5 - i * 0.6, 0.75 + i * 0.36 + math.abs(row) * -0.1, 0.17, size, size, if row == 0 then k.d else k.c, 45 + i * 6, 0, 0, if row == 0 then k.neon else nil)
		end
	end
	k.o(0, h.y - 0.24, h.front - 1.5, 0.46, 0.46, 1.4, k.d, 0, 0, 0, k.neon)
	k.o(0, h.y - 0.24, h.front - 2.3, 0.75, 0.75, 0.62, k.white, 0, 0, 0, k.neon, 0.2)
	for i, p in { v(1.6, -0.6, -0.95), v(-1.6, -0.55, -0.75) } do -- a very small city
		k.box(p.X, p.Y, p.Z, 0.55, 0.85 + i * 0.1, 0.55, rgb(150, 160, 184))
		k.box(p.X, p.Y + 0.1, p.Z - 0.29, 0.36, 0.5, 0.05, rgb(255, 230, 130), 0, 0, 0, k.neon)
	end
end
L["Curio Mole"] = function(k)
	local h =
		R.biped(k, { girth = 1.6, tall = 1.35, leg = 0.3, legw = 0.5, armw = 0.44, head = 1.55, snout = "none", hand = k.b, feet = k.b, arms = "out", belly = k.light(k.a, 0.2), face = { eye = 0.6 } })
	k.chain(3, v(0, h.y - 0.12, h.front + 0.1), v(0, h.y - 0.12, h.front - 0.3), v(0, h.y - 0.05, h.front - 0.62), 0.62, 0.36, k.b)
	k.o(0, h.y - 0.02, h.front - 0.78, 0.26, 0.24, 0.24, rgb(255, 110, 140))
	k.o(0, h.top - 0.1, h.z + 0.05, 1.45, 0.75, 1.4, k.c)
	k.o(0, h.top - 0.25, h.front + 0.17, 1.05, 0.13, 0.62, k.c)
	k.o(0, h.top + 0.1, h.front + 0.22, 0.42, 0.42, 0.3, k.d, 0, 0, 0, k.neon)
	for side = -1, 1, 2 do
		for i = -1, 1 do
			k.o(side * 1.95 + i * 0.13, 0.75, -0.55, 0.12, 0.13, 0.46, k.white)
		end
	end
	k.box(0.3, 1.1, 1, 1.05, 1.2, 0.62, rgb(150, 104, 66))
	k.box(0.3, 1.9, 1, 1.4, 0.36, 0.36, k.d)
	k.o(-0.4, 2, 1, 0.42, 0.42, 0.42, k.gold, 0, 0, 0, METAL)
end
L["Relic Armadillo"] = function(k)
	k.o(0, -0.1, 0.55, 1.5, 1.1, 2.1, k.b)
	for i = 0, 5 do
		local s = 1.95 - (i - 2) ^ 2 * 0.075
		k.o(0, 0.25, -0.25 + i * 0.32, s, s * 0.9, 0.46, if i % 2 == 0 then k.a else k.c, 0, 0, 0, STONE)
		k.box(0, 0.25 + s * 0.44, -0.25 + i * 0.32, 0.36, 0.08, 0.2, k.d, 0, 0, 0, k.neon)
		k.boxes(s * 0.38, 0.25 + s * 0.24, -0.25 + i * 0.32, 0.08, 0.3, 0.17, k.d, 0, 0, 30, k.neon)
	end
	k.legs(0.55, -0.1, 1.2, 0.35, 0.38, k.b)
	local h = R.head(k, 0, 0.35, -0.85, 1.25, { skin = k.b, snout = "dog", ears = "leaf", ear = k.a })
	k.o(0, h.y + 0.3, h.z + 0.1, 1.2, 0.75, 1.05, k.a, 0, 0, 0, STONE)
	k.o(0, h.y + 0.42, h.front + 0.2, 0.3, 0.3, 0.15, k.c, 0, 0, 0, k.neon)
	k.chain(6, v(0, 0, 1.5), v(0, 0, 2.4), v(0.75, 0.3, 2.5), 0.46, 0.15, { k.a, k.c })
end
L["Atlas Tapir"] = function(k)
	local h = R.beast(k, { girth = 1.6, len = 2.1, leg = 0.55, legw = 0.46, head = 1.55, ears = "round", inner = k.b, snout = "none", tail = "stub", tip = k.a, hoof = k.b, face = { iris = k.d } })
	k.o(0, 0.45, 0.75, 1.68, 1.6, 1.3, k.b)
	k.chain(5, v(0, h.y - 0.1, h.front + 0.1), v(0, h.y, h.front - 0.5), v(0, h.y - 0.6, h.front - 0.75), 0.62, 0.34, k.a)
	R.brim(k, h, k.c, 1.25)
	k.o(0, h.top + 0.17, h.z, 1, 0.62, 0.95, k.c)
	k.o(0, h.top + 0.05, h.z, 1.05, 0.17, 1, k.dark(k.c))
	k.box(0, 1.35, 0.75, 0.42, 0.42, 1.9, rgb(255, 244, 214), 0, 24)
	k.box(0, 1.35, 0.75, 0.48, 0.48, 0.24, rgb(220, 70, 70), 0, 24)
	k.oo(0.85, 0.75, 0.75, 0.42, 0.75, 0.85, k.dark(k.c, 0.3))
	k.oo(0.98, 0.75, 0.75, 0.2, 0.3, 0.3, k.d, 0, 0, 0, METAL)
	k.o(0.62, 1.55, 0.36, 0.75, 0.75, 0.75, rgb(79, 150, 226))
	k.o(0.7, 1.7, 0.05, 0.36, 0.3, 0.15, rgb(110, 200, 110))
	k.hoop(0.62, 1.55, 0.36, 0.46, 0.07, "front", k.d, METAL, nil, 10)
end
-- from expeditions
L["Postal Pelican"] = function(k)
	local h = R.bird(k, { size = 1.7, lift = 0.5, pale = k.white, wing = { k.a, k.light(k.b, 0.6), k.a }, legs = k.c, head = 1.25, neck = 0.5, snout = "none", tail = 3 })
	k.o(0, h.y - 0.02, h.front - 0.62, 0.42, 0.2, 1.7, k.c) -- a long bill with a full pouch, and a letter in it
	k.o(0, h.y - 0.34, h.front - 0.5, 0.62, 0.62, 1.35, k.d)
	k.box(0.02, h.y - 0.12, h.front - 1.2, 0.1, 0.62, 0.9, k.white, 18, 0, 8)
	k.o(0.1, h.y - 0.08, h.front - 1.2, 0.08, 0.24, 0.24, rgb(230, 60, 70))
	k.o(0, h.top + 0.04, h.z, 1.22, 0.5, 1.16, k.b) -- the cap
	k.o(0, h.top - 0.08, h.front + 0.1, 0.9, 0.12, 0.6, k.dark(k.b, 0.35))
	k.o(0, h.top + 0.1, h.front + 0.16, 0.3, 0.3, 0.14, k.gold, 0, 0, 0, METAL)
	k.box(-0.95, 0.05, 0.35, 0.5, 0.85, 1.05, rgb(166, 104, 62)) -- the bag
	k.box(-1.2, 0.22, 0.35, 0.08, 0.5, 1.08, rgb(126, 76, 46))
	k.o(-1.26, 0.05, 0.35, 0.1, 0.18, 0.18, k.gold, 0, 0, 0, METAL)
	R.rod(k, v(-0.85, 0.4, 0.3), v(0.6, 1.15, 0.1), 0.14, rgb(126, 76, 46))
	for i = 0, 1 do
		k.box(-0.95, 0.62 + i * 0.1, 0.1 + i * 0.4, 0.08, 0.5, 0.4, k.white, 0, 0, 12 - i * 20)
	end
end
L["Lighthouse Snail"] = function(k)
	k.o(0, -0.72, 0.3, 1.25, 0.56, 3.4, k.a) -- the foot
	k.o(0, -0.86, 0.3, 1.5, 0.26, 3.6, k.light(k.a, 0.35))
	k.chain(4, v(0, -0.6, -1), v(0, -0.3, -1.6), v(0, 0.5, -1.5), 0.95, 0.85, k.a)
	k.o(0, 0.75, -1.5, 1.35, 1.2, 1.15, k.a)
	k.face(0, 0.75, -1.5, 1.35, 1.2, 1.15)
	k.chains(3, v(0.3, 1.2, -1.5), v(0.42, 1.7, -1.6), v(0.55, 2, -1.75), 0.16, 0.13, k.a)
	k.oo(0.56, 2.08, -1.78, 0.3, 0.3, 0.3, k.d, 0, 0, 0, k.neon)
	k.cyl(0, -0.1, 0.7, 2.2, 0.8, 2.2, rgb(150, 144, 156), 0, 0, 0, STONE)
	for i = 0, 3 do -- a lighthouse for a shell
		local w = 1.85 - i * 0.2
		k.cyl(0, 0.62 + i * 0.68, 0.7, w, 0.7, w, if i % 2 == 0 then k.b else k.c)
	end
	k.box(0, 0.62, -0.26, 0.42, 0.66, 0.1, rgb(112, 78, 56), 0, 0, 0, WOOD)
	k.o(0, 1.98, -0.05, 0.3, 0.34, 0.1, k.d, 0, 0, 0, k.neon)
	k.cyl(0, 3.08, 0.7, 1.75, 0.16, 1.75, rgb(62, 56, 80), 0, 0, 0, METAL)
	k.cyl(0, 3.48, 0.7, 0.85, 0.7, 0.85, k.d, 0, 0, 0, k.neon)
	k.o(0, 3.95, 0.7, 1.4, 0.95, 1.4, k.c)
	k.o(0, 4.45, 0.7, 0.24, 0.3, 0.24, k.gold, 0, 0, 0, METAL)
	for side = -1, 1, 2 do -- its beam
		k.o(side * 1.5, 3.48, 0.7, 2.2, 0.5, 0.5, k.d, 0, 0, side * 4, k.neon, 0.72)
	end
end
L["Captain Whale"] = function(k)
	local h = R.fish(k, { size = 2.4, len = 3, y = 0.7, tall = 0.86, fluke = "flat", fins = { k.a, k.light(k.a, 0.2) }, face = { eye = 1.15, wide = 0.7, up = 0 } })
	local wood, pale = rgb(150, 98, 62), rgb(222, 176, 120)
	k.o(0, h.top - 0.02, 0.35, 1.9, 0.62, 2.3, wood, 0, 0, 0, WOOD) -- a deck on its back
	k.o(0, h.top + 0.18, 0.35, 1.66, 0.4, 2.05, pale, 0, 0, 0, WOOD)
	for i = 0, 5 do
		local t = i / 6 * math.pi * 2 + 0.5
		k.cyl(math.cos(t) * 0.88, h.top + 0.42, 0.35 + math.sin(t) * 1.08, 0.12, 0.5, 0.12, k.white)
	end
	R.rod(k, v(0, h.top, 0.45), v(0, h.top + 2.4, 0.45), 0.16, wood, WOOD)
	k.o(0, h.top + 1.35, 0.28, 1.75, 1.25, 0.3, k.b, 8)
	k.box(0, h.top + 2, 0.4, 1.8, 0.12, 0.12, wood, 0, 0, 0, WOOD)
	k.box(0, h.top + 0.78, 0.4, 1.5, 0.1, 0.1, wood, 0, 0, 0, WOOD)
	R.star(k, 0, h.top + 1.38, 0.1, 0.66, k.d)
	k.box(0.3, h.top + 2.5, 0.5, 0.62, 0.32, 0.06, rgb(232, 74, 74))
	k.o(0, h.top + 0.1, -0.95, 1.2, 0.5, 0.95, k.c, -14) -- the hat
	k.o(0, h.top + 0.32, -0.88, 1.42, 0.42, 0.9, k.white, -14)
	k.o(0, h.top + 0.04, -1.36, 0.9, 0.12, 0.5, k.c, 6)
	k.o(0, h.top + 0.26, -1.34, 0.3, 0.3, 0.14, k.gold, 0, 0, 0, METAL)
	k.o(0.55, 0.42, h.front - 0.16, 0.16, 0.16, 0.7, rgb(110, 74, 48), 14, -14) -- a pipe that blows bubbles
	k.o(0.68, 0.62, h.front - 0.5, 0.3, 0.4, 0.3, rgb(110, 74, 48))
	for i = 0, 2 do
		k.o(0.72 + i * 0.16, 1.02 + i * 0.42, h.front - 0.52 - i * 0.08, 0.24 + i * 0.1, 0.24 + i * 0.1, 0.24 + i * 0.1, rgb(190, 240, 255), 0, 0, 0, GLASS, 0.25)
	end
end
return L
