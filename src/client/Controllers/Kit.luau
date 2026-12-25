-- UI toolkit: one look for every button, window, card and progress bar.
-- The look: toy-like windows with a thick moulded frame in the colour of their subject around a sheet of pale paper, glossy
-- candy buttons with a lip, and 3D icons with a dark outline. All of it is painted (see Art.luau and tools/art); where
-- Roblox doesn't allow such pictures, the same shapes are drawn plainly instead.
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
local Art = require(script.Parent.Art)
local Meshes = require(script.Parent.Meshes)
local Sound = require(script.Parent.Sound)

local Kit = {}
local rgb = Color3.fromRGB
Kit.Colors = {
	ink = rgb(26, 14, 54),
	panel = rgb(50, 40, 116),
	card = rgb(92, 78, 192), -- "a plain card", drawn as white paper
	cardDark = rgb(36, 28, 88), -- "a dip", drawn as a pale hollow
	white = rgb(255, 255, 255),
	soft = rgb(214, 210, 252),
	text = rgb(62, 42, 116), -- words on paper
	faded = rgb(116, 100, 164), -- small print on paper
	green = rgb(60, 214, 82),
	red = rgb(255, 66, 92),
	blue = rgb(40, 156, 255),
	gold = rgb(255, 182, 24),
	purple = rgb(168, 88, 255),
	pink = rgb(255, 92, 178),
	teal = rgb(20, 206, 200),
	grey = rgb(140, 134, 180),
	plum = rgb(112, 102, 196), -- buttons that don't ask for attention
}
local C = Kit.Colors
Kit.Title = Font.fromEnum(Enum.Font.FredokaOne)
Kit.Body = Font.new(Font.fromEnum(Enum.Font.Nunito).Family, Enum.FontWeight.ExtraBold)
local FAST = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local BOUNCE = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local SLIDE = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
-- A darker shade of a colour that stays colourful, for outlines, lips and backdrops.
local function deep(color, amount)
	return color:Lerp(C.ink, amount)
end
Kit.deep = deep
-- What something lies on decides the colour of its words: "paper", "color" (a painted card or button) or "dark" (the world).
-- It is written on the containers as the attribute Ground; Tone is the colour of the window.
local function lookUp(parent, name)
	local at = parent
	while at and at:IsA("GuiObject") do
		local value = at:GetAttribute(name)
		if value then
			return value
		end
		at = at.Parent
	end
	return nil
end
local function onPaper(parent)
	return lookUp(parent, "Ground") == "paper"
end
Kit.onPaper = onPaper
-- Plain cards take on a breath of the colour of the window they are in.
local function tinted(parent, color)
	if color ~= C.card and color ~= C.cardDark then
		return color
	end
	local tone = lookUp(parent, "Tone") or C.purple
	return if color == C.card then C.white:Lerp(tone, 0.03) else C.white:Lerp(tone, 0.14):Lerp(rgb(214, 208, 246), 0.3)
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

-- How far the painted pieces reach over the edge of what they cover (outline, lip and shadow), at double size.
local BLEED = {
	btn = { 12, 10, 12, 15 },
	btn_flat = { 12, 10, 12, 15 },
	hero = { 18, 15, 18, 23 },
	tile = { 15, 12, 15, 20 },
	win = { 18, 16, 18, 24 },
	paper = { 7, 7, 7, 7 },
	card = { 10, 8, 10, 16 },
	well = { 8, 8, 8, 8 },
	block = { 13, 11, 13, 17 },
	ring = { 13, 11, 13, 17 },
	pill = { 10, 8, 10, 12 },
	pill_rim = { 10, 8, 10, 12 },
	tube = { 9, 9, 9, 9 },
	fill = { 0, 0, 0, 0 },
	medallion = { 9, 9, 9, 9 },
	badge = { 10, 7, 10, 14 },
	ribbon = { 61, 11, 61, 31 },
	shadow = { 28, 24, 28, 32 },
}
for _, name in { "common", "uncommon", "rare", "epic", "legendary", "mythic", "secret", "divine", "exclusive" } do
	BLEED["tier_" .. name] = { 14, 12, 14, 20 }
