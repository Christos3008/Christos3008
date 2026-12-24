-- World 2, Dreamtide: how the pets of islands 13 to 24 are drawn. See PetRig for the shared bodies.
local R = require(script.Parent.PetRig)
local v, rgb = Vector3.new, Color3.fromRGB
local METAL, GLASS, WOOD, BRICK = Enum.Material.Metal, Enum.Material.Glass, Enum.Material.Wood, Enum.Material.Slate
local L = {}

-- 13 Blossom Court
L["Dango Mouse"] = function(k)
	local h = R.biped(k, { girth = 1.2, tall = 1.15, leg = 0.35, head = 1.6, ears = "round", arms = "hold", tail = "tuft", tip = k.c })
	k.box(0.85, 1, -0.95, 0.1, 2.6, 0.1, rgb(214, 170, 110), 0, 0, -8, WOOD)
	for i, tone in { k.d, k.white, k.c } do
		k.o(0.78 + i * 0.09, 0.5 + i * 0.55, -0.95, 0.58, 0.54, 0.58, tone)
	end
	k.flower(-0.55, h.top - 0.1, h.front + 0.45, 0.9, k.c, -20)
end
L["Paper Lantern"] = function(k)
	for i = -3, 3 do
		k.o(0, 0.9 + i * 0.27, 0, 2.3 - i * i * 0.13, 0.42, 2.3 - i * i * 0.13, if i % 2 == 0 then k.a else k.dark(k.a, 0.14))
	end
	k.o(0, 0.9, 0, 1.6, 1.9, 1.6, k.d, 0, 0, 0, k.neon)
	k.face(0, 0.9, 0, 2.32, 2.3, 2.32, { eye = 1.15 })
	k.o(0, 1.85, 0, 1.15, 0.24, 1.15, k.c)
	k.o(0, -0.05, 0, 1.15, 0.24, 1.15, k.c)
	k.hoop(0, 2.2, 0, 0.32, 0.1, "front", k.d, METAL, nil, 9)
	k.chain(4, v(0, -0.1, 0), v(0, -0.6, 0), v(0.1, -1, 0), 0.2, 0.3, { k.d, k.a })
	k.oo(1.3, 0.9, -0.1, 0.5, 0.3, 0.3, k.b)
end
L["Tanuki"] = function(k)
	local h = R.biped(k, { girth = 1.75, tall = 1.55, leg = 0.35, head = 1.55, ears = "round", ear = k.c, snout = "dog", arms = "down", tail = "bushy", tip = k.c })
	k.oo(0.34, h.y + 0.03, h.front + 0.14, 0.62, 0.5, 0.3, k.c, 0, 0, -18)
	k.oo(0.34, h.y + 0.07, h.front - 0.03, 0.24, 0.3, 0.2, k.white)
	k.oo(0.34, h.y + 0.07, h.front - 0.12, 0.14, 0.2, 0.1, k.black)
	k.o(0, h.top + 0.14, h.z, 1.05, 0.12, 0.66, k.d, 0, 20, 8)
	k.o(0.38, h.top + 0.22, h.z - 0.1, 0.4, 0.08, 0.1, k.dark(k.d))
	k.o(1.35, -0.45, -0.3, 0.7, 0.85, 0.7, k.b)
	k.o(1.35, 0.02, -0.3, 0.32, 0.4, 0.32, k.b)
end
L["Ronin Frog"] = function(k)
	local h = R.biped(
		k,
		{ girth = 1.35, tall = 1.2, leg = 0.45, suit = k.c, belly = k.c, head = 1.7, deep = 0.9, snout = "none", hand = k.a, feet = k.a, arms = "hold", face = { eye = 0.01, blush = false } }
	)
	k.oo(0.48, h.top - 0.05, h.z - 0.3, 0.66, 0.66, 0.6, k.a)
	k.oo(0.5, h.top, h.z - 0.58, 0.4, 0.44, 0.2, k.black)
	k.oo(0.56, h.top + 0.1, h.z - 0.68, 0.14, 0.16, 0.08, k.white)
	k.o(0, 0.35, -0.38, 0.45, 0.8, 0.2, k.b)
	for i = 0, 3 do -- a wide straw hat
		k.o(0, h.top + 0.28 + i * 0.16, h.z + 0.12, 2.5 - i * 0.62, 0.24, 2.4 - i * 0.6, if i % 2 == 0 then k.d else k.light(k.d, 0.25))
	end
	R.sword(k, 1.05, 0.25, -0.75, 1.1, nil, k.black)
	k.box(-0.85, -0.1, 0.4, 0.12, 0.12, 1.9, k.dark(k.c), 25, 12)
end
L["Festival Kirin"] = function(k)
	local h = R.beast(k, { girth = 1.15, len = 1.8, leg = 0.95, legw = 0.3, neck = 1.35, reach = 0.2, head = 1.25, ears = "leaf", snout = "dog", hoof = k.d, tail = "bushy", tip = k.d })
	k.chain(6, v(0, h.top, h.z + 0.1), v(0, 1.8, 0.35), v(0, 0.8, 0.7), 0.5, 0.42, { k.c, k.light(k.c), k.d })
	k.chains(5, v(0.2, h.top - 0.05, h.z), v(0.5, h.top + 0.5, h.z), v(0.35, h.top + 1.1, h.z + 0.2), 0.17, 0.09, k.gold)
	for i = 0, 3 do
		k.oo(0.52, 0.6 + (i % 2) * 0.22, 0.05 + i * 0.36, 0.14, 0.24, 0.24, k.d)
	end
	k.o(0, 0.62, 0.55, 1.32, 0.9, 0.7, k.c)
	k.oo(0.66, 0.35, 0.55, 0.12, 0.6, 0.6, k.gold)
	for _, z in { 0, 1 } do
		R.flame(k, 0.36, -0.85, z, 0.42, { k.c, k.d })
		R.flame(k, -0.36, -0.85, z, 0.42, { k.c, k.d })
	end
end
L["Oni Brute"] = function(k)
	local h = R.biped(
		k,
		{
			girth = 1.9,
			tall = 1.7,
			leg = 0.55,
			armw = 0.6,
			belly = k.light(k.a, 0.15),
			head = 1.45,
			snout = "none",
			arms = "out",
			legs = k.d,
			feet = k.a,
			face = { glow = k.d, lid = k.c, mouth = "none", blush = false },
		}
	)
	k.oo(0.28, h.y - 0.35, h.front + 0.05, 0.2, 0.5, 0.18, k.white, 0, 0, 8)
	k.o(0, h.y - 0.42, h.front + 0.1, 0.75, 0.2, 0.2, k.c)
	R.horns(k, h, "bull", k.b, 1.1)
	for i = -2, 2 do
		k.o(i * 0.26, h.top + 0.05, h.z + 0.15, 0.42, 0.75, 0.6, k.c, -14, 0, -i * 20)
	end
	k.o(0, -0.45, 0.12, 2, 0.6, 1.6, k.d)
	for i = -1, 1 do
		k.box(i * 0.5, -0.42, -0.72, 0.2, 0.42, 0.06, k.c, 0, 0, i * 12)
	end
	k.box(2.25, 0.9, -0.45, 0.62, 2.9, 0.62, k.c, 0, 20, 8, METAL)
	for i = 0, 5 do
		k.box(2.2 + i * 0.035, 0.3 + i * 0.36, -0.45, 0.85, 0.16, 0.16, k.gold, 0, i * 50, 8, METAL)
	end
end
L["Shogun Beetle"] = function(k)
	k.o(0, 0.35, 0.65, 2.2, 1.7, 2.3, k.a, 0, 0, 0, METAL)
	k.oo(0.52, 0.6, 0.75, 1.1, 1.45, 2.2, k.b, 0, 0, 0, METAL)
	k.box(0, 1.32, 0.75, 0.09, 0.14, 1.9, k.c, 0, 0, 0, METAL)
	local h = R.head(k, 0, 0.45, -0.65, 1.55, { snout = "none", face = { glow = k.c, lid = k.a, mouth = "none", blush = false } })
	R.helmet(k, h, k.b, k.c)
	k.chains(6, v(0.35, h.top, -0.8), v(1.2, h.top + 0.6, -1.1), v(0.5, h.top + 1.6, -1.2), 0.24, 0.1, k.c, METAL)
	k.chain(6, v(0, h.top - 0.1, -1), v(0, h.top + 0.6, -2), v(0, h.top + 1.9, -1.9), 0.42, 0.3, k.a)
	k.oo(0.3, h.top + 1.95, -1.9, 0.55, 0.24, 0.24, k.a, 0, 0, 35)
	for i = 0, 2 do
		k.chains(4, v(0.9, 0, -0.1 + i * 0.6), v(1.8, 0.4, -0.3 + i * 0.75), v(1.75, -0.95, -0.35 + i * 0.85), 0.32, 0.2, { k.a, k.c })
	end
	k.box(0, 2, 1.55, 0.1, 2.6, 0.1, k.dark(k.c), 0, 0, 0, WOOD)
	k.box(0.45, 2.7, 1.55, 0.85, 1.1, 0.07, k.d)
	k.o(0.45, 2.7, 1.5, 0.5, 0.5, 0.08, k.b)
end
L["Sakura Dragon"] = function(k)
	local h = R.head(k, 0, 2.7, -0.9, 1.35, { snout = "croc", face = { iris = k.d, lid = k.c, blush = false } })
	k.chain(7, v(0, 2.5, -0.5), v(0.3, 2.6, 0.9), v(1.4, 1.5, 0.7), 0.95, 0.95, { k.a, k.light(k.a, 0.3) })
	k.chain(9, v(1.4, 1.4, 0.7), v(1.3, -0.6, 0.3), v(-1.2, 0.4, 0.3), 0.95, 0.75, { k.a, k.light(k.a, 0.3) })
	k.chain(7, v(-1.2, 0.4, 0.3), v(-2.4, 1.2, 0.6), v(-1.5, -0.7, 1.2), 0.72, 0.24, { k.a, k.light(k.a, 0.3) })
	k.chains(5, v(0.3, h.top - 0.1, -0.7), v(0.9, h.top + 0.6, -0.5), v(0.8, h.top + 1.4, -0.2), 0.18, 0.1, rgb(150, 100, 80))
	for i, p in { v(0.8, 3.9, -0.4), v(-0.8, 3.9, -0.4), v(1.2, 3.5, -0.4), v(-1.2, 3.5, -0.4), v(1.7, 2, 0.4), v(-1.5, 0.95, 0.1), v(0.2, 0.75, -0.2), v(-1.45, -0.75, 1) } do
		k.flower(p.X, p.Y, p.Z, if i < 5 then 1 else 1.3, if i % 2 == 0 then k.b else k.c, 0, i * 20)
	end
	R.mane(k, h, { k.c, k.b, k.a }, 1.15, 12)
	k.chains(4, v(0.4, 2.5, -1.9), v(1.3, 2.3, -2.2), v(1.6, 1.5, -1.8), 0.1, 0.06, k.c)
	R.orbit(k, 0.4, 2.4, 3, 0.24, { k.b, k.c }, 0.6)
end

-- 14 Primal Jungle
L["Hatchling"] = function(k)
	k.o(0, -0.2, 0.1, 2, 1.6, 1.9, k.b)
	k.ring(0, 0.25, 0.1, 0.82, 9, "flat", function(x, y, z, a)
		k.box(x, y, z, 0.12, 0.5, 0.5, k.b, 45, a)
	end)
	k.oo(0.6, -0.3, -0.62, 0.42, 0.36, 0.16, k.a)
	k.o(-0.2, -0.65, -0.75, 0.32, 0.26, 0.16, k.a)
	local h = R.head(k, 0, 0.95, -0.05, 1.55, { snout = "none", face = { eye = 1.15 } })
	for i = -1, 1 do
		k.o(0, h.top - 0.05 - math.abs(i) * 0.08, 0.05 + i * 0.42, 0.2, 0.42, 0.34, k.d)
	end
	k.o(0.3, h.top + 0.05, -0.25, 0.8, 0.36, 0.75, k.b, 0, 20, 14)
	k.oo(0.75, 0.35, -0.55, 0.26, 0.36, 0.26, k.a)
end
L["Dodo"] = function(k)
	local h = R.bird(
		k,
		{ size = 1.9, wing = { k.d, k.light(k.d) }, legs = k.c, tail = 4, tailLong = 0.9, tailColor = { k.white, k.b }, head = 1.4, neck = 0.25, snout = "none", face = { mouth = "none", eye = 1.1 } }
	)
	k.chain(4, v(0, h.y - 0.1, h.front - 0.05), v(0, h.y, h.front - 0.8), v(0, h.y - 0.45, h.front - 1), 0.58, 0.36, k.c)
	k.o(0, h.y + 0.05, h.front - 0.05, 0.85, 0.75, 0.3, k.b)
	k.fan(0, h.top - 0.1, h.z, 3, 0.7, 0.2, -25, 25, { k.a, k.d })
end
L["Tricera-Tot"] = function(k)
	local h = R.beast(k, { girth = 1.6, len = 2, leg = 0.5, head = 1.55, reach = 0.35, snout = "none", tail = "thick", hoof = k.b, face = { mouth = "none" } })
	k.o(0, h.y + 0.35, h.z + 0.5, 2.7, 2.3, 0.42, k.c, -14)
	k.o(0, h.y + 0.35, h.z + 0.36, 2.2, 1.85, 0.4, k.d, -14)
	for i = 0, 6 do
		local t = math.rad(-90 + i * 30)
		k.o(math.sin(t) * 1.32, h.y + 0.4 + math.cos(t) * 1.15, h.z + 0.45, 0.36, 0.36, 0.3, k.b)
	end
	k.chains(5, v(0.36, h.top - 0.2, h.front + 0.3), v(0.5, h.top + 0.45, h.front - 0.1), v(0.45, h.top + 0.6, h.front - 0.75), 0.27, 0.1, k.b)
	k.o(0, h.y - 0.15, h.front - 0.1, 0.62, 0.55, 0.6, k.c)
	k.o(0, h.y + 0.18, h.front - 0.25, 0.2, 0.5, 0.2, k.b, -20)
	for i = 0, 2 do
		k.oo(0.72, 0.5, 0.2 + i * 0.5, 0.2, 0.3, 0.3, k.c)
	end
end
L["Raptor Scout"] = function(k)
	k.o(0, 0.55, 0.4, 1.05, 1.1, 1.8, k.a, 12)
	k.o(0, 0.45, 0.2, 0.85, 0.9, 1.5, k.b, 12)
	k.chains(3, v(0.35, 0.3, 0.6), v(0.6, -0.2, 0.2), v(0.42, -0.6, 0.6), 0.55, 0.28, k.a)
	k.oo(0.42, -0.88, 0.2, 0.42, 0.24, 0.85, k.c)
	k.oo(0.3, -0.7, -0.2, 0.12, 0.42, 0.14, k.white, -30)
	k.chain(8, v(0, 0.6, 1.1), v(0, 0.7, 2.2), v(0.4, 1.4, 2.9), 0.7, 0.2, { k.a, k.a, k.c })
	k.chains(3, v(0.45, 0.6, -0.3), v(0.75, 0.3, -0.6), v(0.6, 0.4, -0.95), 0.24, 0.18, k.a)
	k.chain(4, v(0, 0.9, -0.3), v(0, 1.4, -0.4), v(0, 1.7, -0.7), 0.7, 0.6, k.a)
	local h = R.head(k, 0, 2, -0.9, 1.25, { snout = "croc", face = { glow = k.d, lid = k.c, blush = false } })
	k.fan(0, h.top - 0.15, h.z + 0.3, 6, 1.1, 0.26, 0, 110, { k.d, k.c }, { sweep = 90 })
	k.o(0, 1.5, -0.55, 0.95, 0.34, 0.95, k.d)
	k.oo(0.62, 0.65, 0.6, 0.12, 0.5, 0.2, k.c, 20)
	k.oo(0.6, 0.6, 1.05, 0.12, 0.45, 0.2, k.c, 20)
end
L["Sabertooth"] = function(k)
	local h = R.beast(
		k,
		{
			girth = 1.55,
			len = 2.1,
			leg = 0.7,
			legw = 0.55,
			head = 1.8,
			reach = 0.15,
			ears = "round",
			inner = k.b,
			snout = "dog",
			tail = "stub",
			hoof = k.b,
			face = { iris = k.white, lid = k.c, blush = false },
		}
	)
	k.oo(0.3, h.y - 0.75, h.front - 0.3, 0.24, 1.05, 0.26, k.white, 8)
	for i = 0, 2 do
		k.oo(0.72, 0.62 - (i % 2) * 0.2, 0 + i * 0.5, 0.2, 0.55, 0.2, k.c, 0, 0, 12)
		k.o(0, h.top - 0.1 - i * 0.04, h.z - 0.35 + i * 0.32, 0.8 - i * 0.12, 0.16, 0.16, k.c)
	end
	R.mane(k, h, { k.a, k.c }, 1.05, 11)
	k.oo(0.72, h.y - 0.35, h.z, 0.42, 0.7, 0.6, k.b)
end
L["Sky Pteranodon"] = function(k)
	k.o(0, 0.6, 0.3, 1.05, 1.1, 1.7, k.a, -10)
	k.o(0, 0.5, 0.1, 0.85, 0.9, 1.4, k.b, -10)
	k.batwings(0.4, 0.95, 0.35, 2.5, k.c, k.a, 14)
	k.chain(4, v(0, 1, -0.3), v(0, 1.5, -0.3), v(0, 1.75, -0.6), 0.5, 0.45, k.a)
	k.o(0, 2, -0.75, 0.95, 0.85, 1, k.a)
	k.face(0, 2, -0.75, 0.95, 0.85, 1, { glow = k.d, lid = k.c, mouth = "none", blush = false, eye = 0.75 })
	k.chain(5, v(0, 1.9, -1.1), v(0, 1.85, -1.8), v(0, 1.7, -2.6), 0.5, 0.14, k.d)
	k.chain(5, v(0, 2.15, -0.4), v(0, 2.6, 0.2), v(0, 3.1, 1), 0.5, 0.18, { k.d, k.c })
	k.oo(0.3, -0.4, 0.5, 0.24, 0.9, 0.28, k.c)
	k.oo(0.3, -0.88, 0.3, 0.36, 0.16, 0.6, k.c)
	k.chain(3, v(0, 0.3, 1.1), v(0, 0.1, 1.6), v(0, 0.2, 2), 0.36, 0.14, k.a)
end
L["Spino Tyrant"] = function(k)
	k.o(0, 0.5, 0.6, 1.6, 1.5, 2.3, k.a, 6)
	k.o(0, 0.35, 0.35, 1.3, 1.25, 1.9, k.b, 6)
	k.chains(3, v(0.55, 0.2, 0.7), v(0.85, -0.3, 0.3), v(0.62, -0.65, 0.7), 0.75, 0.42, k.a)
	k.oo(0.62, -0.88, 0.35, 0.6, 0.26, 1, k.d)
	k.chain(8, v(0, 0.45, 1.5), v(0, 0.1, 2.9), v(1, -0.1, 3.3), 0.95, 0.2, { k.a, k.d })
	for i = -4, 4 do -- the sail
		k.o(0, 1.45 + (1 - (i / 4.6) ^ 2) * 0.85, 0.65 + i * 0.27, 0.2, 2.1 - math.abs(i) * 0.24, 0.36, if i % 2 == 0 then k.c else k.d, i * 5)
	end
	k.chains(3, v(0.7, 0.6, -0.2), v(1.1, 0.2, -0.6), v(0.85, 0.2, -1.05), 0.36, 0.24, k.a)
	k.chain(4, v(0, 0.9, -0.3), v(0, 1.5, -0.4), v(0, 1.9, -0.8), 0.95, 0.75, k.a)
	local h = R.head(k, 0, 2.1, -1.05, 1.35, { snout = "croc", face = { glow = k.c, lid = k.d, blush = false } })
	k.chain(3, v(0, h.top - 0.1, h.z - 0.3), v(0, h.top + 0.35, h.z), v(0, h.top + 0.3, h.z + 0.35), 0.24, 0.3, k.c)
