-- Egg odds, hatching, auto-hatch and the reveal animation.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Config = require(ReplicatedStorage.Shared.Config)
local EggModel = require(ReplicatedStorage.Shared.EggModel)
local Format = require(ReplicatedStorage.Shared.Format)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Pets = require(ReplicatedStorage.Shared.Pets)
local Kit = require(script.Parent.Kit)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)
local StorePanel = require(script.Parent.StorePanel)

local EggPanel = {}
local C = Kit.Colors
local player = Players.LocalPlayer
local auto, animating = false, false
local eggIndex = 1
local panel

local function autoAllowed()
	for _, pass in Catalog.Passes do
		if pass.key == "autohatch" then
			return pass.id == 0 or player:GetAttribute("Pass_autohatch") == true
		end
	end
	return true
end

function EggPanel.show(egg)
	eggIndex = egg
	panel.open()
end

-- A turning fan of light behind a rare pet.
local function rays(parent, color)
	local fan = Kit.make("Frame", { Name = "Rays", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromScale(1.3, 1.3) }, parent)
	for i = 0, 5 do
		local beam = Kit.make("Frame", { BackgroundColor3 = color, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 0, 0, 26), Rotation = i * 30 }, fan)
		Kit.make("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(1, 1) }) }, beam)
	end
	Kit.tween(fan, { Rotation = 90 }, TweenInfo.new(6, Enum.EasingStyle.Linear))
end

local function reveal(root, eggId, results)
	animating = true
	local dim = Kit.make("TextButton", { Name = "Reveal", Text = "", AutoButtonColor = false, BackgroundColor3 = C.ink, BackgroundTransparency = 0.25, Size = UDim2.fromScale(1, 1) }, root)
	local skip = false
	dim.Activated:Connect(function()
		skip = true
	end)
	local tiles = Kit.make("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48), Size = UDim2.fromOffset(1140, 560) }, dim)
	local size = if #results == 1 then 340 elseif #results <= 3 then 290 elseif #results <= 8 then 236 else 172
	Kit.make("UIGridLayout", {
		CellSize = UDim2.fromOffset(size, size + 20),
		CellPadding = UDim2.fromOffset(12, 12),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, tiles)
	local holders = {}
	for index in results do
		local holder = Kit.make("Frame", { BackgroundTransparency = 1, LayoutOrder = index }, tiles)
		local egg = Kit.make(
			"ViewportFrame",
			{ Name = "Egg", BackgroundTransparency = 1, Ambient = Color3.fromRGB(180, 180, 200), LightDirection = Vector3.new(0.6, -1, 0.9), Size = UDim2.fromScale(1, 0.9) },
			holder
		)
		EggModel.build(eggId, CFrame.new(), 3).Parent = egg
		egg.CurrentCamera = Kit.make("Camera", { FieldOfView = 30, CFrame = CFrame.lookAt(Vector3.new(1.6, 1.8, -8.4), Vector3.new(0, 0.4, 0)) }, egg)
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
		if rarity.order >= 4 then
			rays(entry.holder, rarity.color)
		end
		local glow = Kit.make(
			"Frame",
			{ BackgroundColor3 = rarity.color, BackgroundTransparency = 0.55, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromScale(0.72, 0.68) },
			entry.holder
		)
		Kit.make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, glow)
		Kit.petView(entry.holder, pet, { size = UDim2.fromScale(0.92, 0.8), pos = UDim2.fromScale(0.5, 0.42), anchor = Vector2.new(0.5, 0.5), z = 2 })
		Kit.label(entry.holder, { text = Kit.petText(pet), height = if size < 200 then 17 else 22, z = 3, size = UDim2.new(1, 0, 0, 26), pos = UDim2.new(0, 0, 1, -52) })
		Kit.label(entry.holder, { text = Pets.Defs[pet.id].rarity, height = 20, color = rarity.color, z = 3, size = UDim2.new(1, 0, 0, 22), pos = UDim2.new(0, 0, 1, -26) })
		if pet.new then
			Kit.label(entry.holder, { text = "NEW!", height = 26, color = C.gold, z = 4, size = UDim2.fromOffset(90, 30), pos = UDim2.fromOffset(6, 10) }).Rotation = -12
		end
		local scale = Kit.make("UIScale", { Scale = 0.3 }, entry.holder)
		Kit.tween(scale, { Scale = 1 }, TweenInfo.new(0.35, Enum.EasingStyle.Back))
	end
	if top >= 5 then -- a flash in the colour of the rarity
		for _, rarity in Config.Rarities do
			if rarity.order == top then
				local flash = Kit.make("Frame", { Name = "Flash", BackgroundColor3 = rarity.color:Lerp(C.white, 0.4), Size = UDim2.fromScale(1, 1), ZIndex = 9 }, dim)
				Kit.tween(flash, { BackgroundTransparency = 1 }, TweenInfo.new(0.6))
			end
		end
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
	panel = Kit.panel("Egg", { title = "Egg", icon = "egg", color = C.gold, size = UDim2.fromOffset(924, 640) })
	local revealRoot = Kit.screen("Hatch", 20)
	local grid = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 440) }, panel.body)
	Kit.make("UIGridLayout", {
		CellSize = UDim2.fromOffset(212, 208),
		CellPadding = UDim2.fromOffset(12, 12),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, grid)
	local pity = Kit.bar(panel.body, { size = UDim2.new(1, -20, 0, 22), pos = UDim2.new(0, 10, 1, -92), color = C.gold })
	local variants = Kit.label(panel.body, { height = 13, font = Kit.Body, stroke = 0, color = C.soft, size = UDim2.new(1, -20, 0, 18), pos = UDim2.new(0, 10, 1, -112) })

	local function hatch(count)
		if not animating then
			State.fire("Hatch", eggIndex, count)
		end
	end
	local one = Kit.button(panel.body, {
		icon = "coin",
		text = "",
		color = C.green,
		size = UDim2.fromOffset(212, 62),
		pos = UDim2.new(0, 4, 1, -64),
		onClick = function()
			hatch(1)
		end,
	})
	local many = Kit.button(panel.body, {
		icon = "coin",
		text = "",
		color = C.blue,
		size = UDim2.fromOffset(212, 62),
		pos = UDim2.new(0, 228, 1, -64),
		onClick = function()
			hatch(State.stats().hatch)
		end,
	})
	local autoButton
	local function drawAuto()
		autoButton.set(if auto then "Auto: ON" else "Auto: OFF", true, if auto then C.red else C.purple)
	end
	autoButton = Kit.button(panel.body, {
		text = "",
		color = C.purple,
		size = UDim2.fromOffset(212, 62),
		pos = UDim2.new(0, 452, 1, -64),
		onClick = function()
			if autoAllowed() then
				auto = not auto
				drawAuto()
			else
				StorePanel.open("Passes")
			end
		end,
	})

	-- hidden where Roblox restricts selling luck
	local boost = Kit.button(panel.body, {
		icon = "clover",
		text = "Boost my\nluck",
		color = C.gold,
		height = 19,
		size = UDim2.fromOffset(212, 62),
		pos = UDim2.new(0, 676, 1, -64),
		onClick = function()
			StorePanel.open("Luck")
		end,
	})
	local function refresh(full)
		if not panel.isOpen then
			return
		end
		local stats = State.stats()
		local count = stats.hatch
		local price = Formulas.eggCost(eggIndex, stats)
		panel.title.Text = Config.Zones[eggIndex].egg
		one.set(`Hatch 1\n{Format.number(price)}`, State.profile.coins >= price)
		many.set(if count > 1 then `Hatch {count}\n{Format.number(price * count)}` else "Multi-Hatch:\nsee Upgrades", count > 1 and State.profile.coins >= price * count)
		pity.set(State.profile.pity / Config.PITY, `Guaranteed Legendary in {math.max(1, Config.PITY - State.profile.pity)}`)
		panel.info.Text = `Luck x{string.format("%.2f", stats.luck)}`
		local weather = State.weather()
		local extra = if weather and weather.mutation then `   {weather.mutation} {Format.percent(math.min(1, weather.hatchChance * stats.mutate))}` else ""
		variants.Text =
			`Any pet can also be Golden {Format.percent(Config.Variants.Golden.chance * stats.golden)} or Rainbow {Format.percent(Config.Variants.Rainbow.chance * stats.golden)}{extra}   (odds are rounded)`
		drawAuto()
		boost.frame.Visible = StorePanel.sellsLuck()
		if full then
			Kit.clear(grid)
			for order, entry in Formulas.eggOdds(eggIndex, stats.luck) do
				local known = State.profile.index[entry.id]
				Kit.petCard(grid, { id = entry.id }, { order = order, hidden = not known, name = if known then entry.id else "???", text = Format.percent(entry.chance), tag = entry.rarity })
			end
		end
	end
	panel.onOpen = function()
		refresh(true)
	end
	panel.onClose = function()
		auto = false
	end
	State.watch({ "coins", "pity", "upgrades", "skills" }, refresh)
	State.watch({ "index", "boosts" }, function()
		refresh(true)
	end)
	workspace:GetAttributeChangedSignal("Weather"):Connect(function()
		refresh(true)
	end)
	State.on("Hatched", function(egg, results)
		reveal(revealRoot, egg, results)
	end)
	while true do
		task.wait(0.3)
		if auto and panel.isOpen and not animating then
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if
				State.profile.coins < Formulas.eggCost(eggIndex, State.stats())
				or State.petCount() >= State.stats().storage
				or not root
				or (root.Position - Config.eggPosition(eggIndex)).Magnitude > 40
			then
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
