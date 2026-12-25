-- How the light, air and drifting particles look on every island and in every kind of weather. Pure data.
local function hex(text)
	return Color3.fromHex(text)
end
-- nobody should have to squint: dark places keep some light in their shadows
local function lifted(color, night)
	local light = color.R * 0.35 + color.G * 0.5 + color.B * 0.15
	return color:Lerp(Color3.new(0.84, 0.84, 0.94), math.clamp((0.66 - light) * (if night then 2.2 else 1.7), 0, 0.6))
end
-- clock, ambient, air, haze, density, tint, particle { colour, size, speed, rate }, lightning
local function look(clock, ambient, air, haze, density, tint, particle, lightning)
	return {
		clock = clock,
		ambient = lifted(hex(ambient), clock < 5.4 or clock > 18.8),
		air = hex(air),
		haze = haze * 0.8, -- the islands ahead should stay in sight
		density = density * 0.78,
		tint = hex(tint),
		particle = particle and { hex(particle[1]), particle[2], particle[3], particle[4] },
		lightning = lightning,
	}
end

local Ambience = {}
-- the hub and the two landing islands
Ambience.Worlds = {
	look(14.4, "9294b0", "c7d9ff", 1.1, 0.26, "ffffff"),
	look(16.6, "b08ea4", "ffcfe2", 1.6, 0.3, "fff4fa", { "ffc0dc", 0.4, 3, 12 }),
	look(0, "7a72b4", "5a4aa8", 1, 0.26, "f0ecff", { "cfc4ff", 0.35, 2, 16 }),
}
Ambience.Zones = {
	look(13.6, "949ca0", "cde8ff", 1, 0.25, "ffffff", { "ffc8e0", 0.4, 3, 9 }),
	look(11.2, "aaa496", "beecff", 1.2, 0.24, "fffcf0"),
	look(16.9, "b69070", "ffd6a0", 2.2, 0.34, "fff2de", { "ffd696", 0.3, 12, 20 }),
	look(9.4, "96a8c8", "d6eaff", 2, 0.34, "eef6ff", { "ffffff", 0.35, 8, 55 }),
	look(16.6, "c09a90", "ffa67c", 2.2, 0.34, "fff0e8", { "ff8228", 0.35, 5, 28 }),
	look(5.7, "5c7874", "82bea0", 3, 0.42, "e8fff0", { "b4ff6e", 0.4, 2, 14 }),
	look(19.6, "9070b8", "d6aaff", 1.8, 0.32, "f8ecff", { "f0b4ff", 0.45, 2, 12 }),
	look(15, "be9cb0", "ffcee6", 1.4, 0.28, "fff4fa", { "ffbede", 0.45, 3, 14 }),
	look(7.2, "7882a4", "9eb2d6", 2.6, 0.4, "e6eeff", { "bedcff", 0.2, 70, 90 }, true),
	look(17.9, "705c8e", "9674be", 3, 0.42, "f0e4ff", { "96ffa0", 0.4, 2, 12 }),
	look(21, "6e60aa", "6e54be", 1.6, 0.3, "f0ecff", { "00ecff", 0.25, 3, 16 }),
	look(0, "7070ac", "787ed6", 0.6, 0.22, "eeeeff", { "ffeeaa", 0.35, 2, 14 }),
	-- Dreamtide
	look(16.8, "b092a0", "ffd2e0", 1.6, 0.3, "fff2f6", { "ffaacb", 0.5, 4, 34 }),
	look(10.4, "8ca078", "c8f0b0", 2.4, 0.36, "f4ffe8", { "d8ff9a", 0.3, 2, 10 }),
	look(12.6, "b0a890", "b4ecff", 1.1, 0.24, "fffbea"),
	look(13.4, "b4b0b4", "d2ecff", 0.9, 0.22, "fffdf4", { "ffd23f", 0.4, 5, 10 }),
	look(17.2, "a4886c", "e8c49a", 3, 0.42, "ffeed8", { "e8e0d6", 0.9, 2, 8 }),
	look(17, "b89c70", "ffdf9e", 1.8, 0.3, "fff4d8", { "ff9a3c", 0.45, 4, 14 }),
	look(20.4, "7a5a96", "7a3f9e", 1.8, 0.32, "ffeefa", { "ffd35c", 0.4, 3, 30 }),
	look(8, "7ca08e", "b8ead0", 2.6, 0.38, "ecfff6", { "a6ffd8", 0.3, 2, 10 }),
	look(12.2, "bcbcc4", "dceeff", 0.8, 0.22, "fffdf0", { "ffffff", 0.7, 2, 6 }),
	look(18, "8a7ca4", "cdb4ff", 2, 0.34, "f8f0ff", { "ffe98a", 0.35, 2, 18 }),
	look(6.6, "7c8a5e", "a8c25a", 3.6, 0.46, "f2ffd8", { "b4ff2e", 0.5, 3, 20 }),
	look(16.8, "b48c88", "e08870", 2.4, 0.36, "ffeee8", { "ff8a3c", 0.35, 5, 34 }),
	-- The Beyond
	look(0, "8e94ac", "3c4270", 0.4, 0.18, "f2f6ff"),
	look(17.8, "b07656", "f09a62", 3, 0.42, "ffe8d6", { "e8a070", 0.3, 16, 40 }),
	look(19.2, "8a78b8", "b48cff", 1.4, 0.28, "f8f0ff", { "ff8fc8", 0.45, 4, 16 }),
	look(14, "bab2ac", "ffe8dc", 1, 0.24, "fffaf2", { "ffffff", 0.5, 4, 10 }),
	look(16.4, "bc9478", "ffcc96", 1.4, 0.28, "fff4e4", { "ffcf6a", 0.4, 4, 14 }),
	look(7.6, "8ea0b8", "c0dcf4", 2, 0.34, "ecf6ff", { "ffffff", 0.4, 9, 70 }),
	look(17.4, "b88e58", "ffcb7a", 2, 0.32, "fff0d0", { "ffe0a0", 0.3, 6, 12 }),
	look(0.5, "5c4484", "3c1e6e", 3, 0.44, "f0e2ff", { "b45cff", 0.5, 2, 26 }),
	look(6.2, "9c9478", "c8e8d8", 2.2, 0.34, "f6fff8", { "8ff4ec", 0.35, 1, 14 }),
	look(12, "ccc4b0", "fff4d2", 1.6, 0.3, "fffcee", { "fff2b0", 0.6, 2, 20 }),
	look(22, "4e8a78", "147a5e", 1.4, 0.3, "e8fff6", { "00ff9c", 0.35, 14, 40 }),
	look(0, "9a86c4", "7a5ad0", 0.8, 0.24, "faf4ff", { "ff9f4a", 0.45, 2, 26 }),
}
-- inside the Rift
Ambience.Raid = look(0, "9078c8", "5a2ca8", 1.1, 0.26, "f6ecff", { "e08cff", 0.45, 5, 60 })
-- the sea of each world; every island tints it a little
Ambience.Sea = {
	{ color = hex("1ea6c8"), transparency = 0.62, reflectance = 0.5 },
	{ color = hex("4cc4c8"), transparency = 0.58, reflectance = 0.5 },
	{ color = hex("3a22a0"), transparency = 0.3, reflectance = 0.85 },
}
Ambience.Weather = {
	["Golden Hour"] = look(17.6, "be8c64", "ffd6a0", 2, 0.3, "ffe8c8"),
	Blizzard = look(12, "96aac8", "e0eeff", 3, 0.44, "deeeff", { "ffffff", 0.5, 26, 260 }),
	Thunderstorm = look(6.4, "505678", "8088a8", 3, 0.44, "ced4f0", { "a0c8ff", 0.22, 90, 340 }, true),
	Aurora = look(1, "5a9696", "4ab89a", 0.8, 0.24, "ceffec", { "78ffc8", 0.6, 4, 40 }),
	Starfall = look(0, "7864aa", "6a58c0", 0.6, 0.22, "ecdcff", { "ffe68c", 0.7, 45, 60 }),
	["Petal Drift"] = look(15.6, "b896a8", "ffd8e8", 1.6, 0.3, "fff0f6", { "ff9ec8", 0.6, 9, 160 }),
	["Ember Storm"] = look(18.3, "a05c44", "ff7c48", 3, 0.42, "ffdcc8", { "ff7a22", 0.45, 14, 180 }),
	["Toxic Fog"] = look(6.8, "708450", "9cc83c", 5, 0.5, "ecffc8", { "b4ff46", 1.4, 3, 40 }),
	Tailwind = look(12.4, "a4b0c0", "dcf2ff", 0.8, 0.22, "f8fdff", { "ffffff", 0.2, 60, 120 }),
	["Rainbow Rain"] = look(10, "a8a8c0", "e4dcff", 1.2, 0.26, "fff6ff", { "ff8adc", 0.3, 50, 160 }),
	["Gem Shower"] = look(13, "8ca4c4", "aee0ff", 1, 0.24, "f0faff", { "5ac8ff", 0.6, 40, 90 }),
	["Pet Parade"] = look(14, "b4a8b4", "ffe6f4", 0.8, 0.22, "fffaf4", { "ffd23f", 0.5, 12, 140 }),
	["Crimson Moon"] = look(0, "8a3c50", "8c1e3c", 2.6, 0.4, "ffd0d8", { "ff466e", 0.4, 3, 30 }),
	["Glitch Storm"] = look(23, "46907c", "0a8c64", 2, 0.34, "d8ffee", { "3cffc8", 0.5, 70, 200 }, true),
	Eclipse = look(0, "54488c", "2a1c64", 1.4, 0.3, "e4dcff", { "9a7cff", 0.6, 6, 70 }),
}
return Ambience
