-- UI toolkit: one look for every button, window, card and progress bar.
-- The look: deep night-sky windows tinted in the colour of their subject, candy-coloured buttons with a thick lip, and
-- outlines that are a dark shade of the thing they outline instead of plain black.
-- Everything is laid out on a 1280x700 canvas that is scaled to fit any screen.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Icons = require(ReplicatedStorage.Shared.Icons)
local PetModel = require(ReplicatedStorage.Shared.PetModel)
local Pets = require(ReplicatedStorage.Shared.Pets)
local Trips = require(ReplicatedStorage.Shared.Trips)
local Meshes = require(script.Parent.Meshes)
local Sound = require(script.Parent.Sound)

local Kit = {}
local rgb = Color3.fromRGB
Kit.Colors = {
	ink = rgb(20, 13, 44),
	panel = rgb(50, 40, 116),
	card = rgb(92, 78, 192),
	cardDark = rgb(36, 28, 88),
	white = rgb(255, 255, 255),
	soft = rgb(214, 210, 252),
	green = rgb(74, 218, 86),
	red = rgb(255, 72, 96),
	blue = rgb(44, 156, 255),
	gold = rgb(255, 184, 32),
	purple = rgb(168, 88, 255),
	pink = rgb(255, 92, 178),
	teal = rgb(24, 210, 202),
	grey = rgb(126, 122, 164),
}
local C = Kit.Colors
Kit.Title = Font.fromEnum(Enum.Font.FredokaOne)
Kit.Body = Font.fromEnum(Enum.Font.GothamBold)
local FAST = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local BOUNCE = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local SLIDE = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
-- A darker shade of a colour that stays colourful, for outlines, lips and backdrops.
local function deep(color, amount)
	return color:Lerp(C.ink, amount)
end
Kit.deep = deep
-- The colour of a window's sky: dark, but clearly of its own colour. Gold would turn to mud, so it leans to wine red.
local function night(tone)
	local h, s = tone:ToHSV()
	if h > 0.06 and h < 0.2 then
		h = 0.02
	end
	return Color3.fromHSV(h, math.min(0.68, s), 0.4):Lerp(rgb(44, 30, 112), 0.3)
end
-- Plain cards take on the colour of the window they are in.
local function tinted(parent, color)
	if color ~= C.card and color ~= C.cardDark then
		return color
	end
	local at = parent
	while at and at:IsA("GuiObject") do
		local tone = at:GetAttribute("Tone")
		if tone then
			return if color == C.card then night(tone):Lerp(tone, 0.3):Lerp(C.white, 0.08) else night(tone):Lerp(C.ink, 0.5)
		end
		at = at.Parent
	end
	return color
