-- Egg odds, hatching, auto-hatch and the reveal animation.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Pets = require(ReplicatedStorage.Shared.Pets)
local Kit = require(script.Parent.Kit)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)

local EggPanel = {}
local C = Kit.Colors
local player = Players.LocalPlayer
local auto, animating = false, false
local zoneIndex = 1
local panel

local function autoAllowed()
	for _, pass in Config.Passes do
		if pass.key == "autohatch" then
			return pass.id == 0 or player:GetAttribute("Pass_autohatch") == true
		end
	end
	return true
end

function EggPanel.show(zone)
	zoneIndex = zone
	panel.open()
end

local function reveal(root, zone, results)
	animating = true
	local color = Config.Zones[zone].accent
	local dim = Kit.make("TextButton", { Name = "Reveal", Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.new(), BackgroundTransparency = 0.35, Size = UDim2.fromScale(1, 1) }, root)
	local skip = false
	dim.Activated:Connect(function()
		skip = true
	end)
	local tiles = Kit.make("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48), Size = UDim2.fromOffset(1000, 520) }, dim)
	local size = if #results == 1 then 320 elseif #results <= 3 then 280 else 230
	Kit.make("UIGridLayout", {
		CellSize = UDim2.fromOffset(size, size + 20),
		CellPadding = UDim2.fromOffset(14, 14),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, tiles)
	local holders = {}
	for index in results do
		local holder = Kit.make("Frame", { BackgroundTransparency = 1, LayoutOrder = index }, tiles)
		local egg = Kit.make(
			"Frame",
			{ Name = "Egg", BackgroundColor3 = color:Lerp(C.white, 0.4), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.5, 0.62) },
			holder
		)
		Kit.make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, egg)
		Kit.stroke(egg, 5)
		for _, spot in { { 0.25, 0.3, 0.2 }, { 0.62, 0.22, 0.16 }, { 0.55, 0.55, 0.26 }, { 0.2, 0.66, 0.18 } } do
			local dot = Kit.make("Frame", { BackgroundColor3 = color, Position = UDim2.fromScale(spot[1], spot[2]), Size = UDim2.fromScale(spot[3], spot[3] * 0.8) }, egg)
			Kit.make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, dot)
		end
		holders[index] = { holder = holder, egg = egg }
	end
	local shakes = if auto then 3 else 6
	for i = 1, shakes do
		if skip then
			break
		end
		for _, entry in holders do
			Kit.tween(entry.egg, { Rotation = (if i % 2 == 0 then 1 else -1) * (5 + i * 2.5) }, TweenInfo.new(0.1))
		end
		Sound.play("hit")
		task.wait(0.13)
	end
	local top = 0
	for index, pet in results do
		local entry = holders[index]
		entry.egg:Destroy()
		local rarity = Config.Rarities[Pets.Defs[pet.id].rarity]
		top = math.max(top, rarity.order)
		local glow = Kit.make(
			"Frame",
			{ BackgroundColor3 = rarity.color, BackgroundTransparency = 0.55, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromScale(0.72, 0.68) },
			entry.holder
		)
		Kit.make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, glow)
		Kit.petView(entry.holder, pet, { size = UDim2.fromScale(0.92, 0.8), pos = UDim2.fromScale(0.5, 0.42), anchor = Vector2.new(0.5, 0.5), z = 2 })
		Kit.label(entry.holder, { text = Kit.petText(pet), height = 22, z = 3, size = UDim2.new(1, 0, 0, 26), pos = UDim2.new(0, 0, 1, -52) })
		Kit.label(entry.holder, { text = Pets.Defs[pet.id].rarity, height = 20, color = rarity.color, z = 3, size = UDim2.new(1, 0, 0, 22), pos = UDim2.new(0, 0, 1, -26) })
		if pet.new then
			Kit.label(entry.holder, { text = "NEW!", height = 26, color = C.gold, z = 4, size = UDim2.fromOffset(90, 30), pos = UDim2.fromOffset(6, 10) }).Rotation = -12
		end
		local scale = Kit.make("UIScale", { Scale = 0.3 }, entry.holder)
		Kit.tween(scale, { Scale = 1 }, TweenInfo.new(0.35, Enum.EasingStyle.Back))
	end
	Sound.play(if top >= 4 then "epic" else "good")
	skip = false
	local shown = 0
	local hold = if top >= 5 then 3 elseif auto then 0.8 else 1.7
	while shown < hold and not skip do
		shown += task.wait(0.05)
	end
	dim:Destroy()
	animating = false
