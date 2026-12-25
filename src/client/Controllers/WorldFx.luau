-- Everything alive in the world that isn't a monster or a pet: stages, gates, portals, chests, foundry pads, weather,
-- the light of each island, switching between worlds, the quest arrow and the meteor.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Air = require(script.Parent.Air)
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Landscape = require(ReplicatedStorage.Shared.Landscape)
local LostStars = require(ReplicatedStorage.Shared.LostStars)
local MachineModel = require(ReplicatedStorage.Shared.MachineModel)
local PetModel = require(ReplicatedStorage.Shared.PetModel)
local Race = require(ReplicatedStorage.Shared.Race)
local FishPanel = require(script.Parent.FishPanel)
local Kit = require(script.Parent.Kit)
local Meshes = require(script.Parent.Meshes)
local PoolPanel = require(script.Parent.PoolPanel)
local Rig = require(script.Parent.Rig)
local Shake = require(script.Parent.Shake)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)

local WorldFx = {}
local player = Players.LocalPlayer
local C = Kit.Colors
local rgb = Color3.fromRGB
local here = { world = 1, zone = 0 } -- where the player is now

local function rootPart()
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart")
end
local function prompt(parent, action, object, distance, onUse)
	local p = Kit.make("ProximityPrompt", { ActionText = action, ObjectText = object, HoldDuration = 0, MaxActivationDistance = distance, RequiresLineOfSight = false }, parent)
	p.Triggered:Connect(onUse)
	return p
end

-- stages show the island's Divine pet, larger than life -----------------------------
local shows = {} -- [zone] = { rig, base }
local function stages(map)
	for index in Config.Zones do
		local stage = map.Zones:WaitForChild(`Zone{index}`):WaitForChild("Stage")
		local id = PoolPanel.star(index)
		stage.Tag.Gui.Label.Text = `{id}\n{Kit.oddsText({ id = id })}`
		prompt(stage.Tag, "See odds", `{Config.Zones[index].name} pets`, 34, function()
			PoolPanel.show(index)
		end)
	end
end
local showStage
function showStage(zone, wanted)
	local show = shows[zone]
	if wanted and not show then
		local id = PoolPanel.star(zone)
		local rig = Rig.new(PetModel.build(id), 3.4)
		rig.model.Parent = workspace
		show = { rig = rig, base = CFrame.new(Config.stagePosition(zone) + Vector3.new(0, 5, 0)) * CFrame.Angles(0, math.pi, 0) }
		shows[zone] = show
		Meshes.when(Meshes.pet(id), nil, 2, function()
			if shows[zone] == show then
				showStage(zone, false)
				showStage(zone, true)
			end
		end)
	elseif show and not wanted then
		show.rig.model:Destroy()
		shows[zone] = nil
	end
end

local function gates(map)
	for index, zone in Config.Zones do
		local gate = map.Zones[`Zone{index}`]:FindFirstChild("Gate")
		if not gate then
			continue
		end
		local tag = Kit.make("BillboardGui", { Size = UDim2.fromScale(14, 6), MaxDistance = 170, LightInfluence = 0 }, gate)
		local label = Kit.label(tag, {})
		label.TextScaled = true
		local unlock = prompt(gate, "Unlock", zone.name, 18, function()
			State.fire("UnlockZone")
		end)
		local wasOpen = nil
		State.watch({ "zone", "coins" }, function()
			local open = State.profile.zone >= index
			local isNext = State.profile.zone == index - 1
			label.Text = if isNext then `{zone.name}\n{Format.number(math.min(State.profile.coins, zone.cost))} / {Format.number(zone.cost)}` else `Locked\n{Format.number(zone.cost)} coins`
			unlock.Enabled = isNext
			if open == wasOpen then
				return
			end
			-- The curtain only exists while the island is locked. Collision is local; the server guards rewards itself.
			gate.CanCollide = not open
			tag.Enabled = not open
			if open and wasOpen == false then
				local burst = Kit.make("ParticleEmitter", {
					Color = ColorSequence.new(zone.accent),
					LightEmission = 0.8,
					Size = NumberSequence.new(1.4, 0),
					Lifetime = NumberRange.new(0.8, 1.6),
					Speed = NumberRange.new(8, 22),
					SpreadAngle = Vector2.new(180, 180),
					Rate = 0,
				}, gate)
				burst:Emit(80)
				Sound.play("unlock")
				Sound.duck(2.5)
				Kit.tween(gate, { Transparency = 1 }, TweenInfo.new(0.8))
			else
				gate.Transparency = if open then 1 else 0.2
			end
			wasOpen = open
		end)
	end
