-- Islands, gem upgrades, rebirth, foundry, index, settings and dev panels.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Pets = require(ReplicatedStorage.Shared.Pets)
local Kit = require(script.Parent.Kit)
local RollBar = require(script.Parent.RollBar)
local Sound = require(script.Parent.Sound)
local StarHunt = require(script.Parent.StarHunt)
local State = require(script.Parent.State)
local StorePanel = require(script.Parent.StorePanel)

local ProgressPanels = {}
local C = Kit.Colors
local LEFT = Enum.TextXAlignment.Left
local player = Players.LocalPlayer

-- Refresh only while open, at most once per frame.
local function live(panel, keys, refresh)
	local queued = false
	panel.onOpen = refresh
	State.watch(keys, function()
		if panel.isOpen and not queued then
			queued = true
			task.defer(function()
				queued = false
				refresh()
			end)
		end
	end)
end

local function islands()
	local panel = Kit.panel("Islands", { title = "Islands", icon = "island", color = C.teal, size = UDim2.fromOffset(940, 600) })
	local world, rows = 1, {}
	local refresh
	local tabs = {}
	for i, def in Config.Worlds do
		tabs[i] = Kit.button(panel.body, {
			name = `World{i}`,
			text = def.name,
			height = 20,
			color = def.color,
			size = UDim2.fromOffset(292, 46),
			pos = UDim2.fromOffset(4 + (i - 1) * 302, 0),
			onClick = function()
				world = i
				refresh(true)
			end,
		})
	end
	local holder = Kit.make("Frame", { Name = "List", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -56), Position = UDim2.fromOffset(0, 56) }, panel.body)
	local function draw()
		Kit.clear(holder)
		table.clear(rows)
		local list = Kit.scroll(holder, { gap = 10 })
		for index = (world - 1) * Config.PER_WORLD + 1, world * Config.PER_WORLD do
			local zone = Config.Zones[index]
			local row = Kit.card(list, { name = `Island{index}`, size = UDim2.new(1, 0, 0, 92), order = index, piece = "card", color = Kit.pastel(zone.accent:Lerp(zone.color, 0.35), 0.5) })
			local badge = Kit.card(row, { size = UDim2.fromOffset(60, 60), pos = UDim2.fromOffset(12, 16), color = zone.accent })
			Kit.label(badge, { text = tostring(index), height = 30 })
			Kit.label(row, { text = zone.name, height = 24, size = UDim2.fromOffset(340, 28), pos = UDim2.fromOffset(88, 8), align = LEFT })
			Kit.label(row, { text = zone.blurb, height = 15, font = Kit.Body, stroke = 0, size = UDim2.fromOffset(400, 20), pos = UDim2.fromOffset(88, 36), align = LEFT })
			local mastery = Kit.bar(row, { size = UDim2.fromOffset(290, 20), pos = UDim2.fromOffset(88, 61), color = C.gold, height = 13 })
			local _, _, setStars = Kit.chip(row, { name = "Lost", icon = "star", tall = 26, height = 14, pos = UDim2.fromOffset(392, 59) })
			local _, _, setChest = Kit.chip(row, { name = "Chest", icon = "chest", tall = 26, height = 14, pos = UDim2.fromOffset(470, 59), width = 78 })
			local best = Pets.ByIsland[index][#Pets.Tiers]
			Kit.petView(row, { id = best }, { size = UDim2.fromOffset(116, 104), pos = UDim2.new(1, -346, 0, -8), hidden = not State.profile.index[best], z = 2 })
			local button = Kit.button(row, {
				text = "",
				icon = "coin",
				size = UDim2.fromOffset(200, 54),
				anchor = Vector2.new(1, 0.5),
				pos = UDim2.new(1, -14, 0.5, 0),
				onClick = function()
					if index <= State.profile.zone then
						State.fire("Teleport", index)
						panel.close()
					elseif index == State.profile.zone + 1 then
						State.fire("UnlockZone")
					end
				end,
			})
			rows[index] = function(profile)
				local beaten = profile.mastery[tostring(index)] or 0
				local stars = Formulas.stars(beaten)
				local goal = Config.Mastery.stars[stars + 1]
				mastery.set(
					if goal then beaten / goal else 1,
					`{string.rep("★", stars)}{string.rep("☆", 3 - stars)}  {if goal then `{Format.number(beaten)} / {Format.number(goal)} beaten` else "Mastered!"}`
				)
				setStars(`{StarHunt.here(index)}/3`)
				setChest(if profile.chests[tostring(index)] then "1/1" else "0/1")
				if index <= profile.zone then
					button.set("Teleport", true, C.blue)
					button.icon.Visible = false
					button.label.Position = UDim2.new()
					button.label.Size = UDim2.fromScale(1, 1)
				else
					button.set(`{Format.number(zone.cost)}`, index == profile.zone + 1 and profile.coins >= zone.cost, C.green)
				end
			end
		end
	end
	function refresh(full)
		if full == true then
			draw()
		end
		for i, tab in tabs do
			tab.set(Config.Worlds[i].name, true, if i == world then Config.Worlds[i].color else Config.Worlds[i].color:Lerp(C.ink, 0.6))
		end
		for _, update in rows do
			update(State.profile)
		end
		panel.info.Text = `{Format.number(State.profile.coins)} coins`
	end
	live(panel, { "zone", "coins", "mastery", "lost", "chests" }, refresh)
	panel.onOpen = function()
		world = Config.worldOf(State.profile.zone)
		refresh(true)
	end
end

local TONES = { C.red, C.gold, C.green, C.purple, C.pink, C.teal, C.blue }
local function upgrades()
	local panel = Kit.panel("Upgrades", { title = "Gem Upgrades", icon = "arrow", color = C.gold })
	local list = Kit.scroll(panel.body, { cell = UDim2.fromOffset(266, 146) })
	local tiles = {}
	for index, def in Config.Upgrades do
		local card = Kit.card(list, { order = index })
		local plate = Kit.make("Frame", { Name = "Plate", Size = UDim2.fromOffset(60, 60), Position = UDim2.fromOffset(10, 9) }, card)
		Kit.skin(plate, "tile", { color = TONES[(index - 1) % #TONES + 1], shine = true, scale = 0.36 })
		Kit.icon(plate, def.icon, { size = UDim2.fromScale(1, 1) })
		Kit.label(card, { text = def.name, height = 19, size = UDim2.new(1, -84, 0, 24), pos = UDim2.fromOffset(78, 12), align = LEFT })
		Kit.label(card, { text = def.text, height = 15, font = Kit.Body, color = C.soft, stroke = 0, size = UDim2.new(1, -84, 0, 20), pos = UDim2.fromOffset(78, 38), align = LEFT })
		local level = Kit.bar(card, { size = UDim2.new(1, -152, 0, 24), pos = UDim2.new(0, 12, 1, -45), color = C.gold })
		local button = Kit.button(card, {
			text = "",
			icon = "gem",
			color = C.green,
			height = 18,
			size = UDim2.fromOffset(122, 46),
			pos = UDim2.new(1, -132, 1, -56),
			onClick = function()
				State.fire("BuyUpgrade", def.id)
			end,
		})
		tiles[index] = function(profile)
			if def.zone and profile.bestZone < def.zone then
				level.set(0, "Locked")
				button.set(`Island {def.zone}`, false)
				return
			end
			local owned = profile.upgrades[def.id] or 0
			level.set(owned / def.max, `{owned}/{def.max}`)
			if owned >= def.max then
				button.set("MAX", false)
			else
				local cost = Formulas.upgradeCost(def, owned)
				button.set(Format.number(cost), profile.gems >= cost)
			end
		end
	end
	live(panel, { "upgrades", "gems", "bestZone" }, function()
		for _, update in tiles do
			update(State.profile)
		end
		panel.info.Text = `{Format.number(State.profile.gems)} gems`
	end)
end

local function rebirth()
	local panel = Kit.panel("Rebirth", { title = "Rebirth", icon = "star", color = C.purple, size = UDim2.fromOffset(660, 480) })
	Kit.icon(panel.body, "star", { size = UDim2.fromOffset(150, 150), anchor = Vector2.new(0.5, 0), pos = UDim2.new(0.5, 0, 0, -6) })
	local headline = Kit.label(panel.body, { height = 34, stroke = 3, size = UDim2.new(1, 0, 0, 42), pos = UDim2.fromOffset(0, 138) })
	local reward = Kit.label(panel.body, { height = 20, color = C.gold, size = UDim2.new(1, 0, 0, 28), pos = UDim2.fromOffset(0, 180) })
	for i, entry in { { "You lose", `Coins, foundry, newest {Config.Rebirth.LOSES} islands`, C.red }, { "You keep", "Pets, gems, upgrades, skills", C.green } } do
		local card = Kit.card(panel.body, { piece = "card", color = Kit.pastel(entry[3], 0.32), size = UDim2.new(0.5, -8, 0, 66), pos = UDim2.new((i - 1) * 0.5, (i - 1) * 8, 0, 218) })
		Kit.label(card, { text = entry[1], height = 18, size = UDim2.new(1, 0, 0, 28), pos = UDim2.fromOffset(0, 6) })
		Kit.label(card, { text = entry[2], height = 14, font = Kit.Body, stroke = 0, size = UDim2.new(1, 0, 0, 24), pos = UDim2.fromOffset(0, 34) })
	end
	local bar = Kit.bar(panel.body, { size = UDim2.new(1, -4, 0, 30), pos = UDim2.fromOffset(2, 296), color = C.gold, height = 17 })
	local button = Kit.button(panel.body, {
		text = "",
		color = C.gold,
		height = 26,
		size = UDim2.new(0.6, -8, 0, 60),
		pos = UDim2.new(0, 0, 1, -62),
		onClick = function()
			if State.profile.coins >= Formulas.rebirthCost(State.profile.rebirths) then
				Kit.confirm(`Rebirth now? You lose your coins, your foundry and your newest {Config.Rebirth.LOSES} islands, and everything you earn is multiplied from then on.`, "Rebirth!", function()
					State.fire("Rebirth")
				end)
			end
		end,
	})
	Kit.button(panel.body, {
		text = "Skill Tree",
		icon = "tree",
		color = C.purple,
		height = 22,
		size = UDim2.new(0.4, -4, 0, 60),
		pos = UDim2.new(0.6, 4, 1, -62),
		onClick = function()
			Kit.panels.Skills.open()
		end,
	})
	live(panel, { "coins", "rebirths" }, function()
		local profile = State.profile
		local cost = Formulas.rebirthCost(profile.rebirths)
		headline.Text = `x{Formulas.rebirthMult(profile.rebirths)} → x{Formulas.rebirthMult(profile.rebirths + 1)} everything`
		reward.Text = `+{Formulas.rebirthTokens(profile.rebirths)} Star Tokens and +{Config.Rebirth.gems} gems`
		bar.set(profile.coins / cost, `{Format.number(profile.coins)} / {Format.number(cost)} coins`)
		button.set("REBIRTH", profile.coins >= cost)
		panel.info.Text = `{profile.rebirths} rebirths`
	end)
end

local function foundry()
	local panel = Kit.panel("Foundry", { title = "Foundry", icon = "factory", color = C.red })
	local income = Kit.label(panel.body, { height = 22, size = UDim2.fromOffset(500, 44), pos = UDim2.fromOffset(8, 0), align = LEFT })
	Kit.button(panel.body, {
		text = "Go to my foundry",
		color = C.blue,
		size = UDim2.fromOffset(200, 44),
		pos = UDim2.new(1, -206, 0, 0),
		onClick = function()
			State.fire("Teleport", "foundry")
			panel.close()
		end,
	})
	local list = Kit.scroll(panel.body, { gap = 8, size = UDim2.new(1, 0, 1, -54), pos = UDim2.fromOffset(0, 54) })
	local rows = {}
	for index, def in Config.Machines do
		local row = Kit.card(list, { size = UDim2.new(1, 0, 0, 72), order = index })
		local swatch = Kit.card(row, { size = UDim2.fromOffset(48, 48), pos = UDim2.fromOffset(12, 12), color = def.color })
		Kit.label(swatch, { text = tostring(index), height = 24 })
		local name = Kit.label(row, { height = 20, size = UDim2.fromOffset(420, 26), pos = UDim2.fromOffset(74, 8), align = LEFT })
		local info = Kit.label(row, { height = 15, font = Kit.Body, color = C.soft, stroke = 0, size = UDim2.fromOffset(460, 22), pos = UDim2.fromOffset(74, 38), align = LEFT })
		local button = Kit.button(row, {
			text = "",
			icon = "coin",
			size = UDim2.fromOffset(180, 50),
			anchor = Vector2.new(1, 0.5),
			pos = UDim2.new(1, -12, 0.5, 0),
			onClick = function()
				State.fire("BuyMachine", index)
			end,
		})
		rows[index] = function(profile, stats)
			local level = profile.machines[tostring(index)] or 0
			local unlocked = index == 1 or profile.machines[tostring(index - 1)] ~= nil
			local cost = Formulas.machineCost(index, level, stats.machinePrice)
			local now = Formulas.machineIncome(index, level) * stats.foundry
			local after = Formulas.machineIncome(index, level + 1) * stats.foundry
			name.Text = if level > 0 then `{def.name}  Lv. {level}` else def.name
			if level >= Config.Foundry.MAX_LEVEL then
				info.Text = `{Format.number(now)}/s`
				button.set("MAX", false)
			elseif not unlocked then
				info.Text = "Build the previous machine first"
				button.set(`{Format.number(cost)}`, false)
			else
				local toNext = Config.Foundry.MILESTONE - level % Config.Foundry.MILESTONE
				info.Text = if level == 0 then `Earns {Format.number(after)}/s` else `{Format.number(now)}/s → {Format.number(after)}/s   (x2 in {toNext} level{if toNext == 1 then "" else "s"})`
				button.set(`{if level == 0 then "Build" else "Upgrade"}\n{Format.number(cost)}`, profile.coins >= cost, if level == 0 then C.green else C.blue)
				button.label.TextSize = 16
			end
		end
	end
	live(panel, { "machines", "coins", "foundryStored", "rebirths", "skills" }, function()
		local stats = State.stats()
		for _, update in rows do
			update(State.profile, stats)
		end
		income.Text = `+{Format.number(Formulas.foundryIncome(State.profile, stats))}/s   Stored: {Format.number(State.profile.foundryStored)}`
		panel.info.Text = `{Format.number(State.profile.coins)} coins`
	end)
end

local function index()
	local panel = Kit.panel("Index", { title = "Pet Index", icon = "book", color = C.green, size = UDim2.fromOffset(1030, 640) })
	local exclusive = #Config.Zones + 1 -- the last tab
	local zoneIndex = 1
	local refresh
	local function petsIn(i)
		if i < exclusive then
			return Pets.ByIsland[i]
		end
		local list = {}
		for _, id in Pets.Order do
			if Pets.Defs[id].zone == 0 then
				table.insert(list, id)
			end
		end
		return list
	end
	local function found(i)
		local have, all = 0, petsIn(i)
		for _, id in all do
			have += if State.profile.index[id] then 1 else 0
		end
		return have, #all
	end
	local draw = Kit.islandPicker(panel.body, {
		size = UDim2.new(0, 196, 1, 0),
		extra = "Exclusive",
		onPick = function(zone)
			zoneIndex = zone
			refresh()
		end,
		text = function(zone)
			local have, all = found(zone)
			return `{Config.Zones[zone].name}\n{have}/{all}`
		end,
	})
	local holder = Kit.make("Frame", { Name = "Grid", BackgroundTransparency = 1, Size = UDim2.new(1, -204, 1, -66), Position = UDim2.fromOffset(204, 0) }, panel.body)
	local bar = Kit.bar(panel.body, { size = UDim2.new(1, -456, 0, 34), pos = UDim2.new(0, 212, 1, -44), color = C.green, height = 17 })
	local claim = Kit.button(panel.body, {
		text = "",
		icon = "gem",
		color = C.gold,
		height = 16,
		size = UDim2.fromOffset(232, 54),
		pos = UDim2.new(1, -234, 1, -55),
		onClick = function()
			State.fire("ClaimIndex")
		end,
	})
	local SOURCES = {
		shop = "STORE",
		starter = "STORE",
		pack = "STORE",
		star = "Star Pass",
		streak = "Login streak",
		meteor = "Titan Meteor",
		boss = "Giants",
		chest = "Hidden chests",
		voyage = "Postcards",
	}
	function refresh(jump)
		local profile = State.profile
		draw(zoneIndex, jump == true)
		Kit.clear(holder)
		local grid = Kit.scroll(holder, { cell = UDim2.fromOffset(184, 222), gap = 9 })
		for order, id in petsIn(zoneIndex) do
			local def = Pets.Defs[id]
			local known = profile.index[id]
			local paid = Pets.isPaid(id)
			Kit.petCard(grid, { id = id }, {
				order = order,
				hidden = not known and not paid, -- store pets are shown to everyone
				name = if known or paid then id else "???",
				text = if known then "Discovered" else SOURCES[def.source] or "Not found yet",
				sub = if def.zone > 0 then Kit.oddsText({ id = id }) else nil,
				tag = def.rarity,
				onClick = if paid and not known
					then function()
						if def.source == "star" then
							Kit.panels.Star.open()
						else
							StorePanel.open(if def.source == "shop" then "Pets" else "Featured")
						end
					end
					else nil,
			})
		end
		local count = Formulas.indexCount(profile.index)
		local milestone = Config.IndexMilestones[profile.indexClaimed + 1]
		if milestone then
			bar.set(count / milestone, `{math.min(count, milestone)} / {milestone} discovered`)
			claim.set(`+{Format.number(milestone * Config.INDEX_GEMS)}, +2 tokens\n+5% power, +2% luck`, count >= milestone)
			claim.label.TextSize = 14
		else
			bar.set(1, "Every milestone claimed!")
			claim.set("Complete", false)
		end
		panel.info.Text = `{count}/{#Pets.Order} pets`
	end
	live(panel, { "index", "indexClaimed" }, refresh)
	panel.onOpen = function()
		refresh(true)
	end
end

local TIERS = { [0] = "Off", "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret", "Divine" }
local function settings()
	local panel = Kit.panel("Settings", { title = "Settings", icon = "gear", color = C.grey, size = UDim2.fromOffset(620, 620) })
	local list = Kit.scroll(panel.body, { gap = 8, size = UDim2.new(1, 0, 1, -96) })
	-- a list of choices makes a button that steps through them; without one it is an on/off switch
	local rows = {
		{ "autoRoll", "Roll automatically" },
		{ "autoFarm", "Pets fight automatically" },
		{ "autoEquip", "Equip stronger pets automatically" },
		{ "autoRelease", "Turn plain repeats into coins, up to", { 0, 1, 2, 3, 4 } },
		{ "cutscene", "Show a cutscene from", { 5, 6, 7, 8, 0 } },
		{ "otherPets", "Show other players' pets" },
		{ "trades", "Allow trade requests" },
		{ "sfx", "Sound effects" },
		{ "lowDetail", "Low detail, for slower devices" },
	}
	if Sound.hasMusic() then
		table.insert(rows, 8, { "music", "Music" })
	end
	local toggles = {}
	for order, entry in rows do
		local key, choices = entry[1], entry[3]
		local row = Kit.card(list, { name = key, size = UDim2.new(1, 0, 0, 50), order = order })
		Kit.label(row, { text = entry[2], height = 18, size = UDim2.new(1, -160, 1, 0), pos = UDim2.fromOffset(16, 0), align = LEFT })
		local function press()
			local now = State.profile.settings[key]
			if choices then
				State.fire("Setting", key, choices[(table.find(choices, now) or 0) % #choices + 1])
			else
				State.fire("Setting", key, not now)
			end
		end
		if choices then
			local button = Kit.button(row, { name = "Toggle", text = "", height = 17, size = UDim2.fromOffset(130, 40), anchor = Vector2.new(1, 0.5), pos = UDim2.new(1, -8, 0.5, 0), onClick = press })
			toggles[key] = function(value)
				button.set(TIERS[value], true, if value == 0 then C.grey else C.blue)
			end
		else
			local _, set = Kit.toggle(row, { name = "Toggle", anchor = Vector2.new(1, 0.5), pos = UDim2.new(1, -10, 0.5, 0), onClick = press })
			toggles[key] = set
		end
	end
	Kit.label(panel.body, { text = "Have a code?", height = 20, size = UDim2.new(1, 0, 0, 28), pos = UDim2.new(0, 4, 1, -90), align = LEFT })
	local box = Kit.field(panel.body, { hint = "Type it here", size = UDim2.new(1, -170, 0, 52), pos = UDim2.new(0, 0, 1, -56) })
	Kit.button(panel.body, {
		text = "Redeem",
		color = C.green,
		size = UDim2.fromOffset(156, 52),
		pos = UDim2.new(1, -156, 1, -56),
		onClick = function()
			State.fire("Redeem", box.Text)
			box.Text = ""
		end,
	})
	live(panel, { "settings" }, function()
		for key, draw in toggles do
			draw(State.profile.settings[key])
		end
	end)
end

local function dev()
	-- cheats for testing, only in Studio: one small button that opens the rest
	local root = Kit.screen("Dev", 2)
	local bar = Kit.make(
		"Frame",
		{ Name = "Tools", Visible = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -52), Size = UDim2.fromOffset(230, 216) },
		root
	)
	-- "Reveal" plays the scenes of the rare pets one after the other, a new pet each time; you don't get to keep them
	local step = 0
	local function reveal()
		local kind = step % 7
		local pet = { id = Pets.ByIsland[math.random(#Pets.ByIsland)][math.min(5 + kind, 8)], new = true }
		if kind == 4 then
			pet.id = Pets.Shop[math.random(#Pets.Shop)]
		elseif kind == 5 then
			pet.v = "Inverted"
		elseif kind == 6 then
			pet.s = "Huge"
		end
		step += 1
		RollBar.scene(pet)
	end
	Kit.button(root, {
		name = "Open",
		text = "DEV",
		height = 14,
		color = C.grey,
		size = UDim2.fromOffset(70, 30),
		anchor = Vector2.new(1, 1),
		pos = UDim2.new(1, -12, 1, -14),
		onClick = function()
			bar.Visible = not bar.Visible
		end,
	})
	Kit.make("UIGridLayout", {
		CellSize = UDim2.fromOffset(70, 30),
		CellPadding = UDim2.fromOffset(6, 6),
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, bar)
	for order, name in { "Coins", "Gems", "Tokens", "Shards", "Pets", "Island", "Giant", "Weather", "Meteor", "Trips", "Reveal", "Machines", "Reset" } do
		Kit.button(bar, {
			text = name,
			height = 14,
			color = C.grey,
			order = order,
			onClick = function()
				if name == "Reveal" then
					reveal()
				else
					State.fire("Dev", name)
				end
			end,
		})
	end
end

function ProgressPanels.start()
	islands()
	upgrades()
	rebirth()
	foundry()
	index()
	settings()
	if player:GetAttribute("Dev") then
		dev()
	end
end

return ProgressPanels
