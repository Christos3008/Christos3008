-- The heart of the screen: the ROLL button, the reveal above it, cutscenes for rare pulls and the server-wide banner.
-- The server decides every roll and keeps the real timer; this file only asks and shows.
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Pets = require(ReplicatedStorage.Shared.Pets)
local Art = require(script.Parent.Art)
local Hud = require(script.Parent.Hud)
local Kit = require(script.Parent.Kit)
local PoolPanel = require(script.Parent.PoolPanel)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)

local localPlayer = game:GetService("Players").LocalPlayer
local RollBar = {}
local C = Kit.Colors
local make = Kit.make
local rgb = Color3.fromRGB
local rng = Random.new()

local function rarityOf(pet)
	return Config.Rarities[Pets.Defs[pet.id].rarity]
end
-- What makes one pull better than another, for putting the best in the middle.
local function rank(pet)
	return Formulas.oneIn(pet) or 0
end

-- Pet pictures are kept and reused: building one takes far longer than showing one.
local cache, cached = {}, 0
local KEEP = 40
local function key(pet)
	return `{pet.id}/{pet.v or ""}`
end
local function takeView(pet, parent)
	local list = cache[key(pet)]
	local view = list and table.remove(list)
	if view then
		cached -= 1
		view.Parent = parent
		return view
	end
	return Kit.petView(parent, { id = pet.id, v = pet.v }, { size = UDim2.fromOffset(150, 118), pos = UDim2.new(0.5, 0, 0, 58), anchor = Vector2.new(0.5, 0.5), z = 3 })
end
local function giveView(pet, view)
	if cached >= KEEP then
		view:Destroy()
		return
	end
	local list = cache[key(pet)] or {}
	cache[key(pet)] = list
	table.insert(list, view)
	cached += 1
	view.Parent = nil
end

-- the reveal: one tile per pet ---------------------------------------------------
local TILE = 150
local tiles, stage, stageScale = {}, nil, nil
local revealRun = 0

local function newTile(index)
	local holder = make("Frame", { Name = `Tile{index}`, BackgroundTransparency = 1, Size = UDim2.fromOffset(TILE, 186), Visible = false }, stage)
	local glow = Kit.light(holder, { pos = UDim2.fromOffset(TILE / 2, 58), size = UDim2.fromOffset(104, 104) })
	local dice = Kit.icon(holder, "dice", { size = UDim2.fromOffset(84, 84), anchor = Vector2.new(0.5, 0.5), pos = UDim2.fromOffset(TILE / 2, 58), z = 3 })
	local name = Kit.label(holder, { name = "PetName", height = 17, stroke = 3, wrap = true, size = UDim2.new(1, 0, 0, 38), pos = UDim2.fromOffset(0, 114), z = 5 })
	local odds = Kit.label(holder, { name = "Odds", height = 16, stroke = 3, size = UDim2.new(1, 20, 0, 20), pos = UDim2.fromOffset(-10, 150), z = 5 })
	local tag = Kit.label(holder, { name = "Tag", height = 20, stroke = 3, color = C.gold, size = UDim2.fromOffset(90, 24), pos = UDim2.fromOffset(-6, 6), z = 6 })
	tag.Rotation = -12
	local scale = make("UIScale", {}, holder)
	tiles[index] = { holder = holder, glow = glow, dice = dice, name = name, odds = odds, tag = tag, scale = scale, view = nil, pet = nil, extras = {} }
	return tiles[index]
end

local function clearTile(tile)
	if tile.view then
		giveView(tile.pet, tile.view)
		tile.view, tile.pet = nil, nil
	end
	for _, extra in tile.extras do
		extra:Destroy()
	end
	table.clear(tile.extras)
	tile.holder.Visible = false
end

