-- Rift Raids on screen: the invitation, hearts and waves, attacks drawn on the floor before they land, and the result.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local MonsterModel = require(ReplicatedStorage.Shared.MonsterModel)
local Raid = require(ReplicatedStorage.Shared.Raid)
local Celebrate = require(script.Parent.Celebrate)
local Drops = require(script.Parent.Drops)
local Hud = require(script.Parent.Hud)
local Kit = require(script.Parent.Kit)
local Shake = require(script.Parent.Shake)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)

local Raids = {}
local player = Players.LocalPlayer
local C, make, rgb = Kit.Colors, Kit.make, Color3.fromRGB
local LEFT = Enum.TextXAlignment.Left
local DANGER, HOT, SAFE = rgb(255, 44, 84), rgb(255, 150, 60), rgb(70, 236, 190)
local VIOLET = rgb(176, 84, 255)
local FLOOR = Raid.POS.Y + 0.42
local folder

function Raids.inside()
	return player:GetAttribute("RaidHearts") ~= nil
end

-- attacks -----------------------------------------------------------------------------
local function slab(shape, size, cf, color, transparency)
	return make("Part", {
		Shape = shape,
		Size = size,
		CFrame = cf,
		Color = color,
		Transparency = transparency,
		Material = Enum.Material.Neon,
		Anchored = true,
		CanCollide = false,
		CanTouch = false,
		CanQuery = false,
		CastShadow = false,
	}, folder)
end
local UP = CFrame.Angles(0, 0, math.pi / 2)
local function disc(x, z, y, radius, color, transparency)
	return slab(Enum.PartType.Cylinder, Vector3.new(0.12, radius * 2, radius * 2), CFrame.new(x, FLOOR + y, z) * UP, color, transparency)
end
local function pillar(x, z, radius, color) -- what comes out of the floor when an attack lands
	local part = slab(Enum.PartType.Cylinder, Vector3.new(2, radius * 1.7, radius * 1.7), CFrame.new(x, FLOOR + 1, z) * UP, color, 0.1)
	Kit.tween(
		part,
		{ Size = Vector3.new(30, radius * 0.5, radius * 0.5), CFrame = CFrame.new(x, FLOOR + 15, z) * UP, Transparency = 1 },
		TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	)
	task.delay(0.5, part.Destroy, part)
end

-- Draws a warning that fills up, then the hit. Returns what has to be cleaned up.
local DRAW = {}
function DRAW.circle(shape, info)
	local edge = disc(shape.x, shape.z, 0, shape.r, DANGER, 0.55)
	local fill = disc(shape.x, shape.z, 0.08, 0.5, HOT, 0.35)
	Kit.tween(fill, { Size = Vector3.new(0.12, shape.r * 2, shape.r * 2) }, info)
	return { edge, fill }, function()
		pillar(shape.x, shape.z, shape.r, HOT)
	end
end
function DRAW.ring(shape, info)
	local edge = disc(shape.x, shape.z, 0, shape.r, DANGER, 0.7)
	local safe = disc(shape.x, shape.z, 0.12, shape.inner, SAFE, 0.25)
	Kit.tween(edge, { Transparency = 0.2 }, info)
	return { edge, safe }, function()
		for i = 0, 15 do
			local a, r = i / 16 * math.pi * 2, (shape.r + shape.inner) / 2 + (i % 2 * 2 - 1) * 9
			pillar(shape.x + math.sin(a) * r, shape.z + math.cos(a) * r, 9, if i % 2 == 0 then HOT else DANGER)
		end
	end
end
function DRAW.bar(shape, info)
	local off = math.sqrt((shape.x - Raid.POS.X) ^ 2 + (shape.z - Raid.POS.Z) ^ 2)
	local long = math.sqrt(math.max(0, (Raid.RADIUS + 3) ^ 2 - off * off)) * 2
	local at = CFrame.new(shape.x, FLOOR, shape.z) * CFrame.Angles(0, shape.a, 0)
	local edge = slab(Enum.PartType.Block, Vector3.new(shape.w, 0.12, long), at, DANGER, 0.55)
	local fill = slab(Enum.PartType.Block, Vector3.new(0.4, 0.12, long), at * CFrame.new(0, 0.08, 0), HOT, 0.35)
	Kit.tween(fill, { Size = Vector3.new(shape.w, 0.12, long) }, info)
	return { edge, fill }, function()
		local wall = slab(Enum.PartType.Block, Vector3.new(shape.w * 0.9, 2, long), at * CFrame.new(0, 1, 0), HOT, 0.1)
		Kit.tween(wall, { Size = Vector3.new(shape.w * 0.2, 26, long), CFrame = at * CFrame.new(0, 13, 0), Transparency = 1 }, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out))
		task.delay(0.5, wall.Destroy, wall)
	end
