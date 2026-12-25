-- The skill tree: a sound web, fair prices, buying, what the nodes do, old saves, and the window that grows with it.
-- Run with: lune run tests/tree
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
H.advance(2)
local Tree, Config, Formulas = H.module("Tree"), H.module("Config"), H.module("Formulas")

-- the web itself -----------------------------------------------------------------
local spots, loose, bent, crossing, dear, unordered = {}, {}, {}, {}, {}, {}
for _, node in Tree.List do
	local key = `{node.x},{node.y}`
	if spots[key] then
		table.insert(crossing, node.id)
	end
	spots[key] = node.id
end
for _, node in Tree.List do
	if node.id == Tree.CORE then
		continue
	end
	local before = Tree.ById[node.req]
	local at, steps = node, 0
	while at.req and steps < 300 do
		at, steps = Tree.ById[at.req], steps + 1
	end
	if at.id ~= Tree.CORE then
		table.insert(loose, node.id)
	end
	local dx, dy = node.x - before.x, node.y - before.y
	if (dx ~= 0) == (dy ~= 0) then
		table.insert(bent, node.id)
	end
	for i = 1, math.abs(dx + dy) - 1 do -- nothing stands on a link, and no two links cross
		local key = `{before.x + math.sign(dx) * i},{before.y + math.sign(dy) * i}`
		if spots[key] then
			table.insert(crossing, node.id)
		end
		spots[key] = `link to {node.id}`
	end
	local price = Tree.cost(node)
	if price ~= price or price <= 0 or price >= 1e40 or price ~= math.floor(price) then
		table.insert(dear, node.id)
	end
	if node.step > 1 and Tree.ById[`{node.line}{node.step - 1}`].cur == node.cur and price <= Tree.cost(Tree.ById[`{node.line}{node.step - 1}`]) then
		table.insert(unordered, node.id)
	end
