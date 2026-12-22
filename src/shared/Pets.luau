--!strict
-- 500 pets: 24 eggs with 20 pets each, plus 20 exclusives.
-- Each entry is "Name species"; PetModel turns the species, colours and gear into a model.
export type PetDef = {
	zone: number,
	egg: number,
	tier: number,
	rarity: string,
	species: string,
	gear: string,
	primary: Color3,
	secondary: Color3,
	accent: Color3,
}

-- Rarity of each of the 20 places in an egg.
local SLOTS = {
	"Common",
	"Common",
	"Common",
	"Common",
	"Common",
	"Uncommon",
	"Uncommon",
	"Uncommon",
	"Uncommon",
	"Rare",
	"Rare",
	"Rare",
	"Rare",
	"Epic",
	"Epic",
	"Epic",
	"Legendary",
	"Legendary",
	"Mythic",
	"Secret",
}

-- Per egg: palette (hex) and the pets in rarity order.
local EGGS = {
	-- 1 Mossy Meadow
	{
		"96cd78 f5f0e6 966946 ebaa46 78be82 3caa5a ffa0c8 e1be96",
		"Sprout Cat cat,Moss Mouse mouse,Daisy Duck duck,Acorn Piglet pig,Pebble Frog frog,Clover Bunny bunny,Fern Fox fox,Barn Lamb sheep,Buzzy Bee bee,Bark Pup dog,Willow Deer deer,Thistle Hedgehog hedgehog,Meadow Pony horse,Honey Bear bear,Briar Boar pig,Garden Snail snail,Bloom Stag deer,Orchard Owl owl,Verdant Drake dragon,Worldroot Elder golem",
	},
	{
		"ff9ec4 fff2a8 b48cff 8ee0a0 ffffff ff7a7a 7ac8ff ffc27a",
		"Petal Mouse mouse,Tulip Chick bird,Poppy Pug dog,Lilac Lamb sheep,Buttercup Calf cow,Rose Rabbit bunny,Marigold Monkey monkey,Violet Vole mouse,Peony Panda panda,Orchid Mantis beetle,Bluebell Bat bat,Lotus Frog frog,Dandelion Lion lion,Sunflower Bear bear,Hibiscus Hare bunny,Wisteria Wolf wolf,Blossom Unicorn unicorn,Garland Griffin griffin,Springtide Dragon dragon,Flora the Eternal deer",
	},
	{
		"5a8f4a c8a06a 3f6b52 e6d9a8 8a5a3a a8d060 6a7f5a f0b050",
		"Twig Cat cat,Mud Pig pig,Bramble Mouse mouse,Pinecone Pup dog,Grove Duckling duck,Badger Scout raccoon,Forest Goat goat,Hollow Owl owl,Mossback Turtle turtle,Timber Wolf wolf,Chestnut Horse horse,Woodland Lynx tiger,Stump Golem golem,Ivy Serpent wyrm,Oakhorn Ram ram,Glade Moth bat,Ancient Elk deer,Canopy Phoenix phoenix,Thornwood Hydra hydra,Heart of the Forest slime",
	},
	-- 2 Coral Cove
	{
		"ff8264 8cbedc 5abe96 aa826e 3282dc ff5a8c ffd278 f0faff",
		"Sandy Crab crab,Shelly Snail snail,Tidepool Frog frog,Beach Pup dog,Puddle Duck duck,Bubble Seal seal,Dock Cat cat,Gull Chick bird,Clownfish fish,Reef Turtle turtle,Starry Octopus octopus,Pufferfish fish,Lagoon Lizard lizard,Pearl Otter raccoon,Barnacle Crab crab,Manta Glider bat,Tide Serpent wyrm,Captain Shark shark,Coral Leviathan whale,Moonwave Siren axolotl",
	},
	{
		"2a9df4 7fe0e0 ffd1a4 ff9aa2 1c5fb0 b8f0d0 fff6c8 9a7fe0",
		"Seafoam Slime slime,Minnow fish,Driftwood Dog dog,Coconut Monkey monkey,Hermit Crab crab,Jelly Octopus octopus,Harbor Seal seal,Pelican Pal duck,Kelp Horse horse,Lantern Fish fish,Hammerhead shark,Axolotl Prince axolotl,Sailor Penguin penguin,Whale Calf whale,Swordfish shark,Sea Dragonling dragon,Trident Turtle turtle,Maelstrom Shark shark,Poseidon's Steed unicorn,Abyss Watcher octopus",
	},
	{
		"ffb347 e85d75 2ec4b6 fdf0d5 6a4c93 ff6b6b 4ecdc4 f7d060",
		"Mango Parrot bird,Papaya Piglet pig,Lime Gecko lizard,Island Kitten cat,Palm Mouse mouse,Tiki Turtle turtle,Lei Llama goat,Toucan Tim bird,Surfer Sloth bear,Volcano Crab crab,Coral Fox fox,Tropic Tiger tiger,Hula Hedgehog hedgehog,Pirate Parrot phoenix,Kraken Kid octopus,Golden Seahorse horse,Sunset Whale whale,Tidal Griffin griffin,Ocean Emperor hydra,The Sunken King crab",
	},
	-- 3 Amber Dunes
	{
		"e1be82 eb9646 327890 ffaa28 3c3246 f0be46 ffe6be b46a3c",
		"Dune Mouse mouse,Sand Lizard lizard,Tumbleweed Pup dog,Cactus Chick bird,Dusty Goat goat,Desert Fox fox,Camel Calf cow,Oasis Frog frog,Sandstone Snail snail,Scarab beetle,Vulture Chick owl,Meerkat Guard raccoon,Scorpion crab,Amber Lynx tiger,Mirage Horse horse,Sandstorm Snake wyrm,Sun Jackal wolf,Dune Colossus golem,Pharaoh Sphinx lion,Eternal Scarab beetle",
	},
	{
		"d9a441 1f6f78 f4e3b2 a63d40 3f88c5 e9b872 6b2737 90a959",
		"Clay Cat cat,Papyrus Duck duck,Urn Mouse mouse,Linen Lamb sheep,Bronze Beetle beetle,Mummy Mutt dog,Temple Tabby cat,Ibis bird,Nile Croc dino,Obelisk Owl owl,Cobra Charm wyrm,Tomb Bat bat,Relic Ram ram,Anubis Pup wolf,Golden Camel horse,Hieroglyph Golem golem,Royal Falcon phoenix,Sunstone Lion lion,Ra the Radiant griffin,Curse of the Sands ghost",
	},
	{
		"8c5e3c f2d49b 5b7553 c8553d 3e3c3a e8a87c b0c4b1 ffb703",
		"Fossil Fish fish,Pebble Raptor dino,Bone Pup dog,Trilobite beetle,Cave Mouse mouse,Dodo duck,Amber Mosquito bee,Tar Slime slime,Saber Kitten tiger,Woolly Calf elephant,Pterodactyl bat,Triceratops dino,Ankylosaur turtle,Mammoth elephant,Spinosaurus dino,Terror Bird phoenix,Tyrant Rex dino,Amber Dragonfly bee,Primeval Hydra hydra,First Fossil ghost",
	},
	-- 4 Frostpeak
	{
		"fafaff 3c4b69 a0c3e6 e1f0ff 5a6ec8 82d2ff bedcf5 82ffd2",
		"Snow Hare bunny,Frosty Mouse mouse,Icicle Kitten cat,Mitten Lamb sheep,Sleet Slime slime,Penguin Chick penguin,Snowball Bear bear,Arctic Fox fox,Flurry Bird bird,Ice Wolf wolf,Polar Seal seal,Caribou deer,Tundra Goat goat,Glacier Yeti monkey,Walrus Chief seal,Snowdrift Ram ram,Aurora Owl owl,Blizzard Tiger tiger,Frost Wyrm wyrm,Absolute Zero golem",
	},
	{
		"c1e7ff 7aa6c2 fff1f1 9be3de 4a6fa5 e0c3fc b8d8ba f4a6b7",
		"Cocoa Pup dog,Peppermint Pig pig,Ginger Cat cat,Sugar Mouse mouse,Marshmallow Lamb sheep,Candy Cane Fox fox,Sleigh Husky wolf,Nutcracker Owl owl,Frosting Bear bear,Jingle Deer deer,Snowglobe Turtle turtle,Tinsel Dragon dragon,Icing Bunny bunny,Present Golem golem,Holly Horse horse,Carol Bird bird,Northern Star Stag deer,Winter Unicorn unicorn,Krampus Kid imp,Spirit of Winter ghost",
	},
	{
		"6d9dc5 dfe7fd 2f4b7c a0ecd0 f6f7eb 8d99ae 5bc0be c5baff",
		"Cave Bat bat,Crystal Frog frog,Frozen Fish fish,Chill Chick bird,Slate Mouse mouse,Permafrost Pig pig,Cryo Crab crab,Shiver Snake wyrm,Hail Hedgehog hedgehog,Frostbite Spider spider,Iceberg Whale whale,Diamond Dog dog,Subzero Shark shark,Boreal Bear bear,Rime Rhino elephant,Avalanche Ape monkey,Polaris Lion lion,Icefall Phoenix phoenix,Glacial Hydra hydra,Last Snowflake bee",
	},
	-- 5 Ember Caldera
	{
		"c84632 5a3232 504b55 ff7828 ffdc50 aa141e ffaa50 462d30",
		"Cinder Imp imp,Soot Mouse mouse,Coal Cat cat,Toasty Chick bird,Ember Slime slime,Magma Slug snail,Charcoal Pup dog,Spark Bee bee,Smolder Pig pig,Ash Hound wolf,Lava Lizard lizard,Obsidian Beetle beetle,Flare Fox fox,Lava Golem golem,Scorch Ram ram,Molten Turtle turtle,Phoenix phoenix,Hellfire Bull cow,Inferno Dragon dragon,Heart of the Volcano slime",
	},
	{
		"ff4d00 2b2d42 ffb627 8d0801 e0afa0 f48c06 6a040f dad7cd",
		"Match Mouse mouse,Candle Cat cat,Pepper Pup dog,Chili Crab crab,Torch Duck duck,Bonfire Bear bear,Furnace Frog frog,Lantern Moth bat,Firecracker Monkey monkey,Blaze Horse horse,Sunburn Snake wyrm,Kiln Golem golem,Salamander lizard,Wildfire Wolf wolf,Pyre Owl owl,Brimstone Boar pig,Solar Lion lion,Eruption Rex dino,Balefire Hydra hydra,Eternal Flame ghost",
	},
	{
		"3d0c11 d72638 f49d37 140f2d 7b2d26 ffd6a5 540b0e 9e2a2b",
		"Gremlin imp,Grave Cat cat,Bone Bat bat,Dusk Hound dog,Rust Rat mouse,Horned Toad frog,Crimson Crow bird,Chain Golem golem,Shadow Goat goat,Hell Spider spider,Blood Moon Owl owl,Dread Horse horse,Fury Bull cow,Cerberus Pup wolf,Demon Bunny bunny,Pit Fiend imp,Overlord Ram ram,Abyssal Wyrm wyrm,Lord of Cinders dragon,Unbound One hydra",
	},
	-- 6 Glowcap Mire
	{
		"6e9650 6e5082 96aa6e 5adc46 3c2d50 c8505a b4ff6e 78ffb4",
		"Mire Toad frog,Bog Mouse mouse,Swamp Slime slime,Marsh Duck duck,Puddle Newt axolotl,Spore Bat bat,Murk Fish fish,Mudskipper lizard,Moss Pig pig,Glowcap Snail snail,Firefly bee,Leech Prince wyrm,Lantern Frog frog,Toxic Gecko lizard,Gloom Owl owl,Fungal Bear bear,Bog Witchcat cat,Swamp Rex dino,Mycelium King golem,Whispering Mire ghost",
	},
	{
		"39ff14 7f00ff 00f5d4 f15bb5 1a1a2e fee440 9b5de5 00bbf9",
		"Neon Newt lizard,Glow Mouse mouse,Slime Pup dog,Goo Cat cat,Bubble Frog frog,Radio Rabbit bunny,Isotope Crab crab,Acid Snail snail,Plasma Pig pig,Mutant Fish fish,Gamma Goat goat,Biohazard Bee bee,Fusion Fox fox,Reactor Turtle turtle,Venom Spider spider,Atomic Ape monkey,Toxic Unicorn unicorn,Meltdown Golem golem,Neon Hydra hydra,Patient Zero slime",
	},
	{
		"4a5759 b0c4b1 dedbd2 f7e1d7 edafb8 52796f 84a98c 354f52",
		"Mist Mouse mouse,Will-o-Wisp ghost,Stray Cat cat,Fog Duck duck,Gloomy Lamb sheep,Lost Pup dog,Banshee Bird bird,Willow Fox fox,Grave Turtle turtle,Phantom Horse horse,Hex Bat bat,Cauldron Frog frog,Raven Seer owl,Bog Mummy bear,Specter Wolf wolf,Swamp Siren axolotl,Headless Stag deer,Wraith Wyrm wyrm,Crone's Dragon dragon,Nameless Thing octopus",
	},
	-- 7 Prism Hollow
	{
		"be96ff e6d2f5 6edcdc 5a4696 fff0ff 823ce6 ff96dc 64fff0",
		"Shardling slime,Quartz Kitten cat,Topaz Chick bird,Opal Mouse mouse,Gemstone Pig pig,Quartz Hedgehog hedgehog,Amethyst Frog frog,Citrine Bee bee,Jade Turtle turtle,Prism Pup dog,Ruby Fox fox,Sapphire Seal seal,Emerald Beetle beetle,Gem Ferret raccoon,Garnet Ram ram,Crystal Bat bat,Mirror Panther tiger,Opal Unicorn unicorn,Spectrum Hydra hydra,Flawless Diamond golem",
	},
	{
		"ffadad caffbf 9bf6ff bdb2ff ffc6ff fdffb6 a0c4ff ffd6a5",
		"Rainbow Slime slime,Pastel Pup dog,Sherbet Sheep sheep,Bubblegum Bunny bunny,Lollipop Cat cat,Taffy Turtle turtle,Gummy Bear bear,Cotton Candy Cow cow,Jellybean Bird bird,Macaron Mouse mouse,Sprinkle Pony horse,Soda Seal seal,Parfait Panda panda,Kaleido Fox fox,Glitter Griffin griffin,Hologram Hare bunny,Chromatic Lion lion,Iridescent Whale whale,Prismatic Dragon dragon,Color Out of Space octopus",
	},
	{
		"2b2d42 8d99ae edf2f4 ef233c d90429 7209b7 4cc9f0 f72585",
		"Glitch Mouse mouse,Pixel Pup dog,Byte Bat bat,Static Cat cat,Laser Lizard lizard,Robo Rabbit bunny,Circuit Crab crab,Vector Fox fox,Chrome Turtle turtle,Cyber Wolf wolf,Data Dragonling dragon,Mecha Monkey monkey,Synth Spider spider,Quantum Cat cat,Android Bear bear,Neon Tiger tiger,Overclock Horse horse,Titan Mech golem,Singularity Shark shark,System Error ghost",
	},
	-- 8 Celestial Reach
	{
		"d7dcf5 ffbe6e 6e46b4 3c46a0 ffcd50 1e1446 78beff ff8ce6",
		"Moon Rabbit bunny,Stardust Mouse mouse,Orbit Chick bird,Cosmic Kitten cat,Lunar Lamb sheep,Comet Corgi dog,Satellite Bee bee,Meteor Pig pig,Eclipse Bat bat,Nebula Ram ram,Saturn Turtle turtle,Rocket Penguin penguin,Alien Axolotl axolotl,Astral Tiger tiger,Constellation Bear bear,Pulsar Fox fox,Solar Griffin griffin,Nova Phoenix phoenix,Galaxy Devourer dragon,Edge of the Universe whale",
	},
	{
		"fff8e7 ffd700 a2d2ff cdb4db ffafcc bde0fe f1faee e0aaff",
		"Cloud Sheep sheep,Halo Hamster mouse,Feather Pup dog,Harp Bird bird,Dove Duck duck,Cherub Cat cat,Blessed Bunny bunny,Choir Frog frog,Sunbeam Bee bee,Pearl Deer deer,Marble Lion lion,Sky Whale whale,Temple Turtle turtle,Seraph Fox fox,Ivory Elephant elephant,Celestial Horse horse,Archangel Owl owl,Divine Unicorn unicorn,Heavenly Dragon dragon,Genesis phoenix",
	},
	{
		"10002b 5a189a e0aaff 240046 ff006e 3a0ca3 4cc9f0 c77dff",
		"Void Slime slime,Null Mouse mouse,Dark Matter Pup dog,Umbra Cat cat,Rift Frog frog,Wormhole wyrm,Gravity Goat goat,Shade Bunny bunny,Echo Bat bat,Event Horizon Fox fox,Antimatter Bear bear,Paradox Owl owl,Entropy Spider spider,Oblivion Wolf wolf,Black Hole Octopus octopus,Dimension Ripper tiger,Timekeeper Turtle turtle,Starless Dragon dragon,Cosmic Hydra hydra,The Creator golem",
	},
}

