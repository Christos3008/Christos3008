-- Generates assets/Map.rbxm: `lune run tools/bake-map`. The result can also be edited by hand in Studio.
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local Loader = require("./loader")
local load = Loader.shared()
local Config = load("Config")
local Pets = load("Pets")
local Instance, CFrame, Vector3, Color3, Enum, UDim2, UDim = roblox.Instance, roblox.CFrame, roblox.Vector3, roblox.Color3, roblox.Enum, roblox.UDim2, roblox.UDim
local v, rgb = Vector3.new, Color3.fromRGB
local M = Enum.Material
local UP = CFrame.Angles(0, 0, math.pi / 2)

-- small deterministic random so every bake is identical
local seed = 20261
local function rand(a, b)
	seed = (seed * 16807) % 2147483647
	return a + (b - a) * (seed / 2147483647)
end

local map = Instance.new("Model")
map.Name = "Map"
local function group(name, parent)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end
local function part(parent, shape, size, cf, color, material, props)
	local p = if shape == "Wedge" then Instance.new("WedgePart") else Instance.new("Part")
	if shape ~= "Wedge" then
		p.Shape = Enum.PartType[shape]
	end
	p.Size, p.CFrame, p.Color, p.Material = size, cf, color, material or M.SmoothPlastic
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Anchored = true
	for key, value in props or {} do
		p[key] = value
	end
	p.Parent = parent
	return p
end
local GHOST = { CanCollide = false, CanTouch = false, CastShadow = false }
local function disc(parent, center, radius, top, height, color, material, props)
	return part(parent, "Cylinder", v(height, radius * 2, radius * 2), CFrame.new(center.X, top - height / 2, center.Z) * UP, color, material, props)
end
local function island(parent, center, radius, color, material, rock)
	disc(parent, center, radius, 0, 4, color, material, { Name = "Ground" })
	disc(parent, center, radius + 1.5, -1.2, 5, color:Lerp(Color3.new(), 0.18), material)
	local y, r = -5, radius * 0.96
	for i = 1, 6 do
		local h = 6 + i * 3
		disc(parent, center + v(rand(-3, 3), 0, rand(-3, 3)), r, y, h, rock:Lerp(Color3.new(), i * 0.06), M.Slate, { CanCollide = false })
		y -= h - 1
		r *= 0.74
	end
end
local function text(parent, props)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextScaled = true
	label.FontFace = roblox.Font.fromEnum(Enum.Font.FredokaOne)
	for key, value in props do
		label[key] = value
	end
	label.Parent = parent
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Color = rgb(30, 24, 50)
	stroke.Parent = label
	return label
end
local function surface(p, face)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Gui"
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 30
	gui.LightInfluence = 0
	gui.Parent = p
	return gui
end
local function billboard(p, size, offset, distance)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Gui"
	gui.Size = UDim2.fromScale(size.X, size.Y)
	gui.StudsOffsetWorldSpace = offset
	gui.MaxDistance = distance
	gui.LightInfluence = 0
	gui.Parent = p
	return gui
end

-- decorations ---------------------------------------------------------------
local D = {}
function D.tree(g, at, s, a, b)
	part(g, "Cylinder", v(7, 1.8, 1.8) * s, at * CFrame.new(0, 3.5 * s, 0) * UP, rgb(122, 84, 58), M.Wood)
	for _, o in { { 0, 8.5, 0, 7.5 }, { 2.4, 7.2, 1, 5 }, { -2.2, 7.4, -1, 5.2 }, { 0.3, 11.2, 0.4, 5 } } do
		part(g, "Ball", Vector3.one * o[4] * s, at * CFrame.new(o[1] * s, o[2] * s, o[3] * s), if o[4] == 5 then b else a, M.Grass, { CanCollide = false })
	end
end
function D.palm(g, at, s)
	local cf = at
	for i = 1, 5 do
		cf = cf * CFrame.Angles(0, 0, -0.07) * CFrame.new(0, 2.3 * s, 0)
		part(g, "Cylinder", v(2.6, 1.5 - i * 0.1, 1.5 - i * 0.1) * s, cf * UP, rgb(170, 125, 80), M.Wood)
	end
	for i = 1, 7 do
		local leaf = cf * CFrame.Angles(0, i * math.pi * 2 / 7, 0) * CFrame.Angles(0.35, 0, 0)
		part(g, "Block", v(1.5, 0.25, 6) * s, leaf * CFrame.new(0, 0.6 * s, -3 * s) * CFrame.Angles(-0.7, 0, 0), rgb(80, 185, 95), M.Grass, GHOST)
	end
