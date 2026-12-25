-- Always-visible interface: currencies, menu, quest tracker, event timers, potions and notifications.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SocialService = game:GetService("SocialService")
local StarterGui = game:GetService("StarterGui")
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Skills = require(ReplicatedStorage.Shared.Skills)
local StarPass = require(ReplicatedStorage.Shared.StarPass)
local AwardsPanel = require(script.Parent.AwardsPanel)
local CharmPanel = require(script.Parent.CharmPanel)
local Expeditions = require(script.Parent.Expeditions)
local Kit = require(script.Parent.Kit)
local Meshes = require(script.Parent.Meshes)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)
local StorePanel = require(script.Parent.StorePanel)

local Hud = {}
local C = Kit.Colors
local make = Kit.make
local rgb = Color3.fromRGB
local player = Players.LocalPlayer
Hud.coinTarget = nil
-- Everything that announces itself at the top of the screen, in one column.
Hud.stack = make("Frame", { Name = "Feed", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 64), Size = UDim2.fromOffset(640, 300) })
make("UIListLayout", { Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, Hud.stack)

local function currency(parent, icon, color, order, onPlus)
	local pill = make("Frame", { Name = icon, BackgroundColor3 = Kit.deep(color, 0.78), BackgroundTransparency = 0.08, Size = UDim2.fromOffset(196, 44), LayoutOrder = order }, parent)
	Kit.corner(pill, 22)
	Kit.stroke(pill, 3, Kit.deep(color, 0.9))
	Kit.rim(pill, 22, 3, color, 0.15)
	Kit.icon(pill, icon, { size = UDim2.fromOffset(64, 64), pos = UDim2.fromOffset(-18, -11), rotation = -6, z = 3 })
	if onPlus then
		Kit.button(pill, {
			name = "Plus",
			text = "+",
			height = 25,
			color = C.green,
			radius = 12,
			size = UDim2.fromOffset(34, 35),
			anchor = Vector2.new(1, 0.5),
			pos = UDim2.new(1, -6, 0.5, 0),
			z = 3,
			onClick = onPlus,
		})
	end
	local label = Kit.label(pill, {
		text = "0",
		height = 25,
		stroke = 3,
		edge = Kit.deep(color, 0.88),
		color = color:Lerp(C.white, 0.72),
		size = UDim2.new(1, if onPlus then -92 else -56, 1, 0),
		pos = UDim2.fromOffset(50, 0),
		align = Enum.TextXAlignment.Left,
	})
	local scale = make("UIScale", {}, pill)
	local shown, goal, running = 0, 0, false
	-- what just came in rises out of the pill, added up while it keeps coming
	local gain, sum, fades = nil, 0, 0
	local function rise(amount)
		sum += amount
		fades = os.clock() + 1.1
		if gain then
			gain.Text = `+{Format.number(sum)}`
			return
		end
		gain = Kit.label(pill, {
			name = "Gain",
			text = `+{Format.number(sum)}`,
			height = 18,
			stroke = 3,
			edge = Kit.deep(color, 0.88),
			color = color:Lerp(C.white, 0.4),
			size = UDim2.new(1, -40, 0, 22),
			pos = UDim2.new(0, 50, 1, -8),
			align = Enum.TextXAlignment.Left,
			z = 4,
		})
		Kit.tween(gain, { Position = UDim2.new(0, 50, 1, 5) })
		task.spawn(function()
			while os.clock() < fades do
				task.wait(0.15)
			end
			local old = gain
			gain, sum = nil, 0
			Kit.tween(old, { TextTransparency = 1 }, TweenInfo.new(0.25))
			Kit.tween(old.UIStroke, { Transparency = 1 }, TweenInfo.new(0.25))
			task.wait(0.3)
			old:Destroy()
		end)
	end
	return pill,
		function(value, quiet)
			if value > goal then
				scale.Scale = 1.09
				Kit.tween(scale, { Scale = 1 })
				if goal > 0 and not quiet and value - goal > goal * 0.0005 then
					rise(value - goal)
				end
			end
			goal = value
			if not running then
				running = true
				task.spawn(function()
					while math.abs(goal - shown) > math.max(0.5, goal * 0.002) do
						shown += (goal - shown) * 0.35
						label.Text = Format.number(shown)
						task.wait(0.04)
					end
					shown = goal
					label.Text = Format.number(goal)
					running = false
				end)
			end
		end
end

-- Every window that can be opened from the screen. The first eight stand on the left, the rest wait behind "Menu".
-- { window, icon, colour, title, what it is for }
local MAIN = 7
local MENU = {
	{ "Pets", "paw", C.pink, "Pets", "Equip, fuse and enchant" },
	{ "Skills", "tree", C.blue, "Skills", "Spend Star Tokens" },
	{ "Upgrades", "arrow", C.gold, "Upgrades", "Forever, for gems" },
	{ "Islands", "island", C.teal, "Islands", "Travel and unlock" },
	{ "Rewards", "gift", C.red, "Rewards", "Daily gifts and quests" },
	{ "Rebirth", "star", C.purple, "Rebirth", "Start over, stronger" },
	{ "Store", "cart", C.green, "Store", "Passes and packs" },
	{ "Foundry", "factory", C.red, "Foundry", "Coins while you sleep" },
	{ "Index", "book", C.green, "Pet Index", "Every pet you found" },
	{ "Fishing", "fish", C.blue, "Fishing", "Rods and the fish log" },
	{ "Charms", "charm", C.purple, "Charms", "Forge and wear jewels" },
	{ "Trips", "boat", C.teal, "Expeditions", "Spare pets bring loot" },
	{ "Races", "flag", C.blue, "Races", "Rings, medals, records" },
	{ "Awards", "trophy", C.gold, "Awards", "Achievements and titles" },
	{ "Star", "star", C.gold, "Star Pass", "A reward each level" },
	{ "Trade", "trade", C.teal, "Trade", "Swap pets with others" },
	{ "Style", "crown", C.pink, "Style", "Boards, trails, auras" },
	{ "Rolls", "dice", C.purple, "Odds", "What this island holds" },
	{ "Settings", "gear", C.grey, "Settings", "Sound, codes and more" },
}

-- the window that helps with a quest of this kind; the arrow on the ground does the rest
local HELP = {
	upgrade = "Upgrades",
	equipped = "Pets",
	fuse = "Pets",
	enchant = "Pets",
	machines = "Foundry",
	machineLevel = "Foundry",
	zone = "Islands",
	mastery = "Islands",
	stars = "Islands",
	chest = "Islands",
	rebirth = "Rebirth",
	talent = "Skills",
	index = "Index",
	charm = "Charms",
	charms = "Charms",
	race = "Races",
	medals = "Races",
	fish = "Fishing",
	fishkinds = "Fishing",
	sail = "Trips",
	trip = "Trips",
	cards = "Trips",
}

local function canClaimSomething()
	local profile = State.profile
	if profile.streak.day < State.now() // 86400 then
		return true
	end
	for _, entry in profile.daily.quests do
		if not entry.claimed and entry.progress >= Config.DailyQuests[entry.id].goal then
			return true
		end
	end
	local minutes = (State.now() - (player:GetAttribute("JoinedAt") or State.now())) / 60
	for index, gift in Config.Gifts do
		if minutes >= gift.minutes and not player:GetAttribute(`Gift{index}`) then
			return true
		end
	end
	return false
end

function Hud.start()
	-- The built-in player list would cover the quest tracker; the hub has leaderboards instead.
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	local root = Kit.screen("Hud", 1, 580)

	local top = make("Frame", { Name = "Top", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.fromOffset(700, 50) }, root)
	make(
		"UIListLayout",
		{ FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 26), SortOrder = Enum.SortOrder.LayoutOrder },
		top
	)
	local coinPill, setCoins = currency(top, "coin", C.gold, 1)
	local _, setGems = currency(
		top,
		"gem",
		C.blue,
		2,
		if StorePanel.available()
			then function()
				StorePanel.open("Gems")
			end
			else nil
	)
	local _, setPower = currency(top, "sword", C.red, 3)
	Hud.coinTarget = coinPill
	State.watch({ "coins" }, function()
		setCoins(State.profile.coins)
	end)
	State.watch({ "gems" }, function()
		setGems(State.profile.gems)
	end)
	local function power()
		setPower(player:GetAttribute("Power") or 0)
	end
	player:GetAttributeChangedSignal("Power"):Connect(power)
	power()

	-- menu
	local menu = make("Frame", { Name = "Menu", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.45, 0), Size = UDim2.fromOffset(178, 384) }, root)
	make("UIGridLayout", { CellSize = UDim2.fromOffset(84, 88), CellPadding = UDim2.fromOffset(8, 10), SortOrder = Enum.SortOrder.LayoutOrder }, menu)
	local dots = {}
	local more = Kit.panel("Menu", { title = "Menu", icon = "bag", color = C.purple, size = UDim2.fromOffset(1110, 454) })
	local shelf = make("Frame", { Name = "Shelf", BackgroundTransparency = 1, Size = UDim2.new(1, -12, 1, -6), Position = UDim2.fromOffset(6, 8) }, more.body)
	make("UIGridLayout", { CellSize = UDim2.fromOffset(164, 168), CellPadding = UDim2.fromOffset(13, 13), SortOrder = Enum.SortOrder.LayoutOrder }, shelf)
	local hidden = {} -- windows whose dot also lights up the menu button
	for index, entry in MENU do
		local name = entry[1]
		if name == "Store" and not StorePanel.available() then
			continue
		end
		local function open()
			Kit.panels[name].toggle()
		end
		if index <= MAIN then
			local _, dot = Kit.tile(menu, { name = name, text = entry[4], icon = entry[2], color = entry[3], order = index, onClick = open })
			dots[name] = { dot }
		else
			local card = Kit.card(shelf, { name = name, color = entry[3]:Lerp(C.panel, 0.55), order = index })
			local tile, dot = Kit.tile(card, {
				name = "Open",
				text = entry[4],
				icon = entry[2],
				color = entry[3],
				side = 96,
				height = 21,
				anchor = Vector2.new(0.5, 0),
				pos = UDim2.new(0.5, 0, 0, 18),
				onClick = open,
			})
			tile.Size = UDim2.fromOffset(150, 116)
			Kit.label(card, { text = entry[5], height = 14, font = Kit.Body, stroke = 0, color = C.soft, size = UDim2.new(1, -10, 0, 20), pos = UDim2.new(0, 5, 1, -30) })
			dots[name] = { dot }
			table.insert(hidden, name)
		end
	end
	local _, moreDot = Kit.tile(menu, { name = "Menu", icon = "bag", color = C.grey, order = 99, onClick = more.toggle })
	local function mark(name, on)
		if dots[name] then
			dots[name][1].Visible = on
		end
	end

	local gear = Kit.button(root, {
		name = "Settings",
		text = "",
		color = C.grey,
		size = UDim2.fromOffset(48, 48),
		anchor = Vector2.new(1, 0),
		pos = UDim2.new(1, -12, 0, 6),
		onClick = function()
			Kit.panels.Settings.toggle()
		end,
	})
	Kit.icon(gear.frame, "gear", { size = UDim2.fromOffset(42, 42), anchor = Vector2.new(0.5, 0.5), pos = UDim2.new(0.5, 0, 0.5, -3), z = 3 })

	-- right column: quest, events, potions
	local right = make("Frame", { Name = "Right", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 66), Size = UDim2.fromOffset(290, 420) }, root)
	make("UIListLayout", { Padding = UDim.new(0, 9), HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder }, right)
	local quest =
		make("TextButton", { Name = "Quest", Text = "", AutoButtonColor = false, BackgroundColor3 = C.ink, BackgroundTransparency = 0.22, Size = UDim2.fromOffset(290, 118), LayoutOrder = 1 }, right)
	Kit.corner(quest, 20)
	local questStroke = Kit.stroke(quest, 3, C.gold)
	make("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0, 0.55) }, questStroke)
	local flag = make("Frame", { Name = "Flag", BackgroundColor3 = C.gold, Position = UDim2.fromOffset(28, -9), Size = UDim2.fromOffset(88, 24), ZIndex = 2 }, quest)
	Kit.corner(flag, 10)
	Kit.stroke(flag, 2.6, Kit.deep(C.gold, 0.82))
	Kit.shade(flag)
	Kit.label(flag, { text = "QUEST", height = 16, edge = Kit.deep(C.gold, 0.78), z = 2 })
	Kit.icon(quest, "book", { size = UDim2.fromOffset(48, 48), pos = UDim2.fromOffset(-14, -18), rotation = -10, z = 3 })
	local questReward = Kit.label(quest, { height = 18, color = rgb(150, 224, 255), size = UDim2.new(1, -52, 0, 22), pos = UDim2.fromOffset(12, 5), align = Enum.TextXAlignment.Right })
	Kit.icon(quest, "gem", { size = UDim2.fromOffset(28, 28), pos = UDim2.new(1, -36, 0, 2), z = 3 })
	local questText = Kit.label(quest, { height = 20, size = UDim2.new(1, -28, 0, 24), pos = UDim2.fromOffset(14, 20), align = Enum.TextXAlignment.Left })
	local questHint = Kit.label(quest, {
		height = 14,
		font = Kit.Body,
		color = C.soft,
		stroke = 0,
		wrap = true,
		size = UDim2.new(1, -28, 0, 36),
		pos = UDim2.fromOffset(14, 45),
		align = Enum.TextXAlignment.Left,
		valign = Enum.TextYAlignment.Top,
	})
	local questBar = Kit.bar(quest, { size = UDim2.new(1, -66, 0, 24), pos = UDim2.new(0, 14, 1, -33), color = C.green })
	local go = make("Frame", { Name = "Go", BackgroundColor3 = C.green, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -6), Size = UDim2.fromOffset(32, 32), ZIndex = 3 }, quest)
	Kit.corner(go, 16)
	Kit.stroke(go, 2.6, Kit.deep(C.green, 0.8))
	Kit.shade(go)
	Kit.icon(go, "arrow", { size = UDim2.fromOffset(24, 24), anchor = Vector2.new(0.5, 0.5), pos = UDim2.fromScale(0.5, 0.5), rotation = 90, z = 4 })
	local questScale = make("UIScale", {}, quest)
	quest.Activated:Connect(function()
		local def = Config.MainQuests[State.profile.main]
		if def and State.profile.mainProgress < def.goal then
			local panel = Kit.panels[HELP[def.kind] :: any]
			if panel then
				panel.open()
			elseif def.kind == "ride" then
				State.fire("Ride")
			elseif def.kind == "meteor" and (workspace:GetAttribute("MeteorEnds") or 0) > State.now() then
				State.fire("Teleport", "meteor")
			else
				Kit.tween(questScale, { Scale = 1.06 }, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 1, true))
				Sound.play("tab")
			end
			return
		end
		State.fire("ClaimMain")
	end)
	local wasDone = false
	State.watch({ "main", "mainProgress" }, function()
		local def = Config.MainQuests[State.profile.main]
		if not def then
			quest.Visible = false
			return
		end
		quest.Visible = true
		local done = State.profile.mainProgress >= def.goal
		questText.Text = def.text
		questHint.Text = def.hint or "Keep going, you're getting stronger!"
		questReward.Text = `+{Format.number(def.gems)}`
		questBar.set(State.profile.mainProgress / def.goal, if done then "TAP TO CLAIM!" else `{Format.number(State.profile.mainProgress)} / {Format.number(def.goal)}`)
		questStroke.Color = if done then C.green else C.gold
		quest.BackgroundColor3 = if done then Kit.deep(C.green, 0.62) else C.ink
		if done and not wasDone then
			questScale.Scale = 1.12
			Kit.tween(questScale, { Scale = 1 }, TweenInfo.new(0.5, Enum.EasingStyle.Elastic))
			Sound.play("good")
		end
		wasDone = done
	end)

	-- things going on right now: small pills that only show when they matter
	local function eventRow(name, order, icon, onClick)
		local row, label, set = Kit.chip(right, { name = name, icon = icon, order = order, tall = 34 })
		if onClick then
			make("TextButton", { Name = "Tap", Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 4 }, row).Activated:Connect(onClick)
		end
		return row, label, set
	end
	local meteorRow, _, meteorText = eventRow("Meteor", 2, "meteor", function()
		State.fire("Teleport", "meteor")
	end)
	local boatRow, _, boatText = eventRow("Boat", 3, "boat", function()
		Kit.panels.Trips.open()
	end)
	boatRow.BackgroundColor3 = Kit.deep(C.green, 0.45)
	local weatherRow, _, weatherText = eventRow("Weather", 4, "island")
	local luckRow, _, luckText = eventRow("Luck", 5, "clover")
	local coinsRow, _, coinsText = eventRow("Coins", 6, "coin")
	local _, _, friendText = eventRow("Friends", 7, "paw", function()
		pcall(function()
			if SocialService:CanSendGameInviteAsync(player) then
				SocialService:PromptGameInvite(player)
			end
		end)
	end)

	local potionRow = make("Frame", { Name = "Potions", BackgroundTransparency = 1, Size = UDim2.fromOffset(290, 66), LayoutOrder = 8 }, right)
	make(
		"UIListLayout",
		{ FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder },
		potionRow
	)
	local potionTiles = {}
	local flasks = { coins = { "potionCoins", C.gold }, luck = { "potionLuck", C.green }, power = { "potionPower", C.red } }
	for order, id in { "coins", "luck", "power" } do
		local tone = flasks[id][2]
		local tile = make(
			"TextButton",
			{ Name = id, Text = "", AutoButtonColor = false, BackgroundColor3 = Kit.deep(tone, 0.72), BackgroundTransparency = 0.18, Size = UDim2.fromOffset(62, 58), LayoutOrder = order },
			potionRow
		)
		Kit.corner(tile, 18)
		local edge = Kit.stroke(tile, 2.6, tone)
		Kit.icon(tile, flasks[id][1], { size = UDim2.fromOffset(54, 54), anchor = Vector2.new(0.5, 0), pos = UDim2.new(0.5, 0, 0, -8), z = 2 })
		local label = Kit.label(tile, { height = 16, stroke = 3, size = UDim2.new(1, 10, 0, 20), pos = UDim2.new(0, -5, 1, -20), z = 3 })
		tile.Activated:Connect(function()
			State.fire("UsePotion", id)
		end)
		potionTiles[id] = function(left, owned)
			label.Text = if left > 0 then Format.time(left) else `x{owned}`
			label.TextColor3 = if left > 0 then rgb(170, 255, 150) else C.white
			edge.Color = if left > 0 then C.white else tone
			tile.BackgroundTransparency = if owned > 0 or left > 0 then 0.18 else 0.6
		end
	end

	-- while a window is open the buttons slide out of the way
	local out = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	Kit.onWindow(function(open)
		Kit.tween(menu, { Position = UDim2.new(0, if open then -230 else 12, 0.45, 0) }, out)
		Kit.tween(right, { Position = UDim2.new(1, if open then 340 else -12, 0, 66) }, out)
	end)

	-- notifications, below the giant's health and rare-roll banners when there are any
	local feed = Hud.stack
	feed.Parent = root
	local count = 10
	local live = {}
	local STYLES = { good = { C.green, "✓" }, bad = { C.red, "!" }, epic = { C.gold, "★" } }
	function Hud.notify(text, style)
		count += 1
		local look = STYLES[style] or { C.blue, "i" }
		local color = look[1]
		local width = math.clamp(96 + (utf8.len(text) or #text) * 10, 220, 620)
		local row = make("Frame", { Name = "Note", BackgroundColor3 = Kit.deep(color, 0.8), BackgroundTransparency = 0.1, Size = UDim2.fromOffset(width, 42), LayoutOrder = count }, feed)
		Kit.corner(row, 21)
		Kit.stroke(row, 2.6, color)
		local badge = make("Frame", { Name = "Sign", BackgroundColor3 = color, Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(30, 30) }, row)
		Kit.corner(badge, 15)
		Kit.shade(badge)
		Kit.label(badge, { text = look[2], height = 20, edge = Kit.deep(color, 0.75) })
		Kit.label(row, { name = "Text", text = text, height = 19, color = color:Lerp(C.white, 0.62), size = UDim2.new(1, -62, 1, -8), pos = UDim2.fromOffset(46, 4) }).TextScaled = width >= 620
		local scale = make("UIScale", { Scale = 0.5 }, row)
		Kit.tween(scale, { Scale = 1 })
		Sound.play(if style == "info" then "click" else style)
		table.insert(live, row)
		if #live > 4 then
			table.remove(live, 1):Destroy()
		end
		task.delay(if style == "epic" then 5 else 3, function()
			local at = table.find(live, row)
			if at then
				table.remove(live, at)
				Kit.tween(scale, { Scale = 0 }, TweenInfo.new(0.16))
				task.wait(0.16)
				row:Destroy()
			end
		end)
	end
	State.on("Notify", Hud.notify)
	task.spawn(function() -- the owner of the game can switch the good models on
		while Meshes.works == nil do
			task.wait(0.5)
		end
		if not Meshes.works and player.UserId == game.CreatorId and not RunService:IsStudio() then
			Kit.confirm(
				'Only you see this. One switch makes every pet and monster look much better: in Roblox Studio open Experience Settings > Security, turn on "Allow Mesh / Image APIs" and publish again.',
				"Got it",
				function() end
			)
		end
	end)

	State.on("Offline", function(info)
		Kit.confirm(`Welcome back!\nYour foundry earned {Format.number(info.earned)} coins while you were away.`, "Collect!", function()
			State.fire("Teleport", "foundry")
		end)
	end)

	-- slow clock for timers and red dots
	while true do
		local now = State.now()
		local profile = State.profile
		local ends = workspace:GetAttribute("MeteorEnds") or 0
		if ends > now then
			meteorText(`Meteor attack! {Format.time(ends - now)}`)
			meteorRow.BackgroundColor3 = C.red
		else
			meteorText(`Titan Meteor {Format.time((workspace:GetAttribute("NextMeteor") or now) - now)}`)
			meteorRow.BackgroundColor3 = C.ink
		end
		local boats = Expeditions.ready()
		if boats > 0 and not boatRow.Visible then
			Sound.play("good")
		end
		boatRow.Visible = boats > 0
		boatText(if boats == 1 then "A boat is back!" else `{boats} boats are back!`)
		local weather = State.weather()
		weatherRow.Visible = weather ~= nil
		if weather then
			weatherText(`{weather.id} {Format.time((workspace:GetAttribute("WeatherEnds") or now) - now)}`)
		end
		local luckLeft = (workspace:GetAttribute("ServerLuckEnds") or 0) - now
		luckRow.Visible = luckLeft > 0
		luckText(`2x Luck for all {Format.time(math.max(0, luckLeft))}`)
		local coinsLeft = (workspace:GetAttribute("ServerCoinsEnds") or 0) - now
		coinsRow.Visible = coinsLeft > 0
		coinsText(`2x Coins for all {Format.time(math.max(0, coinsLeft))}`)
		local friends = math.min(player:GetAttribute("Friends") or 0, Config.FRIEND_MAX)
		friendText(if friends > 0 then `Friends: +{friends * Config.FRIEND_COINS * 100}% coins` else `Invite friends +{Config.FRIEND_COINS * 100}%`)
		for id, draw in potionTiles do
			draw((profile.boosts[id] or 0) - now, profile.potions[id] or 0)
		end
		mark("Rewards", canClaimSomething())
		mark("Awards", AwardsPanel.ready())
		mark("Charms", CharmPanel.ready())
		mark("Trips", boats > 0)
		mark("Star", StarPass.waiting(profile) > 0)
		mark("Store", StorePanel.freeReady())
		mark("Rebirth", profile.coins >= Formulas.rebirthCost(profile.rebirths))
		local learn = false
		for _, skill in Skills.List do
			if skill.cost <= profile.tokens and Skills.canBuy(profile.skills, skill.id, profile.bestZone) then
				learn = true
				break
			end
		end
		mark("Skills", learn)
		local nextZone = Config.Zones[profile.zone + 1]
		mark("Islands", nextZone ~= nil and profile.coins >= nextZone.cost)
		local waiting = false
		for _, name in hidden do
			waiting = waiting or dots[name][1].Visible
		end
		moreDot.Visible = waiting
		task.wait(0.5)
	end
end

return Hud
