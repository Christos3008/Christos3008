-- UI toolkit: one look for every button, panel, card and progress bar.
-- Everything is laid out on a 1280x720 canvas that is scaled to fit any screen.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Icons = require(ReplicatedStorage.Shared.Icons)
local PetModel = require(ReplicatedStorage.Shared.PetModel)
local Pets = require(ReplicatedStorage.Shared.Pets)
local Sound = require(script.Parent.Sound)

local Kit = {}
local rgb = Color3.fromRGB
Kit.Colors = {
	ink = rgb(24, 20, 52),
	panel = rgb(52, 46, 112),
	card = rgb(82, 74, 160),
	cardDark = rgb(40, 35, 88),
	white = rgb(255, 255, 255),
	soft = rgb(206, 204, 246),
	green = rgb(84, 214, 92),
	red = rgb(255, 82, 100),
	blue = rgb(62, 156, 255),
	gold = rgb(255, 184, 40),
	purple = rgb(168, 98, 255),
	pink = rgb(255, 108, 182),
	teal = rgb(44, 208, 196),
	grey = rgb(124, 122, 156),
}
local C = Kit.Colors
Kit.Title = Font.fromEnum(Enum.Font.FredokaOne)
Kit.Body = Font.fromEnum(Enum.Font.GothamBold)
local FAST = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local BOUNCE = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

function Kit.make(class, props, parent)
	local object = Instance.new(class)
	if object:IsA("GuiObject") then
		object.BorderSizePixel = 0
	end
	for key, value in props do
		object[key] = value
	end
	object.Parent = parent
	return object
end
local make = Kit.make
function Kit.tween(object, props, info)
	local tween = TweenService:Create(object, info or BOUNCE, props)
	tween:Play()
	return tween
