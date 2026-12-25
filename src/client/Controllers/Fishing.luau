-- Fishing on screen: finds water in front of you, draws everyone's rods and lines, and runs the reeling game.
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Fish = require(ReplicatedStorage.Shared.Fish)
local Format = require(ReplicatedStorage.Shared.Format)
local Landscape = require(ReplicatedStorage.Shared.Landscape)
local Celebrate = require(script.Parent.Celebrate)
local FishPanel = require(script.Parent.FishPanel)
local Kit = require(script.Parent.Kit)
local Shake = require(script.Parent.Shake)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)

local Fishing = {}
local C = Kit.Colors
local player = Players.LocalPlayer
local random = Random.new()
local mode = "idle" -- "idle" | "waiting" | "reeling"
local water = nil -- where a line would land now
local castFrom = nil
local autoCast = false
local folder, root, strip, tile
local WIDTH = 520 -- of the reeling bar

local function rootOf(who)
	local character = who.Character
	return character and character:FindFirstChild("HumanoidRootPart")
end

-- Looks for water ahead first, then to the sides.
local TURNS = { 0, 0.5, -0.5, 1, -1, 1.7, -1.7, 2.5, -2.5, math.pi }
local function findWater(from)
	local yaw = math.atan2(-from.LookVector.X, -from.LookVector.Z)
	for _, turn in TURNS do
		for _, far in { 14, 20, 9 } do
			local x = math.floor(from.X - math.sin(yaw + turn) * far + 0.5)
			local z = math.floor(from.Z - math.cos(yaw + turn) * far + 0.5)
			if Fish.water(x, z) then
				return Vector3.new(x, 0, z)
			end
		end
	end
	return nil
end

-- lines in the water: everyone's ----------------------------------------------------
local lines = {} -- [player] = { rod, offsets, bobber, tip, joints }
local HOLD = CFrame.new(1.1, 0.1, -1.1) * CFrame.Angles(math.rad(38), 0, 0)
local function dropLine(who)
	local line = lines[who]
	if line then
		line.model:Destroy()
		lines[who] = nil
	end
