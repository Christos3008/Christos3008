-- Light, air, clouds, sea colour and drifting particles of the place the player is in.
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ambience = require(script.Parent.Ambience)
local Config = require(ReplicatedStorage.Shared.Config)
local Kit = require(script.Parent.Kit)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)

local Air = {}
local WHITE = Color3.new(1, 1, 1)
local cloud, emitter
local run = 0

-- how the sun looks at an hour: brightness, colour of sunlit sides, light shafts
local function sunAt(clock)
	if clock < 5.4 or clock > 18.8 then
		return 2, Color3.fromRGB(10, 14, 40), 0.02
	elseif clock < 7.6 or clock > 16.4 then
		return 2.8, Color3.fromRGB(74, 40, 10), 0.12
	end
	return 3.1, Color3.fromRGB(26, 20, 8), 0.05
end

function Air.apply(world, zone)
	run += 1
	local mine = run
	local current = if world > 0 then State.weather() else nil -- no weather in the Rift
	local place = if world == 0 then Ambience.Raid elseif zone > 0 then Ambience.Zones[zone] else Ambience.Worlds[world]
	local sky = if current then Ambience.Weather[current.id] else place
	local low = State.profile.settings.lowDetail
	local info = TweenInfo.new(3, Enum.EasingStyle.Sine)
	local function to(object, goal)
		TweenService:Create(object, info, goal):Play()
	end
	-- midnight is easier to reach forwards when it is already late
	local clock = if Lighting.ClockTime - sky.clock > 12 then 23.99 else sky.clock
	local brightness, warmth, shafts = sunAt(sky.clock)
	local night = sky.clock < 5.4 or sky.clock > 18.8
	local color = Lighting:WaitForChild("Color")
	to(Lighting, { ClockTime = clock, OutdoorAmbient = sky.ambient, Brightness = brightness, ColorShift_Top = warmth })
	to(color, { TintColor = sky.tint })
	to(
		Lighting:WaitForChild("Atmosphere"),
		{ Color = sky.air, Haze = sky.haze, Density = sky.density, Decay = sky.air:Lerp(if night then Color3.fromRGB(30, 26, 80) else Color3.fromRGB(110, 150, 230), 0.5) }
	)
	to(Lighting:WaitForChild("Sun"), { Intensity = shafts })

	local sea = Ambience.Sea[math.max(1, world)]
	local zoneDef = Config.Zones[zone]
	local water = if zoneDef then sea.color:Lerp(zoneDef.water or zoneDef.accent, 0.2) else sea.color
	local terrain = workspace.Terrain
	to(terrain, { WaterColor = water, WaterTransparency = sea.transparency, WaterReflectance = sea.reflectance })
	local clouds = terrain:FindFirstChildOfClass("Clouds")
	if clouds then
		to(clouds, { Color = WHITE:Lerp(sky.air, if night then 0.7 else 0.3), Cover = math.clamp(0.42 + sky.haze * 0.06, 0.4, 0.72) })
	end

	local particle = sky.particle or place.particle
	emitter.Enabled = particle ~= nil
	if particle then
		emitter.Color = ColorSequence.new(particle[1])
		emitter.Size = NumberSequence.new(particle[2])
		emitter.Speed = NumberRange.new(particle[3])
		emitter.Rate = particle[4] * (if low then 0.25 else 1)
		emitter.SpreadAngle = if particle[3] < 10 then Vector2.new(40, 40) else Vector2.zero
		emitter.Lifetime = NumberRange.new(math.min(9, 60 / particle[3]))
	end
	while sky.lightning and run == mine do
		task.wait(math.random(3, 8))
		if run == mine then
			color.Brightness = 0.35
			TweenService:Create(color, TweenInfo.new(0.5), { Brightness = 0 }):Play()
			Sound.play("thunder")
		end
	end
end

function Air.follow(eye)
	cloud.Position = eye + Vector3.new(0, if State.weather() then 34 else 16, 0)
end

function Air.setup()
	cloud = Kit.make("Part", { Name = "WeatherCloud", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.new(110, 1, 110) }, workspace)
	emitter = Kit.make("ParticleEmitter", { Enabled = false, EmissionDirection = Enum.NormalId.Bottom, LightEmission = 0.7 }, cloud)
end

return Air