end
function D.pine(g, at, s)
	part(g, "Cylinder", v(4, 1.6, 1.6) * s, at * CFrame.new(0, 2 * s, 0) * UP, rgb(104, 78, 64), M.Wood)
	for i = 0, 3 do
		local w = (8.5 - i * 2) * s
		part(g, "Cylinder", v(2.2 * s, w, w), at * CFrame.new(0, (4.5 + i * 2.3) * s, 0) * UP, rgb(64, 128, 112), M.Grass, { CanCollide = false })
		part(g, "Cylinder", v(0.5 * s, w * 0.92, w * 0.92), at * CFrame.new(0, (5.7 + i * 2.3) * s, 0) * UP, rgb(245, 250, 255), M.Snow, { CanCollide = false })
	end
end
function D.mushroom(g, at, s, a)
	part(g, "Cylinder", v(7, 2, 2) * s, at * CFrame.new(0, 3.5 * s, 0) * UP, rgb(232, 226, 200))
	part(g, "Cylinder", v(1.4, 9, 9) * s, at * CFrame.new(0, 7.3 * s, 0) * UP, a:Lerp(rgb(60, 60, 80), 0.25))
	part(g, "Cylinder", v(1.4, 6.4, 6.4) * s, at * CFrame.new(0, 8.5 * s, 0) * UP, a:Lerp(rgb(60, 60, 80), 0.1))
	part(g, "Cylinder", v(0.3, 7.6, 7.6) * s, at * CFrame.new(0, 6.5 * s, 0) * UP, a, M.Neon, GHOST)
end
function D.spire(g, at, s, a, b)
	for i, o in { { 0, 0, 12, 0 }, { 2.2, 0.8, 8, 0.3 }, { -2, -0.8, 7, -0.35 }, { 0.4, 2.2, 5, 0.1 } } do
		part(
			g,
			"Block",
			v(2.2, o[3], 2.2) * s,
			at * CFrame.new(o[1] * s, o[3] * 0.42 * s, o[2] * s) * CFrame.Angles(0.05, i, -o[4]),
			if i % 2 == 1 then a else b,
			if i % 2 == 1 then M.Glass else M.Neon,
			{ Transparency = if i % 2 == 1 then 0.15 else 0 }
		)
	end
end
function D.pillar(g, at, s, a, b)
	local h = rand(8, 15) * s
	part(g, "Block", v(4.4, 1.2, 4.4) * s, at * CFrame.new(0, 0.6 * s, 0), b, M.Sandstone)
	part(g, "Cylinder", v(h, 2.8 * s, 2.8 * s), at * CFrame.new(0, h / 2, 0) * UP, b:Lerp(rgb(255, 240, 210), 0.3), M.Sandstone)
	part(g, "Block", v(4, 1.2, 4) * s, at * CFrame.new(0, h, 0), b, M.Sandstone)
	part(g, "Ball", Vector3.one * 2 * s, at * CFrame.new(0, h + 1.9 * s, 0), a, M.Neon, GHOST)
end
function D.cactus(g, at, s)
	local green = rgb(96, 150, 84)
	part(g, "Cylinder", v(8, 2, 2) * s, at * CFrame.new(0, 4 * s, 0) * UP, green)
	for _, side in { -1, 1 } do
		part(g, "Cylinder", v(2.4, 1.2, 1.2) * s, at * CFrame.new(side * 1.7 * s, (4 + side * 0.6) * s, 0), green)
		part(g, "Cylinder", v(3, 1.2, 1.2) * s, at * CFrame.new(side * 2.6 * s, (5.2 + side * 0.6) * s, 0) * UP, green)
	end
	part(g, "Ball", Vector3.one * 1.3 * s, at * CFrame.new(0, 8.3 * s, 0), rgb(255, 120, 160))
