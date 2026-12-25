-- Board races and pet expeditions. Runs next to tests/run: `rojo build -o StarfallIsles.rbxl && lune run tests/voyage`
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

-- board races ---------------------------------------------------------------------------------
do
	local Race, Landscape, Races = H.shared("Race"), H.shared("Landscape"), H.module("Races")
	local dry, far, solid = 0, 0, {}
	local blocks = {} -- everything solid at the height of a rider, in cells of 60 studs
	for _, part in H.service("Workspace").Map.Skies:GetDescendants() do
		if part:IsA("BasePart") and part.CanCollide and part.Size.X < 90 and part.Position.Y - part.Size.Y / 2 < 8 and part.Position.Y + part.Size.Y / 2 > -3 then
			local key = `{part.Position.X // 60}_{part.Position.Z // 60}`
			blocks[key] = blocks[key] or {}
			table.insert(blocks[key], part)
		end
	end
	for _, def in Race.Courses do
		local course = Race.course(def.id)
		for i, at in course.path do
			dry += if Landscape.height(at.X, at.Z) then 1 else 0
			for k = 0, 3 do
				dry += if Landscape.height(at.X + math.sin(k * 1.57) * 10, at.Z + math.cos(k * 1.57) * 10) then 1 else 0
			end
			if i > 1 then
				far = math.max(far, (at - course.path[i - 1]).Magnitude)
			end
			for x = -1, 1 do
				for z = -1, 1 do
					for _, part in blocks[`{at.X // 60 + x}_{at.Z // 60 + z}`] or {} do
						local gap = ((part.Position - at) * V3.new(1, 0, 1)).Magnitude - math.max(part.Size.X, part.Size.Z) / 2
						if gap < 6 then
							solid[`{def.id} {part.Position}`] = true
						end
					end
				end
			end
		end
		check(`{def.name}: rings and medals make sense`, #course.rings >= 20 and course.medals[1] > course.medals[2] and course.medals[3] > course.medals[4] and #course.orbs > 8)
	end
	check("no course touches land", dry == 0 and far < 9, `{dry} {far}`)
	local count = 0
	for name in solid do
		count += 1
		if count < 4 then
			print("   in the way:", name)
		end
	end
	check("nothing solid stands in the way", count == 0, tostring(count))

	-- riding a course the way a player would: along the line, at racing speed
	local course = Race.course("1_1")
	H.fire(alice, "StartRace", "2_1")
	H.advance(0.3)
	check("the next world's courses are locked", alice:GetAttribute("Race") == nil)
	H.fire(alice, "StartRace", "1_1")
	H.advance(0.3)
	local root = alice.Character.PrimaryPart
	check("the rider waits at the line on a board", alice:GetAttribute("Race") == "1_1" and alice:GetAttribute("Riding") ~= nil and root.Anchored == true)
	check("the clock is on screen", alice.PlayerGui.Hud.Root.Feed.RacePanel.Visible == true)
	H.advance(Race.COUNT)
	local speed = alice.Character.Humanoid.WalkSpeed
	check("GO sets everyone to the same speed", root.Anchored == false and math.abs(speed - Race.speed(profile.board)) < 1e-6, tostring(speed))
	H.fire(alice, "Ride")
	H.advance(0.2)
	check("nobody steps off in the middle", alice:GetAttribute("Riding") ~= nil)
	local boosted = false
	local function ride(pace)
		local at = 1
		for _ = 1, 4000 do
			if not alice:GetAttribute("Race") then
				break
			end
			at = math.min(#course.path, at + pace * 0.1 / Race.STEP)
			local from, to = course.path[math.floor(at)], course.path[math.min(#course.path, math.floor(at) + 1)]
			place(alice, from:Lerp(to, at % 1) + V3.new(0, -0.4, 0))
			H.advance(0.1)
			boosted = boosted or alice.Character.Humanoid.WalkSpeed > speed * 1.3
		end
	end
	local gems = profile.gems
	ride(speed)
	check("rings and the finish are counted", alice:GetAttribute("Race") == nil and profile.races["1_1"] ~= nil)
	local entry = profile.races["1_1"] or { t = 0, m = 0 }
	check("the time is right", math.abs(entry.t - course.length / speed) < 1.5, `{entry.t} for {course.length / speed}`)
	check(
		"medals pay gems and star bits",
		entry.m >= 2 and profile.gems >= gems + Race.medalGems(course.def, 1) + Race.medalGems(course.def, 2) and profile.mats.bits >= 9,
		`{entry.m} {profile.gems - gems}`
	)
	check("the record is on show", H.service("Workspace"):GetAttribute("Record_1_1") ~= nil)
	local card = alice.PlayerGui.Race.Root:FindFirstChild("Result")
	check("the result shows", card ~= nil)
	check("normal speed comes back", alice.Character.Humanoid.WalkSpeed < Race.SPEED)
	gems = profile.gems
	H.press(card.Again)
	H.advance(Race.COUNT + 0.4)
	check("racing again is one press", alice:GetAttribute("Race") == "1_1" and alice.PlayerGui.Race.Root:FindFirstChild("Result") == nil)
	-- an orb beside the line gives a boost
	place(alice, course.orbs[1])
	H.advance(0.2)
	check("orbs give a boost", alice.Character.Humanoid.WalkSpeed > speed * 1.3)
	ride(200)
	check("impossible runs do not count", profile.races["1_1"].t == entry.t and profile.gems == gems)
	H.fire(alice, "StartRace", "1_1")
	H.advance(1)
	H.fire(alice, "Teleport", "hub")
	H.advance(0.5)
	check("a teleport ends the race", alice:GetAttribute("Race") == nil and alice.Character.PrimaryPart.Anchored == false)
	local panel = H.module("Kit", alice).panels.Races
	H.callAs(alice, panel.open)
	H.advance(0.5)
	check("the window shows the best time", string.find(panel.body.Cards["1_1"].Best.Text, "0:") ~= nil)
	H.press(panel.body.Cards["1_2"].Start)
	H.advance(0.5)
	check("a course starts from the window", alice:GetAttribute("Race") == "1_2" and not panel.isOpen)
	H.call(Races.stop, alice)
	for id in Race.ById do
		profile.races[id] = { t = 1, m = 3 }
	end
	profile.races["1_1"] = nil
	H.fire(alice, "StartRace", "1_1")
	H.advance(Race.COUNT + 0.4)
	ride(speed)
	H.advance(0.5)
	check("six golds give the Tidebreaker", profile.boards.tide == true)
	H.fire(alice, "Ride")
	H.advance(0.5)
end

check("no script errors", #H.errors == 0, `({#H.errors})\n` .. table.concat(H.errors, "\n\n", 1, math.min(4, #H.errors)))
print(`{passed} passed, {failed} failed (voyage)`)
process.exit(if failed == 0 then 0 else 1)
