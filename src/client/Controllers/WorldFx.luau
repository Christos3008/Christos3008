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
		local egg = model.EggStand.Egg
		table.insert(spinning, { model = egg, base = egg:GetPivot() })
		prompt(egg.PrimaryPart, "Open", `{zone.egg} ({Format.number(zone.eggCost)})`, 16, function()
			EggPanel.show(index)
		end)
		local gate = model:FindFirstChild("Gate")
		if gate then
			local tag = Kit.make("BillboardGui", { Size = UDim2.fromScale(16, 5), MaxDistance = 170, LightInfluence = 0 }, gate)
			local label = Kit.label(tag, {})
			label.TextScaled = true
			local unlock = prompt(gate, "Unlock", zone.name, 18, function()
				State.fire("UnlockZone")
			end)
			State.watch({ "zone" }, function()
				local open = State.profile.zone >= index
				gate.CanCollide = not open -- only local; the server separately blocks locked islands
				gate.Transparency = if open then 1 else 0.1
				tag.Enabled = not open
				unlock.Enabled = State.profile.zone == index - 1
				label.Text = `🔒 {Format.number(zone.cost)}`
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
	State.watch({ "machines" }, function()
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
			label.Text = `{def.name}\n🪙 {Format.number(def.cost)}`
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
			upgrade.ObjectText = `🪙 {Format.number(Formulas.machineCost(index, level))}`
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

local function weather()
	local color = Lighting:WaitForChild("Color")
	local default = { clock = Lighting.ClockTime, ambient = Lighting.OutdoorAmbient, tint = Color3.new(1, 1, 1) }
	local cloud = Kit.make("Part", { Name = "WeatherCloud", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.new(110, 1, 110) }, workspace)
	local emitter = Kit.make("ParticleEmitter", { Enabled = false, EmissionDirection = Enum.NormalId.Bottom, LightEmission = 0.7 }, cloud)
	local run = 0
	local function apply()
		run += 1
		local mine = run
		local current = State.weather()
		local sky = if current then SKIES[current.id] else default
		local info = TweenInfo.new(4, Enum.EasingStyle.Sine)
		TweenService:Create(Lighting, info, { ClockTime = sky.clock, OutdoorAmbient = sky.ambient }):Play()
		TweenService:Create(color, info, { TintColor = sky.tint }):Play()
		emitter.Enabled = sky.particle ~= nil
		if sky.particle then
			emitter.Color = ColorSequence.new(sky.particle[1])
			emitter.Size = NumberSequence.new(sky.particle[2])
			emitter.Speed = NumberRange.new(sky.particle[3])
			emitter.Rate = sky.particle[4]
			emitter.Lifetime = NumberRange.new(math.min(6, 60 / sky.particle[3]))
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
	if State.weather() then
		task.spawn(apply)
	end
	return cloud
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
	local cloud = weather()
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
			cloud.Position = eye + Vector3.new(0, 34, 0)
			local now = State.now()
			local ends = workspace:GetAttribute("MeteorEnds") or 0
			meteorLabel.Text = if ends > now then `☄️ {Format.time(ends - now)}` else `☄️ Next meteor {Format.time((workspace:GetAttribute("NextMeteor") or now) - now)}`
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
