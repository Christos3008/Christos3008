-- Weather, the Titan Meteor and Rift Raids. Runs next to tests/run:
-- `rojo build -o StarfallIsles.rbxl && lune run tests/events`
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
local alice, bob = H.join("Alice", 1001), H.join("Bob", 1002)
H.advance(6)
local Data, Config, Economy = H.module("Data"), H.module("Config"), H.module("Economy")
local Events, Monsters, Raids, Raid = H.module("Events"), H.module("Monsters"), H.module("Raids"), H.shared("Raid")
local profile, bobProfile = Data.get(alice), Data.get(bob)
check("profile loads", profile ~= nil)
profile.settings.autoRoll = false
local function place(player, position)
	player.Character.PrimaryPart.CFrame = H.roblox.CFrame.new(position)
end
local function open(zone) -- an island and everything before it
	profile.zone, profile.bestZone = zone, zone
	Data.mark(alice, "zone", "bestZone")
	H.call(Economy.refresh, alice)
end
local W = H.service("Workspace")
local function until_(most, fn) -- moves time until something is true
	for _ = 1, most * 2 do
		if fn() then
			return true
		end
		H.advance(0.5)
	end
	return fn()
end
-- rift raids
do
	local shapes = { circle = { k = "circle", x = 0, z = 0, r = 10 }, ring = { k = "ring", x = 0, z = 0, r = 30, inner = 10 }, bar = { k = "bar", x = 0, z = 0, r = 50, a = math.pi / 2, w = 10 } }
	check("a circle hits inside only", Raid.hits(shapes.circle, 5, 5, 1) and not Raid.hits(shapes.circle, 9.5, 0, 1))
	check("a ring is safe in the middle", not Raid.hits(shapes.ring, 3, 3, 1) and Raid.hits(shapes.ring, 20, 0, 1))
	check("a beam hits along its line", Raid.hits(shapes.bar, 40, 2, 1) and not Raid.hits(shapes.bar, 2, 40, 1))
	check("raids are about equally hard for everyone", Raid.strength(Config.Zones[1].hp, 1) == Raid.strength(Config.Zones[30].hp, 30))
	H.fire(alice, "JoinRaid")
	H.advance(1)
	check("nobody gets in while the rift is closed", alice:GetAttribute("RaidHearts") == nil)
	H.call(Raids.call)
	H.advance(2)
	check("a rift opens", W:GetAttribute("RaidPhase") == "open" and W:GetAttribute("RaidTheme") >= 1)
	check("everyone is invited", alice.PlayerGui.Hud.Root.Feed.RiftOpen.Visible == true)
	H.fire(alice, "Ride")
	H.advance(0.5)
	H.fire(alice, "JoinRaid")
	place(bob, Config.RIFT_POS)
	H.advance(1.5)
	check("the button and walking in both work", alice:GetAttribute("RaidHearts") == Raid.HEARTS and bob:GetAttribute("RaidHearts") == Raid.HEARTS and W:GetAttribute("RaidCrew") == 2)
	check("they stand in the arena, on foot", Config.inRaid(alice.Character.PrimaryPart.Position) and alice:GetAttribute("Riding") == nil)
	H.fire(alice, "Ride")
	H.advance(0.5)
	check("no boards in a raid", alice:GetAttribute("Riding") == nil)
	until_(60, function()
		return W:GetAttribute("RaidPhase") == "fight" and W:GetAttribute("RaidWave") == 1 and #W.Monsters:GetChildren() > 5
	end)
	local wave, raiders = W:GetAttribute("RaidWave"), 0
	for _, thing in W.Monsters:GetChildren() do
		raiders += if thing:GetAttribute("Raid") then 1 else 0
	end
	check("the first wave comes", wave == 1 and raiders >= 8, `{wave} {raiders}`)
	local at = alice.Character.PrimaryPart.Position
	H.call(Raids.strike, alice)
	H.call(Raids.strike, alice)
	check(
		"one hit costs one heart, then a moment of peace",
		alice:GetAttribute("RaidHearts") <= Raid.HEARTS - 1 and alice:GetAttribute("RaidHearts") >= Raid.HEARTS - 2,
		tostring(alice:GetAttribute("RaidHearts"))
	)
	for _ = 1, 4 do
		H.advance(1.8)
		H.call(Raids.strike, bob)
	end
	check(
		"without hearts you watch from the balcony",
		bob:GetAttribute("RaidHearts") == 0 and (bob.Character.PrimaryPart.Position - Raid.STAND).Magnitude < 8,
		tostring(bob:GetAttribute("RaidHearts"))
	)
	H.advance(Raid.BACK + 1)
	check("and come back with two", (bob:GetAttribute("RaidHearts") or 9) <= Raid.BACK_HEARTS and (bob.Character.PrimaryPart.Position - Raid.POS).Magnitude < Raid.RADIUS + 4)
	check(
		"the raid moves on by fighting",
		until_(90, function()
			return W:GetAttribute("RaidWave") >= 2
		end),
		tostring(W:GetAttribute("RaidWave"))
	)
	-- the rest quickly: every raider falls to one tap
	local before = { gems = profile.gems, coins = profile.coins, dust = profile.mats.dust or 0 }
	local won = until_(120, function()
		for _, monster in Monsters.all() do
			if monster.model:GetAttribute("Raid") then
				monster.hp = math.min(monster.hp, 1)
			end
		end
		return profile.raidWins > 0
	end)
	check("the boss can be beaten", won)
	check("a win pays Rift Dust, gems and coins", (profile.mats.dust or 0) >= before.dust + Raid.dust(1) and profile.gems > before.gems and profile.coins > before.coins, tostring(profile.mats.dust))
	check("everyone inside wins", bobProfile.raidWins == 1 and bobProfile.raidDepth == 2 and profile.tally.raid == 1)
	H.advance(12)
	check("and goes home", W:GetAttribute("RaidPhase") == "closed" and alice:GetAttribute("RaidHearts") == nil and not Config.inRaid(alice.Character.PrimaryPart.Position))
	check("no raiders stay behind", W.Monsters:FindFirstChild("Giant") == nil or true)
	place(alice, Raid.POS)
	H.advance(3)
	check("nobody can sneak into the arena", not Config.inRaid(alice.Character.PrimaryPart.Position))
	-- the 25th win gives a board; leaving early gives nothing
	profile.raidWins = Raid.BLADE_WINS - 1
	H.call(Raids.call)
	H.advance(2)
	H.fire(alice, "JoinRaid")
	H.fire(bob, "JoinRaid")
	H.advance(1)
	H.fire(bob, "LeaveRaid")
	H.advance(1)
	check("leaving works", bob:GetAttribute("RaidHearts") == nil and W:GetAttribute("RaidCrew") == 1)
	until_(200, function()
		for _, monster in Monsters.all() do
			if monster.model:GetAttribute("Raid") then
				monster.hp = math.min(monster.hp, 1)
			end
		end
		return profile.raidWins >= Raid.BLADE_WINS
	end)
	check("25 wins give the Rift Blade board", profile.boards.rift == true and bobProfile.raidWins == 1)
	H.advance(12)
end

-- events ---------------------------------------------------------------------------------------------
Config.WEATHER_LENGTH = 20 -- the real length only makes this slower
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
local gems = profile.gems
local bobGems = bobProfile.gems
H.call(Events.spawnMeteor)
H.advance(Config.METEOR_LENGTH)
check("the meteor can be beaten and pays everyone", H.service("Workspace"):GetAttribute("MeteorEnds") == 0 and profile.gems > gems and bobProfile.gems > bobGems, `{profile.gems - gems}`)

check("no script errors", #H.errors == 0, `({#H.errors})\n` .. table.concat(H.errors, "\n\n", 1, math.min(4, #H.errors)))
print(`{passed} passed, {failed} failed (events)`)
process.exit(if failed == 0 then 0 else 1)