end

local function portals(map)
	local spinning = {}
	for world = 2, #Config.Worlds do
		local model = map.Hub:WaitForChild(`Portal{world}`)
		local def, before = Config.Worlds[world], (world - 1) * Config.PER_WORLD
		State.watch({ "zone" }, function()
			local open = State.profile.zone >= before
			model.Tag.Gui.Label.Text = if open then string.upper(def.name) else `{string.upper(def.name)}\nUnlock {Config.Zones[before].name}`
			model.Pool.Color = if open then def.color:Lerp(C.white, 0.35) else rgb(70, 66, 96)
			model.Pool.Transparency = if open then 0.35 else 0.6
		end)
		table.insert(spinning, { part = model.Swirl, base = model.Swirl.CFrame })
		local back = map.Arrivals:WaitForChild(`World{world}`):WaitForChild("Return")
		table.insert(spinning, { part = back.Swirl, base = back.Swirl.CFrame })
	end
	return spinning
end

-- the hidden chest of the island the player is on -------------------------------------
local chest = nil -- { zone, model, lid, use }
local function drawChest(zone)
	if chest then
		chest.model:Destroy()
		chest = nil
	end
	if zone == 0 or zone > State.profile.zone then
		return
	end
	local at = Config.chestPosition(zone)
	local ground = Landscape.height(at.X, at.Z) or 0
	local center = Config.zoneCenter(zone)
	local base = CFrame.lookAt(at + Vector3.new(0, ground - 0.2, 0), Vector3.new(center.X, ground - 0.2, center.Z))
	local model = Instance.new("Model")
	model.Name = "HiddenChest"
	local function block(shape, size, cf, color, material)
		return Kit.make("Part", { Shape = shape, Size = size, CFrame = cf, Color = color, Material = material, Anchored = true, CanCollide = false }, model)
	end
	local B, Y = Enum.PartType.Block, Enum.PartType.Cylinder
	local wood, gold = rgb(150, 92, 52), rgb(255, 200, 70)
	local box = block(B, Vector3.new(4.4, 2.2, 3), base * CFrame.new(0, 1.1, 0), wood, Enum.Material.WoodPlanks)
	block(B, Vector3.new(4.6, 0.4, 3.2), base * CFrame.new(0, 2, 0), gold, Enum.Material.Metal)
	local open = State.profile.chests[tostring(zone)] ~= nil
	local hinge = base * CFrame.new(0, 2.2, 1.5) * CFrame.Angles(if open then 1.7 else 0, 0, 0)
	block(Y, Vector3.new(4.4, 3, 3), hinge * CFrame.new(0, 0.1, -1.5), wood:Lerp(gold, 0.15), Enum.Material.WoodPlanks)
	for side = -1, 1, 2 do
		block(B, Vector3.new(0.5, 2.3, 3.2), base * CFrame.new(side * 1.7, 1.1, 0), gold, Enum.Material.Metal)
	end
	model.Parent = workspace
	chest = { zone = zone, model = model, open = open }
	if open then
		block(B, Vector3.new(3.8, 0.5, 2.4), base * CFrame.new(0, 2.1, 0), rgb(255, 226, 120), Enum.Material.Neon)
	else
		block(B, Vector3.new(0.8, 0.9, 0.3), base * CFrame.new(0, 2.1, -1.6), gold, Enum.Material.Neon)
		Kit.make("ParticleEmitter", {
			Color = ColorSequence.new(gold),
			LightEmission = 0.9,
			Size = NumberSequence.new(0.5, 0),
			Rate = 5,
			Lifetime = NumberRange.new(1, 1.8),
			Speed = NumberRange.new(1, 3),
			SpreadAngle = Vector2.new(60, 60),
		}, box)
		prompt(box, "Open", "Hidden chest", 13, function()
			State.fire("OpenChest", zone)
		end)
	end
end

