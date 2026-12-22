-- Tapping crystals, health bars, damage numbers, shatter effects and flying loot.
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Format = require(ReplicatedStorage.Shared.Format)
local Hud = require(script.Parent.Hud)
local Kit = require(script.Parent.Kit)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)

local CrystalFx = {}
local player = Players.LocalPlayer
local crystals = {} -- [id] = { model, position, radius, hp, bar }
local effects = 0
local C = Kit.Colors
local random = Random.new()
local coinPool, coinCount = {}, 0

function CrystalFx.find(id)
	return crystals[id]
end

local function anchorAt(position, life)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.Size = Vector3.one
	part.Position = position
	part.Parent = workspace.CurrentCamera
	Debris:AddItem(part, life)
	return part
end

local function floatText(position, text, color, size)
	if effects > 24 then
		return
	end
	effects += 1
	local anchor = anchorAt(position + Vector3.new(random:NextNumber(-1.5, 1.5), 0, random:NextNumber(-1.5, 1.5)), 0.8)
	local gui = Kit.make("BillboardGui", { Size = UDim2.fromOffset(160, size + 8), AlwaysOnTop = true, MaxDistance = 140, LightInfluence = 0 }, anchor)
	Kit.label(gui, { text = text, color = color, height = size })
	Kit.tween(gui, { StudsOffsetWorldSpace = Vector3.new(0, 3.5, 0) }, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
	task.delay(0.8, function()
		effects -= 1
	end)
end

local function healthBar(entry)
	if not entry.bar then
		local size = entry.model.PrimaryPart.Size
		local gui = Kit.make("BillboardGui", {
			Name = "Health",
			Size = UDim2.fromScale(7, 1.1),
			StudsOffsetWorldSpace = Vector3.new(0, size.Y * 0.75 + 1.5, 0),
			MaxDistance = 110,
			LightInfluence = 0,
			Adornee = entry.model.PrimaryPart,
		}, entry.model)
		local back = Kit.make("Frame", { BackgroundColor3 = C.ink, Size = UDim2.fromScale(1, 1) }, gui)
		Kit.make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, back)
		local fill = Kit.make("Frame", { BackgroundColor3 = C.green, Size = UDim2.fromScale(1, 1) }, back)
		Kit.make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, fill)
		local label = Kit.label(back, { z = 2 })
		label.TextScaled = true
		entry.bar = { fill = fill, label = label }
	end
	local fraction = math.clamp(entry.hp / entry.maxHp, 0, 1)
	entry.bar.fill.Size = UDim2.fromScale(math.max(0.04, fraction), 1)
	entry.bar.fill.BackgroundColor3 = C.red:Lerp(C.green, fraction)
	entry.bar.label.Text = Format.number(math.ceil(entry.hp))
end

local function shatter(entry)
	local eye = workspace.CurrentCamera.CFrame.Position
	if (eye - entry.position).Magnitude > 130 or effects > 24 then
		return
	end
	local anchor = anchorAt(entry.position + Vector3.new(0, 2, 0), 1.4)
	local burst = Kit.make("ParticleEmitter", {
		Color = ColorSequence.new(entry.color),
		LightEmission = 0.6,
		Size = NumberSequence.new(0.9, 0),
		Lifetime = NumberRange.new(0.5, 1),
		Speed = NumberRange.new(9, 20),
		SpreadAngle = Vector2.new(180, 180),
		Acceleration = Vector3.new(0, -35, 0),
		Rate = 0,
	}, anchor)
	burst:Emit(18)
end

