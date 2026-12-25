--!strict
-- Every fish, where it lives, the rods, and the 3D models. Fishing is separate from pet luck: only rods change the odds,
-- and rods only cost pearls, which can't be bought.
local Config = require(script.Parent.Config)
local Landscape = require(script.Parent.Landscape)

export type Def = {
	name: string,
	tier: number, -- 1 Common .. 7 Secret
	zone: number, -- 0: the harbour; its island otherwise. Fish of a whole world have the world's first island here
	world: number,
	everywhere: boolean, -- lives in all waters of its world
	shape: string,
	a: Color3,
	b: Color3,
	pattern: string?, -- "stripe" | "spots" | "glow"
	kg: number, -- usual weight
	order: number,
}
export type Rod = { name: string, cost: number, luck: number, speed: number, color: Color3, tip: Color3 }

local function hex(code: string): Color3
	return Color3.fromHex(code)
end
local Fish = {}
Fish.Tiers = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret" }
-- chance: out of 100 with the Twig Rod. pearls: before weight and world. coins: counted in Small monsters.
Fish.ByTier = {
	{ chance = 56, pearls = 4, coins = 6, gems = 0, hard = 0.55 },
	{ chance = 28, pearls = 9, coins = 12, gems = 0, hard = 0.7 },
	{ chance = 11.5, pearls = 24, coins = 30, gems = 1, hard = 0.9 },
	{ chance = 4, pearls = 70, coins = 80, gems = 4, hard = 1.1 },
	{ chance = 0.45, pearls = 260, coins = 400, gems = 30, hard = 1.35 },
	{ chance = 0.045, pearls = 1_400, coins = 2_000, gems = 150, hard = 1.6 },
	{ chance = 0.005, pearls = 9_000, coins = 10_000, gems = 1_000, hard = 1.8 },
}
Fish.WORLD_PEARLS = { 1, 1.6, 2.4 }
Fish.NEW_GEMS = 8 -- times the tier, for a kind you never caught
Fish.TROPHY = { chance = 0.02, kg = 2.2, pearls = 3 } -- a giant of its kind
Fish.STEP = 8 -- every this many kinds: a Star Token, gems, and coins forever
Fish.STEP_GEMS = 60
Fish.STEP_COINS = 0.03
Fish.REACH = 30 -- how far a line can be thrown
Fish.Rods = {
	{ name = "Twig Rod", cost = 0, luck = 1, speed = 1, color = hex("9A6B42"), tip = hex("7CCB5B") },
	{ name = "Bamboo Rod", cost = 300, luck = 1.4, speed = 1.1, color = hex("C8C060"), tip = hex("FFFFFF") },
	{ name = "Coral Rod", cost = 1_500, luck = 2, speed = 1.2, color = hex("FF8A7A"), tip = hex("FFD27A") },
	{ name = "Icicle Rod", cost = 6_000, luck = 2.8, speed = 1.32, color = hex("9ADCFF"), tip = hex("FFFFFF") },
	{ name = "Magma Rod", cost = 20_000, luck = 4, speed = 1.45, color = hex("4A3038"), tip = hex("FF7A2A") },
	{ name = "Prism Rod", cost = 60_000, luck = 5.5, speed = 1.6, color = hex("C79BFF"), tip = hex("7CF6FF") },
	{ name = "Dream Rod", cost = 160_000, luck = 7.5, speed = 1.8, color = hex("FF9AD0"), tip = hex("FFF2A0") },
	{ name = "Cosmic Rod", cost = 400_000, luck = 10, speed = 2, color = hex("3A3480"), tip = hex("8CFFE8") },
} :: { Rod }

Fish.List = {} :: { Def }
Fish.ByName = {} :: { [string]: Def }
local pools: { [string]: { { Def } } } = {}
local function add(name: string, tier: number, zone: number, world: number, everywhere: boolean, shape: string, a: string, b: string, kg: number, pattern: string?)
	local def: Def = {
		name = name,
		tier = tier,
		zone = zone,
		world = world,
		everywhere = everywhere,
		shape = shape,
		a = hex(a),
		b = hex(b),
		pattern = pattern,
		kg = kg,
		order = #Fish.List + 1,
	}
	table.insert(Fish.List, def)
	Fish.ByName[name] = def