end
local function drawLine(who)
	dropLine(who)
	local spot = who:GetAttribute("Cast")
	local character = who.Character
	if not spot or not character then
		return
	end
	local model = Fish.buildRod(math.clamp(who:GetAttribute("Rod") or 1, 1, #Fish.Rods))
	local parts, offsets = {}, {}
	for _, part in model:GetChildren() do
		table.insert(parts, part)
		table.insert(offsets, part.CFrame)
	end
	local function bob(color, size)
		local part = Kit.make("Part", { Shape = Enum.PartType.Ball, Size = Vector3.one * size, Color = color, Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false }, model)
		return part
	end
	local low, high = bob(C.red, 1.1), bob(C.white, 0.8)
	local tip = Kit.make("Part", { Name = "Tip", Size = Vector3.one * 0.1, Transparency = 1, Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false }, model)
	local from, to = Kit.make("Attachment", {}, tip), Kit.make("Attachment", {}, high)
	Kit.make("Beam", {
		Attachment0 = from,
		Attachment1 = to,
		Width0 = 0.07,
		Width1 = 0.07,
		Segments = 14,
		CurveSize0 = -3,
		CurveSize1 = 0,
		FaceCamera = true,
		LightInfluence = 0.4,
		Color = ColorSequence.new(C.white),
		Transparency = NumberSequence.new(0.2),
	}, model)
	local ripple = Kit.make("ParticleEmitter", {
		Color = ColorSequence.new(C.white),
		Size = NumberSequence.new(0.4, 1.8),
		Transparency = NumberSequence.new(0.2, 1),
		Lifetime = NumberRange.new(0.4, 0.8),
		Speed = NumberRange.new(5, 12),
		SpreadAngle = Vector2.new(50, 50),
		Acceleration = Vector3.new(0, -30, 0),
		Rate = 0,
	}, low)
	model.Parent = folder
	local joints = {}
	for _, joint in character:GetDescendants() do
		if (joint.Name == "RightShoulder" or joint.Name == "LeftShoulder") and (joint:IsA("Motor6D") or joint:IsA("AnimationConstraint")) then
			table.insert(joints, joint)
		end
	end
	lines[who] = { model = model, parts = parts, offsets = offsets, low = low, high = high, tip = tip, spot = spot, joints = joints, born = os.clock(), ripple = ripple, bite = false, start = nil }
end
local function animate()
	local clock = os.clock()
	for who, line in lines do
		local body = rootOf(who)
		if body then
			local pull = if line.bite then math.sin(clock * 26) * 0.05 - 0.22 else math.sin(clock * 1.4) * 0.02
			local hold = body.CFrame * HOLD * CFrame.Angles(pull, 0, 0)
			for i, part in line.parts do
				part.CFrame = hold * line.offsets[i]
			end
			local tip = hold * CFrame.new(Fish.TIP)
			line.tip.CFrame = tip
			-- the bobber flies out in an arc, then floats; a fish drags it around
			local t = math.min(1, (clock - line.born) / 0.55)
			local rest = Vector3.new(line.spot.X, Landscape.WATER_LEVEL + 0.25 + math.sin(clock * 2.2) * 0.14, line.spot.Z)
			if line.bite then
				rest += Vector3.new(math.sin(clock * 3.1) * 1.6, math.sin(clock * 13) * 0.35 - 0.35, math.cos(clock * 2.3) * 1.6)
			end
			local at = tip.Position:Lerp(rest, t) + Vector3.new(0, math.sin(t * math.pi) * 7, 0)
			line.low.CFrame = CFrame.new(at)
			line.high.CFrame = CFrame.new(at + Vector3.new(0, 0.42, 0))
			if t >= 1 and not line.landed then
				line.landed = true
				line.ripple:Emit(12)
				if who == player then
					Sound.play("splash")
				end
			end
		end
	end
end

-- the reeling game ------------------------------------------------------------------
local function finish(won)
	mode = "idle"
	castFrom = nil
	strip.Visible = false
	State.fire("Reel", won)
end

local function reel(tier)
	local hard = Fish.ByTier[tier].hard
	local rod = State.profile.rod
	local color = FishPanel.color(tier)
	local holder = Kit.make(
		"Frame",
		{ Name = "Reel", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.62), Size = UDim2.fromOffset(WIDTH + 40, 150), ZIndex = 4 },
		root
	)
	-- the whole screen is the button, so thumbs never have to look for it
	local pad = Kit.make("TextButton", {
		Name = "Pad",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.2, 1.2),
		ZIndex = 1,
	}, root)
	local back =
		Kit.make("Frame", { Name = "Bar", BackgroundColor3 = Color3.fromRGB(28, 92, 170), Position = UDim2.fromOffset(20, 44), Size = UDim2.fromOffset(WIDTH, 58), ClipsDescendants = false }, holder)
	Kit.corner(back, 24)
	Kit.stroke(back, 5, Kit.deep(C.blue, 0.8))
	Kit.shade(back, Color3.fromRGB(150, 190, 235))
	local size = math.clamp(0.34 - hard * 0.07 + rod * 0.012, 0.16, 0.4)
	local zone = Kit.make("Frame", { Name = "Zone", BackgroundColor3 = C.green, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(size, 0, 1, -10) }, back)
	Kit.corner(zone, 19)
	Kit.stroke(zone, 3, C.white)
	local icon = Kit.icon(back, "fish", { size = UDim2.fromOffset(64, 64), anchor = Vector2.new(0.5, 0.5), pos = UDim2.fromScale(0.5, 0.5), z = 5 })
	local meter = Kit.bar(holder, { size = UDim2.fromOffset(WIDTH, 22), pos = UDim2.fromOffset(20, 112), color = color, height = 13 })
	Kit.label(
		holder,
		{ name = "Tier", text = `{string.upper(Fish.Tiers[tier])} BITE!`, height = 26, color = color:Lerp(C.white, 0.35), stroke = 4, size = UDim2.new(1, 0, 0, 34), pos = UDim2.fromOffset(0, 2) }
	)
	local hint = Kit.label(holder, { name = "Hint", text = "Hold to swim right, let go to drift left", height = 15, size = UDim2.new(1, 0, 0, 20), pos = UDim2.fromOffset(0, 138) })

	local held = false
	local wires = {
		UserInputService.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				held = true
			end
		end),
		UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				held = false
			end
		end),
	}
	ContextActionService:BindActionAtPriority("ReelHold", function(_, state)
		held = state == Enum.UserInputState.Begin
		return Enum.ContextActionResult.Sink
	end, false, 3000, Enum.KeyCode.Space, Enum.KeyCode.ButtonA, Enum.KeyCode.ButtonR2)

	local at, speed = 0.5, 0
	local fishAt, goal, turnAt = 0.5, 0.5, 0
	local progress, began = 0.4, os.clock()
	local lastClick = 0
	while mode == "reeling" do
		local dt = math.min(0.05, RunService.Heartbeat:Wait())
		local clock = os.clock()
		speed += (if held then 2.5 else -2.1) * dt
		speed *= math.exp(-1.6 * dt)
		at += speed * dt
		local edge = size / 2
		if at < edge or at > 1 - edge then
			at = math.clamp(at, edge, 1 - edge)
			speed *= -0.3
		end
		if clock > turnAt then
			turnAt = clock + random:NextNumber(0.7, 1.7) / hard
			goal = math.clamp(fishAt + random:NextNumber(-0.42, 0.42) * hard, 0.07, 0.93)
		end
		fishAt += (goal - fishAt) * (1 - math.exp(-2.2 * hard * dt))
		local inside = math.abs(fishAt - at) < edge + 0.02
		if clock - began < 0.9 then
			inside = true -- a moment to get going
		end
		progress += if inside then dt / (1.9 + hard * 1.5) else -dt * hard * 0.2
		zone.Position = UDim2.fromScale(at, 0.5)
		zone.BackgroundColor3 = if inside then C.green else C.gold
		icon.Position = UDim2.new(fishAt, 0, 0.5, math.sin(clock * 9) * 3)
		icon.Rotation = math.sin(clock * 11) * (if inside then 14 else 5)
		meter.set(math.clamp(progress, 0, 1), "")
		hint.Visible = clock - began < 4
		if inside and clock - lastClick > 0.16 then
			lastClick = clock
			Sound.play("reel", 0.9 + progress * 0.6)
		end
		if progress >= 1 or progress <= 0 then
			break
		end
	end
	for _, wire in wires do
		wire:Disconnect()
	end
	ContextActionService:UnbindAction("ReelHold")
	pad:Destroy()
	holder:Destroy()
	if mode == "reeling" then
		finish(progress >= 1)
		if progress < 1 then
			Sound.play("bad")
			Fishing.toast("It got away!", C.red)
		end
	end