local function settle(tile, pet)
	local rarity = rarityOf(pet)
	tile.dice.Visible = false
	tile.glow(rarity.color, if rarity.order >= 3 then 0.1 else 0.45)
	-- far down the odds a plain name is enough on weak phones
	if not State.profile.settings.lowDetail or rarity.order >= 3 then
		tile.pet, tile.view = pet, takeView(pet, tile.holder)
	end
	tile.name.Text = Kit.petText(pet)
	tile.name.TextColor3 = rarity.color
	tile.odds.Text = Kit.oddsText(pet)
	tile.odds.TextColor3 = C.white
	tile.tag.Text = if pet.new then "NEW!" elseif pet.s then string.upper(pet.s) elseif pet.sold then `+{Format.number(pet.sold)}` else ""
	tile.tag.TextColor3 = if pet.new then C.gold elseif pet.s then Config.Sizes[pet.s].color else C.green
	if rarity.order >= 5 then
		table.insert(tile.extras, Kit.rays(tile.holder, rarity.color, { pos = UDim2.fromOffset(TILE / 2, 58), size = UDim2.fromScale(1.1, 1.1) }))
		Kit.burst(tile.holder, rarity.color, 14, 130, UDim2.fromOffset(TILE / 2, 58))
	end
	if rarity.order >= 7 or pet.v == "Inverted" then
		table.insert(tile.extras, Kit.rainbow(tile.name))
	end
	tile.scale.Scale = 0.55
	Kit.tween(tile.scale, { Scale = if pet.s == "Huge" then 1.3 elseif pet.s == "Big" then 1.15 else 1 }, TweenInfo.new(0.32, Enum.EasingStyle.Back))
end

