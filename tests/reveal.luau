-- The scenes for rare pulls: every tier plays to its end, the rarer the longer, a tap skips them, nothing is left behind, and
-- they work without pictures. Run with: lune run tests/reveal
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
H.studio = true
H.build("StarfallIsles.rbxl")
H.images = true
H.startServer()
H.advance(2)
local alice = H.join("Alice", 1)
H.advance(6)
local Reveal, Kit, State, Art = H.module("Reveal", alice), H.module("Kit", alice), H.module("State", alice), H.module("Art", alice)
local Pets = H.module("Pets")
local make = Kit.make
local base = make("Frame", { Name = "Root" }, make("ScreenGui", { Name = "Test" }, alice.PlayerGui))

-- how long a scene lasts, looking at it all the time
local function play(pet, look)
	local over, time = false, 0
	H.callAs(alice, function()
		Reveal.play(base, pet)
		over = true
	end)
	while not over and time < 40 do
		H.advance(0.1, 10)
		time += 0.1
		if look and base:FindFirstChild("Scene") then
			look(base.Scene, time)
		end
	end
	return time, over
end

local names = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret", "Divine" }
local before = 0
for tier = 5, 8 do
	local words, shown = {}, nil
	local time, over = play({ id = Pets.ByIsland[tier][tier], new = true }, function(scene)
		local stage = scene:FindFirstChild("Stage")
		local word = stage and stage:FindFirstChild("Word")
		if word then
			words[word.Text] = true
		end
		local plate = stage and stage:FindFirstChild("Plate")
		if plate then
			shown = { plate.Rarity.Text, stage.PetName.Text, stage.Odds.Text, stage.Pet:FindFirstChildOfClass("Model") ~= nil }
		end
	end)
	local count = 0
	for _ in words do
		count += 1
	end
	check(`{names[tier]}: plays to the end`, over)
	check(`{names[tier]}: climbs through every tier from Rare on`, count == tier - 2, count)
	check(`{names[tier]}: shows the pet, its name and its odds`, shown and shown[1] == string.upper(names[tier]) and shown[2] ~= "" and string.find(shown[3], "1 in") ~= nil and shown[4])
	check(`{names[tier]}: longer than the tier below`, time > before + 0.5, `{time} after {before}`)
	check(`{names[tier]}: not endless`, time < 18, time)
	check(`{names[tier]}: nothing is left`, #base:GetChildren() == 0)
	before = time
end
-- the special ones
local exclusive = nil
for id, def in Pets.Defs do
	if def.rarity == "Exclusive" then
		exclusive = id
		break
	end
end
for name, pet in
	{
		Exclusive = { id = exclusive },
		Inverted = { id = Pets.ByIsland[2][2], v = "Inverted" },
		Rainbow = { id = Pets.ByIsland[2][7], v = "Rainbow" },
		Huge = { id = Pets.ByIsland[2][1], s = "Huge" },
		["Huge Inverted Divine"] = { id = Pets.ByIsland[36][8], s = "Huge", v = "Inverted", m = "Frozen" },
	}
do
	local time, over = play(pet)
	check(`{name}: plays to the end`, over and #base:GetChildren() == 0 and time < 22, time)
end
-- a tap goes to the pet, the next one closes
local taps = 0
local time = play({ id = Pets.ByIsland[3][8] }, function(scene, t)
	if t > 0.5 then
		taps += 1
		H.press(scene)
	end
end)
check("tapping skips the scene", time < 4, `{time} s, {taps} taps`)
local saw = false
play({ id = Pets.ByIsland[3][8] }, function(scene, t)
	if t > 0.5 and t < 0.65 then
		H.press(scene)
	end
	saw = saw or t < 3.5 and scene:FindFirstChild("Stage") and scene.Stage:FindFirstChild("Plate") ~= nil
end)
check("one tap still shows the pet", saw)
-- low detail and no pictures
State.profile.settings.lowDetail = true
local most = 0
local _, over = play({ id = Pets.ByIsland[4][8] }, function(scene)
	most = math.max(most, #scene:GetDescendants())
end)
check("low detail plays too, with fewer pieces", over and most < 260, most)
State.profile.settings.lowDetail = false
check("no errors with pictures", #H.errors == 0, H.errors[1])
local known = #H.errors
Art.works = false -- the interface that was built with pictures doesn't like this, so only errors from the scenes count
for tier = 5, 8 do
	local _, done = play({ id = Pets.ByIsland[tier][tier] })
	check(`{names[tier]}: works without pictures`, done and #base:GetChildren() == 0)
end
Art.works = true
for i = #H.errors, known + 1, -1 do
	if not string.find(H.errors[i], "Reveal", 1, true) then
		table.remove(H.errors, i)
	end
end
-- the pillar of light around a lucky player
local world = H.service("Workspace")
world.CurrentCamera.CFrame = alice.Character.PrimaryPart.CFrame
H.call(H.module("Net").sendAll, "RareRoll", "Alice", { id = Pets.ByIsland[1][8] }, 2.5e6)
H.advance(0.6, 10)
local pillar = world:FindFirstChild("Pillar")
check("a rare roll puts a pillar of light around the player", pillar ~= nil and pillar:FindFirstChild("Core") ~= nil)
check("with the pet and the odds over it", pillar and string.find(pillar.Core.Tag.Odds.Text, "1 in") ~= nil)
H.advance(12)
check("the pillar goes away", world:FindFirstChild("Pillar") == nil)
world.CurrentCamera.CFrame = H.roblox.CFrame.new(0, 5000, 0)
H.call(H.module("Net").sendAll, "RareRoll", "Alice", { id = Pets.ByIsland[1][8] }, 2.5e6)
H.advance(0.6, 10)
check("nobody far away pays for it", world:FindFirstChild("Pillar") == nil)
-- the test button in Studio: seven kinds of scenes, one after the other
local buttons, seen = {}, {}
for _, button in alice.PlayerGui.Dev.Root.Tools:GetChildren() do
	if button:IsA("TextButton") then
		for _, label in button:GetDescendants() do
			if label:IsA("TextLabel") and label.Text ~= "" then
				buttons[label.Text] = button
			end
		end
		if button.Text ~= "" then
			buttons[button.Text] = button
		end
	end
end
for _ = 1, 7 do
	H.press(buttons.Reveal)
	for _ = 1, 260 do
		H.advance(0.1, 10)
		local scene, plate = nil, nil
		for _, thing in alice.PlayerGui:GetDescendants() do
			if thing.Name == "Scene" then
				scene = thing
			elseif thing.Name == "Plate" and thing:FindFirstChild("Rarity") then
				plate = thing
			end
		end
		if plate then
			seen[plate.Rarity.Text] = true
		elseif not scene and next(seen) then
			break
		end
	end
end
check("the test button shows every kind of reveal", seen.LEGENDARY and seen.MYTHIC and seen.SECRET and seen.DIVINE and seen.EXCLUSIVE)
local Data = H.module("Data")
H.press(buttons.Machines)
H.advance(1)
check("and the other one builds the foundry", Data.get(alice).machines["30"] == 1)
check("no errors", #H.errors == 0, H.errors[1])
print(`{passed} passed, {failed} failed (reveal)`)
if failed > 0 then
	require("@lune/process").exit(1)
end