end
Kit.tinted = tinted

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
	return make("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 255, 255), bottom or rgb(190, 180, 224)) }, parent)
end
Kit.shade = shade
-- A thin line of light just inside the edge.
local function rim(parent, radius, inset, color, transparency)
	local line = make("Frame", {
		Name = "Rim",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -inset * 2, 1, -inset * 2),
	}, parent)
	Kit.corner(line, math.max(2, radius - inset))
	local stroke = Kit.stroke(line, 1.6, color or C.white)
	stroke.Transparency = transparency or 0.72
	make("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.6, 0.55), NumberSequenceKeypoint.new(1, 0.85) }) }, stroke)
	return line
end
Kit.rim = rim
-- A glint that runs across now and then: "press me".
function Kit.glint(parent, radius)
	local sheet = make("Frame", { Name = "Glint", BackgroundColor3 = C.white, BackgroundTransparency = 0, Size = UDim2.fromScale(1, 1), ZIndex = 2 }, parent)
	Kit.corner(sheet, radius or 12)
	local ramp = make("UIGradient", {
		Rotation = 20,
		Offset = Vector2.new(-1, 0),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.42, 1),
			NumberSequenceKeypoint.new(0.5, 0.45),
			NumberSequenceKeypoint.new(0.58, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, sheet)
	Kit.tween(ramp, { Offset = Vector2.new(1, 0) }, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, false, 2.2))
	return sheet
end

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

-- phone: the height of the canvas on small screens; a lower canvas means bigger buttons.
function Kit.screen(name, order, phone)
	local gui = make("ScreenGui", { Name = name, ResetOnSpawn = false, DisplayOrder = order or 0, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, Players.LocalPlayer:WaitForChild("PlayerGui"))
	local root = make("Frame", { Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, gui)
	local scale = make("UIScale", {}, root)
	local function fit()
		local size = gui.AbsoluteSize
		if size.X > 0 then
			local tall = if size.Y < 520 then phone or 640 else 700
			scale.Scale = math.clamp(math.min(size.X / (tall * 1.75), size.Y / tall), 0.4, 1.8)
			root.Size = UDim2.fromScale(1 / scale.Scale, 1 / scale.Scale)
		end
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
	return root, gui
end

-- opts: text, size, pos, anchor, font, color, height, align, wrap, stroke, edge, name, z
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
		make("UIStroke", { Thickness = opts.stroke or 2.4, Color = opts.edge or C.ink }, label)
	end
	return label
end

-- A chunky button with a darker lip that presses down.
-- opts: text, color, size, pos, anchor, height, onClick, order, radius, icon, glint, sound
local LIP = 6
function Kit.button(parent, opts)
	local color = tinted(parent, opts.color or C.green)
	local tall = if opts.size then opts.size.Y.Offset else 44
	local radius = opts.radius or math.clamp(math.floor(tall * 0.32), 10, 22)
	local button = make("TextButton", {
		Name = opts.name or "Button",
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = deep(color, 0.46),
		Size = opts.size or UDim2.fromOffset(140, 44),
		Position = opts.pos or UDim2.new(),
		AnchorPoint = opts.anchor or Vector2.zero,
		LayoutOrder = opts.order or 0,
		ZIndex = opts.z or 1,
	}, parent)
	Kit.corner(button, radius)
	local edge = Kit.stroke(button, 3, deep(color, 0.8))
	local face = make("Frame", { Name = "Face", BackgroundColor3 = color, Size = UDim2.new(1, 0, 1, -LIP) }, button)
	Kit.corner(face, radius)
	make("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, rgb(255, 255, 255)),
			ColorSequenceKeypoint.new(0.45, rgb(246, 242, 252)),
			ColorSequenceKeypoint.new(1, rgb(200, 188, 224)),
		}),
	}, face)
	-- light falls on the upper half
	local gloss = make("Frame", { Name = "Gloss", BackgroundColor3 = C.white, BackgroundTransparency = 0, Size = UDim2.new(1, -6, 0.5, 0), Position = UDim2.fromOffset(3, 3) }, face)
	Kit.corner(gloss, math.max(4, radius - 3))
	make("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.62, 0.92) }, gloss)
	if opts.glint then
		Kit.glint(face, radius)
	end
	local side = 0
	local icon = nil
	if opts.icon then
		side = math.min(38, (if opts.size then tall else 44) - 10)
		icon = Kit.icon(button, opts.icon, { size = UDim2.fromOffset(side, side), anchor = Vector2.new(0, 0.5), pos = UDim2.new(0, 7, 0.5, -LIP / 2), z = 3 })
	end
	local label =
		Kit.label(button, { text = opts.text, edge = deep(color, 0.74), size = UDim2.new(1, -8 - side, 1, -LIP), pos = UDim2.fromOffset(4 + side, 0), height = opts.height or 20, wrap = true, z = 3 })
	local scale = make("UIScale", {}, button)
	local function to(value, offset)
		return function()
			Kit.tween(scale, { Scale = value }, FAST)
			Kit.tween(face, { Position = UDim2.fromOffset(0, offset) }, FAST)
		end
	end
	button.MouseEnter:Connect(function()
		Sound.play("hover")
		to(1.05, 0)()
	end)
	button.MouseLeave:Connect(to(1, 0))
	button.MouseButton1Down:Connect(to(0.95, LIP - 1))
	button.MouseButton1Up:Connect(to(1.05, 0))
	button.Activated:Connect(function()
		Sound.play(opts.sound or "click")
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
			color = if newColor then tinted(parent, newColor) else color
			local now = if enabled == false then C.grey else color
			face.BackgroundColor3 = now
			button.BackgroundColor3 = deep(now, 0.46)
			edge.Color = deep(now, 0.8)
			label.UIStroke.Color = deep(now, 0.74)
		end,
	}
end

-- A tile with a big icon that pops out of it and its name underneath: the menu around the screen.
-- opts: name, text, icon, color, order, pos, onClick, size (of the square), height. Returns the button and its red dot.
function Kit.tile(parent, opts)
	local color = opts.color
	local side = opts.side or 72
	local button = make("TextButton", {
		Name = opts.name,
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = opts.size or UDim2.fromOffset(side + 12, side + 16),
		Position = opts.pos or UDim2.new(),
		AnchorPoint = opts.anchor or Vector2.zero,
		LayoutOrder = opts.order or 0,
	}, parent)
	local scale = make("UIScale", {}, button)
	local plate = make("Frame", { Name = "Plate", BackgroundColor3 = color, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.fromOffset(side, side) }, button)
	Kit.corner(plate, side * 0.34)
	Kit.stroke(plate, 3.4, deep(color, 0.82))
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 255, 255), rgb(172, 146, 206)) }, plate)
	rim(plate, side * 0.34, 3, nil, 0.4)
	local shine = make("Frame", { Name = "Gloss", BackgroundColor3 = C.white, Size = UDim2.new(1, -10, 0.48, 0), Position = UDim2.fromOffset(5, 4) }, plate)
	Kit.corner(shine, side * 0.28)
	make("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.6, 0.95) }, shine)
	local icon = Kit.icon(button, opts.icon, { size = UDim2.fromOffset(side * 1.02, side * 1.02), anchor = Vector2.new(0.5, 0.5), pos = UDim2.new(0.5, 0, 0, side * 0.42), z = 3 })
	Kit.label(button, {
		text = opts.text or opts.name,
		height = opts.height or 17,
		stroke = 3.2,
		edge = deep(color, 0.86),
		size = UDim2.new(1, 20, 0, 22),
		pos = UDim2.new(0, -10, 0, side - 13),
		z = 4,
	})
	local dot = make(
		"Frame",
		{ Name = "Dot", BackgroundColor3 = C.red, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, side / 2 - 5, 0, 5), Size = UDim2.fromOffset(24, 24), Visible = false, ZIndex = 5 },
		button
	)
	Kit.corner(dot, 12)
	Kit.stroke(dot, 2.4, C.white)
	Kit.label(dot, { text = "!", height = 17, stroke = 0 })
	local wiggle = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	button.MouseEnter:Connect(function()
		Sound.play("hover")
		Kit.tween(scale, { Scale = 1.08 }, FAST)
		Kit.tween(icon, { Rotation = -8, Size = UDim2.fromOffset(side * 1.16, side * 1.16) }, wiggle)
	end)
	button.MouseLeave:Connect(function()
		Kit.tween(scale, { Scale = 1 }, FAST)
		Kit.tween(icon, { Rotation = 0, Size = UDim2.fromOffset(side * 1.02, side * 1.02) }, wiggle)
	end)
	button.MouseButton1Down:Connect(function()
		Kit.tween(scale, { Scale = 0.92 }, FAST)
	end)
	button.MouseButton1Up:Connect(function()
		Kit.tween(scale, { Scale = 1.08 }, FAST)
	end)
	button.Activated:Connect(function()
		Sound.play("click")
		opts.onClick()
	end)
	return button, dot