end
function Raids.strike(shapes, delay)
	local info = TweenInfo.new(delay, Enum.EasingStyle.Linear)
	local parts, hits = {}, {}
	for _, shape in shapes do
		local drawn, hit = DRAW[shape.k](shape, info)
		table.move(drawn, 1, #drawn, #parts + 1, parts)
		table.insert(hits, hit)
	end
	Sound.play("swoosh", 0.7)
	task.wait(delay)
	for _, hit in hits do
		hit()
	end
	Sound.play("rocks", 1.1, 0.7)
	Shake.add(0.35)
	for _, part in parts do
		part.Color = C.white
		Kit.tween(part, { Transparency = 1 }, TweenInfo.new(0.3))
	end
	task.wait(0.3)
	for _, part in parts do
		part:Destroy()
	end
end

-- the invitation, shown everywhere while the rift is open ---------------------------------
local function invitation()
	local card = make("Frame", { Name = "RiftOpen", BackgroundColor3 = Kit.deep(VIOLET, 0.62), Size = UDim2.fromOffset(540, 78), LayoutOrder = 0, Visible = false }, Hud.stack)
	Kit.corner(card, 24)
	Kit.stroke(card, 3.4, VIOLET)
	Kit.shade(card)
	Kit.glint(card, 24)
	local icon = Kit.icon(card, "swirl", { size = UDim2.fromOffset(92, 92), pos = UDim2.fromOffset(-14, -10), z = 3 })
	Kit.label(card, { name = "Title", text = "A RIFT HAS OPENED!", height = 24, align = LEFT, color = rgb(236, 206, 255), size = UDim2.fromOffset(290, 30), pos = UDim2.fromOffset(84, 9), z = 3 })
	local line = Kit.label(card, { name = "Line", height = 15, font = Kit.Body, stroke = 0, align = LEFT, color = C.white, size = UDim2.fromOffset(300, 20), pos = UDim2.fromOffset(84, 43), z = 3 })
	local join = Kit.button(card, {
		name = "Join",
		text = "JOIN",
		height = 26,
		color = C.green,
		size = UDim2.fromOffset(140, 54),
		anchor = Vector2.new(1, 0.5),
		pos = UDim2.new(1, -14, 0.5, 0),
		z = 3,
		onClick = function()
			State.fire("JoinRaid")
		end,
	})
	return function(left, theme, crew, clock)
		line.Text = `{MonsterModel.name(theme, "Giant")}  •  {crew} inside  •  closes in {left}`
		icon.Rotation = clock * -60 % 360
		join.frame.Rotation = math.sin(clock * 5) * 1.6
	end,
		card
end

-- waves, time and hearts while inside -------------------------------------------------------
local function panel()
	local card =
		make("Frame", { Name = "RaidPanel", BackgroundColor3 = Kit.deep(VIOLET, 0.8), BackgroundTransparency = 0.12, Size = UDim2.fromOffset(520, 92), LayoutOrder = 0, Visible = false }, Hud.stack)
	Kit.corner(card, 24)
	Kit.stroke(card, 3.4, VIOLET)
	local title = Kit.label(card, { name = "Title", height = 24, align = LEFT, color = rgb(236, 206, 255), size = UDim2.fromOffset(300, 30), pos = UDim2.fromOffset(20, 7), z = 2 })
	local timer = Kit.label(card, { name = "Time", height = 24, color = C.gold, align = Enum.TextXAlignment.Right, size = UDim2.fromOffset(130, 30), pos = UDim2.new(1, -230, 0, 7), z = 2 })
	local pips = {}
	for i = 1, Raid.WAVES + 1 do
		local boss = i > Raid.WAVES
		local pip =
			make("Frame", { Name = `Pip{i}`, Position = UDim2.fromOffset(20 + (i - 1) * 34, if boss then 47 else 51), Size = UDim2.fromOffset(if boss then 36 else 28, if boss then 26 else 18) }, card)
		Kit.corner(pip, 9)
		Kit.stroke(pip, 2.4, C.ink)
		if boss then
			Kit.icon(pip, "crown", { size = UDim2.fromOffset(34, 34), anchor = Vector2.new(0.5, 0.5), pos = UDim2.fromScale(0.5, 0.45), z = 3 })
		end
		pips[i] = pip
	end
	local hearts = {}
	for i = 1, Raid.HEARTS do
		hearts[i] = Kit.icon(card, "heart", { size = UDim2.fromOffset(42, 42), pos = UDim2.fromOffset(236 + (i - 1) * 40, 42), z = 3 })
	end
	Kit.button(card, {
		name = "Leave",
		text = "Leave",
		height = 16,
		color = C.red,
		size = UDim2.fromOffset(84, 40),
		anchor = Vector2.new(1, 0.5),
		pos = UDim2.new(1, -12, 0.5, 0),
		z = 3,
		onClick = function()
			State.fire("LeaveRaid")
		end,
	})
	local before = Raid.HEARTS
	return function(phase, left, wave, crew)
		title.Text = if phase == "open"
			then `Starting soon  •  {crew} inside`
			elseif phase == "over" then "The rift is closing"
			elseif wave > Raid.WAVES then "BOSS FIGHT!"
			else `Wave {math.max(1, wave)} of {Raid.WAVES}`
		timer.Text = left
		for i, pip in pips do
			pip.BackgroundColor3 = if i < wave then C.green elseif i == wave and phase == "fight" then C.gold else Kit.deep(VIOLET, 0.5)
		end
		local count = player:GetAttribute("RaidHearts") or 0
		for i, heart in hearts do
			heart.ImageColor3 = if i <= count then C.white else rgb(58, 40, 84)
			if i > count and i <= before then
				Kit.tween(heart, { Rotation = 0 }, TweenInfo.new(0.4))
				heart.Rotation = 30
			end
		end
		before = count
	end,
		card
end

-- the rift in the hub -------------------------------------------------------------------------
local function gate()
	local model = workspace:WaitForChild("Map"):WaitForChild("Hub"):WaitForChild("Rift", 20)
	if not model then
		return function() end
	end
	local swirl, pool = model.Swirl, model.Pool
	local base = swirl.CFrame
	local light = pool:FindFirstChildOfClass("PointLight")
	local sparks = pool:FindFirstChildOfClass("ParticleEmitter")
	local label = model.Tag.Gui.Label
	return function(open, text, clock)
		label.Text = text
		pool.Transparency = if open then 0.15 + math.sin(clock * 4) * 0.12 else 1
		swirl.Transparency = if open then 0 else 0.92
		swirl.CFrame = base * CFrame.Angles(clock * (if open then 3 else 0.4), 0, 0)
		if light then
			light.Enabled = open
		end
		if sparks then
			sparks.Enabled = open
		end
	end
end

local function redFlash()
	local root = Kit.screen("RaidHurt", 19)
	local red = make("Frame", { Name = "Red", BackgroundColor3 = rgb(255, 30, 70), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 200), Position = UDim2.fromOffset(0, -100) }, root)
	return function(hearts)
		red.BackgroundTransparency = 0.6
		Kit.tween(red, { BackgroundTransparency = 1 }, TweenInfo.new(0.5))
		Shake.add(0.7)
		Sound.play("bad")
		if hearts <= 0 then
			Hud.notify(`Out of hearts! Back in {Raid.BACK} seconds.`, "bad")
		end
	end