local function add(model)
	local id = model:GetAttribute("CrystalId")
	local core = model.PrimaryPart or model:WaitForChild("Part", 5)
	if not id or not core then
		return
	end
	local entry = {
		model = model,
		position = Vector3.new(core.Position.X, 0, core.Position.Z),
		radius = math.max(core.Size.X, core.Size.Z) * 0.6 + 0.6,
		hp = model:GetAttribute("HP"),
		maxHp = model:GetAttribute("MaxHP"),
		color = core.Color,
		bar = nil,
	}
	crystals[id] = entry
	model:GetAttributeChangedSignal("HP"):Connect(function()
		local hp = model:GetAttribute("HP")
		local lost = entry.hp - hp
		entry.hp = hp
		healthBar(entry)
		if player:GetAttribute("Target") == id and lost > 0 then
			floatText(core.Position + Vector3.new(0, 2, 0), Format.number(lost), C.white, 20)
			Sound.play("hit")
		end
	end)
	if entry.hp < entry.maxHp then
		healthBar(entry)
	end
end

local function flyCoins(root, gui, position)
	local camera = workspace.CurrentCamera
	local point, visible = camera:WorldToScreenPoint(position)
	if not visible then
		return
	end
	local scale = root:FindFirstChildOfClass("UIScale").Scale
	local inset = gui.AbsolutePosition
	local from = UDim2.fromOffset((point.X - inset.X) / scale, (point.Y - inset.Y) / scale)
	local target = Hud.coinTarget
	local to = UDim2.fromOffset((target.AbsolutePosition.X + 24 * scale - inset.X) / scale, (target.AbsolutePosition.Y + 22 * scale - inset.Y) / scale)
	for i = 1, 3 do
		local coin = table.remove(coinPool)
		if not coin then
			if coinCount >= 15 then
				return
			end
			coinCount += 1
			coin = Kit.icon(root, "coin", { size = UDim2.fromOffset(34, 34), anchor = Vector2.new(0.5, 0.5) })
		end
		coin.Visible = true
		coin.Position = from + UDim2.fromOffset(random:NextInteger(-34, 34), random:NextInteger(-34, 34))
		local tween = Kit.tween(coin, { Position = to }, TweenInfo.new(0.45 + i * 0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.In))
		tween.Completed:Connect(function()
			coin.Visible = false
			table.insert(coinPool, coin)
		end)
	end
end

function CrystalFx.start()
	local folder = workspace:WaitForChild("Crystals")
	folder.ChildAdded:Connect(add)
	folder.ChildRemoved:Connect(function(model)
		local id = model:GetAttribute("CrystalId")
		local entry = id and crystals[id]
		if entry then
			crystals[id] = nil
			shatter(entry)
		end
	end)
	for _, model in folder:GetChildren() do
		add(model)
	end

	local root, gui = Kit.screen("LootFx", 3)
	State.on("Loot", function(list)
		local total = 0
		for index, item in list do
			total += item.c
			if index <= 3 then
				floatText(item.p + Vector3.new(0, 4, 0), `+{Format.number(item.c)}`, C.gold, if item.big then 40 else 24)
				if item.g > 0 then
					floatText(item.p + Vector3.new(0, 6, 0), `+{Format.number(item.g)} 💎`, C.blue, 24)
				end
				flyCoins(root, gui, item.p)
			end
		end
		if total > 0 then
			Sound.play("coin")
			Sound.play("shatter")
		end
	end)

	-- tapping: click, hold, or touch a crystal
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { folder }
	local function tapAt(ray)
		local hit = workspace:Raycast(ray.Origin, ray.Direction * 400, params)
		local model = hit and hit.Instance:FindFirstAncestorOfClass("Model")
		local id = model and model:GetAttribute("CrystalId")
		if id then
			State.fire("Tap", id)
		end
	end
	local holding = false
	UserInputService.InputBegan:Connect(function(input, processed)
		if input.UserInputType == Enum.UserInputType.MouseButton1 and not processed then
			holding = true
			while holding do
				local mouse = UserInputService:GetMouseLocation()
				tapAt(workspace.CurrentCamera:ViewportPointToRay(mouse.X, mouse.Y))
				task.wait(0.14)
			end
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			holding = false
		end
	end)
	UserInputService.TouchTapInWorld:Connect(function(position, processed)
		if not processed then
			tapAt(workspace.CurrentCamera:ScreenPointToRay(position.X, position.Y)) -- touch positions exclude the top bar
		end
	end)
end

return CrystalFx