end
function D.lava(g, at, s, a)
	part(g, "Block", v(6, rand(6, 13), 5) * s, at * CFrame.new(0, 3.5 * s, 0) * CFrame.Angles(0.12, 0.4, 0.15), rgb(58, 48, 54), M.Basalt)
	part(g, "Block", v(4, rand(4, 7), 4) * s, at * CFrame.new(3 * s, 2 * s, 1.4 * s) * CFrame.Angles(-0.1, 1, -0.2), rgb(74, 60, 66), M.Basalt)
	disc(g, at.Position + v(-1, 0, -5) * s, 2.8 * s, 0.25, 0.4, a, M.Neon, GHOST)
end
function D.star(g, at, s, a, b)
	part(g, "Cylinder", v(9, 1.4, 1.4) * s, at * CFrame.new(0, 4.5 * s, 0) * UP, b, M.Marble)
	for i = 0, 1 do
		part(g, "Block", Vector3.one * 2.8 * s, at * CFrame.new(0, 11 * s, 0) * CFrame.Angles(0.78 * i, 0.78 * i, 0.6), a, M.Neon, GHOST)
	end
	for i = 0, 9 do
		local t = i / 10 * math.pi * 2
		part(g, "Block", v(1.9, 0.3, 0.3) * s, at * CFrame.new(math.cos(t) * 2.9 * s, 11 * s, math.sin(t) * 2.9 * s) * CFrame.Angles(0, math.pi / 2 - t, 0), b, M.Metal, GHOST)
	end
end
function D.coral(g, at, s, a)
	for i = 0, 4 do
		local turn = at * CFrame.Angles(0, i * 1.3, 0) * CFrame.Angles(0, 0, 0.18 + i * 0.08)
		part(g, "Cylinder", v(4 + i, 1.1, 1.1) * s, turn * CFrame.new(0, (2 + i / 2) * s, 0) * UP, if i % 2 == 0 then a else rgb(255, 180, 110))
		part(g, "Ball", Vector3.one * 1.7 * s, turn * CFrame.new(0, (4 + i) * s, 0), if i % 2 == 0 then a else rgb(255, 180, 110))
	end
end
function D.rock(g, at, s, _, _, rock)
	part(g, "Block", v(4, 3, 3.4) * s, at * CFrame.new(0, 1, 0) * CFrame.Angles(0.3, 0.5, 0.2), rock, M.Slate)
	part(g, "Block", v(2.4, 2, 2.2) * s, at * CFrame.new(2.4 * s, 0.6, 0.8) * CFrame.Angles(0.1, 1.2, 0.4), rock:Lerp(Color3.new(1, 1, 1), 0.12), M.Slate)
end
function D.tuft(g, at, s, a)
	for i = 0, 2 do
		part(g, "Block", v(0.3, 1.6, 0.5) * s, at * CFrame.new(i * 0.5 - 0.5, 0.7 * s, i % 2 * 0.4) * CFrame.Angles(0, i, (i - 1) * 0.35), a, M.Grass, GHOST)
	end
end
local THEMES = {
	{ "tree", "tree", "tree", "rock" },
	{ "palm", "palm", "coral", "rock" },
	{ "cactus", "pillar", "cactus", "rock" },
	{ "pine", "pine", "spire", "rock" },
	{ "lava", "lava", "spire", "rock" },
	{ "mushroom", "mushroom", "tree", "rock" },
	{ "spire", "spire", "pillar", "rock" },
	{ "star", "star", "spire", "pillar" },
}

local function bridge(parent, from, to, width, color)
	local mid, length = (from + to) / 2, (to - from).Magnitude
	local cf = CFrame.lookAt(mid, to)
	part(parent, "Block", v(width, 1.6, length), cf * CFrame.new(0, -0.8, 0), color, M.WoodPlanks)
	for _, side in { -1, 1 } do
		part(parent, "Block", v(0.6, 0.6, length), cf * CFrame.new(side * (width / 2 - 0.4), 3, 0), rgb(240, 225, 190), M.Wood)
		local posts = math.max(1, math.floor(length / 10))
		for i = 0, posts do
			part(parent, "Block", v(1, 3.8, 1), cf * CFrame.new(side * (width / 2 - 0.4), 1.6, -length / 2 + i * length / posts), rgb(120, 84, 60), M.Wood)
		end
	end
end

