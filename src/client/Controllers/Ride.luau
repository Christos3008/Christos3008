-- Hover boards: draws every rider's board under their feet, bends their body into a surfing pose, leans into turns,
-- and lets your own board glide over the sea.
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Boards = require(ReplicatedStorage.Shared.Boards)
local Landscape = require(ReplicatedStorage.Shared.Landscape)
local Kit = require(script.Parent.Kit)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)

local Ride = {}
local localPlayer = Players.LocalPlayer
local riders = {} -- [player] = { id, model, parts, offsets, wake, foam, lean, pitch, joints }
local folder, deck
local NEAR = 180
local FAR_AWAY = CFrame.new(0, -400, 0)

-- how far every joint turns on a board: sideways, knees bent, arms out for balance
local rad = math.rad
local POSE = {
	Root = CFrame.new(0, -0.25, 0) * CFrame.Angles(0, rad(62), 0),
	Waist = CFrame.Angles(rad(-8), rad(-18), 0),
	Neck = CFrame.Angles(0, rad(-42), 0),
	RightShoulder = CFrame.Angles(0, 0, rad(58)),
	LeftShoulder = CFrame.Angles(0, 0, rad(-64)),
	RightElbow = CFrame.Angles(rad(24), 0, 0),
	LeftElbow = CFrame.Angles(rad(24), 0, 0),
	RightHip = CFrame.Angles(rad(24), 0, rad(16)),
	LeftHip = CFrame.Angles(rad(24), 0, rad(-16)),
	RightKnee = CFrame.Angles(rad(-44), 0, 0),
	LeftKnee = CFrame.Angles(rad(-44), 0, 0),
	RightAnkle = CFrame.Angles(rad(20), 0, 0),
	LeftAnkle = CFrame.Angles(rad(20), 0, 0),
}
local function jointsOf(character)
	local list = {}
	for _, joint in character:GetDescendants() do
		if POSE[joint.Name] and (joint:IsA("Motor6D") or joint:IsA("AnimationConstraint")) then
			table.insert(list, joint)
		end
	end
	return list
end

local function clear(player)
	local rider = riders[player]
	if rider then
		rider.model:Destroy()
		riders[player] = nil
	end
end

local function mount(player)
	clear(player)
	local id = player:GetAttribute("Riding")
	local def = Boards.ById[id]
	local character = player.Character
	if player == localPlayer then
		Sound.play("swoosh", if def then 1.3 else 0.9)
	end
	if not def or not character then
		return
	end
	local model = Boards.build(id)
	-- the tail draws the trail, and foam when over water
	local wake = Kit.make(
		"Part",
		{ Name = "Wake", Size = Vector3.new(1.6, 0.2, 0.2), CFrame = CFrame.new(0, -0.3, 3.4), Transparency = 1, Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false },
		model
	)
	local left = Kit.make("Attachment", { Position = Vector3.new(-0.8, 0, 0) }, wake)
	local right = Kit.make("Attachment", { Position = Vector3.new(0.8, 0, 0) }, wake)
	Kit.make("Trail", {
		Attachment0 = left,
		Attachment1 = right,
		Color = ColorSequence.new(def.glow),
		LightEmission = 0.7,
		LightInfluence = 0,
		Lifetime = 0.55,
		Transparency = NumberSequence.new(0.35, 1),
		WidthScale = NumberSequence.new(1, 0.2),
	}, wake)
	local foam = Kit.make("ParticleEmitter", {
		Name = "Foam",
		Enabled = false,
		Color = ColorSequence.new(Color3.new(1, 1, 1)),
		Size = NumberSequence.new(0.7, 2.6),
		Transparency = NumberSequence.new(0.25, 1),
		Lifetime = NumberRange.new(0.5, 0.9),
		Speed = NumberRange.new(5, 11),
		SpreadAngle = Vector2.new(40, 12),
		Acceleration = Vector3.new(0, -14, 0),
		EmissionDirection = Enum.NormalId.Back,
		Rate = 42,
	}, wake)
	local parts, offsets = {}, {}
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			table.insert(parts, part)
			table.insert(offsets, part.CFrame)
		end
	end
	model.Parent = folder
	riders[player] = { id = id, model = model, parts = parts, offsets = offsets, foam = foam, lean = 0, pitch = 0, yaw = nil, joints = jointsOf(character), character = character }
end

local function watch(player)
	player:GetAttributeChangedSignal("Riding"):Connect(function()
		mount(player)
	end)
	if player:GetAttribute("Riding") then
		mount(player)
	end
end

function Ride.toggle()
	State.fire("Ride")
