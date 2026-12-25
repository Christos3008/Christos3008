-- Boards, fishing, lost stars, achievements and the title screen. Runs next to tests/run:
-- `rojo build -o StarfallIsles.rbxl && lune run tests/extras`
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

H.build("StarfallIsles.rbxl")
H.startServer()
H.advance(3)
local alice = H.join("Alice", 1001)
H.advance(6)
local Data, Config, Economy = H.module("Data"), H.module("Config"), H.module("Economy")
local profile = Data.get(alice)
check("profile loads", profile ~= nil)
profile.settings.autoFarm, profile.settings.autoRoll = false, false -- quiet, so sums can be checked
local function place(player, position)
	player.Character.PrimaryPart.CFrame = H.roblox.CFrame.new(position)
end
local function open(zone) -- an island and everything before it
	profile.zone, profile.bestZone = zone, zone
	Data.mark(alice, "zone", "bestZone")
	H.call(Economy.refresh, alice)
end
-- lost stars
local LostStars = H.shared("LostStars")
local high = true
for _, star in LostStars.List do
	high = high and star.position.Y >= -1 and star.position.Y < 180
end
check("180 lost stars, all above the water", LostStars.COUNT == 180 and high, tostring(LostStars.COUNT))
local gems = profile.gems
place(alice, LostStars.ById["2_1"].position)
H.advance(2)
check("stars of locked islands can't be taken", next(profile.lost) == nil)
place(alice, LostStars.ById["1_1"].position + V3.new(30, 0, 0))
H.advance(1)
H.fire(alice, "TakeStar", "1_1")
H.advance(0.5)
check("stars can't be taken from afar", next(profile.lost) == nil and #H.service("Workspace").LostStars:GetChildren() > 0)
gems = profile.gems
place(alice, LostStars.ById["1_1"].position)
H.advance(1.5)
check("walking into a lost star takes it", profile.lost["1_1"] == true and profile.gems == gems + 13, tostring(profile.gems - gems))
H.fire(alice, "TakeStar", "1_1")
H.advance(1)
check("each star pays once", profile.gems == gems + 13)
open(36)
local luck, tokens = Economy.stats(alice).luck, profile.tokens
for index, star in LostStars.List do
	if index <= 14 then
		profile.lost[star.id] = true
	end
end
local fifteenth = LostStars.List[15]
place(alice, fifteenth.position)
H.advance(2)
check("15 stars pay tokens and luck forever", profile.lost[fifteenth.id] and profile.tokens == tokens + 2 and math.abs(Economy.stats(alice).luck / luck - 1.03) < 1e-6)
for index, star in LostStars.List do
	if index <= 89 then
		profile.lost[star.id] = true
	end
end
place(alice, LostStars.List[90].position)
H.advance(2)
check("90 stars give the Crescent", profile.boards.moon == true)

-- achievements
local Awards = H.shared("Awards")
local fine = true
for _, award in Awards.List do
	fine = fine and #award.goals == 5 and #award.title > 0 and type(Awards.value(profile, award)) == "number"
	for tier = 2, 5 do
		fine = fine and award.goals[tier] > award.goals[tier - 1]
	end
end
check("every achievement has five growing goals and a title", fine)
profile.broken = 99
H.fire(alice, "ClaimAward", "monsters")
H.advance(1)
check("achievements can't be claimed early", profile.awards.monsters == nil)
profile.broken = 400_000
gems = profile.gems
for _ = 1, 7 do
	H.fire(alice, "ClaimAward", "monsters")
	H.advance(0.5)
end
check("all five tiers pay once", profile.awards.monsters == 5 and profile.gems == gems + 25 + 75 + 200 + 500 + 1200, tostring(profile.gems - gems))
check("the first title is worn and seen", profile.title == "monsters" and alice:GetAttribute("Title") == "monsters")
H.fire(alice, "WearTitle", "fish")
H.advance(0.5)
check("titles must be earned", profile.title == "monsters")
H.fire(alice, "WearTitle", "monsters")
H.advance(0.5)
check("titles come off", profile.title == "" and alice:GetAttribute("Title") == nil)

-- hover boards
local Boards = H.shared("Boards")
for _, board in Boards.List do
	local ways = (if board.gems then 1 else 0) + (if board.pearls then 1 else 0) + (if board.product then 1 else 0) + (if board.feat then 1 else 0)
	check(`board {board.name} has one way to get it and a model`, ways == (if board.id == "drift" then 0 else 1) and #Boards.build(board.id):GetChildren() >= 4)
end
local humanoid = alice.Character:FindFirstChildOfClass("Humanoid")
H.fire(alice, "PickBoard", "drift")
H.advance(0.5)
local walk, height = humanoid.WalkSpeed, humanoid.HipHeight
H.fire(alice, "Ride")
H.advance(1, 20)
check("riding is faster and hovers", math.abs(humanoid.WalkSpeed / walk - 1.7) < 1e-6 and humanoid.HipHeight == height + Boards.HOVER)
check("the board is drawn under the rider", H.service("Workspace").Rides:FindFirstChild("Board") ~= nil)
profile.gems = 600
H.fire(alice, "BuyBoard", "lily")
H.fire(alice, "BuyBoard", "lily")
H.fire(alice, "BuyBoard", "rocket") -- Robux only
H.fire(alice, "PickBoard", "rift") -- not owned
H.advance(2)
check("boards cost gems once", profile.gems == 100 and profile.boards.lily and profile.board == "lily" and not profile.boards.rocket)
check("a new board is ridden right away", alice:GetAttribute("Riding") == "lily" and math.abs(humanoid.WalkSpeed / walk - 1.76) < 1e-6)
H.fire(alice, "Ride")
H.advance(1)
check("stepping off gives the old speed back", humanoid.WalkSpeed == walk and humanoid.HipHeight == height and H.service("Workspace").Rides:FindFirstChild("Board") == nil)

-- fishing
local Fish, Fishing = H.shared("Fish"), H.module("Fishing")
local seen, twice, broken = {}, 0, 0
for _, def in Fish.List do
	twice += if seen[def.name] then 1 else 0
	seen[def.name] = true
	broken += if #Fish.build(def.name):GetChildren() < 8 then 1 else 0
end
check("104 kinds of fish, all different and buildable", Fish.COUNT == 104 and twice == 0 and broken == 0, `{Fish.COUNT} {twice} {broken}`)
local whole = true
for zone = 0, #Config.Zones do
	for tier, list in Fish.pool(Config.worldOf(math.max(1, zone)), zone) do
		whole = whole and #list > 0
	end
	if zone > 0 then
		local pond = Config.pondPosition(zone)
		whole = whole and Fish.water(pond.X, pond.Z)
	end
end
check("every water holds every tier, and every pond is wet", whole)
for rod = 1, #Fish.Rods do
	local sum = 0
	for _, chance in Fish.chances(rod) do
		sum += chance
	end
	whole = whole and math.abs(sum - 1) < 1e-9
end
check("fishing odds add up to 100% with every rod", whole)
local spot = Config.pondPosition(1)
local home = alice.Character.PrimaryPart.CFrame
alice.Character.PrimaryPart.CFrame = H.roblox.CFrame.new(spot + H.roblox.Vector3.new(-20, 3, 0))
H.advance(1)
local kinds, pearls = Fish.found(profile.fish), profile.pearls
H.fire(alice, "Cast", spot.X + 500, spot.Z)
H.fire(alice, "Cast", 0 / 0, "x")
H.advance(0.4)
check("far away or broken casts are ignored", alice:GetAttribute("Cast") == nil)
H.fire(alice, "Reel", true)
H.advance(1)
check("no fish without a cast", profile.pearls == pearls)
local Side = H.module("Fishing", alice)
H.advance(1)
H.callAs(alice, Side.cast)
H.advance(1, 20)
check("a line goes into the pond", alice:GetAttribute("Cast") ~= nil and #H.service("Workspace").FishingLines:GetChildren() == 1)
H.advance(5.6, 30) -- the bite comes, and the reeling game runs without anyone holding the button
check("a fish bites and the reeling game opens or ends", alice.PlayerGui.Fishing.Root:FindFirstChild("Reel") ~= nil or alice:GetAttribute("Cast") == nil)
H.advance(25, 10)
check("the reeling game always ends", alice:GetAttribute("Cast") == nil and alice.PlayerGui.Fishing.Root:FindFirstChild("Reel") == nil)
pearls = profile.pearls
for _ = 1, 20 do -- a bite comes after 2.4 to 5.5 seconds, and nobody reels a fish in faster than 1.2
	H.fire(alice, "Cast", spot.X, spot.Z)
	H.advance(6)
	H.fire(alice, "Reel", true)
	H.advance(2)
	if profile.pearls > pearls and Fish.found(profile.fish) > kinds then
		break
	end
end
check("landed fish pay pearls and fill the log", profile.pearls > pearls and Fish.found(profile.fish) > kinds, `{profile.pearls - pearls}`)
pearls = profile.pearls
H.fire(alice, "Cast", spot.X, spot.Z)
H.advance(1)
H.fire(alice, "Reel", true) -- before anything bit
H.advance(8)
check("reeling in early catches nothing", profile.pearls == pearls)
profile.pearls = 1000
H.fire(alice, "BuyRod")
H.advance(1)
H.fire(alice, "BuyRod")
H.advance(1)
check("rods are bought in order with pearls", profile.rod == 2 and profile.pearls == 700)
for _, def in Fish.List do
	if Fish.found(profile.fish) < 63 then
		profile.fish[def.name] = profile.fish[def.name] or { n = 1, kg = 1 }
	end
end
tokens = profile.tokens
H.call(function()
	Fishing.land(alice, profile, Fish.List[104])
end)
H.advance(1)
check("every 8 kinds pay a token, 60 the Golden Koi", profile.tokens == tokens + 1 and profile.boards.koi == true)
alice.Character.PrimaryPart.CFrame = home
H.advance(6)

-- charms: forged from what other activities give
do
	local Charms = H.shared("Charms")
	local clover = Charms.ById.clover
	profile.mats = {}
	H.fire(alice, "ForgeCharm", "clover")
	H.advance(0.5)
	check("no materials, no charm", profile.charms.clover == nil)
	profile.mats = { glass = 1000, bits = 1000, teeth = 1000, dust = 1000 }
	local luck, cost = Economy.stats(alice).luck, Charms.cost(clover, 0)
	H.fire(alice, "ForgeCharm", "clover")
	H.advance(0.5)
	check("forging costs exactly what it says", profile.charms.clover == 1 and profile.mats.glass == 1000 - cost.glass and profile.mats.bits == 1000 - cost.bits)
	check("the first charm is worn and works", profile.worn[1] == "clover" and math.abs(Economy.stats(alice).luck / luck - 1.03) < 1e-6, tostring(Economy.stats(alice).luck / luck))
	for _, id in { "fang", "whistle", "prism" } do
		H.fire(alice, "ForgeCharm", id)
	end
	H.advance(0.5)
	check("three slots at first", #profile.worn == 3 and profile.charms.prism == 1 and not table.find(profile.worn, "prism"))
	H.fire(alice, "WearCharm", "prism")
	H.fire(alice, "WearCharm", "feather") -- not forged
	H.fire(alice, "WearCharm", { "junk" })
	H.fire(alice, "ForgeCharm", 5)
	H.advance(0.5)
	check("a fourth needs a free slot", #profile.worn == 3)
	H.fire(alice, "WearCharm", "clover")
	H.fire(alice, "WearCharm", "prism")
	H.advance(0.5)
	check("charms can be swapped", table.find(profile.worn, "prism") ~= nil and math.abs(Economy.stats(alice).luck / luck - 1) < 1e-6)
	profile.charms.clover, profile.charms.fang, profile.charms.whistle = 10, 10, 5
	check("levels open more slots", Charms.slots(profile) == 4)
	H.fire(alice, "ForgeCharm", "clover")
	H.advance(0.5)
	check("ten levels at most", profile.charms.clover == 10)
	local panel = H.module("Kit", alice).panels.Charms
	H.callAs(alice, panel.open)
	H.advance(0.5)
	H.press(panel.body.Grid.whistle.Pick)
	H.press(panel.body.Side.Forge)
	H.advance(0.5)
	check("the window forges too", profile.charms.whistle == 6)
	H.callAs(alice, panel.close)
	profile.charms, profile.worn = {}, {}
	Data.mark(alice, "charms", "worn")
end

-- the title screen, as if the game had just loaded
local AKit, Intro = H.module("Kit", alice), H.module("Intro", alice)
local loader = AKit.make("ScreenGui", { Name = "Loader" }, alice.PlayerGui)
AKit.make("Frame", { Name = "Sky" }, loader)
H.callAs(alice, Intro.start)
H.advance(1)
check("the title screen hides the game's buttons", alice.PlayerGui.Hud.Enabled == false and loader:GetAttribute("ClientReady") == true)
loader:SetAttribute("Done", true)
H.advance(2)
H.press(alice.PlayerGui.Intro.Root.PlayButton)
H.advance(3)
check("PLAY starts the game", alice.PlayerGui.Hud.Enabled ~= false and alice.PlayerGui:FindFirstChild("Intro") == nil and alice.PlayerGui:FindFirstChild("Loader") == nil)

check("no script errors", #H.errors == 0, `({#H.errors})\n` .. table.concat(H.errors, "\n\n", 1, math.min(4, #H.errors)))
print(`{passed} passed, {failed} failed (extras)`)
process.exit(if failed == 0 then 0 else 1)
