-- Islands, gem upgrades, rebirth + talents, foundry, index, settings, store and dev panels.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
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
	local panel = Kit.panel("Islands", { title = "Islands", icon = "🏝️", color = C.teal })
	local list = Kit.scroll(panel.body, { gap = 10 })
	local rows = {}
	for index, zone in Config.Zones do
		local row = Kit.card(list, { size = UDim2.new(1, 0, 0, 84), order = index, color = zone.color:Lerp(C.ink, 0.45) })
		local badge = Kit.card(row, { size = UDim2.fromOffset(60, 60), pos = UDim2.fromOffset(12, 12), color = zone.accent })
		Kit.label(badge, { text = tostring(index), height = 30 })
		Kit.label(row, { text = zone.name, height = 24, size = UDim2.fromOffset(400, 30), pos = UDim2.fromOffset(88, 10), align = LEFT })
		Kit.label(row, { text = zone.blurb, height = 15, font = Kit.Body, stroke = 0, size = UDim2.fromOffset(420, 24), pos = UDim2.fromOffset(88, 44), align = LEFT })
		rows[index] = Kit.button(row, {
			text = "",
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
			else
				button.set(`🔒 {Format.number(zone.cost)}`, index == State.profile.zone + 1 and State.profile.coins >= zone.cost, C.green)
			end
		end
		panel.info.Text = `🪙 {Format.number(State.profile.coins)}`
	end)
end

-- Shared by gem upgrades and talents.
local function shopGrid(parent, defs, remote, icon)
	local tiles = {}
	for index, def in defs do
		local card = Kit.card(parent, { order = index })
		Kit.label(card, { text = def.icon, height = 32, stroke = 0, size = UDim2.fromOffset(50, 46), pos = UDim2.fromOffset(6, 4) })
		Kit.label(card, { text = def.name, height = 18, size = UDim2.new(1, -64, 0, 24), pos = UDim2.fromOffset(58, 6), align = LEFT })
		Kit.label(card, { text = def.text, height = 13, font = Kit.Body, color = C.soft, stroke = 0, size = UDim2.new(1, -64, 0, 18), pos = UDim2.fromOffset(58, 30), align = LEFT })
		local level = Kit.bar(card, { size = UDim2.new(1, -150, 0, 22), pos = UDim2.new(0, 12, 1, -40), color = C.gold })
		local button = Kit.button(card, {
			text = "",
			color = C.green,
			height = 18,
			size = UDim2.fromOffset(116, 40),
			pos = UDim2.new(1, -126, 1, -49),
			onClick = function()
				State.fire(remote, def.id)
			end,
		})
		tiles[index] = function(levels, money)
			local owned = levels[def.id] or 0
			level.set(owned / def.max, `{owned}/{def.max}`)
			if owned >= def.max then
				button.set("MAX", false)
			else
				local cost = Formulas.upgradeCost(def, owned)
				button.set(`{icon} {Format.number(cost)}`, money >= cost)
			end
		end
	end
	return function(levels, money)
		for _, update in tiles do
			update(levels, money)
		end
	end
end

local function upgrades()
	local panel = Kit.panel("Upgrades", { title = "Gem Upgrades", icon = "💎", color = C.blue })
	local update = shopGrid(Kit.scroll(panel.body, { cell = UDim2.fromOffset(266, 142) }), Config.Upgrades, "BuyUpgrade", "💎")
	live(panel, { "upgrades", "gems" }, function()
		update(State.profile.upgrades, State.profile.gems)
		panel.info.Text = `💎 {Format.number(State.profile.gems)}`
	end)
end

local function rebirth()
	local panel = Kit.panel("Rebirth", { title = "Rebirth", icon = "🌟", color = C.purple })
	local top = Kit.card(panel.body, { size = UDim2.new(1, 0, 0, 142), color = C.cardDark })
	local headline = Kit.label(top, { height = 22, size = UDim2.new(1, -250, 0, 28), pos = UDim2.fromOffset(16, 8), align = LEFT })
	Kit.label(top, {
		text = "Resets coins, islands and foundry.\nKeeps pets, gems, upgrades and talents.",
		height = 15,
		font = Kit.Body,
		color = C.soft,
		stroke = 0,
		size = UDim2.new(1, -250, 0, 40),
		pos = UDim2.fromOffset(16, 42),
		align = LEFT,
	})
	local bar = Kit.bar(top, { size = UDim2.new(1, -32, 0, 28), pos = UDim2.fromOffset(16, 98), color = C.purple, height = 17 })
	local button = Kit.button(top, {
		text = "",
		color = C.purple,
		height = 22,
		size = UDim2.fromOffset(200, 66),
		pos = UDim2.new(1, -216, 0, 18),
		onClick = function()
			if State.profile.coins >= Formulas.rebirthCost(State.profile.rebirths) then
				Kit.confirm("Rebirth now? Your coins, islands and foundry reset, and everything you earn is multiplied from then on.", "Rebirth!", function()
					State.fire("Rebirth")
				end)
			end
		end,
	})
	local update = shopGrid(Kit.scroll(panel.body, { cell = UDim2.fromOffset(266, 142), size = UDim2.new(1, 0, 1, -152), pos = UDim2.fromOffset(0, 152) }), Config.Talents, "BuyTalent", "🌟")
	live(panel, { "talents", "tokens", "coins", "rebirths" }, function()
		local profile = State.profile
		local cost = Formulas.rebirthCost(profile.rebirths)
		headline.Text = `x{Formulas.rebirthMult(profile.rebirths)} → x{Formulas.rebirthMult(profile.rebirths + 1)} everything, +{Formulas.rebirthTokens(profile.rebirths)} 🌟`
		bar.set(profile.coins / cost, `{Format.number(profile.coins)} / {Format.number(cost)} coins`)
		button.set("Rebirth", profile.coins >= cost)
		update(profile.talents, profile.tokens)
		panel.info.Text = `🌟 {profile.tokens} Star Tokens`
	end)
end

local function foundry()
	local panel = Kit.panel("Foundry", { title = "Foundry", icon = "🏭", color = C.gold })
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
		local info = Kit.label(row, { height = 14, font = Kit.Body, color = C.soft, stroke = 0, size = UDim2.fromOffset(460, 22), pos = UDim2.fromOffset(74, 38), align = LEFT })
		local button = Kit.button(row, {
			text = "",
			size = UDim2.fromOffset(180, 48),
			anchor = Vector2.new(1, 0.5),
			pos = UDim2.new(1, -12, 0.5, 0),
			onClick = function()
				State.fire("BuyMachine", index)
			end,
		})
		rows[index] = function(profile, stats)
			local level = profile.machines[tostring(index)] or 0
			local unlocked = index == 1 or profile.machines[tostring(index - 1)] ~= nil
			local cost = Formulas.machineCost(index, level)
			local now = Formulas.machineIncome(index, level) * stats.foundry
			local after = Formulas.machineIncome(index, level + 1) * stats.foundry
			name.Text = if level > 0 then `{def.name}  Lv. {level}` else def.name
			if level >= Config.Foundry.MAX_LEVEL then
				info.Text = `{Format.number(now)}/s`
				button.set("MAX", false)
			elseif not unlocked then
				info.Text = "Build the previous machine first"
				button.set(`🔒 {Format.number(cost)}`, false)
			else
				local toNext = Config.Foundry.MILESTONE - level % Config.Foundry.MILESTONE
				info.Text = if level == 0 then `Earns {Format.number(after)}/s` else `{Format.number(now)}/s → {Format.number(after)}/s   (x2 in {toNext} level{if toNext == 1 then "" else "s"})`
				button.set(`{if level == 0 then "Build" else "Upgrade"} 🪙 {Format.number(cost)}`, profile.coins >= cost, if level == 0 then C.green else C.blue)
				button.label.TextSize = 17
			end
		end
	end
	live(panel, { "machines", "coins", "foundryStored", "rebirths", "talents" }, function()
		local stats = State.stats()
		for _, update in rows do
			update(State.profile, stats)
		end
		income.Text = `+{Format.number(Formulas.foundryIncome(State.profile, stats))}/s   Stored: 🪙 {Format.number(State.profile.foundryStored)}`
		panel.info.Text = `🪙 {Format.number(State.profile.coins)}`
	end)
end

local function index()
	local panel = Kit.panel("Index", { title = "Pet Index", icon = "📖", color = C.green })
	local page = 1
	local pages = #Config.Zones + 1
	local title = Kit.label(panel.body, { height = 26, size = UDim2.new(1, -140, 0, 46), pos = UDim2.fromOffset(70, 0) })
	local grid = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 340), Position = UDim2.fromOffset(0, 54) }, panel.body)
	Kit.make(
		"UIGridLayout",
		{ CellSize = UDim2.fromOffset(190, 160), CellPadding = UDim2.fromOffset(16, 12), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder },
		grid
	)
	local bar = Kit.bar(panel.body, { size = UDim2.new(1, -230, 0, 34), pos = UDim2.new(0, 6, 1, -42), color = C.green, height = 17 })
	local claim = Kit.button(panel.body, {
		text = "",
		color = C.gold,
		height = 17,
		size = UDim2.fromOffset(200, 48),
		pos = UDim2.new(1, -206, 1, -50),
		onClick = function()
			State.fire("ClaimIndex")
		end,
	})
	local function refresh()
		local profile = State.profile
		local zone = Config.Zones[page]
		title.Text = if zone then zone.name else "Titan Meteor"
		Kit.clear(grid)
		for order, id in Pets.Order do
			local def = Pets.Defs[id]
			if def.zone == (if zone then page else 0) then
				local known = profile.index[id]
				local card = Kit.petCard(grid, { id = id }, { order = order, hidden = not known, text = if known then id else "???" })
				Kit.label(card, { text = def.rarity, height = 15, color = Config.Rarities[def.rarity].color:Lerp(C.white, 0.35), size = UDim2.new(1, 0, 0, 18), pos = UDim2.fromOffset(0, 4), z = 3 })
			end
		end
		local found = Formulas.indexCount(profile.index)
		local milestone = Config.IndexMilestones[profile.indexClaimed + 1]
		if milestone then
			bar.set(found / milestone, `{math.min(found, milestone)} / {milestone} discovered`)
			claim.set(`+{milestone * 10} 💎  +5% ⚔️`, found >= milestone)
		else
			bar.set(1, "Every milestone claimed!")
			claim.set("Complete", false)
		end
		panel.info.Text = `{found}/{#Pets.Order} pets`
	end
	local function turn(by)
		return function()
			page = (page - 1 + by) % pages + 1
			refresh()
		end
	end
	Kit.button(panel.body, { text = "◀", color = C.blue, size = UDim2.fromOffset(56, 44), onClick = turn(-1) })
	Kit.button(panel.body, { text = "▶", color = C.blue, size = UDim2.fromOffset(56, 44), pos = UDim2.new(1, -56, 0, 0), onClick = turn(1) })
	live(panel, { "index", "indexClaimed" }, refresh)