-- hub -------------------------------------------------------------------------
local hub = group("Hub", map)
local STONE = rgb(206, 200, 220)
island(hub, Vector3.zero, Config.HUB_RADIUS, rgb(112, 200, 104), M.Grass, rgb(124, 104, 92))
disc(hub, Vector3.zero, 62, 0.25, 0.6, STONE, M.Cobblestone)
disc(hub, Vector3.zero, 58, 0.35, 0.6, rgb(226, 220, 238), M.SmoothPlastic)
part(hub, "Block", v(18, 0.5, 76), CFrame.new(0, 0, 94), STONE, M.Cobblestone)
disc(hub, Vector3.zero, 13, 1.4, 1.6, rgb(150, 140, 190), M.Marble)
disc(hub, Vector3.zero, 11, 1.6, 0.6, rgb(110, 210, 255), M.Neon, GHOST)
disc(hub, Vector3.zero, 4, 6, 6, rgb(176, 166, 214), M.Marble)
for i = 0, 2 do
	part(hub, "Block", Vector3.one * 6.5, CFrame.new(0, 12, 0) * CFrame.Angles(i * 0.6, i * 0.9, i * 0.5), rgb(255, 224, 110), M.Neon, { Name = "HubStar", CanCollide = false })
end
local titleAnchor = part(hub, "Block", v(1, 1, 1), CFrame.new(0, 21, 0), rgb(255, 255, 255), nil, { Transparency = 1, CanCollide = false, Name = "Title" })
text(billboard(titleAnchor, v(34, 8, 0), Vector3.zero, 400), { Name = "Label", Size = UDim2.fromScale(1, 1), Text = "⭐ STARFALL ISLES ⭐", TextColor3 = rgb(255, 232, 130) })

local spawn = Instance.new("SpawnLocation")
spawn.Size, spawn.CFrame = v(14, 0.6, 14), CFrame.new(Config.SPAWN_POS.X, 0.5, Config.SPAWN_POS.Z) * CFrame.Angles(0, math.pi, 0)
spawn.Anchored, spawn.Neutral, spawn.Duration = true, true, 0
spawn.Color, spawn.Material = rgb(150, 230, 255), M.Neon
spawn.Transparency = 0.35
spawn.TopSurface = Enum.SurfaceType.Smooth
spawn.Parent = hub

local arena = Config.METEOR_POS
disc(hub, arena, 30, 0.55, 0.8, rgb(84, 74, 108), M.Slate)
disc(hub, arena, 27, 0.65, 0.8, rgb(66, 58, 88), M.Slate)
for i = 0, 11 do
	local t = i / 12 * math.pi * 2
	local at = arena + v(math.cos(t) * 28.5, 0, math.sin(t) * 28.5)
	part(hub, "Block", v(3, 5 + i % 2 * 3, 3), CFrame.new(at) * CFrame.new(0, 2, 0) * CFrame.Angles(0, -t, 0.12), rgb(96, 84, 126), M.Slate)
	part(hub, "Ball", Vector3.one * 1.8, CFrame.new(at + v(0, 6.2 + i % 2 * 1.6, 0)), rgb(90, 240, 255), M.Neon, GHOST)
end
local timer = part(hub, "Block", v(1, 1, 1), CFrame.new(arena + v(0, 24, 0)), rgb(255, 255, 255), nil, { Transparency = 1, CanCollide = false, Name = "MeteorTimer" })
text(billboard(timer, v(26, 6, 0), Vector3.zero, 260), { Name = "Label", Size = UDim2.fromScale(1, 1), Text = "☄️ Titan Meteor", TextColor3 = rgb(140, 240, 255) })