-- "source": meteor = rare meteor drop, shop = sold directly (never random), starter = starter pack, streak = 7-day login
local EXCLUSIVES = {
	{ "Meteor Mite beetle", "meteor", 0x505064, 0x78F0FF },
	{ "Stardust Fox fox", "meteor", 0x5A6EDC, 0xFFF0AA },
	{ "Titan Whelp dragon", "meteor", 0x323C5A, 0x50FFF0 },
	{ "Crater Crab crab", "meteor", 0x6B5B95, 0xFF7B54 },
	{ "Impact Bear bear", "meteor", 0x3B3B58, 0xFFB347 },
	{ "Asteroid Turtle turtle", "meteor", 0x7D7C84, 0x7DF9FF },
	{ "Shooting Star bird", "meteor", 0xFFE66D, 0x4ECDC4 },
	{ "Tektite Wolf wolf", "meteor", 0x1A535C, 0x9BF6FF },
	{ "Iron Comet horse", "meteor", 0x495867, 0xFE5F55 },
	{ "Gravity Whale whale", "meteor", 0x2D3047, 0xE0AAFF },
	{ "Cosmic Shard golem", "meteor", 0x3D348B, 0x00F5D4 },
	{ "Extinction Rex dino", "meteor", 0x2B2D42, 0xFF4D6D },
	{ "Royal Corgi dog", "shop", 0xF4A259, 0xFFFFFF },
	{ "Sakura Kitsune fox", "shop", 0xFFC2D9, 0xFFFFFF },
	{ "Thunder Tiger tiger", "shop", 0xFFD60A, 0x1D3557 },
	{ "Midnight Unicorn unicorn", "shop", 0x22223B, 0xC77DFF },
	{ "Emperor Dragon dragon", "shop", 0xC1121F, 0xFFD700 },
	{ "Founder's Fox fox", "starter", 0x5E60CE, 0x80FFDB },
	{ "Lucky Cat cat", "streak", 0xFFFFFF, 0xFFC300 },
	{ "Birthday Bear bear", "streak", 0xFF99C8, 0xA9DEF9 },
}

