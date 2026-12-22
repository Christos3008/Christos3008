--!strict
-- One egg per island with eight pets each, one for every tier, plus the exclusives.
-- PetLooks.luau has the model of each pet, under the same name.
export type PetDef = { zone: number, egg: number, rarity: string, source: string, colors: { Color3 } }

local TIERS = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret", "Divine" }
-- { name, colours used by its model }, from Common to Divine
local EGGS = {
	{ -- 1 Mossy Meadow
		{ "Sprout Cat", "a5d977 f7f3dc 5cb85c ffb3c7" },
		{ "Buzzy Bee", "ffd23f 2e2a36 dff4ff ff9f1c" },
		{ "Thistle Hedgehog", "f2d8b8 6b4f8f c77dff 8fd694" },
		{ "Bloom Stag", "c98f5e fbeedb ff8fb8 8a5a38" },
		{ "Monarch Queen", "ff8a1f 2b2233 ffe08a 7ad7ff" },
		{ "Flytrap Hydra", "58b947 ff4f7b 2f7a3a fff6d0" },
		{ "Worldroot Elder", "8a5f3c 5fbf4a 3c2a1e b8ff6a" },
		{ "Gaia Turtle", "4f9d69 8fdc6a c9a36b 7fe9ff" },
	},
	{ -- 2 Coral Cove
		{ "Sandy Crab", "ff7a59 ffd9b0 d9472f fff3e0" },
		{ "Puffer", "ffc94d fff4d1 e08a1e 5cc8d8" },
		{ "Moon Jelly", "b79cff ffd6f6 7af0ff ffffff" },
		{ "Coral Seahorse", "ff8fab ffe5a5 ff5d8f 46c7c7" },
		{ "Royal Manta", "2b4c9b dff2ff 59d0ff ffd45c" },
		{ "Angler King", "3b3763 6e63a8 7dffcf ff6b8b" },
		{ "Kraken", "8e2f5c ffb199 ff5e7e ffe37a" },
		{ "Leviathan", "0e7c86 b9f6e9 19e3d1 ffcf56" },
	},
	{ -- 3 Amber Dunes
		{ "Dune Fennec", "f0c987 fff2da e8a15a ff9fa8" },
		{ "Cactus Buddy", "63b05a a7de7f ff6fa3 e0b070" },
		{ "Sun Scarab", "1f8a8c ffc93c 0d4f5c ff8a1f" },
		{ "Temple Cobra", "d9a441 fff0c2 27608f e6394a" },
		{ "Scorpion King", "4a2c5e ff7a2f 7c4a94 ffd24a" },
		{ "Sphinx", "e3b76a 2f6fb0 ffd24a fff0cf" },
		{ "Anubis", "26232f ffc93c 2b9ea8 e63946" },
		{ "Ra, the Sun", "f4a32a fff1b8 e0452c 2a7fb8" },
	},
	{ -- 4 Frostpeak
		{ "Pudgy Penguin", "34507a ffffff ffb03a ff5d6c" },
		{ "Snow Pal", "f7fbff ff8a2b d6334a 3a2b2b" },
		{ "Narwhal", "7fb2e5 f1f8ff ffd98a 4b7fbf" },
		{ "Yeti", "eaf6ff 7fb8dd 5a86b5 ffffff" },
		{ "Frost Mammoth", "7a8fb0 dceaf8 b9ecff f6f1e0" },
		{ "Ice Wyvern", "5cc3f2 e8fbff 2a6fb5 b8fbff" },
		{ "Absolute Zero", "a8ecff ffffff 4aa8ff d5f8ff" },
		{ "Borealis Dragon", "1fbf9f e9fff4 9b6bff 7dffb8" },
	},
	{ -- 5 Ember Caldera
		{ "Cinder Imp", "e4472f ffb15c 7a1a1a ffd23f" },
		{ "Magma Slug", "4a3a40 ff7a1f ffce3a 2c2328" },
		{ "Bomb Beetle", "2f2f3d ff5a2a ffcf3f 8a8fa3" },
		{ "Lava Golem", "53434a ff6a1a ffc93c 352a30" },
		{ "Phoenix", "ff5a1f ffc93c ff2e4d fff1a8" },
		{ "Cerberus", "3a2a38 ff6a2a 6d3a4a ffd23f" },
		{ "Volcano Titan", "5b4648 ff5a14 ffd23f 332629" },
		{ "Infernal Dragon", "a3141c ffb02e 2a1218 ff5a14" },
	},
	{ -- 6 Glowcap Mire
		{ "Glowcap", "fff0dc ff5f7a ffffff 8ff5c1" },
		{ "Bog Toad", "7da63f d9e59a 566f2c ffb347" },
		{ "Eyebat", "7a4fb5 ffffff 3f2a66 9dff57" },
		{ "Venom Spider", "3a2a55 9dff57 6a45a0 ff4f9a" },
		{ "Cauldron Slime", "3d3a4a 7dff6a b6ff9e b87aff" },
		{ "Wraith", "39305a 1c1730 7dffd8 c0b6e8" },
		{ "Mycelium King", "efe0ff 7b3fe4 7dffd8 ffd24a" },
		{ "Eldritch Watcher", "5a2f7a ff5fa8 9dff57 2b1440" },
	},
	{ -- 7 Prism Hollow
		{ "Shardling", "c79bff ffffff 8fe8ff ff9be3" },
		{ "Crystal Snail", "ffc2e8 fff2fb 7de8ff b06bff" },
		{ "Prism Chameleon", "5ce0b0 fff29a ff7ac8 7a8cff" },
		{ "Cube Bot", "e8ecf7 3a3f63 5cf0ff ff6fb5" },
		{ "Opal Peacock", "4a5be0 7ff0e0 ff8ae0 ffe27a" },
		{ "Mirror Mantis", "a8ffe0 ffffff ff6fd8 5a7dff" },
		{ "Crystal Alicorn", "fdf4ff c9a2ff 7fe9ff ff9be3" },
		{ "Spectrum Quetzal", "ff5f8f ffd23f 3fd0a0 6a7dff" },
	},
	{ -- 8 Sugar Summit
		{ "Gummy Bear", "ff5f7e ffb3c0 8f1f3f 7ad7ff" },
		{ "Cupcake Kitty", "ffd9ec fff7fb ff8fc4 e8354f" },
		{ "Sprinkle Donut", "ff9ad0 e5ab6b 7ad7ff ffe066" },
		{ "Gingerbread Knight", "c47a44 fff6ea ef3f55 6fd08c" },
		{ "Cotton Candy Alpaca", "ffb8e0 a9defa d9c2ff fff3ea" },
		{ "Gumball Golem", "ef3f55 ffd23f 4aa8ff ff9f43" },
		{ "Cake Queen", "ffa6cf fff3e0 b05cff ffd24a" },
		{ "Sugar Palace Titan", "ffc2dd fff6fb ff5f9e 7fe3ff" },
	},
	{ -- 9 Storm Spire
		{ "Cloud Lamb", "ffffff d5e4f7 6f7fa8 5cc8ff" },
		{ "Raindrop", "5cb8ff e2f5ff ffc93c 2f6fd0" },
		{ "Balloon Hamster", "ff6b5e f2b877 ffe27a b07a4a" },
		{ "Storm Ram", "56628c 7f8db8 343c5c ffe14a" },
		{ "Tempest Djinn", "5a7fe8 a9c8ff 27356e 8ff4ff" },
		{ "Storm Griffin", "c99b5c 4a5fa8 8fe8ff ffb93a" },
		{ "Raijin", "e2514a f4f6ff 2c3566 ffe14a" },
		{ "Tempest King", "8fb0ea c3d4f2 5b6ba0 fff06a" },
	},
	{ -- 10 Haunted Hollow
		{ "Boo", "f4f6ff 3a2f55 ff7f9f ff8a2b" },
		{ "Pumpkin Pal", "ff8a2b 4f8f3f ffe14a 6b4a2f" },
		{ "Mummy Cub", "ece0c4 3a3040 b8a27a 7dffb0" },
		{ "Skele-Rex", "f3efe2 cfc7b2 7dff8a 3a3448" },
		{ "Count Fang", "d8c8ee 241c33 c8203f ff4f6a" },
		{ "Gargoyle", "7f8596 5c6172 4a4e5e ff8a2b" },
		{ "Haunted Mansion", "6a5484 2e2542 ffd84a f0a03a" },
		{ "Pumpkin King", "ff7a1a 261c36 ffe14a 5e4530" },
	},
	{ -- 11 Neon City
		{ "Pixel Pup", "ffa94d fff3dc 00f0ff ff3fa4" },
		{ "Hover Drone", "f2f5ff 2c3150 00f0ff ff3fa4" },
		{ "Arcade Cat", "5b3fd0 1e1a3c 00f0ff ff3fa4" },
		{ "Boombox Frog", "4fe07a 3a3f66 ff3fa4 00f0ff" },
		{ "Hologram Wolf", "6fdcff c8f6ff 00f0ff 2a3a80" },
		{ "Mecha Gorilla", "39406b 8f9ac4 ff3fa4 ffb52e" },
		{ "Turbo Panther", "2a1f55 1a1433 00f0ff ff3fa4" },
		{ "Omega Mech", "f4f6ff 4a5388 00e5ff ff2e63" },
	},
	{ -- 12 Celestial Reach
		{ "Astro Bunny", "f4f6ff ff9f5a 8fd8ff c3c9e6" },
		{ "Saucer Buddy", "a0f07a c9d2ea 6a5acd ff6fb5" },
		{ "Ringling", "ffb26b ffe3b0 c78bff ff7f8f" },
		{ "Rocket Squid", "ff5f6d f4f6ff 4a5fd0 ffc93c" },
		{ "Star Whale", "2d2f7a 8f9bff fff2a8 6fe3ff" },
		{ "Clockwork Owl", "c98b3c fff3d0 6b4423 5ce0ff" },
		{ "Seraph of Eyes", "fff4d6 ffd24a ffffff 5cb8ff" },
		{ "Infinity", "150c36 9b5cff ff7ae0 fff2b8" },
	},
}
-- shop, starter, pack and star (the Star Pass) only come from Robux purchases, and can't be traded.
local EXCLUSIVES = {
	{ "Samurai Panda", "ffffff 2b2b38 d62839 ffc93c", "shop" },
	{ "Royal Corgi", "f4a259 ffffff 7b2cbf ffc93c", "shop" },
	{ "Sakura Kitsune", "ffd0e2 ffffff ff6fa3 ffe08a", "shop" },
	{ "Thunder Tiger", "ffc21a fffbe6 1d2b52 6ff0ff", "shop" },
	{ "Galaxy Axolotl", "6a4be0 ffb3f0 ff6fd0 9df6ff", "shop" },
	{ "Midnight Unicorn", "26243f c77dff 7df0ff ffffff", "shop" },
	{ "Cyber Rex", "2a2f45 9aa6c8 00ffc6 ff2e88", "shop" },
	{ "Emperor Dragon", "c1121f ffd24a 6a040f fff1b8", "shop" },
	{ "Founder's Fox", "5e60ce f0fbff 80ffdb ffd24a", "starter" },
	{ "Compass Toucan", "26304a ffffff ff9a2b ffd24a", "pack" },
	{ "Marble Minotaur", "f1efe9 d8b04a 8a5cff 3a3448", "pack" },
	{ "Stargazer Raccoon", "8a90a6 f2f4fb 33385c ffe066", "star" },
	{ "Steam Walrus", "9a6b52 f4e3cf c98b3c 3a2c2a", "star" },
	{ "Cosmic Koi", "f7f4ff ff6a4d 5b2bd9 6ff0ff", "star" },
	{ "Lucky Cat", "ffffff ffc93c e63946 ffb3c7", "streak" },
	{ "Birthday Bear", "ffb3d1 fff3e0 7cc8ff ffe066", "streak" },
	{ "Meteor Mite", "505064 78f0ff 34344a ff8a3f", "meteor" },
	{ "Stardust Fox", "5a6edc fff0aa 2f3a8c ffffff", "meteor" },
	{ "Asteroid Turtle", "7d7c84 7df9ff 5a5964 ffb347", "meteor" },
	{ "Shooting Star", "ffe66d fffbe0 4ecdc4 ff9f5a", "meteor" },
	{ "Titan Whelp", "323c5a 50fff0 1e2438 b8c4e8", "meteor" },
	{ "Extinction Rex", "3b3148 ff4d3d 221b2c ffb347", "meteor" },
}