end
L["Primeval Rex"] = function(k)
	k.o(0, 0.7, 0.8, 2, 1.9, 2.5, k.a, 14)
	k.o(0, 0.5, 0.5, 1.65, 1.6, 2.1, k.b, 14)
	k.chains(3, v(0.7, 0.3, 0.9), v(1.15, -0.2, 0.4), v(0.8, -0.6, 0.9), 0.95, 0.52, k.a)
	k.oo(0.8, -0.86, 0.45, 0.78, 0.3, 1.2, k.c)
	k.chain(8, v(0, 0.6, 1.9), v(0, 0.6, 3.4), v(1.2, 0.9, 3.7), 1.2, 0.22, { k.a, k.dark(k.a) })
	k.chains(3, v(0.8, 0.9, -0.2), v(1.15, 0.5, -0.5), v(0.95, 0.65, -0.85), 0.32, 0.22, k.a)
	k.chain(4, v(0, 1.2, -0.1), v(0, 1.9, -0.3), v(0, 2.2, -0.7), 1.3, 1.15, k.a)
	local h = R.head(k, 0, 2.55, -1, 1.85, { snout = "croc", oval = 0.95, face = { glow = k.d, lid = k.c, blush = false } })
	R.crown(k, h)
	for i = 0, 6 do
		local t = i / 6
		k.box(0, 3.1 - t * 1.7 - (if i > 4 then 0.1 else 0), -0.1 + t * 2.4, 0.3, 0.8 - t * 0.3, 0.42, if i % 2 == 0 then k.d else k.c, 35, 0, 0, k.neon)
	end
	for i = 0, 3 do
		k.oo(0.98 - i * 0.05, 1.15 - (i % 2) * 0.35, 0.3 + i * 0.5, 0.14, 0.6, 0.2, k.d, 24, 0, 0, k.neon)
	end
end

-- 15 Plunder Bay
L["Deckhand Rat"] = function(k)
	local h = R.biped(
		k,
		{ girth = 1.1, tall = 1.2, leg = 0.4, suit = k.d, belly = false, legs = rgb(70, 90, 150), head = 1.5, ears = "round", snout = "dog", nose = k.pink, arms = "up", tail = "tuft", tip = k.b }
	)
	for i = 0, 2 do
		k.o(0, 0.35 - i * 0.32, 0.13, 1.13 - math.abs(i - 1) * 0.12, 0.16, 0.94 - math.abs(i - 1) * 0.1, k.c)
	end
	k.o(0, h.top - 0.12, h.z, 1.4, 0.5, 1.3, k.c)
	k.oo(0.001, h.top - 0.2, h.z + 0.75, 0.6, 0.22, 0.3, k.c, 0, 40)
	R.sword(k, 0.98, 1.05, -0.2, 0.7)
end
L["Powder Parrot"] = function(k)
	local h = R.bird(k, { size = 1.5, wing = { k.c, k.b }, legs = k.d, tail = 4, tailLong = 1.5, tailColor = { k.a, k.c, k.b }, head = 1.3, nose = k.b })
	k.oo(0.3, h.y + 0.08, h.front + 0.14, 0.52, 0.55, 0.24, k.white)
	k.oo(0.3, h.y + 0.08, h.front - 0.02, 0.26, 0.34, 0.14, k.black)
	R.brim(k, h, k.d, 1.25)
	k.o(0, h.top + 0.12, h.z, 1.05, 0.62, 0.95, k.d)
	k.oo(0.5, h.top + 0.1, h.z - 0.4, 0.85, 0.42, 0.24, k.d, 0, 0, 22)
	k.o(0, h.top + 0.18, h.front + 0.12, 0.3, 0.3, 0.12, k.white)
	k.o(1.15, -0.4, -0.35, 0.85, 1.05, 0.85, rgb(130, 86, 52), 0, 0, 0, WOOD)
	k.o(1.15, 0.15, -0.35, 0.5, 0.2, 0.5, k.d)
end
L["Barrel Crab"] = function(k)
	k.o(0, -0.1, 0, 2.2, 1.2, 1.6, k.a)
	k.face(0, -0.05, 0, 2.2, 1.2, 1.6, { eye = 0.01, wide = 0.3 })
	k.oo(0.42, 0.62, -0.5, 0.16, 0.7, 0.16, k.a)
	k.oo(0.42, 1.05, -0.55, 0.52, 0.56, 0.5, k.white)
	k.oo(0.42, 1.05, -0.76, 0.26, 0.36, 0.16, k.black)
	for i = -2, 2 do -- the barrel on its back
		k.o(0, 0.95 + i * 0.36, 0.55, 1.95 - i * i * 0.1, 0.5, 1.95 - i * i * 0.1, if i % 2 == 0 then k.b else k.light(k.b, 0.12), 12, 0, 0, WOOD)
	end
	for _, y in { 0.55, 1.4 } do
		k.o(0, y, 0.55, 1.95, 0.16, 1.95, k.c, 12, 0, 0, METAL)
	end
	k.o(0, 1.75, 0.6, 1.3, 0.3, 1.3, k.d, 12, 0, 0, METAL)
	k.oo(0.3, 1.95, 0.4, 0.34, 0.1, 0.34, k.d, 30, 0, 0, METAL)
	k.chains(3, v(1, -0.05, -0.3), v(1.7, 0, -0.6), v(1.6, 0.5, -0.9), 0.3, 0.3, k.a)
	k.oo(1.45, 0.95, -1, 0.42, 0.85, 0.46, k.a, 0, 0, 14)
	k.oo(1.9, 0.9, -1, 0.34, 0.75, 0.42, k.a, 0, 0, -16)
	for i = 0, 2 do
		k.chains(3, v(0.9, -0.35, 0 + i * 0.3), v(1.6, 0, i * 0.5), v(1.6, -0.95, 0 + i * 0.55), 0.24, 0.15, k.dark(k.a))
	end
end
L["Treasure Mimic"] = function(k)
	k.box(0, -0.35, 0.3, 2.7, 1.3, 1.9, k.a, 0, 0, 0, WOOD)
	k.box(0, 1.25, 0.95, 2.7, 0.65, 1.9, k.a, -38, 0, 0, WOOD)
	k.box(0, 1.6, 0.88, 2.5, 0.42, 1.5, k.light(k.a, 0.12), -38, 0, 0, WOOD)
	for _, x in { -1, 1 } do
		k.box(x, -0.35, 0.3, 0.34, 1.36, 1.98, k.b, 0, 0, 0, METAL)
		k.box(x, 1.3, 0.96, 0.34, 0.8, 1.98, k.b, -38, 0, 0, METAL)
	end
	k.box(0, 0.35, 0.4, 2.4, 0.2, 1.6, k.d)
	for i = 0, 7 do
		k.o(-1 + i * 0.29, 0.45 + (i * 3 % 4) * 0.1, 0.5 + (i * 5 % 3) * 0.25, 0.42, 0.16, 0.42, k.b, 20, i * 40, 10, METAL)
	end
	for i = -3, 3 do
		k.o(i * 0.36, 0.48, -0.6, 0.24, 0.5, 0.2, k.white)
		k.o((i - 0.5) * 0.34, 0.82, 0.02, 0.22, 0.45, 0.2, k.white, -38)
	end
	k.chain(5, v(0, 0.35, -0.3), v(0, 0.35, -1.2), v(0.2, -0.65, -1.3), 0.62, 0.5, k.c, nil, 0.5)
	k.oo(0.55, 1.55, 0.05, 0.62, 0.66, 0.5, k.white)
	k.oo(0.5, 1.52, -0.18, 0.32, 0.42, 0.2, k.black)
	k.box(0, -0.2, -0.7, 0.5, 0.6, 0.14, k.b, 0, 0, 0, METAL)
	k.o(0.7, 0.75, 0.75, 0.36, 0.36, 0.36, rgb(90, 220, 255), 0, 0, 0, k.neon)
	k.o(-0.6, 0.75, 0.7, 0.36, 0.36, 0.36, k.c, 0, 0, 0, k.neon)
end
L["Captain Shark"] = function(k)
	local h = R.biped(
		k,
		{
			girth = 1.55,
			tall = 1.6,
			leg = 0.45,
			suit = k.c,
			belly = k.b,
			legs = k.c,
			head = 1.8,
			snout = "none",
			arms = "hold",
			hand = k.a,
			face = { mouth = "none", iris = k.white, lid = k.dark(k.a), blush = false },
		}
	)
	k.o(0, h.y - 0.05, h.front - 0.1, 1.2, 0.85, 1, k.a)
	k.o(0, h.y - 0.36, h.front - 0.05, 1.05, 0.42, 0.95, k.b)
	for i = -2, 2 do
		k.o(i * 0.2, h.y - 0.2, h.front - 0.5 + math.abs(i) * 0.09, 0.15, 0.28, 0.13, k.white)
	end
	k.o(0, h.y, h.z + 1, 0.2, 1.1, 0.8, k.a, -30)
	R.eyepatch(k, h, k.black)
	k.o(0, h.top + 0.12, h.z, 2.2, 0.55, 1, k.c)
	k.oo(0.75, h.top + 0.36, h.z, 1.2, 0.7, 0.42, k.c, 0, 0, 26)
	k.o(0, h.top + 0.42, h.z - 0.18, 0.5, 0.5, 0.3, k.white)
	k.box(0, 0.75, -0.55, 0.35, 0.9, 0.1, k.gold)
	k.oo(0.42, 0.45, -0.55, 0.16, 0.16, 0.12, k.gold)
	R.cape(k, 1.05, 1.9, 1.9, k.d, k.dark(k.d))
	k.chain(5, v(-1.05, 0.35, -0.9), v(-1.05, 0.95, -1.05), v(-1.45, 0.6, -1.05), 0.13, 0.1, k.light(k.a), METAL)
	R.sword(k, 1.1, 0.4, -0.85, 1.2)
end
L["Cannon Whale"] = function(k)
	local f = R.fish(k, { size = 2.3, len = 3.2, tall = 0.85, fluke = "flat", fins = { k.a, k.a }, y = 0.4, face = { eye = 0.9, wide = 0.62, up = 0 } })
	for _, z in { -0.35, 0.55, 1.35 } do
		k.o(0, f.y, z, 2.36 - math.abs(z - 0.4) * 0.35, 1.98 - math.abs(z - 0.4) * 0.3, 0.2, k.c, 0, 0, 0, METAL)
	end
	k.chain(5, v(0, f.top + 0.35, 1), v(0, f.top + 0.5, 0.2), v(0, f.top + 0.75, -0.9), 0.95, 0.75, k.c, METAL)
	k.o(0, f.top + 0.8, -1.12, 0.95, 0.95, 0.34, k.c, 10, 0, 0, METAL)
	k.o(0, f.top + 0.82, -1.24, 0.6, 0.6, 0.26, k.d, 10, 0, 0, k.neon)
	k.oo(0.62, f.top + 0.15, 0.55, 0.3, 0.95, 0.95, k.dark(k.d, 0.4), 0, 0, 0, WOOD)
	k.chain(3, v(0, f.top + 0.6, 1.4), v(0, f.top + 1, 1.5), v(0.1, f.top + 1.2, 1.4), 0.1, 0.1, k.white)
	k.o(0.1, f.top + 1.3, 1.4, 0.34, 0.34, 0.34, k.d, 0, 0, 0, k.neon)
end
L["Ghost Galleon"] = function(k)
	k.o(0, 0, 0.4, 2.1, 1.5, 3.6, k.c, 0, 0, 0, WOOD)
	k.o(0, 0.35, 0.4, 2.3, 0.4, 3.8, k.a, 0, 0, 0, k.neon)
	k.box(0, 0.6, 1.6, 1.8, 0.9, 1, k.c, 0, 0, 0, WOOD)
	k.box(0, 1.1, 1.6, 2, 0.16, 1.2, k.a, 0, 0, 0, k.neon)
	k.oo(0.42, 0.1, -1.05, 0.5, 0.42, 0.3, k.d, 0, 20, -14, k.neon)
	for i = -2, 2 do
		k.o(i * 0.25, -0.35 + math.abs(i) * 0.07, -1.15 + math.abs(i) * 0.12, 0.18, 0.34, 0.16, k.b)
	end
	k.chain(4, v(0, 0.5, -1.2), v(0, 0.8, -1.8), v(0, 1.2, -2.4), 0.22, 0.12, k.c, WOOD)
	for i, z in { -0.6, 0.6, 1.55 } do
		local tall = 3 - math.abs(i - 2) * 0.6
		k.box(0, 0.4 + tall / 2, z, 0.17, tall, 0.17, k.c, 0, 0, 0, WOOD)
		k.o(0, 0.75 + tall * 0.42, z - 0.16, 1.9, tall * 0.42, 0.42, k.b, 0, 0, 0, GLASS, 0.25)
		k.o(0, 0.65 + tall * 0.78, z - 0.12, 1.3, tall * 0.28, 0.34, k.a, 0, 0, 0, GLASS, 0.2)
	end
	k.o(0, 2.05, 0.3, 0.6, 0.6, 0.12, k.c)
	k.box(0.35, 3.75, 0.6, 0.6, 0.4, 0.06, k.a, 0, 0, 0, k.neon)
	for i = 0, 2 do
		k.oo(1.02 - i * 0.04, 0, -0.2 + i * 0.6, 0.24, 0.34, 0.34, k.d, 0, 0, 0, k.neon)
	end
	k.ring(0, -0.8, 0.4, 1.7, 8, "flat", function(x, y, z)
		k.o(x, y, z, 1.1, 0.3, 0.9, k.b, 0, 0, 0, GLASS, 0.45)
	end)
end
L["Cursed Admiral"] = function(k)
	k.o(0, 0.75, 0.25, 1.75, 1.7, 1.35, k.c)
	k.box(0, 0.75, -0.42, 0.5, 1.4, 0.14, k.b)
	k.oo(0.4, 1.1, -0.45, 0.2, 0.2, 0.14, k.d, 0, 0, 0, METAL)
	k.oo(0.42, 0.6, -0.48, 0.2, 0.2, 0.14, k.d, 0, 0, 0, METAL)
	k.oo(0.95, 1.45, 0.2, 0.75, 0.24, 0.75, k.d, 0, 0, -8, METAL)
	for i = 0, 6 do
		local t = (i + 0.5) / 7 * math.pi * 2
		k.chain(
			5,
			v(math.cos(t) * 0.5, 0, 0.25 + math.sin(t) * 0.4),
			v(math.cos(t) * 1.3, -0.8, 0.25 + math.sin(t)),
			v(math.cos(t) * 1.75, -0.5 - i % 2 * 0.35, 0.2 + math.sin(t) * 1.4),
			0.55,
			0.2,
			{ k.a, k.dark(k.a, 0.12) }
		)
	end
	local h = R.head(k, 0, 2.2, 0, 1.7, { snout = "none", oval = 0.95, face = { glow = k.d, lid = k.dark(k.a), mouth = "none", blush = false } })
	for i = -2, 2 do -- a beard of tentacles
		k.chain(5, v(i * 0.24, 1.9, -0.55), v(i * 0.36, 1.3, -0.95), v(i * 0.42 + 0.1, 0.85 + math.abs(i) * 0.12, -0.7), 0.34, 0.15, { k.a, k.light(k.a, 0.15) })
	end
	k.o(0, h.top + 0.05, h.z, 2.5, 0.42, 1.5, k.c)
	k.oo(0.85, h.top + 0.36, h.z, 1.4, 0.8, 0.5, k.c, 0, 0, 24)
	k.oo(0.85, h.top + 0.68, h.z - 0.02, 1.35, 0.14, 0.55, k.d, 0, 0, 24, METAL)
	R.star(k, 0, h.top + 0.4, h.z - 0.72, 0.8, k.d)
	k.chain(5, v(0.8, 1.2, 0.1), v(1.6, 0.9, 0), v(1.5, 1, -0.8), 0.42, 0.34, k.c)
	R.sword(k, 1.5, 1.1, -0.95, 1.5, k.light(k.a, 0.5), k.d)
	k.chain(5, v(-0.8, 1.2, 0.1), v(-1.6, 0.9, 0), v(-1.6, 1.3, -0.7), 0.42, 0.3, k.c)
	k.o(-1.6, 1.55, -0.75, 0.5, 0.62, 0.5, rgb(150, 255, 210), 0, 0, 0, k.neon)
	R.orbit(k, -0.75, 2.1, 7, 0.2, { rgb(150, 255, 210), k.d })
end

-- 16 Toybox Town
L["Wind-Up Chick"] = function(k)
	k.o(0, 0.35, 0.1, 2.05, 2, 1.95, k.a)
	k.o(0, 0.1, -0.1, 1.6, 1.4, 1.7, k.b)
	k.face(0, 0.55, 0.1, 2.05, 1.9, 1.95, { eye = 1.2, mouth = "none" })
	k.o(0, 0.4, -0.98, 0.42, 0.28, 0.42, k.c)
	k.oo(1.02, 0.25, 0.15, 0.28, 0.85, 0.75, k.dark(k.a, 0.1), 0, 0, 16)
	k.oo(0.42, -0.85, -0.05, 0.55, 0.28, 0.9, k.c)
	k.box(0, 0.45, 1.35, 0.2, 0.2, 0.9, k.d, 0, 0, 0, METAL)
	k.hoop(0.32, 0.45, 1.75, 0.27, 0.15, "front", k.d, METAL, nil, 8)
	k.hoop(-0.32, 0.45, 1.75, 0.27, 0.15, "front", k.d, METAL, nil, 8)
	k.box(0, 0.35, 0.1, 2.1, 0.07, 1.98, k.d, 0, 0, 0, METAL)
	k.fan(0, 1.25, 0, 3, 0.5, 0.2, -30, 30, k.a)
end
L["Rubber Duck"] = function(k)
	k.o(0, -0.15, 0.4, 2.1, 1.5, 2.4, k.a)
	k.oo(0.95, 0.05, 0.55, 0.42, 0.8, 1.35, k.dark(k.a, 0.07), -14)
	k.o(0, 0.35, 1.5, 0.7, 0.9, 0.5, k.a, 40)
	local h = R.head(k, 0, 1.25, -0.35, 1.6, { snout = "bill", nose = k.b, face = { eye = 1.15 } })
	k.fan(0, h.top - 0.1, 0, 3, 0.55, 0.2, -5, 60, k.a, { sweep = 90 })
	k.ring(0, -0.8, 0.4, 1.35, 9, "flat", function(x, y, z, _, i)
		k.o(x, y, z, 0.75, 0.6, 0.75, if i % 2 == 0 then k.c else k.light(k.d, 0.6), 0, 0, 0, GLASS, 0.15)
	end)
	k.o(1.25, 0.5, -0.7, 0.42, 0.42, 0.42, k.d, 0, 0, 0, GLASS, 0.35)
	k.o(-1.3, 1.2, -0.3, 0.3, 0.3, 0.3, k.d, 0, 0, 0, GLASS, 0.35)