local function reveal(zone, results, rollTime)
	revealRun += 1
	local mine = revealRun
	for _, tile in tiles do
		clearTile(tile)
	end
	table.sort(results, function(a, b)
		return rank(a) > rank(b)
	end)
	-- the best one goes in the middle, the rest on both sides of it
	local count = #results
	stageScale.Scale = math.min(if count == 1 then 1.3 else 1, 1180 / (count * TILE))
	local middle = math.ceil(count / 2)
	for index in results do
		local tile = tiles[index] or newTile(index)
		tile.holder.LayoutOrder = if index % 2 == 1 then middle + index // 2 else middle - index // 2
		tile.holder.Visible = true
		tile.dice.Visible = true
		tile.glow(C.white, 1)
		tile.odds.Text, tile.tag.Text = "", ""
		tile.scale.Scale = 1
	end
	-- names race past, slower and slower
	local spin = math.clamp(rollTime * 0.42, 0.18, 1)
	local pool = Pets.ByIsland[zone]
	local ticks = math.max(2, math.floor(spin / 0.075))
	for step = 1, ticks do
		for index = 1, count do
			local tile = tiles[index]
			local tier = math.min(#pool, 1 + math.floor(-math.log(rng:NextNumber()) * 1.6))
			tile.name.Text = pool[tier]
			tile.name.TextColor3 = Config.Rarities[Pets.Tiers[tier]].color
			tile.dice.Rotation = step * 47 + index * 20
		end
		Sound.play("tick")
		task.wait(spin * step / (ticks * (ticks + 1) / 2))
		if revealRun ~= mine then
			return
		end
	end
	local best = 0
	for index, pet in results do
		settle(tiles[index], pet)
		best = math.max(best, rarityOf(pet).order)
	end
	Sound.reveal(math.min(best, 5))
	task.delay(math.max(2.6, rollTime + 0.4), function()
		if revealRun == mine then
			for _, tile in tiles do
				clearTile(tile)
			end
		end
	end)
end

-- cutscenes ------------------------------------------------------------------------
local scenes, playing, sceneRoot = {}, false, nil

local function wantsScene(pet)
	local limit = State.profile.settings.cutscene
	if limit <= 0 or localPlayer:GetAttribute("Race") or localPlayer:GetAttribute("RaidHearts") then -- never in the middle of a race or a fight
		return false
	end
	local order = rarityOf(pet).order
	return order >= limit or (pet.new and order >= 5) or pet.v == "Inverted" or pet.s == "Huge"
end

local function playScene(pet)
	local rarity = rarityOf(pet)
	local color = rarity.color
	local printed = Formulas.oneIn(pet) or 1
	local tapped = false
	local dim = make("TextButton", { Name = "Scene", Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.new(), BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, sceneRoot)
	dim.Activated:Connect(function()
		tapped = true
	end)
	Kit.tween(dim, { BackgroundTransparency = 0.04 }, TweenInfo.new(0.3))
	local center = UDim2.fromScale(0.5, 0.45)
	local orb = make("Frame", { Name = "Orb", BackgroundColor3 = color:Lerp(C.white, 0.45), AnchorPoint = Vector2.new(0.5, 0.5), Position = center, Size = UDim2.fromOffset(20, 20), ZIndex = 3 }, dim)
	Kit.corner(orb, 200)
	Kit.light(orb, { pos = UDim2.fromScale(0.5, 0.5), size = UDim2.fromScale(3.6, 3.6) })(color, 0.1)
	local climb = Kit.label(dim, { name = "Climb", height = 44, stroke = 4, size = UDim2.new(1, 0, 0, 60), pos = UDim2.fromScale(0, 0.72), z = 5 })
	Kit.label(dim, { text = "Something rare is coming...", height = 22, color = C.soft, size = UDim2.new(1, 0, 0, 30), pos = UDim2.fromScale(0, 0.82), z = 5 })
	-- everything streams into the orb while the odds climb
	local length = 1.5 + math.max(0, rarity.order - 4) * 0.45
	local steps = math.floor(length / 0.09)
	Sound.duck(length + 4)
	Sound.play("charge")
	Sound.play("rise", 2.7 / length)
	for step = 1, steps do
		if tapped then
			break
		end
		local t = step / steps
		climb.Text = Format.oneIn(math.max(2, printed ^ (t ^ 0.8)))
		climb.TextColor3 = C.white:Lerp(color, t)
		climb.Rotation = rng:NextNumber(-1, 1) * t * 3
		local size = 24 + 150 * t * t + rng:NextNumber(-6, 6) * t
		orb.Size = UDim2.fromOffset(size, size)
		orb.Position = center + UDim2.fromOffset(rng:NextNumber(-8, 8) * t, rng:NextNumber(-8, 8) * t)
		for _ = 1, 3 do
			local angle = rng:NextNumber(0, math.pi * 2)
			local far = rng:NextNumber(420, 760)
			local line = make("Frame", {
				Name = "Streak",
				BackgroundColor3 = if rng:NextNumber() < 0.4 then C.white else color,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = center + UDim2.fromOffset(math.cos(angle) * far, math.sin(angle) * far),
				Size = UDim2.fromOffset(rng:NextNumber(60, 150), 4),
				Rotation = math.deg(angle),
				ZIndex = 1,
			}, dim)
			Kit.tween(line, { Position = center, Size = UDim2.fromOffset(6, 2) }, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In))
			task.delay(0.46, line.Destroy, line)
		end
		Sound.play("tick", 0.7 + t * 1.3)
		task.wait(0.09)
	end
	-- the reveal
	Kit.clear(dim)
	Sound.play("boom")
	Sound.reveal(rarity.order)
	-- a rich sky in the colour of the tier; the pale ones get a night of their own
	local hue, strong = color:ToHSV()
	local high = if strong < 0.45 then Color3.fromRGB(96, 40, 190) else Color3.fromHSV(hue, 0.86, 0.5)
	local low = if strong < 0.45 then Color3.fromRGB(255, 120, 190) else Color3.fromHSV((hue + 0.07) % 1, 0.72, 0.92)
	local backdrop = make("Frame", { BackgroundColor3 = C.white, Size = UDim2.fromScale(1, 1) }, dim)
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(high, low) }, backdrop)
	Kit.rays(dim, color, { pos = center, size = UDim2.fromScale(1.7, 1.7), width = 64 })
	if Art.has("spark") then -- slow glitter
		for _ = 1, 26 do
			local side = rng:NextNumber(18, 74)
			local spark = Art.picture(dim, "spark", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(rng:NextNumber(0.04, 0.96), rng:NextNumber(0.05, 0.95)),
				Size = UDim2.fromOffset(side, side),
				ImageTransparency = 1,
				ZIndex = 2,
			})
			Kit.tween(spark, { ImageTransparency = 0.1, Rotation = 30 }, TweenInfo.new(rng:NextNumber(0.5, 1.1), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 5, true, rng:NextNumber(0, 1)))
		end
	end
	Kit.light(dim, { pos = center, size = UDim2.fromOffset(760, 760), z = 2 })(color, 0.1) -- a soft light behind the pet
	Kit.light(dim, { pos = center, size = UDim2.fromOffset(470, 470), z = 2 })(C.white, 0.35)
	local view, middle = Kit.petView(dim, pet, { importance = 1, size = UDim2.fromOffset(430, 430), pos = center, anchor = Vector2.new(0.5, 0.5), z = 4 })
	local pop = make("UIScale", { Scale = 0.2 }, view)
	Kit.tween(pop, { Scale = 1 }, TweenInfo.new(0.55, Enum.EasingStyle.Back))
	Kit.burst(dim, color, 34, 620, center)
	local title = Kit.label(dim, { name = "PetName", text = Kit.petText(pet), height = 50, stroke = 5, color = color, size = UDim2.new(1, -40, 0, 64), pos = UDim2.new(0, 20, 0.45, 196), z = 6 })
	if rarity.order >= 7 or pet.v == "Rainbow" or pet.v == "Inverted" then
		title.TextColor3 = C.white
		Kit.rainbow(title)
	end
	Kit.label(dim, {
		name = "Rarity",
		text = `{string.upper(Pets.Defs[pet.id].rarity)}{if pet.new then "   •   NEW PET!" else ""}`,
		height = 26,
		color = C.white,
		size = UDim2.new(1, 0, 0, 32),
		pos = UDim2.new(0, 0, 0.45, -258),
		z = 6,
	})
	Kit.label(dim, { name = "Odds", text = Kit.oddsText(pet), height = 36, stroke = 4, size = UDim2.new(1, 0, 0, 44), pos = UDim2.new(0, 0, 0.45, 256), z = 6 })
	local flash = make("Frame", { Name = "Flash", BackgroundColor3 = C.white, Size = UDim2.fromScale(1, 1), ZIndex = 9 }, dim)
	Kit.tween(flash, { BackgroundTransparency = 1 }, TweenInfo.new(0.7))
	-- turn slowly until tapped or bored
	tapped = false
	local camera = view.CurrentCamera
	local away = camera.CFrame
	local started = os.clock()
	while os.clock() - started < 4 and not tapped do
		local turn = CFrame.new(middle) * CFrame.Angles(0, math.sin((os.clock() - started) * 1.3) * 0.7, 0) * CFrame.new(-middle)
		camera.CFrame = turn * away
		task.wait()
	end
	Kit.clear(dim)
	Kit.tween(dim, { BackgroundTransparency = 1 }, TweenInfo.new(0.2))
	task.wait(0.2)
	dim:Destroy()
