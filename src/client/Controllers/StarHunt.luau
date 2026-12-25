-- Lost stars: spinning stars you haven't found yet, drawn only around you. Walk into one to take it.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local LostStars = require(ReplicatedStorage.Shared.LostStars)
local Drops = require(script.Parent.Drops)
local Kit = require(script.Parent.Kit)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)

local StarHunt = {}
local player = Players.LocalPlayer
local rgb = Color3.fromRGB
local SEE = 420 -- stars are drawn within this many studs
local shown = {} -- [id] = { model, parts, offsets, base, asked }
local folder

local function build(star)
	local model = Instance.new("Model")
	model.Name = "LostStar"
	local parts, offsets = {}, {}
	local function piece(class, size, cf, color, material)
		local part = Kit.make(
			class,
			{ Size = size, CFrame = CFrame.new(star.position) * cf, Color = color, Material = material, Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false },
			model
		)
		table.insert(parts, part)
		table.insert(offsets, cf)
		return part
	end
	for i = 0, 4 do -- five points, each two wedges
		local spin = CFrame.Angles(0, 0, i * math.pi * 2 / 5)
		for side = -1, 1, 2 do
			piece("WedgePart", Vector3.new(0.9, 1.5, 0.66), spin * CFrame.new(side * 0.33, 1.42, 0) * CFrame.Angles(0, side * -math.pi / 2, 0), rgb(255, 214, 70), Enum.Material.Neon)
		end
	end
	local core = piece("Part", Vector3.new(1.5, 1.5, 0.9), CFrame.Angles(0, 0, math.pi / 4), rgb(255, 240, 160), Enum.Material.Neon)
	Kit.make("PointLight", { Color = rgb(255, 220, 110), Range = 18, Brightness = 2 }, core)
	Kit.make("ParticleEmitter", {
		Color = ColorSequence.new(rgb(255, 240, 160)),
		LightEmission = 1,
		Size = NumberSequence.new(0.5, 0),
		Lifetime = NumberRange.new(0.8, 1.6),
		Speed = NumberRange.new(1, 4),
		SpreadAngle = Vector2.new(180, 180),
		Rate = 7,
	}, core)
	-- a thin pillar of light gives it away from afar
	local pillar = Kit.make("Part", {
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(if star.zone == 0 then 240 else 70, 0.8, 0.8),
		CFrame = CFrame.new(star.position + Vector3.new(0, if star.zone == 0 then 120 else 35, 0)) * CFrame.Angles(0, 0, math.pi / 2),
		Color = rgb(255, 232, 140),
		Material = Enum.Material.Neon,
		Transparency = 0.72,
		Anchored = true,
		CanCollide = false,
		CanTouch = false,
		CanQuery = false,
		CastShadow = false,
	}, model)
	pillar.Name = "Pillar"
	model.Parent = folder
	return { model = model, parts = parts, offsets = offsets, star = star }
end

function StarHunt.here(zone) -- how many of an island's three stars were found
	local n = 0
	for index = 1, 3 do
		n += if State.profile.lost[`{zone}_{index}`] then 1 else 0
	end
	return n
end

function StarHunt.start()
	folder = Kit.make("Folder", { Name = "LostStars" }, workspace)
	State.on("StarTaken", function(id, gems, found)
		local star = LostStars.ById[id]
		local entry = shown[id]
		if entry then
			entry.model:Destroy()
			shown[id] = nil
		end
		Drops.burst(star.position - Vector3.new(0, 2, 0), "star", 6)
		Drops.burst(star.position - Vector3.new(0, 2, 0), "gem", 8)
		Sound.play("chest")
		local root = Kit.screen("StarNote", 6)
		local label = Kit.label(root, { name = "Main", text = "Lost star found!", height = 40, stroke = 5, color = rgb(255, 230, 120), size = UDim2.new(1, 0, 0, 50), pos = UDim2.fromScale(0, 0.26) })
		Kit.label(label, {
			name = "Sub",
			text = `+{gems} gems   {found} / {LostStars.COUNT}{if star.zone > 0 then `   {StarHunt.here(star.zone)} / 3 on {Config.Zones[star.zone].name}` else ""}`,
			height = 20,
			size = UDim2.new(1, 0, 0, 26),
			pos = UDim2.fromOffset(0, 50),
		})
		Kit.tween(label, { Position = UDim2.fromScale(0, 0.21) }, TweenInfo.new(2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out))
		task.wait(2.2)
		root.Parent:Destroy()
	end)
	local parts, frames = {}, {}
	RunService.Heartbeat:Connect(function()
		table.clear(parts)
		table.clear(frames)
		local clock = os.clock()
		for _, entry in shown do
			local at = CFrame.new(entry.star.position + Vector3.new(0, math.sin(clock * 2) * 0.5, 0)) * CFrame.Angles(0, clock * 2, 0)
			for i, part in entry.parts do
				table.insert(parts, part)
				table.insert(frames, at * entry.offsets[i])
			end
		end
		if #parts > 0 then
			workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end)
	local wait = 0
	while true do
		task.wait(0.15)
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root then
			wait -= 1
			if wait <= 0 then -- which ones to draw
				wait = 5
				local lost, best = State.profile.lost, State.profile.bestZone
				for _, star in LostStars.List do
					local near = not lost[star.id] and star.zone <= best and (star.position - root.Position).Magnitude < SEE
					if near and not shown[star.id] then
						shown[star.id] = build(star)
					elseif not near and shown[star.id] then
						shown[star.id].model:Destroy()
						shown[star.id] = nil
					end
				end
			end
			for id, entry in shown do
				if (entry.star.position - root.Position).Magnitude < LostStars.REACH and os.clock() - (entry.asked or -9) > 1 then
					entry.asked = os.clock()
					State.fire("TakeStar", id)
				end
			end
		end
	end
end

return StarHunt