end
local WATERS: { { { any } } } = { -- { name, tier, shape, colours, kg, pattern }
	{
		{ "Puddle Minnow", 1, "fish", "9FD0E8", "F2FBFF", 0.2 },
		{ "Sunny Sardine", 1, "fish", "FFD65A", "FFF4C8", 0.3, "stripe" },
		{ "River Perch", 1, "fish", "7DB36A", "F0E6B4", 0.9, "stripe" },
		{ "Bluefin Tuna", 2, "fish", "3E6FD0", "DCE9FF", 38 },
		{ "Tidepool Crab", 2, "crab", "FF7350", "FFD0A8", 1.1 },
		{ "Bubble Jelly", 2, "jelly", "8FE6FF", "FFFFFF", 0.8 },
		{ "Sunken Turtle", 5, "turtle", "3FA37A", "C9E58A", 120, "spots" },
		{ "Star Manta", 5, "ray", "32408F", "FFE27A", 210, "spots" },
		{ "Captain's Kraken", 6, "squid", "A8324E", "FFB27A", 900, "spots" },
		{ "The Old One", 7, "angler", "1E3A44", "7CFFD8", 4_000, "glow" },
	},
	{
		{ "Dream Guppy", 1, "fish", "FF9AD0", "FFF0FA", 0.2, "spots" },
		{ "Pillow Flounder", 1, "ray", "F2D9FF", "FFFFFF", 1.4 },
		{ "Drowsy Dace", 1, "fish", "9AA7E8", "E9EDFF", 0.6 },
		{ "Moonlit Squid", 2, "squid", "8E9BFF", "FFF6C8", 5 },
		{ "Ribbon Eel", 2, "eel", "4C7CFF", "FFE25A", 3 },
		{ "Sleepy Seahorse", 2, "seahorse", "FFB26B", "FFE9B8", 0.3 },
		{ "Lullaby Leviathan", 5, "eel", "2F8F8A", "FFD9F0", 640, "spots" },
		{ "Masked Koi", 5, "fish", "FFFFFF", "FF4A4A", 24, "spots" },
		{ "Sandman's Marlin", 6, "sword", "D9B45A", "FFF3CC", 700, "stripe" },
		{ "Nightmare Shark", 7, "shark", "2A1440", "FF3D7F", 5_200, "glow" },
	},
	{
		{ "Dust Mote Minnow", 1, "fish", "C8B8FF", "F6F2FF", 0.1, "glow" },
		{ "Rocket Shrimp", 1, "crab", "FF6A5A", "FFFFFF", 0.4 },
		{ "Orbit Perch", 1, "fish", "6A8CFF", "FFD27A", 1.2, "stripe" },
		{ "Satellite Ray", 2, "ray", "B9C2D6", "5AC8FF", 60 },
		{ "Star Crab", 2, "crab", "FFD24A", "FFF6CC", 2, "spots" },
		{ "Gravity Jelly", 2, "jelly", "9A5CFF", "FFB0F0", 4, "glow" },
		{ "Quasar Shark", 5, "shark", "3A2E8C", "7CF0FF", 800, "glow" },
		{ "Black Hole Puffer", 5, "puffer", "1C1430", "FF9A3D", 95, "glow" },
		{ "Cosmic Whale", 6, "whale", "31399C", "FFC8F4", 48_000, "spots" },
		{ "End of the Line", 7, "eel", "FFFFFF", "FFB400", 99_999, "glow" },
	},
}
local LOCALS: { { any } } = { -- two for every island, a Rare and an Epic; the harbour first
	{ "Harbour Herring", "fish", "7FA8C9", "FFFFFF", 0.7, "stripe", "Meteor Mackerel", "fish", "5A4A6A", "FF8A3D", 9, "glow" },
	{ "Clover Carp", "fish", "5CBF5A", "E6FFC2", 4, nil, "Mossback Trout", "turtle", "4F7A3C", "B6E36A", 12, "spots" },
	{ "Clownish Clownfish", "fish", "FF8A2E", "FFFFFF", 0.4, "stripe", "Reef Seahorse", "seahorse", "FF6FA5", "FFE08A", 0.9, "spots" },
	{ "Sandskipper", "ray", "E3B36A", "FFF0C8", 3, nil, "Scarab Crab", "crab", "2F9C95", "FFCB45", 6, "glow" },
	{ "Icicle Smelt", "fish", "BDEBFF", "FFFFFF", 0.5, "glow", "Aurora Pike", "sword", "4FD6C0", "C79BFF", 16, "stripe" },
	{ "Cinder Snapper", "fish", "C43B2A", "FFB13D", 6, "spots", "Magma Eel", "eel", "3A2228", "FF6A1F", 21, "glow" },
	{ "Bog Guppy", "fish", "7C8F4A", "D9F07A", 0.6, "spots", "Glowcap Jelly", "jelly", "7A5CFF", "8CFFB4", 5, "glow" },
	{ "Crystal Tetra", "fish", "B07CFF", "7CF6FF", 0.3, "glow", "Prism Ray", "ray", "E27CFF", "FFF27C", 30, "stripe" },
	{ "Gummy Guppy", "fish", "FF5A7A", "FFD1DC", 0.5, nil, "Donut Puffer", "puffer", "FF9FCB", "FFF2D8", 7, "spots" },
	{ "Static Eel", "eel", "5C6CA8", "FFF05A", 4, "stripe", "Thunder Shark", "shark", "46527E", "FFE94A", 260, "glow" },
	{ "Ghost Koi", "fish", "E9E4FF", "B9A6FF", 5, "glow", "Pumpkin Puffer", "puffer", "FF8A1F", "5A9C3A", 8, "stripe" },
	{ "Circuit Cod", "fish", "2C2F5C", "3DFFE0", 5, "stripe", "Hologram Squid", "squid", "3D8CFF", "FF4AE0", 14, "glow" },
	{ "Comet Fish", "fish", "FFF0A8", "FF9A5A", 2, "glow", "Nebula Whale", "whale", "5A3E9C", "FF9AE0", 9_000, "spots" },
	{ "Petal Koi", "fish", "FFC2DA", "FFFFFF", 6, "spots", "Lantern Angler", "angler", "A8324E", "FFD27A", 13, "glow" },
	{ "Fossil Fish", "fish", "CDBE9A", "7A6A4C", 9, "stripe", "Dino Gar", "sword", "4C8A3E", "FFC24A", 70, "spots" },
	{ "Cutlass Marlin", "sword", "3A78A8", "E8EEF4", 44, nil, "Treasure Crab", "crab", "B5762E", "FFD84A", 11, "glow" },
	{ "Rubber Duckfish", "fish", "FFDE3D", "FF8A2A", 1, nil, "Wind-up Shark", "shark", "FF5F5F", "FFE27A", 33, "stripe" },
	{ "Cogfish", "fish", "B5843F", "FFE0A0", 7, "stripe", "Brass Puffer", "puffer", "C99A4A", "6A4A2E", 18, "spots" },
	{ "Corn Cod", "fish", "FFD23F", "6FB04A", 3, "spots", "Turnip Turtle", "turtle", "E6D6F0", "A85AB0", 26, "stripe" },
	{ "Candyfloss Jelly", "jelly", "FF8AD0", "8AE0FF", 2, nil, "Ringmaster Ray", "ray", "B0243A", "FFD84A", 48, "stripe" },
	{ "Jade Arowana", "sword", "3DBF8A", "E8FFD0", 19, "stripe", "Idol Angler", "angler", "5E8A74", "FFD24A", 36, "glow" },
	{ "Laurel Trout", "fish", "8FC97A", "FFF2C2", 5, nil, "Trident Marlin", "sword", "E8EDF8", "4AA0FF", 130, "glow" },
	{ "Frog Princefish", "fish", "6CC24A", "FFD84A", 2, "spots", "Inkwell Octopus", "squid", "2E2A5E", "8A7CFF", 17, "spots" },
	{ "Three-Eyed Perch", "fish", "9FB83A", "E8FF6A", 4, "spots", "Sludge Jelly", "jelly", "6AAF1F", "D4FF3A", 15, "glow" },
	{ "Knightfish", "fish", "A8B0C4", "D43A3A", 14, "stripe", "Dragon Eel", "eel", "B52E2E", "FFC24A", 88, "spots" },
	{ "Moon Jelly", "jelly", "E4E8F8", "A8C8FF", 3, "glow", "Crater Crab", "crab", "A9ADBD", "5A5F78", 29, "spots" },
	{ "Rust Ray", "ray", "B5562E", "FFB07A", 22, "spots", "Martian Angler", "angler", "4FBF6A", "C8FFB0", 31, "glow" },
	{ "Treble Bass", "fish", "FF6FB0", "FFFFFF", 8, "stripe", "Piano Tuna", "fish", "26242E", "FFFFFF", 65, "stripe" },
	{ "Folded Flounder", "ray", "FFF6E8", "FF8A7A", 1, "stripe", "Paper Seahorse", "seahorse", "BFE4FF", "FF6B5E", 0.4, nil },
	{ "Sushi Roller", "fish", "FFFFFF", "FF7A4A", 2, "stripe", "Burger Puffer", "puffer", "D98A3E", "7CC24A", 9, "stripe" },
	{ "Fjord Herring", "fish", "7C93A8", "E8F2FA", 2, "stripe", "Longship Narwhal", "whale", "5E7890", "FFD27A", 1_600, "stripe" },
	{ "Zebra Perch", "fish", "FFFFFF", "2A2A30", 3, "stripe", "Lionfish King", "puffer", "E08A2E", "8A3A1E", 21, "stripe" },
	{ "Hollow Eel", "eel", "2A1E44", "B45CFF", 12, "glow", "Abyss Angler", "angler", "150E26", "FF5CF0", 77, "glow" },
	{ "Hourglass Fish", "fish", "E8CE8A", "5CE0D8", 4, "stripe", "Yesterday's Catch", "turtle", "8A7A4E", "8FF4EC", 52, "glow" },
	{ "Halo Angelfish", "fish", "FFF6DA", "FFD45C", 3, "glow", "Choir Whale", "whale", "FFFFFF", "FFE79A", 7_700, "spots" },
	{ "M1ss1ng F1sh", "fish", "00FF9C", "2A2A3C", 0, "stripe", "Error Shark", "shark", "FF2EE6", "00FF9C", 404, "glow" },
	{ "Origin Koi", "fish", "FFFFFF", "FF9F4A", 10, "glow", "Worldseed Whale", "whale", "5B4A8A", "FFE9A0", 36_000, "glow" },
}
for world, list in WATERS do
	local first = (world - 1) * Config.PER_WORLD + 1
	for _, f in list do
		add(f[1], f[2], first, world, true, f[3], f[4], f[5], f[6], f[7])
	end
