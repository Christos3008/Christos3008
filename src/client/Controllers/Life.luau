-- Small life around the player: birds over the sea, fish that jump, butterflies, and the windmill in town.
-- Everything here is only drawn on this player's screen.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local Landscape = require(ReplicatedStorage.Shared.Landscape)
local Kit = require(script.Parent.Kit)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)

local Life = {}
local rgb = Color3.fromRGB
local BLOCK, BALL = Enum.PartType.Block, Enum.PartType.Ball
local function piece(parent, shape, size, color, material)
	return Kit.make("Part", {
		Shape = shape,
		Size = size,
		Color = color,
		Material = material or Enum.Material.SmoothPlastic,
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		CFrame = CFrame.new(0, -500, 0),
	}, parent)
end

local FLOCKS = { -- body, wings
	{ rgb(252, 252, 255), rgb(226, 232, 244) },
	{ rgb(255, 226, 240), rgb(255, 170, 204) },
	{ rgb(120, 104, 210), rgb(170, 150, 255) },
}
local birds, flies = {}, {}
local BUTTERFLIES = { [1] = true, [13] = true, [14] = true, [18] = true, [22] = true, [27] = true, [29] = true }

local function makeBirds(folder)
	for index = 1, 7 do
		local bird = {
			body = piece(folder, BLOCK, Vector3.new(0.7, 0.6, 2.6), rgb(255, 255, 255)),
			left = piece(folder, BLOCK, Vector3.new(3, 0.16, 1.1), rgb(255, 255, 255)),
			right = piece(folder, BLOCK, Vector3.new(3, 0.16, 1.1), rgb(255, 255, 255)),
			radius = 46 + index * 13,
			height = 34 + index * 5,
			speed = (0.16 + index % 3 * 0.03) * (if index % 2 == 0 then 1 else -1),
			offset = index * 1.9,
		}
		table.insert(birds, bird)
	end