end

local function settings()
	local panel = Kit.panel("Settings", { title = "Settings", icon = "⚙️", color = C.grey, size = UDim2.fromOffset(560, 480) })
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

local function store()
	local panel = Kit.panel("Store", { title = "Store", icon = "🛒", color = C.pink, size = UDim2.fromOffset(620, 420) })
	local list = Kit.scroll(panel.body, {})
	local buttons = {}
	for order, pass in Config.Passes do
		if pass.id > 0 then
			local row = Kit.card(list, { size = UDim2.new(1, 0, 0, 84), order = order })
			Kit.label(row, { text = `{pass.icon} {pass.name}`, height = 24, size = UDim2.new(1, -180, 0, 34), pos = UDim2.fromOffset(16, 10), align = LEFT })
			Kit.label(row, { text = pass.text, height = 14, font = Kit.Body, color = C.soft, stroke = 0, size = UDim2.new(1, -180, 0, 24), pos = UDim2.fromOffset(16, 46), align = LEFT })
			buttons[pass] = Kit.button(row, {
				text = "",
				size = UDim2.fromOffset(140, 52),
				pos = UDim2.new(1, -154, 0, 16),
				onClick = function()
					MarketplaceService:PromptGamePassPurchase(player, pass.id)
				end,
			})
		end
	end
	panel.onOpen = function()
		for pass, button in buttons do
			local owned = player:GetAttribute(`Pass_{pass.key}`)
			button.set(if owned then "Owned" else "Get", not owned)
		end
	end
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
	store()
	if player:GetAttribute("Dev") then
		dev()
	end
end

return ProgressPanels
