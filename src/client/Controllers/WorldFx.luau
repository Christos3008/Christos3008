-- World prompts (eggs, gates, foundry pads), weather, the meteor and ambient motion.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local MachineModel = require(ReplicatedStorage.Shared.MachineModel)
local EggPanel = require(script.Parent.EggPanel)
local Kit = require(script.Parent.Kit)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)

local WorldFx = {}
local player = Players.LocalPlayer
local C = Kit.Colors
local rgb = Color3.fromRGB

local function prompt(parent, action, object, distance, onUse)
	local p = Kit.make("ProximityPrompt", { ActionText = action, ObjectText = object, HoldDuration = 0, MaxActivationDistance = distance, RequiresLineOfSight = false }, parent)
	p.Triggered:Connect(onUse)
	return p
end

local function eggsAndGates(map)
	local spinning = {}
	for index, zone in Config.Zones do
		local model = map.Zones:WaitForChild(`Zone{index}`)
		local stand = model:WaitForChild("EggStand")
		local egg = stand:WaitForChild("Egg")
		table.insert(spinning, { model = egg, base = egg:GetPivot() })
		local use = prompt(egg.PrimaryPart, "Open", "", 24, function()
			EggPanel.show(index)
		end)
		State.watch({ "skills" }, function()
			local price = Format.number(Formulas.eggCost(index, State.stats()))
			use.ObjectText = `{zone.egg} ({price} coins)`
			stand.Tag.Gui.Label.Text = `{zone.egg}\n{price}`
		end)
		local gate = model:FindFirstChild("Gate")
		if gate then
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
					Kit.tween(gate, { Transparency = 1 }, TweenInfo.new(0.8))
				else
					gate.Transparency = if open then 1 else 0.2
				end
				wasOpen = open
			end)
		end
	end
	return spinning
end

local function foundryPads()
	local plot = player:GetAttribute("Plot")
	while not plot do
		player:GetAttributeChangedSignal("Plot"):Wait()
		plot = player:GetAttribute("Plot")
	end
	local pad =
		Kit.make("Part", { Name = "BuildPad", Anchored = true, CanCollide = false, Size = Vector3.new(7, 0.3, 7), Material = Enum.Material.Neon, Color = C.green, Transparency = 0.35 }, workspace)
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
			pad.CFrame = Config.plotCFrame(plot) * MachineModel.slot(nextIndex) * CFrame.new(0, 0.3, 0)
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

local SKIES = {
	["Golden Hour"] = { clock = 17.6, ambient = rgb(190, 140, 100), tint = rgb(255, 232, 200) },
	Blizzard = { clock = 12, ambient = rgb(150, 170, 200), tint = rgb(222, 238, 255), particle = { rgb(255, 255, 255), 0.5, 26, 260 } },
	Thunderstorm = { clock = 6.4, ambient = rgb(80, 86, 120), tint = rgb(206, 212, 240), particle = { rgb(160, 200, 255), 0.22, 90, 340 }, lightning = true },
	Aurora = { clock = 1, ambient = rgb(90, 150, 150), tint = rgb(206, 255, 236), particle = { rgb(120, 255, 200), 0.6, 4, 40 } },
	Starfall = { clock = 0, ambient = rgb(120, 100, 170), tint = rgb(236, 220, 255), particle = { rgb(255, 230, 140), 0.7, 45, 60 } },
}

-- Every island has its own light, air and drifting particles. Weather overrides the light while it lasts.
local AMBIENCE = {
	[0] = { clock = 14.4, ambient = rgb(146, 148, 176), air = rgb(199, 217, 255), haze = 1.1, density = 0.26 },
	{ clock = 13.6, ambient = rgb(148, 156, 160), air = rgb(205, 232, 255), haze = 1, density = 0.25, particle = { rgb(255, 200, 224), 0.4, 3, 9 } },
	{ clock = 11.2, ambient = rgb(170, 164, 150), air = rgb(190, 236, 255), haze = 1.2, density = 0.24, tint = rgb(255, 252, 240) },
	{ clock = 16.9, ambient = rgb(182, 144, 112), air = rgb(255, 214, 160), haze = 2.2, density = 0.34, tint = rgb(255, 242, 222), particle = { rgb(255, 214, 150), 0.3, 12, 20 } },
	{ clock = 9.4, ambient = rgb(150, 168, 200), air = rgb(214, 234, 255), haze = 2, density = 0.34, tint = rgb(238, 246, 255), particle = { rgb(255, 255, 255), 0.35, 8, 55 } },
	{ clock = 18.1, ambient = rgb(150, 92, 80), air = rgb(255, 140, 96), haze = 2.6, density = 0.38, tint = rgb(255, 232, 220), particle = { rgb(255, 130, 40), 0.35, 5, 28 } },
	{ clock = 5.7, ambient = rgb(92, 120, 116), air = rgb(130, 190, 160), haze = 3, density = 0.42, tint = rgb(232, 255, 240), particle = { rgb(180, 255, 110), 0.4, 2, 14 } },
	{ clock = 19.6, ambient = rgb(144, 112, 184), air = rgb(214, 170, 255), haze = 1.8, density = 0.32, tint = rgb(248, 236, 255), particle = { rgb(240, 180, 255), 0.45, 2, 12 } },
	{ clock = 15, ambient = rgb(190, 156, 176), air = rgb(255, 206, 230), haze = 1.4, density = 0.28, tint = rgb(255, 244, 250), particle = { rgb(255, 190, 222), 0.45, 3, 14 } },
	{ clock = 7.2, ambient = rgb(120, 130, 164), air = rgb(158, 178, 214), haze = 2.6, density = 0.4, tint = rgb(230, 238, 255), particle = { rgb(190, 220, 255), 0.2, 70, 90 }, lightning = true },
	{ clock = 18.6, ambient = rgb(112, 92, 142), air = rgb(150, 116, 190), haze = 3, density = 0.42, tint = rgb(240, 228, 255), particle = { rgb(150, 255, 160), 0.4, 2, 12 } },
	{ clock = 21, ambient = rgb(110, 96, 170), air = rgb(110, 84, 190), haze = 1.6, density = 0.3, tint = rgb(240, 236, 255), particle = { rgb(0, 236, 255), 0.25, 3, 16 } },
	{ clock = 0, ambient = rgb(112, 112, 172), air = rgb(120, 126, 214), haze = 0.6, density = 0.22, tint = rgb(238, 238, 255), particle = { rgb(255, 238, 170), 0.35, 2, 14 } },
}
local function zoneAt(position)
	local index = math.floor((position.Z - 170) / 240) + 1
	return if index >= 1 and index <= #Config.Zones and math.abs(position.X) < 150 then index else 0