local buildPad = nil
local function foundryPads()
	local plot = player:GetAttribute("Plot")
	while not plot do
		player:GetAttributeChangedSignal("Plot"):Wait()
		plot = player:GetAttribute("Plot")
	end
	local pad =
		Kit.make("Part", { Name = "BuildPad", Anchored = true, CanCollide = false, Size = Vector3.new(7, 0.3, 7), Material = Enum.Material.Neon, Color = C.green, Transparency = 0.35 }, workspace)
	buildPad = pad
	local tag = Kit.make("BillboardGui", { Size = UDim2.fromScale(12, 4), StudsOffsetWorldSpace = Vector3.new(0, 5, 0), MaxDistance = 90, LightInfluence = 0 }, pad)
	local label = Kit.label(tag, {})
	label.TextScaled = true
	local nextIndex = 1
	local build = prompt(pad, "Build", "", 9, function()
		State.fire("BuyMachine", nextIndex)
	end)
	State.watch({ "machines", "skills" }, function()
		nextIndex = nil
		for index in Config.Machines do
			if not State.profile.machines[tostring(index)] then
				nextIndex = index
				break
			end
		end
		pad.Parent = if nextIndex then workspace else nil
		if nextIndex then
			local def = Config.Machines[nextIndex]
			local slot = MachineModel.slot(nextIndex)
			if (nextIndex - 1) % Config.Foundry.DECK == 0 and nextIndex > 1 then
				-- the next deck has no floor yet: build it from the edge of the last one
				slot = CFrame.new(0, slot.Y, (MachineModel.deckOf(nextIndex) - 2) * 60 + Config.PLOT_SIZE / 2 - 5)
			end
			pad.CFrame = Config.plotCFrame(plot) * slot * CFrame.new(0, 0.3, 0)
			label.Text = `{def.name}\n{Format.number(Formulas.machineCost(nextIndex, 0, State.stats().machinePrice))} coins`
			build.ObjectText = def.name
		end
	end)
	-- Upgrade prompts and level tags on machines that are already built.
	local folder = workspace:WaitForChild(`Foundry_{player.UserId}`)
	local function decorate(model)
		local index = tonumber(model.Name)
		local core = model.PrimaryPart or model:WaitForChild("Part", 5)
		if not index or not core then
			return
		end
		local gui = Kit.make("BillboardGui", { Size = UDim2.fromScale(10, 2.2), StudsOffsetWorldSpace = Vector3.new(0, 11, 0), MaxDistance = 70, LightInfluence = 0, Adornee = core }, model)
		local text = Kit.label(gui, {})
		text.TextScaled = true
		local upgrade = prompt(core, "Upgrade", "", 9, function()
			State.fire("BuyMachine", index)
		end)
		local function refresh()
			local level = model:GetAttribute("Level") or 1
			text.Text = `{Config.Machines[index].name} Lv. {level}`
			upgrade.Enabled = level < Config.Foundry.MAX_LEVEL
			upgrade.ObjectText = `{Format.number(Formulas.machineCost(index, level, State.stats().machinePrice))} coins`
		end
		model:GetAttributeChangedSignal("Level"):Connect(refresh)
		refresh()
	end
	folder.ChildAdded:Connect(decorate)
	for _, model in folder:GetChildren() do
		decorate(model)
	end
end

-- Only the world the player is in is drawn; the other two cost nothing.
local function worldParts(map)
	local parts = {}
	for world = 1, #Config.Worlds do
		parts[world] = { { map.Skies:WaitForChild(`Sky{world}`), map.Skies }, { map.Skies:WaitForChild(`Sea{world}`), map.Skies } }
		table.insert(parts[world], { map.Skies:WaitForChild(`Races{world}`), map.Skies })
		if world == 1 then
			table.insert(parts[world], { map.Hub, map })
			table.insert(parts[world], { map.Plots, map })
		else
			table.insert(parts[world], { map.Arrivals:WaitForChild(`World{world}`), map.Arrivals })
		end
	end
	parts[0] = { { map:WaitForChild("Arena"), map } } -- the Rift counts as world 0
	for index in Config.Zones do
		table.insert(parts[Config.worldOf(index)], { map.Zones[`Zone{index}`], map.Zones })
	end
	-- small things on far islands are not drawn either
	local details = {}
	for index in Config.Zones do
		local detail = map.Zones[`Zone{index}`]:FindFirstChild("Detail")
		if detail then
			details[index] = { model = detail, home = detail.Parent, center = Config.zoneCenter(index) }
		end
	end
	local function near(eye)
		local reach = if State.profile.settings.lowDetail then 130 else 330
		for _, detail in details do
			local wanted = if (detail.center - eye).Magnitude < reach then detail.home else nil
			if detail.model.Parent ~= wanted then
				detail.model.Parent = wanted
			end
		end
	end
	return function(world)
		local low = State.profile.settings.lowDetail
		for w, list in parts do
			for i, entry in list do
				entry[1].Parent = if w == world and not (low and i == 1 and w > 0) then entry[2] else nil
			end
		end
		for material, color in Landscape.Colors[math.max(1, world)] do
			workspace.Terrain:SetMaterialColor(material, color)
		end
	end,
		near
