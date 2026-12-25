-- End-to-end tests against the built place: `rojo build -o StarfallIsles.rbxl && lune run tests/run`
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
H.badSounds["rbxassetid://9113511616"] = true
H.startServer()
H.advance(3)
local alice = H.join("Alice", 1001)
H.advance(6)
local Data, Config, Economy = H.module("Data"), H.module("Config"), H.module("Economy")
local Formulas, PetService, Events, Monsters = H.module("Formulas"), H.module("PetService"), H.module("Events"), H.module("Monsters")
local profile = Data.get(alice)
check("profile loads", profile ~= nil, table.concat(H.errors, "\n", 1, math.min(3, #H.errors)) .. table.concat(H.warnings, "\n"))
check("starter pet is equipped", #profile.equipped == 1 and PetService.count(profile) == 1)
check("terrain is being sculpted", H.voxels > 10000 and H.tiles >= 40, `{H.voxels} {H.tiles}`)
check("the editing ground is gone", H.service("Workspace").Map:FindFirstChild("GroundPreview") == nil)
check("client received state", H.module("State", alice).profile.coins == 0 and profile.version == 5)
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

local function closePanels()
	for _, panel in H.module("Kit", alice).panels do
		panel.close()
	end
	H.advance(0.5)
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
	check("324 pets with unique names", count == 324 and #Pets.Order == 324, tostring(count))
	check("every pet can be built", #broken == 0, table.concat(broken, ", "))
	check("every pet has its own shape", twins == 0, tostring(twins))
	check("no pet is too heavy to draw", heaviest <= 125, tostring(heaviest))
	local poolsOk = #Pets.ByIsland == 36 and #Config.Zones == 36
	for zone, list in Pets.ByIsland do
		local sum, last = 0, math.huge
		for tier, entry in Formulas.poolOdds(zone, 1) do
			sum += entry.chance
			poolsOk = poolsOk and entry.chance < last and Config.Rarities[entry.rarity].order == tier
			last = entry.chance
		end
		poolsOk = poolsOk and #list == 8 and math.abs(sum - 1) < 1e-6
	end
	check("one pool per island, 8 pets sorted by tier, each rarer than the last", poolsOk)
	local odds, lucky = Formulas.poolOdds(1, 1), Formulas.poolOdds(1, 4.5)
	check("the top tiers are very rare", odds[7].chance < 1e-5 and odds[8].chance < 1e-6)
	check("luck helps the rarest tiers the most", lucky[8].chance / odds[8].chance > lucky[5].chance / odds[5].chance and lucky[5].chance > odds[5].chance)
	local function low()
		return 0.999999
	end
	check("pity gives exactly a Legendary", Pets.Defs[Formulas.rollPool(1, 1, Config.PITY - 1, low)].rarity == "Legendary")
	local harder = true
	for zone = 2, 36 do
		harder = harder and Formulas.poolOdds(zone, 1)[8].chance < Formulas.poolOdds(zone - 1, 1)[8].chance
	end
	check("every island's Divine is rarer than the one before", harder)
	-- a pull's printed odds multiply: pet, size and finish
	local plain, shiny, both = Formulas.oneIn({ id = "Sprout Cat" }), Formulas.oneIn({ id = "Sprout Cat", v = "Shiny" }), Formulas.oneIn({ id = "Sprout Cat", v = "Shiny", s = "Huge" })
	check("odds stack with size and finish", shiny > plain * 10 and both > shiny * 100, `{plain} {shiny} {both}`)
	local pooled = {}
	for _, list in Pets.ByIsland do
		for _, id in list do
			pooled[id] = true
		end
	end
	-- the dice themselves: 200,000 rolls against the printed odds
	local count8 = {}
	local function dice()
		return math.random()
	end
	for _ = 1, 200_000 do
		local id = Formulas.rollPool(1, 1, 0, dice)
		count8[id] = (count8[id] or 0) + 1
	end
	local fair = true
	for _, entry in odds do
		local expected = entry.chance * 200_000
		fair = fair and math.abs((count8[entry.id] or 0) - expected) <= 5 * math.sqrt(expected) + 1
	end
	check("the dice match the printed odds", fair)
	local finishes = { Shiny = 0, Golden = 0, Rainbow = 0, Inverted = 0, none = 0 }
	for _ = 1, 200_000 do
		local v = Formulas.rollVariant(dice, 1) or "none"
		finishes[v] += 1
	end
	local shown = true
	local listing, whole = {}, 0
	for name in Config.Variants do
		table.insert(listing, name)
	end
	for _, entry in Formulas.finishOdds(Config.Variants, 1) do
		whole += entry.chance
		if finishes[entry.id] then
			local expected = entry.chance * 200_000
			shown = shown and math.abs(finishes[entry.id] - expected) <= 5 * math.sqrt(expected) + 1
		end
	end
	check("finish odds are the printed ones", shown and whole <= 1.0000001, tostring(whole))
	local onSale = 0
	for _, product in Catalog.Products do
		if product.pet then
			onSale += if Pets.isPaid(product.pet) and not pooled[product.pet] and not table.find(Pets.Meteor, product.pet) then 1 else 0
		end
	end
	check("the store pets come only from the store", onSale == 19, tostring(onSale))
	local reachable = 0
	for _, skill in Skills.List do
		local step, hops = skill, 0
		while step.req and hops < 20 do
			step, hops = Skills.ById[step.req], hops + 1
		end
		reachable += if step.y == 1 then 1 else 0
	end
	check("every skill can be reached", reachable == #Skills.List and #Skills.List == 234, tostring(reachable))
end

-- farming ------------------------------------------------------------------------
place(alice, Config.zoneCenter(1))
H.advance(60)
check("auto farm earns coins", profile.coins > 20, tostring(profile.coins))
local before = profile.coins
place(alice, Config.zoneCenter(2))
H.advance(10)
check("locked island pays nothing", profile.coins == before)
place(alice, Config.zoneCenter(1))
H.advance(1)
do -- a weak team must not get stuck on a monster it can't handle
	local slow, picks = 0, 0
	for _ = 1, 40 do
		H.advance(1)
		local id = alice:GetAttribute("Target")
		for _, model in H.service("Workspace").Monsters:GetChildren() do
			if model:GetAttribute("MonsterId") == id then
				picks += 1
				slow += if model:GetAttribute("Kind") == "Golden" or model:GetAttribute("Kind") == "Giant" then 1 else 0
			end
		end
	end
	check("weak pets leave golden monsters and giants alone", picks > 10 and slow == 0, `{slow} of {picks}`)
end
local function monsterIn(zone, except)
	for _, model in H.service("Workspace").Monsters:GetChildren() do
		if model:GetAttribute("Zone") == zone and model:GetAttribute("MonsterId") ~= except then
			return model
		end
	end
	return nil
end
local anyId = monsterIn(1):GetAttribute("MonsterId")
H.fire(alice, "Tap", anyId)
H.advance(0.1)
check("tapping sets the target", alice:GetAttribute("Target") == anyId)
-- clicking and touching the world, not just calling the remote
H.raycastHit = monsterIn(1, alice:GetAttribute("Target"))
local wanted = H.raycastHit:GetAttribute("MonsterId")
H.service("UserInputService").TouchTapInWorld:fire(alice, H.roblox.Vector2.new(5, 5), false)
check("touching a monster attacks it", alice:GetAttribute("Target") == wanted)
H.raycastHit = nil
check("beaten monsters count for mastery", (profile.mastery["1"] or 0) > 0)

do -- sound
	local Sound, Service = H.module("Sound", alice), H.service("SoundService")
	local function named(name)
		return Service:FindFirstChild(name)
	end
	check("a sound that can't be loaded falls back to a built-in one", named("hit1").SoundId == "rbxasset://sounds/snap.mp3" and named("click1").SoundId == "rbxassetid://10066968815")
	local function song()
		local id = named("Music") and tonumber((string.gsub(named("Music").SoundId, "%D", "")))
		return if table.find(Config.BossMusic, id) then "boss" elseif table.find(Config.Music[1], id) then "world" else "none"
	end
	local before = song()
	check("music and ambience play", before ~= "none" and named("Ambience") ~= nil, before)
	Sound.boss(before == "world") -- a giant brings its own music, and takes it away again
	check("the music changes for giants", #find(Service, function(item)
		return item.Name == "Music" and item.SoundId ~= named("Music").SoundId
	end).SoundId > 0)
	H.advance(4)
	profile.settings.music, profile.settings.sfx = false, false
	Data.mark(alice, "settings")
	H.advance(5)
	check("the switches silence everything", named("Music") == nil and named("Ambience") == nil)
	profile.settings.music, profile.settings.sfx = true, true
	Data.mark(alice, "settings")
	H.advance(1)
end

-- the UI: open every panel, press everything harmless -----------------------------
for name in H.module("Kit", alice).panels do
	if name ~= "TradeWindow" then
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

do -- settings: a switch, a list of choices, and low detail
	H.module("Kit", alice).panels.Settings.open()
	H.advance(0.5)
	local list = H.module("Kit", alice).panels.Settings.body.Scroll
	H.press(list.cutscene.Toggle)
	H.advance(1)
	local first = profile.settings.cutscene
	H.press(list.autoRelease.Toggle)
	H.advance(1)
	H.press(list.lowDetail.Toggle)
	H.advance(1)
	local flags = H.raw(H.service("Workspace").Map.Skies.Sky1).hidden
	check("settings step through their choices", first == 7 and profile.settings.autoRelease == 1, `{first} {profile.settings.autoRelease}`)
	check("low detail hides the sky islands and shadows", profile.settings.lowDetail and flags[alice] == true and H.service("Lighting").GlobalShadows == false)
	H.press(list.lowDetail.Toggle)
	H.advance(1)
	check("and brings them back", flags[alice] == false and H.service("Lighting").GlobalShadows == true)
	profile.settings.autoRelease, profile.settings.cutscene = 0, 6
	Data.mark(alice, "settings")
	closePanels()
end
do -- the arrow leads to the current quest
	local main = profile.main
	for i, quest in Config.MainQuests do
		if quest.kind == "break" then
			profile.main, profile.mainProgress = i, 0
			break
		end
	end
	Data.mark(alice, "main", "mainProgress")
	place(alice, Config.SPAWN_POS)
	H.advance(1)
	local goal = H.service("Workspace").QuestGoal
	local lit = goal.Beam.Enabled and goal.Position.Z > 100
	place(alice, Config.zoneCenter(1))
	H.advance(1)
	check("an arrow points to the quest until you are there", lit and not goal.Beam.Enabled)
	profile.main = main
	Data.mark(alice, "main")
end

-- rolling -------------------------------------------------------------------------
local bar = gui(alice, "Roll").Bar
check("nothing rolls by itself at first", profile.rolls == 0)
profile.settings.cutscene = 0 -- a lucky first pull would play its cutscene instead of the small reveal
Data.mark(alice, "settings")
H.advance(0.5)
H.press(bar.RollButton)
H.advance(0.2)
check("the ROLL button rolls for free", profile.rolls == 1 and profile.hatched == 1 and profile.coins > 0, tostring(profile.rolls))
check("quest progress counts", profile.mainProgress > 0 or profile.main > 1)
H.fire(alice, "Roll")
H.advance(0.2)
check("rolling faster than the timer is refused", profile.rolls == 1)
H.advance(1)
local reveal = gui(alice, "Roll").Reveal
check("the pull is shown with its odds", reveal.Tile1.Visible and string.find(reveal.Tile1.Odds.Text, "1 in ", 1, true) ~= nil and #reveal.Tile1.PetName.Text > 2, reveal.Tile1.Odds.Text)
H.advance(12)
check("the reveal clears itself", not reveal.Tile1.Visible)
profile.settings.cutscene = 6
Data.mark(alice, "settings")
H.action(alice, "Roll", H.roblox.Enum.UserInputState.Begin)
H.advance(8)
H.action(alice, "Roll", H.roblox.Enum.UserInputState.End)
local held = profile.rolls
H.advance(8)
check("holding the key keeps rolling", held >= 3 and profile.rolls <= held + 1, tostring(held))
H.press(bar.AutoRoll)
H.advance(0.5)
check("auto roll has to be bought first", H.module("Kit", alice).panels.Upgrades.isOpen)
profile.gems = 20
Data.mark(alice, "gems")
H.fire(alice, "BuyUpgrade", "autoroll")
H.advance(30)
check("auto roll keeps rolling", profile.rolls >= held + 8, tostring(profile.rolls - held))
H.press(bar.AutoRoll)
H.advance(4)
held = profile.rolls
H.advance(10)
check("auto roll can be switched off", profile.rolls == held)
closePanels()
do -- the odds window
	H.press(bar.Pool)
	H.advance(1)
	local rolls = gui(alice, "Panels").Rolls
	check("the odds window lists the pool in both ways", rolls.Visible and find(rolls, function(item)
		return item.ClassName == "TextLabel" and string.find(item.Text, "1 in ", 1, true) ~= nil
	end) ~= nil and find(rolls, function(item)
		return item.ClassName == "TextLabel" and string.find(item.Text, "%%") ~= nil
	end) ~= nil)
	closePanels()
end
do -- what a full bar of luck does
	profile.rolls = 9
	local luckies = H.sent.Rolled
	H.fire(alice, "Roll")
	H.advance(4)
	check("every tenth roll is a lucky one", profile.rolls == 10 and H.sent.Rolled == luckies + 1 and Formulas.bonusRoll(10).name == "LUCKY ROLL" and Formulas.bonusRoll(100).name == "RAINBOW ROLL")
	profile.pity = Config.PITY - 1
	H.fire(alice, "Roll")
	H.advance(12)
	check("pity resets after a guaranteed Legendary", profile.pity == 0)
end
do -- repeats become coins, new pets never do
	profile.settings.autoRelease = 8
	local pets, money = PetService.count(profile), profile.coins
	for _ = 1, 3 do
		for _, id in Pets.ByIsland[1] do
			profile.index[id] = true
		end
		H.fire(alice, "Roll")
		H.advance(4)
	end
	check("auto release pays coins for plain repeats", profile.coins > money and PetService.count(profile) <= pets + 2)
	profile.settings.autoRelease = 0
end
do -- a rare pull is announced to everyone and gets its cutscene
	H.call(H.module("Net").send, alice, "Rolled", 1, { { id = Pets.ByIsland[1][8], s = "Huge", v = "Inverted", new = true, uid = "1" } }, nil, 3)
	H.advance(2)
	H.call(H.module("Net").sendAll, "RareRoll", "Alice", { id = Pets.ByIsland[1][8] }, 2.5e6)
	H.advance(2.5)
	local scene = find(gui(alice, "Cutscene"), function(item)
		return item.Name == "PetName"
	end)
	check("a Divine gets a cutscene", scene ~= nil and string.find(scene.Text, Pets.ByIsland[1][8], 1, true) ~= nil, scene and scene.Text)
	check("and a banner for the server", find(alice.PlayerGui, function(item)
		return item.Name == "Who" and string.find(item.Text, "Alice rolled", 1, true) ~= nil
	end) ~= nil)
	H.advance(12)
	check("the cutscene ends by itself", gui(alice, "Cutscene"):FindFirstChildOfClass("Frame") == nil and gui(alice, "Cutscene"):FindFirstChildOfClass("TextButton") == nil)
end

-- fusing ----------------------------------------------------------------------------
local basic = Pets.ByIsland[1][2]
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
check("fusing makes a Shiny", profile.pets[uids[1]].v == "Shiny" and profile.pets[uids[2]] == nil)
do -- fuse all: 25 of the same become one Golden
	local rare = Pets.ByIsland[1][3]
	for uid, pet in profile.pets do
		if pet.id == rare then
			PetService.take(alice, profile, uid)
		end
	end
	for _ = 1, 25 do
		PetService.give(alice, profile, { id = rare })
	end
	H.fire(alice, "FuseAll")
	H.advance(1)
	local left, best = 0, nil
	for _, pet in profile.pets do
		if pet.id == rare then
			left, best = left + 1, pet.v
		end
	end
	check("Fuse All goes up the whole chain", left == 1 and best == "Golden", `{left} {best}`)
	-- enchanting
	profile.shards = Config.ENCHANT_COST * 2 - 1
	Data.mark(alice, "shards")
	H.fire(alice, "Enchant", uids[1])
	H.advance(1)
	local pet = profile.pets[uids[1]]
	check("enchanting costs Boss Shards", pet.e ~= nil and pet.el >= 1 and profile.shards == Config.ENCHANT_COST - 1)
	local was = `{pet.e}{pet.el}`
	H.fire(alice, "Enchant", uids[1])
	H.advance(1)
	check("no shards, no enchant", `{pet.e}{pet.el}` == was and profile.shards == Config.ENCHANT_COST - 1)
	local total = 0
	for _, level in Config.EnchantLevels do
		total += level.chance
	end
	check("enchant odds add up to 100%", math.abs(total - 1) < 1e-9)
	-- the same through the window
	H.module("Kit", alice).panels.Pets.open()
	H.advance(0.5)
	local petsPanel = gui(alice, "Panels").Pets
	H.press(find(petsPanel, function(item)
		return item.Name == "PetCard"
	end))
	profile.shards = 50
	Data.mark(alice, "shards")
	H.advance(1)
	local before = profile.shards
	H.press(buttonWith(petsPanel, "Enchant ("))
	H.advance(1)
	if profile.shards == before then -- a very good enchant asks first
		H.press(buttonWith(alice.PlayerGui.Confirm.Root, "Enchant"))
		H.advance(1)
	end
	check("the Enchant button works", profile.shards == before - Config.ENCHANT_COST)
	closePanels()
	profile.shards = 0
end

-- islands, foundry, upgrades, rebirth ----------------------------------------------------
profile.coins = 1e40
local paidUid = PetService.give(alice, profile, { id = "Royal Corgi" })
local paidPower = Formulas.petPower(profile.pets[paidUid])
for _ = 2, 36 do
	H.fire(alice, "UnlockZone")
	H.advance(1)
end
check("all 36 islands unlock", profile.zone == 36, tostring(profile.zone))
check("store pets grow with their owner", Formulas.petPower(profile.pets[paidUid]) > paidPower * 1000)
H.fire(alice, "UnlockZone")
H.fire(alice, "Teleport", 12)
H.advance(1)
check("teleport works", (alice.Character.PrimaryPart.Position - Config.zoneCenter(12)).Magnitude < 100)
do -- the other worlds
	local map = H.service("Workspace").Map
	local function hidden(node)
		local flags = H.raw(node).hidden
		return flags ~= nil and flags[alice] == true
	end
	check(
		"only the current world is drawn",
		hidden(map.Skies.Sea2) and not hidden(map.Skies.Sea1) and not hidden(map.Hub) and not hidden(map.Zones.Zone12) and hidden(map.Zones.Zone13) and hidden(map.Skies.Sky2)
	)
	place(alice, Config.portalCFrame(2).Position)
	H.advance(2)
	local world, zone = Config.locate(alice.Character.PrimaryPart.Position)
	check("walking into a portal leads to world 2", world == 2 and zone == 0, `{world} {zone}`)
	check("the drawn world follows the player", hidden(map.Hub) and hidden(map.Zones.Zone12) and not hidden(map.Zones.Zone13) and not hidden(map.Arrivals.World2))
	place(alice, Config.returnPortal(2).Position)
	H.advance(2)
	check("and the way back works", (Config.locate(alice.Character.PrimaryPart.Position)) == 1)
	H.fire(alice, "Teleport", "world3")
	H.advance(2)
	check("the third world opens too", (Config.locate(alice.Character.PrimaryPart.Position)) == 3)
	H.fire(alice, "Teleport", 36)
	H.advance(8)
	check("the last island has monsters of its own", monsterIn(36) ~= nil)
	-- its hidden chest
	profile.chests = {}
	place(alice, Config.chestPosition(36))
	H.advance(1)
	local gemsThen = profile.gems
	H.trigger(find(H.service("Workspace").HiddenChest, function(item)
		return item.ClassName == "ProximityPrompt"
	end))
	H.advance(1)
	check("hidden chests pay once a day", profile.gems > gemsThen and profile.chests["36"] ~= nil)
	gemsThen = profile.gems
	H.fire(alice, "OpenChest", 36)
	H.advance(1)
	check("a chest can't be opened twice", profile.gems == gemsThen)
	H.fire(alice, "OpenChest", 35)
	H.advance(1)
	check("or from another island", profile.gems == gemsThen and profile.chests["35"] == nil)
	-- a giant
	place(alice, Config.zoneCenter(1))
	H.advance(2)
	local giant = nil
	H.call(H.module("Giants").summon, 1)
	for _, model in H.service("Workspace").Monsters:GetChildren() do
		giant = if model:GetAttribute("Kind") == "Giant" and model:GetAttribute("Zone") == 1 then model else giant
	end
	H.advance(0.4)
	check("the giant has its own health bar", find(alice.PlayerGui, function(item)
		return item.Name == "Boss" and item.Visible
	end) ~= nil)
	H.fire(alice, "EquipBest")
	H.fire(alice, "Tap", giant:GetAttribute("MonsterId"))
	H.advance(40)
	check("giants drop Boss Shards", profile.shards > 0 and giant.Parent == nil, tostring(profile.shards))
	profile.shards = 0
end
for i = 1, 30 do
	H.fire(alice, "BuyMachine", i)
	H.advance(0.3)
end
check("machines get built", #H.service("Workspace")["Foundry_1001"]:GetChildren() == 32, tostring(#H.service("Workspace")["Foundry_1001"]:GetChildren())) -- 30 machines and two extra decks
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
check("upgrades apply", Economy.stats(alice).hatch == 2 and Economy.stats(alice).slots == 4, `{Economy.stats(alice).hatch} {Economy.stats(alice).slots}`)
check("walk speed follows the upgrade", alice.Character:FindFirstChildOfClass("Humanoid").WalkSpeed == 23.5)
profile.coins = 1e40
local tokensBefore = profile.tokens
H.fire(alice, "Rebirth")
H.advance(1)
check(
	"rebirth resets and rewards",
	profile.rebirths == 1 and profile.coins < 1e30 and profile.zone == 36 - Config.Rebirth.LOSES and profile.bestZone == 36 and profile.tokens == 5 + tokensBefore and next(profile.machines) == nil
)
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
	H.press(panel.body.Tree.Canvas.Page1["6_1"])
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

	-- hover boards
	local Boards = H.shared("Boards")
	for _, board in Boards.List do
		local ways = (if board.gems then 1 else 0) + (if board.pearls then 1 else 0) + (if board.product then 1 else 0) + (if board.feat then 1 else 0)
		check(`board {board.name} has one way to get it and a model`, ways == (if board.id == "drift" then 0 else 1) and #Boards.build(board.id):GetChildren() >= 4)
	end
	local humanoid = alice.Character:FindFirstChildOfClass("Humanoid")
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
	for _ = 1, 4 do
		H.fire(alice, "Cast", spot.X, spot.Z)
		H.advance(6)
		H.fire(alice, "Reel", true)
		H.advance(2)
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
	local tokens = profile.tokens
	H.call(function()
		Fishing.land(alice, profile, Fish.List[104])
	end)
	H.advance(1)
	check("every 8 kinds pay a token, 60 the Golden Koi", profile.tokens == tokens + 1 and profile.boards.koi == true)
	alice.Character.PrimaryPart.CFrame = home
	profile.coins = 0
	H.advance(6)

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
	if name ~= "TradeRequest" and name ~= "Dev" and name ~= "Roll" then -- rolling is free and takes no input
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
	`{profile.gems - gemsNow} gems, {PetService.count(profile) - count} pets, {profile.coins - coins} coins`
)
check("no errors so far", #H.errors == 0, H.errors[1])

do -- odds as Roblox wants them
	for _, luck in { 1, 7.3, 60 } do
		local total = 0
		for _, entry in Formulas.poolOdds(3, luck) do
			total += tonumber((string.gsub(H.module("Format").percent(entry.chance), "%%", ""))) :: number
		end
		check(`shown odds add up to 100% at luck {luck}`, math.abs(total - 100) < 0.001, tostring(total))
	end
	check("tiny odds are percentages", H.module("Format").percent(Formulas.poolOdds(1, 1)[8].chance) == "0.00004%", H.module("Format").percent(Formulas.poolOdds(1, 1)[8].chance))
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
	bobHas = bobHas or (pet.id == basic and pet.v == "Shiny")
end
check("trade swaps pet for gems", profile.pets[golden] == nil and bobHas and profile.gems == gems + 200 and bobProfile.gems == 300)
check("trade never duplicates", PetService.count(profile) + PetService.count(bobProfile) == total)
startTrade()
H.press(gui(alice, "Panels").TradeWindow.Header.Close)
H.advance(1)
check("closing the window cancels the trade", not PetService.isTrading(alice) and not PetService.isTrading(bob))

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
	check("version 3 saves get the new fields", moved.star.level >= 0 and moved.styles ~= nil and moved.version == 5)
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
		first ~= nil and first.id == Pets.ByIsland[1][7] and first.v == "Golden" and first.lv == 7 and moved.pets["2"].id == Pets.ByIsland[7][2] and Pets.Defs[moved.pets["3"].id].source == "meteor"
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