end
L["Patchwork Teddy"] = function(k)
	local h = R.biped(
		k,
		{ girth = 1.6, tall = 1.45, leg = 0.45, armw = 0.52, legw = 0.62, head = 1.75, ears = "round", inner = k.b, snout = "dog", arms = "out", hand = k.b, feet = k.b, face = { eye = 0.01 } }
	)
	k.o(0.42, h.y + 0.08, h.front + 0.05, 0.44, 0.44, 0.16, k.black)
	k.box(-0.42, h.y + 0.08, h.front + 0.03, 0.46, 0.1, 0.1, k.black, 0, 0, 45)
	k.box(-0.42, h.y + 0.08, h.front + 0.03, 0.46, 0.1, 0.1, k.black, 0, 0, -45)
	k.box(0.42, 0.3, -0.62, 0.55, 0.55, 0.12, k.c, 0, 0, 12)
	k.box(-0.55, h.top - 0.35, h.front + 0.4, 0.5, 0.42, 0.14, k.d, -30, 0, 10)
	for i = 0, 3 do
		k.box(0, -0.35 + i * 0.28, -0.6, 0.28, 0.06, 0.08, k.dark(k.a, 0.5))
	end
	k.oo(0.34, h.y - 0.75, h.front + 0.35, 0.62, 0.42, 0.24, k.d, 0, 0, 18)
	k.o(0, h.y - 0.75, h.front + 0.28, 0.26, 0.26, 0.26, k.d)
end
L["Jack-in-the-Box"] = function(k)
	k.box(0, -0.15, 0.3, 1.9, 1.7, 1.9, k.a)
	k.box(0, -0.15, 0.3, 1.95, 1.05, 1.95, k.b)
	for _, side in { -1, 1 } do
		k.box(side * 0.4, -0.15, -0.7, 0.34, 0.34, 0.08, k.c, 0, 0, 45)
	end
	k.box(0, 0.9, 1.3, 1.9, 0.14, 1.5, k.a, -62)
	k.box(1.1, -0.1, 0.3, 0.4, 0.13, 0.13, k.d, 0, 0, 0, METAL)
	k.box(1.32, 0.12, 0.3, 0.13, 0.55, 0.13, k.d, 0, 0, 0, METAL)
	k.o(1.32, 0.42, 0.3, 0.28, 0.28, 0.28, k.c)
	for i = 0, 5 do
		k.o(math.sin(i * 1.2) * 0.12, 0.85 + i * 0.17, 0.3 - i * 0.03, 1, 0.13, 1, k.d, 10, 0, 0, METAL)
	end
	local h = R.head(k, 0, 2.35, 0.05, 1.5, { skin = k.d, snout = "none", nose = k.a, face = { eye = 1.05 } })
	k.o(0, h.y - 0.08, h.front - 0.08, 0.34, 0.34, 0.34, k.a)
	k.ring(0, h.y - 0.62, 0.1, 0.62, 9, "flat", function(x, y, z, _, i)
		k.o(x, y, z, 0.5, 0.2, 0.5, if i % 2 == 0 then k.c else k.a)
	end)
	k.chains(4, v(0.35, h.top - 0.1, 0.1), v(1, h.top + 0.7, 0.1), v(1.35, h.top, 0.05), 0.62, 0.24, k.a)
	k.chain(4, v(0, h.top - 0.1, 0.15), v(0, h.top + 0.8, 0.3), v(0.1, h.top + 0.7, 0.85), 0.62, 0.24, k.b)
	k.oo(1.38, h.top - 0.15, 0.05, 0.32, 0.32, 0.32, k.c)
	k.o(0.1, h.top + 0.55, 1, 0.32, 0.32, 0.32, k.c)
end
L["Toy Soldier"] = function(k)
	local h = R.biped(k, { girth = 1.25, tall = 1.55, leg = 0.75, skin = k.b, suit = k.a, belly = false, legs = k.white, feet = k.c, head = 1.25, snout = "none", hand = k.white, arms = "hold" })
	k.box(0, 0.62, -0.45, 1, 0.14, 0.12, k.white, 0, 0, 38)
	k.box(0, 0.62, -0.47, 1, 0.14, 0.12, k.white, 0, 0, -38)
	k.o(0, 0.62, -0.52, 0.28, 0.28, 0.14, k.d, 0, 0, 0, METAL)
	k.oo(0.72, 1.12, 0.12, 0.6, 0.2, 0.5, k.d, 0, 0, 0, METAL)
	k.o(0, 0.02, 0.15, 1.28, 0.24, 1.08, k.c)
	for i = 0, 3 do
		k.o(0, h.top + 0.05 + i * 0.38, h.z + 0.05, 1.2 - i * 0.03, 0.62, 1.15, k.c)
	end
	k.box(0, h.top + 0.45, h.front - 0.02, 0.42, 0.5, 0.1, k.d, 0, 0, 0, METAL)
	k.o(0, h.top - 0.1, h.front - 0.05, 1, 0.12, 0.5, k.c)
	k.o(0, h.top + 1.55, h.z + 0.05, 0.5, 0.55, 0.5, k.a)
	k.box(0.75, 1.15, -0.78, 0.17, 3, 0.17, rgb(140, 90, 56), 0, 0, 0, WOOD)
	k.box(0.75, 2.8, -0.78, 0.1, 0.6, 0.1, k.light(k.d), 0, 0, 0, METAL)
	k.oo(0.4, h.y - 0.28, h.front + 0.1, 0.4, 0.13, 0.12, k.c, 0, 0, 14)
end
L["Rocking Horse"] = function(k)
	local h = R.beast(k, { girth = 1.15, len = 1.9, leg = 1, legw = 0.3, neck = 1.25, reach = 0.25, head = 1.2, ears = "cat", inner = k.b, snout = "dog", tail = "bushy", tip = k.b, hoof = k.c })
	for i = 0, 5 do
		k.o(0, h.top - 0.05 - i * 0.28, h.z + 0.25 + i * 0.17, 0.32, 0.5, 0.5, if i % 2 == 0 then k.b else k.light(k.b, 0.25))
	end
	k.o(0, 0.68, 0.55, 1.3, 0.62, 0.85, k.b)
	k.o(0, 0.98, 0.5, 0.75, 0.42, 0.7, k.c)
	k.oo(0.6, 0.35, 0.5, 0.14, 0.5, 0.36, k.d, 0, 0, 0, METAL)
	k.o(0, h.y - 0.1, h.z - 0.1, h.w * 1.04, 0.13, h.d * 1.05, k.b)
	for i = -4, 4 do -- curved rockers
		k.boxes(0.42, -1.05 + i * i * 0.036, 0.5 + i * 0.36, 0.2, 0.17, 0.42, k.c, -i * 12, 0, 0, WOOD)
	end
	R.star(k, 0, h.y + 0.42, h.front - 0.02, 0.42, k.d)
end
L["Brick Golem"] = function(k)
	local P = Enum.Material.SmoothPlastic
	local tones = { k.a, k.b, k.c, k.d }
	local function brick(x, y, z, w, h, d, i)
		local tone = tones[i % 4 + 1]
		k.box(x, y, z, w, h, d, tone, 0, 0, 0, P)
		for sx = -1, 1, 2 do
			k.o(x + sx * w * 0.24, y + h / 2 + 0.03, z, w * 0.32, 0.2, w * 0.32, tone)
		end
	end
	for i = 0, 2 do
		brick(0, 0.2 + i * 0.52, 0.1, 1.9 - i % 2 * 0.2, 0.5, 1.2, i)
	end
	for side = -1, 1, 2 do
		for i = 0, 1 do
			brick(side * 0.55, -0.75 + i * 0.45, 0.05, 0.8, 0.44, 1, i + 1 + side)
		end
		brick(side * 1.4, 1.15, 0.1, 0.85, 0.5, 0.95, 2 + side)
		brick(side * 1.5, 0.62, 0, 0.75, 0.5, 0.85, 3 + side)
		brick(side * 1.55, 0.05, -0.15, 0.95, 0.6, 1, 1 + side)
	end
	k.box(0, 2.05, 0, 1.4, 1.05, 1.15, k.c, 0, 0, 0, P)
	k.face(0, 2.05, 0, 1.75, 1.3, 1.3, { eye = 0.95, wide = 0.36 })
	k.oo(0.34, 2.65, 0.2, 0.36, 0.22, 0.36, k.c)
	k.oo(0.34, 2.65, -0.25, 0.36, 0.22, 0.36, k.c)
	brick(0, 2.95, 0, 0.95, 0.42, 0.95, 0)
	k.crown(0, 3.35, 0, 0.8)
end
L["Puppet Master"] = function(k)
	local h = R.spirit(k, { w = 1.6, skin = k.c, hand = k.b, head = 1.5, hem = 7, snout = "none", pale = k.b, face = { glow = k.d, lid = k.a, mouth = "fangs", blush = false } })
	k.o(0, h.y - 0.05, h.front + 0.32, 1.2, 1.05, 0.7, k.b)
	k.face(0, h.y - 0.05, h.front + 0.32, 1.2, 1.05, 0.7, { glow = k.a, lid = k.c, mouth = "fangs", blush = false })
	R.tophat(k, h, k.c, k.a, 1.25)
	k.ring(0, 1.35, 0.1, 0.75, 9, "flat", function(x, y, z, _, i)
		k.o(x, y, z, 0.55, 0.3, 0.55, if i % 2 == 0 then k.a else k.d)
	end)
	for side = -1, 1, 2 do -- the crossed sticks and what hangs from them
		k.box(side * 1.75, 0.95, -1, 1.3, 0.12, 0.14, k.d, 0, 25)
		k.box(side * 1.75, 0.95, -1, 1.3, 0.12, 0.14, k.d, 0, -65)
		for i = -1, 1, 2 do
			k.box(side * 1.75 + i * 0.36, 0.35, -1, 0.035, 1.2, 0.035, k.white)
		end
		k.o(side * 1.75, 0.1, -1, 0.62, 0.62, 0.6, if side == 1 then rgb(255, 110, 120) else rgb(90, 170, 255))
		k.o(side * 1.75, -0.38, -1, 0.42, 0.55, 0.4, k.b)
		k.o(side * 1.75 - 0.12, 0.14, -1.28, 0.1, 0.14, 0.08, k.black)
		k.o(side * 1.75 + 0.12, 0.14, -1.28, 0.1, 0.14, 0.08, k.black)
		k.o(side * 1.75 - 0.2, -0.75, -1, 0.15, 0.4, 0.15, k.d)
		k.o(side * 1.75 + 0.2, -0.75, -1, 0.15, 0.4, 0.15, k.d)
	end
	R.star(k, 0, h.top + 0.62, h.front + 0.2, 0.7, k.d)
	R.orbit(k, 2.2, 2.2, 8, 0.2, { k.d, k.a }, 0.4)
end

-- 17 Clockwork Keep
L["Gear Hamster"] = function(k)
	k.hoop(0, 0.75, 0.25, 1.7, 0.2, "front", k.c, METAL, nil, 18)
	k.hoop(0, 0.75, 1.1, 1.7, 0.2, "front", k.c, METAL, nil, 18)
	k.ring(0, 0.75, 0.67, 1.62, 9, "front", function(x, y, z, a)
		k.box(x, y, z, 0.12, 0.12, 1, k.d, 0, 0, a, METAL)
	end)
	k.o(0, 0.1, 0.55, 1.35, 1.3, 1.5, k.a)
	k.o(0, -0.05, 0.4, 1.1, 1, 1.3, k.b)
	local h = R.head(k, 0, 0.75, -0.25, 1.45, { ears = "round", snout = "cat" })
	k.oo(0.5, h.y - 0.25, h.front + 0.24, 0.55, 0.5, 0.42, k.b)
	R.goggles(k, h, rgb(120, 230, 255), k.c, 0.36)
	k.oo(0.42, -0.62, -0.05, 0.35, 0.3, 0.55, k.b)
end
L["Tin Turtle"] = function(k)
	k.o(0, -0.2, 0.4, 2.2, 0.75, 2.5, k.b, 0, 0, 0, METAL)
	k.o(0, 0.2, 0.5, 2.1, 1.7, 2.2, k.a, 0, 0, 0, METAL)
	k.o(0, 0, 0.5, 2.3, 0.3, 2.4, k.c, 0, 0, 0, METAL)
	R.gear(k, 0, 1.1, 0.5, 0.8, k.c, k.d, "flat")
	for i = 0, 7 do
		local t = i / 8 * math.pi * 2
		k.o(math.cos(t) * 1, 0.2, 0.5 + math.sin(t) * 1.05, 0.2, 0.2, 0.2, k.d, 0, 0, 0, METAL)
	end
	for _, z in { -0.4, 1.3 } do
		k.oo(0.95, -0.65, z, 0.55, 0.6, 0.6, k.d, 0, 0, 0, METAL)
	end
	local h = R.head(k, 0, 0.4, -1.15, 1.25, { snout = "none", skin = k.b, face = { iris = k.c } })
	k.o(0, h.y - 0.25, h.z, h.w * 1.03, 0.12, h.d * 1.03, k.d, 0, 0, 0, METAL)
	k.box(0.5, 1.7, 1.15, 0.3, 0.95, 0.3, k.d, 0, 0, 0, METAL)
	k.o(0.5, 2.35, 1.15, 0.5, 0.42, 0.5, k.white)
	k.o(0.68, 2.7, 1.25, 0.36, 0.32, 0.36, k.white)
end
L["Steam Pug"] = function(k)
	local h = R.beast(k, { girth = 1.45, len = 1.6, leg = 0.4, head = 1.7, ears = "flop", ear = k.b, snout = "dog", pale = k.b, tail = "curl", nose = k.black })
	k.o(0, 0.1, 0.45, 1.5, 1.35, 1.1, k.c, 0, 0, 0, METAL)
	for i = 0, 5 do
		k.oo(0.72, 0.42 - i * 0.18, 0 + i % 2 * 0.85, 0.12, 0.12, 0.12, k.gold, 0, 0, 0, METAL)
	end
	k.oo(0.36, 0.95, 0.75, 0.26, 0.95, 0.26, k.gold, -14, 0, -8, METAL)
	k.oo(0.44, 1.6, 0.95, 0.42, 0.36, 0.42, k.d)
	k.oo(0.56, 1.95, 1.05, 0.3, 0.26, 0.3, k.d)
	R.goggles(k, h, rgb(255, 190, 80), k.gold, 0.34)
	R.gear(k, 0, 0.3, -0.38, 0.3, k.gold)
end
L["Brass Falcon"] = function(k)
	local h = R.bird(
		k,
		{
			size = 1.5,
			spread = "open",
			span = 2.4,
			feathers = 6,
			wing = { k.a, k.b, k.c },
			legs = k.c,
			tail = 5,
			tailLong = 1.2,
			head = 1.2,
			nose = k.c,
			face = { glow = k.d, lid = k.c, blush = false },
		}
	)
	R.gear(k, 0, h.body.y + 0.1, -0.7, 0.42, k.c, k.d)
	R.gear(k, 0.75, h.body.y + 0.55, 0.12, 0.34, k.b)
	R.gear(k, -0.75, h.body.y + 0.55, 0.12, 0.34, k.b)
	k.o(0, h.top - 0.15, h.z, h.w * 0.9, 0.42, h.d * 0.9, k.a, 0, 0, 0, METAL)
	k.fan(0, h.top - 0.05, h.z + 0.1, 3, 0.75, 0.18, 20, 80, { k.d, k.a }, { sweep = 90, material = METAL })
end
L["Pressure Golem"] = function(k)
	k.o(0, 0.7, 0.15, 2.2, 2.1, 1.9, k.a, 0, 0, 0, METAL)
	for _, y in { 0.25, 1.15 } do
		k.o(0, y, 0.15, 2.18, 0.2, 1.9, k.c, 0, 0, 0, METAL)
	end
	k.o(0, 0.7, -0.75, 1, 1, 0.3, k.c, 0, 0, 0, METAL)
	k.o(0, 0.7, -0.85, 0.78, 0.78, 0.22, k.d, 0, 0, 0, k.neon)
	for i = -1, 1 do
		k.box(i * 0.24, 0.7, -0.95, 0.09, 0.8, 0.1, k.c, 0, 0, 0, METAL)
	end
	k.oo(1.3, 1.25, 0.15, 0.85, 0.85, 0.85, k.b, 0, 0, 0, METAL)
	k.oo(1.55, 0.55, 0, 0.42, 0.9, 0.42, k.c, 0, 0, 0, METAL)
	k.oo(1.6, -0.1, -0.15, 0.85, 0.85, 0.9, k.b, 0, 0, 0, METAL)
	k.oo(0.55, -0.6, 0.1, 0.7, 0.8, 0.8, k.c, 0, 0, 0, METAL)
	k.oo(0.55, -0.88, -0.05, 0.85, 0.28, 1.1, k.b, 0, 0, 0, METAL)
	k.o(0, 2.15, 0, 1.25, 1.15, 1.15, k.b, 0, 0, 0, METAL)
	k.oo(0.28, 2.2, -0.5, 0.34, 0.34, 0.2, k.d, 0, -12, 0, k.neon)
	k.box(0, 1.85, -0.5, 0.6, 0.22, 0.14, k.c, 0, 0, 0, METAL)
	for side = -1, 1, 2 do
		k.box(side * 0.65, 2, 0.95, 0.4, 1.7, 0.4, k.a, 0, 0, 0, METAL)
		k.o(side * 0.65, 2.9, 0.95, 0.62, 0.24, 0.62, k.c, 0, 0, 0, METAL)
		k.o(side * 0.65, 3.3, 0.95, 0.7, 0.6, 0.7, k.white)
		k.o(side * 0.85, 3.75, 1.05, 0.5, 0.42, 0.5, k.white)
	end
	k.o(0, 2.85, 0, 0.5, 0.5, 0.5, k.white, 0, 0, 0, GLASS, 0.2)
end
L["Airship Whale"] = function(k)
	local f = R.fish(k, { size = 2.2, len = 3.4, y = 1.35, tall = 0.95, fluke = "flat", fins = { k.c, k.b }, face = { eye = 0.95, wide = 0.6 } })
	for i = 0, 3 do
		k.o(0, f.y, -0.75 + i * 0.65, 2.2 - math.abs(i - 1.4) * 0.22, 2.1 - math.abs(i - 1.4) * 0.22, 0.15, k.gold, 0, 0, 0, METAL)
	end
	k.o(0, -0.5, 0.4, 1, 0.75, 2, k.c, 0, 0, 0, WOOD)
	k.box(0, -0.12, 0.4, 1.02, 0.12, 1.9, k.gold, 0, 0, 0, METAL)
	for i = 0, 2 do
		k.oo(0.47, -0.42, -0.1 + i * 0.5, 0.12, 0.28, 0.28, k.d, 0, 0, 0, k.neon)
		k.boxes(0.55, 0.1, -0.2 + i * 0.6, 0.05, 0.75, 0.05, k.b, 0, 0, -12)
	end
	for side = -1, 1, 2 do
		k.box(side * 1.35, 0.95, 0.9, 0.5, 0.14, 0.14, k.gold, 0, 0, 0, METAL)
		for i = 0, 2 do
			k.o(side * 1.6, 0.95, 1.3, 0.2, 1.2, 0.08, k.b, 0, 0, i * 60 + 20)
		end
	end
	k.box(0, f.top + 0.5, 0.6, 0.12, 0.9, 0.12, k.c, 0, 0, 0, WOOD)
	k.box(0, f.top + 0.72, 0.95, 0.06, 0.45, 0.7, k.d)
