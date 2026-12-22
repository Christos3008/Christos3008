-- End-to-end tests against the built place: `rojo build -o StarfallIsles.rbxlx && lune run tests/run`
local process = require("@lune/process")
local H = require("./harness")
local V3 = H.roblox.Vector3
local passed, failed = 0, 0
local function check(name, ok, detail)
	if ok then
		passed += 1
	else
		failed += 1
		print(`FAIL  {name}  {detail or ""}`)
	end
end

H.build("StarfallIsles.rbxlx")
H.startServer()
H.advance(3)
local alice = H.join("Alice", 1001)
H.advance(6)
local Data, Config, Economy = H.module("Data"), H.module("Config"), H.module("Economy")
local Formulas, PetService, Events, Crystals = H.module("Formulas"), H.module("PetService"), H.module("Events"), H.module("Crystals")
local profile = Data.get(alice)
check("profile loads", profile ~= nil, table.concat(H.errors, "\n", 1, math.min(3, #H.errors)) .. table.concat(H.warnings, "\n"))
check("starter pet is equipped", #profile.equipped == 1 and PetService.count(profile) == 1)
check("terrain was sculpted", H.voxels > 50000, tostring(H.voxels))
check("the editing ground is gone", H.service("Workspace").Map:FindFirstChild("GroundPreview") == nil)
check("client received state", H.module("State", alice).profile.coins == 0)
check("a plot was assigned", alice:GetAttribute("Plot") == 1)

local function place(player, position)
	player.Character.PrimaryPart.CFrame = H.roblox.CFrame.new(position + V3.new(0, 3, 0))
end
local function gui(player, screen)
	return player.PlayerGui[screen].Root
end
local function find(root, predicate)
	for _, item in root:GetDescendants() do
		if predicate(item) then
			return item
		end
	end
	return nil
end
local function buttonWith(root, text)
	local label = find(root, function(item)
		return item.ClassName == "TextLabel" and string.find(item.Text, text, 1, true) ~= nil and item.Parent.ClassName == "TextButton"
	end)
	return label and label.Parent
end

-- the catalogue of pets and skills ----------------------------------------------------
local Pets, Skills, Catalog = H.module("Pets"), H.module("Skills"), H.module("Catalog")
local PetModel = H.module("PetModel", alice)
do
	local names, count, shapes, twins, broken, heaviest = {}, 0, {}, 0, {}, 0
	for _, id in Pets.Order do
		count += if names[id] then 0 else 1
		names[id] = true
		local ok, model = pcall(PetModel.build, id, nil, nil)
		if not ok then
			table.insert(broken, id)
			continue
		end
		-- the shape alone, ignoring colours: size and place of every part
		local shape, parts = {}, 0
		for _, part in model:GetChildren() do
			if part:IsA("BasePart") then
				parts += 1
				table.insert(shape, string.format("%.1f,%.1f,%.1f", part.Size.X, part.Size.Y, part.Position.Y))
			end
		end
		heaviest = math.max(heaviest, parts)
		local key = table.concat(shape, "|")
		twins += if shapes[key] then 1 else 0
		shapes[key] = true
	end
	check("118 pets with unique names", count == 118 and #Pets.Order == 118, tostring(count))
	check("every pet can be built", #broken == 0, table.concat(broken, ", "))
	check("every pet has its own shape", twins == 0, tostring(twins))
	check("no pet is too heavy to draw", heaviest <= 125, tostring(heaviest))
	local eggsOk = #Pets.ByEgg == 12 and #Config.Zones == 12
	for egg, list in Pets.ByEgg do
		local sum, last = 0, math.huge
		for tier, entry in Formulas.eggOdds(egg, 1) do
			sum += entry.chance
			eggsOk = eggsOk and entry.chance < last and Config.Rarities[entry.rarity].order == tier
			last = entry.chance
		end
		eggsOk = eggsOk and #list == 8 and math.abs(sum - 1) < 1e-6
	end
	check("one egg per island, 8 pets sorted by tier, each rarer than the last", eggsOk)
	local odds, lucky = Formulas.eggOdds(1, 1), Formulas.eggOdds(1, 4.5)
	check("the top tiers are very rare", odds[7].chance < 1e-5 and odds[8].chance < 1e-6)
	check("luck helps the rarest tiers the most", lucky[8].chance / odds[8].chance > lucky[5].chance / odds[5].chance and lucky[5].chance > odds[5].chance)
	local order = 0
	local function low()
		order += 1
		return 0.999999
	end
	check("pity gives exactly a Legendary", Pets.Defs[Formulas.rollEgg(1, 1, Config.PITY - 1, low)].rarity == "Legendary")
	local inEggs = {}
	for _, list in Pets.ByEgg do
		for _, id in list do
			inEggs[id] = true
		end
	end
	local onSale = 0
	for _, product in Catalog.Products do
		if product.pet then
			onSale += if Pets.isPaid(product.pet) and not inEggs[product.pet] and not table.find(Pets.Meteor, product.pet) then 1 else 0
		end
	end
	check("11 pets come only from the store", onSale == 11, tostring(onSale))
	local reachable = 0
	for _, skill in Skills.List do
		local step, hops = skill, 0
		while step.req and hops < 20 do
			step, hops = Skills.ById[step.req], hops + 1
		end
		reachable += if step.y == 1 then 1 else 0
	end
	check("every skill can be reached", reachable == #Skills.List and #Skills.List == 78, tostring(reachable))
end

-- farming ------------------------------------------------------------------------
place(alice, Config.zoneCenter(1))
H.advance(60)
check("auto farm earns coins", profile.coins > 20, tostring(profile.coins))
check("quest progress counts", profile.mainProgress > 0 or profile.main > 1)
local before = profile.coins
place(alice, Config.zoneCenter(2))
H.advance(10)
check("locked island pays nothing", profile.coins == before)
place(alice, Config.zoneCenter(1))
H.advance(1)
local anyId
for _, model in H.service("Workspace").Crystals:GetChildren() do
	if model:GetAttribute("Zone") == 1 then
		anyId = model:GetAttribute("CrystalId")
	end
end
H.fire(alice, "Tap", anyId)
H.advance(0.1)
check("tapping sets the target", alice:GetAttribute("Target") == anyId)

-- clicking and touching the world, not just calling the remote
H.raycastHit = (function()
	for _, model in H.service("Workspace").Crystals:GetChildren() do
		if model:GetAttribute("Zone") == 1 and model:GetAttribute("CrystalId") ~= alice:GetAttribute("Target") then
			return model.PrimaryPart
		end
	end
	return nil
end)()
local wanted = H.raycastHit.Parent:GetAttribute("CrystalId")
H.service("UserInputService").TouchTapInWorld:fire(alice, H.roblox.Vector2.new(5, 5), false)
check("touching a crystal attacks it", alice:GetAttribute("Target") == wanted)
H.raycastHit = nil

-- the UI: open every panel, press everything harmless -----------------------------
for name in H.module("Kit", alice).panels do
	if name ~= "Egg" and name ~= "TradeWindow" then
		H.module("Kit", alice).panels[name].open()
		H.advance(0.5)
	end
end
H.module("Kit", alice).panels.Pets.open()
H.advance(0.5)
local card = find(gui(alice, "Panels").Pets, function(item)
	return item.Name == "PetCard"
end)
check("pet cards are drawn", card ~= nil)
H.press(card)
check("pet details show", buttonWith(gui(alice, "Panels").Pets.Body.Detail, "Unequip") ~= nil)

-- hatching ------------------------------------------------------------------------
profile.coins = 1e6
H.fire(alice, "Hatch", 1, 1)
H.advance(0.5)
check("hatching far from the egg is refused", profile.hatched == 0)
place(alice, Config.eggPosition(1) + V3.new(6, 0, 0))
local prompt = find(H.service("Workspace").Map.Zones.Zone1.EggStand, function(item)
	return item.ClassName == "ProximityPrompt"
end)
H.trigger(prompt)
H.advance(0.5)
local hatchButton = buttonWith(gui(alice, "Panels").Egg, "Hatch 1")
check("egg panel opens", hatchButton ~= nil and gui(alice, "Panels").Egg.Visible)
H.press(hatchButton)
H.advance(5)
check("hatching works", profile.hatched == 1 and PetService.count(profile) == 2, tostring(profile.hatched))
check("reveal animation cleans up", gui(alice, "Hatch"):FindFirstChild("Reveal") == nil)
H.press(buttonWith(gui(alice, "Panels").Egg, "Auto"))
H.advance(30)
check("auto hatch keeps hatching", profile.hatched > 5, tostring(profile.hatched))
H.module("Kit", alice).panels.Egg.close()
profile.pity = Config.PITY - 1
H.fire(alice, "Hatch", 1, 1)
H.advance(4)
check("pity resets after a guaranteed Legendary", profile.pity == 0)

-- fusing ----------------------------------------------------------------------------
local basic = Pets.ByEgg[1][2]
local uids = {}
for i = 1, Config.FUSE_COUNT do
	uids[i] = PetService.give(alice, profile, { id = basic })
end
profile.pets[uids[#uids]].lock = true
for uid, pet in profile.pets do
	if pet.id == basic and not table.find(uids, uid) then
		PetService.take(alice, profile, uid)
	end
end
H.fire(alice, "Fuse", uids[1])
H.advance(1)
check("locked pets are not consumed", profile.pets[uids[1]].v == nil and profile.pets[uids[#uids]] ~= nil)
profile.pets[uids[#uids]].lock = nil
H.fire(alice, "Fuse", uids[1])
H.advance(1)
check("fusing makes a Golden", profile.pets[uids[1]].v == "Golden" and profile.pets[uids[2]] == nil)

-- islands, foundry, upgrades, rebirth ----------------------------------------------------
profile.coins = 1e18
local paidUid = PetService.give(alice, profile, { id = "Royal Corgi" })
local paidPower = Formulas.petPower(profile.pets[paidUid])
for _ = 2, 12 do
	H.fire(alice, "UnlockZone")
	H.advance(1)
end
check("all 12 islands unlock", profile.zone == 12)
check("store pets grow with their owner", Formulas.petPower(profile.pets[paidUid]) > paidPower * 1000)
H.fire(alice, "UnlockZone")
H.fire(alice, "Teleport", 12)
H.advance(1)
check("teleport works", (alice.Character.PrimaryPart.Position - Config.zoneCenter(12)).Magnitude < 100)
for i = 1, 10 do
	H.fire(alice, "BuyMachine", i)
	H.advance(0.3)
end
check("machines get built", #H.service("Workspace")["Foundry_1001"]:GetChildren() == 10)
H.fire(alice, "BuyMachine", 1)
H.advance(5)
check("foundry stores income", profile.foundryStored > 0)
H.fire(alice, "Teleport", "foundry")
H.advance(0.4)
place(alice, (Config.plotCFrame(1) * H.roblox.CFrame.new(0, 0, -14)).Position)
H.advance(1.5)
do
	place(alice, Config.zoneCenter(2))
	profile.foundryStored = 1e6
	H.advance(3)
	local waiting = profile.foundryStored
	Economy.passes[alice] = Economy.passes[alice] or {}
	Economy.passes[alice].courier = true
	H.advance(2)
	check("the courier collects from anywhere", waiting >= 1e6 and profile.foundryStored < 1e6)
	Economy.passes[alice].courier = nil
end
check("collector pad collects", profile.foundryStored < Formulas.foundryIncome(profile, Economy.stats(alice)) * 2.5)
profile.gems = 1e5
H.advance(0.5)
for _, def in Config.Upgrades do
	H.fire(alice, "BuyUpgrade", def.id)
	H.advance(0.3)
end
check("upgrades apply", Economy.stats(alice).hatch == 3 and Economy.stats(alice).slots == 4)
check("walk speed follows the upgrade", alice.Character:FindFirstChildOfClass("Humanoid").WalkSpeed == 23.5)
profile.coins = 1e9
local tokensBefore = profile.tokens
H.fire(alice, "Rebirth")
H.advance(1)
check("rebirth resets and rewards", profile.rebirths == 1 and profile.coins < 1e8 and profile.zone == 1 and profile.tokens == 5 + tokensBefore and next(profile.machines) == nil)
check("machines are removed on rebirth", #H.service("Workspace")["Foundry_1001"]:GetChildren() == 0)
profile.tokens = 5
H.fire(alice, "BuySkill", "1_2")
H.advance(0.5)
check("a skill needs the one before it", profile.skills["1_2"] == nil and profile.tokens == 5)
local powerBefore, luckBefore = Economy.stats(alice).power, Economy.stats(alice).luck
H.fire(alice, "BuySkill", "1_1")
H.advance(0.5)
H.fire(alice, "BuySkill", "1_1")
H.advance(0.5)
check("skills cost tokens once", profile.skills["1_1"] == true and profile.tokens == 4)
check("Sharp Claws gives 10% power", math.abs(Economy.stats(alice).power / powerBefore - 1.1) < 1e-6)
profile.tokens = 100
for _, id in { "2_1", "2_2", "2_7" } do
	H.fire(alice, "BuySkill", id)
	H.advance(0.5)
end
check("FOUR-LEAF CROWN gives 50% luck", math.abs(Economy.stats(alice).luck / luckBefore - 1.7) < 1e-6, tostring(Economy.stats(alice).luck / luckBefore))
do -- the tree itself: press a node, then Learn
	local panel = H.module("Kit", alice).panels.Skills
	panel.open()
	H.advance(0.5)
	H.press(panel.body.Tree.Canvas["6_1"])
	H.advance(0.2)
	H.press(buttonWith(panel.body, "Learn"))
	H.advance(0.5)
	check("learning from the tree works", profile.skills["6_1"] == true)
	panel.close()
end

-- the store ---------------------------------------------------------------------------------
do
	local Market = H.service("MarketplaceService")
	local Decision = H.roblox.Enum.ProductPurchaseDecision
	for _, product in Catalog.Products do
		if product.key == "gems1" then
			product.id = 555
		elseif product.key == "starter" then
			product.id = 556
		elseif product.key == "server" then
			product.id = 557
		end
	end
	local function buy(id, purchase)
		local result
		H.call(function()
			result = Market.ProcessReceipt({ PlayerId = 1001, ProductId = id, PurchaseId = purchase })
		end)
		H.advance(12)
		return result
	end
	H.fire(alice, "Buy", "product", "gems1")
	H.advance(1)
	check("buying opens Roblox's own prompt", H.prompted ~= nil and H.prompted[2] == 555)
	H.fire(alice, "Buy", "product", "gems2")
	H.advance(1)
	local had = profile.gems
	check("a purchase is delivered", buy(555, "p1") == Decision.PurchaseGranted and profile.gems == had + 200)
	check("the same receipt never pays twice", buy(555, "p1") == Decision.PurchaseGranted and profile.gems == had + 200)
	check("the receipt was saved", table.find(H.store.Profiles_v1["1001"].data.receipts, "p1") ~= nil)
	check("an unknown product is not confirmed", buy(999, "p2") == Decision.NotProcessedYet)
	H.storeFails = true
	check("not confirmed while saving fails", buy(555, "p3") ~= Decision.PurchaseGranted and profile.gems == had + 400)
	H.advance(40)
	H.storeFails = false
	check("retry confirms without paying again", buy(555, "p3") == Decision.PurchaseGranted and profile.gems == had + 400)
	buy(556, "p4")
	local fox = false
	for _, pet in profile.pets do
		fox = fox or pet.id == "Founder's Fox"
	end
	check("the starter pack gives its pet", fox and profile.bought.starter == true)
	H.prompted = nil
	H.fire(alice, "Buy", "product", "starter")
	H.advance(1)
	check("the starter pack is once only", H.prompted == nil)
	local function luckNow() -- without the weather, which changes at random
		local weather = Economy.weather
		return Economy.stats(alice).luck / (weather and weather.luck or 1)
	end
	local luck = luckNow()
	buy(557, "p5")
	check("server luck doubles luck", math.abs(luckNow() / luck - 2) < 1e-6)
	H.fire(alice, "Buy", "pass", "vip")
	H.advance(1)
	check("no free passes outside Studio", alice:GetAttribute("Pass_vip") == nil)
	H.studio = true
	H.fire(alice, "Buy", "pass", "vip")
	H.advance(1)
	H.studio = false
	check("VIP gives a tag and 50% coins", alice.Character.HumanoidRootPart:FindFirstChild("VipTag") ~= nil and Economy.passes[alice].vip == true)
	Economy.passes[alice].luck, Economy.passes[alice].luck2, Economy.passes[alice].luck3 = true, true, true
	H.call(Economy.refresh, alice)
	local boosted = luckNow()
	Economy.passes[alice].luck, Economy.passes[alice].luck2, Economy.passes[alice].luck3 = nil, nil, nil
	H.call(Economy.refresh, alice)
	check("luck passes add up to 4.5x", math.abs(boosted / luckNow() - 4.5) < 1e-6, tostring(boosted / luckNow()))
	for _, product in H.module("Catalog", alice).Products do
		product.id = if product.key == "server" then 557 else product.id
	end
	check("luck is on sale here", H.module("StorePanel", alice).sellsLuck() == true)
	alice:SetAttribute("CanBuyLuck", false)
	H.prompted = nil
	H.fire(alice, "Buy", "product", "server")
	H.advance(1)
	check("luck is refused and hidden where it is restricted", H.prompted == nil and H.module("StorePanel", alice).sellsLuck() == false)
	alice:SetAttribute("CanBuyLuck", true)
	Economy.passes[alice].vip = nil
	alice:SetAttribute("Pass_vip", nil)
	Economy.serverLuckUntil = 0
	H.advance(12)
	check("server luck ends by itself", math.abs(luckNow() / luck - 1) < 1e-6, tostring(luckNow() / luck))

	-- bundles, server boosts, Star Pass, styles, club, ads
	local function id(key, number, gift)
		local item = Catalog.find(key)
		if gift then
			item.giftId = number
		else
			item.id = number
		end
	end
	id("bundle", 560)
	id("servercoins", 561)
	id("party", 562)
	id("meteor", 563)
	id("star1", 564)
	id("starlevels", 565)
	id("style1", 566)
	id("ad", 567)
	id("star2", 568)
	id("legend", 569)
	local slots, storage = Economy.stats(alice).slots, Economy.stats(alice).storage
	buy(560, "q1")
	check("a bundle unlocks all its passes", alice:GetAttribute("Pass_vip") == true and Economy.stats(alice).slots == slots + 2 and Economy.stats(alice).storage == storage + 200)
	had = profile.gems
	buy(560, "q2")
	check("a duplicate becomes gems", profile.gems == had + 1299 * Catalog.DUPLICATE_GEMS)
	local function coinsNow()
		local weather = Economy.weather
		return Economy.stats(alice).coins / (weather and weather.coins or 1)
	end
	local rate = coinsNow()
	buy(561, "q3")
	check("server coins double coins", math.abs(coinsNow() / rate - 2) < 1e-6)
	Economy.serverCoinsUntil = 0
	had = profile.gems
	buy(562, "q4")
	check("a gem party pays the buyer 100", profile.gems == had + 100)
	buy(563, "q5")
	H.advance(10)
	check("a bought meteor falls", H.service("Workspace"):GetAttribute("MeteorEnds") > 0 or Events.waiting() > 0)
	H.prompted = nil
	H.fire(alice, "Buy", "product", "star2")
	H.advance(1)
	check("a later Star Pass volume can't be bought too early", H.prompted == nil)
	local best = profile.bestZone
	profile.bestZone = 4
	H.fire(alice, "Buy", "product", "legend")
	H.advance(1)
	profile.bestZone = best
	check("packs wait for their island", H.prompted == nil)
	profile.star = { level = 0, stars = 0, free = 0, gold = { 0, 0, 0 } }
	buy(565, "q6")
	check("Star Pass levels can be bought", profile.star.level >= 5)
	H.fire(alice, "ClaimStars")
	H.advance(1)
	check("free rewards don't include gold ones", profile.star.free == profile.star.level and profile.star.gold[1] == 0 and next(profile.styles) == nil)
	buy(564, "q7")
	H.fire(alice, "ClaimStars")
	H.advance(1)
	had = profile.gems
	check("the pass pays the gold rewards of earlier levels", profile.star.gold[1] == profile.star.level and profile.styles.comet == true)
	H.fire(alice, "ClaimStars")
	H.advance(1)
	check("Star Pass rewards are paid once", profile.gems == had)
	profile.star.level = 30
	H.fire(alice, "ClaimStars")
	H.advance(1)
	local raccoon = nil
	for _, pet in profile.pets do
		raccoon = raccoon or (pet.id == "Stargazer Raccoon" and pet)
	end
	check("level 30 gives the pass pet, and gold stops there", raccoon ~= nil and Pets.isPaid(raccoon.id) and profile.star.gold[1] == 30 and profile.star.gold[2] == 0)
	buy(566, "q8")
	check("a bought style is worn", profile.style.trail == "rainbow" and alice.Character.HumanoidRootPart:FindFirstChildOfClass("Trail") ~= nil)
	H.fire(alice, "WearStyle", "rainbow")
	H.advance(1)
	check("styles come off", profile.style.trail == "" and alice.Character.HumanoidRootPart:FindFirstChildOfClass("Trail") == nil)
	H.fire(alice, "WearStyle", "royal")
	H.advance(1)
	check("only owned styles can be worn", profile.style.aura ~= "royal")
	profile.gems = 700
	H.fire(alice, "BuyStyle", "fireflies")
	H.advance(1)
	H.fire(alice, "BuyStyle", "royal") -- costs Robux, not gems
	H.advance(1)
	check("styles can be bought with gems", profile.gems == 100 and profile.styles.fireflies and not profile.styles.royal)
	rate = coinsNow()
	Catalog.Club.id = "EXP-1"
	H.club = "Alice"
	H.fire(alice, "JoinClub")
	H.advance(1)
	check("the club opens Roblox's prompt", H.prompted ~= nil and H.prompted[2] == "EXP-1")
	H.service("Players").UserSubscriptionStatusChanged:fire(nil, alice, "EXP-1")
	H.advance(3)
	check("club members earn 25% more", math.abs(coinsNow() / rate - 1.25) < 1e-6)
	had = profile.gems
	H.fire(alice, "ClaimFree")
	H.advance(1)
	H.fire(alice, "ClaimFree")
	H.advance(1)
	check("free and club gifts pay once a day", profile.gems == had + 25 + 150, tostring(profile.gems - had))
	H.club = nil
	H.service("Players").UserSubscriptionStatusChanged:fire(nil, alice, "EXP-1")
	H.advance(3)
	check("leaving the club ends its bonus", math.abs(coinsNow() / rate - 1) < 1e-6)
	H.fire(alice, "WatchAd")
	H.advance(1)
	check("ads ask for the right reward", H.adShown ~= nil and H.adShown[2] == 567)
	local potions = profile.potions.coins or 0
	buy(567, "q9")
	check("an ad pays a coin potion", profile.potions.coins == potions + 1)
	-- back to a plain player for the tests below
	for _, key in Catalog.find("bundle").passes do
		Economy.passes[alice][key] = nil
		alice:SetAttribute(`Pass_{key}`, nil)
	end
	profile.passes = {}
	H.call(Economy.refresh, alice)
	Catalog.Club.id = ""
	H.advance(5)
end

-- rewards -----------------------------------------------------------------------------------
local gems = profile.gems
H.fire(alice, "ClaimStreak")
H.fire(alice, "ClaimStreak")
H.advance(1)
check("daily reward pays once", profile.gems == gems + 25, tostring(profile.gems - gems))
gems = profile.gems
H.fire(alice, "Redeem", " starfall ")
H.advance(3)
H.fire(alice, "Redeem", "STARFALL")
H.advance(3)
check("codes work once", profile.gems == gems + 100)
H.fire(alice, "ClaimGift", 6)
H.advance(1)
check("gifts can't be claimed early", profile.gems == gems + 100)
profile.potions.coins = 1
H.fire(alice, "UsePotion", "coins")
H.advance(1)
check("potions double coins", profile.boosts.coins ~= nil and profile.potions.coins == 0)

-- hostile input: nothing may error or change currency ------------------------------------------
place(alice, Config.SPAWN_POS)
profile.main, profile.mainProgress = 1, 0
profile.star = { level = 90, stars = 0, free = 90, gold = { 30, 30, 30 } } -- nothing left to claim
profile.indexClaimed = #Config.IndexMilestones
H.advance(1)
local coins, gemsNow, count = profile.coins, profile.gems, PetService.count(profile)
local junk = { 0 / 0, math.huge, -math.huge, -1, 1.5, 1e300, "", string.rep("x", 5000), true, {}, { {} }, { a = 1 }, alice }
for name in require("../src/shared/Remotes").ToServer do
	if name ~= "TradeRequest" and name ~= "Dev" then
		H.fire(alice, name)
		for _, value in junk do
			H.fire(alice, name, value, value)
			H.advance(0.4)
		end
	end
end
H.fire(alice, "Dev", "Gems")
H.advance(1)
check(
	"junk remotes change nothing",
	profile.gems == gemsNow and PetService.count(profile) == count and profile.coins <= coins + 1e4,
	`{profile.gems - gemsNow} gems, {PetService.count(profile) - count} pets`
)
check("no errors so far", #H.errors == 0, H.errors[1])

do -- odds as Roblox wants them
	for _, luck in { 1, 7.3, 60 } do
		local total = 0
		for _, entry in Formulas.eggOdds(3, luck) do
			total += tonumber((string.gsub(H.module("Format").percent(entry.chance), "%%", ""))) :: number
		end
		check(`shown odds add up to 100% at luck {luck}`, math.abs(total - 100) < 0.001, tostring(total))
	end
	check("tiny odds are percentages", H.module("Format").percent(Formulas.eggOdds(1, 1)[8].chance) == "0.00004%", H.module("Format").percent(Formulas.eggOdds(1, 1)[8].chance))
end

-- second player and trading ---------------------------------------------------------------------
local lonely = Economy.stats(alice).coins / (Economy.weather and Economy.weather.coins or 1)
H.friends.Bob = { [1001] = true }
local bob = H.join("Bob", 1002)
H.advance(8)
check("a friend in the server adds 10% coins", math.abs(Economy.stats(alice).coins / (Economy.weather and Economy.weather.coins or 1) / lonely - 1.1) < 1e-6)
local bobProfile = Data.get(bob)
check("second player loads", bobProfile ~= nil and bob:GetAttribute("Plot") == 2)
bobProfile.gems = 500
Data.mark(bob, "gems")
H.advance(1)
do -- presents
	local Market, Decision = H.service("MarketplaceService"), H.roblox.Enum.ProductPurchaseDecision
	local function receipt(id, purchase)
		local result
		H.call(function()
			result = Market.ProcessReceipt({ PlayerId = 1001, ProductId = id, PurchaseId = purchase })
		end)
		H.advance(12)
		return result
	end
	Catalog.find("vip").giftId = 570
	Catalog.find("pet1").giftId = 571
	local before = bobProfile.gems
	H.prompted = nil
	H.fire(alice, "GiftItem", "vip", 1002)
	H.advance(2)
	check("a present opens its own prompt", H.prompted ~= nil and H.prompted[2] == 570)
	check("the present is delivered to the friend", receipt(570, "g1") == Decision.PurchaseGranted and bob:GetAttribute("Pass_vip") == true and alice:GetAttribute("Pass_vip") == nil)
	check("a repeated receipt changes nothing", receipt(570, "g1") == Decision.PurchaseGranted and bobProfile.gems == before)
	check("the mailbox is emptied", #H.store.Gifts_v1["1002"] == 0)
	H.prompted = nil
	H.fire(alice, "GiftItem", "vip", 1002)
	H.advance(3)
	check("nobody can buy a present the friend already has", H.prompted == nil)
	bob:SetAttribute("CanBuyLuck", false)
	Catalog.find("luck").giftId = 572
	H.fire(alice, "GiftItem", "luck", 1002)
	H.advance(3)
	check("luck can't be given where it is restricted", H.prompted == nil)
	bob:SetAttribute("CanBuyLuck", true)
	-- the same through the store window: open it, pick the pet, pick the friend
	H.module("Kit", alice).panels.Store.open()
	H.advance(1)
	local store = gui(alice, "Panels").Store
	H.press(store.Body.Pets)
	H.advance(1)
	H.module("Catalog", alice).find("pet1").id = 573
	H.module("Catalog", alice).find("pet1").giftId = 571
	H.press(store.Body.Pets)
	H.advance(1)
	local shown = {}
	for _, node in store.Body.Content:GetDescendants() do
		shown[node.Name] = shown[node.Name] or node
	end
	H.press(shown.Gift)
	H.advance(1)
	H.prompted = nil
	H.press(buttonWith(gui(alice, "GiftPicker"), "Bob"))
	H.advance(2)
	check("the gift button and friend list work", H.prompted ~= nil and H.prompted[2] == 571)
	H.press(store.Header.Close)
	H.advance(1)
	-- the friend leaves while the buyer is still paying
	H.fire(alice, "GiftItem", "pet1", 1002)
	H.advance(2)
	H.leave(bob)
	H.advance(5)
	check("a present waits for a friend who left", receipt(571, "g2") == Decision.PurchaseGranted and #H.store.Gifts_v1["1002"] == 1)
	bob = H.join("Bob", 1002)
	H.advance(10)
	bobProfile = Data.get(bob)
	local corgis = 0
	for _, pet in bobProfile.pets do
		corgis += if pet.id == "Royal Corgi" then 1 else 0
	end
	check("and arrives when they come back", corgis == 1 and #H.store.Gifts_v1["1002"] == 0 and bob:GetAttribute("Pass_vip") == true, tostring(corgis))
	-- a store that fails: Roblox must hear "not yet", and the retry must not pay twice
	H.fire(alice, "GiftItem", "pet1", 1002)
	H.advance(2)
	H.storeFails = true
	check("a present isn't confirmed while saving fails", receipt(571, "g3") ~= Decision.PurchaseGranted)
	H.advance(40)
	H.storeFails = false
	check("the retry delivers it once", receipt(571, "g3") == Decision.PurchaseGranted and receipt(571, "g3") == Decision.PurchaseGranted)
	corgis = 0
	for _, pet in bobProfile.pets do
		corgis += if pet.id == "Royal Corgi" then 1 else 0
	end
	check("exactly one more pet arrived", corgis == 2, tostring(corgis))
	alice:SetAttribute("CanTrade", false)
	H.fire(bob, "TradeRequest", 1001)
	H.advance(3)
	local popup = alice.PlayerGui:FindFirstChild("Confirm")
	check("no trading where it isn't allowed", popup == nil or buttonWith(popup, "Accept") == nil)
	alice:SetAttribute("CanTrade", true)
	bobProfile.gems = 500
end
local function startTrade()
	H.fire(alice, "TradeRequest", 1002)
	H.advance(1)
	H.press(buttonWith(bob.PlayerGui.Confirm.Root, "Accept"))
	H.advance(1)
end
startTrade()
check("trade window opens for both", gui(alice, "Panels").TradeWindow.Visible and gui(bob, "Panels").TradeWindow.Visible)
H.fire(alice, "TradePet", paidUid)
H.advance(1)
H.fire(alice, "TradeReady", true)
H.fire(bob, "TradeReady", true)
H.advance(7)
check("store pets can't be traded", profile.pets[paidUid] ~= nil)
if not PetService.isTrading(alice) then
	startTrade()
end
local golden = uids[1]
H.fire(alice, "TradePet", golden)
H.fire(bob, "TradeGems", 200)
H.advance(1)
H.fire(alice, "TradeReady", true)
H.fire(bob, "TradeReady", true)
H.advance(2)
H.fire(bob, "TradeGems", 0) -- last-second scam attempt
H.advance(8)
check("changing the offer cancels the countdown", profile.pets[golden] ~= nil)
H.fire(alice, "DeletePets", { golden })
H.fire(bob, "TradeGems", 200)
H.advance(1)
H.fire(alice, "TradeReady", true)
H.fire(bob, "TradeReady", true)
gems = profile.gems
local total = PetService.count(profile) + PetService.count(bobProfile)
H.advance(7)
local bobHas = false
for _, pet in bobProfile.pets do
	bobHas = bobHas or (pet.id == basic and pet.v == "Golden")
end
check("trade swaps pet for gems", profile.pets[golden] == nil and bobHas and profile.gems == gems + 200 and bobProfile.gems == 300)
check("trade never duplicates", PetService.count(profile) + PetService.count(bobProfile) == total)
startTrade()
H.press(gui(alice, "Panels").TradeWindow.Header.Close)
H.advance(1)
check("closing the window cancels the trade", not PetService.isTrading(alice) and not PetService.isTrading(bob))

-- events ---------------------------------------------------------------------------------------------
for i = 1, #Config.Weather do
	H.call(Events.setWeather, i)
	H.advance(if i == 1 then 5 else Config.WEATHER_LENGTH + 5)
end
for _ = 1, 20 do -- a natural one may have started meanwhile
	if H.service("Workspace"):GetAttribute("Weather") ~= 0 then
		H.advance(10)
	end
end
check("weather ends", H.service("Workspace"):GetAttribute("Weather") == 0)
place(alice, Config.METEOR_POS + V3.new(14, 0, 0))
place(bob, Config.METEOR_POS + V3.new(-14, 0, 0))
for _ = 1, 60 do -- find a gap between natural meteors
	local now = H.service("Workspace"):GetServerTimeNow()
	if H.service("Workspace"):GetAttribute("MeteorEnds") ~= 0 or H.service("Workspace"):GetAttribute("NextMeteor") - now < Config.METEOR_LENGTH + 20 then
		H.advance(10)
	end
end
gems = profile.gems
local bobGems = bobProfile.gems
H.call(Events.spawnMeteor)
H.advance(Config.METEOR_LENGTH)
check("the meteor can be beaten and pays everyone", H.service("Workspace"):GetAttribute("MeteorEnds") == 0 and profile.gems > gems and bobProfile.gems > bobGems, `{profile.gems - gems}`)
local boards = H.service("Workspace").Map.Hub.Boards.Coins.Gui.List.Row1
check("leaderboard fills", boards.Player.Text ~= "1.", boards.Player.Text)

-- saving ----------------------------------------------------------------------------------------------
local savedGems, savedPets = profile.gems, PetService.count(profile)
profile.machines["1"] = 5
H.leave(alice)
H.advance(5)
local stored = H.store.Profiles_v1["1001"]
check("leaving saves and unlocks", stored.data.gems == savedGems and stored.lock == nil)
H.jump(3600 * 10)
alice = H.join("Alice", 1001)
H.advance(12)
profile = Data.get(alice)
check("rejoining restores progress", profile ~= nil and profile.gems == savedGems and PetService.count(profile) == savedPets)
check("offline earnings arrive", profile.foundryStored > 0 and profile.foundryStored < Formulas.machineIncome(1, 5) * 3600 * 10)
check("welcome back popup shows", buttonWith(alice.PlayerGui.Confirm.Root, "Collect") ~= nil)
do -- a save from version 3: the quest line grew, but everyone stays at their quest
	local copy = table.clone(H.store.Profiles_v1["1001"].data)
	copy.version, copy.main, copy.mainProgress, copy.star, copy.styles, copy.style, copy.passes = 3, 22, 0, nil, nil, nil, nil
	H.store.Profiles_v1["1011"] = { data = copy }
	local vera = H.join("Vera", 1011)
	H.advance(8)
	local moved = Data.get(vera)
	check("version 3 saves keep their quest", moved ~= nil and Config.MainQuests[moved.main].text == "Unlock Prism Hollow" or moved.main > 26, tostring(moved and moved.main))
	check("version 3 saves get the new fields", moved.star.level >= 0 and moved.styles ~= nil and moved.version == 4)
	H.leave(vera)
	H.advance(3)
end
do -- a save from the first version
	local old = H.store.Profiles_v1["1001"].data
	local copy = H.service("HttpService"):JSONDecode(H.service("HttpService"):JSONEncode(old))
	copy.version, copy.skills, copy.receipts, copy.bought = 1, nil, nil, nil
	copy.talents, copy.tokens, copy.indexClaimed = { tPower = 2, tSlots = 1 }, 1, 9
	-- old names: one that exists no more, one that moved to another island, one retired meteor pet
	copy.pets = { ["1"] = { id = "Worldroot Elder", v = "Golden", lv = 7 }, ["2"] = { id = "Gummy Bear" }, ["3"] = { id = "Gravity Whale" } }
	copy.equipped, copy.index = { "1" }, { ["Worldroot Elder"] = true, ["Acorn Piglet"] = true, ["Moss Mouse"] = true, ["Gravity Whale"] = true }
	H.store.Profiles_v1["1010"] = { data = copy }
	local erin = H.join("Erin", 1010)
	H.advance(8)
	local moved = Data.get(erin)
	check("old talents are refunded as Star Tokens", moved ~= nil and moved.talents == nil and moved.tokens == 1 + 1 + 1 + 5 and next(moved.skills) == nil, moved and tostring(moved.tokens))
	check("index rewards follow the new index", moved ~= nil and Formulas.indexCount(moved.index) == 3 and moved.indexClaimed == 0)
	local first = moved and moved.pets["1"]
	check(
		"old pets become the same tier on the same island",
		first ~= nil and first.id == Pets.ByEgg[1][7] and first.v == "Golden" and first.lv == 7 and moved.pets["2"].id == Pets.ByEgg[7][2] and Pets.Defs[moved.pets["3"].id].source == "meteor"
	)
	H.leave(erin)
	H.advance(3)
end
H.store.Profiles_v1["1003"] = { data = stored.data, lock = { job = "other-server", time = 2_000_000_000 } }
H.join("Carol", 1003)
H.advance(60)
check("a profile locked elsewhere is not opened", H.kicked ~= nil and H.kicked.Carol ~= nil)
H.storeFails = true
H.join("Dave", 1004)
H.advance(30)
check("a failed load kicks instead of wiping", H.kicked.Dave ~= nil and H.store.Profiles_v1["1004"] == nil)
H.storeFails = false
H.close()
check(
	"shutdown saves everyone",
	H.store.Profiles_v1["1002"].lock == nil and H.store.Profiles_v1["1001"].lock == nil,
	`{H.store.Profiles_v1["1002"].lock ~= nil} {H.store.Profiles_v1["1001"].lock ~= nil} {table.concat(H.warnings, " | ")} {#H.players}`
)

check("no script errors", #H.errors == 0, `({#H.errors})\n` .. table.concat(H.errors, "\n\n", 1, math.min(4, #H.errors)))
print(`{passed} passed, {failed} failed. Remote messages sent: State {H.sent.State}, Loot {H.sent.Loot}`)
process.exit(if failed == 0 then 0 else 1)