end

function Fishing.toast(text, color)
	local label = Kit.label(root, { name = "Toast", text = text, height = 30, stroke = 4, color = color, size = UDim2.new(1, 0, 0, 40), pos = UDim2.fromScale(0, 0.55), z = 5 })
	Kit.tween(label, { Position = UDim2.fromScale(0, 0.48) }, TweenInfo.new(1.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out))
	task.delay(1.3, label.Destroy, label)
end

-- a card with the catch
local function showCatch(catch)
	local def = Fish.ByName[catch.id]
	local color = FishPanel.color(def.tier)
	if def.tier >= 5 then
		Celebrate.show({
			top = `{string.upper(Fish.Tiers[def.tier])} CATCH`,
			title = def.name,
			sub = `{Fish.kgText(catch.kg)}   +{Format.number(catch.pearls)} pearls   +{Format.number(catch.gems)} gems`,
			color = color,
			sound = if def.tier >= 6 then "jackpot" else "epic",
			model = function()
				return Fish.build(def.name)
			end,
		})
		return
	end
	local old = root:FindFirstChild("Catch")
	if old then
		old:Destroy()
	end
	local card = Kit.window(root, color, { Name = "Catch", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromOffset(330, 236), ZIndex = 6 })
	local scale = Kit.make("UIScale", { Scale = 0.4 }, card)
	Celebrate.modelView(card, Fish.build(def.name), { pos = UDim2.new(0.5, 0, 0, 84), size = UDim2.fromOffset(300, 170), from = FishPanel.angle(def), far = 1.75, z = 3 })
	Kit.label(card, { name = "Title", text = def.name, height = 26, stroke = 4, color = color:Lerp(C.white, 0.4), size = UDim2.new(1, 0, 0, 32), pos = UDim2.fromOffset(0, 146), z = 4 })
	Kit.label(card, { name = "Weight", text = `{Fish.Tiers[def.tier]}   {Fish.kgText(catch.kg)}`, height = 17, size = UDim2.new(1, 0, 0, 22), pos = UDim2.fromOffset(0, 178), z = 4 })
	Kit.label(card, {
		name = "Pay",
		text = `+{Format.number(catch.pearls)} pearls{if catch.gems > 0 then `   +{catch.gems} gems` else ""}`,
		height = 18,
		color = Color3.fromRGB(255, 226, 240),
		size = UDim2.new(1, 0, 0, 24),
		pos = UDim2.fromOffset(0, 201),
		z = 4,
	})
	local tag = if catch.trophy then "TROPHY!" elseif catch.new then "NEW!" elseif catch.record then "RECORD!" else nil
	if tag then
		local flag = Kit.make("Frame", {
			Name = "Tag",
			BackgroundColor3 = if catch.trophy then C.gold else C.red,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -28, 0, 8),
			Size = UDim2.fromOffset(112, 36),
			Rotation = 12,
			ZIndex = 7,
		}, card)
		Kit.corner(flag, 14)
		Kit.stroke(flag, 3.5, C.ink)
		Kit.label(flag, { text = tag, height = 20 })
	end
	Kit.tween(scale, { Scale = 1 }, TweenInfo.new(0.32, Enum.EasingStyle.Back))
	Sound.play(if def.tier >= 4 then "epic" elseif catch.new or catch.trophy then "good" else "pop")
	task.delay(2.1, function()
		if card.Parent then
			Kit.tween(scale, { Scale = 0 }, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In))
			task.wait(0.2)
			card:Destroy()
		end
	end)