end
L["Tesla Stag"] = function(k)
	local h = R.beast(
		k,
		{
			girth = 1.3,
			len = 2,
			leg = 1.05,
			legw = 0.34,
			neck = 1.3,
			reach = 0.2,
			head = 1.25,
			ears = "leaf",
			ear = k.b,
			snout = "dog",
			pale = k.b,
			tail = "stub",
			tip = k.c,
			hoof = k.b,
			legs = k.d,
			face = { glow = k.c, lid = k.d, blush = false },
		}
	)
	k.oo(0.62, 0.62, 0.5, 0.18, 0.9, 1.3, k.b, 0, 0, 0, METAL)
	R.gear(k, 0, 0.7, -0.42, 0.42, k.b, k.c)
	for side = -1, 1, 2 do -- coil antlers
		k.box(side * 0.65, h.top + 0.65, h.z + 0.1, 0.16, 1.7, 0.16, k.d, 0, 0, -side * 26, METAL)
		for i = 0, 3 do
			k.o(side * (0.42 + i * 0.17), h.top + 0.2 + i * 0.34, h.z + 0.1, 0.55 - i * 0.07, 0.13, 0.55 - i * 0.07, k.b, 0, 0, -side * 26, METAL)
		end
		k.o(side * 1.1, h.top + 1.55, h.z + 0.1, 0.46, 0.46, 0.46, k.c, 0, 0, 0, k.neon)
	end
	for i = 0, 4 do -- the arc between them
		k.box(-0.82 + i * 0.41, h.top + 1.65 + (i % 2) * 0.24, h.z + 0.1, 0.5, 0.1, 0.1, k.c, 0, 0, if i % 2 == 0 then 32 else -32, k.neon)
	end
	k.chain(3, v(0, 1, 0.1), v(0, 1.3, 0.5), v(0, 0.95, 1), 0.3, 0.3, k.c, k.neon)
	for _, z in { -0.05, 1.05 } do
		k.oo(0.39, -0.35, z, 0.42, 0.13, 0.42, k.c, 0, 0, 0, k.neon)
	end
end
L["Grand Automaton"] = function(k)
	k.o(0, 0.85, 0.15, 1.9, 1.9, 1.5, k.a, 0, 0, 0, METAL)
	R.gear(k, 0, 0.95, -0.72, 0.68, k.b, k.c)
	k.o(0, 0.95, -0.85, 0.42, 0.42, 0.2, k.d, 0, 0, 0, k.neon)
	k.box(0, -0.15, 0.15, 1.2, 0.42, 1, k.b, 0, 0, 0, METAL)
	k.oo(0.45, -0.55, 0.15, 0.5, 0.8, 0.55, k.a, 0, 0, 0, METAL)
	k.oo(0.48, -0.88, -0.05, 0.62, 0.26, 1, k.b, 0, 0, 0, METAL)
	k.oo(1.35, 1.5, 0.15, 0.95, 0.85, 0.95, k.a, 0, 0, 0, METAL)
	k.oo(1.35, 1.72, 0.15, 1.05, 0.22, 1.05, k.c, 0, 0, 0, METAL)
	k.chains(3, v(1.4, 1.1, 0.1), v(1.9, 0.6, 0), v(1.6, 0.3, -0.7), 0.42, 0.42, k.b, METAL)
	k.oo(1.6, 0.25, -0.85, 0.6, 0.6, 0.6, k.a, 0, 0, 0, METAL)
	k.o(0, 2.4, 0, 1.35, 1.3, 1.25, k.c)
	k.o(0, 2.4, -0.05, 1.12, 1.05, 1.25, k.white)
	k.hoop(0, 2.4, -0.62, 0.58, 0.14, "front", k.a, METAL, nil, 12)
	for i = 0, 3 do
		k.box(math.sin(i * math.pi / 2) * 0.42, 2.4 + math.cos(i * math.pi / 2) * 0.42, -0.7, 0.09, 0.14, 0.08, k.b, 0, 0, i * 90)
	end
	k.box(0.1, 2.52, -0.74, 0.08, 0.34, 0.07, k.b, 0, 0, -35)
	k.box(-0.12, 2.36, -0.74, 0.07, 0.42, 0.07, k.d, 0, 0, 70)
	k.oo(0.2, 2.5, -0.68, 0.16, 0.2, 0.1, k.d, 0, 0, 0, k.neon)
	k.crown(0, 3.1, 0, 1.05)
	k.ring(0, 1.9, 0.95, 1.75, 12, "front", function(x, y, z, a, i)
		k.box(x, y, z, 0.42, 0.34, 0.16, if i % 2 == 0 then k.a else k.b, 0, 0, a, METAL)
	end)
	k.hoop(0, 1.9, 0.95, 1.48, 0.16, "front", k.a, METAL, nil, 14)
	k.box(1.65, 1.35, -0.95, 0.15, 2.9, 0.15, k.b, 0, 0, 0, METAL)
	R.gear(k, 1.65, 2.9, -0.95, 0.42, k.a, k.d)
end

-- 18 Harvest Hills
L["Lucky Piglet"] = function(k)
	local h = R.beast(k, { girth = 1.5, len = 1.7, leg = 0.35, head = 1.65, ears = "flop", ear = k.c, snout = "pig", pale = k.c, tail = "stub", tip = k.c, hoof = k.dark(k.c) })
	k.chain(5, v(0, 0.2, 1.3), v(0.35, 0.5, 1.7), v(-0.1, 0.65, 1.55), 0.14, 0.1, k.c)
	for i = 0, 3 do -- a four-leaf clover
		local t = math.rad(45 + i * 90)
		k.o(0.42 + math.cos(t) * 0.24, h.top + 0.26 + math.sin(t) * 0.24, h.z - 0.1, 0.4, 0.4, 0.13, k.d)
	end
	k.o(0.42, h.top + 0.02, h.z, 0.08, 0.4, 0.08, k.dark(k.d))
	k.oo(0.62, 0.1, 0.7, 0.2, 0.42, 0.5, k.c)
end
L["Woolly Lamb"] = function(k)
	k.legs(0.42, 0, 1, 0.55, 0.32, k.b)
	for i, p in
		{ v(0, 0.35, 0.5), v(0.55, 0.4, 0), v(-0.55, 0.4, 0), v(0.55, 0.4, 0.95), v(-0.55, 0.4, 0.95), v(0, 0.8, 0.2), v(0, 0.8, 0.85), v(0.75, 0.2, 0.5), v(-0.75, 0.2, 0.5), v(0, 0.35, 1.35) }
	do
		k.o(p.X, p.Y, p.Z, 1.15 - i * 0.02, 1.05, 1.1, if i % 3 == 0 then k.dark(k.a, 0.04) else k.a)
	end
	local h = R.head(k, 0, 0.85, -0.75, 1.25, { skin = k.b, snout = "none", ears = "leaf", inner = k.c, face = { iris = k.white } })
	for i = -1, 1 do
		k.o(i * 0.36, h.top, h.z + 0.1, 0.62, 0.55, 0.62, k.a)
	end
	k.o(0, h.y - 0.6, h.front + 0.3, 0.34, 0.34, 0.34, k.gold, 0, 0, 0, METAL)
	k.o(0, h.y - 0.45, h.z + 0.1, 0.95, 0.2, 0.95, k.d)
end
L["Moo Calf"] = function(k)
	local h = R.beast(k, { girth = 1.45, len = 1.9, leg = 0.7, legw = 0.4, head = 1.55, ears = "leaf", ear = k.b, inner = k.c, snout = "pig", pale = k.c, tail = "tuft", tip = k.b, hoof = k.b })
	k.o(0.5, 0.6, 0.35, 0.72, 0.75, 0.8, k.b)
	k.o(-0.55, 0.35, 0.95, 0.6, 0.8, 0.8, k.b)
	k.o(0.12, 0.92, 1.05, 0.7, 0.36, 0.6, k.b)
	k.o(0.38, h.y + 0.28, h.front + 0.3, 0.66, 0.66, 0.5, k.b)
	k.oo(0.36, h.top + 0.02, h.z, 0.22, 0.46, 0.22, rgb(236, 220, 190), 0, 0, -18)
	k.box(0, h.y - 0.86, h.front + 0.42, 0.44, 0.44, 0.34, k.d, 0, 0, 0, METAL)
	k.o(0, h.y - 0.55, h.z + 0.2, 1, 0.2, 1, rgb(200, 60, 70))
	k.flower(-0.62, h.top - 0.1, h.z - 0.3, 0.8, k.c, -10)
end
L["Scarecrow Crow"] = function(k)
	local h = R.bird(k, { size = 1.55, wing = { k.c, k.d }, pale = k.c, legs = k.b, tail = 4, tailColor = { k.a }, head = 1.35, nose = k.b, face = { iris = k.white } })
	k.box(0, h.body.y + 0.25, 0.25, 3.5, 0.17, 0.17, rgb(130, 90, 56), 0, 0, 0, WOOD)
	for side = -1, 1, 2 do
		k.o(side * 1.05, h.body.y + 0.2, 0.25, 1.1, 0.62, 0.62, k.c)
		for i = -1, 1 do
			k.o(side * 1.75, h.body.y + 0.2 + i * 0.13, 0.25 + i * 0.06, 0.42, 0.1, 0.1, k.d, 0, 0, i * 14)
		end
	end
	for i = 0, 2 do
		k.box(-0.35 + i * 0.4, h.body.y - 0.2 + i % 2 * 0.3, -0.62, 0.34, 0.34, 0.1, if i % 2 == 0 then k.b else k.d, 0, 0, i * 20)
	end
	for i = 0, 2 do
		k.o(i * 0.05, h.top + 0.05 + i * 0.25, h.z, (2.1 - i * 0.6) * (if i == 0 then 1 else 0.8), 0.34, (2 - i * 0.6) * (if i == 0 then 1 else 0.8), k.b)
	end
	k.o(0, h.top + 0.16, h.z, 1.2, 0.17, 1.2, k.c)
end
L["Beehive Bear"] = function(k)
	local h = R.biped(k, { girth = 1.75, tall = 1.6, leg = 0.4, armw = 0.55, legw = 0.65, head = 1.6, snout = "dog", nose = k.c, arms = "hold", belly = k.d })
	for i = 0, 4 do -- a hive for a hat
		local w = 1.75 - (i - 1) ^ 2 * 0.13
		k.o(0, h.top - 0.12 + i * 0.3, h.z + 0.05, w, 0.46, w, if i % 2 == 0 then k.b else k.dark(k.b, 0.13))
	end
	k.o(0, h.top + 0.2, h.front - 0.05, 0.42, 0.42, 0.24, k.c)
	k.o(0, 0.35, -1, 0.95, 0.95, 0.85, rgb(214, 120, 70))
	k.o(0, 0.85, -1, 0.8, 0.24, 0.72, k.b, 0, 0, 0, k.neon)
	k.o(0.24, 0.6, -1.38, 0.2, 0.62, 0.17, k.b, 0, 0, 0, k.neon)
	for i, p in { v(1.45, 2.6, -0.4), v(-1.4, 3.1, 0), v(1.1, 3.6, 0.3) } do
		k.o(p.X, p.Y, p.Z, 0.34, 0.3, 0.46, k.b)
		k.o(p.X, p.Y, p.Z + 0.05, 0.36, 0.32, 0.12, k.black)
		k.o(p.X, p.Y + 0.24, p.Z, 0.5, 0.08, 0.24, k.white, 0, i * 30)
	end
end
L["Tractor Bull"] = function(k)
	k.box(0, 0.4, 0.6, 1.4, 1.2, 2.1, k.a, 0, 0, 0, METAL)
	k.box(0, 0.5, -0.5, 1.2, 0.95, 0.42, k.b, 0, 0, 0, METAL)
	for i = -2, 2 do
		k.box(i * 0.22, 0.5, -0.74, 0.1, 0.8, 0.08, k.d, 0, 0, 0, METAL)
	end
	for side = -1, 1, 2 do -- big wheels at the back
		k.o(side * 1.05, 0, 1.2, 0.62, 2, 2, k.b)
		k.o(side * 1.25, 0, 1.2, 0.4, 1.05, 1.05, k.c, 0, 0, 0, METAL)
		for i = 0, 7 do
			local t = i / 8 * math.pi * 2
			k.box(side * 1.05, math.cos(t), 1.2 + math.sin(t), 0.66, 0.24, 0.24, k.dark(k.b), math.deg(t))
		end
		k.o(side * 0.9, -0.5, -0.25, 0.42, 1, 1, k.b)
		k.o(side * 1.03, -0.5, -0.25, 0.28, 0.5, 0.5, k.c, 0, 0, 0, METAL)
	end
	local h = R.head(k, 0, 1.55, -0.75, 1.55, { snout = "pig", pale = k.d, ears = "leaf", ear = k.a, face = { glow = k.c, lid = k.b, blush = false } })
	R.horns(k, h, "bull", k.d, 1.3)
	k.hoop(0, h.y - 0.38, h.front - 0.32, 0.2, 0.08, "front", k.gold, METAL, nil, 8)
	k.box(0.45, 1.75, 0.6, 0.2, 1.5, 0.2, k.b, 0, 0, 0, METAL)
	k.o(0.5, 2.7, 0.7, 0.55, 0.5, 0.55, rgb(190, 190, 200))
	k.o(0.65, 3.15, 0.85, 0.4, 0.36, 0.4, rgb(214, 214, 222))
	k.box(0, 1.35, 1.55, 1.1, 0.75, 0.2, k.c)
end
L["Golden Goose"] = function(k)
	local h = R.bird(
		k,
		{ size = 1.8, wing = { k.a, k.light(k.a, 0.3) }, legs = k.c, tail = 5, tailLong = 0.8, tailColor = { k.a, k.b }, head = 1.15, neck = 1.25, bend = 0.3, snout = "bill", nose = k.c, lift = 0.55 }
	)
	for _, p in h and { v(1.25, -0.65, -0.35), v(-1.2, -0.65, -0.15), v(0.75, -0.7, -0.85) } or {} do
		k.o(p.X, p.Y, p.Z, 0.6, 0.72, 0.6, k.a, 0, 0, p.X * 8, METAL)
	end
	k.crown(0, h.top + 0.1, h.z, 0.85)
	k.o(0, h.y - 0.55, h.z + 0.2, 0.75, 0.24, 0.75, rgb(214, 60, 80))
	k.o(0, h.y - 0.72, h.z - 0.18, 0.34, 0.34, 0.2, k.d, 0, 0, 0, k.neon)
	R.orbit(k, 0.2, 1.95, 8, 0.2, { k.d, k.a }, 0.5)
	k.wings(0.7, 0.75, 0.6, 5, 1.7, 0.42, 20, 100, { k.a, k.light(k.a, 0.35) }, { sweep = 35, taper = 0.6 })
end
L["Harvest Moon Hare"] = function(k)
	k.o(0, 1.9, 1.5, 4.1, 4.1, 0.5, k.b, 0, 0, 0, k.neon)
	for i, p in { v(1.1, 2.9, 1.26), v(-1.2, 2.3, 1.26), v(0.9, 0.8, 1.28), v(-0.9, 1, 1.28) } do
		k.o(p.X, p.Y, p.Z, 0.75 - i * 0.08, 0.7 - i * 0.08, 0.13, k.d)
	end
	local h = R.biped(k, { girth = 1.35, tall = 1.45, leg = 0.45, legw = 0.6, head = 1.5, ears = "long", inner = k.b, snout = "cat", arms = "hold", tail = "stub", tip = k.b, face = { iris = k.d } })
	k.o(0, 0.15, 0.12, 1.4, 0.3, 1.2, k.c)
	k.box(1.3, 1.2, -0.85, 0.14, 3.2, 0.14, rgb(130, 90, 56), 0, 0, -6, WOOD)
	k.chain(6, v(1.45, 2.75, -0.85), v(0.75, 3.5, -0.85), v(0.15, 2.85, -0.85), 0.24, 0.1, rgb(225, 232, 244), METAL)
	for i = -2, 2 do
		k.o(i * 0.3, h.y - 0.68, h.front + 0.42 + math.abs(i) * 0.06, 0.4, 0.34, 0.3, if i % 2 == 0 then k.c else k.d, 0, 0, i * 12)
	end
	for side = -1, 1, 2 do
		k.o(side * 1.5, -0.6, 0.3, 0.95, 0.8, 0.9, k.a)
		k.o(side * 1.5, -0.6, 0.3, 0.42, 0.86, 0.95, k.light(k.a, 0.2))
		k.box(side * 1.5, -0.1, 0.3, 0.14, 0.34, 0.14, rgb(110, 150, 70), 0, 0, 14)
	end
	k.ring(0, 1.9, 1.45, 2.3, 10, "front", function(x, y, z, a, i)
		k.o(x, y, z, 0.6, 0.2, 0.14, if i % 2 == 0 then k.a else k.c, 0, 0, a + 60)
	end)
end

-- 19 Midnight Carnival
L["Popcorn Pup"] = function(k)
	for i = 0, 7 do -- a striped bucket
		local t = i / 8 * math.pi * 2
		k.box(math.sin(t) * 0.82, -0.25, 0.25 + math.cos(t) * 0.82, 0.68, 1.5, 0.2, if i % 2 == 0 then k.b else k.c, 0, math.deg(t))
	end
	k.o(0, 0.2, 0.25, 1.7, 0.9, 1.7, k.d)
	for i = 0, 8 do
		local t = i / 9 * math.pi * 2
		k.o(math.sin(t) * 0.78, 0.55 + i % 2 * 0.12, 0.25 + math.cos(t) * 0.78, 0.52, 0.46, 0.52, if i % 3 == 0 then k.d else k.a)
	end
	local h = R.head(k, 0, 1.3, 0, 1.6, { ears = "flop", ear = k.d, snout = "dog", pale = k.c })
	for i, p in { v(0, 0.15, 0), v(0.36, 0.05, 0.1), v(-0.34, 0.06, 0.15), v(0.1, 0.4, 0.05) } do
		k.o(p.X, h.top + p.Y, p.Z, 0.48, 0.42, 0.48, if i == 4 then k.d else k.a)
	end
	k.oo(0.62, 0.62, -0.62, 0.42, 0.36, 0.42, k.a)
end
L["Balloon Poodle"] = function(k)
	k.o(0, 0.2, 0.55, 0.85, 0.85, 1.6, k.a)
	for _, z in { -0.15, 1.2 } do
		k.oo(0.34, -0.45, z, 0.5, 0.95, 0.5, k.a)
		k.oo(0.34, -0.8, z - 0.05, 0.62, 0.42, 0.66, k.b)
	end
	k.o(0, 0.95, -0.2, 0.55, 1, 0.55, k.a, 14)
	local h = R.head(k, 0, 1.65, -0.45, 1.05, { snout = "none", face = { eye = 0.85 } })
	k.o(0, h.y - 0.1, h.front - 0.35, 0.5, 0.48, 0.95, k.b)
	k.o(0, h.y - 0.05, h.front - 0.85, 0.17, 0.15, 0.15, k.c)
	k.oo(0.62, h.y + 0.15, h.z + 0.1, 0.46, 1, 0.46, k.a, 0, 0, -14)
	k.o(0, h.top + 0.3, h.z + 0.05, 0.85, 0.85, 0.85, k.b)
	k.chain(3, v(0, 0.45, 1.4), v(0, 0.8, 1.7), v(0, 1.3, 1.7), 0.24, 0.2, k.a)
	k.o(0, 1.6, 1.7, 0.66, 0.66, 0.66, k.b)
	for _, p in { v(-0.24, 0.5, 0.3), v(-0.25, 1.85, -0.8), v(-0.22, h.top + 0.5, h.z - 0.24) } do
		k.o(p.X, p.Y, p.Z, 0.16, 0.24, 0.1, k.d, 0, 0, 20, k.neon)
	end
	k.o(0, 0.2, -0.32, 0.2, 0.2, 0.2, k.c)
