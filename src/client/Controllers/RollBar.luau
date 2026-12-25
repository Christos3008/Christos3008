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
local Reveal = require(script.Parent.Reveal)
local SkillPanel = require(script.Parent.SkillPanel)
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
	if rarity.order >= 3 and Art.has("fx_ring") then -- from Rare on, a wave of light; from Epic on, a flash
		local spot = UDim2.fromOffset(TILE / 2, 58)
		local wave = Art.picture(tile.holder, "fx_ring", { AnchorPoint = Vector2.new(0.5, 0.5), Position = spot, Size = UDim2.fromOffset(30, 30), ImageColor3 = rarity.color, ZIndex = 4 })
		local side = 130 + rarity.order * 26
		Kit.tween(wave, { Size = UDim2.fromOffset(side, side), ImageTransparency = 1 }, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
		table.insert(tile.extras, wave)
		if rarity.order >= 4 then
			local flare = Art.picture(
				tile.holder,
				"fx_flare",
				{ AnchorPoint = Vector2.new(0.5, 0.5), Position = spot, Size = UDim2.fromOffset(300, 300), ImageColor3 = rarity.color:Lerp(C.white, 0.5), ZIndex = 5 }
			)
			Kit.tween(flare, { Size = UDim2.fromOffset(60, 60), ImageTransparency = 1, Rotation = 60 }, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
			table.insert(tile.extras, flare)
			Kit.burst(tile.holder, rarity.color, 8, 100, spot)
		end
	end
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

local function queueScene(pet)
	if #scenes < 3 then
		table.insert(scenes, pet)
	end
	if playing then
		return
	end
	playing = true
	while #scenes > 0 do
		Reveal.play(sceneRoot, table.remove(scenes, 1))
	end
	playing = false
end

RollBar.scene = queueScene -- for the test button in Studio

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
		task.spawn(Reveal.pillar, who, pet, x)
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
	Kit.spots.roll = roll.frame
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
			Hud.notify("Auto Roll is waiting in the Skill Tree!", "info")
			SkillPanel.show("auto1")
		end
	end)
	local grow = side("Tree", 538, "tree", function()
		Kit.panels.Skills.open()
	end)
	grow.set("Tree", true, C.purple)
	Kit.spots.tree, Kit.spots.auto = grow.frame, autoRoll.frame
	local ready = Kit.coin(grow.frame, { name = "Ready", color = C.red, text = "1", size = 32, anchor = Vector2.new(0.5, 0.5), pos = UDim2.new(1, -8, 0, 4), z = 6 })
	ready.Visible = false
	task.spawn(function() -- how many upgrades could be bought right now
		while true do
			local count = SkillPanel.ready()
			if count > 0 and not ready.Visible then
				ready.Size = UDim2.fromOffset(8, 8)
				Kit.tween(ready, { Size = UDim2.fromOffset(32, 32) })
			end
			ready.Visible = count > 0
			ready.Label.Text = if count > 9 then "9+" else tostring(count)
			task.wait(0.5)
		end
	end)
	pool = side("Pool", 652, "clover", function()
		PoolPanel.show()
	end)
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
		local every = stats.every
		local toLucky, toRainbow = every.lucky - n % every.lucky, every.rainbow - n % every.rainbow
		local bonus = Formulas.bonusRoll(n + 1, every)
		if bonus then
			streak.set(1, `NEXT: {bonus.name}! {Format.number(bonus.luck * stats.bonus)}x LUCK`)
		else
			streak.set(
				n % every.lucky / every.lucky,
				if every.comet then `Lucky {toLucky}   Rainbow {toRainbow}   Comet {every.comet - n % every.comet}` else `Lucky in {toLucky}   Rainbow in {toRainbow}`
			)
		end
		roll.set("ROLL", true, if not bonus then C.gold elseif bonus.id == "comet" then C.purple elseif bonus.id == "rainbow" then C.pink else C.green)
	end
	State.watch({ "rolls", "settings", "tree", "skills", "boosts", "zone", "mastery", "equipped", "indexClaimed" }, draw)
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
			if held or (settings.autoRoll and State.profile.tree.auto1) then
				ask()
			end
		end
	end)
end

return RollBar
