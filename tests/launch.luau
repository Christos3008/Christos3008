-- What has to work on the day of the launch: ids, badges, analytics, purchases while Roblox is having trouble.
-- Run with: lune run tests/launch
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local H = require("./harness")
local passed, failed = 0, 0
local function check(name, ok, detail)
	if ok then
		passed += 1
	else
		failed += 1
		print(`FAIL {name}{if detail ~= nil then `  ({detail})` else ""}`)
	end
end

H.maxTiles = 4
H.build("StarfallIsles.rbxl")
H.sources.Ids = "return { passes = { vip = 11 }, products = { gems1 = 12 }, gifts = { vip = 13 }, badges = { welcome = 21, coral = 22, genesis = 23, legendary = 24 }, club = 'EXP-9' }"
H.passErrors = 2 -- Roblox's shop has trouble when the first player joins
H.ownsPass = function(userId, id)
	return userId == 71 and id == 11
end
H.startServer()
local Catalog, Badges, Awards = H.module("Catalog"), H.module("Badges"), H.module("Awards")
check("ids reach the catalog", Catalog.find("vip").id == 11 and Catalog.find("gems1").id == 12 and Catalog.find("vip").giftId == 13 and Catalog.Club.id == "EXP-9")
check("things without an id stay off", Catalog.find("luck").id == 0)
local items = serde.decode("json", fs.readFile("tools/launch/items.json"))
local names = {}
local function listed(kind, key, name, text, price)
	for _, item in items[kind] do
		if item.key == key then
			names[`{if kind == "gifts" then "products" else kind} {item.name}`] = (names[`{if kind == "gifts" then "products" else kind} {item.name}`] or 0) + 1
			return item.name == name and (text == nil or item.text == text) and item.price == price and fs.isFile(item.picture)
		end
	end
	return false
end
for kind, list in { passes = Catalog.Passes, products = Catalog.Products } do
	check(`the uploader knows all {kind} (lune run tools/launch/items)`, #items[kind] == #list)
	for _, item in list do
		check(`the uploader has {item.key}`, listed(kind, item.key, item.name, item.text, item.price))
		check(`the uploader has {item.key} as a gift`, not item.giftId or listed("gifts", item.key, `Gift {item.name}`, nil, item.price))
	end
end
for _, badge in Badges.List do
	check(`the uploader has the badge {badge.key}`, listed("badges", badge.key, badge.name, badge.text, nil))
end
for name, count in names do
	check(`{name} is there once`, count == 1)
end
local keys = {}
for _, list in { Catalog.Passes, Catalog.Products } do
	for _, item in list do
		check(`{item.key} has a key of its own`, not keys[item.key])
		keys[item.key] = true
		check(`{item.key} fits Roblox's name and text`, #item.name <= 40 and #item.text <= 200 and item.price > 0)
	end
end
local counted = { boss = true }
for _, award in Awards.List do
	if award.tally then
		counted[award.tally] = true
	end
end
for _, kind in { "legendary", "boss", "secret", "raid", "race", "fish", "huge" } do
	check(`{kind} is counted for its badge`, counted[kind])
end
check("fifteen badges, each with a name of its own", #Badges.List == 15)

H.advance(2)
local rita = H.join("Rita", 71)
local Data, Quests, Economy = H.module("Data"), H.module("Quests"), H.module("Economy")
H.advance(1)
check("no pass while Roblox doesn't answer", rita:GetAttribute("Pass_vip") ~= true)
H.advance(9)
check("a paid pass arrives as soon as Roblox answers", rita:GetAttribute("Pass_vip") == true)
local profile = Data.get(rita)

local function got(id)
	local n = 0
	for _, entry in H.badges do
		n += if entry[2] == id then 1 else 0
	end
	return n
end
check("the welcome badge arrives", got(21) == 1)
check("no badge that wasn't earned", got(22) == 0 and got(23) == 0 and got(24) == 0)
H.badgeFails = true
profile.bestZone, profile.zone = 2, 2
Quests.track(rita, "zone", 0)
H.advance(20)
check("a failed badge isn't counted", got(22) == 0 and not profile.badges.coral)
H.badgeFails = false
H.advance(130)
check("a failed badge is tried again", got(22) == 1 and profile.badges.coral == true)
H.advance(60)
check("each badge is handed out once", got(21) == 1 and got(22) == 1)
for _, badge in Badges.List do
	local ok, result = pcall(badge.done, profile)
	check(`badge {badge.key} reads the profile`, ok and type(result) == "boolean", result)
end

-- analytics
local function logged(kind, name)
	for _, entry in H.logged do
		if entry[1] == kind and (name == nil or table.find(entry, name)) then
			return entry
		end
	end
	return nil
end
local joined = logged("first", "Joined")
check("a new player starts the first steps", joined ~= nil and joined[3] == 1)
local reached = {}
for _, entry in H.logged do
	if entry[1] == "funnel" and entry[3] == "Islands" then
		reached[entry[5]] = entry[6]
	end
end
check("a new island is a step", reached[1] ~= nil and reached[2] == "Coral Cove", reached[2])
profile.mainProgress = 999
H.fire(rita, "ClaimMain")
H.advance(1)
local second
for _, entry in H.logged do
	second = if entry[1] == "first" and entry[3] == 2 then entry else second
end
check("a finished quest is a step", second ~= nil and not string.find(second[4], "[,'\"]"), second and second[4])
Quests.track(rita, "fish")
Quests.track(rita, "fish")
local fishing = 0
for _, entry in H.logged do
	fishing += if entry[1] == "custom" and entry[3] == "Activity used" and entry[5].CustomField01 == "Fishing" then 1 else 0
end
check("an activity counts once per visit", fishing == 1, fishing)
Economy.addGems(rita, 500)
Economy.spend(rita, "gems", 200)
H.advance(301)
local source, sink = 0, 0
for _, entry in H.logged do
	if entry[1] == "gems" then
		if tostring(entry[3]):find("Source") then
			source += entry[5]
		else
			sink += entry[5]
		end
		check("a balance is never negative", entry[6] >= 0)
	end
end
check("gems are summed up", source >= 500 and sink == 200, `{source} {sink}`)
check("few messages", #H.logged < 40, #H.logged)
H.fire(rita, "Buy", "product", "gems1")
H.advance(0.5)
check("a click on buy is counted", logged("custom", "Buy clicked") ~= nil and H.prompted[2] == 12)
local before = profile.gems
local result
H.call(function()
	result = H.service("MarketplaceService").ProcessReceipt({ PlayerId = 71, ProductId = 12, PurchaseId = "r1" })
end)
H.advance(2)
check("the purchase arrives and is counted", tostring(result):find("PurchaseGranted") ~= nil and profile.gems == before + 200 and logged("custom", "Bought") ~= nil, `{result} {profile.gems - before}`)
check("no errors", #H.errors == 0, H.errors[1])
print(`{passed} passed, {failed} failed (launch)`)
if failed > 0 then
	require("@lune/process").exit(1)
end