end

local function result(info)
	local name = MonsterModel.name(info.theme, "Giant")
	if info.won then
		task.spawn(Celebrate.show, {
			top = if info.flawless then "FLAWLESS RAID!" else "RAID WON!",
			title = `{name} fell`,
			sub = `+{info.dust} Rift Dust   +{Format.number(info.gems)} gems   +{Format.number(info.coins)} coins{if info.deeper then `   Depth {info.depth + 1} open!` else ""}`,
			color = VIOLET,
			sound = "jackpot",
			time = 4.5,
		})
		Drops.burst(Raid.POS + Vector3.new(0, 3, 0), "gem", 14)
		Drops.burst(Raid.POS + Vector3.new(0, 3, 0), "coin", 26)
	else
		Hud.notify(`{name} got away after wave {info.waves}. +{info.dust} Rift Dust, +{Format.number(info.gems)} gems`, "info")
	end
end

function Raids.start()
	folder = make("Folder", { Name = "RaidFx" }, workspace)
	local invite, inviteCard = invitation()
	local update, card = panel()
	local drawGate = gate()
	State.on("RaidStrike", Raids.strike)
	State.on("RaidHurt", redFlash())
	State.on("RaidOver", result)
	workspace:GetAttributeChangedSignal("RaidPhase"):Connect(function()
		if workspace:GetAttribute("RaidPhase") == "open" then
			Sound.play("portal")
		end
	end)
	workspace:GetAttributeChangedSignal("RaidWave"):Connect(function()
		if Raids.inside() and (workspace:GetAttribute("RaidWave") or 0) > 0 then
			Sound.play(if workspace:GetAttribute("RaidWave") > Raid.WAVES then "giant" else "epic")
		end
	end)
	local slow = 1
	RunService.Heartbeat:Connect(function(dt)
		slow += dt
		if slow < 1 / 15 then
			return
		end
		slow = 0
		local phase = workspace:GetAttribute("RaidPhase") or "closed"
		local left = math.max(0, (workspace:GetAttribute("RaidAt") or 0) - State.now())
		local clock, inside = os.clock(), Raids.inside()
		local open = phase == "open"
		inviteCard.Visible = open and not inside
		card.Visible = inside
		if inviteCard.Visible then
			invite(Format.time(left), workspace:GetAttribute("RaidTheme") or 1, workspace:GetAttribute("RaidCrew") or 0, clock)
		elseif inside then
			update(phase, Format.time(left), workspace:GetAttribute("RaidWave") or 0, workspace:GetAttribute("RaidCrew") or 0)
		end
		if Config.locate(workspace.CurrentCamera.CFrame.Position) == 1 then
			drawGate(open, if open then `RIFT OPEN  {Format.time(left)}` elseif phase == "closed" then `Next rift {Format.time(left)}` else "Raid under way", clock)
		end
	end)
end

return Raids