end
for index, f in LOCALS do
	local zone = index - 1
	local world = Config.worldOf(math.max(1, zone))
	add(f[1], 3, zone, world, false, f[2], f[3], f[4], f[5], f[6])
	add(f[7], 4, zone, world, false, f[8], f[9], f[10], f[11], f[12])
end
Fish.COUNT = #Fish.List

-- What can bite: seven lists, one per tier. Landings of worlds 2 and 3 share the water of their first island.
function Fish.pool(world: number, zone: number): { { Def } }
	local spot = if zone == 0 and world > 1 then (world - 1) * Config.PER_WORLD + 1 else zone
	local key = `{world}_{spot}`
	local pool = pools[key]
	if not pool then
		pool = {}
		for tier = 1, #Fish.Tiers do
			pool[tier] = {}
		end
		for _, def in Fish.List do
			if def.world == world and (def.everywhere or def.zone == spot) then
				table.insert(pool[def.tier], def)
			end
		end
		pools[key] = pool
	end
	return pool
end
-- The chance of each tier with a rod, adding up to 1. Better rods make everything above Common likelier.
function Fish.chances(rod: number): { number }
	local luck = Fish.Rods[rod].luck
	local weights, total = {}, 0
	for tier, def in Fish.ByTier do
		weights[tier] = def.chance * (if tier == 1 then 1 elseif tier == 2 then math.min(luck, 1.6) else luck)
		total += weights[tier]
	end
	for tier in weights do
		weights[tier] /= total
	end
	return weights