end

local function queueScene(pet)
	if #scenes < 3 then
		table.insert(scenes, pet)
	end
	if playing then
		return
	end
	playing = true
	while #scenes > 0 do
		playScene(table.remove(scenes, 1))
	end
	playing = false
end

-- "Alex rolled ..." for everyone ----------------------------------------------------
local function banners()
	local queue, busy = {}, false
	local function show(entry)
		local pet = entry.pet
		local rarity = rarityOf(pet)
		local row = Kit.card(Hud.stack, { name = "Banner", color = rarity.color:Lerp(C.ink, 0.12), piece = "block", size = UDim2.fromOffset(620, 64), order = 2 })
		local ring = make("Frame", { Name = "Edge", Size = UDim2.fromScale(1, 1), ZIndex = 0 }, row)
		if Art.has("ring") then
			local _, picture = Kit.skin(ring, "ring", { color = C.white })
			Kit.rainbow(picture)
		else
			ring.BackgroundTransparency = 1
			Kit.rainbow(Kit.stroke(row, 4, C.white))
		end
		Kit.petView(row, pet, { size = UDim2.fromOffset(92, 92), pos = UDim2.new(0, 48, 0.5, 0), anchor = Vector2.new(0.5, 0.5), z = 3 })
		Kit.label(row, { name = "Who", text = `{entry.who} rolled {Kit.petText(pet)}`, height = 21, stroke = 3, size = UDim2.new(1, -120, 0, 30), pos = UDim2.fromOffset(104, 6), z = 3 }).TextScaled = #entry.who
				+ #Kit.petText(pet)
			> 38
		Kit.label(row, { name = "Odds", text = Format.oneIn(entry.x), height = 20, stroke = 3, color = C.gold, size = UDim2.new(1, -120, 0, 24), pos = UDim2.fromOffset(104, 35), z = 3 })
		local scale = make("UIScale", { Scale = 0.4 }, row)
		Kit.tween(scale, { Scale = 1 })
		Sound.play("epic")
		task.wait(if #queue > 0 then 2 else 4.5)
		Kit.tween(scale, { Scale = 0 }, TweenInfo.new(0.2))
		task.wait(0.2)
		row:Destroy()
	end
	State.on("RareRoll", function(who, pet, x)
		pcall(function()
			local channel = TextChatService:FindFirstChild("TextChannels") and TextChatService.TextChannels:FindFirstChild("RBXGeneral")
			if channel then
				local hex = rarityOf(pet).color:ToHex()
				channel:DisplaySystemMessage(`<font color="#{hex}"><b>{who} rolled {Kit.petText(pet)} ({Format.oneIn(x)})!</b></font>`)
			end
		end)
		if #queue < 5 then
			table.insert(queue, { who = who, pet = pet, x = x })
		end
		if busy then
			return
		end
		busy = true
		while #queue > 0 do
			show(table.remove(queue, 1))
		end
		busy = false
	end)
end

-- the bar --------------------------------------------------------------------------
function RollBar.start()
	local root = Kit.screen("Roll", 2, 580)
	sceneRoot = Kit.screen("Cutscene", 25)
	stage = make("Frame", { Name = "Reveal", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -152), Size = UDim2.fromOffset(1200, 190) }, root)
	stageScale = make("UIScale", {}, stage)
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, stage)

	local bar = make("Frame", { Name = "Bar", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.fromOffset(760, 134) }, root)
	local streak = Kit.bar(bar, { size = UDim2.fromOffset(290, 26), anchor = Vector2.new(0.5, 0), pos = UDim2.new(0.5, 0, 0, 0), color = C.gold, height = 15 })
	streak.frame.Name = "Streak"
	-- the bar makes room for windows
	local out = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	Kit.onWindow(function(open)
		Kit.tween(bar, { Position = UDim2.new(0.5, 0, 1, if open then 170 else -10) }, out)
		stage.Visible = not open
	end)

	local nextAt, sentAt, held = 0, 0, false
	local rollTime = Config.Roll.COOLDOWN
	local roll, fill, die
	local function ask()
		if os.clock() < nextAt then
			return
		end
		sentAt = os.clock()
		nextAt = sentAt + rollTime + 0.02
		State.fire("Roll")
		fill.Size = UDim2.fromScale(0, 1)
		Kit.tween(fill, { Size = UDim2.fromScale(1, 1) }, TweenInfo.new(rollTime, Enum.EasingStyle.Linear))
		die.Rotation = -10
		Kit.tween(die, { Rotation = 350 }, TweenInfo.new(math.min(rollTime * 0.8, 0.7), Enum.EasingStyle.Back, Enum.EasingDirection.Out))
	end
	roll = Kit.button(bar, {
		name = "RollButton",
		text = "ROLL",
		color = C.gold,
		height = 48,
		piece = "hero",
		glint = true,
		size = UDim2.fromOffset(290, 98),
		anchor = Vector2.new(0.5, 1),
		pos = UDim2.new(0.5, 0, 1, 0),
		onClick = ask,
	})
	roll.label.UIStroke.Thickness = 5
	roll.label.Position = UDim2.fromOffset(40, 0)
	die = Kit.icon(roll.frame, "dice", { size = UDim2.fromOffset(122, 122), anchor = Vector2.new(0.5, 0.5), pos = UDim2.new(0, 46, 0.5, -10), rotation = -10, z = 4 })
	local inset = if Art.works then 11 else 0 -- the painted button has a golden rim
	local room = make("Frame", { Name = "Room", BackgroundTransparency = 1, Position = UDim2.fromOffset(inset, inset), Size = UDim2.new(1, -inset * 2, 1, -inset * 2 - 3) }, roll.frame.Face)
	fill = make("Frame", { Name = "Cooldown", BackgroundColor3 = C.white, BackgroundTransparency = 0.62, Size = UDim2.fromScale(1, 1), ZIndex = 1 }, room)
	Kit.corner(fill, 32 - inset)
	roll.frame.MouseButton1Down:Connect(function()
		held = true
	end)
	roll.frame.MouseButton1Up:Connect(function()
		held = false
	end)
	roll.frame.MouseLeave:Connect(function()
		held = false
	end)
	ContextActionService:BindAction("Roll", function(_, state)
		held = state == Enum.UserInputState.Begin
		return Enum.ContextActionResult.Pass
	end, false, Enum.KeyCode.R, Enum.KeyCode.ButtonY)

	-- two square buttons on each side
	local function side(name, x, icon, onClick)
		local button =
			Kit.button(bar, { name = name, text = "", height = 17, radius = 24, size = UDim2.fromOffset(104, 80), anchor = Vector2.new(0, 1), pos = UDim2.new(0, x, 1, 0), onClick = onClick })
		Kit.icon(button.frame, icon, { size = UDim2.fromOffset(66, 66), anchor = Vector2.new(0.5, 0), pos = UDim2.new(0.5, 0, 0, -12), z = 3 })
		button.label.Position = UDim2.new(0, -4, 1, -34)
		button.label.Size = UDim2.new(1, 8, 0, 24)
		button.label.TextWrapped = false
		button.label.ZIndex = 4
		button.label.UIStroke.Thickness = 3
		return button
	end
	local autoRoll, fight, pool
	fight = side("AutoFarm", 4, "sword", function()
		State.fire("Setting", "autoFarm", not State.profile.settings.autoFarm)
	end)
	autoRoll = side("AutoRoll", 118, "dice", function()
		if State.stats().autoRoll then
			State.fire("Setting", "autoRoll", not State.profile.settings.autoRoll)
		else
			Hud.notify(`Auto Roll costs {Config.Upgrades[1].cost} gems in Upgrades!`, "info")
			Kit.panels.Upgrades.open()
		end
	end)
	pool = side("Pool", 538, "clover", function()
		PoolPanel.show()
	end)
	side("Hub", 652, "home", function()
		State.fire("Teleport", "hub")
	end).set("Hub", true, C.blue)
	local _, _, luckText = Kit.chip(bar, { name = "Luck", icon = "clover", ink = rgb(170, 255, 150), tall = 30, height = 16, anchor = Vector2.new(0.5, 0), pos = UDim2.fromOffset(113, 0) })
	local _, _, paceText = Kit.chip(bar, { name = "Pace", icon = "paw", tall = 30, height = 16, anchor = Vector2.new(0.5, 0), pos = UDim2.fromOffset(647, 0) })

	local function draw()
		local profile, stats = State.profile, State.stats()
		rollTime = stats.rollTime
		luckText(`Luck x{Format.number(stats.luck)}`)
		paceText(`{stats.hatch} per {string.format("%.1f", stats.rollTime)}s`)
		local autoOn = stats.autoRoll and profile.settings.autoRoll
		autoRoll.set(if not stats.autoRoll then "Auto" elseif autoOn then "Auto ON" else "Auto OFF", true, if autoOn then C.green else C.grey)
		fight.set(if profile.settings.autoFarm then "Fight ON" else "Fight OFF", true, if profile.settings.autoFarm then C.green else C.grey)
		pool.set("Odds", true, C.purple)
		local n = profile.rolls
		local toLucky, toRainbow = 10 - n % 10, 100 - n % 100
		local bonus = Formulas.bonusRoll(n + 1)
		if bonus then
			streak.set(1, `NEXT: {bonus.name}! {Format.number(bonus.luck * stats.bonus)}x LUCK`)
		else
			streak.set(n % 10 / 10, `Lucky in {toLucky}   Rainbow in {toRainbow}`)
		end
		roll.set("ROLL", true, if not bonus then C.gold elseif bonus.every == 100 then C.pink else C.green)
	end
	State.watch({ "rolls", "settings", "upgrades", "skills", "boosts", "zone", "mastery", "equipped", "indexClaimed" }, draw)
	workspace:GetAttributeChangedSignal("Weather"):Connect(draw)

	State.on("Rolled", function(zone, results, bonus, seconds)
		rollTime = seconds
		if bonus then
			local shout = Kit.label(root, { name = "Shout", text = bonus, height = 40, stroke = 5, size = UDim2.new(1, 0, 0, 50), pos = UDim2.new(0, 0, 1, -400), z = 4 })
			Kit.rainbow(shout)
			local scale = make("UIScale", { Scale = 0.3 }, shout)
			Kit.tween(scale, { Scale = 1 })
			Sound.play("swoosh")
			task.delay(1.3, shout.Destroy, shout)
		end
		local scene = nil
		for _, pet in results do
			if wantsScene(pet) and (not scene or rank(pet) > rank(scene)) then
				scene = pet
			end
		end
		if scene then
			task.spawn(queueScene, scene)
		end
		if not playing then
			reveal(zone, results, seconds)
		end
	end)
	banners()

	RunService.Heartbeat:Connect(function()
		if os.clock() >= nextAt then
			local settings = State.profile.settings
			if held or (settings.autoRoll and (State.profile.upgrades.autoroll or 0) > 0) then
				ask()
			end
		end
	end)
end

return RollBar
