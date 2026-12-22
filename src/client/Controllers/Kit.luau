-- UI toolkit: one look for every button, panel, card and progress bar.
-- Everything is laid out on a 1280x720 canvas that is scaled to fit any screen.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local PetModel = require(ReplicatedStorage.Shared.PetModel)
local Pets = require(ReplicatedStorage.Shared.Pets)
local Sound = require(script.Parent.Sound)

local Kit = {}
local rgb = Color3.fromRGB
Kit.Colors = {
	ink = rgb(34, 26, 58),
	panel = rgb(58, 46, 98),
	card = rgb(78, 64, 128),
	cardDark = rgb(66, 54, 110),
	white = rgb(255, 255, 255),
	soft = rgb(206, 196, 236),
	green = rgb(88, 206, 96),
	red = rgb(240, 84, 96),
	blue = rgb(74, 158, 255),
	gold = rgb(255, 190, 56),
	purple = rgb(172, 104, 255),
	pink = rgb(255, 116, 178),
	teal = rgb(64, 204, 196),
	grey = rgb(128, 120, 150),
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
local function shade(parent)
	return make("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 255, 255), rgb(205, 200, 222)) }, parent)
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

-- opts: text, color, size, pos, anchor, height, onClick, order, radius
function Kit.button(parent, opts)
	local button = make("TextButton", {
		Name = opts.name or "Button",
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = opts.color or C.green,
		Size = opts.size or UDim2.fromOffset(140, 44),
		Position = opts.pos or UDim2.new(),
		AnchorPoint = opts.anchor or Vector2.zero,
		LayoutOrder = opts.order or 0,
		ZIndex = opts.z or 1,
	}, parent)
	Kit.corner(button, opts.radius or 12)
	Kit.stroke(button, 3)
	shade(button)
	local label = Kit.label(button, { text = opts.text, size = UDim2.new(1, -8, 1, 0), pos = UDim2.fromOffset(4, 0), height = opts.height or 20, wrap = true })
	local scale = make("UIScale", {}, button)
	local function to(value)
		return function()
			Kit.tween(scale, { Scale = value }, FAST)
		end
	end
	button.MouseEnter:Connect(to(1.05))
	button.MouseLeave:Connect(to(1))
	button.MouseButton1Down:Connect(to(0.92))
	button.MouseButton1Up:Connect(to(1.05))
	button.Activated:Connect(function()
		Sound.play("click")
		if opts.onClick then
			opts.onClick()
		end
	end)
	local color = opts.color or C.green
	return {
		frame = button,
		label = label,
		set = function(text, enabled, newColor)
			label.Text = text
			color = newColor or color
			button.BackgroundColor3 = if enabled == false then C.grey else color
		end,
	}
end

function Kit.bar(parent, opts)
	local back = make(
		"Frame",
		{ Name = "Bar", BackgroundColor3 = C.ink, Size = opts.size, Position = opts.pos or UDim2.new(), AnchorPoint = opts.anchor or Vector2.zero, LayoutOrder = opts.order or 0 },
		parent
	)
	Kit.corner(back, 9)
	local fill = make("Frame", { Name = "Fill", BackgroundColor3 = opts.color or C.green, Size = UDim2.fromScale(0, 1) }, back)
	Kit.corner(fill, 9)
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
	Kit.corner(card, 14)
	Kit.stroke(card, 2)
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

-- Panels: only one is open at a time.
local panelRoot
local current
Kit.panels = {}
function Kit.panel(name, opts)
	panelRoot = panelRoot or Kit.screen("Panels", 5)
	local size = opts.size or UDim2.fromOffset(880, 560)
	local frame =
		make("Frame", { Name = name, Visible = false, BackgroundColor3 = C.panel, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = size, Active = true }, panelRoot)
	Kit.corner(frame, 22)
	Kit.stroke(frame, 5)
	local scale = make("UIScale", { Scale = 0.8 }, frame)
	local header = make("Frame", { Name = "Header", BackgroundColor3 = opts.color or C.purple, Size = UDim2.new(1, 0, 0, 60) }, frame)
	Kit.corner(header, 22)
	shade(header)
	make("Frame", { Name = "Square", BackgroundColor3 = opts.color or C.purple, Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 0, 1, -20), BackgroundTransparency = 1 }, header)
	local title = Kit.label(header, { text = `{opts.icon} {opts.title}`, height = 32, stroke = 3, align = Enum.TextXAlignment.Left, size = UDim2.new(0.6, 0, 1, 0), pos = UDim2.fromOffset(22, 0) })
	local info = Kit.label(header, { name = "Info", height = 20, align = Enum.TextXAlignment.Right, size = UDim2.new(0.4, 0, 1, 0), pos = UDim2.new(0.6, -80, 0, 0) })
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
		Sound.play("open")
	end
	function panel.close()
		if not panel.isOpen then
			return
		end
		panel.isOpen = false
		current = nil
		frame.Visible = false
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
		{ name = "Close", text = "X", color = C.red, height = 24, size = UDim2.fromOffset(46, 42), anchor = Vector2.new(1, 0.5), pos = UDim2.new(1, -12, 0.5, 0), onClick = panel.close }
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
	local camera = make("Camera", { FieldOfView = 30, CFrame = CFrame.lookAt(Vector3.new(-4.2, 3.1, -8.4), Vector3.new(0, 0.75, 0)) }, view)
	view.CurrentCamera = camera
	return view, model
end

-- A clickable pet tile. opts: size, order, equipped, power, onClick, hidden, chance
function Kit.petCard(parent, pet, opts)
	local rarity = Config.Rarities[Pets.Defs[pet.id].rarity]
	local card = make("TextButton", {
		Name = "PetCard",
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = rarity.color:Lerp(C.ink, if opts.hidden then 0.75 else 0.35),
		Size = opts.size or UDim2.fromOffset(104, 116),
		LayoutOrder = opts.order or 0,
	}, parent)
	Kit.corner(card, 14)
	Kit.stroke(card, if opts.equipped then 4 else 2, if opts.equipped then C.green else C.ink)
	Kit.petView(card, pet, { size = UDim2.new(1, 0, 1, -22), hidden = opts.hidden })
	Kit.label(card, { text = opts.text or "", height = 16, size = UDim2.new(1, -4, 0, 22), pos = UDim2.new(0, 2, 1, -25), z = 2 })
	local badges = ""
	if pet.v then
		badges ..= if pet.v == "Golden" then "⭐" else "🌈"
	end
	if pet.m then
		badges ..= Config.Mutations[pet.m].icon
	end
	if pet.lock then
		badges ..= "🔒"
	end
	if badges ~= "" then
		Kit.label(card, { text = badges, height = 17, stroke = 0, size = UDim2.new(1, -8, 0, 22), pos = UDim2.fromOffset(4, 3), align = Enum.TextXAlignment.Left, z = 3 })
	end
	if opts.equipped then
		Kit.label(card, { text = "✔", height = 20, color = C.green, size = UDim2.fromOffset(24, 22), pos = UDim2.new(1, -26, 0, 3), z = 3 })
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
	Kit.corner(box, 20)
	Kit.stroke(box, 5)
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