end
-- Is there water (or lava) here? Works for the sea, ponds and rivers.
function Fish.water(x: number, z: number): boolean
	return Landscape.height(x, z) == nil
end
function Fish.found(fish: { [string]: any }): number
	local n = 0
	for name in fish do
		n += if Fish.ByName[name] then 1 else 0
	end
	return n
end
function Fish.kgText(kg: number): string
	return if kg >= 1000 then string.format("%.1f t", kg / 1000) elseif kg >= 10 then string.format("%.0f kg", kg) else string.format("%.2f kg", kg)
end

-- Models ------------------------------------------------------------------------------
-- They swim towards -X, are about 4 long, and stand around the origin.
type Add = (string, Vector3, CFrame, Color3, number?) -> BasePart -- glow: 1 makes it shine
local v, at, turn = Vector3.new, CFrame.new, CFrame.Angles
local BLACK, WHITE = hex("1A1428"), hex("FFFFFF")
local function eyes(p: Add, x: number, y: number, z: number, size: number)
	for _, side in { -1, 1 } do
		p("Ball", v(size, size, size), at(x, y, z * side), WHITE)
		p("Ball", v(size * 0.62, size * 0.62, size * 0.62), at(x - size * 0.16, y, z * side + size * 0.26 * side), BLACK)
	end