end

-- A progress bar: a glossy fill inside a dark tube.
function Kit.bar(parent, opts)
	local back = make("Frame", {
		Name = "Bar",
		BackgroundColor3 = C.ink,
		BackgroundTransparency = 0.15,
		Size = opts.size,
		Position = opts.pos or UDim2.new(),
		AnchorPoint = opts.anchor or Vector2.zero,
		LayoutOrder = opts.order or 0,
	}, parent)
	Kit.corner(back, 12)
	Kit.stroke(back, 2.4, C.ink)
	local tube = make("Frame", { Name = "Tube", BackgroundTransparency = 1, Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6) }, back)
	local fill = make("Frame", { Name = "Fill", BackgroundColor3 = opts.color or C.green, Size = UDim2.fromScale(0, 1) }, tube)
	Kit.corner(fill, 9)
	shade(fill, rgb(196, 176, 214))
	local gloss = make("Frame", { Name = "Gloss", BackgroundColor3 = C.white, BackgroundTransparency = 0.66, Size = UDim2.new(1, -8, 0.32, 0), Position = UDim2.new(0, 4, 0, 2) }, fill)
	Kit.corner(gloss, 6)
	local label = Kit.label(back, { height = opts.height or 15, z = 3 })
	local shown = nil
	return {
		frame = back,
		fill = fill,
		set = function(fraction, text)
			fraction = math.clamp(fraction, 0, 1)
			label.Text = text or ""
			if fraction == shown then
				return
			end
			fill.Visible = fraction > 0.01
			local size = UDim2.fromScale(math.max(fraction, 0.06), 1)
			if shown then
				Kit.tween(fill, { Size = size }, SLIDE)
			else
				fill.Size = size
			end
			shown = fraction
		end,
	}
end

function Kit.card(parent, opts)
	local color = tinted(parent, opts.color or C.card)
	local card = make("Frame", {
		Name = opts.name or "Card",
		BackgroundColor3 = color,
		Size = opts.size or UDim2.fromOffset(200, 100),
		Position = opts.pos or UDim2.new(),
		LayoutOrder = opts.order or 0,
	}, parent)
	Kit.corner(card, 18)
	Kit.stroke(card, 2.6, deep(color, 0.72))
	shade(card, rgb(198, 188, 230))
	rim(card, 18, 3, nil, 0.76)
	return card
end