local GEAR = {
	Common = { "", "", "", "" },
	Uncommon = { "scarf", "", "bow", "" },
	Rare = { "flower", "collar", "leaf", "gem" },
	Epic = { "gem collar", "flower collar", "horns", "gem" },
	Legendary = { "crown collar", "crown gem" },
	Mythic = { "wings crown" },
	Secret = { "wings halo aura" },
}

local Defs: { [string]: PetDef } = {}
local Order: { string } = {}
local ByEgg: { { string } } = {}
local Sources: { [string]: { string } } = { meteor = {}, shop = {}, starter = {}, streak = {} }

local function split(entry: string): (string, string)
	local name, species = string.match(entry, "^(.-)%s(%a+)$")
	return name :: string, species :: string
end
-- The last word of an entry is the species; everything before it is the name.
for egg, data in EGGS do
	local palette = {}
	for _, hex in string.split(data[1], " ") do
		table.insert(palette, Color3.fromHex(hex))
	end
	ByEgg[egg] = {}
	local seen: { [string]: number } = {}
	for place, entry in string.split(data[2], ",") do
		local name, species = split(entry)
		local rarity = SLOTS[place]
		seen[rarity] = (seen[rarity] or 0) + 1
		local options = (GEAR :: any)[rarity]
		local main = palette[(place - 1) % #palette + 1]
		local other = palette[(place * 3 + 1 + (place - 1) // #palette) % #palette + 1]
		if other == main then
			other = main:Lerp(Color3.new(1, 1, 1), 0.6)
		end
		Defs[name] = {
			zone = (egg - 1) // 3 + 1,
			egg = egg,
			tier = (egg - 1) % 3 + 1,
			rarity = rarity,
			species = species,
			gear = options[(seen[rarity] + egg - 1) % #options + 1],
			primary = main,
			secondary = other,
			accent = palette[(place * 5 + 2) % #palette + 1],
		}
		table.insert(Order, name)
		table.insert(ByEgg[egg], name)
	end
end
for _, data in EXCLUSIVES do
	local name, species = split(data[1] :: string)
	local source = data[2] :: string
	Defs[name] = {
		zone = 0,
		egg = 0,
		tier = 2,
		rarity = "Exclusive",
		species = species,
		gear = if source == "meteor" then "gem aura" else "crown aura",
		primary = Color3.fromHex(string.format("%06x", data[3] :: number)),
		secondary = Color3.fromHex(string.format("%06x", data[4] :: number)),
		accent = Color3.fromRGB(255, 214, 90),
	}
	table.insert(Order, name)
	table.insert(Sources[source], name)
end

return { Defs = Defs, Order = Order, ByEgg = ByEgg, Meteor = Sources.meteor, Shop = Sources.shop, Starter = Sources.starter, Streak = Sources.streak }