end
local function tail(p: Add, x: number, size: number, color: Color3)
	p("Wedge", v(0.18, size, size), at(x, size * 0.42, 0) * turn(0, math.pi / 2, 0), color)
	p("Wedge", v(0.18, size, size), at(x, -size * 0.42, 0) * turn(0, math.pi / 2, 0) * turn(0, 0, math.pi), color)
end
local function pattern(p: Add, d: Def, length: number, height: number, width: number)
	if d.pattern == "stripe" then
		for i = -1, 1 do
			local s = 1 - math.abs(i) * 0.16
			p("Round", v(0.34, height * s * 1.03, width * s * 1.05), at(i * length * 0.24 + 0.1, 0, 0), d.b)
		end
	elseif d.pattern == "spots" then
		for i = 0, 5 do
			for _, side in { -1, 1 } do
				p("Round", v(0.36, 0.36, 0.2), at((i - 2.2) * length * 0.13, if i % 2 == 0 then height * 0.16 else -height * 0.08, side * width * 0.46), d.b)
			end
		end
	elseif d.pattern == "glow" then
		for i = 0, 3 do
			for _, side in { -1, 1 } do
				p("Ball", v(0.24, 0.24, 0.24), at((i - 1.2) * length * 0.18, 0, side * width * 0.48), d.b, 1)
			end
		end
	end