end

-- a big soft title when stepping onto an island
local function placeTitle()
	local root = Kit.screen("Place", 4)
	local title = Kit.label(root, { name = "Title", height = 46, stroke = 4, size = UDim2.new(1, 0, 0, 56), pos = UDim2.fromScale(0, 0.24) })
	local line = Kit.label(root, { name = "Line", height = 20, stroke = 3, color = C.white, size = UDim2.new(1, 0, 0, 26), pos = UDim2.new(0, 0, 0.24, 56) })
	local run = 0
	local function fade(value, time)
		for _, label in { title, line } do
			Kit.tween(label, { TextTransparency = value }, TweenInfo.new(time))
			Kit.tween(label.UIStroke, { Transparency = value }, TweenInfo.new(time))
		end
	end
	title.TextTransparency, line.TextTransparency = 1, 1
	title.UIStroke.Transparency, line.UIStroke.Transparency = 1, 1
	local function racing()
		return player:GetAttribute("Race") ~= nil
	end
	player:GetAttributeChangedSignal("Race"):Connect(function() -- the countdown needs the room
		if racing() then
			run += 1
			fade(1, 0.15)
		end
	end)
	return function()
		run += 1
		if racing() then
			return
		end
		local mine = run
		local world = Config.Worlds[here.world]
		if here.world == 0 then
			title.Text, line.Text = "The Rift", `Depth {State.profile.raidDepth}  •  Dodge what glows red!`
			title.TextColor3 = rgb(214, 130, 255)
		elseif here.zone > 0 then
			local zone = Config.Zones[here.zone]
			local stars = Formulas.stars(State.profile.mastery[tostring(here.zone)] or 0)
			title.Text, line.Text = zone.name, `{world.name}  •  Island {here.zone}{if stars > 0 then "  " .. string.rep("★", stars) else ""}`
			title.TextColor3 = zone.accent:Lerp(C.white, 0.35)
		else
			title.Text, line.Text = world.name, world.blurb
			title.TextColor3 = world.color
		end
		fade(0, 0.4)
		task.wait(2.4)
		if run == mine then
			fade(1, 0.8)
		end
	end
end

-- the arrow that shows where the current quest is ------------------------------------------
local function questGoal()
	local profile = State.profile
	local quest = Config.MainQuests[profile.main]
	if not quest or profile.mainProgress >= quest.goal or here.world == 0 then
		return nil
	end
	local world = here.world
	local function enter(zone) -- the way to an island: its gate, or the portal to its world
		if Config.worldOf(zone) ~= world then
			return if world == 1 then Config.portalCFrame(Config.worldOf(zone)).Position else Config.returnPortal(world).Position
		end
		return Config.zoneCenter(zone) - Vector3.new(0, 0, Config.ZONE_RADIUS - 5)
	end
	local kind = quest.kind
	if kind == "break" or kind == "captain" or kind == "vault" or kind == "boss" or kind == "mastery" then
		return if here.zone == 0 then enter(profile.zone) + Vector3.new(0, 0, 30) else nil
	elseif kind == "zone" then
		local nextZone = Config.Zones[profile.zone + 1]
		return if nextZone and profile.coins >= nextZone.cost then enter(profile.zone + 1) elseif here.zone == 0 then enter(profile.zone) + Vector3.new(0, 0, 30) else nil
	elseif kind == "machines" and buildPad and buildPad.Parent and world == 1 then
		return buildPad.Position
	elseif kind == "chest" and here.zone > 0 and chest and not chest.open then
		return Config.chestPosition(here.zone)
	elseif kind == "meteor" and world == 1 and (workspace:GetAttribute("MeteorEnds") or 0) > State.now() then
		return Config.METEOR_POS
	elseif kind == "stars" and here.zone > 0 then
		local best, distance = nil, math.huge
		local root = rootPart()
		for index = 1, 3 do
			local star = LostStars.ById[`{here.zone}_{index}`]
			local far = if star and root and not profile.lost[star.id] then (star.position - root.Position).Magnitude else math.huge
			if far < distance then
				best, distance = star.position, far
			end
		end
		return best
	elseif kind == "raid" and world == 1 and workspace:GetAttribute("RaidPhase") == "open" then
		return Config.RIFT_POS
	elseif kind == "charm" and world == 1 and here.zone == 0 then
		return Config.FORGE_POS
	end
	return nil
