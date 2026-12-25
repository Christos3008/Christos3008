--!strict
-- Everything sold for Robux. The ids come from Ids.luau, which tools/launch/upload.py fills in; an id written here works too.
-- id = 0 means "not set up yet": hidden in live servers, free to test inside Studio.
-- giftId is a second Developer Product with the same price, used when a player buys the item for someone else.
-- `price` is only the suggested price; players always see the real one from Roblox.
-- Rolls are free, and coins can't be bought with Robux, but luck can. Where a player's country restricts paid random items,
-- everything with luck = true (or Luck Potions inside) is hidden and refused (see Store and Catalog.sellsLuck).
local Ids = require(script.Parent.Ids)
local Catalog = {}

Catalog.Passes = { -- bought once, kept forever
	{ key = "vip", id = 0, giftId = 0, price = 399, name = "VIP", icon = "crown", text = "+50% coins, a golden name tag and a gem bonus every day" },
	{ key = "luck", id = 0, giftId = 0, price = 399, section = "Luck", luck = true, name = "Lucky Clover", icon = "clover", text = "+50% luck, forever" },
	{ key = "luck2", id = 0, giftId = 0, price = 999, section = "Luck", luck = true, name = "Mega Luck", icon = "clover", text = "+100% luck, forever" },
	{ key = "luck3", id = 0, giftId = 0, price = 1999, section = "Luck", luck = true, name = "Divine Luck", icon = "star", text = "+200% luck, forever" },
	{
		key = "special",
		id = 0,
		giftId = 0,
		price = 599,
		section = "Luck",
		luck = true,
		name = "Special Touch",
		icon = "star",
		text = "Shiny, Golden, Rainbow, Inverted, Big and Huge pets: all twice as often",
	},
	{ key = "slots", id = 0, giftId = 0, price = 449, name = "+2 Pet Slots", icon = "paw", text = "Equip two more pets" },
	{ key = "slots2", id = 0, giftId = 0, price = 899, name = "+2 More Slots", icon = "paw", text = "Two extra slots on top of everything else" },
	{ key = "gems", id = 0, giftId = 0, price = 349, name = "2x Gems", icon = "gem", text = "Double gems from monsters, giants and meteors" },
	{ key = "reach", id = 0, giftId = 0, price = 349, name = "Wide Attack", icon = "sword", text = "Your team hits two more monsters at once" },
	{ key = "xp", id = 0, giftId = 0, price = 199, name = "2x Pet XP", icon = "arrow", text = "Your pets level up twice as fast" },
	{ key = "turbo", id = 0, giftId = 0, price = 399, name = "Turbo Roll", icon = "dice", text = "Roll 1.5x faster, forever" },
	{ key = "hatch", id = 0, giftId = 0, price = 299, name = "+2 Dice", icon = "dice", text = "Every roll gives two more pets" },
	{ key = "storage", id = 0, giftId = 0, price = 149, name = "+200 Storage", icon = "bag", text = "Room for 200 more pets" },
	{ key = "storage2", id = 0, giftId = 0, price = 299, name = "+500 Storage", icon = "bag", text = "Room for 500 more pets" },
	{ key = "foundry", id = 0, giftId = 0, price = 299, name = "2x Foundry", icon = "factory", text = "Double foundry income, online and offline" },
	{ key = "courier", id = 0, giftId = 0, price = 249, name = "Foundry Courier", icon = "factory", text = "Your foundry is collected for you, wherever you are" },
	{ key = "fleet", id = 0, giftId = 0, price = 299, name = "Captain's Fleet", icon = "boat", text = "One more expedition boat, and every trip is 25% faster with 25% more cargo" },
	{ key = "offline", id = 0, giftId = 0, price = 199, name = "Night Shift", icon = "home", text = "The foundry keeps working 8 hours longer while you're away" },
}
Catalog.Products = { -- can be bought again and again, unless once = true
	{
		key = "starter",
		id = 0,
		giftId = 0,
		price = 99,
		section = "Packs",
		once = true,
		name = "Starter Pack",
		icon = "gift",
		text = "Founder's Fox, 500 gems and 3 of every potion",
		gems = 500,
		potions = 3,
		pet = "Founder's Fox",
	},
	{
		key = "explorer",
		id = 0,
		giftId = 0,
		price = 249,
		section = "Packs",
		once = true,
		zone = 4, -- offered from this island on
		name = "Explorer Pack",
		icon = "gift",
		text = "Compass Toucan, 1,200 gems and 5 Star Tokens",
		gems = 1200,
		tokens = 5,
		pet = "Compass Toucan",
	},
	{
		key = "legend",
		id = 0,
		giftId = 0,
		price = 899,
		section = "Packs",
		once = true,
		zone = 8,
		name = "Legend Pack",
		icon = "gift",
		text = "Marble Minotaur, 5,000 gems and 20 Star Tokens",
		gems = 5000,
		tokens = 20,
		pet = "Marble Minotaur",
	},
	{
		key = "bundle",
		id = 0,
		giftId = 0,
		price = 1299,
		section = "Bundles",
		once = true,
		name = "Collector's Bundle",
		icon = "crown",
		text = "Six passes for less: VIP, +2 Pet Slots, 2x Gems, +2 Dice, Turbo Roll and +200 Storage",
		passes = { "vip", "slots", "gems", "hatch", "turbo", "storage" },
	},
	{
		key = "luckbundle",
		id = 0,
		giftId = 0,
		price = 2799,
		section = "Bundles",
		once = true,
		luck = true,
		name = "Luck Bundle",
		icon = "clover",
		text = "Three passes for less: Lucky Clover, Mega Luck and Divine Luck. Together: 4.5x luck",
		passes = { "luck", "luck2", "luck3" },
	},
	{
		key = "star1",
		id = 0,
		giftId = 0,
		price = 299,
		section = "Star Pass",
		once = true,
		volume = 1,
		name = "Star Pass: Volume 1",
		icon = "star",
		text = "Unlocks the gold rewards of levels 1 to 30",
	},
	{
		key = "star2",
		id = 0,
		giftId = 0,
		price = 399,
		section = "Star Pass",
		once = true,
		volume = 2,
		name = "Star Pass: Volume 2",
		icon = "star",
		text = "Unlocks the gold rewards of levels 31 to 60",
	},
	{
		key = "star3",
		id = 0,
		giftId = 0,
		price = 499,
		section = "Star Pass",
		once = true,
		volume = 3,
		name = "Star Pass: Volume 3",
		icon = "star",
		text = "Unlocks the gold rewards of levels 61 to 90",
	},
	{ key = "starlevels", id = 0, price = 149, section = "Star Pass", name = "+5 Star Pass levels", icon = "star", text = "Five levels right away", starLevels = 5 },
	{ key = "gems1", id = 0, price = 49, section = "Gems", name = "Pouch of Gems", icon = "gem", text = "200 gems", gems = 200 },
	{ key = "gems2", id = 0, price = 149, section = "Gems", name = "Bag of Gems", icon = "gem", text = "750 gems", gems = 750 },
	{ key = "gems3", id = 0, price = 399, section = "Gems", name = "Chest of Gems", icon = "gem", text = "2,400 gems", gems = 2400 },
	{ key = "gems4", id = 0, price = 999, section = "Gems", name = "Vault of Gems", icon = "gem", text = "7,000 gems", gems = 7000 },
	{ key = "gems5", id = 0, price = 2499, section = "Gems", name = "Mountain of Gems", icon = "gem", text = "20,000 gems", gems = 20000 },
	{ key = "potions", id = 0, price = 99, section = "Boosts", name = "Potion Crate", icon = "potionLuck", text = "5 of every potion", potions = 5 },
	{ key = "coinpotions", id = 0, price = 99, section = "Boosts", name = "Coin Potions", icon = "potionCoins", text = "10 Coin Potions: 2x coins, 10 minutes each", grant = { coins = 10 } },
	{ key = "powerpotions", id = 0, price = 99, section = "Boosts", name = "Power Potions", icon = "potionPower", text = "10 Power Potions: 2x pet power, 10 minutes each", grant = { power = 10 } },
	{
		key = "luckpotions",
		id = 0,
		price = 149,
		section = "Luck",
		luck = true,
		name = "Luck Potions",
		icon = "potionLuck",
		text = "10 Luck Potions: 2x luck, 10 minutes each",
		grant = { luck = 10 },
	},
	{ key = "tokens", id = 0, price = 199, section = "Boosts", name = "10 Star Tokens", icon = "star", text = "Spend them in the skill tree", tokens = 10 },
	{ key = "tokens2", id = 0, price = 699, section = "Boosts", name = "40 Star Tokens", icon = "star", text = "Spend them in the skill tree", tokens = 40 },
	-- for everyone in the server
	{ key = "server", id = 0, price = 149, section = "Server", luck = true, name = "Server Luck", icon = "clover", text = "2x luck for EVERYONE here for 15 minutes", serverLuck = 900 },
	{ key = "servercoins", id = 0, price = 119, section = "Server", name = "Server Coins", icon = "coin", text = "2x coins for EVERYONE here for 15 minutes", serverCoins = 900 },
	{ key = "party", id = 0, price = 99, section = "Server", name = "Gem Party", icon = "gem", text = "25 gems for EVERYONE here, 100 for you", party = 25, gems = 75 },
	{
		key = "starfall",
		id = 0,
		price = 129,
		section = "Server",
		luck = true, -- pets turn Celestial by chance
		name = "Call a Starfall",
		icon = "star",
		text = "Starfall weather for 90 seconds: 2x gems, and a 3% base chance for each rolled pet to be Celestial",
		event = "Starfall",
	},
	{
		key = "meteor",
		id = 0,
		price = 99,
		section = "Server",
		luck = true, -- it can drop a random pet
		name = "Call a Meteor",
		icon = "meteor",
		text = "Beat it for gems, a Star Token and one random potion each. 12% chance of one of 6 meteor pets, all equally likely",
		event = "meteor",
	},
	{ key = "pet1", id = 0, giftId = 0, price = 299, section = "Pets", name = "Royal Corgi", icon = "paw", text = "Exclusive", pet = "Royal Corgi" },
	{ key = "pet2", id = 0, giftId = 0, price = 399, section = "Pets", name = "Sakura Kitsune", icon = "paw", text = "Exclusive", pet = "Sakura Kitsune" },
	{ key = "pet6", id = 0, giftId = 0, price = 449, section = "Pets", name = "Samurai Panda", icon = "paw", text = "Exclusive", pet = "Samurai Panda" },
	{ key = "pet3", id = 0, giftId = 0, price = 499, section = "Pets", name = "Thunder Tiger", icon = "paw", text = "Exclusive", pet = "Thunder Tiger" },
	{ key = "pet7", id = 0, giftId = 0, price = 599, section = "Pets", name = "Galaxy Axolotl", icon = "paw", text = "Exclusive", pet = "Galaxy Axolotl" },
	{ key = "pet4", id = 0, giftId = 0, price = 699, section = "Pets", name = "Midnight Unicorn", icon = "paw", text = "Exclusive", pet = "Midnight Unicorn" },
	{ key = "pet8", id = 0, giftId = 0, price = 799, section = "Pets", name = "Cyber Rex", icon = "paw", text = "Exclusive", pet = "Cyber Rex" },
	{ key = "pet5", id = 0, giftId = 0, price = 999, section = "Pets", name = "Emperor Dragon", icon = "paw", text = "Exclusive", pet = "Emperor Dragon" },
	{ key = "pet9", id = 0, giftId = 0, price = 299, section = "Pets", name = "Ninja Otter", icon = "paw", text = "Exclusive", pet = "Ninja Otter" },
	{ key = "pet10", id = 0, giftId = 0, price = 349, section = "Pets", name = "Disco Sloth", icon = "paw", text = "Exclusive", pet = "Disco Sloth" },
	{ key = "pet11", id = 0, giftId = 0, price = 449, section = "Pets", name = "Vampire Bunny", icon = "paw", text = "Exclusive", pet = "Vampire Bunny" },
	{ key = "pet12", id = 0, giftId = 0, price = 549, section = "Pets", name = "Bubble Dragon", icon = "paw", text = "Exclusive", pet = "Bubble Dragon" },
	{ key = "pet13", id = 0, giftId = 0, price = 649, section = "Pets", name = "Volcano Gorilla", icon = "paw", text = "Exclusive", pet = "Volcano Gorilla" },
	{ key = "pet14", id = 0, giftId = 0, price = 749, section = "Pets", name = "Ice Queen Swan", icon = "paw", text = "Exclusive", pet = "Ice Queen Swan", zone = 13 },
	{ key = "pet15", id = 0, giftId = 0, price = 999, section = "Pets", name = "Diamond Panther", icon = "paw", text = "Exclusive", pet = "Diamond Panther", zone = 13 },
	{ key = "pet16", id = 0, giftId = 0, price = 1499, section = "Pets", name = "Celestial Hydra", icon = "paw", text = "Exclusive", pet = "Celestial Hydra", zone = 13 },
	-- looks (sold in the Style window, see Styles.luau)
	{ key = "style1", id = 0, price = 149, section = "Style", once = true, name = "Rainbow Road", icon = "star", text = "A trail", style = "rainbow" },
	{ key = "style2", id = 0, price = 199, section = "Style", once = true, name = "Royal Glow", icon = "crown", text = "An aura", style = "royal" },
	{ key = "board1", id = 0, price = 249, section = "Style", once = true, name = "Rocket Surfer", icon = "arrow", text = "A hover board", board = "rocket" },
	{ key = "board2", id = 0, price = 399, section = "Style", once = true, name = "Royal Carpet", icon = "crown", text = "A hover board", board = "carpet" },
	{ key = "style3", id = 0, price = 249, section = "Style", once = true, name = "Lightning", icon = "star", text = "An aura", style = "lightning" },
	-- The reward for watching a video ad. Never sold. Roblox doesn't allow random rewards here, so keep it a fixed one.
	{ key = "ad", id = 0, price = 5, section = "Ad", name = "Free Coin Potion", icon = "potionCoins", text = "2x coins for 10 minutes", grant = { coins = 1 } },
}
-- A monthly subscription. Its id looks like "EXP-1234567890".
Catalog.Club = {
	id = "",
	price = 299,
	name = "Starfall Club",
	coins = 0.25,
	gems = 0.25,
	daily = { gems = 150, potion = "power" },
}
-- Set to true after you give private servers a price on the Creator Dashboard (free ones work too).
Catalog.PRIVATE_SERVERS = false
Catalog.PREMIUM_COINS = 0.1 -- Roblox subscribers earn 10% more coins (their playtime also pays you)
Catalog.DUPLICATE_GEMS = 5 -- gems per Robux when someone is gifted a thing they already own
for list, ids in { [Catalog.Passes] = Ids.passes, [Catalog.Products] = Ids.products } :: { [{ any }]: { [string]: number } } do
	for _, item in list do
		item.id = ids[item.key] or item.id
		if item.giftId then
			item.giftId = Ids.gifts[item.key] or item.giftId
		end
	end
end
if Ids.club ~= "" then
	Catalog.Club.id = Ids.club
end

function Catalog.find(key: string): (any, string?)
	for kind, list in { pass = Catalog.Passes, product = Catalog.Products } :: { [string]: { any } } do
		for _, item in list do
			if item.key == key then
				return item, kind
			end
		end
	end
	return nil, nil
end

-- True for luck itself and for packs with Luck Potions in them.
function Catalog.sellsLuck(item: any): boolean
	return item.luck == true or item.potions ~= nil
end

return Catalog