end

local function weather()
	local color = Lighting:WaitForChild("Color")
	local air = Lighting:WaitForChild("Atmosphere")
	local cloud = Kit.make("Part", { Name = "WeatherCloud", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.new(110, 1, 110) }, workspace)
	local emitter = Kit.make("ParticleEmitter", { Enabled = false, EmissionDirection = Enum.NormalId.Bottom, LightEmission = 0.7 }, cloud)
	local run = 0
	local zone = 0
	local function apply()
		run += 1
		local mine = run
		local current = State.weather()
		local place = AMBIENCE[zone]
		local sky = if current then SKIES[current.id] else place
		local info = TweenInfo.new(3, Enum.EasingStyle.Sine)
		-- midnight is easier to reach forwards when it is already late
		local clock = if Lighting.ClockTime - sky.clock > 12 then 23.99 else sky.clock
		TweenService:Create(Lighting, info, { ClockTime = clock, OutdoorAmbient = sky.ambient }):Play()
		TweenService:Create(color, info, { TintColor = sky.tint or Color3.new(1, 1, 1) }):Play()
		TweenService:Create(air, info, { Color = place.air, Haze = place.haze, Density = place.density }):Play()
		local particle = sky.particle or place.particle
		emitter.Enabled = particle ~= nil
		if particle then
			emitter.Color = ColorSequence.new(particle[1])
			emitter.Size = NumberSequence.new(particle[2])
			emitter.Speed = NumberRange.new(particle[3])
			emitter.Rate = particle[4]
			emitter.SpreadAngle = if particle[3] < 10 then Vector2.new(40, 40) else Vector2.zero
			emitter.Lifetime = NumberRange.new(math.min(9, 60 / particle[3]))
		end
		while sky.lightning and run == mine do
			task.wait(math.random(3, 8))
			if run == mine then
				color.Brightness = 0.35
				TweenService:Create(color, TweenInfo.new(0.5), { Brightness = 0 }):Play()
				Sound.play("boom")
			end
		end
	end
	workspace:GetAttributeChangedSignal("Weather"):Connect(apply)
	task.spawn(apply)
	return cloud, function(position)
		local now = zoneAt(position)
		if now ~= zone then
			zone = now
			task.spawn(apply)
		end
	end
end

local shake = 0
local function meteor()
	State.on("Meteor", function(kind, position)
		if kind == "falling" then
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
		-- impact, or the final explosion
		Kit.make("Explosion", { Position = position + Vector3.new(0, 6, 0), BlastPressure = 0, BlastRadius = 26, DestroyJointRadiusPercent = 0 }, workspace)
		Sound.play("boom")
		shake = 1
	end)
end

function WorldFx.start()
	local map = workspace:WaitForChild("Map")
	local spinning = eggsAndGates(map)
	task.spawn(foundryPads)
	local cloud, enter = weather()
	meteor()

	local star = {}
	for _, part in map.Hub:GetChildren() do
		if part.Name == "HubStar" then
			table.insert(star, { part = part, base = part.CFrame })
		end
	end
	local meteorLabel = map.Hub.MeteorTimer.Gui.Label
	local slow = 0
	RunService.Heartbeat:Connect(function(dt)
		local clock = os.clock()
		local eye = workspace.CurrentCamera.CFrame.Position
		for _, entry in star do
			entry.part.CFrame = entry.base * CFrame.Angles(clock * 0.5, clock * 0.8, 0)
		end
		for _, entry in spinning do
			if (entry.base.Position - eye).Magnitude < 180 then
				entry.model:PivotTo(entry.base * CFrame.new(0, math.sin(clock * 2) * 0.4, 0) * CFrame.Angles(0, clock * 0.7, 0))
			end
		end
		slow += dt
		if slow > 0.25 then
			slow = 0
			cloud.Position = eye + Vector3.new(0, if State.weather() then 34 else 16, 0)
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			enter(if root then root.Position else eye)
			local now = State.now()
			local ends = workspace:GetAttribute("MeteorEnds") or 0
			meteorLabel.Text = if ends > now then `{Format.time(ends - now)}` else `Next meteor {Format.time((workspace:GetAttribute("NextMeteor") or now) - now)}`
		end
	end)
	RunService:BindToRenderStep("MeteorShake", Enum.RenderPriority.Camera.Value + 1, function(dt)
		if shake > 0.01 then
			shake *= math.exp(-3 * dt)
			local camera = workspace.CurrentCamera
			camera.CFrame *= CFrame.Angles((math.random() - 0.5) * shake * 0.05, (math.random() - 0.5) * shake * 0.05, 0)
		end
	end)
end

return WorldFx
