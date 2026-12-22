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
check("profile loads", profile ~= nil)
check("starter pet is equipped", #profile.equipped == 1 and PetService.count(profile) == 1)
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
local uids = {}
for i = 1, 5 do
	uids[i] = PetService.give(alice, profile, { id = "Bark Pup" })
end
profile.pets[uids[5]].lock = true
for uid, pet in profile.pets do
	if pet.id == "Bark Pup" and not table.find(uids, uid) then
		PetService.take(alice, profile, uid)
	end
end
H.fire(alice, "Fuse", uids[1])
H.advance(1)
check("locked pets are not consumed", profile.pets[uids[1]].v == nil and profile.pets[uids[5]] ~= nil)
profile.pets[uids[5]].lock = nil
H.fire(alice, "Fuse", uids[1])
H.advance(1)
check("fusing makes a Golden", profile.pets[uids[1]].v == "Golden" and profile.pets[uids[2]] == nil)

-- islands, foundry, upgrades, rebirth ----------------------------------------------------
profile.coins = 1e12
for _ = 2, 8 do
	H.fire(alice, "UnlockZone")
	H.advance(1)
end
check("all islands unlock", profile.zone == 8)
H.fire(alice, "UnlockZone")
H.fire(alice, "Teleport", 8)
H.advance(1)
check("teleport works", (alice.Character.PrimaryPart.Position - Config.zoneCenter(8)).Magnitude < 100)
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
H.fire(alice, "Rebirth")
H.advance(1)
check("rebirth resets and rewards", profile.rebirths == 1 and profile.coins < 1e8 and profile.zone == 1 and profile.tokens == 3 and next(profile.machines) == nil)
check("machines are removed on rebirth", #H.service("Workspace")["Foundry_1001"]:GetChildren() == 0)
H.fire(alice, "BuyTalent", "tPower")
H.advance(0.5)
check("talents cost tokens", profile.talents.tPower == 1 and profile.tokens == 2)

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
H.fire(alice, "ClaimIndex")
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

-- second player and trading ---------------------------------------------------------------------
local bob = H.join("Bob", 1002)
H.advance(6)
local bobProfile = Data.get(bob)
check("second player loads", bobProfile ~= nil and bob:GetAttribute("Plot") == 2)
bobProfile.gems = 500
Data.mark(bob, "gems")
H.advance(1)
local function startTrade()
	H.fire(alice, "TradeRequest", 1002)
	H.advance(1)
	H.press(buttonWith(bob.PlayerGui.Confirm.Root, "Accept"))
	H.advance(1)
end
startTrade()
check("trade window opens for both", gui(alice, "Panels").TradeWindow.Visible and gui(bob, "Panels").TradeWindow.Visible)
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
	bobHas = bobHas or (pet.id == "Bark Pup" and pet.v == "Golden")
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
check("weather ends", H.service("Workspace"):GetAttribute("Weather") == 0)
place(alice, Config.METEOR_POS + V3.new(14, 0, 0))
place(bob, Config.METEOR_POS + V3.new(-14, 0, 0))
H.advance(Config.METEOR_LENGTH + 10) -- let any natural meteor finish first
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