local Defs: { [string]: PetDef } = {}
local Order: { string } = {} -- eggs first, then exclusives
local ByEgg: { { string } } = {} -- index = tier
local BySource: { [string]: { string } } = { shop = {}, starter = {}, streak = {}, meteor = {}, pack = {}, star = {} }

local function define(entry: { string }, egg: number, rarity: string, source: string)
	local colors = {}
	for _, hex in string.split(entry[2], " ") do
		table.insert(colors, Color3.fromHex(hex))
	end
	assert(not Defs[entry[1]], entry[1])
	Defs[entry[1]] = { zone = egg, egg = egg, rarity = rarity, source = source, colors = colors }
	table.insert(Order, entry[1])
end
for egg, list in EGGS do
	ByEgg[egg] = {}
	for tier, entry in list do
		define(entry, egg, TIERS[tier], "egg")
		ByEgg[egg][tier] = entry[1]
	end
end
for _, entry in EXCLUSIVES do
	define(entry, 0, "Exclusive", entry[3])
	table.insert(BySource[entry[3]], entry[1])
end
-- Bought with Robux: impossible to get any other way.
local function isPaid(id: string): boolean
	local def = Defs[id]
	return def ~= nil and (def.source == "shop" or def.source == "starter" or def.source == "pack" or def.source == "star")
end

return { Defs = Defs, Order = Order, ByEgg = ByEgg, Tiers = TIERS, isPaid = isPaid, Shop = BySource.shop, Meteor = BySource.meteor }
