-- The first minutes of a new player, step by step, always doing what the glove points at.
-- Run with: lune run tests/coach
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
H.images = true
H.startServer()
H.advance(3)
local nina = H.join("Nina", 41)
H.advance(6)
local Data, Config, Pets = H.module("Data"), H.module("Config"), H.module("Pets")
local Kit, Coach = H.module("Kit", nina), H.module("Coach", nina)
local profile = Data.get(nina)
local pointer = nina.PlayerGui.Coach.Root.Pointer
local spots = Kit.spots
local function step()
	local spot, words
	H.callAs(nina, function()
		spot, words = Coach.step()
	end)
	return spot, words
end
local function done() -- finishes the running quest without playing it
	local def = Config.MainQuests[profile.main]
	profile.mainProgress = def.goal
	Data.mark(nina, "mainProgress")
	H.advance(0.5)
end
local function claim()
	local before = profile.main
	H.press(spots.quest)
	H.advance(1)
	return profile.main == before + 1
end

local missing = {}
for _, name in { "roll", "tree", "auto", "ride", "quest", "equipBest", "machine", "Pets", "Foundry", "Islands" } do
	if not spots[name] then
		table.insert(missing, name)
	end
end
check("every spot is there", #missing == 0, table.concat(missing, " "))
local spot, words = step()
check("first it points at ROLL", spot == spots.roll and words == "Tap to roll a pet!", words)
H.advance(1)
check("the glove shows up quickly", pointer.Visible and pointer.Bubble.Words.Text == "Tap to roll a pet!")
for i = 1, 3 do
	H.press(spots.roll)
	H.advance(4)
end
check("three rolls finish the first quest", profile.rolls == 3 and profile.mainProgress >= 3, profile.rolls)
local best = 0
for _, pet in profile.pets do
	best = math.max(best, Config.Rarities[Pets.Defs[pet.id].rarity].order)
end
check("the third roll is Rare or better", best >= Config.Rarities.Rare.order, best)
check("then at the reward", step() == spots.quest and pointer.Visible and pointer.Bubble.Words.Text == "Tap for your reward!")
check("the reward can be taken", claim())
check("no glove while the world shows the way", step() == nil)
H.advance(0.5)
check("and it is gone", not pointer.Visible)
done()
claim()
check("Auto Roll is next", Config.MainQuests[profile.main].kind == "upgrade")
profile.dice = 4
Data.mark(nina, "dice")
H.advance(0.5)
spot, words = step()
check("too few dice: roll more", spot == spots.roll and string.find(words, "11 more dice", 1, true) ~= nil, words)
profile.dice = 15
Data.mark(nina, "dice")
H.advance(0.5)
check("enough: open the tree", step() == spots.tree)
H.press(spots.tree)
H.advance(1)
local page = Kit.panels.Skills.body.Tree.Canvas.Page1
check("pick the node", step() == page.auto1)
H.press(Kit.panels.Skills.body.Tree.Page2)
H.advance(0.5)
check("no glove over the star skills", step() == nil)
H.press(Kit.panels.Skills.body.Tree.Page1)
H.advance(0.5)
H.press(page.auto1)
H.advance(0.5)
spot, words = step()
check("buy it", spot == Kit.panels.Skills.body.Tree.Tip.Buy and words == "Buy it!", words)
H.press(spot)
H.advance(1)
check("Auto Roll is bought", profile.tree.auto1 == true)
Kit.panels.Skills.close()
H.advance(0.5)
check("back to the reward", step() == spots.quest and claim())
check("nothing to press while Auto Roll works", step() == nil)
profile.settings.autoRoll = false
Data.mark(nina, "settings")
H.advance(0.5)
check("Auto Roll is off: turn it on", step() == spots.auto)
done()
claim()
profile.mainProgress = 0 -- the game puts the best pets into the team by itself; as if that were switched off
Data.mark(nina, "mainProgress")
H.advance(0.5)
check("the team", step() == spots.Pets, profile.mainProgress)
H.callAs(nina, Kit.panels.Pets.open)
H.advance(0.5)
check("equip the best", step() == spots.equipBest)
H.press(spots.equipBest)
H.advance(1)
H.callAs(nina, Kit.panels.Pets.close)
done()
claim()
check("the board", step() == spots.ride)
H.advance(2)
check("later help waits a little", not pointer.Visible)
H.advance(7)
check("but comes", pointer.Visible)
done()
claim()
profile.coins = 0
Data.mark(nina, "coins")
H.advance(0.5)
check("no coins, no machine", step() == nil)
profile.coins = 1e4
Data.mark(nina, "coins")
H.advance(0.5)
check("machines", step() == spots.Foundry)
H.callAs(nina, Kit.panels.Foundry.open)
H.advance(0.5)
check("build one", step() == spots.machine)
H.callAs(nina, Kit.panels.Foundry.close)
done()
claim()
profile.coins = Config.Zones[2].cost
Data.mark(nina, "coins")
H.advance(0.5)
check("the next island", Config.MainQuests[profile.main].kind == "zone" and step() == spots.Islands)
H.callAs(nina, Kit.panels.Islands.open)
H.advance(0.5)
spot = step()
check("unlock it", spot == spots.nextIsland and spot.Parent.Name == "Island2", spot and spot.Parent.Name)
H.press(spot)
H.advance(1.5)
check("the second island is open", profile.zone == 2)
profile.main = 40
Data.mark(nina, "main")
H.advance(0.5)
check("later nobody points at anything", step() == nil)
check("no errors", #H.errors == 0, H.errors[1])
print(`{passed} passed, {failed} failed (coach)`)
if failed > 0 then
	require("@lune/process").exit(1)
end