end
local function makeButterflies(folder)
	local tones = { rgb(255, 170, 70), rgb(120, 190, 255), rgb(255, 130, 190), rgb(250, 240, 120), rgb(190, 140, 255) }
	for index = 1, 10 do
		local tone = tones[index % #tones + 1]
		table.insert(flies, {
			left = piece(folder, BLOCK, Vector3.new(0.7, 0.08, 0.9), tone),
			right = piece(folder, BLOCK, Vector3.new(0.7, 0.08, 0.9), tone),
			home = nil,
			offset = index * 2.3,
		})
	end
end

local function jump(folder, from, direction, tone)
	local fish = piece(folder, BALL, Vector3.new(1.2, 1.2, 1.2), tone)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Scale = Vector3.new(0.7, 1, 2.6)
	mesh.Parent = fish
	local splash = Kit.make("ParticleEmitter", {
		Color = ColorSequence.new(rgb(235, 250, 255)),
		Size = NumberSequence.new(0.7, 0.1),
		Transparency = NumberSequence.new(0.2, 1),
		Lifetime = NumberRange.new(0.4, 0.8),
		Speed = NumberRange.new(8, 14),
		SpreadAngle = Vector2.new(50, 50),
		Acceleration = Vector3.new(0, -40, 0),
		Rate = 0,
	}, Kit.make("Attachment", { Position = Vector3.zero }, fish))
	fish.CFrame = CFrame.new(from)
	splash:Emit(14)
	Sound.at("splash", fish)
	local started, time = os.clock(), 1.1
	while true do
		local t = (os.clock() - started) / time
		if t >= 1 then
			break
		end
		local at = from + direction * 9 * t + Vector3.new(0, 18 * t * (1 - t), 0)
		fish.CFrame = CFrame.lookAt(at, at + direction + Vector3.new(0, 2 * (1 - 2 * t), 0))
		task.wait()
	end
	splash:Emit(14)
	fish.Transparency = 1
	task.wait(1)
	fish:Destroy()
end

function Life.start()
	local folder = Kit.make("Folder", { Name = "Life" }, workspace)
	makeBirds(folder)
	makeButterflies(folder)
	local map = workspace:WaitForChild("Map")
	local sails = {}
	local windmill = map:WaitForChild("Hub"):WaitForChild("Sails", 20)
	local axis = windmill and windmill:WaitForChild("Hub", 5)
	if axis then
		local pivot = axis.CFrame * CFrame.Angles(0, math.pi / 2, 0)
		for _, part in windmill:GetChildren() do
			table.insert(sails, { part = part, offset = pivot:ToObjectSpace(part.CFrame) })
		end
		axis = pivot
	end

	local lastWorld, lastZone = 0, -1
	local nextFish = os.clock() + 4
	RunService.Heartbeat:Connect(function()
		local clock = os.clock()
		local eye = workspace.CurrentCamera.CFrame.Position
		local low = State.profile.settings.lowDetail
		if Config.inRaid(eye) then
			return -- nothing lives in the Rift
		end
		local world, zone = Config.locate(eye)
		if world ~= lastWorld or zone ~= lastZone then
			for _, bird in birds do
				bird.body.Color, bird.left.Color, bird.right.Color = FLOCKS[world][1], FLOCKS[world][2], FLOCKS[world][2]
			end
			local wanted = BUTTERFLIES[zone] == true or world == 1 and zone == 0
			for index, fly in flies do
				fly.home = nil
				if wanted and not low then
					local center = if zone > 0 then Config.zoneCenter(zone) else Vector3.new(0, 0, 60)
					local angle, r = index * 2.4, 26 + index * 4.4
					local at = center + Vector3.new(math.sin(angle) * r, 0, math.cos(angle) * r)
					fly.home = at + Vector3.new(0, (Landscape.height(at.X, at.Z) or 0) + 3, 0)
				else
					fly.left.CFrame, fly.right.CFrame = CFrame.new(0, -500, 0), CFrame.new(0, -500, 0)
				end
			end
			lastWorld, lastZone = world, zone
		end
		-- birds glide in circles and beat their wings now and then
		local around = Vector3.new((world - 1) * Config.WORLD_GAP + math.clamp(eye.X - (world - 1) * Config.WORLD_GAP, -200, 200), 0, eye.Z + 40)
		for index, bird in birds do
			if low and index > 2 then
				break
			end
			local t = clock * bird.speed + bird.offset
			local at = around + Vector3.new(math.cos(t) * bird.radius, bird.height + math.sin(clock * 0.5 + bird.offset) * 4, math.sin(t) * bird.radius)
			local ahead = Vector3.new(-math.sin(t), 0, math.cos(t)) * math.sign(bird.speed)
			local body = CFrame.lookAt(at, at + ahead) * CFrame.Angles(0, 0, 0.25 * math.sign(bird.speed))
			local flap = math.sin(clock * 7 + bird.offset) * 0.55 * math.clamp(math.sin(clock * 0.7 + bird.offset * 2) + 0.4, 0.12, 1)
			bird.body.CFrame = body
			bird.left.CFrame = body * CFrame.Angles(0, 0, -flap) * CFrame.new(-1.6, 0.1, 0)
			bird.right.CFrame = body * CFrame.Angles(0, 0, flap) * CFrame.new(1.6, 0.1, 0)
		end
		for _, fly in flies do
			if fly.home then
				local t = clock * 0.6 + fly.offset
				local at = fly.home + Vector3.new(math.sin(t) * 6, math.sin(t * 2.7) * 1.4, math.cos(t * 0.8) * 6)
				local body = CFrame.lookAt(at, at + Vector3.new(math.cos(t), 0, -math.sin(t * 0.8)))
				local flap = math.abs(math.sin(clock * 11 + fly.offset)) * 1.1
				fly.left.CFrame = body * CFrame.Angles(0, 0, -flap) * CFrame.new(-0.4, 0, 0)
				fly.right.CFrame = body * CFrame.Angles(0, 0, flap) * CFrame.new(0.4, 0, 0)
			end
		end
		if axis and world == 1 and zone == 0 then
			local turned = axis * CFrame.Angles(0, 0, clock * 0.5)
			for _, sail in sails do
				sail.part.CFrame = turned * sail.offset
			end
		end
		if clock > nextFish and not low then
			nextFish = clock + math.random(3, 8)
			for _ = 1, 6 do -- somewhere in the water nearby
				local angle, r = math.random() * 6.28, math.random(35, 100)
				local at = Vector3.new(eye.X + math.sin(angle) * r, Landscape.WATER_LEVEL, eye.Z + math.cos(angle) * r)
				if Landscape.land(world, at.X, at.Z) < Landscape.WATER_LEVEL - 4 then
					local turn = math.random() * 6.28
					task.spawn(jump, folder, at, Vector3.new(math.sin(turn), 0, math.cos(turn)), if world == 3 then rgb(170, 140, 255) else rgb(255, 150, 90))
					break
				end
			end
		end
	end)
end

return Life
