--!strict
-- The numbers Roblox gives to everything made on the Creator Dashboard. tools/launch/upload.py fills this file in by itself;
-- by hand, write for example: passes = { vip = 123456789 }. The keys are the ones in Catalog.luau and Badges.luau.
-- Whatever is missing here stays hidden in live servers and is free to test in Studio.
return {
	passes = {},
	products = {},
	gifts = {}, -- the product that is bought when the pass, pack or pet is a present for someone else
	badges = {},
	club = "", -- the subscription, "EXP-..."
} :: { passes: { [string]: number }, products: { [string]: number }, gifts: { [string]: number }, badges: { [string]: number }, club: string }