end

function Ride.start()
	folder = Kit.make("Folder", { Name = "Rides" }, workspace)
	-- an unseen floor just under the waves carries your own board
	deck = Kit.make("Part", { Name = "SeaDeck", Size = Vector3.new(70, 1, 70), CFrame = FAR_AWAY, Transparency = 1, Anchored = true, CanQuery = false, CanTouch = false }, folder)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(clear)

	local screen = Kit.screen("Ride", 2, 580)
	local tile = Kit.tile(screen, { name = "Ride", icon = "board", color = Kit.Colors.teal, side = 74, anchor = Vector2.new(1, 0.5), pos = UDim2.new(1, -14, 0.66, 0), onClick = Ride.toggle })
	Kit.spots.ride = tile
	local home = Kit.tile(screen, {
		name = "Hub",
		icon = "home",
		color = Kit.Colors.blue,
		side = 74,
		anchor = Vector2.new(1, 0.5),
		pos = UDim2.new(1, -104, 0.66, 0),
		onClick = function()
			State.fire("Teleport", "hub")
		end,
	})
	Kit.onWindow(function(open)
		for i, one in { tile, home } do
			Kit.tween(one, { Position = UDim2.new(1, if open then 210 - i * 90 else 76 - i * 90, 0.66, 0) }, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out))
		end
	end)
	ContextActionService:BindAction("Ride", function(_, state)
		if state == Enum.UserInputState.Begin then
			Ride.toggle()
		end
		return Enum.ContextActionResult.Pass
	end, false, Enum.KeyCode.Q, Enum.KeyCode.DPadUp)

	local parts, frames = {}, {}
	RunService.Heartbeat:Connect(function(dt)
		table.clear(parts)
		table.clear(frames)
		local clock = os.clock()
		local eye = workspace.CurrentCamera.CFrame.Position
		for player, rider in riders do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if root and humanoid and (root.Position - eye).Magnitude < NEAR then
				local look = root.CFrame.LookVector
				local yaw = math.atan2(-look.X, -look.Z)
				local turn = ((yaw - (rider.yaw or yaw)) + math.pi) % (math.pi * 2) - math.pi
				rider.yaw = yaw
				local speed = (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
				local ease = 1 - math.exp(-7 * dt)
				rider.lean += (math.clamp(turn / math.max(dt, 0.001) * 0.12, -0.5, 0.5) - rider.lean) * ease
				rider.pitch += (math.clamp(speed / 45, 0, 1) * 0.1 - rider.pitch) * ease
				rider.speed = speed
				local rest = humanoid:GetAttribute("RestHeight") or 2
				local feet = root.CFrame * CFrame.new(0, -(root.Size.Y / 2 + rest) - 0.05 + math.sin(clock * 3) * 0.08, 0)
				local at = feet * CFrame.Angles(rider.pitch, 0, rider.lean)
				for i, part in rider.parts do
					table.insert(parts, part)
					table.insert(frames, at * rider.offsets[i])
				end
				rider.foam.Enabled = speed > 10 and root.Position.Y < 2.4 and Landscape.height(root.Position.X, root.Position.Z) == nil
			end
		end
		if #parts > 0 then
			workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
		end
		-- the deck, and a wider view at speed
		local mine = riders[localPlayer]
		local character = localPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if mine and root then
			deck.CFrame = CFrame.new(root.Position.X, Landscape.WATER_LEVEL - 1, root.Position.Z)
		elseif deck.CFrame.Position.Y > -300 then
			deck.CFrame = FAR_AWAY
		end
		local camera = workspace.CurrentCamera
		local want = 70 + (if mine then math.clamp((mine.speed or 0) / 45, 0, 1) * 11 else 0)
		if math.abs(camera.FieldOfView - want) > 0.05 then
			camera.FieldOfView += (want - camera.FieldOfView) * (1 - math.exp(-5 * dt))
		end
	end)
	-- after the walking animation has set the joints, the pose replaces it
	RunService.Stepped:Connect(function()
		local clock = os.clock()
		for player, rider in riders do
			if player.Character == rider.character then
				local sway = math.sin(clock * 2.6) * 0.1 + rider.lean * 0.8
				for _, joint in rider.joints do
					local name = joint.Name
					local pose = POSE[name]
					if name == "RightShoulder" or name == "LeftShoulder" then
						pose *= CFrame.Angles(0, 0, sway)
					elseif name == "Waist" then
						pose *= CFrame.Angles(0, 0, sway * 0.5)
					end
					joint.Transform = pose
				end
			end
		end
	end)
end

return Ride
