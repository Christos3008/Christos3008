--!strict
-- Pets from before version 3 (24 eggs of 20). Saves that still hold one get the pet of the same island and tier.
-- Every list is in the old order: 5 Common, 4 Uncommon, 4 Rare, 3 Epic, 2 Legendary, 1 Mythic, 1 Secret.
local TIERS = { 5, 9, 13, 16, 18, 19, 20 }
local EGGS = {
	"Sprout Cat,Moss Mouse,Daisy Duck,Acorn Piglet,Pebble Frog,Clover Bunny,Fern Fox,Barn Lamb,Buzzy Bee,Bark Pup,Willow Deer,Thistle Hedgehog,Meadow Pony,Honey Bear,Briar Boar,Garden Snail,Bloom Stag,Orchard Owl,Verdant Drake,Worldroot Elder",
	"Petal Mouse,Tulip Chick,Poppy Pug,Lilac Lamb,Buttercup Calf,Rose Rabbit,Marigold Monkey,Violet Vole,Peony Panda,Orchid Mantis,Bluebell Bat,Lotus Frog,Dandelion Lion,Sunflower Bear,Hibiscus Hare,Wisteria Wolf,Blossom Unicorn,Garland Griffin,Springtide Dragon,Flora the Eternal",
	"Twig Cat,Mud Pig,Bramble Mouse,Pinecone Pup,Grove Duckling,Badger Scout,Forest Goat,Hollow Owl,Mossback Turtle,Timber Wolf,Chestnut Horse,Woodland Lynx,Stump Golem,Ivy Serpent,Oakhorn Ram,Glade Moth,Ancient Elk,Canopy Phoenix,Thornwood Hydra,Heart of the Forest",
	"Sandy Crab,Shelly Snail,Tidepool Frog,Beach Pup,Puddle Duck,Bubble Seal,Dock Cat,Gull Chick,Clownfish,Reef Turtle,Starry Octopus,Pufferfish,Lagoon Lizard,Pearl Otter,Barnacle Crab,Manta Glider,Tide Serpent,Captain Shark,Coral Leviathan,Moonwave Siren",
	"Seafoam Slime,Minnow,Driftwood Dog,Coconut Monkey,Hermit Crab,Jelly Octopus,Harbor Seal,Pelican Pal,Kelp Horse,Lantern Fish,Hammerhead,Axolotl Prince,Sailor Penguin,Whale Calf,Swordfish,Sea Dragonling,Trident Turtle,Maelstrom Shark,Poseidon's Steed,Abyss Watcher",
	"Mango Parrot,Papaya Piglet,Lime Gecko,Island Kitten,Palm Mouse,Tiki Turtle,Lei Llama,Toucan Tim,Surfer Sloth,Volcano Crab,Coral Fox,Tropic Tiger,Hula Hedgehog,Pirate Parrot,Kraken Kid,Golden Seahorse,Sunset Whale,Tidal Griffin,Ocean Emperor,The Sunken King",
	"Dune Mouse,Sand Lizard,Tumbleweed Pup,Cactus Chick,Dusty Goat,Desert Fox,Camel Calf,Oasis Frog,Sandstone Snail,Scarab,Vulture Chick,Meerkat Guard,Scorpion,Amber Lynx,Mirage Horse,Sandstorm Snake,Sun Jackal,Dune Colossus,Pharaoh Sphinx,Eternal Scarab",
	"Clay Cat,Papyrus Duck,Urn Mouse,Linen Lamb,Bronze Beetle,Mummy Mutt,Temple Tabby,Ibis,Nile Croc,Obelisk Owl,Cobra Charm,Tomb Bat,Relic Ram,Anubis Pup,Golden Camel,Hieroglyph Golem,Royal Falcon,Sunstone Lion,Ra the Radiant,Curse of the Sands",
	"Fossil Fish,Pebble Raptor,Bone Pup,Trilobite,Cave Mouse,Dodo,Amber Mosquito,Tar Slime,Saber Kitten,Woolly Calf,Pterodactyl,Triceratops,Ankylosaur,Mammoth,Spinosaurus,Terror Bird,Tyrant Rex,Amber Dragonfly,Primeval Hydra,First Fossil",
	"Snow Hare,Frosty Mouse,Icicle Kitten,Mitten Lamb,Sleet Slime,Penguin Chick,Snowball Bear,Arctic Fox,Flurry Bird,Ice Wolf,Polar Seal,Caribou,Tundra Goat,Glacier Yeti,Walrus Chief,Snowdrift Ram,Aurora Owl,Blizzard Tiger,Frost Wyrm,Absolute Zero",
	"Cocoa Pup,Peppermint Pig,Ginger Cat,Sugar Mouse,Marshmallow Lamb,Candy Cane Fox,Sleigh Husky,Nutcracker Owl,Frosting Bear,Jingle Deer,Snowglobe Turtle,Tinsel Dragon,Icing Bunny,Present Golem,Holly Horse,Carol Bird,Northern Star Stag,Winter Unicorn,Krampus Kid,Spirit of Winter",
	"Cave Bat,Crystal Frog,Frozen Fish,Chill Chick,Slate Mouse,Permafrost Pig,Cryo Crab,Shiver Snake,Hail Hedgehog,Frostbite Spider,Iceberg Whale,Diamond Dog,Subzero Shark,Boreal Bear,Rime Rhino,Avalanche Ape,Polaris Lion,Icefall Phoenix,Glacial Hydra,Last Snowflake",
	"Cinder Imp,Soot Mouse,Coal Cat,Toasty Chick,Ember Slime,Magma Slug,Charcoal Pup,Spark Bee,Smolder Pig,Ash Hound,Lava Lizard,Obsidian Beetle,Flare Fox,Lava Golem,Scorch Ram,Molten Turtle,Phoenix,Hellfire Bull,Inferno Dragon,Heart of the Volcano",
	"Match Mouse,Candle Cat,Pepper Pup,Chili Crab,Torch Duck,Bonfire Bear,Furnace Frog,Lantern Moth,Firecracker Monkey,Blaze Horse,Sunburn Snake,Kiln Golem,Salamander,Wildfire Wolf,Pyre Owl,Brimstone Boar,Solar Lion,Eruption Rex,Balefire Hydra,Eternal Flame",
	"Gremlin,Grave Cat,Bone Bat,Dusk Hound,Rust Rat,Horned Toad,Crimson Crow,Chain Golem,Shadow Goat,Hell Spider,Blood Moon Owl,Dread Horse,Fury Bull,Cerberus Pup,Demon Bunny,Pit Fiend,Overlord Ram,Abyssal Wyrm,Lord of Cinders,Unbound One",
	"Mire Toad,Bog Mouse,Swamp Slime,Marsh Duck,Puddle Newt,Spore Bat,Murk Fish,Mudskipper,Moss Pig,Glowcap Snail,Firefly,Leech Prince,Lantern Frog,Toxic Gecko,Gloom Owl,Fungal Bear,Bog Witchcat,Swamp Rex,Mycelium King,Whispering Mire",
	"Neon Newt,Glow Mouse,Slime Pup,Goo Cat,Bubble Frog,Radio Rabbit,Isotope Crab,Acid Snail,Plasma Pig,Mutant Fish,Gamma Goat,Biohazard Bee,Fusion Fox,Reactor Turtle,Venom Spider,Atomic Ape,Toxic Unicorn,Meltdown Golem,Neon Hydra,Patient Zero",
	"Mist Mouse,Will-o-Wisp,Stray Cat,Fog Duck,Gloomy Lamb,Lost Pup,Banshee Bird,Willow Fox,Grave Turtle,Phantom Horse,Hex Bat,Cauldron Frog,Raven Seer,Bog Mummy,Specter Wolf,Swamp Siren,Headless Stag,Wraith Wyrm,Crone's Dragon,Nameless Thing",
	"Shardling,Quartz Kitten,Topaz Chick,Opal Mouse,Gemstone Pig,Quartz Hedgehog,Amethyst Frog,Citrine Bee,Jade Turtle,Prism Pup,Ruby Fox,Sapphire Seal,Emerald Beetle,Gem Ferret,Garnet Ram,Crystal Bat,Mirror Panther,Opal Unicorn,Spectrum Hydra,Flawless Diamond",
	"Rainbow Slime,Pastel Pup,Sherbet Sheep,Bubblegum Bunny,Lollipop Cat,Taffy Turtle,Gummy Bear,Cotton Candy Cow,Jellybean Bird,Macaron Mouse,Sprinkle Pony,Soda Seal,Parfait Panda,Kaleido Fox,Glitter Griffin,Hologram Hare,Chromatic Lion,Iridescent Whale,Prismatic Dragon,Color Out of Space",
	"Glitch Mouse,Pixel Pup,Byte Bat,Static Cat,Laser Lizard,Robo Rabbit,Circuit Crab,Vector Fox,Chrome Turtle,Cyber Wolf,Data Dragonling,Mecha Monkey,Synth Spider,Quantum Cat,Android Bear,Neon Tiger,Overclock Horse,Titan Mech,Singularity Shark,System Error",
	"Moon Rabbit,Stardust Mouse,Orbit Chick,Cosmic Kitten,Lunar Lamb,Comet Corgi,Satellite Bee,Meteor Pig,Eclipse Bat,Nebula Ram,Saturn Turtle,Rocket Penguin,Alien Axolotl,Astral Tiger,Constellation Bear,Pulsar Fox,Solar Griffin,Nova Phoenix,Galaxy Devourer,Edge of the Universe",
	"Cloud Sheep,Halo Hamster,Feather Pup,Harp Bird,Dove Duck,Cherub Cat,Blessed Bunny,Choir Frog,Sunbeam Bee,Pearl Deer,Marble Lion,Sky Whale,Temple Turtle,Seraph Fox,Ivory Elephant,Celestial Horse,Archangel Owl,Divine Unicorn,Heavenly Dragon,Genesis",
	"Void Slime,Null Mouse,Dark Matter Pup,Umbra Cat,Rift Frog,Wormhole,Gravity Goat,Shade Bunny,Echo Bat,Event Horizon Fox,Antimatter Bear,Paradox Owl,Entropy Spider,Oblivion Wolf,Black Hole Octopus,Dimension Ripper,Timekeeper Turtle,Starless Dragon,Cosmic Hydra,The Creator",
}
local Legacy: { [string]: { zone: number, tier: number } } = {}
for egg, list in EGGS do
	for place, name in string.split(list, ",") do
		local tier = 1
		while place > TIERS[tier] do
			tier += 1
		end
		Legacy[name] = { zone = (egg - 1) // 3 + 1, tier = tier }
	end
end
return Legacy