end
local SHAPES: { [string]: (Add, Def) -> () } = {
	fish = function(p, d)
		p("Round", v(3, 1.9, 1.15), at(0, 0, 0), d.a)
		p("Round", v(2.1, 1, 1.2), at(-0.2, -0.42, 0), if d.pattern == "stripe" then d.a:Lerp(WHITE, 0.35) else d.b)
		tail(p, 1.75, 1.05, d.b)
		p("Wedge", v(0.16, 0.7, 1.3), at(0.1, 1.1, 0) * turn(0, -math.pi / 2, 0), d.b)
		for _, side in { -1, 1 } do
			p("Round", v(0.8, 0.5, 0.16), at(-0.1, -0.3, side * 0.68) * turn(0, side * 0.5, 0.5), d.b)
		end
		pattern(p, d, 3, 1.9, 1.15)
		eyes(p, -1, 0.26, 0.42, 0.46)
	end,
	eel = function(p, d)
		for i = 0, 9 do
			local s = 1 - math.abs(i - 2) * 0.07
			p("Round", v(0.86, s, s * 0.86), at(-1.9 + i * 0.44, math.sin(i * 0.95) * 0.36, 0), if d.pattern == "stripe" and i % 2 == 1 then d.b else d.a)
			p("Round", v(0.5, 0.5, 0.12), at(-1.8 + i * 0.44, math.sin(i * 0.95) * 0.36 + s * 0.5, 0), d.b, if d.pattern == "glow" then 1 else 0)
		end
		eyes(p, -2.1, 0.22, 0.3, 0.36)
	end,
	ray = function(p, d)
		p("Round", v(2.4, 0.7, 1.9), at(0, 0, 0), d.a)
		for _, side in { -1, 1 } do
			p("Round", v(1.9, 0.26, 2.4), at(0.2, 0.1, side * 1.2) * turn(side * -0.34, side * 0.3, 0), d.a)
			p("Round", v(0.7, 0.2, 1), at(0.35, 0.36, side * 1.5) * turn(side * -0.34, side * 0.3, 0), d.b, if d.pattern == "spots" or d.pattern == "glow" then 1 else 0)
			p("Round", v(0.6, 0.24, 0.3), at(-1.2, 0, side * 0.4), d.b)
		end
		p("Cylinder", v(2.4, 0.18, 0.18), at(2.1, 0.05, 0), d.b)
		eyes(p, -0.8, 0.36, 0.46, 0.36)
	end,
	puffer = function(p, d)
		p("Ball", v(2.5, 2.5, 2.5), at(0, 0, 0), d.a)
		p("Round", v(2.2, 1.5, 2.2), at(-0.1, -0.52, 0), d.a:Lerp(WHITE, 0.6))
		for i = 0, 15 do
			local a, h = i * 2.4, 1 - (i + 0.5) / 8
			local r = math.sqrt(1 - h * h)
			local dir = v(math.cos(a) * r, h, math.sin(a) * r)
			if dir.X > -0.75 then
				p("Round", v(0.26, 0.26, 0.8), CFrame.lookAt(dir * 1.25, dir * 3), d.b, if d.pattern == "glow" then 1 else 0)
			end
		end
		tail(p, 1.5, 0.7, d.b)
		eyes(p, -1.02, 0.34, 0.5, 0.5)
		p("Round", v(0.3, 0.3, 0.6), at(-1.24, -0.24, 0), d.b)
	end,
	shark = function(p, d)
		p("Round", v(3.8, 1.5, 1.3), at(0, 0, 0), d.a)
		p("Round", v(3.2, 0.9, 1.2), at(-0.1, -0.34, 0), d.a:Lerp(WHITE, 0.7))
		p("Wedge", v(0.2, 1.2, 1.2), at(0.1, 1.1, 0) * turn(0, -math.pi / 2, 0), d.a)
		tail(p, 2.1, 1.1, d.a)
		for _, side in { -1, 1 } do
			p("Wedge", v(0.18, 1.2, 0.9), at(0, -0.4, side * 1) * turn(side * -1.2, 0, 0) * turn(0, -math.pi / 2, 0), d.a)
			for i = 0, 2 do
				p("Block", v(0.08, 0.5, 0.08), at(-0.7 + i * 0.2, 0, side * 0.62), d.b, if d.pattern == "glow" then 1 else 0)
			end
		end
		for i = -2, 2 do
			p("Wedge", v(0.1, 0.22, 0.2), at(-1.62 + math.abs(i) * 0.06, -0.24, i * 0.16) * turn(math.pi, 0, 0), WHITE)
		end
		pattern(p, d, 3.6, 1.5, 1.3)
		eyes(p, -1.2, 0.24, 0.46, 0.34)
	end,
	crab = function(p, d)
		p("Round", v(1.9, 1.2, 2.5), at(0, 0, 0), d.a)
		p("Round", v(1.3, 0.5, 1.7), at(0.1, 0.44, 0), d.b, if d.pattern == "glow" then 1 else 0)
		for _, side in { -1, 1 } do
			for i = 0, 2 do
				p("Round", v(0.24, 1.1, 0.24), at(0.5 - i * 0.4, -0.5, side * (1.3 + i * 0.05)) * turn(side * -0.7, 0, 0), d.a)
			end
			p("Round", v(0.9, 0.36, 0.36), at(-0.8, 0, side * 1.3) * turn(0, side * 0.5, 0), d.a)
			p("Round", v(1, 0.8, 0.56), at(-1.5, 0.2, side * 1.4), d.b)
			p("Wedge", v(0.3, 0.4, 0.5), at(-2, 0.42, side * 1.4) * turn(0, math.pi / 2, 0), d.a)
			p("Cylinder", v(0.6, 0.14, 0.14), at(-0.7, 0.75, side * 0.4) * turn(0, 0, math.pi / 2), d.a)
		end
		eyes(p, -0.75, 1.08, 0.4, 0.42)
	end,
	jelly = function(p, d)
		local glow = if d.pattern == "glow" then 1 else 0
		p("Round", v(2.3, 1.7, 2.3), at(0, 0.6, 0), d.a)
		p("Round", v(1.6, 0.9, 1.6), at(0, 0.95, 0), d.b, glow)
		p("Cylinder", v(0.3, 2.1, 2.1), at(0, 0.1, 0) * turn(0, 0, math.pi / 2), d.b)
		for i = 0, 7 do
			local a = i / 8 * math.pi * 2
			p("Round", v(0.2, 1.5 + i % 3 * 0.4, 0.2), at(math.cos(a) * 0.72, -0.8, math.sin(a) * 0.72) * turn(math.sin(i) * 0.25, 0, math.cos(i) * 0.25), if i % 2 == 0 then d.a else d.b, glow)
		end
		eyes(p, -0.98, 0.45, 0.4, 0.36)
	end,
	squid = function(p, d)
		p("Round", v(1.7, 2.1, 1.7), at(0, 0.8, 0), d.a)
		p("Round", v(1.3, 0.7, 1.4), at(-0.16, 0.1, 0), d.a:Lerp(d.b, 0.4))
		for i = 0, 7 do
			local a = i / 8 * math.pi * 2 + 0.2
			local out = v(math.cos(a), 0, math.sin(a))
			for k = 0, 2 do
				p(
					"Ball",
					v(0.5, 0.5, 0.5) * (1 - k * 0.22),
					at(out * (0.6 + k * 0.42) + v(0, -0.45 - k * 0.3 + k * k * 0.12, 0)),
					if k == 2 then d.b else d.a,
					if k == 2 and d.pattern == "glow" then 1 else 0
				)
			end
		end
		pattern(p, d, 2, 1.2, 1.7)
		eyes(p, -0.72, 0.62, 0.4, 0.46)
	end,
	turtle = function(p, d)
		p("Round", v(2.7, 1.3, 2.2), at(0, 0.1, 0), d.b)
		p("Round", v(2.5, 1.4, 2), at(0, 0.3, 0), d.a)
		for i = 0, 4 do
			local a = i / 5 * math.pi * 2
			p("Round", v(0.6, 0.3, 0.6), at(math.cos(a) * 0.72, 0.85, math.sin(a) * 0.56) * turn(math.sin(a) * 0.5, 0, -math.cos(a) * 0.5), d.b, if d.pattern == "glow" then 1 else 0)
		end
		p("Round", v(1.1, 0.95, 0.95), at(-1.6, 0.15, 0), d.b)
		for _, side in { -1, 1 } do
			p("Round", v(0.8, 0.2, 1.5), at(-0.8, -0.2, side * 1.35) * turn(side * 0.3, side * -0.5, 0), d.b)
			p("Round", v(0.6, 0.2, 0.9), at(1, -0.2, side * 1) * turn(side * 0.3, side * 0.5, 0), d.b)
		end
		eyes(p, -1.9, 0.34, 0.32, 0.32)
	end,
	seahorse = function(p, d)
		p("Round", v(1.1, 1.5, 0.9), at(0, 0.2, 0), d.a)
		p("Round", v(0.9, 0.9, 0.8), at(-0.15, 1.15, 0), d.a)
		p("Round", v(1, 0.34, 0.34), at(-0.8, 1.02, 0), d.a)
		for i = 0, 5 do
			local a = i * 0.8
			p("Ball", v(0.62, 0.62, 0.62) * (1 - i * 0.12), at(0.1 + math.sin(a) * 0.45, -0.55 - i * 0.24 + math.max(0, i - 3) * 0.2, 0), if i % 2 == 0 then d.a else d.b)
			p("Wedge", v(0.12, 0.34, 0.34), at(0.2 + i * 0.09, 1.5 - i * 0.3, 0) * turn(0, -math.pi / 2, 0), d.b)
		end
		p("Round", v(0.8, 0.7, 0.14), at(0.66, 0.3, 0), d.b)
		eyes(p, -0.36, 1.28, 0.32, 0.32)
	end,
	whale = function(p, d)
		p("Round", v(3.6, 2.3, 2.3), at(0, 0, 0), d.a)
		p("Round", v(3, 1.4, 2.2), at(-0.3, -0.56, 0), d.a:Lerp(WHITE, 0.72))
		p("Round", v(1.5, 0.9, 0.9), at(1.7, 0.3, 0) * turn(0, 0, 0.4), d.a)
		for _, side in { -1, 1 } do
			p("Round", v(0.8, 0.24, 1.3), at(2.4, 0.8, side * 0.5) * turn(0, side * 0.5, 0), d.a)
			p("Round", v(0.8, 0.24, 1.3), at(-0.3, -0.7, side * 1.3) * turn(side * 0.5, 0, 0), d.a)
		end
		if string.find(d.name, "Narwhal") then
			p("Cylinder", v(1.8, 0.26, 0.26), at(-2.4, 0.5, 0) * turn(0, 0, -0.35), d.b)
		end
		pattern(p, d, 3.4, 2.2, 2.3)
		eyes(p, -1.3, 0.1, 0.84, 0.36)
	end,
	sword = function(p, d)
		p("Round", v(3.4, 1.2, 0.9), at(0.1, 0, 0), d.a)
		p("Round", v(2.6, 0.7, 0.92), at(0, -0.26, 0), d.b)
		p("Round", v(2, 0.2, 0.2), at(-2.2, 0.12, 0), d.b, if d.pattern == "glow" then 1 else 0)
		p("Wedge", v(0.16, 1, 1.8), at(-0.2, 0.9, 0) * turn(0, -math.pi / 2, 0), d.b)
		tail(p, 1.95, 1.1, d.a)
		pattern(p, d, 3.2, 1.2, 0.9)
		eyes(p, -1.15, 0.2, 0.34, 0.36)
	end,
	angler = function(p, d)
		p("Round", v(2.8, 2.3, 1.9), at(0, 0, 0), d.a)
		p("Round", v(1.4, 0.8, 1.7), at(-0.9, -0.66, 0), d.a:Lerp(BLACK, 0.4))
		for i = -2, 2 do
			p("Wedge", v(0.16, 0.44, 0.24), at(-1.36 + math.abs(i) * 0.12, -0.3, i * 0.32), WHITE)
		end
		p("Cylinder", v(1.1, 0.14, 0.14), at(-0.75, 1.4, 0) * turn(0, 0, -0.9), d.a)
		p("Ball", v(0.6, 0.6, 0.6), at(-1.3, 1.75, 0), d.b, 1)
		tail(p, 1.6, 0.95, d.b)
		p("Wedge", v(0.16, 0.7, 1.1), at(0.4, 1.2, 0) * turn(0, -math.pi / 2, 0), d.b)
		pattern(p, d, 2.4, 1.6, 1.9)
		eyes(p, -0.95, 0.5, 0.62, 0.5)
	end,
}