end
L["Juggling Seal"] = function(k)
	k.o(0, -0.1, 0.6, 1.6, 1.4, 2.4, k.a, 24)
	k.o(0, -0.05, 0.25, 1.25, 1.35, 1.8, k.b, 30)
	k.oo(1, -0.62, 0, 1.2, 0.2, 0.62, k.dark(k.a), 0, 25, -18)
	k.oo(0.36, -0.75, 1.9, 0.6, 0.18, 0.9, k.dark(k.a), 0, 24)
	local h = R.head(k, 0, 1.2, -0.45, 1.45, { snout = "dog", nose = k.black })
	k.oo(0.62, h.y - 0.3, h.front - 0.15, 0.62, 0.05, 0.05, k.white, 0, 12, 10)
	k.o(0, h.top + 0.62, h.front - 0.1, 1.05, 1.05, 1.05, k.c)
	k.o(0, h.top + 0.62, h.front - 0.1, 1.07, 0.3, 1.07, k.d)
	k.oo(1.25, 2, -0.35, 0.55, 0.55, 0.55, rgb(110, 220, 255))
	k.o(0, h.top + 1.75, h.front + 0.1, 0.55, 0.55, 0.55, k.d)
	k.ring(0, h.y - 0.6, h.z + 0.15, 0.6, 9, "flat", function(x, y, z, _, i)
		k.o(x, y, z, 0.46, 0.18, 0.46, if i % 2 == 0 then k.c else k.d)
	end)
end
L["Hoop Lion"] = function(k)
	local h = R.beast(k, { girth = 1.4, len = 2, leg = 0.65, legw = 0.46, head = 1.6, ears = "round", inner = k.b, snout = "dog", tail = "tuft", tip = k.c })
	R.mane(k, h, { k.c, k.light(k.c, 0.18) }, 1.15, 14)
	k.hoop(0, 0.95, 0.45, 1.95, 0.24, "front", k.dark(k.c, 0.4), METAL, nil, 16)
	k.ring(0, 0.95, 0.45, 2.05, 12, "front", function(x, y, z, a, i)
		k.o(x, y, z, 0.62 + i % 2 * 0.24, 0.36, 0.36, k.d, 0, 0, a + 24, k.neon)
		k.o(x, y, z - 0.06, 0.36, 0.2, 0.3, rgb(255, 226, 90), 0, 0, a + 24, k.neon)
	end)
end
L["Moon Jester"] = function(k)
	local h = R.biped(
		k,
		{
			girth = 1.2,
			tall = 1.45,
			leg = 0.6,
			skin = k.b,
			suit = k.a,
			belly = k.d,
			legs = k.d,
			feet = k.c,
			head = 1.45,
			snout = "none",
			arms = "out",
			hand = k.white,
			face = { glow = k.d, mouth = "fangs" },
		}
	)
	k.ring(0, h.y - 0.62, 0.05, 0.6, 8, "flat", function(x, y, z, _, i)
		k.o(x, y, z, 0.55, 0.2, 0.55, if i % 2 == 0 then k.c else k.d)
	end)
	k.o(0, h.top - 0.12, h.z + 0.06, 1.5, 0.75, 1.4, k.a)
	k.chain(6, v(0.35, h.top, 0), v(1.3, h.top + 1, 0), v(1.6, h.top - 0.1, 0), 0.75, 0.22, k.a)
	k.chain(6, v(-0.35, h.top, 0), v(-1.3, h.top + 1, 0), v(-1.6, h.top - 0.1, 0), 0.75, 0.22, k.d)
	k.oo(1.62, h.top - 0.35, 0, 0.36, 0.36, 0.36, k.c, 0, 0, 0, METAL)
	for i = -5, 5 do -- a crescent moon to sit on
		local t = math.rad(i * 15 - 90)
		k.o(math.cos(t) * 1.9, 1.05 + math.sin(t) * 1.9, 0.75, 0.62, 0.95 - math.abs(i) * 0.14, 0.5, k.c, 0, 0, i * 15, k.neon)
	end
	for i = 0, 2 do
		k.o(-1.3 + i * 0.08, 1.1 + i * 0.62, -0.7, 0.36, 0.36, 0.36, ({ k.c, k.d, k.a })[i + 1])
	end
end
L["Ringmaster Fox"] = function(k)
	local h = R.biped(
		k,
		{
			girth = 1.25,
			tall = 1.5,
			leg = 0.55,
			suit = k.c,
			belly = k.b,
			legs = k.b,
			feet = k.d,
			head = 1.55,
			ears = "cat",
			ear = k.a,
			snout = "dog",
			pale = k.b,
			hand = k.white,
			arms = "up",
			tail = "bushy",
			tip = k.b,
		}
	)
	R.tophat(k, h, k.d, k.c, 1)
	for i = 0, 1 do
		k.oo(0.2, 0.75 - i * 0.35, -0.52, 0.15, 0.15, 0.1, k.gold, 0, 0, 0, METAL)
	end
	k.oo(0.66, 1, 0.1, 0.5, 0.17, 0.5, k.gold, 0, 0, 0, METAL)
	R.scarf(k, h, k.d, false)
	k.oo(0.2, h.y - 0.6, h.front + 0.3, 0.36, 0.24, 0.16, k.gold, 0, 0, 14)
	k.chain(9, v(1.2, 1.55, -0.3), v(2.8, 3.6, -0.8), v(2.1, 0.4, -1), 0.12, 0.05, k.d)
	k.hoop(-1.2, 2.3, -0.3, 0.6, 0.13, "front", k.gold, METAL, nil, 12)
	k.oo(0.42, -0.15, 0.55, 0.42, 1.2, 0.2, k.c, 14, 0, 8)
end
L["Carousel Queen"] = function(k)
	local h = R.beast(k, { girth = 1.2, len = 1.9, leg = 1, legw = 0.3, neck = 1.35, reach = 0.25, head = 1.2, ears = "cat", snout = "dog", pale = k.b, tail = "bushy", tip = k.c, hoof = k.d })
	for i = 0, 5 do
		k.o(0, h.top - 0.02 - i * 0.29, h.z + 0.26 + i * 0.18, 0.4, 0.55, 0.55, if i % 2 == 0 then k.c else k.light(k.c))
	end
	k.o(0, 0.68, 0.5, 1.34, 0.62, 0.95, k.c)
	k.o(0, 1, 0.45, 0.7, 0.4, 0.75, k.d)
	for i = -1, 1 do
		k.oo(0.66, 0.42, 0.5 + i * 0.34, 0.12, 0.3, 0.3, if i == 0 then k.d else k.b, 0, 0, 0, METAL)
	end
	k.box(0, 1.6, 0.5, 0.2, 5.1, 0.2, k.d, 0, 0, 0, METAL)
	for i = 0, 7 do
		k.o(0, -0.7 + i * 0.68, 0.5, 0.3, 0.16, 0.3, k.b, 20, 0, 30)
	end
	for i = 0, 9 do -- the canopy
		local t = i / 10 * math.pi * 2
		k.o(math.cos(t) * 1, 4.05, 0.5 + math.sin(t) * 1, 1.45, 0.2, 0.75, if i % 2 == 0 then k.c else k.b, 0, -math.deg(t), -24)
		k.o(math.cos(t) * 1.6, 3.62, 0.5 + math.sin(t) * 1.6, 0.2, 0.26, 0.2, k.d, 0, 0, 0, k.neon)
	end
	k.o(0, 4.45, 0.5, 0.5, 0.6, 0.5, k.d, 0, 0, 0, METAL)
	k.crown(0, h.top + 0.05, h.z - 0.05, 0.85)
	k.fan(0, h.top + 0.1, h.z - 0.2, 3, 0.9, 0.24, -18, 18, { k.c, k.d, k.c }, { gap = 0.1 })
end
L["Ferris Titan"] = function(k)
	k.hoop(0, 1.5, 0.75, 2.05, 0.22, "front", k.b, k.neon, nil, 20)
	k.hoop(0, 1.5, 0.75, 1.1, 0.13, "front", k.c, k.neon, nil, 12)
	for i = 0, 3 do
		k.box(0, 1.5, 0.78, 0.12, 4.1, 0.12, k.a, 0, 0, i * 45, METAL)
	end
	k.ring(0, 1.5, 0.75, 2.1, 8, "front", function(x, y, z, _, i)
		local tone = ({ k.c, k.d, k.b })[i % 3 + 1]
		k.o(x, y - 0.24, z, 0.62, 0.5, 0.62, tone)
		k.o(x, y + 0.1, z, 0.7, 0.2, 0.7, k.b)
		k.o(x, y - 0.12, z - 0.3, 0.3, 0.2, 0.14, k.white, 0, 0, 0, k.neon)
	end)
	k.o(0, 0.55, 0.05, 1.5, 1.6, 1.2, k.a)
	k.oo(0.4, -0.55, 0.05, 0.55, 0.85, 0.6, k.dark(k.a))
	k.oo(0.42, -0.88, -0.1, 0.6, 0.26, 0.95, k.b)
	k.chains(4, v(0.65, 0.95, 0), v(1.4, 0.75, -0.1), v(1.35, 0.55, -0.8), 0.45, 0.42, k.a)
	k.oo(1.35, 0.55, -0.95, 0.5, 0.5, 0.5, k.b)
	R.star(k, 0, 0.6, -0.58, 0.95, k.b)
	local h = R.head(k, 0, 1.75, -0.1, 1.45, { snout = "none", face = { glow = k.b, lid = k.c, mouth = "fangs", blush = false } })
	k.ring(h.x, h.y, h.z + 0.25, 0.82, 11, "front", function(x, y, z, _, i)
		k.o(x, y, z, 0.24, 0.24, 0.24, if i % 2 == 0 then k.c else k.d, 0, 0, 0, k.neon)
	end)
	k.crown(0, h.top + 0.1, h.z, 0.95, nil, k.d)
end

-- 20 Jade Temple
L["Jade Frog"] = function(k)
	k.o(0, -0.05, 0.3, 2, 1.5, 1.9, k.a, 0, 0, 0, GLASS)
	k.o(0, -0.2, 0.1, 1.6, 1.15, 1.7, k.b)
	k.oo(0.95, -0.4, 0.65, 0.75, 0.85, 1.25, k.c)
	k.oo(1.05, -0.86, 0, 0.75, 0.26, 0.75, k.a)
	k.oo(0.55, -0.6, -0.55, 0.36, 0.75, 0.36, k.a)
	k.oo(0.55, 0.85, -0.3, 0.78, 0.78, 0.7, k.a)
	k.oo(0.57, 0.88, -0.6, 0.5, 0.52, 0.2, k.d, 0, 0, 0, METAL)
	k.oo(0.57, 0.88, -0.7, 0.2, 0.42, 0.12, k.black)
	k.box(0, 0.15, -0.72, 0.95, 0.07, 0.1, k.dark(k.c, 0.4))
	k.o(0, -0.15, -0.8, 0.42, 0.42, 0.14, k.d, 0, 0, 0, METAL)
	for i = 0, 2 do
		k.oo(0.3 + i * 0.12, 0.62 - i * 0.12, 0.45 + i * 0.3, 0.24, 0.17, 0.24, k.d, 0, 0, 0, METAL)
	end
	k.o(0, 0.72, 0.35, 0.36, 0.3, 0.36, k.d, 0, 0, 0, METAL)
end
L["Temple Macaw"] = function(k)
	local h = R.bird(
		k,
		{ size = 1.45, spread = "open", span = 2.1, feathers = 6, wing = { k.a, k.b, k.c }, legs = k.d, tail = 5, tailLong = 1.9, tailColor = { k.a, k.c, k.b }, head = 1.35, nose = k.d, pale = k.a }
	)
	k.oo(0.34, h.y - 0.02, h.front + 0.14, 0.55, 0.62, 0.24, k.white)
	k.oo(0.34, h.y + 0.04, h.front - 0.01, 0.27, 0.36, 0.14, k.black)
	k.fan(0, h.top - 0.1, h.z, 5, 0.95, 0.24, -44, 44, { k.b, k.c, k.a }, { sweep = 0 })
	k.o(0, h.top - 0.12, h.z, h.w * 0.95, 0.24, h.d * 0.95, k.gold, 0, 0, 0, METAL)
end
L["Stone Monkey"] = function(k)
	local h = R.biped(k, { girth = 1.3, tall = 1.3, leg = 0.45, armw = 0.44, head = 1.7, ears = "round", inner = k.b, snout = "none", arms = "up", tail = "long", tip = k.a, belly = k.c })
	k.o(0, h.y - 0.08, h.front + 0.16, 1.25, 1.1, 0.5, k.b)
	k.face(0, h.y - 0.08, h.front + 0.16, 1.25, 1.1, 0.5, { eye = 0.95 })
	for i, p in { v(0.62, 0.2, -0.36), v(-0.62, 0.6, -0.3), v(0.5, h.top - 0.12, h.z - 0.2), v(-0.65, h.y + 0.35, h.z - 0.3) } do
		k.box(p.X, p.Y, p.Z, 0.34, 0.09, 0.13, k.d, 0, 0, i * 55, k.neon)
	end
	k.o(0, h.top + 0.02, h.z, 0.95, 0.2, 0.95, rgb(110, 170, 80))
	k.o(0.3, 0.85, -0.42, 0.42, 0.2, 0.3, rgb(110, 170, 80))
	k.o(0, h.top + 1.05, -0.2, 1, 1, 1, k.a, 0, 0, 0, BRICK)
	k.ring(0, h.top + 1.05, -0.2, 0.5, 6, "front", function(x, y, z, a)
		k.box(x, y, z - 0.05, 0.09, 0.3, 0.2, k.d, 0, 0, a, k.neon)
	end)
end
L["Jaguar Warrior"] = function(k)
	local h = R.biped(
		k,
		{
			girth = 1.45,
			tall = 1.55,
			leg = 0.55,
			armw = 0.45,
			legw = 0.52,
			head = 1.65,
			ears = "round",
			inner = k.c,
			snout = "dog",
			arms = "hold",
			tail = "tuft",
			tip = k.c,
			face = { iris = k.d, lid = k.c, blush = false },
		}
	)
	for i, p in { v(0.42, 0.42, 0), v(0.72, 0.1, 0.1), v(0.2, 0.55, 0.15), v(0.66, -0.35, 0.2) } do
		k.oo(p.X * h.w * 0.62, h.y + p.Y * h.h, h.z + p.Z - 0.24, 0.24, 0.2, 0.2, k.c, 0, 0, i * 30)
	end
	for i = 0, 2 do
		k.oo(0.66, 0.65 - i * 0.36, 0.2, 0.17, 0.24, 0.3, k.c)
	end
	k.o(0, 0, 0.13, 1.5, 0.45, 1.25, k.d)
	k.box(0, -0.35, -0.5, 0.55, 0.7, 0.1, k.d)
	k.o(0, -0.02, -0.55, 0.36, 0.36, 0.14, k.gold, 0, 0, 0, METAL)
	k.fan(0, h.top - 0.2, h.z + 0.15, 7, 1.3, 0.3, -70, 70, { k.d, rgb(232, 70, 60), k.gold }, {})
	k.box(1.05, 1.1, -0.85, 0.17, 2.3, 0.17, rgb(130, 88, 56), 0, 0, 0, WOOD)
	for i = 0, 2 do -- an obsidian club
		k.box(1.28, 1.35 + i * 0.36, -0.85, 0.24, 0.24, 0.1, k.c, 0, 0, 45)
		k.box(0.82, 1.35 + i * 0.36, -0.85, 0.24, 0.24, 0.1, k.c, 0, 0, 45)
	end
	R.shield(k, -1, 0.75, -1, 1, k.d, k.gold)
end
L["Golden Idol"] = function(k)
	k.box(0, -0.72, 0.2, 2.2, 0.5, 1.7, k.c, 0, 0, 0, METAL)
	k.box(0, -0.35, 0.2, 1.8, 0.3, 1.4, k.a, 0, 0, 0, METAL)
	k.box(0, 0.35, 0.2, 1.4, 1.1, 1.05, k.a, 0, 0, 0, METAL)
	k.boxes(0.72, 0.35, -0.35, 0.34, 0.34, 0.9, k.c, 0, 0, 0, METAL)
	k.boxes(0.85, 0.65, 0.1, 0.36, 0.85, 0.42, k.a, 0, 0, 0, METAL)
	k.box(0, 0.3, -0.36, 0.55, 0.55, 0.14, k.d, 0, 0, 45, k.neon)
	k.box(0, 1.65, 0.1, 1.9, 1.55, 1.25, k.a, 0, 0, 0, METAL)
	k.boxes(0.44, 1.85, -0.55, 0.52, 0.42, 0.12, k.dark(k.c, 0.5))
	k.boxes(0.44, 1.85, -0.6, 0.28, 0.26, 0.12, k.d, 0, 0, 0, k.neon)
	k.box(0, 1.55, -0.62, 0.36, 0.55, 0.34, k.b, 0, 0, 0, METAL)
	k.box(0, 1.12, -0.55, 1.1, 0.3, 0.12, k.dark(k.c, 0.5))
	for i = -2, 2 do
		k.box(i * 0.22, 1.12, -0.6, 0.17, 0.26, 0.1, k.b, 0, 0, 0, METAL)
	end
	k.boxes(1.1, 1.6, 0.1, 0.36, 0.9, 0.55, k.c, 0, 0, 0, METAL)
	k.oo(1.12, 1, 0.05, 0.34, 0.34, 0.34, k.d, 0, 0, 0, k.neon)
	k.box(0, 2.55, 0.1, 2.2, 0.36, 1.35, k.c, 0, 0, 0, METAL)
	for i = -2, 2 do
		k.box(i * 0.46, 3 + (2 - math.abs(i)) * 0.16, 0.1, 0.36, 0.75, 0.3, if i % 2 == 0 then k.a else k.d, 0, 0, -i * 8, if i % 2 == 0 then METAL else nil)
	end
end
L["Feathered Serpent"] = function(k)
	local h = R.serpent(k, { w = 0.85, high = 2.1, stripes = { k.a, k.a, k.d }, head = 1.5, snout = "croc", pale = k.b, face = { iris = k.c, lid = k.c, blush = false } })
	k.ring(0, h.y, h.z + 0.55, 0.55, 13, "front", function(x, y, z, a, i)
		if i ~= 9 and i ~= 10 then
			local t = math.rad(a)
			k.o(x + math.cos(t) * 0.55, y + math.sin(t) * 0.55, z, 1.35, 0.4, 0.17, ({ k.c, k.a, k.d, k.gold })[i % 4 + 1], 0, 0, a)
		end
	end)
	k.wings(0.35, 1.1, 0.85, 7, 2.1, 0.42, 30, 120, { k.c, k.gold, k.a, k.d }, { sweep = 25, taper = 0.55 })
	k.fan(1.75, -0.2, 0.5, 5, 0.85, 0.22, -40, 40, { k.c, k.gold, k.d }, {})
	k.o(0, h.top - 0.12, h.z - 0.1, 0.62, 0.3, 0.5, k.gold, 0, 0, 0, METAL)
	k.o(0, h.top - 0.08, h.z - 0.32, 0.26, 0.26, 0.17, k.a, 0, 0, 0, k.neon)
end
L["Sun Calendar"] = function(k)
	k.o(0, 1.2, 0.3, 3.7, 3.7, 0.62, k.a, 0, 0, 0, BRICK)
	k.o(0, 1.2, 0.15, 3, 3, 0.62, k.b, 0, 0, 0, BRICK)
	k.o(0, 1.2, 0.02, 2.2, 2.2, 0.66, k.c, 0, 0, 0, METAL)
	k.o(0, 1.2, -0.12, 1.55, 1.55, 0.7, k.a, 0, 0, 0, BRICK)
	k.face(0, 1.2, -0.12, 1.55, 1.55, 0.7, { glow = k.d, lid = k.b, mouth = "none", blush = false })
	k.box(0, 0.85, -0.5, 0.55, 0.24, 0.12, k.b)
	k.o(0, 0.62, -0.5, 0.24, 0.5, 0.14, rgb(232, 80, 70))
	k.ring(0, 1.2, -0.15, 1.28, 16, "front", function(x, y, z, a, i)
		k.box(x, y, z, 0.3, 0.24, 0.14, if i % 2 == 0 then k.d else k.a, 0, 0, a, if i % 2 == 0 then k.neon else BRICK)
	end)
	k.ring(0, 1.2, 0.32, 2.02, 12, "front", function(x, y, z, a, i)
		k.o(x, y, z, 1, if i % 3 == 0 then 0.6 else 0.36, 0.3, if i % 3 == 0 then k.c else k.d, 0, 0, a, if i % 3 == 0 then k.neon else nil)
	end)
	k.oo(2.4, 0.3, -0.2, 0.75, 0.75, 0.75, k.a, 0, 0, 0, BRICK)
	k.oo(2.4, 0.3, -0.3, 0.8, 0.2, 0.8, k.d, 0, 0, 0, k.neon)
	k.oo(0.62, -0.75, 0.1, 0.75, 0.5, 1, k.b, 0, 0, 0, BRICK)