end
-- The same shapes without pictures: radius, thickness and darkness of the outline, shade at the bottom, see-through
local PLAIN = {
	btn = { 14, 3, 0.8, rgb(200, 188, 224) },
	btn_flat = { 14, 3, 0.8, rgb(230, 226, 240) },
	hero = { 24, 4, 0.8, rgb(255, 170, 60) },
	tile = { 24, 3.4, 0.82, rgb(172, 146, 206) },
	win = { 30, 5, 0.86, rgb(180, 160, 214) },
	paper = { 20, 3, 0.4, rgb(238, 232, 250) },
	card = { 16, 2, 0.3, rgb(240, 236, 250) },
	well = { 16, 2, 0.3, rgb(255, 255, 255) },
	block = { 18, 2.6, 0.72, rgb(198, 188, 230) },
	pill = { 24, 2, 0.9, rgb(200, 190, 230), 0.25 },
	tube = { 24, 2.4, 0.9, rgb(200, 190, 230), 0.1 },
	fill = { 24, 0, 0, rgb(200, 180, 220) },
	medallion = { 30, 3, 0.8, rgb(180, 170, 210) },
	badge = { 40, 5, 0.8, rgb(190, 180, 214) },
	ribbon = { 12, 4, 0.8, rgb(200, 172, 226) },
}
-- Covers an object with a piece. opts: color, scale (of the rim), shine (true for the piece's own gloss), z, plain (radius
-- without pictures). Returns recolor(color) and the pictures. Whatever lies inside must have a ZIndex above opts.z (0).
local function skin(object, piece, opts)
	opts = opts or {}
	local color = opts.color or C.white
	if not Art.has(piece) then
		local look = PLAIN[piece] or PLAIN.block
		object.BackgroundColor3 = color
		object.BackgroundTransparency = look[5] or 0
		Kit.corner(object, opts.plain or look[1])
		local edge = if look[2] > 0 then Kit.stroke(object, look[2], deep(color, look[3])) else nil
		make("UIGradient", { Rotation = 90, Color = ColorSequence.new(C.white, look[4]) }, object)
		return function(new)
			object.BackgroundColor3 = new
			if edge then
				edge.Color = deep(new, look[3])
			end
		end
	end
	object.BackgroundTransparency = 1
	local scale = opts.scale or 0.5
	local over = BLEED[piece] or { 0, 0, 0, 0 }
	local place = {
		Position = UDim2.fromOffset(-over[1] * scale, -over[2] * scale),
		Size = UDim2.new(1, (over[1] + over[3]) * scale, 1, (over[2] + over[4]) * scale),
		ZIndex = opts.z or 0,
		ImageColor3 = color,
	}
	local base = Art.picture(object, piece, place, scale)
	base:SetAttribute("Skin", true)
	local shine
	if opts.shine then
		place.ImageColor3 = C.white
		shine = Art.picture(object, piece .. "_shine", place, scale)
		shine:SetAttribute("Skin", true)
	end
	return function(new)
		base.ImageColor3 = new
	end, base, shine
end
Kit.skin = skin