end
local function guide()
	local goalPart = Kit.make("Part", { Name = "QuestGoal", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one }, workspace)
	local to = Kit.make("Attachment", {}, goalPart)
	local from = Kit.make("Attachment", { Position = Vector3.new(0, -2, 0) }, nil)
	local beam = Kit.make("Beam", {
		Attachment0 = from,
		Attachment1 = to,
		Color = ColorSequence.new(rgb(120, 255, 130), rgb(255, 236, 110)),
		LightEmission = 0.6,
		LightInfluence = 0,
		Width0 = 1.1,
		Width1 = 1.1,
		FaceCamera = true,
		Segments = 1,
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.08, 0.35), NumberSequenceKeypoint.new(1, 0.35) }),
		Enabled = false,
	}, goalPart)
	local tag = Kit.make("BillboardGui", { Size = UDim2.fromOffset(70, 70), StudsOffsetWorldSpace = Vector3.new(0, 7, 0), AlwaysOnTop = true, LightInfluence = 0, Enabled = false }, goalPart)
	Kit.label(tag, { text = "▼", height = 54, color = rgb(120, 255, 130), stroke = 4 })
	return function()
		local root = rootPart()
		local goal = root and questGoal()
		if goal and (goal - root.Position).Magnitude < 14 then
			goal = nil
		end
		beam.Enabled, tag.Enabled = goal ~= nil, goal ~= nil
		if goal then
			from.Parent = root
			goalPart.Position = Vector3.new(goal.X, 1.5, goal.Z)
		end
	end
end

local function meteor()
	State.on("Meteor", function(kind, position)
		if kind == "falling" then
			if here.world == 1 then
				Sound.play("falling")
			end
			local rock = Kit.make("Part", {
				Shape = Enum.PartType.Ball,
				Size = Vector3.one * 20,
				Material = Enum.Material.Slate,
				Color = rgb(62, 54, 78),
				Anchored = true,
				CanCollide = false,
				CanQuery = false,
				Position = position + Vector3.new(260, 520, -200),
			}, workspace)
			Kit.make("Fire", { Size = 30, Heat = 25, Color = rgb(120, 220, 255), SecondaryColor = rgb(190, 90, 255) }, rock)
			TweenService:Create(rock, TweenInfo.new(5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = position + Vector3.new(0, 8, 0) }):Play()
			task.wait(5)
			rock:Destroy()
		end
		if here.world ~= 1 then
			return
		end
		-- impact, or the final explosion
		Kit.make("Explosion", { Position = position + Vector3.new(0, 6, 0), BlastPressure = 0, BlastRadius = 26, DestroyJointRadiusPercent = 0 }, workspace)
		Sound.play("boom")
		Shake.add(1.2)
	end)
end