local boards = group("Boards", hub)
for i, def in { { "Coins", "🪙 TOP COLLECTORS" }, { "Hatches", "🥚 TOP HATCHERS" }, { "Rebirths", "🌟 TOP REBIRTHS" } } do
	local angle = math.rad(-62 - (i - 1) * 24)
	local pos = v(math.sin(angle) * 76, 10, math.cos(angle) * 76)
	local cf = CFrame.lookAt(pos, v(0, 10, 0))
	local board = part(boards, "Block", v(18, 17, 1), cf, rgb(44, 36, 72), M.SmoothPlastic, { Name = def[1] })
	part(hub, "Block", v(20, 1.4, 2), cf * CFrame.new(0, 9.2, 0), rgb(255, 205, 90), M.Metal)
	for _, side in { -1, 1 } do
		part(hub, "Block", v(1.4, 20, 2), cf * CFrame.new(side * 9.6, -0.6, 0), rgb(255, 205, 90), M.Metal)
	end
	local gui = surface(board, Enum.NormalId.Front)
	text(gui, { Name = "Title", Size = UDim2.fromScale(0.94, 0.13), Position = UDim2.fromScale(0.03, 0.02), Text = def[2], TextColor3 = rgb(255, 226, 120) })
	local list = Instance.new("Frame")
	list.Name, list.BackgroundTransparency = "List", 1
	list.Size, list.Position = UDim2.fromScale(0.92, 0.82), UDim2.fromScale(0.04, 0.16)
	list.Parent = gui
	for row = 1, 10 do
		local frame = Instance.new("Frame")
		frame.Name = `Row{row}`
		frame.Size, frame.Position = UDim2.fromScale(1, 0.094), UDim2.fromScale(0, (row - 1) * 0.1)
		frame.BackgroundColor3 = if row == 1 then rgb(190, 140, 40) elseif row % 2 == 0 then rgb(62, 52, 98) else rgb(76, 64, 116)
		frame.BorderSizePixel = 0
		frame.Parent = list
		text(frame, { Name = "Player", Size = UDim2.fromScale(0.64, 0.84), Position = UDim2.fromScale(0.02, 0.08), Text = `{row}.`, TextXAlignment = Enum.TextXAlignment.Left })
		text(
			frame,
			{ Name = "Value", Size = UDim2.fromScale(0.3, 0.84), Position = UDim2.fromScale(0.68, 0.08), Text = "", TextColor3 = rgb(255, 235, 150), TextXAlignment = Enum.TextXAlignment.Right }
		)
	end
end

local function lamp(g, at, color)
	part(g, "Cylinder", v(9, 0.7, 0.7), CFrame.new(at + v(0, 4.5, 0)) * UP, rgb(60, 54, 84), M.Metal)
	local bulb = part(g, "Ball", Vector3.one * 2, CFrame.new(at + v(0, 9.6, 0)), color, M.Neon, GHOST)
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Shadows = color, 22, 0.8, false
	light.Parent = bulb
end
for i = 0, 7 do
	local t = (i + 0.5) / 8 * math.pi * 2
	lamp(hub, v(math.cos(t) * 60, 0, math.sin(t) * 60), rgb(255, 226, 150))
end
for i = 0, 43 do -- trees between the paths
	local deg = i * 360 / 44 + 3
	local r = rand(98, 121)
	local pathClear = math.abs(deg % 360) > 12 and math.abs(deg % 360) < 348 and math.abs((deg - 42.5) % 25 - 12.5) < 7
	local t = math.rad(deg)
	local at = CFrame.new(math.sin(t) * r, 0, math.cos(t) * r) * CFrame.Angles(0, rand(0, 6), 0)
	if pathClear then
		D.tree(hub, at, rand(0.9, 1.5), rgb(92, 186, 92), rgb(150, 214, 104))
	elseif math.abs(deg % 360) > 12 and math.abs(deg % 360) < 348 then
		D.tuft(hub, at, 1.2, rgb(150, 220, 110))
	end
end
for _ = 1, 40 do
	local t, r = rand(0, 6.28), rand(66, 120)
	D.tuft(hub, CFrame.new(math.sin(t) * r, 0, math.cos(t) * r), rand(0.8, 1.4), if rand(0, 1) > 0.5 then rgb(255, 170, 200) else rgb(140, 220, 110))
end