function Fish.build(name: string): Model
	local def = Fish.ByName[name]
	local model = Instance.new("Model")
	model.Name = name
	SHAPES[def.shape](function(shape: string, size: Vector3, cf: CFrame, color: Color3, glow: number?): BasePart
		local part: BasePart
		if shape == "Wedge" then
			part = Instance.new("WedgePart")
		else
			local block = Instance.new("Part")
			if shape == "Ball" then
				block.Shape = Enum.PartType.Ball
			elseif shape == "Cylinder" then
				block.Shape = Enum.PartType.Cylinder
			elseif shape == "Round" then
				local mesh = Instance.new("SpecialMesh")
				mesh.MeshType = Enum.MeshType.Sphere
				mesh.Parent = block
			end
			part = block
		end
		part.Size, part.CFrame, part.Color = size, cf, color
		part.Material = if glow == 1 then Enum.Material.Neon else Enum.Material.SmoothPlastic
		part.Anchored = true
		part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		part.Parent = model
		return part
	end, def)
	return model
end

-- A rod lying along -Z: the hand holds it at the origin, the line leaves at Fish.TIP.
Fish.TIP = Vector3.new(0, 0, -7.2)
function Fish.buildRod(index: number): Model
	local rod = Fish.Rods[index]
	local model = Instance.new("Model")
	model.Name = "Rod"
	local function piece(shape: Enum.PartType, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material)
		local part = Instance.new("Part")
		part.Shape, part.Size, part.CFrame, part.Color, part.Material = shape, size, cf, color, material
		part.Anchored = true
		part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
		part.Parent = model
	end
	local side = turn(0, math.pi / 2, 0)
	local shine = if index >= 5 then Enum.Material.Neon else Enum.Material.SmoothPlastic
	piece(Enum.PartType.Cylinder, v(1.8, 0.46, 0.46), at(0, 0, 0.3) * side, BLACK:Lerp(rod.color, 0.35), Enum.Material.SmoothPlastic)
	piece(Enum.PartType.Cylinder, v(3.4, 0.3, 0.3), at(0, 0, -2.2) * side, rod.color, Enum.Material.SmoothPlastic)
	piece(Enum.PartType.Cylinder, v(3.4, 0.18, 0.18), at(0, 0, -5.4) * side, rod.color:Lerp(rod.tip, 0.35), Enum.Material.SmoothPlastic)
	piece(Enum.PartType.Cylinder, v(0.24, 0.9, 0.9), at(0, -0.42, -0.9), rod.tip, Enum.Material.SmoothPlastic)
	piece(Enum.PartType.Block, v(0.7, 0.16, 0.16), at(0.35, -0.42, -0.9), WHITE, Enum.Material.SmoothPlastic)
	for i = 0, 2 do
		piece(Enum.PartType.Cylinder, v(0.2, 0.42 - i * 0.07, 0.42 - i * 0.07), at(0, 0, -0.8 - i * 1.8) * side, rod.tip, shine)
	end
	piece(Enum.PartType.Ball, v(0.3, 0.3, 0.3), at(Fish.TIP), rod.tip, shine)
	if index == #Fish.Rods then
		for i = 0, 5 do
			piece(Enum.PartType.Ball, v(0.2, 0.2, 0.2), at(math.cos(i * 1.7) * 0.4, math.sin(i * 1.7) * 0.4, -1 - i), rod.tip, Enum.Material.Neon)
		end
	end
	return model
end

return Fish
