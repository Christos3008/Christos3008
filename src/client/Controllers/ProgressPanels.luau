-- Islands, gem upgrades, rebirth, foundry, index, settings and dev panels.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local EggModel = require(ReplicatedStorage.Shared.EggModel)
local Format = require(ReplicatedStorage.Shared.Format)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Pets = require(ReplicatedStorage.Shared.Pets)
local Kit = require(script.Parent.Kit)
local State = require(script.Parent.State)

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
	local panel = Kit.panel("Islands", { title = "Islands", icon = "island", color = C.teal })
	local list = Kit.scroll(panel.body, { gap = 10 })
	local rows = {}
	for index, zone in Config.Zones do
		local row = Kit.card(list, { size = UDim2.new(1, 0, 0, 84), order = index, color = zone.color:Lerp(C.ink, 0.45) })
		local badge = Kit.card(row, { size = UDim2.fromOffset(60, 60), pos = UDim2.fromOffset(12, 12), color = zone.accent })
		Kit.label(badge, { text = tostring(index), height = 30 })
		Kit.label(row, { text = zone.name, height = 24, size = UDim2.fromOffset(400, 30), pos = UDim2.fromOffset(88, 10), align = LEFT })
		Kit.label(row, { text = zone.blurb, height = 16, font = Kit.Body, stroke = 0, size = UDim2.fromOffset(420, 24), pos = UDim2.fromOffset(88, 44), align = LEFT })
		for tier = 1, 3 do -- the three eggs waiting there
			local view = Kit.make("ViewportFrame", {
				Name = "Egg",
				BackgroundTransparency = 1,
				Ambient = Color3.fromRGB(180, 180, 200),
				LightDirection = Vector3.new(0.6, -1, 0.9),
				Size = UDim2.fromOffset(60, 70),
				Position = UDim2.new(1, -446 + tier * 50, 0, 7),
			}, row)
			EggModel.build((index - 1) * 3 + tier, CFrame.new(), 2.8).Parent = view
			view.CurrentCamera = Kit.make("Camera", { FieldOfView = 30, CFrame = CFrame.lookAt(Vector3.new(1.6, 1.3, -7), Vector3.zero) }, view)
		end
		rows[index] = Kit.button(row, {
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
	end
	live(panel, { "zone", "coins" }, function()
		for index, button in rows do
			local zone = Config.Zones[index]
			if index <= State.profile.zone then
				button.set("Teleport", true, C.blue)
				button.icon.Visible = false
			else
				button.set(`{Format.number(zone.cost)}`, index == State.profile.zone + 1 and State.profile.coins >= zone.cost, C.green)
			end
		end
		panel.info.Text = `{Format.number(State.profile.coins)} coins`
	end)
end

local UPGRADE_ICONS = { power = "sword", coins = "coin", luck = "clover", crit = "star", tap = "paw", speed = "arrow", storage = "bag", slots = "paw", hatch = "egg" }
local TONES = { C.red, C.gold, C.green, C.purple, C.pink, C.teal, C.blue }
local function upgrades()
	local panel = Kit.panel("Upgrades", { title = "Gem Upgrades", icon = "arrow", color = C.blue })
	local list = Kit.scroll(panel.body, { cell = UDim2.fromOffset(266, 146) })
	local tiles = {}
	for index, def in Config.Upgrades do
		local card = Kit.card(list, { order = index })
		local plate = Kit.make("Frame", { BackgroundColor3 = TONES[(index - 1) % #TONES + 1], Size = UDim2.fromOffset(58, 58), Position = UDim2.fromOffset(10, 10) }, card)
		Kit.corner(plate, 16)
		Kit.stroke(plate, 3)
		Kit.shade(plate)
		Kit.icon(plate, UPGRADE_ICONS[def.id] or "star", { size = UDim2.fromScale(1, 1) })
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
	live(panel, { "upgrades", "gems" }, function()
		for _, update in tiles do
			update(State.profile)
		end
		panel.info.Text = `{Format.number(State.profile.gems)} gems`
	end)
end

local function rebirth()
	local panel = Kit.panel("Rebirth", { title = "Rebirth", icon = "star", color = C.gold, size = UDim2.fromOffset(660, 480) })
	Kit.icon(panel.body, "star", { size = UDim2.fromOffset(150, 150), anchor = Vector2.new(0.5, 0), pos = UDim2.new(0.5, 0, 0, -6) })
	local headline = Kit.label(panel.body, { height = 34, stroke = 3, size = UDim2.new(1, 0, 0, 42), pos = UDim2.fromOffset(0, 138) })
	local reward = Kit.label(panel.body, { height = 20, color = C.gold, size = UDim2.new(1, 0, 0, 28), pos = UDim2.fromOffset(0, 180) })
	for i, entry in { { "You lose", "Coins, islands, foundry", C.red }, { "You keep", "Pets, gems, upgrades, skills", C.green } } do
		local card = Kit.card(panel.body, { color = entry[3]:Lerp(C.ink, 0.35), size = UDim2.new(0.5, -8, 0, 66), pos = UDim2.new((i - 1) * 0.5, (i - 1) * 8, 0, 218) })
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
				Kit.confirm("Rebirth now? Your coins, islands and foundry reset, and everything you earn is multiplied from then on.", "Rebirth!", function()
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
	local panel = Kit.panel("Foundry", { title = "Foundry", icon = "factory", color = C.gold })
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
	local panel = Kit.panel("Index", { title = "Pet Index", icon = "book", color = C.green, size = UDim2.fromOffset(1010, 610) })
	local zoneIndex, tier = 1, 1 -- zone 9 = exclusives
	local refresh
	local islandTabs, eggTabs = {}, {}
	for i = 1, 9 do
		local zone = Config.Zones[i]
		islandTabs[i] = Kit.button(panel.body, {
			text = if zone then zone.name else "Exclusive",
			height = 16,
			color = C.card,
			size = UDim2.fromOffset(156, 48),
			pos = UDim2.fromOffset(2, (i - 1) * 57),
			onClick = function()
				zoneIndex = i
				refresh()
			end,
		})
	end
	for i = 1, 3 do
		eggTabs[i] = Kit.button(panel.body, {
			text = "",
			height = 18,
			color = C.card,
			size = UDim2.fromOffset(262, 44),
			pos = UDim2.fromOffset(174 + (i - 1) * 270, 0),
			onClick = function()
				tier = i
				refresh()
			end,
		})
	end
	local grid = Kit.make("Frame", { Name = "Grid", BackgroundTransparency = 1, Size = UDim2.new(1, -172, 0, 400), Position = UDim2.fromOffset(172, 56) }, panel.body)
	Kit.make(
		"UIGridLayout",
		{ CellSize = UDim2.fromOffset(107, 124), CellPadding = UDim2.fromOffset(9, 9), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder },
		grid
	)
	local bar = Kit.bar(panel.body, { size = UDim2.new(1, -420, 0, 34), pos = UDim2.new(0, 176, 1, -44), color = C.green, height = 17 })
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
	function refresh()
		local profile = State.profile
		local list = {}
		if zoneIndex <= 8 then
			list = Pets.ByEgg[(zoneIndex - 1) * 3 + tier]
		else
			for _, id in Pets.Order do
				if Pets.Defs[id].rarity == "Exclusive" then
					table.insert(list, id)
				end
			end
		end
		for i, tab in islandTabs do
			tab.set(tab.label.Text, true, if i == zoneIndex then C.green else C.card)
		end
		for i, tab in eggTabs do
			tab.frame.Visible = zoneIndex <= 8
			if zoneIndex <= 8 then
				local egg = (zoneIndex - 1) * 3 + i
				local have = 0
				for _, id in Pets.ByEgg[egg] do
					have += if profile.index[id] then 1 else 0
				end
				tab.set(`{Config.eggName(egg)}  {have}/20`, true, if i == tier then C.blue else C.card)
			end
		end
		Kit.clear(grid)
		for order, id in list do
			local known = profile.index[id]
			Kit.petCard(grid, { id = id }, { order = order, hidden = not known, text = if known then id else "???", tag = Pets.Defs[id].rarity }).Label.TextScaled = known ~= nil and #id > 10
		end
		local found = Formulas.indexCount(profile.index)
		local milestone = Config.IndexMilestones[profile.indexClaimed + 1]
		if milestone then
			bar.set(found / milestone, `{math.min(found, milestone)} / {milestone} discovered`)
			claim.set(`+{milestone * 4}, +2 tokens\n+5% power`, found >= milestone)
		else
			bar.set(1, "Every milestone claimed!")
			claim.set("Complete", false)
		end
		panel.info.Text = `{found}/{#Pets.Order} pets`
	end
	live(panel, { "index", "indexClaimed" }, refresh)
end

local function settings()
	local panel = Kit.panel("Settings", { title = "Settings", icon = "gear", color = C.grey, size = UDim2.fromOffset(560, 480) })
	local names = { { "sfx", "Sound effects" }, { "autoFarm", "Pets attack automatically" }, { "otherPets", "Show other players' pets" }, { "trades", "Allow trade requests" } }
	local toggles = {}
	for order, entry in names do
		local row = Kit.card(panel.body, { size = UDim2.new(1, 0, 0, 56), pos = UDim2.fromOffset(0, (order - 1) * 64) })
		Kit.label(row, { text = entry[2], height = 20, size = UDim2.new(1, -140, 1, 0), pos = UDim2.fromOffset(16, 0), align = LEFT })
		toggles[entry[1]] = Kit.button(row, {
			text = "",
			size = UDim2.fromOffset(90, 40),
			pos = UDim2.new(1, -102, 0, 8),
			onClick = function()
				State.fire("Setting", entry[1], not State.profile.settings[entry[1]])
			end,
		})
	end
	Kit.label(panel.body, { text = "Have a code?", height = 20, size = UDim2.new(1, 0, 0, 28), pos = UDim2.fromOffset(4, 272), align = LEFT })
	local box = Kit.make("TextBox", {
		BackgroundColor3 = C.ink,
		Text = "",
		PlaceholderText = "Type it here",
		TextColor3 = C.white,
		FontFace = Kit.Title,
		TextSize = 22,
		ClearTextOnFocus = false,
		Size = UDim2.new(1, -170, 0, 52),
		Position = UDim2.fromOffset(0, 306),
	}, panel.body)
	Kit.corner(box, 12)
	Kit.button(panel.body, {
		text = "Redeem",
		color = C.green,
		size = UDim2.fromOffset(156, 52),
		pos = UDim2.new(1, -156, 0, 306),
		onClick = function()
			State.fire("Redeem", box.Text)
			box.Text = ""
		end,
	})
	live(panel, { "settings" }, function()
		for key, toggle in toggles do
			local on = State.profile.settings[key]
			toggle.set(if on then "ON" else "OFF", true, if on then C.green else C.red)
		end
	end)
end

local function dev()
	local root = Kit.screen("Dev", 2)
	local bar = Kit.make("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -14), Size = UDim2.fromOffset(230, 160) }, root)
	Kit.make("UIGridLayout", {
		CellSize = UDim2.fromOffset(70, 30),
		CellPadding = UDim2.fromOffset(6, 6),
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, bar)
	for order, name in { "Coins", "Gems", "Tokens", "Pets", "Weather", "Meteor", "Reset" } do
		Kit.button(bar, {
			text = name,
			height = 14,
			color = C.grey,
			order = order,
			onClick = function()
				State.fire("Dev", name)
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