end

function EggPanel.start()
	panel = Kit.panel("Egg", { title = "Egg", icon = "🥚", color = C.gold, size = UDim2.fromOffset(760, 470) })
	local revealRoot = Kit.screen("Hatch", 20)
	local grid = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 268) }, panel.body)
	Kit.make("UIGridLayout", {
		CellSize = UDim2.fromOffset(112, 146),
		CellPadding = UDim2.fromOffset(10, 10),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, grid)
	local pity = Kit.bar(panel.body, { size = UDim2.new(1, -40, 0, 24), pos = UDim2.new(0, 20, 1, -96), color = C.gold })

	local function hatch(count)
		if not animating then
			State.fire("Hatch", zoneIndex, count)
		end
	end
	local one = Kit.button(panel.body, {
		text = "",
		color = C.green,
		size = UDim2.fromOffset(220, 56),
		pos = UDim2.new(0, 10, 1, -58),
		onClick = function()
			hatch(1)
		end,
	})
	local many = Kit.button(panel.body, {
		text = "",
		color = C.blue,
		size = UDim2.fromOffset(220, 56),
		pos = UDim2.new(0, 254, 1, -58),
		onClick = function()
			hatch(State.stats().hatch)
		end,
	})
	local autoButton
	local function drawAuto()
		autoButton.set(if auto then "Auto: ON" else "Auto: OFF", autoAllowed(), if auto then C.red else C.purple)
	end
	autoButton = Kit.button(panel.body, {
		text = "",
		color = C.purple,
		size = UDim2.fromOffset(220, 56),
		pos = UDim2.new(0, 498, 1, -58),
		onClick = function()
			if autoAllowed() then
				auto = not auto
				drawAuto()
			elseif Kit.panels.Store then
				Kit.panels.Store.open()
			end
		end,
	})

	local function refresh(full)
		if not panel.isOpen then
			return
		end
		local zone = Config.Zones[zoneIndex]
		local stats = State.stats()
		local count = stats.hatch
		panel.title.Text = `🥚 {zone.egg}`
		one.set(`Hatch 1\n🪙 {Format.number(zone.eggCost)}`, State.profile.coins >= zone.eggCost)
		many.set(if count > 1 then `Hatch {count}\n🪙 {Format.number(zone.eggCost * count)}` else "Multi-Hatch:\nsee Upgrades", count > 1 and State.profile.coins >= zone.eggCost * count)
		pity.set(State.profile.pity / Config.PITY, `Guaranteed Legendary in {math.max(1, Config.PITY - State.profile.pity)}`)
		panel.info.Text = `🍀 Luck x{string.format("%.2f", stats.luck)}`
		drawAuto()
		if full then
			Kit.clear(grid)
			for order, entry in Formulas.eggOdds(zoneIndex, stats.luck) do
				local card = Kit.petCard(grid, { id = entry.id }, { order = order, hidden = not State.profile.index[entry.id], text = Format.percent(entry.chance) })
				Kit.label(
					card,
					{ text = entry.rarity, height = 14, color = Config.Rarities[entry.rarity].color:Lerp(C.white, 0.35), size = UDim2.new(1, 0, 0, 18), pos = UDim2.fromOffset(0, 4), z = 3 }
				)
			end
		end
	end
	panel.onOpen = function()
		refresh(true)
	end
	panel.onClose = function()
		auto = false
	end
	State.watch({ "coins", "pity", "upgrades", "talents" }, refresh)
	State.watch({ "index", "boosts" }, function()
		refresh(true)
	end)
	workspace:GetAttributeChangedSignal("Weather"):Connect(function()
		refresh(true)
	end)
	State.on("Hatched", function(zone, results)
		reveal(revealRoot, zone, results)
	end)
	while true do
		task.wait(0.3)
		if auto and panel.isOpen and not animating then
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if State.profile.coins < Config.Zones[zoneIndex].eggCost or State.petCount() >= State.stats().storage or not root or (root.Position - Config.eggPosition(zoneIndex)).Magnitude > 40 then
				auto = false
				drawAuto()
			else
				hatch(State.stats().hatch)
				task.wait(0.4)
			end
		end
	end
end

return EggPanel
