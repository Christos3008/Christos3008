--!strict
-- Everything sold for Robux. Create each item on the Creator Dashboard, then paste its id here.
-- id = 0 means "not set up yet": hidden in live servers, free to test inside Studio.
-- `price` is only the suggested price; players always see the real one from Roblox.
-- Nothing random is sold: eggs and coins can't be bought with Robux.
local Catalog = {}

Catalog.Passes = { -- bought once, kept forever
	{ key = "vip", id = 0, price = 399, name = "VIP", icon = "crown", text = "+50% coins, a golden name tag and a gem bonus every day" },
	{ key = "luck", id = 0, price = 499, name = "Lucky Clover", icon = "clover", text = "+50% egg luck, forever" },
	{ key = "slots", id = 0, price = 449, name = "+2 Pet Slots", icon = "paw", text = "Equip two more pets" },
	{ key = "gems", id = 0, price = 349, name = "2x Gems", icon = "gem", text = "Double gems from crystals and meteors" },
	{ key = "autohatch", id = 0, price = 199, name = "Auto Hatch", icon = "egg", text = "Keeps hatching while the egg window is open" },
	{ key = "hatch", id = 0, price = 299, name = "+3 Hatch", icon = "egg", text = "Hatch three more eggs at once" },
	{ key = "storage", id = 0, price = 149, name = "+200 Storage", icon = "bag", text = "Room for 200 more pets" },
	{ key = "foundry", id = 0, price = 299, name = "2x Foundry", icon = "factory", text = "Double foundry income, online and offline" },
}
Catalog.Products = { -- can be bought again and again, unless once = true
	{
		key = "starter",
		id = 0,
		price = 99,
		section = "Featured",
		once = true,
		name = "Starter Pack",
		icon = "gift",
		text = "Founder's Fox, 500 gems and 3 of every potion",
		gems = 500,
		potions = 3,
		pet = "Founder's Fox",
	},
	{ key = "gems1", id = 0, price = 49, section = "Gems", name = "Pouch of Gems", icon = "gem", text = "200 gems", gems = 200 },
	{ key = "gems2", id = 0, price = 149, section = "Gems", name = "Bag of Gems", icon = "gem", text = "750 gems", gems = 750 },
	{ key = "gems3", id = 0, price = 399, section = "Gems", name = "Chest of Gems", icon = "gem", text = "2,400 gems", gems = 2400 },
	{ key = "gems4", id = 0, price = 999, section = "Gems", name = "Vault of Gems", icon = "gem", text = "7,000 gems", gems = 7000 },
	{ key = "potions", id = 0, price = 99, section = "Boosts", name = "Potion Crate", icon = "potionLuck", text = "5 of every potion", potions = 5 },
	{ key = "server", id = 0, price = 149, section = "Boosts", name = "Server Luck", icon = "clover", text = "2x egg luck for EVERYONE here for 15 minutes", serverLuck = 900 },
	{ key = "tokens", id = 0, price = 199, section = "Boosts", name = "10 Star Tokens", icon = "star", text = "Spend them in the skill tree", tokens = 10 },
	{ key = "pet1", id = 0, price = 299, section = "Pets", name = "Royal Corgi", icon = "paw", text = "Exclusive", pet = "Royal Corgi" },
	{ key = "pet2", id = 0, price = 399, section = "Pets", name = "Sakura Kitsune", icon = "paw", text = "Exclusive", pet = "Sakura Kitsune" },
	{ key = "pet3", id = 0, price = 499, section = "Pets", name = "Thunder Tiger", icon = "paw", text = "Exclusive", pet = "Thunder Tiger" },
	{ key = "pet4", id = 0, price = 699, section = "Pets", name = "Midnight Unicorn", icon = "paw", text = "Exclusive", pet = "Midnight Unicorn" },
	{ key = "pet5", id = 0, price = 999, section = "Pets", name = "Emperor Dragon", icon = "paw", text = "Exclusive", pet = "Emperor Dragon" },
}
Catalog.PREMIUM_COINS = 0.1 -- Roblox Premium members earn 10% more coins (Premium playtime also pays you)

return Catalog