function WorldFx.start()
	local map = workspace:WaitForChild("Map")
	for _, name in { "Zones", "Arrivals", "Skies", "Hub", "Plots" } do
		map:WaitForChild(name)
	end
	stages(map)
	gates(map)
	local spinning = portals(map)
	prompt(map.Hub:WaitForChild("Forge"):WaitForChild("Spot"), "Forge charms", "Charm Forge", 14, function()
		Kit.panels.Charms.open()
	end)
	prompt(map.Hub:WaitForChild("BaitShop"):WaitForChild("Spot"), "Look at rods", "Bait & Rods", 14, function()
		FishPanel.open(1)
	end)
	prompt(map.Hub:WaitForChild("TripOffice"):WaitForChild("Spot"), "Plan a trip", "Expeditions", 14, function()
		Kit.panels.Trips.open()
	end)
	prompt(map.Hub:WaitForChild("RaceClub"):WaitForChild("Spot"), "See the courses", "Race Club", 14, function()
		Kit.panels.Races.open()
	end)
	for _, def in Race.Courses do
		local gate = map.Skies:WaitForChild(`Races{def.world}`):WaitForChild(`Start_{def.id}`)
		prompt(gate:WaitForChild("Spot"), "Start race", def.name, 26, function()
			State.fire("StartRace", def.id)
		end)
	end
	local star = {}
	for _, part in map.Hub:GetChildren() do
		if part.Name == "HubStar" then
			table.insert(star, { part = part, offset = CFrame.new(0, -21.4, 0) * part.CFrame })
		end
	end
	local meteorLabel = map.Hub.MeteorTimer.Gui.Label
	local showWorld, showDetail = worldParts(map)
	showWorld(1)
	task.spawn(foundryPads)
	Air.setup()
	local function applyLook()
		Air.apply(here.world, here.zone)
	end
	workspace:GetAttributeChangedSignal("Weather"):Connect(applyLook)
	task.spawn(applyLook)
	meteor()
	local announce = placeTitle()
	local point = guide()

	local low = nil
	State.watch({ "settings" }, function()
		if State.profile.settings.lowDetail ~= low then
			low = State.profile.settings.lowDetail
			Lighting.GlobalShadows = not low
			for _, name in { "Bloom", "Sun", "DepthOfField" } do
				local effect = Lighting:FindFirstChild(name)
				if effect then
					effect.Enabled = not low
				end
			end
			showWorld(here.world)
			task.spawn(applyLook)
		end
	end)
	State.watch({ "chests", "zone" }, function()
		drawChest(here.zone)
	end)

	local slow = 1
	local stagePets, stageFrames = {}, {}
	RunService.Heartbeat:Connect(function(dt)
		local clock = os.clock()
		local eye = workspace.CurrentCamera.CFrame.Position
		local root = rootPart()
		-- a portal has to show the new world at once, before the player falls through it
		if root then
			local world, zone = Config.locate(root.Position)
			if Config.inRaid(root.Position) then
				world, zone = 0, 0
			end
			if world ~= here.world then
				showWorld(world)
			end
			if world ~= here.world or zone ~= here.zone and zone > 0 or zone == 0 and here.zone > 0 and root.Position.Z < 175 then
				here.world, here.zone = world, zone
				drawChest(zone)
				task.spawn(applyLook)
				task.spawn(announce)
				Sound.place(world, zone)
			end
		end
		if here.world == 1 and here.zone == 0 then
			local turn = CFrame.new(0, 21.4 + math.sin(clock) * 0.8, 0) * CFrame.Angles(0, clock * 0.6, 0)
			for _, entry in star do
				entry.part.CFrame = turn * entry.offset
			end
		end
		for _, entry in spinning do
			entry.part.CFrame = entry.base * CFrame.Angles(clock * 1.4, 0, 0)
		end
		table.clear(stagePets)
		table.clear(stageFrames)
		for _, show in shows do
			if (show.base.Position - eye).Magnitude < 170 then
				Rig.pose(show.rig, show.base * CFrame.new(0, math.sin(clock * 1.6) * 0.5, 0) * CFrame.Angles(0, clock * 0.6, 0), dt, 0.25, stagePets, stageFrames)
			end
		end
		if #stagePets > 0 then
			workspace:BulkMoveTo(stagePets, stageFrames, Enum.BulkMoveMode.FireCFrameChanged)
		end
		slow += dt
		if slow > 0.25 then
			slow = 0
			Air.follow(eye)
			showDetail(eye)
			for zone in Config.Zones do
				showStage(zone, (Config.stagePosition(zone) - eye).Magnitude < 330)
			end
			point()
			local now = State.now()
			local ends = workspace:GetAttribute("MeteorEnds") or 0
			meteorLabel.Text = if ends > now then `{Format.time(ends - now)}` else `Next meteor {Format.time((workspace:GetAttribute("NextMeteor") or now) - now)}`
		end
	end)
end

return WorldFx