-- An icon: a painted picture, or a small 3D model from Icons.luau. opts: size, pos, anchor, rotation, z, order
function Kit.icon(parent, name, opts)
	local size = opts.size
	local side = math.max(size.X.Offset, size.Y.Offset)
	if side == 0 then -- as big as its holder
		side = parent.Size.Y.Offset * size.Y.Scale
	end
	local picture = Art.icon(name, side)
	if picture then
		return Art.picture(parent, picture, {
			Name = "Icon",
			ScaleType = Enum.ScaleType.Fit,
			Size = size,
			Position = opts.pos or UDim2.new(),
			AnchorPoint = opts.anchor or Vector2.zero,
			Rotation = opts.rotation or 0,
			ZIndex = opts.z or 2,
			LayoutOrder = opts.order or 0,
		})
	end
	local view = make("ViewportFrame", {
		Name = "Icon",
		BackgroundTransparency = 1,
		Size = size,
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
-- Swaps the picture of an icon; without pictures it is built anew. Returns the icon to use from now on.
function Kit.setIcon(icon, name, opts)
	local picture = Art.icon(name, math.max(opts.size.X.Offset, opts.size.Y.Offset))
	if picture and icon:IsA("ImageLabel") then
		Art.show(icon, picture)
		return icon
	end
	local parent = icon.Parent
	icon:Destroy()
	return Kit.icon(parent, name, opts)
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

-- Words on paper are dark and have no outline, unless they are in a colour of their own.
local function wording(parent, color, stroke, edge, height)
	color, stroke = color or C.white, stroke or 2.4
	if not onPaper(parent) then
		return color, stroke, edge or C.ink
	end
	local _, s, v = color:ToHSV()
	if s < 0.22 and v > 0.6 then
		return if color == C.white then C.text else C.faded, 0, C.ink
	elseif stroke == 0 or (height or 20) < 26 then -- small coloured words: a full, darker colour is easier to read than an outline
		if v < 0.6 then
			return color, 0, C.ink
		end
		local h = color:ToHSV()
		h = if h > 0.09 and h < 0.2 then h - 0.035 else h
		return Color3.fromHSV(h, math.clamp(s * 1.2 + 0.12, 0, 1), if h > 0.2 and h < 0.55 then v * 0.62 else v * 0.8), 0, C.ink
	end
	return color, math.max(stroke, 2), edge or deep(color, 0.72)
end
-- Changes the colour of a label that is already there.
function Kit.ink(label, color)
	local tint, stroke, edge = wording(label.Parent, color, nil, nil, label.TextSize)
	label.TextColor3 = tint
	local line = label:FindFirstChildOfClass("UIStroke")
	if line then
		line.Thickness, line.Color = stroke, edge
	elseif stroke > 0 and onPaper(label.Parent) then
		make("UIStroke", { Thickness = stroke, Color = edge }, label)
	end
end
-- opts: text, size, pos, anchor, font, color, height, align, wrap, stroke, edge, name, z
function Kit.label(parent, opts)
	local color, stroke, edge = wording(parent, opts.color, opts.stroke, opts.edge, opts.height)
	local label = make("TextLabel", {
		Name = opts.name or "Label",
		BackgroundTransparency = 1,
		Text = opts.text or "",
		Size = opts.size or UDim2.fromScale(1, 1),
		Position = opts.pos or UDim2.new(),
		AnchorPoint = opts.anchor or Vector2.zero,
		FontFace = opts.font or Kit.Title,
		TextColor3 = color,
		TextSize = opts.height or 20,
		TextXAlignment = opts.align or Enum.TextXAlignment.Center,
		TextYAlignment = opts.valign or Enum.TextYAlignment.Center,
		TextWrapped = opts.wrap or false,
		ZIndex = opts.z or 1,
		LayoutOrder = opts.order or 0,
	}, parent)
	if stroke > 0 then
		make("UIStroke", { Thickness = stroke, Color = edge }, label)
	end
	return label
end

-- A glossy button with a darker lip that presses down.
-- opts: text, color, size, pos, anchor, height, onClick, order, icon, glint, sound, piece ("btn" or "hero"), z
local LIP = 6
local SIGNS = { ["◀"] = "back", ["▶"] = "next", ["+"] = "plus", ["X"] = "close" } -- drawn instead of written
function Kit.button(parent, opts)
	local function shade(color)
		return if color == C.card or color == C.cardDark then C.plum else color
	end
	local color = shade(opts.color or C.green)
	local tall = if opts.size and opts.size.Y.Offset > 0 then opts.size.Y.Offset else 44
	local piece = opts.piece or "btn"
	local button = make("TextButton", {
		Name = opts.name or "Button",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = opts.size or UDim2.fromOffset(140, 44),
		Position = opts.pos or UDim2.new(),
		AnchorPoint = opts.anchor or Vector2.zero,
		LayoutOrder = opts.order or 0,
		ZIndex = opts.z or 1,
	}, parent)
	button:SetAttribute("Ground", "color")
	local face = make("Frame", { Name = "Face", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, button)
	local scaled = if piece == "hero" then tall / 170 else math.min(tall, 62) / 103
	local recolor, base, shine = skin(face, piece, { color = if piece == "hero" then C.white else color, scale = scaled, shine = piece == "btn", plain = math.clamp(math.floor(tall * 0.32), 10, 22) })
	if opts.glint then
		Kit.glint(face, math.clamp(math.floor(tall * 0.32), 10, 22))
	end
	local side = 0
	local icon = nil
	if opts.icon then
		side = math.clamp(tall - 8, 20, 48)
		icon = Kit.icon(button, opts.icon, { size = UDim2.fromOffset(side, side), anchor = Vector2.new(0, 0.5), pos = UDim2.new(0, 5, 0.5, -LIP / 2), z = 3 })
	end
	local label = Kit.label(button, {
		text = opts.text,
		edge = deep(color, 0.76),
		stroke = 2.6,
		size = UDim2.new(1, -10 - side, 1, -LIP),
		pos = UDim2.fromOffset(5 + side, 0),
		height = opts.height or 20,
		wrap = true,
		z = 3,
	})
	if Art.works and SIGNS[opts.text] then
		label.Visible = false
		local sign = tall * 0.5
		icon = Kit.icon(face, SIGNS[opts.text], { size = UDim2.fromOffset(sign, sign), anchor = Vector2.new(0.5, 0.5), pos = UDim2.new(0.5, 0, 0.5, -tall * 0.06), z = 3 })
	end
	local scale = make("UIScale", {}, button)
	local rest = label.Position
	local function to(value, offset)
		return function()
			Kit.tween(scale, { Scale = value }, FAST)
			Kit.tween(face, { Position = UDim2.fromOffset(0, offset) }, FAST)
			label.Position = rest + UDim2.fromOffset(0, offset)
		end
	end
	button.MouseEnter:Connect(function()
		Sound.play("hover")
		to(1.05, 0)()
	end)
	button.MouseLeave:Connect(to(1, 0))
	button.MouseButton1Down:Connect(to(0.95, 3))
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
			color = if newColor then shade(newColor) else color
			local now = if enabled == false then C.grey else color
			if piece == "btn" then
				recolor(now)
				if base then
					Art.show(base, if enabled == false then "btn_flat" else "btn", scaled)
					shine.Visible = enabled ~= false
				end
			end
			label.UIStroke.Color = deep(now, if enabled == false then 0.6 else 0.76)
		end,
	}
end

-- The red dot that says "something is waiting here". opts: pos, size, z
function Kit.dot(parent, opts)
	local size = opts.size or 28
	local dot = make("Frame", { Name = "Dot", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = opts.pos, Size = UDim2.fromOffset(size, size), ZIndex = opts.z or 5 }, parent)
	if Art.has("dot") then
		Art.picture(dot, "dot", { Size = UDim2.fromScale(1.12, 1.12), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52) })
	else
		dot.BackgroundColor3, dot.BackgroundTransparency = C.red, 0
		Kit.corner(dot, size // 2)
		Kit.stroke(dot, 2.4, C.white)
		dot:SetAttribute("Ground", "color")
		Kit.label(dot, { text = "!", height = 17, stroke = 0 })
	end
	return dot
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
	button:SetAttribute("Ground", "color")
	local scale = make("UIScale", {}, button)
	local plate = make("Frame", { Name = "Plate", BackgroundColor3 = color, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.fromOffset(side, side) }, button)
	skin(plate, "tile", { color = color, scale = side / 146, shine = true, plain = side * 0.34 })
	local big = if Art.works then 1.06 else 1.02
	local icon = Kit.icon(button, opts.icon, { size = UDim2.fromOffset(side * big, side * big), anchor = Vector2.new(0.5, 0.5), pos = UDim2.new(0.5, 0, 0, side * 0.4), z = 3 })
	Kit.label(button, {
		text = opts.text or opts.name,
		height = opts.height or 17,
		stroke = 3.2,
		edge = deep(color, 0.86),
		size = UDim2.new(1, 20, 0, 22),
		pos = UDim2.new(0, -10, 0, side - 13),
		z = 4,
	})
	local dot = Kit.dot(button, { pos = UDim2.new(0.5, side / 2 - 4, 0, 5) })
	dot.Visible = false
	local wiggle = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	button.MouseEnter:Connect(function()
		Sound.play("hover")
		Kit.tween(scale, { Scale = 1.08 }, FAST)
		Kit.tween(icon, { Rotation = -8, Size = UDim2.fromOffset(side * 1.2, side * 1.2) }, wiggle)
	end)
	button.MouseLeave:Connect(function()
		Kit.tween(scale, { Scale = 1 }, FAST)
		Kit.tween(icon, { Rotation = 0, Size = UDim2.fromOffset(side * big, side * big) }, wiggle)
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
		Size = opts.size,
		Position = opts.pos or UDim2.new(),
		AnchorPoint = opts.anchor or Vector2.zero,
		LayoutOrder = opts.order or 0,
		ZIndex = opts.z or 1,
	}, parent)
	back:SetAttribute("Ground", "color")
	local tall = if opts.size.Y.Offset > 0 then opts.size.Y.Offset else 26
	skin(back, "tube", { color = if Art.works then C.white else C.ink, scale = tall / 78, plain = tall // 2 })
	local room = if Art.works then math.max(2, tall * 0.07) else 3
	local tube = make("Frame", { Name = "Tube", BackgroundTransparency = 1, Position = UDim2.fromOffset(room, room), Size = UDim2.new(1, -room * 2, 1, -room * 2) }, back)
	local fill = make("Frame", { Name = "Fill", Size = UDim2.fromScale(0, 1) }, tube)
	local recolor = skin(fill, "fill", { color = opts.color or C.green, scale = (tall - room * 2) / 80, shine = true, plain = 9 })
	local label = Kit.label(back, { height = opts.height or 15, stroke = 2.6, z = 3 })
	local shown = nil
	return {
		frame = back,
		fill = fill,
		label = label,
		recolor = recolor,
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

-- A card: white paper (C.card), a pale hollow (C.cardDark) or a glossy block of any other colour.
-- Returns the card and recolor(color), which keeps its kind.
function Kit.card(parent, opts)
	local wanted = opts.color or C.card
	local kind = opts.piece or if wanted == C.card then "card" elseif wanted == C.cardDark then "well" else "block"
	local card = make(opts.class or "Frame", {
		Name = opts.name or "Card",
		Size = opts.size or UDim2.fromOffset(200, 100),
		Position = opts.pos or UDim2.new(),
		AnchorPoint = opts.anchor or Vector2.zero,
		LayoutOrder = opts.order or 0,
		ZIndex = opts.z or 1,
	}, parent)
	if opts.class then
		card.Text, card.AutoButtonColor = "", false
	end
	card:SetAttribute("Ground", if kind == "block" then "color" else "paper")
	local recolor = skin(card, kind, { color = tinted(parent, wanted), shine = kind == "block", scale = opts.scale })
	return card, function(color)
		recolor(tinted(parent, color))
	end
end

-- A sheet of dark glass over the world with a coloured rim, for everything that isn't a window.
-- Returns it, recolor(rim) and fade(transparency).
function Kit.glass(parent, opts)
	local sheet = make(opts.class or "Frame", {
		Name = opts.name or "Glass",
		Size = opts.size,
		Position = opts.pos or UDim2.new(),
		AnchorPoint = opts.anchor or Vector2.zero,
		LayoutOrder = opts.order or 0,
		ZIndex = opts.z or 1,
		Visible = opts.visible ~= false,
	}, parent)
	if opts.class then
		sheet.Text, sheet.AutoButtonColor = "", false
	end
	sheet:SetAttribute("Ground", "dark")
	local edge = opts.edge or C.soft
	local scale = opts.scale or 0.54
	local _, base = skin(sheet, "pill", { color = if Art.works then C.white else deep(edge, 0.8), scale = scale, plain = 20 })
	if base then
		local rims = {}
		skin(sheet, "pill_rim", { color = edge, scale = scale })
		for _, child in sheet:GetChildren() do
			if child:GetAttribute("Skin") and child ~= base then
				table.insert(rims, child)
			end
		end
		return sheet, function(color)
			rims[1].ImageColor3 = color
		end, function(amount)
			base.ImageTransparency, rims[1].ImageTransparency = amount, amount
		end
	end
	sheet.UIStroke.Color = edge
	return sheet, function(color)
		sheet.UIStroke.Color = color
		sheet.BackgroundColor3 = deep(color, 0.8)
	end, function(amount)
		sheet.BackgroundTransparency = math.max(0.2, amount)
	end
end

-- A round moulded coin to put an icon or a sign on. opts: color, size (a number), pos, anchor, z, name, icon, text
-- Returns it and recolor(color).
function Kit.coin(parent, opts)
	local size = opts.size or 28
	local coin = make("Frame", {
		Name = opts.name or "Coin",
		AnchorPoint = opts.anchor or Vector2.zero,
		Position = opts.pos or UDim2.new(),
		Size = UDim2.fromOffset(size, size),
		ZIndex = opts.z or 2,
	}, parent)
	coin:SetAttribute("Ground", "color")
	local recolor = skin(coin, "medallion", { color = opts.color, scale = size / 78, plain = size // 2 })
	if opts.icon then
		local side = size * (opts.fill or 0.76)
		Kit.icon(coin, opts.icon, { size = UDim2.fromOffset(side, side), anchor = Vector2.new(0.5, 0.5), pos = UDim2.fromScale(0.5, 0.5) })
	elseif opts.text then
		Kit.label(coin, { text = opts.text, height = size * 0.6, stroke = 2 })
	end
	return coin, recolor
end

-- A small tilted flag with a word: "NEW!", "WORN". opts: text, color, size, pos, anchor, rotation, height, z, name
function Kit.flag(parent, opts)
	local flag = make("Frame", {
		Name = opts.name or "Flag",
		AnchorPoint = opts.anchor or Vector2.zero,
		Position = opts.pos or UDim2.new(),
		Size = opts.size or UDim2.fromOffset(58, 24),
		Rotation = opts.rotation or 0,
		ZIndex = opts.z or 4,
	}, parent)
	flag:SetAttribute("Ground", "color")
	skin(flag, "btn", { color = opts.color, scale = flag.Size.Y.Offset / 103, shine = true, plain = 10 })
	Kit.label(flag, { text = opts.text, height = opts.height or 14, edge = deep(opts.color, 0.78), stroke = 2.4, size = UDim2.new(1, 0, 1, -flag.Size.Y.Offset * 0.12), z = 2 })
	return flag
end

-- A box that shows something off: a board, a rod, a style. Returns the box; what is inside is not cut off.
function Kit.stand(parent, opts)
	local box = make("Frame", { Name = "Swatch", Size = opts.size, Position = opts.pos or UDim2.new(), AnchorPoint = opts.anchor or Vector2.zero, ZIndex = opts.z or 1 }, parent)
	box:SetAttribute("Ground", "color")
	local recolor = skin(box, "block", { color = opts.color, shine = true, scale = opts.scale or 0.46, plain = 14 })
	if Art.has("glow") then
		Art.picture(box, "glow", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.9, 0.96), ImageTransparency = 0.35 })
	end
	return box, recolor
end
-- A box to type into. opts: size, pos, hint, height. Returns the TextBox.
function Kit.field(parent, opts)
	local back = Kit.card(parent, { name = "Field", color = C.cardDark, size = opts.size, pos = opts.pos })
	return make("TextBox", {
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = opts.hint,
		TextColor3 = C.text,
		PlaceholderColor3 = C.faded,
		FontFace = Kit.Title,
		TextSize = opts.height or 22,
		ClearTextOnFocus = false,
		Size = UDim2.new(1, -24, 1, 0),
		Position = UDim2.fromOffset(12, 0),
	}, back)
end

-- A soft round light. opts: pos, size, z. Returns set(color, transparency).
function Kit.light(parent, opts)
	local place = { Name = "Light", AnchorPoint = Vector2.new(0.5, 0.5), Position = opts.pos, Size = opts.size, ZIndex = opts.z or 1 }
	if Art.has("glow") then
		place.Size = UDim2.new(opts.size.X.Scale * 1.4, opts.size.X.Offset * 1.4, opts.size.Y.Scale * 1.4, opts.size.Y.Offset * 1.4)
		local picture = Art.picture(parent, "glow", place)
		return function(color, faint)
			picture.ImageColor3, picture.ImageTransparency = color, faint
		end
	end
	local disc = make("Frame", place, parent)
	Kit.corner(disc, 400)
	return function(color, faint)
		disc.BackgroundColor3, disc.BackgroundTransparency = color, 0.5 + faint * 0.5
	end
end
-- A soft light with a few sparkles behind something worth looking at.
function Kit.spotlight(parent, pos, size, color)
	if not Art.has("glow") then
		return
	end
	Art.picture(parent, "glow", { AnchorPoint = Vector2.new(0.5, 0.5), Position = pos, Size = UDim2.fromOffset(size, size), ImageColor3 = color or C.white, ImageTransparency = 0.25 })
	for i = 1, 6 do
		local angle = i * 2.4
		local far = size * (0.2 + i % 3 * 0.08)
		local side = size * (0.06 + i % 4 * 0.022)
		Art.picture(parent, "spark", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = pos + UDim2.fromOffset(math.cos(angle) * far, math.sin(angle) * far * 0.85),
			Size = UDim2.fromOffset(side, side),
			ImageTransparency = 0.1 + i % 3 * 0.15,
		})
	end
end
-- A paler version of a colour, for cards with dark words.
function Kit.pastel(color, amount)
	return C.white:Lerp(color, amount or 0.3)
end

-- A small dark pill with an icon and a short text. Returns the pill, its label, set(text), which also fits the width, and
-- edge(color) for its rim.
function Kit.chip(parent, opts)
	local tall = opts.tall or 34
	local pill = make(opts.class or "Frame", {
		Name = opts.name or "Chip",
		AnchorPoint = opts.anchor or Vector2.zero,
		Position = opts.pos or UDim2.new(),
		Size = UDim2.fromOffset(opts.width or 120, tall),
		LayoutOrder = opts.order or 0,
		ZIndex = opts.z or 1,
	}, parent)
	if opts.class then
		pill.Text, pill.AutoButtonColor = "", false
	end
	pill:SetAttribute("Ground", "dark")
	skin(pill, "pill", { color = if Art.works then C.white else opts.color or C.ink, scale = tall / 76, plain = tall // 2 })
	local rimmed = nil
	local function edge(color) -- a coloured rim; nil takes it away
		if not Art.has("pill_rim") then
			pill.UIStroke.Color = color or C.ink
			return
		end
		if color and not rimmed then
			local s = tall / 76
			rimmed = Art.picture(pill, "pill_rim", { Size = UDim2.new(1, 20 * s, 1, 20 * s), Position = UDim2.fromOffset(-10 * s, -8 * s), ZIndex = 0 }, s)
			rimmed:SetAttribute("Skin", true)
		end
		if rimmed then
			rimmed.Visible = color ~= nil
			rimmed.ImageColor3 = color or C.white
		end
	end
	if opts.edge then
		edge(opts.edge)
	end
	local left = 14
	if opts.icon then
		local size = tall + 10
		Kit.icon(pill, opts.icon, { size = UDim2.fromOffset(size, size), anchor = Vector2.new(0, 0.5), pos = UDim2.new(0, -8, 0.5, 0), z = 2 })
		left = tall + 8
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
	return pill, label, set, edge
end

-- An on/off switch with a sliding knob. Returns the switch and set(on).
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
	button:SetAttribute("Ground", "color")
	button.Activated:Connect(function()
		Sound.play("click")
		opts.onClick()
	end)
	if Art.has("switch_on") then
		button.BackgroundTransparency = 1
		local picture =
			Art.picture(button, "switch_off", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(1.06, 1.14), ScaleType = Enum.ScaleType.Fit })
		local scale = make("UIScale", {}, picture)
		local was = nil
		return button,
			function(on)
				Art.show(picture, if on then "switch_on" else "switch_off")
				if was ~= nil and was ~= on then
					scale.Scale = 0.86
					Kit.tween(scale, { Scale = 1 })
				end
				was = on
			end
	end
	Kit.corner(button, 19)
	local edge = Kit.stroke(button, 3, C.ink)
	shade(button, rgb(208, 196, 228))
	local word = Kit.label(button, { height = 14, size = UDim2.new(1, -40, 1, 0), z = 2 })
	local knob =
		make("Frame", { Name = "Knob", BackgroundColor3 = C.white, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 4, 0.5, 0), Size = UDim2.fromOffset(30, 30), ZIndex = 2 }, button)
	Kit.corner(knob, 15)
	Kit.stroke(knob, 2, C.ink)
	shade(knob, rgb(200, 196, 222))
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
		ScrollBarThickness = 8,
		ScrollBarImageColor3 = if onPaper(parent) then deep(lookUp(parent, "Tone") or C.purple, 0.3) else C.white,
		ScrollBarImageTransparency = 0.35,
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
		if child:IsA("GuiObject") and not child:GetAttribute("Skin") then
			child:Destroy()
		end
	end
end

-- Windows: only one is open at a time. The world dims and blurs behind it and the buttons around it step aside.
local panelRoot, dim
local current
local blur
local watchers = {}
Kit.spots = {} -- buttons the coach can point at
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
-- The frame of a window or dialog: a thick rim in the given colour around a sheet of paper.
-- top: how much of the rim shows above the paper; a window with a title needs more.
function Kit.window(parent, tone, props, top)
	props.BackgroundColor3 = tone
	local frame = make("Frame", props, parent)
	frame:SetAttribute("Tone", tone)
	frame:SetAttribute("Ground", "paper")
	skin(frame, "win", { color = tone, shine = true, scale = if top then 0.5 else 0.42 })
	local rim = if top then 11 else 10
	top = top or rim
	local paper = make("Frame", { Name = "Paper", Position = UDim2.fromOffset(rim, top), Size = UDim2.new(1, -rim * 2, 1, -rim - top), ZIndex = 0 }, frame)
	skin(paper, "paper", { color = C.white:Lerp(tone, 0.1):Lerp(rgb(240, 236, 255), 0.25), scale = 0.44 })
	if Art.has("pattern") then -- little paws, stars and clovers, barely there
		local sheet = make("Frame", { Name = "Pattern", BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(5, 5), Size = UDim2.new(1, -10, 1, -10), ZIndex = 0 }, paper)
		Kit.corner(sheet, 14)
		Art.picture(sheet, "pattern", { ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(220, 220), Size = UDim2.fromScale(1, 1), ImageColor3 = tone, ImageTransparency = 0.93 })
		if top > 30 then
			local band =
				make("Frame", { Name = "Band", BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 0, top - 4), ZIndex = 0 }, frame)
			Art.picture(
				band,
				"pattern",
				{ ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(180, 180), Size = UDim2.new(1, 0, 0, 180), Position = UDim2.fromOffset(0, -20), ImageTransparency = 0.87 }
			)
		end
	end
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
	local size = (opts.size or UDim2.fromOffset(880, 560)) + UDim2.fromOffset(14, 8)
	local rest = UDim2.fromScale(0.5, 0.515)
	local frame = Kit.window(panelRoot, tone, { Name = name, Visible = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = rest, Size = size, Active = true }, 62)
	local scale = make("UIScale", { Scale = 0.8 }, frame)
	-- on the wide upper rim: a big icon that sticks out, the title, numbers of interest and the close button
	local header = make("Frame", { Name = "Header", BackgroundTransparency = 1, Size = UDim2.new(1, -12, 0, 56), Position = UDim2.fromOffset(6, 5), ZIndex = 3 }, frame)
	header:SetAttribute("Ground", "color")
	Kit.icon(header, opts.icon, { size = UDim2.fromOffset(98, 98), anchor = Vector2.new(0.5, 0.5), pos = UDim2.fromOffset(34, 18), rotation = -8, z = 4 })
	local title = Kit.label(header, {
		name = "Title",
		text = opts.title,
		height = 38,
		stroke = 4.5,
		edge = deep(tone, 0.82),
		align = Enum.TextXAlignment.Left,
		size = UDim2.new(0.6, -92, 1, 0),
		pos = UDim2.fromOffset(92, -1),
		z = 3,
	})
	local plate = make("Frame", {
		Name = "Plate",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -56, 0.5, -1),
		Size = UDim2.fromOffset(10, 36),
		Visible = false,
	}, header)
	plate:SetAttribute("Ground", "dark")
	skin(plate, "pill", { color = if Art.works then C.white else C.ink, scale = 36 / 76, plain = 18 })
	local info = Kit.label(plate, { name = "Info", height = 18, z = 3 })
	info:GetPropertyChangedSignal("Text"):Connect(function()
		plate.Visible = info.Text ~= ""
		plate.Size = UDim2.fromOffset(34 + (utf8.len(info.Text) or 0) * 10.6, 36)
	end)
	local body = make("Frame", { Name = "Body", BackgroundTransparency = 1, Position = UDim2.fromOffset(23, 74), Size = UDim2.new(1, -46, 1, -94) }, frame)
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
		size = UDim2.fromOffset(60, 60),
		anchor = Vector2.new(1, 0),
		pos = UDim2.new(1, 24, 0, -22),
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
	if Art.has("rays") then
		Art.picture(fan, "rays", { Size = UDim2.fromScale(1, 1), ImageColor3 = color:Lerp(C.white, 0.3), ImageTransparency = opts.fade or 0.35 })
		Art.picture(
			fan,
			"glow",
			{ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.75, 0.75), ImageColor3 = color:Lerp(C.white, 0.5), ImageTransparency = 0.4 }
		)
		Kit.tween(fan, { Rotation = 180 }, TweenInfo.new(16, Enum.EasingStyle.Linear))
		return fan
	end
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
-- Sparkles flying out of the middle.
function Kit.burst(parent, color, count, reach, pos)
	for i = 1, count do
		local angle, size = i / count * math.pi * 2 + math.random() * 0.5, math.random(8, 18)
		local look = { AnchorPoint = Vector2.new(0.5, 0.5), Position = pos or UDim2.fromScale(0.5, 0.42), Size = UDim2.fromOffset(size, size), Rotation = math.random(0, 90), ZIndex = 6 }
		local tone = if i % 3 == 0 then C.white else color
		local bit, fade
		if Art.has("spark") then
			look.Size = UDim2.fromOffset(size * 2.4, size * 2.4)
			look.ImageColor3 = tone:Lerp(C.white, 0.35)
			bit, fade = Art.picture(parent, if i % 4 == 0 then "i/star@small" else "spark", look), "ImageTransparency"
		else
			look.Name, look.BackgroundColor3 = "Bit", tone
			bit, fade = make("Frame", look, parent), "BackgroundTransparency"
			Kit.corner(bit, 4)
		end
		local far = reach * (0.6 + math.random() * 0.4)
		Kit.tween(
			bit,
			{ Position = bit.Position + UDim2.fromOffset(math.cos(angle) * far, math.sin(angle) * far), [fade] = 1, Rotation = bit.Rotation + 200, Size = UDim2.fromOffset(2, 2) },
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
			tab.set(tab.label.Text, true, if i == world then tones[i] else tones[i]:Lerp(rgb(160, 150, 200), 0.55))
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
	card:SetAttribute("Ground", "color")
	local piece = "tier_" .. string.lower(Pets.Defs[pet.id].rarity)
	local painted = Art.has(piece)
	local chosen = if opts.equipped then C.green elseif opts.selected then C.white else nil
	if painted then -- every tier has a frame of its own, the rarer the richer
		local size = card.Size
		local fine = if size.X.Offset > 0 and math.min(size.X.Offset, size.Y.Offset) < 100 then 0.4 else opts.fine or 0.5
		skin(card, piece, { color = if opts.hidden then rgb(112, 104, 150) else C.white, scale = fine })
		if chosen then
			skin(make("Frame", { Name = "Chosen", Size = UDim2.fromScale(1, 1), ZIndex = 0 }, card), "ring", { color = chosen })
		end
	else
		Kit.corner(card, 18)
		Kit.stroke(card, if chosen then 4 else 2.8, chosen or deep(tone, 0.76))
		make("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 255, 255), rgb(108, 88, 160)) }, card)
		rim(card, 18, 3, tone:Lerp(C.white, 0.6), if opts.hidden then 0.8 else 0.35)
	end
	local big = opts.name ~= nil -- roomy cards also show the pet's name
	local lift = if opts.sub then 18 else 0
	if not opts.hidden and not painted then -- the pet stands in a soft spotlight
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
	if rarity.order >= 8 and not opts.hidden and not painted then
		Kit.rainbow(card.UIStroke)
		card.UIStroke.Color = C.white
		card.UIStroke.Thickness = 4
	end
	Kit.petView(card, pet, { size = UDim2.new(1, 0, 1, if big then -66 - lift else -14), pos = UDim2.fromOffset(0, if big then 20 else -2), hidden = opts.hidden, z = 2 })
	local strip = make("Frame", {
		Name = "Strip",
		BackgroundColor3 = deep(tone, 0.84),
		BackgroundTransparency = 0.26,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, if painted then -8 else -5),
		Size = UDim2.new(1, if painted then -18 else -10, 0, if big then 44 + lift else 22),
		ZIndex = 2,
	}, card)
	Kit.corner(strip, if big then 13 else 11)
	local edge = deep(tone, 0.8)
	if big then
		Kit.label(card, { name = "PetName", text = opts.name, height = 16, edge = edge, size = UDim2.new(1, -12, 0, 20), pos = UDim2.new(0, 6, 1, -50 - lift), z = 3 })
	end
	Kit.label(card, {
		text = opts.text or "",
		height = if big then 18 else 16,
		edge = edge,
		color = if big then rgb(255, 240, 190) else nil,
		size = UDim2.new(1, -4, 0, 22),
		pos = UDim2.new(0, 2, 1, -30 - lift),
		z = 3,
	})
	if opts.sub then
		Kit.label(card, { name = "Sub", text = opts.sub, height = 13, font = Kit.Body, color = C.soft, stroke = 1.5, size = UDim2.new(1, -4, 0, 16), pos = UDim2.new(0, 2, 1, -28), z = 3 })
	end
	if opts.tag then
		Kit.label(card, { text = opts.tag, height = if big then 17 else 13, edge = edge, color = tone:Lerp(C.white, 0.7), size = UDim2.new(1, 0, 0, 18), pos = UDim2.fromOffset(0, 5), z = 3 })
	end
	local x = 3
	local function badge(color, icon)
		local dot = make("Frame", { Name = "Badge", BackgroundColor3 = color, Size = UDim2.fromOffset(24, 24), Position = UDim2.fromOffset(x, 3), ZIndex = 4 }, card)
		skin(dot, "medallion", { color = color, scale = 24 / 78, plain = 12 })
		Kit.icon(dot, icon, { size = UDim2.fromOffset(21, 21), anchor = Vector2.new(0.5, 0.5), pos = UDim2.fromScale(0.5, 0.5) })
		x += 24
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
		skin(dot, "medallion", { color = trait.color, scale = 28 / 78, plain = 14 })
		Kit.icon(dot, trait.icon, { size = UDim2.fromOffset(25, 25), anchor = Vector2.new(0.5, 0.5), pos = UDim2.fromScale(0.5, 0.5), z = 5 })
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
		skin(tick, "medallion", { color = C.green, scale = 24 / 78, plain = 12 })
		if Art.works then
			Kit.icon(tick, "check", { size = UDim2.fromOffset(18, 18), anchor = Vector2.new(0.5, 0.5), pos = UDim2.fromScale(0.5, 0.5) })
		else
			Kit.label(tick, { text = "✓", height = 17 })
		end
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
	local box = Kit.window(cover, C.purple, { Name = "Box", Active = true, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(500, 240) })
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