-- A small dark pill with an icon and a short text. Returns the pill, its label and set(text), which also fits the width.
function Kit.chip(parent, opts)
	local tall = opts.tall or 34
	local pill = make("Frame", {
		Name = opts.name or "Chip",
		BackgroundColor3 = opts.color or C.ink,
		BackgroundTransparency = opts.clear or 0.28,
		AnchorPoint = opts.anchor or Vector2.zero,
		Position = opts.pos or UDim2.new(),
		Size = UDim2.fromOffset(opts.width or 120, tall),
		LayoutOrder = opts.order or 0,
		ZIndex = opts.z or 1,
	}, parent)
	Kit.corner(pill, tall // 2)
	local edge = Kit.stroke(pill, 2, opts.edge or C.white)
	edge.Transparency = if opts.edge then 0.1 else 0.82
	local left = 14
	if opts.icon then
		Kit.icon(pill, opts.icon, { size = UDim2.fromOffset(tall + 8, tall + 8), pos = UDim2.fromOffset(-6, -4), z = 2 })
		left = tall + 6
	end
	local height = opts.height or 16
	local label =
		Kit.label(pill, { text = opts.text, height = height, color = opts.ink, align = Enum.TextXAlignment.Left, size = UDim2.new(1, -left - 6, 1, 0), pos = UDim2.fromOffset(left, 0), z = 3 })
	local function set(text)
		if label.Text == text and opts.fitted then
			return
		end
		opts.fitted = true
		label.Text = text
		if not opts.width then
			pill.Size = UDim2.fromOffset(left + 16 + math.ceil((utf8.len(text) or #text) * height * 0.63), tall)
		end
	end
	set(opts.text or "")
	return pill, label, set
end

-- An on/off switch with a sliding knob. Returns set(on).
function Kit.toggle(parent, opts)
	local button = make("TextButton", {
		Name = opts.name or "Toggle",
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = C.grey,
		AnchorPoint = opts.anchor or Vector2.zero,
		Position = opts.pos or UDim2.new(),
		Size = opts.size or UDim2.fromOffset(84, 38),
		LayoutOrder = opts.order or 0,
	}, parent)
	Kit.corner(button, 19)
	local edge = Kit.stroke(button, 3, C.ink)
	shade(button, rgb(208, 196, 228))
	local word = Kit.label(button, { height = 14, size = UDim2.new(1, -40, 1, 0), z = 2 })
	local knob =
		make("Frame", { Name = "Knob", BackgroundColor3 = C.white, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 4, 0.5, 0), Size = UDim2.fromOffset(30, 30), ZIndex = 2 }, button)
	Kit.corner(knob, 15)
	Kit.stroke(knob, 2, C.ink)
	shade(knob, rgb(200, 196, 222))
	button.Activated:Connect(function()
		Sound.play("click")
		opts.onClick()
	end)
	return button,
		function(on)
			local color = if on then C.green else C.grey
			button.BackgroundColor3 = color
			edge.Color = deep(color, 0.78)
			word.Text = if on then "ON" else "OFF"
			word.Position = UDim2.fromOffset(if on then 4 else 36, 0)
			Kit.tween(knob, { Position = if on then UDim2.new(1, -34, 0.5, 0) else UDim2.new(0, 4, 0.5, 0) }, FAST)
		end
end

-- A row of dots or steps to drag along: volume and the like. opts: steps, onPick(value 0-1). Returns set(value).
function Kit.steps(parent, opts)
	local holder = make("Frame", { Name = opts.name or "Steps", BackgroundTransparency = 1, AnchorPoint = opts.anchor or Vector2.zero, Position = opts.pos or UDim2.new(), Size = opts.size }, parent)
	local count = opts.steps or 5
	local cells = {}
	for i = 0, count do
		local cell = make("TextButton", {
			Name = `Step{i}`,
			Text = "",
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(i / (count + 1), 0),
			Size = UDim2.fromScale(1 / (count + 1), 1),
		}, holder)
		local stick = make("Frame", { Name = "Stick", BackgroundColor3 = C.grey, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.new(0, 14, 0, 10 + i * 4) }, cell)
		Kit.corner(stick, 5)
		Kit.stroke(stick, 2, C.ink)
		cells[i] = stick
		cell.Activated:Connect(function()
			opts.onPick(i / count)
			Sound.play("click")
		end)
	end
	return function(value)
		for i, stick in cells do
			stick.BackgroundColor3 = if i == 0 then (if value <= 0 then C.red else C.grey) elseif value + 0.001 >= i / count then C.green else C.grey
		end
	end
end

function Kit.scroll(parent, opts)
	local scroll = make("ScrollingFrame", {
		Name = "Scroll",
		BackgroundTransparency = 1,
		Size = opts.size or UDim2.fromScale(1, 1),
		Position = opts.pos or UDim2.new(),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 7,
		ScrollBarImageColor3 = C.white,
		ScrollBarImageTransparency = 0.45,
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

-- Windows: only one is open at a time. The world dims and blurs behind it and the buttons around it step aside.
local panelRoot, dim
local current
local blur
local watchers = {}
Kit.panels = {}
-- calls back with true when a window opens and false when the last one closes
function Kit.onWindow(callback)
	table.insert(watchers, callback)
end
local function windowChanged(open)
	Kit.tween(blur, { Size = if open then 16 else 0 }, FAST)
	dim.Visible = open
	if open then
		dim.BackgroundTransparency = 1
		Kit.tween(dim, { BackgroundTransparency = 0.5 }, FAST)
	end
	for _, callback in watchers do
		callback(open)
	end
end
-- The frame of a window or dialog: a night sky in the given colour, with stars.
function Kit.window(parent, tone, props, stars)
	props.BackgroundColor3 = night(tone)
	local frame = make("Frame", props, parent)
	frame:SetAttribute("Tone", tone)
	Kit.corner(frame, 30)
	Kit.stroke(frame, 5, deep(tone, 0.86))
	shade(frame, rgb(150, 132, 200))
	local sky = make("Frame", { Name = "Sky", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ClipsDescendants = true, ZIndex = 0 }, frame)
	local spots = Random.new(#props.Name * 7 + 3)
	for _ = 1, stars or 14 do
		local size = spots:NextInteger(16, 64)
		make("TextLabel", {
			Name = "Star",
			BackgroundTransparency = 1,
			Text = "★",
			TextSize = size,
			FontFace = Kit.Body,
			TextColor3 = tone:Lerp(C.white, 0.35),
			TextTransparency = 0.9,
			Rotation = spots:NextInteger(-30, 30),
			Position = UDim2.fromScale(spots:NextNumber(0.02, 0.94), spots:NextNumber(0.12, 0.92)),
			Size = UDim2.fromOffset(size, size),
			ZIndex = 0,
		}, sky)
	end
	rim(frame, 30, 6, tone:Lerp(C.white, 0.3), 0.45)
	return frame
end
function Kit.panel(name, opts)
	if not panelRoot then
		panelRoot = Kit.screen("Panels", 5, 660)
		blur = make("BlurEffect", { Name = "PanelBlur", Size = 0 }, Lighting)
		dim = make("TextButton", {
			Name = "Dim",
			Text = "",
			AutoButtonColor = false,
			Visible = false,
			BackgroundColor3 = rgb(12, 6, 34),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 0, 1, 200),
			ZIndex = 0,
		}, panelRoot)
		dim.Activated:Connect(function()
			if current then
				current.close()
			end
		end)
	end
	local tone = opts.color or C.purple
	local size = opts.size or UDim2.fromOffset(880, 560)
	local rest = UDim2.fromScale(0.5, 0.515)
	local frame = Kit.window(panelRoot, tone, { Name = name, Visible = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = rest, Size = size, Active = true })
	local scale = make("UIScale", { Scale = 0.8 }, frame)
	-- the title hangs on a ribbon over the top left corner, the close button over the right one
	local header = make("Frame", { Name = "Header", BackgroundTransparency = 1, Size = UDim2.new(1, -12, 0, 56), Position = UDim2.fromOffset(6, 6), ZIndex = 3 }, frame)
	local ribbon = make("Frame", { Name = "Ribbon", BackgroundColor3 = tone, Position = UDim2.fromOffset(-22, -20), Size = UDim2.fromOffset(300, 64) }, header)
	Kit.corner(ribbon, 24)
	Kit.stroke(ribbon, 4.5, deep(tone, 0.82))
	shade(ribbon, rgb(200, 172, 226))
	local gloss = make("Frame", { Name = "Gloss", BackgroundColor3 = C.white, Size = UDim2.new(1, -12, 0.46, 0), Position = UDim2.fromOffset(6, 4) }, ribbon)
	Kit.corner(gloss, 18)
	make("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.58, 0.94) }, gloss)
	Kit.icon(ribbon, opts.icon, { size = UDim2.fromOffset(104, 104), pos = UDim2.fromOffset(-18, -26), rotation = -8, z = 4 })
	local title = Kit.label(
		ribbon,
		{ text = opts.title, height = 36, stroke = 4, edge = deep(tone, 0.8), align = Enum.TextXAlignment.Left, size = UDim2.new(1, -92, 1, -4), pos = UDim2.fromOffset(86, 0), z = 3 }
	)
	local function fitTitle()
		ribbon.Size = UDim2.fromOffset(116 + math.max(5, utf8.len(title.Text) or 8) * 19, 64)
	end
	title:GetPropertyChangedSignal("Text"):Connect(fitTitle)
	fitTitle()
	-- numbers of interest, on the right
	local plate = make("Frame", {
		Name = "Plate",
		BackgroundColor3 = C.ink,
		BackgroundTransparency = 0.45,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -54, 0.5, 2),
		Size = UDim2.fromOffset(10, 36),
		Visible = false,
	}, header)
	Kit.corner(plate, 18)
	local info = Kit.label(plate, { name = "Info", height = 18, z = 3 })
	info:GetPropertyChangedSignal("Text"):Connect(function()
		plate.Visible = info.Text ~= ""
		plate.Size = UDim2.fromOffset(34 + (utf8.len(info.Text) or 0) * 11.4, 36)
	end)
	local body = make("Frame", { Name = "Body", BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 72), Size = UDim2.new(1, -32, 1, -86) }, frame)
	local panel = { frame = frame, body = body, info = info, title = title, isOpen = false, onOpen = nil, onClose = nil }
	function panel.open()
		if panel.isOpen then
			return
		end
		local swap = current ~= nil
		if current then
			current.close(true)
		end
		current = panel
		panel.isOpen = true
		if panel.onOpen then
			panel.onOpen()
		end
		frame.Visible = true
		scale.Scale = if swap then 0.94 else 0.82
		frame.Position = rest + UDim2.fromOffset(0, if swap then 0 else 60)
		Kit.tween(scale, { Scale = 1 })
		Kit.tween(frame, { Position = rest }, SLIDE)
		if not swap then
			windowChanged(true)
		end
		Sound.play("open")
		if UserInputService:GetLastInputType() == Enum.UserInputType.Gamepad1 then
			GuiService:Select(frame)
		end
		ContextActionService:BindAction("ClosePanel", function(_, state)
			if state == Enum.UserInputState.Begin then
				panel.close()
			end
		end, false, Enum.KeyCode.ButtonB)
	end
	function panel.close(swap)
		if not panel.isOpen then
			return
		end
		panel.isOpen = false
		current = nil
		GuiService.SelectedObject = nil
		ContextActionService:UnbindAction("ClosePanel")
		frame.Visible = false
		if not swap then
			windowChanged(false)
			Sound.play("close")
		end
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
	Kit.button(header, {
		name = "Close",
		text = "X",
		color = C.red,
		height = 28,
		radius = 20,
		size = UDim2.fromOffset(60, 58),
		anchor = Vector2.new(1, 0),
		pos = UDim2.new(1, 24, 0, -20),
		z = 4,
		sound = "none",
		onClick = function()
			panel.close()
		end,
	})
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
	local model = nil
	local function draw()
		if model then
			model:Destroy()
		end
		model = PetModel.build(pet.id, pet.v, nil)
		if opts.hidden then
			for _, part in model:GetChildren() do
				if part:IsA("BasePart") then
					part.Color = C.ink
					part.Material = Enum.Material.SmoothPlastic
				end
			end
		end
		model.Parent = view
	end
	draw()
	-- step back just far enough to fit this pet
	local center, radius = PetModel.bounds(model)
	local camera = make("Camera", { FieldOfView = 30, CFrame = CFrame.lookAt(center + Vector3.new(-0.42, 0.24, -0.88) * radius * 4.15, center) }, view)
	view.CurrentCamera = camera
	local gone = false
	view.Destroying:Connect(function()
		gone = true
	end)
	local function better() -- the sculpted model has arrived
		if not gone then
			draw()
		end
	end
	Meshes.when(Meshes.pet(pet.id), nil, opts.importance, better)
	if Meshes.paint(pet.v) then
		Meshes.when(Meshes.pet(pet.id), pet.v, opts.importance, better)
	end
	return view, center
end

local FINISH_ICONS = { Shiny = "gem", Golden = "coin", Rainbow = "star", Inverted = "crown" }
-- "1 in 2,500,000" as printed on every pet, or where an exclusive comes from.
function Kit.oddsText(pet)
	local x = Formulas.oneIn(pet)
	return if x then Format.oneIn(x) else "Exclusive"
end

-- A turning fan of light.
function Kit.rays(parent, color, opts)
	opts = opts or {}
	local fan = make("Frame", {
		Name = "Rays",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = opts.pos or UDim2.fromScale(0.5, 0.42),
		Size = opts.size or UDim2.fromScale(1.3, 1.3),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		ZIndex = opts.z or 1,
	}, parent)
	for i = 0, 6 do
		local beam = make("Frame", {
			BackgroundColor3 = if i % 2 == 0 then color else color:Lerp(C.white, 0.45),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 0, 0, opts.width or 22),
			Rotation = i * 180 / 7,
		}, fan)
		make("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.3), NumberSequenceKeypoint.new(1, 1) }) }, beam)
	end
	Kit.tween(fan, { Rotation = 180 }, TweenInfo.new(12, Enum.EasingStyle.Linear))
	return fan
end
-- Little squares flying out of the middle.
function Kit.burst(parent, color, count, reach, pos)
	for i = 1, count do
		local angle, size = i / count * math.pi * 2 + math.random() * 0.5, math.random(8, 18)
		local bit = make("Frame", {
			Name = "Bit",
			BackgroundColor3 = if i % 3 == 0 then C.white else color,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = pos or UDim2.fromScale(0.5, 0.42),
			Size = UDim2.fromOffset(size, size),
			Rotation = math.random(0, 90),
			ZIndex = 6,
		}, parent)
		Kit.corner(bit, 4)
		local far = reach * (0.6 + math.random() * 0.4)
		Kit.tween(
			bit,
			{ Position = bit.Position + UDim2.fromOffset(math.cos(angle) * far, math.sin(angle) * far), BackgroundTransparency = 1, Rotation = bit.Rotation + 200, Size = UDim2.fromOffset(2, 2) },
			TweenInfo.new(0.7 + math.random() * 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		)
		task.delay(1.05, bit.Destroy, bit)
	end
end
-- Moving rainbow colours for the rarest things.
function Kit.rainbow(object)
	local keys = {}
	for i = 0, 6 do
		table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6 % 1, 0.62, 1)))
	end
	return make("UIGradient", { Name = "Rainbow", Color = ColorSequence.new(keys), Rotation = 15 }, object)
end

-- World tabs above a list of that world's islands. opts: size, extra (name of one more tab), onPick(zone), text(zone), enabled(zone).
-- The extra tab is picked as zone #Config.Zones + 1. Returns draw(selected zone).
function Kit.islandPicker(parent, opts)
	local world = 1
	local extra = #Config.Zones + 1
	local holder = make("Frame", { Name = "Picker", BackgroundTransparency = 1, Size = opts.size }, parent)
	local count = #Config.Worlds + (if opts.extra then 1 else 0)
	local tabs = {}
	local list = Kit.scroll(holder, { gap = 7, size = UDim2.new(1, 0, 1, -46), pos = UDim2.fromOffset(0, 46) })
	local rows, selected = {}, 1
	local draw
	local tones = { C.gold, C.pink, C.purple, C.teal }
	for i = 1, count do
		tabs[i] = Kit.button(holder, {
			name = `World{i}`,
			text = if i <= #Config.Worlds then tostring(i) else "★",
			height = 20,
			color = tones[i],
			size = UDim2.new(1 / count, -5, 0, 40),
			pos = UDim2.new((i - 1) / count, 1, 0, 0),
			onClick = function()
				world = i
				if i > #Config.Worlds then
					opts.onPick(extra)
				else
					draw(selected)
				end
			end,
		})
	end
	for i = 1, Config.PER_WORLD do
		rows[i] = Kit.button(list, {
			name = `Island{i}`,
			text = "",
			height = 15,
			color = C.card,
			order = i,
			size = UDim2.new(1, 0, 0, 44),
			onClick = function()
				opts.onPick((world - 1) * Config.PER_WORLD + i)
			end,
		})
	end
	function draw(pick, jump)
		selected = pick
		if jump then
			world = if pick == extra then count else Config.worldOf(pick)
		end
		for i, tab in tabs do
			tab.set(tab.label.Text, true, if i == world then tones[i] else tones[i]:Lerp(C.ink, 0.55))
		end
		for i, row in rows do
			local zone = (world - 1) * Config.PER_WORLD + i
			row.frame.Visible = world <= #Config.Worlds
			if world <= #Config.Worlds then
				local open = not opts.enabled or opts.enabled(zone)
				row.set(opts.text(zone), open, if zone == selected then C.green else C.card)
			end
		end
	end
	return draw
end

-- A clickable pet tile. opts: name, size, order, equipped, text, sub, tag, trait, onClick, hidden, selected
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
	Kit.corner(card, 18)
	Kit.stroke(card, if opts.equipped or opts.selected then 4 else 2.8, if opts.equipped then C.green elseif opts.selected then C.white else deep(tone, 0.76))
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 255, 255), rgb(108, 88, 160)) }, card)
	rim(card, 18, 3, tone:Lerp(C.white, 0.6), if opts.hidden then 0.8 else 0.35)
	local big = opts.name ~= nil -- roomy cards also show the pet's name
	local lift = if opts.sub then 18 else 0
	if not opts.hidden then -- the pet stands in a soft spotlight
		for index, size in { 0.96, 0.66 } do
			local glow = make("Frame", {
				Name = "Glow",
				BackgroundColor3 = tone:Lerp(C.white, 0.55),
				BackgroundTransparency = if index == 1 then 0.86 else 0.62,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, if big then -14 - lift / 2 else -9),
				Size = UDim2.fromScale(size, size),
				SizeConstraint = Enum.SizeConstraint.RelativeXX,
			}, card)
			Kit.corner(glow, 100)
		end
	end
	if rarity.order >= 8 and not opts.hidden then
		Kit.rainbow(card.UIStroke)
		card.UIStroke.Color = C.white
		card.UIStroke.Thickness = 4
	end
	Kit.petView(card, pet, { size = UDim2.new(1, 0, 1, if big then -66 - lift else -14), pos = UDim2.fromOffset(0, if big then 20 else -2), hidden = opts.hidden, z = 2 })
	local strip = make("Frame", {
		Name = "Strip",
		BackgroundColor3 = deep(tone, 0.82),
		BackgroundTransparency = 0.3,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -5),
		Size = UDim2.new(1, -10, 0, if big then 44 + lift else 22),
		ZIndex = 2,
	}, card)
	Kit.corner(strip, if big then 14 else 11)
	local edge = deep(tone, 0.8)
	if big then
		Kit.label(card, { name = "PetName", text = opts.name, height = 16, edge = edge, size = UDim2.new(1, -12, 0, 20), pos = UDim2.new(0, 6, 1, -47 - lift), z = 3 })
	end
	Kit.label(card, {
		text = opts.text or "",
		height = if big then 18 else 16,
		edge = edge,
		color = if big then rgb(255, 240, 190) else nil,
		size = UDim2.new(1, -4, 0, 22),
		pos = UDim2.new(0, 2, 1, -27 - lift),
		z = 3,
	})
	if opts.sub then
		Kit.label(card, { name = "Sub", text = opts.sub, height = 13, font = Kit.Body, color = C.soft, stroke = 1.5, size = UDim2.new(1, -4, 0, 16), pos = UDim2.new(0, 2, 1, -25), z = 3 })
	end
	if opts.tag then
		Kit.label(card, { text = opts.tag, height = if big then 17 else 13, edge = edge, color = tone:Lerp(C.white, 0.7), size = UDim2.new(1, 0, 0, 18), pos = UDim2.fromOffset(0, 5), z = 3 })
	end
	local x = 4
	local function badge(color, icon)
		local dot = make("Frame", { Name = "Badge", BackgroundColor3 = color, Size = UDim2.fromOffset(22, 22), Position = UDim2.fromOffset(x, 4), ZIndex = 4 }, card)
		Kit.corner(dot, 11)
		Kit.stroke(dot, 2)
		Kit.icon(dot, icon, { size = UDim2.fromScale(1, 1) })
		x += 25
	end
	if pet.v then
		badge(Config.Variants[pet.v].color:Lerp(C.white, 0.25), FINISH_ICONS[pet.v])
	end
	if pet.m then
		badge(Config.Mutations[pet.m].color:Lerp(C.ink, 0.35), "meteor")
	end
	if pet.lock then
		badge(C.ink, "lock")
	end
	if pet.out then
		badge(C.blue, "boat")
	end
	if opts.trait then -- what it is good at on expeditions
		local trait = Trips.Traits[Pets.Defs[pet.id].trait]
		local dot = make(
			"Frame",
			{ Name = "Trait", BackgroundColor3 = deep(trait.color, 0.55), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -4, 1, -28), Size = UDim2.fromOffset(28, 28), ZIndex = 4 },
			card
		)
		Kit.corner(dot, 14)
		Kit.stroke(dot, 2, trait.color)
		Kit.icon(dot, trait.icon, { size = UDim2.fromOffset(28, 28), z = 5 })
	end
	if pet.s then
		Kit.label(card, {
			name = "Size",
			text = string.upper(pet.s),
			height = if big then 18 else 14,
			color = Config.Sizes[pet.s].color,
			align = Enum.TextXAlignment.Left,
			size = UDim2.fromOffset(60, 18),
			pos = UDim2.new(0, 7, 1, if big then -68 - lift else -46),
			z = 4,
		}).Rotation =
			-8
	end
	if opts.equipped then
		local tick = make("Frame", { Name = "Equipped", BackgroundColor3 = C.green, Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -28, 0, 4), ZIndex = 4 }, card)
		Kit.corner(tick, 12)
		Kit.stroke(tick, 2)
		Kit.label(tick, { text = "✓", height = 17 })
	end
	if opts.onClick then
		local press = make("UIScale", {}, card)
		card.MouseEnter:Connect(function()
			Sound.play("hover")
			Kit.tween(press, { Scale = 1.05 }, FAST)
			card.ZIndex = 3
		end)
		card.MouseLeave:Connect(function()
			Kit.tween(press, { Scale = 1 }, FAST)
			card.ZIndex = 1
		end)
		card.MouseButton1Down:Connect(function()
			Kit.tween(press, { Scale = 0.95 }, FAST)
		end)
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
	confirmRoot = confirmRoot or Kit.screen("Confirm", 30, 560)
	Kit.clear(confirmRoot)
	local cover = make("TextButton", {
		Name = "Dim",
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = rgb(12, 6, 34),
		BackgroundTransparency = 0.35,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 0, 1, 200),
	}, confirmRoot)
	local box = Kit.window(cover, C.purple, { Name = "Box", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(500, 240) }, 6)
	local scale = make("UIScale", { Scale = 0.7 }, box)
	Kit.tween(scale, { Scale = 1 })
	Sound.play("open")
	Kit.label(box, { text = text, height = 23, wrap = true, stroke = 3, size = UDim2.new(1, -50, 0, 140), pos = UDim2.fromOffset(25, 14) })
	local function done()
		cover:Destroy()
	end
	Kit.button(box, { text = "Cancel", color = C.grey, sound = "close", size = UDim2.fromOffset(210, 56), pos = UDim2.fromOffset(28, 162), onClick = done })
	Kit.button(box, {
		text = yesText,
		color = C.green,
		height = 23,
		glint = true,
		size = UDim2.fromOffset(210, 56),
		pos = UDim2.fromOffset(262, 162),
		onClick = function()
			done()
			onYes()
		end,
	})
end

return Kit