end
check("the tree is big", #Tree.List >= 240, #Tree.List)
check("everything hangs together", #loose == 0, table.concat(loose, " "))
check("links are straight", #bent == 0, table.concat(bent, " "))
check("nothing overlaps", #crossing == 0, table.concat(crossing, " "))
check("every price is a sensible number", #dear == 0, table.concat(dear, " "))
check("prices rise along a line", #unordered == 0, table.concat(unordered, " "))

-- buying ---------------------------------------------------------------------------
local alice = H.join("Alice", 1)
H.advance(6)
local Data, Economy = H.module("Data"), H.module("Economy")
local profile = Data.get(alice)
profile.settings.autoFarm, profile.settings.autoRoll = false, false
Data.mark(alice, "settings")
H.advance(4)
local function buy(id)
	H.fire(alice, "BuyNode", id)
	H.advance(0.4)
	return profile.tree[id] == true
end
local function stats()
	return Economy.stats(alice)
end
profile.coins, profile.gems, profile.dice = 0, 0, 14
check("too expensive is refused", not buy("auto1") and profile.dice == 14)
profile.coins, profile.gems, profile.dice = 1e15, 1e7, 1e7
check("a node needs the one before it", not buy("luck1") and not buy("coins5"))
for _, junk in { "core1", "nope", "", 5, true, {} } do
	H.fire(alice, "BuyNode", junk)
end
H.advance(0.5)
check("junk buys nothing", next(profile.tree) == nil and profile.coins == 1e15)
check("auto roll can be bought with dice", buy("auto1") and profile.dice == 1e7 - 15, `{profile.dice} {profile.tree.auto1}`)
check("nothing is paid twice", (buy("auto1") or true) and profile.dice == 1e7 - 15)
local coins, before = profile.coins, stats().luck
check("luck costs coins and works", buy("luck1") and profile.coins == coins - Tree.cost(Tree.ById.luck1) and math.abs(stats().luck / before - 1.08) < 1e-6)

-- everything, one after the other, from the middle outwards
local base = stats()
local last = H.module("Quests")
for _ = 1, 40 do
	for _, node in Tree.List do
		if Tree.canBuy(profile.tree, node.id) then
			profile.coins, profile.gems, profile.dice = 1e60, 1e12, 1e12
			H.fire(alice, "BuyNode", node.id)
			H.advance(0.14)
		end
	end
	if Tree.count(profile.tree) == #Tree.List - 1 then
		break
	end
end
local all = stats()
check("the whole tree can be bought", Tree.count(profile.tree) == #Tree.List - 1, Tree.count(profile.tree))
check("rolls: faster, more pets, more dice", all.rollTime < base.rollTime / 2 and all.hatch == base.hatch + 4 and all.dice > 3.9, `{all.rollTime} {all.hatch} {all.dice}`)
check("bonus rolls come sooner", all.every.lucky == 6 and all.every.rainbow == 50 and all.every.comet == 500, `{all.every.lucky} {all.every.rainbow} {all.every.comet}`)
check("no comet rolls before they are unlocked", base.every.comet == nil and Formulas.bonusRoll(1000, base.every).id == "rainbow" and Formulas.bonusRoll(500, all.every).id == "comet")
check("team: slots, targets, storage", all.slots == base.slots + 2 and all.targets == base.targets + 2 and all.storage == base.storage + 300, `{all.slots} {all.targets} {all.storage}`)
check(
	"the rest grew too",
	all.coins > base.coins * 15 and all.power > base.power * 15 and all.foundry > base.foundry * 3.5 and all.offlineHours > base.offlineHours + 5.8 and all.raid > base.raid * 1.35,
	`{all.coins / base.coins} {all.power / base.power} {all.foundry / base.foundry} {all.offlineHours - base.offlineHours} {all.raid / base.raid}`
)

-- dice, jackpots and automatic hits
H.fire(alice, "Roll")
H.advance(1)
local dice, rolled = profile.dice, profile.hatched
H.fire(alice, "Roll")
H.advance(1)
check("every pet gives dice", profile.hatched > rolled and math.abs((profile.dice - dice) - (profile.hatched - rolled) * all.dice) < 1e-3, profile.dice - dice)
local Monsters, V = H.module("Monsters"), H.roblox.Vector3
alice.Character.PrimaryPart.CFrame = H.roblox.CFrame.new(Config.zoneCenter(1) + V.new(0, 3, 0))
profile.settings.autoFarm = true
H.advance(12)
check("monsters are beaten", profile.broken > 5, profile.broken)
local seen, paid = 0, 0
for _ = 1, 60 do
	local monster = nil
	for _, other in Monsters.all() do
		if other.zone == 1 and Config.Monsters[other.kind] then
			monster = other
		end
	end
	if monster then
		local had = profile.coins
		profile.coins = 0
		Monsters.hurt(alice, monster, 1e30)
		local one = profile.coins / (Config.Zones[1].coins * Config.Monsters[monster.kind].coins * stats().coins)
		seen = math.max(seen, one)
		paid += 1
		profile.coins = had
	end
	H.advance(0.6)
end
check("jackpots pay ten times as much", all.jackpot >= 0.035 and paid > 20 and (math.abs(seen - 10) < 0.01 or math.abs(seen - 1) < 0.01), `{seen} after {paid}`)

do -- what a jackpot and a falling giant look like
	local errors = #H.errors
	H.call(H.module("Net").send, alice, "Loot", { { p = Config.zoneCenter(1), c = 5e6, g = 3, j = true } })
	H.advance(0.2)
	local shout = false
	for _, item in H.service("Workspace").CurrentCamera:GetDescendants() do
		shout = shout or (item.ClassName == "TextLabel" and item.Text == "JACKPOT!")
	end
	check("a jackpot is shouted out", shout)
	H.call(H.module("Giants").summon, 1)
	H.advance(2)
	local giant = nil
	for _, other in Monsters.all() do
		giant = if other.kind == "Giant" and other.zone == 1 then other else giant
	end
	check("a giant came", giant ~= nil)
	Monsters.hurt(alice, giant, 1e60)
	H.advance(3)
	check("it goes down without a hitch", #H.errors == errors, H.errors[errors + 1])
end

-- old saves ------------------------------------------------------------------------
H.leave(alice)
H.advance(5)
local copy = table.clone(H.store.Profiles_v1["1"].data)
copy.version, copy.gems, copy.hatched, copy.tree, copy.dice, copy.settings.autoFarm = 7, 100, 400, nil, nil, false
copy.upgrades = { autoroll = 1, hatch = 2, power = 1, gone = 3 }
H.store.Profiles_v1["3"] = { data = copy }
local cara = H.join("Cara", 3)
H.advance(6)
local moved = Data.get(cara)
check("old upgrades are paid back", moved.version == Config.VERSION and moved.gems >= 495 and moved.gems < 520 and moved.tree.auto1 == true and moved.dice == 200 and moved.upgrades == nil, moved.gems)

-- the window -----------------------------------------------------------------------
local bob = H.join("Bob", 2)
H.advance(6)
local mine = Data.get(bob)
mine.settings.autoRoll = false
Data.mark(bob, "settings")
H.advance(4)
local Kit = H.module("Kit", bob)
local panel = Kit.panels.Skills
local bar = bob.PlayerGui.Roll.Root.Bar
H.press(bar.AutoRoll)
H.advance(1)
check("Auto opens the tree while it isn't owned", panel.isOpen)
local page = panel.body.Tree.Canvas.Page1
local function shown()
	local open, dark = 0, 0
	for _, node in page:GetChildren() do
		if node:IsA("TextButton") then
			if node.Unknown.Visible then
				dark += 1
			else
				open += 1
			end
		end
	end
	return open, dark
end
local open, dark = shown()
check("it starts small: four nodes and what is right behind them", open == 4 and dark > 3 and dark < 12 and page:FindFirstChild("luck9") == nil, `{open} open, {dark} dark`)
local tip = panel.body.Tree.Tip
check("the picked node explains itself", tip.Visible and string.find(tip.Effect.Text, "Rolls for you", 1, true) ~= nil, tip.Effect.Text)
mine.dice, mine.coins, mine.gems = 15, 0, 0
Data.mark(bob, "dice", "coins", "gems")
H.advance(1)
check("the button counts what can be bought", bar.Tree.Ready.Visible and bar.Tree.Ready.Label.Text == "1", bar.Tree.Ready.Label.Text)
H.press(page.auto1)
H.advance(1.5)
local now, behind = shown()
check("the second tap buys it and the tree grows", mine.tree.auto1 == true and now > open and behind >= 1, `{now} open, {behind} dark`)
check("the button stops counting", not bar.Tree.Ready.Visible)
H.press(page.coins1)
H.advance(0.3)
H.press(page.coins1)
H.advance(1)
check("no money, no node", mine.tree.coins1 == nil)
H.press(panel.body.Tree.Next)
H.advance(1)
H.press(panel.body.Tree.Sums)
H.advance(0.5)
check("the sums can be opened", panel.body.Tree.Bonuses.Visible)
H.press(panel.body.Tree.Page2)
H.advance(1)
check("star skills are on the second page", panel.body.Tree.Canvas.Page2.Visible and not page.Visible and panel.body.Tree.Canvas.Page2:FindFirstChild("1_1") ~= nil)
mine.tokens = 1
Data.mark(bob, "tokens")
H.advance(0.5)
H.press(panel.body.Tree.Canvas.Page2["1_1"])
H.advance(0.3)
H.press(tip.Buy)
H.advance(1)
check("star skills are bought the same way", mine.skills["1_1"] ~= nil and mine.tokens == 0)
panel.close()
check("no errors", #H.errors == 0, H.errors[1])
print(`{passed} passed, {failed} failed (tree)`)
if failed > 0 then
	require("@lune/process").exit(1)
end