end
L["Jade Emperor"] = function(k)
	local h = R.spirit(k, { w = 1.75, skin = k.a, sleeve = k.a, hand = k.b, head = 1.5, hem = 8, snout = "none", pale = k.b, face = { glow = k.c, lid = k.c, mouth = "none", blush = false } })
	k.o(0, h.y, h.z, h.w * 1.02, h.h * 1.02, h.d * 0.9, k.b)
	k.box(0, 0.6, -0.55, 0.62, 1.7, 0.14, k.c, 6, 0, 0, METAL)
	k.box(0, 0.6, -0.64, 0.3, 1.5, 0.1, k.d, 6)
	k.oo(1.15, 1.35, 0.1, 1, 0.3, 0.9, k.c, 0, 0, -10, METAL)
	k.oo(1.3, 0.62, -0.5, 0.85, 0.75, 0.9, k.a)
	R.beard(k, h, k.white, 5)
	k.box(0, h.top + 0.12, h.z, 0.95, 0.5, 0.95, k.d) -- a court crown with bead curtains
	k.box(0, h.top + 0.44, h.z - 0.1, 1.5, 0.14, 2, k.c, 0, 0, 0, METAL)
	for i = -2, 2 do
		for j = 0, 2 do
			k.o(i * 0.3, h.top + 0.26 - j * 0.2, h.z - 1.05, 0.13, 0.13, 0.13, if j % 2 == 0 then k.a else k.d, 0, 0, 0, k.neon)
		end
	end
	R.staff(k, 1.45, 0.6, -1, 3, k.c, k.a)
	k.ring(0, 1.8, 0.85, 1.9, 12, "front", function(x, y, z, a, i)
		k.o(x, y, z, 0.62, 0.42, 0.2, if i % 2 == 0 then k.a else k.c, 0, 0, a, if i % 2 == 0 then GLASS else METAL)
	end)
	k.chain(9, v(-1.6, 0.2, 0.6), v(-2.6, 1.6, 0), v(-1.6, 2.7, -0.4), 0.42, 0.3, { k.a, k.b }) -- its little dragon
	k.o(-1.5, 2.8, -0.55, 0.6, 0.5, 0.75, k.a)
	k.o(-1.65, 2.9, -0.88, 0.13, 0.17, 0.12, k.black)
	k.o(-1.35, 2.9, -0.88, 0.13, 0.17, 0.12, k.black)
	k.fan(-1.5, 3, -0.4, 3, 0.5, 0.12, -30, 30, k.c)
end

-- 21 Olympus Heights
L["Laurel Owl"] = function(k)
	local h = R.bird(k, { size = 1.8, wing = { k.c, k.a }, legs = k.gold, tail = 3, head = 1.75, nose = k.gold, face = { eye = 1.35, mouth = "none" } })
	k.oo(0.4, h.y + 0.05, h.front + 0.2, 0.95, 0.95, 0.24, k.b)
	k.oo(0.4, h.y + 0.06, h.front + 0.03, 0.55, 0.6, 0.2, k.gold)
	k.oo(0.4, h.y + 0.06, h.front - 0.06, 0.36, 0.42, 0.15, k.black)
	k.oo(0.62, h.top - 0.05, h.z, 0.3, 0.62, 0.24, k.c, 0, 0, -24)
	k.ring(0, h.top - 0.32, h.z, h.w * 0.46, 13, "flat", function(x, y, z, a, i)
		k.o(x, y + i % 2 * 0.1, z, 0.2, 0.2, 0.42, k.d, 0, a + 20)
	end)
	k.box(1, 0.1, -0.7, 0.3, 0.95, 0.3, k.white, 0, 0, 70)
end
L["Satyr Kid"] = function(k)
	local h =
		R.biped(k, { girth = 1.15, tall = 1.3, leg = 0.65, legw = 0.5, legs = k.c, feet = k.black, belly = k.b, head = 1.55, ears = "leaf", snout = "cat", arms = "hold", tail = "stub", tip = k.c })
	k.o(0, -0.1, 0.15, 1.3, 0.75, 1.1, k.c)
	R.horns(k, h, "ram", k.b, 0.85)
	for i = -1, 1 do
		k.o(i * 0.36, h.top - 0.08, h.z - 0.24, 0.5, 0.36, 0.5, k.c)
	end
	for i = 0, 4 do -- pan pipes
		k.box(-0.36 + i * 0.18, 0.72 - i * 0.05, -1.02, 0.15, 0.85 - i * 0.1, 0.15, k.d, 0, 0, 0, WOOD)
	end
	k.box(0, 0.75, -1.02, 0.95, 0.1, 0.2, k.c)
	R.note(k, 1.15, 1.9, -0.6, 0.85, k.d)
	R.note(k, -1.2, 2.3, -0.5, 0.7, rgb(130, 220, 160))
end
L["Cyclops Cub"] = function(k)
	local h = R.biped(k, { girth = 1.45, tall = 1.25, leg = 0.4, armw = 0.48, legw = 0.55, head = 1.8, snout = "none", arms = "up", face = { eye = 0.01, blush = false } })
	k.o(0, h.y + 0.1, h.front + 0.08, 0.95, 0.95, 0.36, k.white)
	k.o(0, h.y + 0.1, h.front - 0.08, 0.6, 0.66, 0.24, k.d)
	k.o(0, h.y + 0.1, h.front - 0.17, 0.36, 0.46, 0.15, k.black)
	k.o(0.12, h.y + 0.25, h.front - 0.24, 0.17, 0.2, 0.08, k.white, 0, 0, 0, k.neon)
	k.o(0, h.y + 0.62, h.front + 0.1, 1, 0.24, 0.3, k.c, 0, 0, 4)
	k.oo(0.16, h.y - 0.52, h.front + 0.06, 0.17, 0.24, 0.13, k.white)
	k.o(0, h.top + 0.1, h.z - 0.15, 0.34, 0.62, 0.34, k.b, -14)
	k.oo(0.66, h.y - 0.1, h.z, 0.42, 0.36, 0.2, k.a, 0, 0, 20)
	k.o(0, -0.2, 0.15, 1.5, 0.6, 1.25, k.white)
	k.o(0.3, 0.55, -0.05, 0.5, 1.5, 1.1, k.white, 0, 0, 34)
	k.o(1.4, h.y + 0.4, -0.2, 0.9, 0.85, 0.85, k.c, 0, 0, 0, BRICK)
end
L["Little Medusa"] = function(k)
	local h = R.serpent(k, { w = 0.8, high = 1.8, stripes = { k.a, k.a, k.c }, head = 1.55, snout = "none", skin = k.b, face = { iris = k.d, lid = k.d } })
	for i = 0, 8 do -- snakes for hair
		local t = math.rad(-80 + i * 20)
		local x, y = math.sin(t), math.cos(t)
		k.chain(
			5,
			v(x * 0.6, h.y + y * 0.55, h.z + 0.05),
			v(x * 1, h.y + y * 1.15, h.z + 0.35),
			v(x * 1.35 + 0.1 * (i % 2 * 2 - 1), h.y + y * 1.2 + 0.2, h.z - 0.24),
			0.3,
			0.2,
			if i % 2 == 0 then k.a else k.c
		)
		k.o(x * 1.35 + 0.1 * (i % 2 * 2 - 1), h.y + y * 1.2 + 0.24, h.z - 0.36, 0.3, 0.24, 0.36, k.light(k.a, 0.2))
	end
	k.chains(3, v(0.3, 1.1, 0.1), v(0.95, 0.75, 0), v(0.75, 0.75, -0.6), 0.26, 0.24, k.b)
	k.o(0, 1.05, 0.2, 0.95, 0.3, 0.9, k.gold, 0, 0, 0, METAL)
	k.o(0, h.top - 0.2, h.z - 0.1, h.w * 0.8, 0.16, h.d * 0.86, k.gold, 0, 0, 0, METAL)
end
L["Pegasus"] = function(k)
	local h = R.beast(
		k,
		{
			girth = 1.2,
			len = 1.95,
			leg = 1.05,
			legw = 0.32,
			neck = 1.4,
			reach = 0.3,
			head = 1.2,
			ears = "cat",
			inner = k.b,
			snout = "dog",
			pale = k.b,
			tail = "bushy",
			tip = k.c,
			hoof = k.d,
			face = { iris = k.c },
		}
	)
	for i = 0, 6 do
		k.o(0, h.top + 0.02 - i * 0.26, h.z + 0.2 + i * 0.17, 0.36, 0.6, 0.55, if i % 2 == 0 then k.c else k.light(k.c, 0.5))
	end
	k.o(0, h.top, h.front + 0.36, 0.42, 0.5, 0.3, k.c, 24)
	k.wings(0.5, 0.95, 0.5, 8, 2.5, 0.44, 18, 112, { k.white, k.b, k.light(k.c, 0.5) }, { sweep = 26, taper = 0.5 })
	k.wings(0.5, 0.95, 0.42, 5, 1.4, 0.42, 25, 95, { k.b, k.white }, { sweep = 26, taper = 0.6 })
	k.o(0, h.y - 0.5, h.z + 0.3, 0.72, 0.2, 0.72, k.d, 0, 0, 0, METAL)
end
L["Chimera"] = function(k)
	local h = R.beast(k, { girth = 1.5, len = 2.1, leg = 0.7, legw = 0.48, head = 1.55, ears = "round", snout = "dog", tail = "stub", tip = k.a, face = { iris = k.white, lid = k.d, blush = false } })
	R.mane(k, h, { k.d, k.dark(k.d, 0.2) }, 1.1, 13)
	k.chain(4, v(0.45, 1, 0.2), v(1.15, 1.5, 0.15), v(1.2, 2.2, -0.2), 0.62, 0.5, k.b) -- the goat
	local g = R.head(k, 1.25, 2.4, -0.4, 0.95, { skin = k.b, snout = "dog", nose = k.pink, face = { eye = 0.7, glow = k.gold, blush = false } })
	k.chain(5, v(1.45, g.top - 0.1, -0.35), v(1.7, g.top + 0.55, -0.2), v(1.85, g.top + 0.4, 0.35), 0.22, 0.09, k.dark(k.d))
	k.chain(5, v(1.05, g.top - 0.1, -0.35), v(1, g.top + 0.65, -0.2), v(0.9, g.top + 0.6, 0.4), 0.22, 0.09, k.dark(k.d))
	k.chain(8, v(0, 0.5, 1.5), v(-0.6, 1, 2.8), v(-1.3, 2.4, 1.1), 0.52, 0.42, { k.c, k.light(k.c, 0.2) }) -- the snake
	local s = R.head(k, -1.35, 2.65, 0.75, 0.85, { skin = k.c, snout = "none", face = { eye = 0.65, glow = k.d, mouth = "fangs", blush = false } })
	k.chain(3, v(-1.35, s.y - 0.2, s.front), v(-1.35, s.y - 0.24, s.front - 0.3), v(-1.45, s.y - 0.36, s.front - 0.45), 0.08, 0.05, k.d)
	k.batwings(0.5, 0.9, 0.8, 1.5, k.d, k.a, 40)
	R.flame(k, 0, h.y - 0.4, h.front - 0.95, 0.55, { rgb(255, 120, 40), rgb(255, 220, 90) })
end
L["Atlas Tortoise"] = function(k)
	k.o(0, -0.05, 0.4, 2.7, 1.1, 2.9, k.b)
	R.shell(k, 0.45, 0.45, 2.6, 1.7, 2.7, k.a, k.dark(k.a, 0.18))
	for _, z in { -0.55, 1.4 } do
		k.oo(1.05, -0.6, z, 0.8, 0.85, 0.85, k.b)
	end
	R.head(k, 0, 0.65, -1.45, 1.35, { skin = k.b, snout = "none", face = { iris = k.c, sleepy = k.a } })
	k.box(0, 1.5, 0.4, 1.2, 0.24, 1.2, k.b, 0, 0, 0, Enum.Material.Marble)
	for _, x in { -0.4, 0.4 } do
		for _, z in { 0, 0.8 } do
			k.box(x, 1.95, z, 0.2, 0.75, 0.2, k.white, 0, 0, 0, Enum.Material.Marble)
		end
	end
	k.box(0, 2.38, 0.4, 1.2, 0.16, 1.2, k.b, 0, 0, 0, Enum.Material.Marble)
	k.o(0, 3.45, 0.4, 1.95, 1.95, 1.95, k.c)
	for i, p in { v(0.5, 0.4, -0.7), v(-0.55, 0.05, -0.75), v(0.1, -0.6, -0.7), v(0.85, -0.2, -0.2), v(-0.75, 0.6, 0), v(0, 0.85, 0.2) } do
		k.o(p.X, 3.45 + p.Y, 0.4 + p.Z, 0.7 - i * 0.04, 0.55, 0.42, rgb(110, 200, 110), 0, math.deg(math.atan2(p.X, -p.Z)) * -1)
	end
	k.hoop(0, 3.45, 0.4, 1.3, 0.12, "flat", k.d, METAL, CFrame.Angles(0.35, 0, 0.3), 18)
	k.oo(1, 1.25, 0.3, 0.36, 0.95, 0.36, k.d, 0, 0, 20, METAL)
end
L["Zeus, Stormfather"] = function(k)
	local h = R.biped(
		k,
		{
			girth = 1.75,
			tall = 1.75,
			leg = 0.55,
			armw = 0.55,
			legw = 0.55,
			skin = k.a,
			suit = k.a,
			belly = false,
			legs = k.b,
			feet = k.d,
			head = 1.5,
			headz = -0.1,
			snout = "none",
			arms = "up",
			face = { glow = k.c, lid = k.b, mouth = "none", blush = false },
		}
	)
	k.o(0, -0.05, 0.15, 1.95, 1.25, 1.6, k.b)
	k.o(0.2, 0.72, 0.05, 0.95, 1.75, 1.4, k.b, 0, 0, 32)
	k.o(0, 0.02, 0.12, 1.98, 0.24, 1.62, k.d, 0, 0, 0, METAL)
	k.oo(0.62, 1.2, -0.35, 0.36, 0.36, 0.2, k.d, 0, 0, 0, METAL)
	R.beard(k, h, k.b, 4)
	k.ring(0, h.y + 0.2, h.z + 0.2, 0.68, 11, "front", function(x, y, z, _, i)
		if y > h.y - 0.3 then
			k.o(x, y, z, 0.6, 0.6, 0.75, if i % 2 == 0 then k.b else k.light(k.c, 0.75))
		end
	end)
	k.ring(0, h.top - 0.2, h.z, 0.75, 13, "flat", function(x, y, z, a)
		k.o(x, y, z, 0.17, 0.2, 0.4, k.d, 0, a + 20, 0, METAL)
	end)
	for side = -1, 1, 2 do -- a bolt in each hand
		local x = side * 1.7
		k.box(x - 0.13, 2.75, -0.3, 0.3, 1.1, 0.24, k.d, 0, 0, -24, k.neon)
		k.box(x + 0.13, 2.1, -0.3, 0.3, 1.1, 0.24, k.d, 0, 0, -24, k.neon)
		k.box(x, 2.42, -0.3, 0.7, 0.24, 0.24, k.d, 0, 0, 14, k.neon)
		k.box(x + 0.28, 1.4, -0.3, 0.2, 0.62, 0.17, k.d, 0, 0, -24, k.neon)
	end
	for i, p in { v(0, -0.85, 0.3), v(0.95, -0.8, 0.1), v(-0.95, -0.8, 0.1), v(1.7, -0.7, 0.5), v(-1.7, -0.7, 0.5), v(0.5, -0.75, -0.75), v(-0.6, -0.75, -0.7) } do
		k.o(p.X, p.Y, p.Z, 1.3 - i * 0.04, 0.75, 1.1, if i % 2 == 0 then k.b else k.light(k.c, 0.7))
	end
	R.orbit(k, 1.1, 2.3, 7, 0.2, { k.d, k.c }, 0.5)
end

-- 22 Storybook Wood
L["Bookworm"] = function(k)
	for i = 0, 2 do -- a pile of books
		local tone = ({ k.c, rgb(74, 128, 200), rgb(90, 160, 100) })[i + 1]
		k.box(0, -0.8 + i * 0.42, 0.35, 2.2 - i * 0.2, 0.1, 1.7, tone, 0, i * 14 - 10)
		k.box(0, -0.64 + i * 0.42, 0.35, 2.05 - i * 0.2, 0.24, 1.55, k.b, 0, i * 14 - 10)
		k.box(0, -0.47 + i * 0.42, 0.35, 2.2 - i * 0.2, 0.1, 1.7, tone, 0, i * 14 - 10)
	end
	k.chain(7, v(1.1, -0.3, 0.6), v(0.5, 0.9, 0.9), v(0, 0.85, 0.3), 0.5, 0.85, { k.a, k.light(k.a, 0.2) })
	k.chain(3, v(0, 0.75, 0.3), v(0, 1.1, 0.35), v(0, 1.4, 0), 0.9, 0.95, { k.a, k.light(k.a, 0.2) })
	local h = R.head(k, 0, 1.95, -0.1, 1.4, { snout = "none" })
	k.hoop(0.34, h.y + 0.04, h.front - 0.13, 0.33, 0.08, "front", k.d, nil, nil, 10)
	k.hoop(-0.34, h.y + 0.04, h.front - 0.13, 0.33, 0.08, "front", k.d, nil, nil, 10)
	k.chains(3, v(0.24, h.top - 0.05, 0), v(0.4, h.top + 0.4, 0), v(0.62, h.top + 0.6, -0.1), 0.12, 0.1, k.a)
	k.oo(0.65, h.top + 0.68, -0.1, 0.24, 0.24, 0.24, k.c)
end
L["Inkblot"] = function(k)
	k.o(0, 0.3, 0.2, 2, 2, 1.9, k.a)
	k.o(0, -0.72, 0.2, 2.6, 0.5, 2.3, k.a)
	k.oo(1.2, -0.78, -0.3, 0.75, 0.36, 0.62, k.a)
	k.o(0.7, -0.85, -0.95, 0.5, 0.24, 0.42, k.a)
	k.face(0, 0.35, 0.2, 2, 2, 1.9, { glow = k.c, eye = 1.1 })
	k.oo(0.52, 0.86, -0.45, 0.6, 0.2, 0.2, k.b, 0, 0, -12)
	k.chain(5, v(0, 1.15, 0.2), v(0, 1.8, 0.2), v(0.45, 2, 0.1), 0.95, 0.24, k.a)
	k.chains(4, v(0.85, 0.3, 0), v(1.5, 0.4, -0.2), v(1.45, 0.9, -0.5), 0.36, 0.3, k.a)
	for i = 0, 5 do -- a quill
		k.o(1.5 + i * 0.09, 1.2 + i * 0.3, -0.55 + i * 0.03, 0.62 - math.abs(i - 2.5) * 0.1, 0.42, 0.1, k.c, 0, 0, -28)
	end
	k.box(1.42, 0.85, -0.55, 0.08, 0.8, 0.08, k.d, 0, 0, -16)
	for i, p in { v(-1.3, 1.7, 0), v(-1.6, 1.2, -0.3), v(1, 2.6, 0.4) } do
		k.o(p.X, p.Y, p.Z, 0.34 - i * 0.05, 0.42 - i * 0.05, 0.34 - i * 0.05, k.a)
	end