-- foundry plots -----------------------------------------------------------------
local plots = group("Plots", map)
for i = 1, Config.MAX_PLAYERS do
	local plot = group(`Plot{i}`, plots)
	local cf = Config.plotCFrame(i)
	local s = Config.PLOT_SIZE
	part(plot, "Block", v(s, 3, s), cf * CFrame.new(0, -1, 0), rgb(92, 92, 116), M.DiamondPlate)
	part(plot, "Block", v(s - 5, 0.2, s - 5), cf * CFrame.new(0, 0.52, 0), rgb(118, 118, 146), M.Concrete)
	part(plot, "Block", v(s * 0.8, 9, s * 0.8), cf * CFrame.new(0, -7, 0), rgb(110, 92, 86), M.Slate)
	part(plot, "Block", v(s * 0.5, 9, s * 0.5), cf * CFrame.new(0, -15, 0), rgb(94, 78, 76), M.Slate)
	for _, side in { -1, 1 } do
		part(plot, "Block", v(1, 3, s), cf * CFrame.new(side * (s / 2 - 0.5), 2, 0), rgb(255, 190, 80), M.Metal)
		part(plot, "Block", v(1.6, 14, 1.6), cf * CFrame.new(side * 12, 7, -s / 2 + 1.5), rgb(70, 66, 96), M.Metal)
	end
	part(plot, "Block", v(s, 3, 1), cf * CFrame.new(0, 2, s / 2 - 0.5), rgb(255, 190, 80), M.Metal)
	local sign = part(plot, "Block", v(26, 5, 1), cf * CFrame.new(0, 14.5, -s / 2 + 1.5), rgb(56, 44, 92), nil, { Name = "Sign" })
	text(surface(sign, Enum.NormalId.Front), { Name = "Label", Size = UDim2.fromScale(0.94, 0.8), Position = UDim2.fromScale(0.03, 0.1), Text = "Empty Foundry", TextColor3 = rgb(255, 226, 120) })
	local collector = part(plot, "Cylinder", v(0.6, 10, 10), cf * CFrame.new(0, 0.8, -14) * UP, rgb(120, 255, 150), M.Neon, { Name = "Collector", CanCollide = false })
	text(billboard(collector, v(14, 5, 0), v(0, 6, 0), 110), { Name = "Label", Size = UDim2.fromScale(1, 1), Text = "", TextColor3 = rgb(255, 235, 130) })
	local dir = cf.Position.Unit
	bridge(plot, dir * (Config.HUB_RADIUS - 3), dir * (Config.PLOT_RING - s / 2 + 1), 13, rgb(166, 122, 84))
end

