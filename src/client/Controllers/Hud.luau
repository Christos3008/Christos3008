-- Always-visible interface: currencies, menu, quest tracker, event timers, potions and notifications.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Kit = require(script.Parent.Kit)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)

local Hud = {}
local C = Kit.Colors
local make = Kit.make
local player = Players.LocalPlayer
Hud.coinTarget = nil

local function currency(parent, icon, color, order)
	local pill = make("Frame", { BackgroundColor3 = C.ink, BackgroundTransparency = 0.15, Size = UDim2.fromOffset(190, 46), LayoutOrder = order }, parent)
	Kit.corner(pill, 23)
	Kit.stroke(pill, 3, color)
	Kit.label(pill, { text = icon, height = 28, stroke = 0, size = UDim2.fromOffset(44, 46), pos = UDim2.fromOffset(4, 0) })
	local label = Kit.label(pill, { text = "0", height = 24, size = UDim2.new(1, -56, 1, 0), pos = UDim2.fromOffset(46, 0), align = Enum.TextXAlignment.Left })
	local scale = make("UIScale", {}, pill)
	local shown, goal, running = 0, 0, false
	return pill,
		function(value)
			if value > goal then
				scale.Scale = 1.08
				Kit.tween(scale, { Scale = 1 })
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

local MENU = {
	{ "Pets", "🐾", C.pink },
	{ "Islands", "🏝️", C.teal },
	{ "Upgrades", "💎", C.blue },
	{ "Rebirth", "🌟", C.purple },
	{ "Foundry", "🏭", C.gold },
	{ "Rewards", "🎁", C.red },
	{ "Index", "📖", C.green },
	{ "Trade", "🤝", C.teal },
	{ "Settings", "⚙️", C.grey },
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
	local root = Kit.screen("Hud", 1)

	local top = make("Frame", { Name = "Top", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.fromOffset(620, 50) }, root)
	make(
		"UIListLayout",
		{ FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder },
		top
	)
	local coinPill, setCoins = currency(top, "🪙", C.gold, 1)
	local _, setGems = currency(top, "💎", C.blue, 2)
	local _, setPower = currency(top, "⚔️", C.red, 3)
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
	local menu = make("Frame", { Name = "Menu", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.44, 0), Size = UDim2.fromOffset(170, 430) }, root)
	make("UIGridLayout", { CellSize = UDim2.fromOffset(76, 76), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder }, menu)
	local dots = {}
	local entries = table.clone(MENU)
	for _, pass in Config.Passes do
		if pass.id > 0 then
			table.insert(entries, { "Store", "🛒", C.pink })
			break
		end
	end
	for index, entry in entries do
		local button = Kit.button(menu, {
			name = entry[1],
			color = entry[3],
			order = index,
			radius = 18,
			onClick = function()
				Kit.panels[entry[1]].toggle()
			end,
		})
		button.label.Text = entry[2]
		button.label.TextSize = 34
		button.label.Position = UDim2.fromOffset(4, -8)
		Kit.label(button.frame, { text = entry[1], height = 16, size = UDim2.new(1, 0, 0, 18), pos = UDim2.new(0, 0, 1, -22), z = 2 })
		local dot = make("Frame", { Name = "Dot", BackgroundColor3 = C.red, Size = UDim2.fromOffset(20, 20), Position = UDim2.new(1, -14, 0, -6), Visible = false, ZIndex = 3 }, button.frame)
		Kit.corner(dot, 10)
		Kit.stroke(dot, 2, C.white)
		dots[entry[1]] = dot
	end

	-- right column: quest, events, potions
	local right = make("Frame", { Name = "Right", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 60), Size = UDim2.fromOffset(280, 420) }, root)
	make("UIListLayout", { Padding = UDim.new(0, 10), HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder }, right)
	local quest =
		make("TextButton", { Name = "Quest", Text = "", AutoButtonColor = false, BackgroundColor3 = C.panel, BackgroundTransparency = 0.1, Size = UDim2.fromOffset(280, 128), LayoutOrder = 1 }, right)
	Kit.corner(quest, 16)
	local questStroke = Kit.stroke(quest, 3)
	Kit.label(quest, { text = "📜 QUEST", height = 16, color = C.gold, size = UDim2.new(1, -24, 0, 20), pos = UDim2.fromOffset(12, 6), align = Enum.TextXAlignment.Left })
	local questReward = Kit.label(quest, { height = 16, size = UDim2.new(1, -24, 0, 20), pos = UDim2.fromOffset(12, 6), align = Enum.TextXAlignment.Right })
	local questText = Kit.label(quest, { height = 19, size = UDim2.new(1, -24, 0, 24), pos = UDim2.fromOffset(12, 26), align = Enum.TextXAlignment.Left })
	local questHint = Kit.label(quest, {
		height = 12,
		font = Kit.Body,
		color = C.soft,
		stroke = 0,
		wrap = true,
		size = UDim2.new(1, -24, 0, 42),
		pos = UDim2.fromOffset(12, 51),
		align = Enum.TextXAlignment.Left,
		valign = Enum.TextYAlignment.Top,
	})
	local questBar = Kit.bar(quest, { size = UDim2.new(1, -24, 0, 22), pos = UDim2.new(0, 12, 1, -31), color = C.green })
	quest.Activated:Connect(function()
		State.fire("ClaimMain")
	end)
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
		questReward.Text = `+{def.gems} 💎`
		questBar.set(State.profile.mainProgress / def.goal, if done then "TAP TO CLAIM!" else `{Format.number(State.profile.mainProgress)} / {Format.number(def.goal)}`)
		questStroke.Color = if done then C.green else C.ink
		quest.BackgroundColor3 = if done then C.green:Lerp(C.ink, 0.45) else C.panel
	end)

	local function eventRow(order)
		local row = make("Frame", { BackgroundColor3 = C.ink, BackgroundTransparency = 0.25, Size = UDim2.fromOffset(230, 34), LayoutOrder = order }, right)
		Kit.corner(row, 12)
		return row, Kit.label(row, { height = 16, size = UDim2.new(1, -12, 1, 0), pos = UDim2.fromOffset(6, 0) })
	end
	local meteorRow, meteorLabel = eventRow(2)
	local weatherRow, weatherLabel = eventRow(3)
	local meteorButton = make("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 4 }, meteorRow)
	meteorButton.Activated:Connect(function()
		State.fire("Teleport", "meteor")
	end)

	local potionRow = make("Frame", { Name = "Potions", BackgroundTransparency = 1, Size = UDim2.fromOffset(280, 72), LayoutOrder = 4 }, right)
	make(
		"UIListLayout",
		{ FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder },
		potionRow
	)
	local potionTiles = {}
	for order, id in { "coins", "luck", "power" } do
		local def = Config.Potions[id]
		local button = Kit.button(potionRow, {
			text = "",
			color = C.card,
			size = UDim2.fromOffset(74, 66),
			order = order,
			onClick = function()
				State.fire("UsePotion", id)
			end,
		})
		Kit.label(button.frame, { text = def.icon, height = 26, stroke = 0, size = UDim2.new(1, 0, 0, 34), pos = UDim2.fromOffset(0, 2) })
		button.label.TextSize = 14
		button.label.Position = UDim2.new(0, 4, 1, -30)
		button.label.Size = UDim2.new(1, -8, 0, 28)
		potionTiles[id] = button
	end

	-- auto farm toggle
	local farm
	farm = Kit.button(root, {
		name = "AutoFarm",
		text = "",
		color = C.green,
		size = UDim2.fromOffset(170, 46),
		anchor = Vector2.new(0.5, 1),
		pos = UDim2.new(0.5, -95, 1, -14),
		onClick = function()
			State.fire("Setting", "autoFarm", not State.profile.settings.autoFarm)
		end,
	})
	Kit.button(root, {
		name = "Hub",
		text = "🏠 Hub",
		color = C.blue,
		size = UDim2.fromOffset(170, 46),
		anchor = Vector2.new(0.5, 1),
		pos = UDim2.new(0.5, 95, 1, -14),
		onClick = function()
			State.fire("Teleport", "hub")
		end,
	})
	State.watch({ "settings" }, function()
		local on = State.profile.settings.autoFarm
		farm.set(if on then "⚔️ Auto: ON" else "⚔️ Auto: OFF", true, if on then C.green else C.red)
	end)

	-- notifications
	local feed = make("Frame", { Name = "Feed", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 66), Size = UDim2.fromOffset(600, 200) }, root)
	make("UIListLayout", { Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, feed)
	local count = 0
	local live = {}
	function Hud.notify(text, style)
		count += 1
		local color = if style == "good" then C.green elseif style == "bad" then C.red elseif style == "epic" then C.gold else C.white
		local row = make("Frame", { BackgroundColor3 = C.ink, BackgroundTransparency = 0.2, Size = UDim2.fromOffset(560, 38), LayoutOrder = count }, feed)
		Kit.corner(row, 14)
		Kit.stroke(row, 2, color)
		Kit.label(row, { text = text, height = 18, color = color, size = UDim2.new(1, -20, 1, 0), pos = UDim2.fromOffset(10, 0) }).TextScaled = #text > 58
		local scale = make("UIScale", { Scale = 0.6 }, row)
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
				row:Destroy()
			end
		end)
	end
	State.on("Notify", Hud.notify)

	State.on("Offline", function(info)
		Kit.confirm(`🌙 Welcome back!\nYour foundry earned {Format.number(info.earned)} coins while you were away.`, "Collect!", function()
			State.fire("Teleport", "foundry")
		end)
	end)

	-- slow clock for timers and red dots
	while true do
		local now = State.now()
		local profile = State.profile
		local ends = workspace:GetAttribute("MeteorEnds") or 0
		if ends > now then
			meteorLabel.Text = `☄️ ATTACK! {Format.time(ends - now)} (tap to go)`
			meteorRow.BackgroundColor3 = C.red
		else
			meteorLabel.Text = `☄️ Titan Meteor in {Format.time((workspace:GetAttribute("NextMeteor") or now) - now)}`
			meteorRow.BackgroundColor3 = C.ink
		end
		local weather = State.weather()
		weatherRow.Visible = weather ~= nil
		if weather then
			weatherLabel.Text = `{weather.icon} {weather.id} {Format.time((workspace:GetAttribute("WeatherEnds") or now) - now)}`
		end
		for id, tile in potionTiles do
			local left = (profile.boosts[id] or 0) - now
			local owned = profile.potions[id] or 0
			tile.set(if left > 0 then Format.time(left) else `x{owned}`, owned > 0 or left > 0, if left > 0 then C.green else C.card)
		end
		dots.Rewards.Visible = canClaimSomething()
		dots.Rebirth.Visible = profile.tokens > 0
		local nextZone = Config.Zones[profile.zone + 1]
		dots.Islands.Visible = nextZone ~= nil and profile.coins >= nextZone.cost
		task.wait(0.5)
	end
end

return Hud