end
function Kit.corner(parent, radius)
	return make("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end
function Kit.stroke(parent, thickness, color)
	return make("UIStroke", { Thickness = thickness, Color = color or C.ink, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent)
end
-- a glossy top-to-bottom shade over whatever colour the object has
local function shade(parent, bottom)
	return make("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 255, 255), bottom or rgb(196, 190, 226)) }, parent)
end
Kit.shade = shade

-- A 3D icon from Icons.luau.
function Kit.icon(parent, name, opts)
	local view = make("ViewportFrame", {
		Name = "Icon",
		BackgroundTransparency = 1,
		Size = opts.size,
		Position = opts.pos or UDim2.new(),
		AnchorPoint = opts.anchor or Vector2.zero,
		Rotation = opts.rotation or 0,
		Ambient = rgb(170, 170, 190),
		LightColor = rgb(255, 255, 255),
		LightDirection = Vector3.new(0.6, -1, 0.9),
		ZIndex = opts.z or 2,
		LayoutOrder = opts.order or 0,
	}, parent)
	Icons.build(name).Parent = view
	view.CurrentCamera = make("Camera", { FieldOfView = 30, CFrame = CFrame.lookAt(Vector3.new(1.4, 1.2, -6), Vector3.zero) }, view)
	return view
end

function Kit.screen(name, order)
	local gui = make("ScreenGui", { Name = name, ResetOnSpawn = false, DisplayOrder = order or 0, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, Players.LocalPlayer:WaitForChild("PlayerGui"))
	local root = make("Frame", { Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, gui)
	local scale = make("UIScale", {}, root)
	local function fit()
		local size = gui.AbsoluteSize
		if size.X > 0 then
			scale.Scale = math.clamp(math.min(size.X / 1280, size.Y / 700), 0.45, 1.6)
			root.Size = UDim2.fromScale(1 / scale.Scale, 1 / scale.Scale)
		end
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
	return root, gui
end

-- opts: text, size, pos, anchor, font, color, height, align, wrap, stroke, name, z
function Kit.label(parent, opts)
	local label = make("TextLabel", {
		Name = opts.name or "Label",
		BackgroundTransparency = 1,
		Text = opts.text or "",
		Size = opts.size or UDim2.fromScale(1, 1),
		Position = opts.pos or UDim2.new(),
		AnchorPoint = opts.anchor or Vector2.zero,
		FontFace = opts.font or Kit.Title,
		TextColor3 = opts.color or C.white,
		TextSize = opts.height or 20,
		TextXAlignment = opts.align or Enum.TextXAlignment.Center,
		TextYAlignment = opts.valign or Enum.TextYAlignment.Center,
		TextWrapped = opts.wrap or false,
		ZIndex = opts.z or 1,
		LayoutOrder = opts.order or 0,
	}, parent)
	if opts.stroke ~= 0 then
		make("UIStroke", { Thickness = opts.stroke or 2, Color = C.ink }, label)
	end
	return label
end

-- A chunky button with a darker lip that presses down.
-- opts: text, color, size, pos, anchor, height, onClick, order, radius, icon
local LIP = 5
function Kit.button(parent, opts)
	local color = opts.color or C.green
	local radius = opts.radius or 12
	local button = make("TextButton", {
		Name = opts.name or "Button",
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = color:Lerp(C.ink, 0.45),
		Size = opts.size or UDim2.fromOffset(140, 44),
		Position = opts.pos or UDim2.new(),
		AnchorPoint = opts.anchor or Vector2.zero,
		LayoutOrder = opts.order or 0,
		ZIndex = opts.z or 1,
	}, parent)
	Kit.corner(button, radius)
	Kit.stroke(button, 3)
	local face = make("Frame", { Name = "Face", BackgroundColor3 = color, Size = UDim2.new(1, 0, 1, -LIP) }, button)
	Kit.corner(face, radius)
	shade(face, rgb(214, 204, 232))
	local shine = make("Frame", { Name = "Shine", BackgroundColor3 = C.white, BackgroundTransparency = 0.78, Size = UDim2.new(1, -10, 0.36, 0), Position = UDim2.fromOffset(5, 4) }, face)
	Kit.corner(shine, math.max(4, radius - 4))
	local side = 0
	local icon = nil
	if opts.icon then
		side = math.min(38, (opts.size and opts.size.Y.Offset or 44) - 10)
		icon = Kit.icon(button, opts.icon, { size = UDim2.fromOffset(side, side), anchor = Vector2.new(0, 0.5), pos = UDim2.new(0, 7, 0.5, -LIP / 2), z = 3 })
	end
	local label = Kit.label(button, { text = opts.text, size = UDim2.new(1, -8 - side, 1, -LIP), pos = UDim2.fromOffset(4 + side, 0), height = opts.height or 20, wrap = true, z = 3 })
	local scale = make("UIScale", {}, button)
	local function to(value, offset)
		return function()
			Kit.tween(scale, { Scale = value }, FAST)
			Kit.tween(face, { Position = UDim2.fromOffset(0, offset) }, FAST)
		end
	end
	button.MouseEnter:Connect(to(1.04, 0))
	button.MouseLeave:Connect(to(1, 0))
	button.MouseButton1Down:Connect(to(0.96, LIP - 1))
	button.MouseButton1Up:Connect(to(1.04, 0))
	button.Activated:Connect(function()
		Sound.play("click")
		if opts.onClick then
			opts.onClick()
		end
	end)
	return {
		frame = button,
		label = label,
		icon = icon,
		set = function(text, enabled, newColor)
			label.Text = text
			color = newColor or color
			local now = if enabled == false then C.grey else color
			face.BackgroundColor3 = now
			button.BackgroundColor3 = now:Lerp(C.ink, 0.45)
		end,
	}
end

function Kit.bar(parent, opts)
	local back = make(
		"Frame",
		{ Name = "Bar", BackgroundColor3 = C.ink, Size = opts.size, Position = opts.pos or UDim2.new(), AnchorPoint = opts.anchor or Vector2.zero, LayoutOrder = opts.order or 0 },
		parent
	)
	Kit.corner(back, 11)
	Kit.stroke(back, 2, C.ink)
	local fill = make("Frame", { Name = "Fill", BackgroundColor3 = opts.color or C.green, Size = UDim2.fromScale(0, 1) }, back)
	Kit.corner(fill, 11)
	shade(fill)
	local label = Kit.label(back, { height = opts.height or 15, z = 2 })
	return {
		frame = back,
		set = function(fraction, text)
			fraction = math.clamp(fraction, 0, 1)
			fill.Visible = fraction > 0.01
			fill.Size = UDim2.fromScale(math.max(fraction, 0.05), 1)
			label.Text = text or ""
		end,
	}
end

function Kit.card(parent, opts)
	local card = make(
		"Frame",
		{ Name = opts.name or "Card", BackgroundColor3 = opts.color or C.card, Size = opts.size or UDim2.fromOffset(200, 100), Position = opts.pos or UDim2.new(), LayoutOrder = opts.order or 0 },
		parent
	)
	Kit.corner(card, 16)
	Kit.stroke(card, 2.5)
	shade(card, rgb(206, 200, 232))
	return card
end

function Kit.scroll(parent, opts)
	local scroll = make("ScrollingFrame", {
		Name = "Scroll",
		BackgroundTransparency = 1,
		Size = opts.size or UDim2.fromScale(1, 1),
		Position = opts.pos or UDim2.new(),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 8,
		ScrollBarImageColor3 = C.soft,
		ScrollingDirection = Enum.ScrollingDirection.Y,
	}, parent)
	make("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 14), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 8) }, scroll)
	if opts.cell then
		make("UIGridLayout", { CellSize = opts.cell, CellPadding = UDim2.fromOffset(opts.gap or 10, opts.gap or 10), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
	else
		make("UIListLayout", { Padding = UDim.new(0, opts.gap or 10), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
	end
	return scroll
end
function Kit.clear(parent)
	for _, child in parent:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

-- Panels: only one is open at a time. The world blurs softly behind them.
local panelRoot
local current
local blur
Kit.panels = {}
function Kit.panel(name, opts)
	panelRoot = panelRoot or Kit.screen("Panels", 5)
	blur = blur or make("BlurEffect", { Name = "PanelBlur", Size = 0 }, Lighting)
	local tone = opts.color or C.purple
	local size = opts.size or UDim2.fromOffset(880, 560)
	local frame =
		make("Frame", { Name = name, Visible = false, BackgroundColor3 = C.panel, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.53), Size = size, Active = true }, panelRoot)
	Kit.corner(frame, 26)
	Kit.stroke(frame, 5)
	shade(frame, rgb(176, 160, 214))
	local scale = make("UIScale", { Scale = 0.8 }, frame)
	local header = make("Frame", { Name = "Header", BackgroundColor3 = tone, Size = UDim2.new(1, -12, 0, 56), Position = UDim2.fromOffset(6, 6) }, frame)
	Kit.corner(header, 20)
	shade(header, rgb(206, 186, 236))
	make("Frame", { Name = "Shine", BackgroundColor3 = C.white, BackgroundTransparency = 0.82, Size = UDim2.new(1, -20, 0, 18), Position = UDim2.fromOffset(10, 5) }, header)
	Kit.corner(header.Shine, 9)
	-- the icon sits proud of the corner
	Kit.icon(header, opts.icon, { size = UDim2.fromOffset(92, 92), pos = UDim2.fromOffset(-24, -34), rotation = -8, z = 4 })
	local title = Kit.label(header, { text = opts.title, height = 32, stroke = 3, align = Enum.TextXAlignment.Left, size = UDim2.new(0.6, 0, 1, 0), pos = UDim2.fromOffset(74, 0), z = 3 })
	local info = Kit.label(header, { name = "Info", height = 20, align = Enum.TextXAlignment.Right, size = UDim2.new(0.4, 0, 1, 0), pos = UDim2.new(0.6, -80, 0, 0), z = 3 })
	local body = make("Frame", { Name = "Body", BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 72), Size = UDim2.new(1, -32, 1, -86) }, frame)
	local panel = { frame = frame, body = body, info = info, title = title, isOpen = false, onOpen = nil, onClose = nil }
	function panel.open()
		if panel.isOpen then
			return
		end
		if current then
			current.close()
		end
		current = panel
		panel.isOpen = true
		if panel.onOpen then
			panel.onOpen()
		end
		frame.Visible = true
		scale.Scale = 0.8
		Kit.tween(scale, { Scale = 1 })
		Kit.tween(blur, { Size = 14 }, FAST)
		Sound.play("open")
	end
	function panel.close()
		if not panel.isOpen then
			return
		end
		panel.isOpen = false
		current = nil
		frame.Visible = false
		Kit.tween(blur, { Size = 0 }, FAST)
		if panel.onClose then
			panel.onClose()
		end
	end
	function panel.toggle()
		if panel.isOpen then
			panel.close()
		else
			panel.open()
		end
	end
	Kit.button(
		header,
		{ name = "Close", text = "X", color = C.red, height = 24, size = UDim2.fromOffset(50, 46), anchor = Vector2.new(1, 0.5), pos = UDim2.new(1, -8, 0.5, 0), z = 4, onClick = panel.close }
	)
	Kit.panels[name] = panel
	return panel
end

-- Pet previews -----------------------------------------------------------------
function Kit.petView(parent, pet, opts)
	opts = opts or {}
	local view = make("ViewportFrame", {
		Name = "Pet",
		BackgroundTransparency = 1,
		Size = opts.size or UDim2.fromScale(1, 1),
		Position = opts.pos or UDim2.new(),
		AnchorPoint = opts.anchor or Vector2.zero,
		Ambient = rgb(190, 190, 205),
		LightColor = rgb(255, 255, 255),
		LightDirection = Vector3.new(-0.6, -1, 0.8),
		ZIndex = opts.z or 1,
	}, parent)
	local model = PetModel.build(pet.id, pet.v, nil)
	if opts.hidden then
		for _, part in model:GetChildren() do
			part.Color = C.ink
			part.Material = Enum.Material.SmoothPlastic
		end
	end
	model.Parent = view
	-- step back just far enough to fit this pet
	local center, radius = PetModel.bounds(model)
	local camera = make("Camera", { FieldOfView = 30, CFrame = CFrame.lookAt(center + Vector3.new(-0.42, 0.24, -0.88) * radius * 4.15, center) }, view)
	view.CurrentCamera = camera
	return view, model
end

-- A clickable pet tile. opts: name, size, order, equipped, text, tag, onClick, hidden, selected
function Kit.petCard(parent, pet, opts)
	local rarity = Config.Rarities[Pets.Defs[pet.id].rarity]
	local tone = if opts.hidden then rarity.color:Lerp(C.ink, 0.72) else rarity.color
	local card = make("TextButton", {
		Name = "PetCard",
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = tone:Lerp(C.ink, 0.12),
		Size = opts.size or UDim2.fromOffset(104, 116),
		LayoutOrder = opts.order or 0,
	}, parent)
	Kit.corner(card, 16)
	Kit.stroke(card, if opts.equipped or opts.selected then 4 else 2.5, if opts.equipped then C.green elseif opts.selected then C.white else C.ink)
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 255, 255), rgb(120, 104, 168)) }, card)
	if not opts.hidden then -- a soft glow behind the pet
		local glow = make(
			"Frame",
			{ Name = "Glow", BackgroundColor3 = C.white, BackgroundTransparency = 0.72, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -8), Size = UDim2.fromScale(0.74, 0.62) },
			card
		)
		Kit.corner(glow, 60)
	end
	local big = opts.name ~= nil -- roomy cards also show the pet's name
	Kit.petView(card, pet, { size = UDim2.new(1, 0, 1, if big then -66 else -16), pos = UDim2.fromOffset(0, if big then 20 else 0), hidden = opts.hidden, z = 2 })
	if big then
		Kit.label(card, { name = "PetName", text = opts.name, height = 16, size = UDim2.new(1, -8, 0, 20), pos = UDim2.new(0, 4, 1, -47), z = 3 })
	end
	Kit.label(card, { text = opts.text or "", height = if big then 19 else 16, size = UDim2.new(1, -4, 0, 22), pos = UDim2.new(0, 2, 1, -26), z = 3 })
	if opts.tag then
		Kit.label(card, { text = opts.tag, height = if big then 17 else 13, color = rarity.color:Lerp(C.white, 0.45), size = UDim2.new(1, 0, 0, 18), pos = UDim2.fromOffset(0, 3), z = 3 })
	end
	local x = 4
	local function badge(color, icon)
		local dot = make("Frame", { Name = "Badge", BackgroundColor3 = color, Size = UDim2.fromOffset(22, 22), Position = UDim2.fromOffset(x, 4), ZIndex = 4 }, card)
		Kit.corner(dot, 11)
		Kit.stroke(dot, 2)
		Kit.icon(dot, icon, { size = UDim2.fromScale(1, 1) })
		x += 25
	end
	if pet.v == "Golden" then
		badge(rgb(255, 236, 150), "coin")
	elseif pet.v == "Rainbow" then
		badge(rgb(255, 160, 240), "star")
	end
	if pet.m then
		badge(Config.Mutations[pet.m].color:Lerp(C.ink, 0.35), "meteor")
	end
	if pet.lock then
		badge(C.ink, "lock")
	end
	if opts.equipped then
		local tick = make("Frame", { Name = "Equipped", BackgroundColor3 = C.green, Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -28, 0, 4), ZIndex = 4 }, card)
		Kit.corner(tick, 12)
		Kit.stroke(tick, 2)
		Kit.label(tick, { text = "✓", height = 17 })
	end
	if opts.onClick then
		card.Activated:Connect(function()
			Sound.play("click")
			opts.onClick()
		end)
	end
	return card
end

function Kit.petText(pet)
	return Format.petName(pet)
end

-- Yes/no question on top of everything.
local confirmRoot
function Kit.confirm(text, yesText, onYes)
	confirmRoot = confirmRoot or Kit.screen("Confirm", 30)
	Kit.clear(confirmRoot)
	local shadeFrame =
		make("TextButton", { Name = "Dim", Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.new(), BackgroundTransparency = 0.45, Size = UDim2.fromScale(1, 1) }, confirmRoot)
	local box = make("Frame", { BackgroundColor3 = C.panel, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(460, 220) }, shadeFrame)
	Kit.corner(box, 24)
	Kit.stroke(box, 5)
	shade(box)
	Kit.label(box, { text = text, height = 22, wrap = true, size = UDim2.new(1, -40, 0, 130), pos = UDim2.fromOffset(20, 10) })
	local function done()
		shadeFrame:Destroy()
	end
	Kit.button(box, { text = "Cancel", color = C.grey, size = UDim2.fromOffset(190, 50), pos = UDim2.fromOffset(24, 148), onClick = done })
	Kit.button(box, {
		text = yesText,
		color = C.green,
		size = UDim2.fromOffset(190, 50),
		pos = UDim2.fromOffset(246, 148),
		onClick = function()
			done()
			onYes()
		end,
	})
end

return Kit