-- islands -------------------------------------------------------------------------
local zones = group("Zones", map)
for i, zone in Config.Zones do
	local g = group(`Zone{i}`, zones)
	local c = Config.zoneCenter(i)
	local R = Config.ZONE_RADIUS
	island(g, c, R, zone.color, zone.material, zone.rock)
	disc(g, c, R - 24, 0.12, 0.4, zone.color:Lerp(Color3.new(1, 1, 1), 0.12), zone.material)
	part(g, "Block", v(16, 0.4, R * 2 - 4), CFrame.new(c + v(0, 0.06, 0)), zone.color:Lerp(zone.rock, 0.35), M.Cobblestone)

	local prevEdge = if i == 1 then v(0, 0, Config.HUB_RADIUS - 2) else Config.zoneCenter(i - 1) + v(0, 0, R - 2)
	local edge = c - v(0, 0, R - 2)
	bridge(g, prevEdge, edge, 20, zone.rock:Lerp(rgb(200, 150, 100), 0.5))

	local gateZ = edge.Z - 5
	for _, side in { -1, 1 } do
		part(g, "Block", v(4, 20, 4), CFrame.new(side * 12, 9, gateZ), zone.rock, M.Slate)
		part(g, "Block", v(4.4, 1.4, 4.4), CFrame.new(side * 12, 16, gateZ), zone.accent, M.Neon, GHOST)
	end
	local arch = part(g, "Block", v(30, 7, 3), CFrame.new(0, 21, gateZ), zone.rock:Lerp(Color3.new(), 0.2), M.Slate, { Name = "Arch" })
	text(
		surface(arch, Enum.NormalId.Front),
		{ Name = "Label", Size = UDim2.fromScale(0.94, 0.8), Position = UDim2.fromScale(0.03, 0.1), Text = zone.name, TextColor3 = zone.accent:Lerp(Color3.new(1, 1, 1), 0.35) }
	)
	if i > 1 then
		part(g, "Block", v(20, 18, 1.2), CFrame.new(0, 9, gateZ), zone.accent, M.ForceField, { Name = "Gate", CastShadow = false, Transparency = 0.1 })
	end

	-- egg stand
	local e = Config.eggPosition(i)
	local stand = group("EggStand", g)
	disc(stand, e, 9, 0.9, 1.4, zone.rock, M.Slate)
	disc(stand, e, 7, 1.7, 1.2, zone.accent, M.Neon, GHOST)
	disc(stand, e, 6, 2.6, 1.8, zone.rock:Lerp(Color3.new(1, 1, 1), 0.25), M.Marble)
	local egg = group("Egg", stand)
	local base = CFrame.new(e + v(0, 6.6, 0))
	egg.PrimaryPart = part(egg, "Ball", Vector3.one * 6.4, base, zone.accent:Lerp(Color3.new(1, 1, 1), 0.45), nil, { Name = "Shell", CanCollide = false })
	part(egg, "Ball", Vector3.one * 5.6, base * CFrame.new(0, 1.4, 0), zone.accent:Lerp(Color3.new(1, 1, 1), 0.45), nil, { CanCollide = false })
	part(egg, "Ball", Vector3.one * 4.2, base * CFrame.new(0, 2.8, 0), zone.accent:Lerp(Color3.new(1, 1, 1), 0.45), nil, { CanCollide = false })
	for k = 0, 8 do
		local t = k * 2.4
		local h = -1.6 + (k % 4) * 1.15
		local rr = math.sqrt(math.max(0, 3.2 ^ 2 - h * h)) * 0.86
		part(egg, "Ball", Vector3.one * (1.1 + k % 3 * 0.3), base * CFrame.new(math.cos(t) * rr, h, math.sin(t) * rr), zone.accent, M.Neon, GHOST)
	end
	local tag = part(stand, "Block", v(1, 1, 1), CFrame.new(e + v(0, 13, 0)), rgb(255, 255, 255), nil, { Transparency = 1, CanCollide = false, Name = "Tag" })
	text(billboard(tag, v(16, 5, 0), Vector3.zero, 160), { Name = "Label", Size = UDim2.fromScale(1, 1), Text = zone.egg, TextColor3 = zone.accent:Lerp(Color3.new(1, 1, 1), 0.4) })

	-- scenery around the rim, clear of the two bridges and the egg
	local theme = THEMES[i]
	for k = 0, 29 do
		local t = k / 30 * math.pi * 2 + rand(-0.06, 0.06)
		local r = rand(R - 17, R - 6)
		local at = c + v(math.sin(t) * r, 0, math.cos(t) * r)
		if math.abs(math.sin(t) * r) > 17 and (at - e).Magnitude > 15 then
			D[theme[math.floor(rand(1, 4.999))]](
				g,
				CFrame.new(at) * CFrame.Angles(0, rand(0, 6), 0),
				rand(0.8, 1.45),
				if i == 1 then rgb(84, 178, 88) else zone.accent,
				zone.color:Lerp(zone.rock, 0.3),
				zone.rock
			)
		end
	end
	for _ = 1, 16 do
		local t, r = rand(0, 6.28), rand(20, R - 20)
		D.tuft(g, CFrame.new(c + v(math.sin(t) * r, 0, math.cos(t) * r)), rand(0.7, 1.2), zone.accent:Lerp(zone.color, 0.4))
	end
end

-- sky dressing -----------------------------------------------------------------------
local sky = group("Sky", map)
for k = 1, 46 do
	local side = if k % 2 == 0 then 1 else -1
	local at = v(side * rand(210, 420), rand(-70, 60), rand(-260, 2150))
	if at.Z < 260 then
		at = v(side * rand(330, 480), at.Y, at.Z)
	end
	if k % 5 == 0 then
		local r = rand(14, 26)
		disc(sky, at, r, at.Y, 4, rgb(118, 198, 110), M.Grass, { CanCollide = false })
		disc(sky, at, r * 0.8, at.Y - 4, 9, rgb(124, 104, 92), M.Slate, { CanCollide = false })
		disc(sky, at, r * 0.5, at.Y - 12, 10, rgb(110, 92, 84), M.Slate, { CanCollide = false })
		D.tree(sky, CFrame.new(at), 1.6, rgb(92, 186, 92), rgb(150, 214, 104))
	else
		for j = 0, 3 do
			local s = rand(20, 38)
			part(
				sky,
				"Ball",
				Vector3.one * s,
				CFrame.new(at + v(j * 17 - 26, rand(-4, 4), rand(-8, 8))),
				rgb(255, 255, 255),
				M.SmoothPlastic,
				{ CanCollide = false, CastShadow = false, Transparency = 0.25 }
			)
		end
	end
end

fs.writeDir("assets")
fs.writeFile("assets/Map.rbxm", roblox.serializeModel({ map }))
print(`Baked map: {#map:GetDescendants()} instances`)
_ = Pets