end
L["Biscuit Knight"] = function(k)
	local h = R.biped(k, { girth = 1.2, tall = 1.3, leg = 0.5, armw = 0.48, legw = 0.52, belly = false, head = 1.7, deep = 0.6, snout = "none", arms = "hold", feet = k.a })
	k.ring(0, h.y, h.front + 0.28, 0.68, 14, "front", function(x, y, z, a)
		k.o(x, y, z, 0.2, 0.34, 0.13, k.b, 0, 0, a)
	end)
	for i = 0, 2 do
		k.o(0, 0.82 - i * 0.36, -0.42 - (if i == 1 then 0.05 else 0), 0.26, 0.26, 0.2, ({ k.c, rgb(120, 220, 130), k.c })[i + 1])
	end
	k.oo(0.32, -0.55, -0.12, 0.5, 0.13, 0.2, k.b)
	k.box(0, h.top - 0.05, h.z + 0.1, 1.2, 0.42, 0.95, k.d, 0, 0, 0, METAL)
	k.fan(0, h.top + 0.1, h.z + 0.1, 3, 0.75, 0.24, -20, 20, k.c)
	k.box(0.95, 1.1, -0.8, 0.2, 2.1, 0.2, k.white, 0, 0, 0)
	for i = 0, 4 do
		k.box(0.95, 0.3 + i * 0.42, -0.8, 0.22, 0.17, 0.22, k.c, 0, 0, 30)
	end
	R.shield(k, -0.95, 0.65, -0.95, 0.95, k.c, k.b)
end
L["Cat in Boots"] = function(k)
	local h = R.biped(
		k,
		{
			girth = 1.15,
			tall = 1.35,
			leg = 0.6,
			legw = 0.5,
			legs = k.c,
			feet = k.dark(k.c, 0.25),
			head = 1.65,
			ears = "cat",
			arms = "hold",
			tail = "long",
			tip = k.b,
			face = { iris = rgb(120, 220, 130), eye = 1.15 },
		}
	)
	k.oo(0.3, -0.38, 0.15, 0.62, 0.2, 0.62, k.b)
	for i = -1, 1 do
		k.oo(0.24, h.top - 0.12, h.z - 0.35 + i * 0.3, 0.3, 0.13, 0.16, k.dark(k.a))
	end
	k.o(0.12, h.top + 0.1, h.z + 0.05, 2, 0.24, 1.9, k.c, 0, 0, -8)
	k.o(0.12, h.top + 0.32, h.z + 0.05, 1.05, 0.55, 1, k.c, 0, 0, -8)
	k.o(0.12, h.top + 0.2, h.z + 0.05, 1.12, 0.17, 1.08, k.gold, 0, 0, -8)
	k.chain(6, v(0.6, h.top + 0.2, h.z), v(1.2, h.top + 1, h.z + 0.3), v(1.6, h.top + 0.3, h.z + 0.9), 0.34, 0.42, k.b)
	R.cape(k, 0.85, 1.4, 1.5, k.d, k.dark(k.d))
	k.o(0, -0.05, 0.12, 1.2, 0.2, 1, k.gold, 0, 0, 0, METAL)
	k.box(1.05, 1.15, -0.85, 0.08, 2, 0.08, rgb(226, 234, 246), 0, 0, -10, METAL)
	k.hoop(0.9, 0.3, -0.85, 0.24, 0.08, "front", k.gold, METAL, nil, 8)
end
L["Big Bad Wolf"] = function(k)
	local h = R.biped(
		k,
		{
			girth = 1.6,
			tall = 1.6,
			leg = 0.5,
			armw = 0.5,
			legw = 0.55,
			head = 1.6,
			ears = "cat",
			ear = k.a,
			inner = k.c,
			snout = "dog",
			arms = "out",
			belly = k.c,
			tail = "bushy",
			tip = k.b,
			suit = k.a,
			face = { glow = k.d, lid = k.dark(k.a), blush = false },
		}
	)
	k.o(0, h.top - 0.05, h.z + 0.12, 1.5, 0.75, 1.35, k.c) -- grandmother's nightcap and glasses
	k.ring(0, h.top - 0.28, h.z + 0.05, 0.78, 12, "flat", function(x, y, z)
		k.o(x, y, z, 0.36, 0.24, 0.36, k.white)
	end)
	k.o(0.55, h.top + 0.36, h.z + 0.35, 0.42, 0.42, 0.42, k.white)
	k.hoop(0.38, h.y - 0.02, h.front - 0.22, 0.29, 0.07, "front", k.d, METAL, nil, 9)
	k.hoop(-0.38, h.y - 0.02, h.front - 0.22, 0.29, 0.07, "front", k.d, METAL, nil, 9)
	for i = -2, 2 do
		k.o(i * 0.17, h.y - 0.52, h.front - 0.4 + math.abs(i) * 0.1, 0.13, 0.24, 0.13, k.white)
	end
	k.ring(0, -0.35, 0.15, 0.72, 11, "flat", function(x, y, z)
		k.o(x, y, z, 0.5, 0.42, 0.42, k.light(k.c, 0.35))
	end)
	for side = -1, 1, 2 do
		for i = -1, 1 do
			k.o(side * 1.85 + i * 0.12, 0.98, -0.6, 0.1, 0.13, 0.36, k.white)
		end
	end
end
L["Magic Mirror"] = function(k)
	k.hoop(0, 1.5, 0.2, 1.5, 0.42, "front", k.c, METAL, nil, 20)
	k.o(0, 1.5, 0.22, 2.75, 2.75, 0.2, k.a, 0, 0, 0, GLASS)
	k.o(0, 1.5, 0.1, 2.35, 2.35, 0.17, k.b, 0, 0, 0, k.neon, 0.25)
	k.o(0, 1.45, -0.05, 1.5, 1.75, 0.36, k.d, 0, 0, 0, nil, 0.1)
	k.face(0, 1.5, -0.05, 1.5, 1.6, 0.36, { glow = k.b, lid = k.a, blush = false })
	k.ring(0, 1.5, 0.12, 1.62, 6, "front", function(x, y, z, _, i)
		k.o(x, y, z, 0.42, 0.42, 0.36, if i % 2 == 0 then rgb(255, 90, 130) else rgb(90, 220, 255), 0, 0, 0, k.neon)
	end)
	k.fan(0, 2.95, 0.15, 5, 0.95, 0.34, -56, 56, { k.c, k.light(k.c, 0.4) }, { material = METAL })
	k.o(0, 3.2, 0, 0.5, 0.5, 0.36, k.d, 0, 0, 0, k.neon)
	k.chains(6, v(1.5, 0.7, 0.2), v(2.3, 0.3, 0.2), v(2, 1.3, 0.1), 0.3, 0.13, k.c, METAL)
	k.oo(0.62, -0.4, 0.2, 0.42, 0.75, 0.5, k.c, 0, 0, 24, METAL)
	k.oo(0.8, -0.85, 0.05, 0.7, 0.3, 0.85, k.c, 0, 0, 0, METAL)
	R.orbit(k, 1.4, 2.4, 6, 0.24, { k.b, k.a }, 0.7)
end
L["Beanstalk Giant"] = function(k)
	local h = R.biped(
		k,
		{
			girth = 1.95,
			tall = 1.7,
			leg = 0.55,
			armw = 0.62,
			legw = 0.65,
			skin = k.b,
			suit = k.a,
			belly = k.dark(k.a, 0.12),
			legs = k.c,
			feet = k.dark(k.c),
			hand = k.b,
			head = 1.35,
			snout = "pig",
			pale = k.b,
			arms = "hold",
			face = { eye = 0.8 },
		}
	)
	R.beard(k, h, rgb(214, 110, 50), 3)
	k.ring(0, h.y + 0.25, h.z + 0.2, 0.58, 9, "front", function(x, y, z)
		if y > h.y then
			k.o(x, y, z, 0.5, 0.42, 0.6, rgb(214, 110, 50))
		end
	end)
	k.o(0, -0.05, 0.13, 2.05, 0.3, 1.65, k.c)
	k.box(0, -0.05, -0.72, 0.42, 0.42, 0.1, k.d, 0, 0, 0, METAL)
	k.chain(12, v(-1.5, -0.9, 0.8), v(-3, 1.6, 0.9), v(-0.6, 4, 0.9), 0.55, 0.24, { k.a, k.light(k.a, 0.15) })
	for i, p in { v(-1.9, 0.1, 0.6), v(-2.1, 1.2, 0.6), v(-1.9, 2.1, 0.6), v(-1.4, 3, 0.6), v(-0.6, 3.7, 0.7) } do
		k.o(p.X + (i % 2 * 0.8 - 0.4), p.Y, p.Z, 0.85, 0.5, 0.13, k.light(k.a, 0.1), 0, 0, if i % 2 == 0 then 30 else -30)
	end
	k.o(-0.4, 4.15, 0.9, 1.1, 0.5, 0.8, k.white)
	k.o(0.2, 4.05, 0.9, 0.8, 0.42, 0.7, k.white)
	k.box(1.5, 1.2, -0.95, 0.5, 2.5, 0.5, k.c, 0, 0, 10, WOOD)
	k.o(1.28, 2.45, -0.95, 0.95, 0.95, 0.95, k.c, 0, 0, 0, WOOD)
	k.o(-1.1, 0.45, -0.95, 0.6, 0.75, 0.6, k.d, 0, 0, 0, METAL)
end
L["The Storyteller"] = function(k)
	local h = R.spirit(k, { w = 1.65, skin = k.a, hand = k.b, head = 1.55, hem = 8, snout = "beak", nose = k.c, pale = k.b, face = { eye = 1.1, iris = k.c, mouth = "none", blush = false } })
	k.oo(0.36, h.y + 0.02, h.front + 0.18, 0.85, 0.85, 0.24, k.b)
	k.oo(0.36, h.y + 0.03, h.front, 0.46, 0.55, 0.2, k.black)
	k.oo(0.42, h.y + 0.13, h.front - 0.1, 0.17, 0.2, 0.1, k.white, 0, 0, 0, k.neon)
	R.wizardhat(k, h, k.d, k.c)
	for side = -1, 1, 2 do -- the great open book
		k.box(side * 0.78, 0.35, -1.25, 1.5, 0.13, 1.35, k.c, 30, 0, side * 12)
		k.box(side * 0.74, 0.46, -1.27, 1.36, 0.17, 1.2, k.b, 30, 0, side * 12)
		for i = 0, 2 do
			k.box(side * 0.74, 0.68 - i * 0.12, -1.03 - i * 0.24, 0.95, 0.03, 0.08, k.a, 30, 0, side * 12)
		end
	end
	for i = 0, 8 do -- pages rising out of it
		local t = i / 9 * math.pi * 2
		k.box(math.cos(t) * 2, 1 + i * 0.3, 0.2 + math.sin(t) * 1.6, 0.6, 0.75, 0.05, if i % 3 == 0 then k.c else k.b, 20, -math.deg(t), i * 24)
	end
	R.star(k, 0, 1.35, -1.35, 0.6, k.c)
	k.o(0.55, 1.75, -1.3, 0.34, 0.34, 0.34, k.d, 0, 0, 0, k.neon)
	k.o(-0.6, 1.6, -1.3, 0.34, 0.34, 0.34, rgb(255, 110, 160), 0, 0, 0, k.neon)
	k.wings(0.55, 1.2, 0.65, 6, 2, 0.5, 30, 118, { k.b, k.a, k.d }, { sweep = 25, taper = 0.6, shape = "Block", thick = 0.06 })
end

-- 23 Toxic Works
L["Slime Drop"] = function(k)
	k.o(0, 0.2, 0, 2.5, 2.2, 2.4, k.a, 0, 0, 0, GLASS, 0.12)
	k.o(0, -0.55, 0, 2.7, 0.9, 2.6, k.a, 0, 0, 0, GLASS, 0.12)
	k.o(0.1, 1.2, 0, 0.95, 1.1, 0.95, k.a, 0, 0, -10, GLASS, 0.12)
	k.o(0.28, 1.75, 0, 0.42, 0.7, 0.42, k.a, 0, 0, -26, GLASS, 0.12)
	k.o(0, 0.3, 0, 1.3, 1.3, 1.3, k.c)
	k.face(0, 0.2, 0, 2.5, 2.2, 2.4, { eye = 1.3 })
	for i, p in { v(0.7, 0.95, -0.55), v(-0.8, -0.2, -0.7), v(0.85, -0.35, -0.55) } do
		k.o(p.X, p.Y, p.Z, 0.36 - i * 0.06, 0.36 - i * 0.06, 0.2, k.b, 0, 0, 0, k.neon)
	end
	k.o(1.4, -0.85, -0.5, 0.6, 0.3, 0.6, k.a)
	k.o(-1.35, -0.85, 0.1, 0.5, 0.26, 0.5, k.a)
end
L["Hazmat Hamster"] = function(k)
	local h = R.biped(
		k,
		{
			girth = 1.45,
			tall = 1.35,
			leg = 0.4,
			legw = 0.55,
			armw = 0.48,
			skin = k.b,
			suit = k.a,
			belly = k.a,
			feet = k.c,
			hand = k.c,
			head = 1.4,
			ears = "round",
			snout = "cat",
			pale = k.white,
			arms = "hold",
		}
	)
	k.o(0, h.y, h.z, 1.9, 1.75, 1.75, k.d, 0, 0, 0, GLASS, 0.7)
	k.o(0, h.y - 0.72, h.z, 1.5, 0.3, 1.4, k.c)
	k.o(0, h.top + 0.05, h.z + 0.3, 1.5, 0.95, 1.3, k.a, 0, 0, 0, nil, 0)
	k.o(0, 0.45, -0.52, 0.62, 0.62, 0.2, k.c)
	for i = 0, 2 do
		local t = math.rad(i * 120 + 90)
		k.o(math.cos(t) * 0.15, 0.45 + math.sin(t) * 0.15, -0.62, 0.2, 0.2, 0.1, k.a, 0, 0, 0, k.neon)
	end
	k.oo(0.32, 0.5, 0.95, 0.46, 1.1, 0.46, k.c, 0, 0, 0, METAL)
	k.o(0.6, 0.35, -0.95, 0.42, 0.62, 0.42, rgb(180, 255, 60), 0, 0, 0, k.neon)
	k.o(0.6, 0.72, -0.95, 0.24, 0.2, 0.24, k.white)
end
L["Barrel Gator"] = function(k)
	k.legs(0.62, -0.15, 1.15, 0.5, 0.45, k.a)
	for i = 0, 4 do
		k.o(0, 0.15, -0.35 + i * 0.42, 1.75 - (i - 2) ^ 2 * 0.05, 1.7 - (i - 2) ^ 2 * 0.05, 0.6, k.c, 0, 0, 0, METAL)
	end
	for _, z in { -0.1, 1.05 } do
		k.o(0, 0.15, z, 1.8, 1.75, 0.2, k.d, 0, 0, 0, METAL)
	end
	k.oo(0.8, 0.3, 0.48, 0.24, 0.75, 0.75, k.black)
	k.oo(0.88, 0.4, 0.48, 0.17, 0.3, 0.3, k.c, 0, 0, 0, k.neon)
	k.chain(6, v(0, 0.1, 1.5), v(0, 0.1, 2.5), v(0.9, 0.2, 2.8), 0.85, 0.2, { k.a, k.dark(k.a) })
	R.head(k, 0, 0.65, -1, 1.45, { snout = "croc", face = { glow = k.c, lid = k.d, blush = false } })
	k.oo(0.4, 1.25, -1, 0.42, 0.42, 0.42, k.a)
	k.o(0.3, 1.02, 0.2, 0.85, 0.24, 0.75, rgb(180, 255, 60), 0, 0, 0, k.neon)
	k.o(0.72, 0.55, 0.05, 0.2, 0.85, 0.2, rgb(180, 255, 60), 0, 0, 0, k.neon)
end
L["Two-Headed Rat"] = function(k)
	k.o(0, 0.1, 0.55, 1.75, 1.45, 1.8, k.a)
	k.o(0, -0.05, 0.3, 1.4, 1.1, 1.5, k.b)
	k.legs(0.55, 0, 1.1, 0.4, 0.4, k.b)
	k.chain(8, v(0, 0, 1.4), v(0, 0, 2.6), v(1, 0.9, 2.4), 0.26, 0.1, k.b)
	local one = R.head(k, 0.72, 1.2, -0.35, 1.25, { ears = "round", snout = "dog", nose = k.pink, face = { glow = k.c, lid = k.d, blush = false } })
	R.head(k, -0.72, 1.1, -0.45, 1.25, { ears = "round", snout = "dog", nose = k.pink, face = { eye = 0.95 } })
	k.oo(0.72, 0.62, 0, 0.75, 0.75, 0.75, k.a)
	k.o(0.72, one.y - 0.75, one.front - 0.05, 0.2, 0.36, 0.13, k.white)
	k.o(-0.72, one.y - 0.85, one.front - 0.15, 0.2, 0.36, 0.13, k.white)
	for i, p in { v(0.5, 0.75, 0.6), v(-0.4, 0.8, 0.9), v(0.75, 0.3, 0.9), v(-0.8, 0.35, 0.4) } do
		k.o(p.X, p.Y, p.Z, 0.36 - i * 0.02, 0.3, 0.36, k.c, 0, 0, 0, k.neon)
	end
end
L["Glow Roach"] = function(k)
	k.o(0, 0, 0.6, 1.7, 1, 2.5, k.a)
	k.oo(0.42, 0.24, 0.8, 0.95, 0.8, 2.3, k.c, 0, 6)
	k.o(0, -0.1, 0.9, 1.5, 0.75, 2.2, k.b, 0, 0, 0, k.neon)
	for i = 0, 2 do
		k.oo(0.5, 0.6, 0.2 + i * 0.6, 0.34, 0.17, 0.36, k.b, 0, 0, -16, k.neon)
		k.chains(4, v(0.7, -0.05, 0.1 + i * 0.5), v(1.6, 0.45, -0.1 + i * 0.7), v(1.75, -0.95, -0.2 + i * 0.85), 0.2, 0.13, k.c)
	end
	R.head(k, 0, 0.35, -0.85, 1.3, { snout = "none", face = { iris = k.b } })
	k.chains(7, v(0.3, 0.85, -1.1), v(0.6, 1.9, -1.7), v(1.4, 2.1, -1.4), 0.11, 0.07, k.c)
	k.oo(1.42, 2.12, -1.4, 0.24, 0.24, 0.24, k.d, 0, 0, 0, k.neon)
	k.oo(0.2, -0.1, -1.5, 0.13, 0.34, 0.2, k.d, 20, 0, 14)