end

function Fishing.cast()
	local body = rootOf(player)
	if mode ~= "idle" or not body or not water then
		return
	end
	mode = "waiting"
	castFrom = body.Position
	body.CFrame = CFrame.lookAt(body.Position, Vector3.new(water.X, body.Position.Y, water.Z))
	Sound.play("swoosh", 1.4)
	strip.Visible = true
	strip.Text.Text = "Waiting for a bite..."
	State.fire("Cast", water.X, water.Z)
end

function Fishing.start()
	folder = Kit.make("Folder", { Name = "FishingLines" }, workspace)
	root = Kit.screen("Fishing", 4, 580)
	tile = Kit.tile(root, { name = "Fish", icon = "fish", color = C.blue, side = 74, anchor = Vector2.new(1, 0.5), pos = UDim2.new(1, 120, 0.66, -92), onClick = Fishing.cast })
	tile.Visible = false
	strip = Kit.make("Frame", {
		Name = "Strip",
		BackgroundColor3 = C.ink,
		BackgroundTransparency = 0.25,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.66),
		Size = UDim2.fromOffset(560, 62),
		Visible = false,
	}, root)
	Kit.corner(strip, 24)
	Kit.stroke(strip, 3, Kit.deep(C.blue, 0.5))
	Kit.label(strip, { name = "Text", height = 19, align = Enum.TextXAlignment.Left, size = UDim2.new(1, -300, 1, 0), pos = UDim2.fromOffset(20, 0) })
	local auto
	auto = Kit.button(strip, {
		name = "Auto",
		text = "Auto cast OFF",
		height = 16,
		color = C.grey,
		size = UDim2.fromOffset(150, 46),
		anchor = Vector2.new(1, 0.5),
		pos = UDim2.new(1, -112, 0.5, 0),
		onClick = function()
			autoCast = not autoCast
			auto.set(`Auto cast {if autoCast then "ON" else "OFF"}`, true, if autoCast then C.green else C.grey)
		end,
	})
	Kit.button(strip, {
		name = "Stop",
		text = "Stop",
		height = 17,
		color = C.red,
		size = UDim2.fromOffset(94, 46),
		anchor = Vector2.new(1, 0.5),
		pos = UDim2.new(1, -10, 0.5, 0),
		onClick = function()
			if mode == "waiting" then
				finish(false)
			end
		end,
	})
	ContextActionService:BindAction("Fish", function(_, state)
		if state == Enum.UserInputState.Begin then
			Fishing.cast()
		end
		return Enum.ContextActionResult.Pass
	end, false, Enum.KeyCode.F, Enum.KeyCode.DPadRight)

	local function watch(who)
		who:GetAttributeChangedSignal("Cast"):Connect(function()
			drawLine(who)
		end)
		drawLine(who)
	end
	for _, who in Players:GetPlayers() do
		watch(who)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(dropLine)
	RunService.Heartbeat:Connect(animate)
	RunService.Stepped:Connect(function()
		for _, line in lines do
			for _, joint in line.joints do
				joint.Transform = CFrame.Angles(math.rad(if joint.Name == "RightShoulder" then 72 else 58), if joint.Name == "RightShoulder" then 0 else -0.5, 0)
			end
		end
	end)

	State.on("Bite", function(tier)
		if mode ~= "waiting" then
			return
		end
		mode = "reeling"
		strip.Visible = false
		local line = lines[player]
		if line then
			line.bite = true
			line.ripple:Emit(20)
		end
		Sound.play("splash")
		Shake.add(0.1)
		reel(tier)
	end)
	State.on("Caught", function(catch)
		showCatch(catch)
		if autoCast then
			task.wait(1.4)
			Fishing.cast()
		end
	end)

	local open, checked = false, Vector3.zero
	Kit.onWindow(function(isOpen)
		open = isOpen
	end)
	while true do
		task.wait(0.25)
		local body = rootOf(player)
		if body then
			if mode ~= "idle" and castFrom and (body.Position - castFrom).Magnitude > 7 then
				finish(false) -- walked away
			end
			if mode == "idle" and (body.Position - checked).Magnitude > 1.5 then
				checked = body.Position
				water = findWater(body.CFrame)
			end
			local show = mode == "idle" and water ~= nil and not open
			if show ~= tile.Visible then
				tile.Visible = show
				tile.Position = UDim2.new(1, 120, 0.66, -92)
				if show then
					Kit.tween(tile, { Position = UDim2.new(1, -14, 0.66, -92) }, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
				end
			end
		end
	end
end

return Fishing