end
L["Ooze Golem"] = function(k)
	k.o(0, 0.65, 0.2, 2.4, 2.2, 1.9, k.a, 0, 0, 0, GLASS, 0.08)
	k.o(0, 0.65, 0.2, 1.5, 1.4, 1.2, k.c)
	k.o(0, -0.65, 0.2, 2.7, 0.8, 2.2, k.c)
	k.chains(4, v(1, 1.1, 0.1), v(1.9, 0.9, 0), v(1.8, 0, -0.4), 0.8, 1, k.a)
	k.oo(1.8, -0.25, -0.45, 1.1, 0.95, 1.1, k.a)
	k.o(0, 2, 0, 1.6, 1.3, 1.45, k.a)
	k.o(0.34, 2.1, -0.6, 0.6, 0.6, 0.3, k.d, 0, 0, 0, k.neon)
	k.o(-0.36, 2.05, -0.6, 0.42, 0.42, 0.3, k.d, 0, 0, 0, k.neon)
	k.o(0.36, 2.1, -0.74, 0.24, 0.3, 0.15, k.black)
	k.o(-0.36, 2.05, -0.74, 0.18, 0.24, 0.15, k.black)
	k.o(0, 1.65, -0.62, 0.8, 0.36, 0.3, k.c)
	k.oo(0.2, 1.78, -0.74, 0.15, 0.24, 0.13, k.white)
	for i, p in { v(0.7, 1.55, -0.5), v(-0.75, 1.4, -0.55), v(0.3, 0.2, -0.75), v(-0.4, -0.1, -0.75), v(1.6, -0.75, -0.7), v(-1.6, -0.7, -0.75) } do
		k.o(p.X, p.Y, p.Z, 0.26, 0.7 - i * 0.04, 0.26, k.b)
	end
	k.box(0.3, 0.7, -0.5, 0.62, 0.16, 0.16, k.white, 0, 0, 30) -- a bone it swallowed
	k.o(0.62, 0.9, -0.5, 0.26, 0.26, 0.24, k.white)
	k.o(-0.02, 0.5, -0.5, 0.26, 0.26, 0.24, k.white)
	k.o(-0.5, 0.95, 0.75, 0.9, 1, 0.75, k.dark(k.c), 0, 0, 20, METAL)
	for i = 0, 4 do
		k.o(-1.1 + i * 0.55, 2.95 + i % 2 * 0.36, 0.1, 0.24, 0.24, 0.24, k.b, 0, 0, 0, GLASS, 0.2)
	end
end
L["Plague Doctor"] = function(k)
	local h = R.spirit(k, { w = 1.5, skin = k.a, hand = k.c, head = 1.35, hem = 8, snout = "none", face = { eye = 0.01, blush = false } })
	k.o(0, h.y, h.front + 0.28, 1.05, 1, 0.8, k.b)
	k.chain(6, v(0, h.y - 0.05, h.front - 0.05), v(0, h.y + 0.02, h.front - 0.9), v(0, h.y - 0.65, h.front - 1.4), 0.62, 0.16, k.b)
	k.oo(0.3, h.y + 0.16, h.front - 0.1, 0.42, 0.42, 0.2, k.c, 0, -14, 0, METAL)
	k.oo(0.31, h.y + 0.16, h.front - 0.18, 0.28, 0.28, 0.14, k.d, 0, -14, 0, k.neon)
	R.brim(k, h, k.a, 1.7)
	k.box(0, h.top + 0.3, h.z, 0.95, 0.75, 0.95, k.a)
	k.box(0, h.top + 0.1, h.z, 0.99, 0.17, 0.99, k.c)
	k.o(0, 1.3, 0.2, 1.7, 0.42, 1.4, k.dark(k.a, 0.4))
	R.staff(k, 1.25, 0.45, -0.95, 2.8, k.c, k.d)
	k.wings(1.25, 2.85, -0.95, 3, 0.75, 0.24, 50, 105, k.b, { sweep = 0 })
	for i = 0, 2 do
		k.o(-0.42 + i * 0.42, 0.42, -0.6, 0.26, 0.46, 0.26, ({ k.d, rgb(255, 90, 160), rgb(110, 200, 255) })[i + 1], 0, 0, 0, k.neon)
		k.o(-0.42 + i * 0.42, 0.72, -0.6, 0.15, 0.16, 0.15, k.c)
	end
	k.o(-1.25, 1.35, -0.8, 0.62, 0.55, 0.55, k.a) -- a crow on its hand
	k.o(-1.25, 1.7, -0.95, 0.42, 0.42, 0.42, k.a)
	k.o(-1.25, 1.65, -1.25, 0.15, 0.13, 0.36, k.b)
	k.o(-1.13, 1.75, -1.12, 0.1, 0.1, 0.1, k.d, 0, 0, 0, k.neon)
	k.ring(0, -0.6, 0.2, 1.5, 8, "flat", function(x, y, z, _, i)
		k.o(x, y + i % 2 * 0.14, z, 0.85, 0.42, 0.7, k.d, 0, 0, 0, GLASS, 0.55)
	end)
end
L["Meltdown"] = function(k)
	k.o(0, 0.55, 0.3, 1.7, 2.2, 1.7, k.a, 0, 0, 0, METAL) -- a cooling tower with a temper
	k.o(0, -0.35, 0.3, 2.3, 1.1, 2.3, k.a, 0, 0, 0, METAL)
	k.o(0, 1.6, 0.3, 2, 0.7, 2, k.a, 0, 0, 0, METAL)
	k.o(0, 1.85, 0.3, 1.7, 0.36, 1.7, k.c, 0, 0, 0, k.neon)
	k.o(0, 0.55, 0.3, 1.78, 0.34, 1.78, k.b)
	for i = 0, 7 do
		local t = i / 8 * math.pi * 2
		k.box(math.sin(t) * 0.85, 0.55, 0.3 + math.cos(t) * 0.85, 0.24, 0.36, 0.1, k.black, 0, math.deg(t), 28)
	end
	for i, p in { v(0.5, -0.2, -0.78), v(-0.6, 0, -0.68), v(0.75, 1.15, -0.35), v(-0.55, 1.2, -0.48) } do
		k.box(p.X, p.Y, p.Z, 0.13, 0.62, 0.13, k.d, 0, 0, i * 48, k.neon)
	end
	k.oo(0.38, 1.12, -0.52, 0.55, 0.46, 0.24, k.d, 0, 0, 16, k.neon)
	k.oo(0.38, 1.12, -0.63, 0.2, 0.3, 0.12, k.black)
	k.box(0, 0.12, -0.72, 0.9, 0.42, 0.24, k.black)
	for i = -2, 2 do
		k.o(i * 0.18, 0.26 - (i % 2) * 0.26, -0.85, 0.16, 0.24, 0.12, k.c, 0, 0, 0, k.neon)
	end
	for side = -1, 1, 2 do -- pipe arms ending in fuel rods
		k.chain(5, v(side * 0.95, 0.9, 0.2), v(side * 1.9, 1.3, 0.1), v(side * 1.85, 0.3, -0.5), 0.42, 0.42, { k.a, k.b }, METAL)
		k.o(side * 1.85, 0.05, -0.6, 0.75, 0.75, 0.75, k.dark(k.a), 0, 0, 0, METAL)
		for i = -1, 1 do
			k.box(side * 1.85 + i * 0.22, -0.3, -0.95, 0.16, 0.16, 0.75, k.c, 0, i * -12, 0, k.neon)
		end
	end
	for i = 0, 6 do -- the cloud
		local t = i / 7 * math.pi * 2
		k.o(math.cos(t) * 0.8, 3.35, 0.3 + math.sin(t) * 0.8, 1.15, 0.95, 1.15, if i % 2 == 0 then k.d else k.b)
	end
	k.o(0, 2.55, 0.3, 0.85, 1.4, 0.85, k.b, 0, 0, 0, k.neon)
	k.o(0, 3.7, 0.3, 1.5, 1.1, 1.5, k.d)
	k.oo(0.62, -0.85, -0.1, 0.8, 0.4, 1.1, k.b)
	k.hoop(0, 0.6, 0.3, 2.45, 0.13, "flat", k.c, k.neon, CFrame.Angles(0.25, 0, 0.25), 18)
end

-- 24 Dragonkeep
L["Squire Mouse"] = function(k)
	local h = R.biped(k, { girth = 1.1, tall = 1.15, leg = 0.4, suit = k.c, belly = k.d, head = 1.5, ears = "round", snout = "cat", arms = "hold", tail = "tuft", tip = k.a })
	k.o(0, h.top - 0.12, h.z + 0.05, 1.35, 0.6, 1.25, k.c, 0, 0, 0, METAL)
	k.box(0, h.top - 0.15, h.front + 0.12, 0.16, 0.5, 0.13, k.c, -14, 0, 0, METAL)
	k.fan(0, h.top + 0.1, h.z, 3, 0.6, 0.2, 0, 60, k.d, { sweep = 90 })
	R.sword(k, 0.88, 0.5, -0.75, 0.85, rgb(196, 146, 92), k.dark(k.a))
	R.shield(k, -0.88, 0.45, -0.85, 0.75, k.d, k.c)
end
L["Jousting Snail"] = function(k)
	k.o(0, -0.7, 0.4, 1.2, 0.6, 3, k.a)
	k.chain(4, v(0, -0.5, -0.7), v(0, 0, -1.2), v(0, 0.7, -0.95), 0.85, 0.8, k.a)
	k.o(0, 0.5, 0.75, 1.1, 2.1, 2.1, k.b)
	for i = 0, 9 do
		local t = i * 0.72
		local r = 0.88 - i * 0.08
		k.oo(0.5 + i * 0.012, 0.5 + math.sin(t) * r, 0.75 + math.cos(t) * r, 0.24, 0.42 - i * 0.02, 0.42 - i * 0.02, if i % 2 == 0 then k.c else k.d)
	end
	local h = R.head(k, 0, 1, -1, 1.15, { snout = "none", face = { eye = 0.01 } })
	k.o(0, h.top - 0.05, h.z + 0.1, 1.1, 0.55, 1.05, rgb(168, 178, 194), 0, 0, 0, METAL)
	k.chains(3, v(0.26, h.top, -1.1), v(0.36, h.top + 0.4, -1.25), v(0.42, h.top + 0.7, -1.3), 0.17, 0.17, k.a)
	k.oo(0.42, h.top + 0.86, -1.32, 0.46, 0.5, 0.46, k.white)
	k.oo(0.42, h.top + 0.86, -1.52, 0.24, 0.34, 0.15, k.black)
	R.plume(k, { top = h.top + 0.1, z = -0.75 }, { k.c, k.d }, 0.7)
	for i = 0, 7 do
		k.box(0.85, 0.5, 0.9 - i * 0.42, 0.24 - i * 0.02, 0.24 - i * 0.02, 0.43, if i % 2 == 0 then k.c else k.white, 0, 0, 0)
	end
	k.o(0.85, 0.5, 0.1, 0.6, 0.6, 0.2, k.d, 0, 0, 0, METAL)
	k.o(0, 1.3, 0.75, 1.2, 0.5, 1.1, k.c)
end
L["Wizard Toad"] = function(k)
	local h = R.biped(
		k,
		{ girth = 1.65, tall = 1.25, leg = 0.3, armw = 0.4, suit = k.c, belly = k.d, legs = k.c, feet = k.a, hand = k.a, head = 1.75, oval = 0.72, snout = "none", arms = "hold", face = { eye = 0.01 } }
	)
	k.oo(0.5, h.top - 0.1, h.z - 0.36, 0.62, 0.62, 0.55, k.a)
	k.oo(0.52, h.top - 0.08, h.z - 0.62, 0.4, 0.44, 0.17, k.b)
	k.oo(0.52, h.top - 0.08, h.z - 0.7, 0.34, 0.2, 0.1, k.black)
	k.box(0, h.y - 0.22, h.front + 0.02, 0.95, 0.06, 0.1, k.dark(k.a, 0.5))
	for i, p in { v(0.6, 0.1, -0.45), v(-0.62, 0.2, -0.42), v(0.75, -0.15, -0.2) } do
		k.o(p.X, h.y + p.Y, h.z + p.Z, 0.24 - i * 0.02, 0.24, 0.2, k.dark(k.a, 0.2))
	end
	R.wizardhat(k, { x = 0, top = h.top + 0.15, h = h.h, z = h.z + 0.1, w = h.w * 0.92, d = h.d * 0.92 }, k.c, k.d)
	R.beard(k, h, k.white, 3)
	R.staff(k, 1.1, 0.4, -0.85, 2.7, nil, rgb(110, 230, 255))
end
L["Moat Croc"] = function(k)
	k.o(0, -0.35, 0.8, 1.7, 1.05, 3, k.a)
	k.o(0, -0.5, 0.7, 1.4, 0.8, 2.7, k.b)
	k.legs(0.8, 0, 1.7, 0.35, 0.45, k.a, k.dark(k.a))
	k.chain(6, v(0, -0.4, 2.1), v(0, -0.4, 3.1), v(0.9, -0.2, 3.4), 0.85, 0.2, k.a)
	R.head(k, 0, 0.1, -1, 1.5, { snout = "croc", oval = 0.72, face = { iris = k.d, lid = k.dark(k.a), blush = false } })
	k.box(0, 0.45, 0.8, 1.5, 0.42, 1.5, k.c, 0, 0, 0, BRICK) -- a small castle on its back
	for _, x in { -0.62, 0.62 } do
		for _, z in { 0.15, 1.45 } do
			k.box(x, 0.95, z, 0.5, 1.3, 0.5, k.c, 0, 0, 0, BRICK)
			for i = 0, 2 do
				k.o(x, 1.65 + i * 0.2, z, 0.72 - i * 0.24, 0.3, 0.72 - i * 0.24, rgb(214, 70, 70))
			end
		end
	end
	k.box(0, 0.85, 0.1, 0.42, 0.62, 0.2, k.dark(k.c, 0.6))
	k.box(0, 2, 0.8, 0.08, 1.5, 0.08, k.d, 0, 0, 0, METAL)
	k.box(0.3, 2.55, 0.8, 0.55, 0.36, 0.05, k.d)
end
L["Griffin"] = function(k)
	local h = R.beast(
		k,
		{
			girth = 1.4,
			len = 2,
			leg = 0.8,
			legw = 0.45,
			neck = 1.05,
			reach = 0.15,
			head = 1.4,
			skin = k.a,
			pale = k.b,
			snout = "beak",
			nose = k.d,
			tail = "tuft",
			tip = k.c,
			hoof = k.d,
			face = { iris = k.d, lid = k.b, blush = false },
		}
	)
	k.o(0, h.y + 0.05, h.z + 0.08, h.w * 1.04, h.h * 1.06, h.d * 0.96, k.b)
	for i = -2, 2 do
		k.o(i * 0.24, h.y - 0.72 - (2 - math.abs(i)) * 0.12, h.z + 0.05 - (2 - math.abs(i)) * 0.06, 0.42, 0.62, 0.42, k.b)
	end
	k.oo(0.42, h.top + 0.08, h.z + 0.1, 0.24, 0.7, 0.24, k.c, 0, 0, -20)
	k.wings(0.5, 0.9, 0.5, 8, 2.4, 0.44, 24, 118, { k.c, k.a, k.b }, { sweep = 24, taper = 0.5 })
	k.o(0, 0.95, 0.75, 1.1, 0.4, 0.9, rgb(200, 60, 70))
	k.oo(0.62, 0.55, 0.75, 0.14, 0.55, 0.55, k.d, 0, 0, 0, METAL)
end
L["Black Knight"] = function(k)
	local h = R.biped(
		k,
		{
			girth = 1.65,
			tall = 1.65,
			leg = 0.55,
			armw = 0.52,
			legw = 0.55,
			belly = k.b,
			legs = k.a,
			feet = k.b,
			hand = k.b,
			head = 1.4,
			snout = "none",
			arms = "hold",
			face = { eye = 0.01, blush = false },
		}
	)
	R.helmet(k, { x = 0, y = h.y - 0.05, z = h.z, w = h.w * 1.02, h = h.h * 1.2, d = h.d, top = h.top, front = h.front }, k.a, k.b, k.d)
	k.box(0, h.y - 0.2, h.front - 0.1, 0.13, 0.85, 0.2, k.b, 0, 0, 0, METAL)
	R.horns(k, h, "bull", k.b, 1)
	R.plume(k, h, { k.c, k.dark(k.c) }, 1.1)
	k.oo(1, 1.35, 0.1, 0.95, 0.7, 0.95, k.b, 0, 0, -12, METAL)
	k.oo(1.1, 1.72, 0.1, 0.2, 0.62, 0.2, k.a, 0, 0, -18, METAL)
	R.cape(k, 1.35, 2.2, 2, k.c, k.dark(k.c))
	k.box(0, 0.62, -0.72, 0.42, 0.42, 0.13, k.d, 0, 0, 45, k.neon)
	R.sword(k, 1.25, 0.5, -0.95, 1.65, k.b, k.c)
	k.box(1.25, 2.1, -1.02, 0.1, 2.2, 0.08, k.d, 0, 0, 0, k.neon)
	R.shield(k, -1.25, 0.5, -1, 1.15, k.a, k.c)
end
L["Castle Tortoise"] = function(k)
	k.o(0, -0.15, 0.5, 2.7, 1.1, 3, k.a)
	for _, z in { -0.5, 1.5 } do
		k.oo(1.1, -0.6, z, 0.8, 0.85, 0.85, k.a)
	end
	R.head(k, 0, 0.45, -1.5, 1.4, { snout = "none", face = { sleepy = k.dark(k.a) } })
	k.box(0, 0.45, 0.5, 2.4, 0.8, 2.4, k.c, 0, 0, 0, BRICK)
	k.box(0, 1.5, 0.6, 1.3, 1.5, 1.3, k.b, 0, 0, 0, BRICK)
	for _, x in { -1, 1 } do
		for _, z in { -0.5, 1.5 } do
			k.box(x, 1.05, z, 0.72, 1.6, 0.72, k.b, 0, 0, 0, BRICK)
			for i = 0, 3 do
				k.o(x, 1.9 + i * 0.24, z, 1 - i * 0.25, 0.36, 1 - i * 0.25, k.d)
			end
		end
	end
	for i = 0, 7 do
		local t = i / 8 * math.pi * 2
		k.box(math.cos(t) * 0.62, 2.35, 0.6 + math.sin(t) * 0.62, 0.3, 0.36, 0.3, k.c, 0, 0, 0, BRICK)
	end
	k.box(0, 0.95, -0.12, 0.6, 0.85, 0.14, rgb(110, 74, 48), 0, 0, 0, WOOD)
	k.boxes(0.4, 1.75, -0.08, 0.2, 0.34, 0.1, rgb(255, 214, 110), 0, 0, 0, k.neon)
	k.box(0, 3.1, 0.6, 0.1, 1.6, 0.1, k.gold, 0, 0, 0, METAL)
	k.box(0.42, 3.65, 0.6, 0.8, 0.5, 0.06, k.d)
	k.crown(0, 2.75, 0.6, 0.8)
end
L["Elder Dragonlord"] = function(k)
	local h = R.dragon(k, { girth = 1.65, neck = 0.85, head = 1.6, span = 2.3, bone = k.c, skin2 = k.a, spikes = k.d, snout = "croc", face = { glow = k.d, lid = k.c, blush = false } })
	R.horns(k, h, "goat", k.b, 1.4)
	k.chains(4, v(0.6, h.y, h.z + 0.2), v(1.1, h.y + 0.1, h.z + 0.35), v(1.35, h.y + 0.5, h.z + 0.6), 0.24, 0.08, k.b)
	k.crown(0, h.top + 0.05, h.z - 0.05, 1.1, nil, k.d)
	R.beard(k, { x = 0, y = h.y - 0.1, z = h.z, w = h.w * 0.8, h = h.h, front = h.front - 0.3 }, k.b, 4)
	k.oo(0.85, 0.75, 0.35, 0.75, 0.62, 0.95, k.b, 0, 0, -20, METAL)
	k.o(0, 0.62, -0.28, 0.6, 0.6, 0.24, k.d, 0, 0, 0, k.neon)
	k.hoop(0, 0.62, -0.34, 0.36, 0.1, "front", k.b, METAL, nil, 10)
	for i = 0, 3 do -- the hoard
		local t = i / 4 * math.pi * 2 + 0.6
		k.o(math.cos(t) * 1.55, -0.85, 0.4 + math.sin(t) * 1.45, 0.75, 0.42, 0.7, k.gold, 0, i * 40, 0, METAL)
	end
	k.o(1.3, -0.5, -0.75, 0.36, 0.36, 0.36, rgb(90, 220, 255), 0, 0, 0, k.neon)
	k.o(-1.35, -0.5, -0.65, 0.36, 0.36, 0.36, rgb(120, 240, 150), 0, 0, 0, k.neon)
end
return L
