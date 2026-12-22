-- Generates assets/Map.rbxm: `lune run tools/bake-map`. The result can also be edited by hand in Studio.
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local Loader = require("./loader")
local load = Loader.shared()
local Config = load("Config")
local Landscape = load("Landscape")
local EggModel = load("EggModel")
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
	if shape == "Round" then -- an ellipsoid
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
	elseif shape ~= "Wedge" then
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
local preview = group("GroundPreview", map) -- only for editing: real terrain replaces it when the game runs
local function island(center, radius, color, material)
	disc(preview, center, radius, 0, 4, color, material, { Name = "Ground" })
end
-- the height of the terrain under a point, for standing scenery on hills
local function grounded(at)
	local height = Landscape.height(at.X, at.Z)
	return if height and height > -0.5 then at + v(0, height - 0.2, 0) else nil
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
local LEAF = M.LeafyGrass
local function rod(g, from, to, w, color, material, props)
	local d = to - from
	local cf = CFrame.lookAt((from + to) / 2, to, if math.abs(d.Unit.Y) > 0.99 then v(1, 0, 0) else v(0, 1, 0)) * CFrame.Angles(0, math.pi / 2, 0)
	return part(g, "Cylinder", v(d.Magnitude + w * 0.3, w, w), cf, color, material, props)
end
function D.tree(g, at, s, a, b)
	local bark = rgb(128, 88, 60)
	local top = at * CFrame.new(rand(-0.8, 0.8) * s, 7 * s, 0)
	rod(g, (at * CFrame.new(0, -0.6, 0)).Position, top.Position, 1.7 * s, bark, M.Wood)
	for i = 0, 2 do -- roots and branches
		local t = i * 2.1
		rod(g, (at * CFrame.new(0, 1 * s, 0)).Position, (at * CFrame.new(math.cos(t) * 1.7 * s, -0.4, math.sin(t) * 1.7 * s)).Position, 0.8 * s, bark, M.Wood, GHOST)
		rod(g, (at * CFrame.new(0, 5 * s, 0)).Position, (top * CFrame.new(math.cos(t) * 2.6 * s, 0.8 * s, math.sin(t) * 2.6 * s)).Position, 0.6 * s, bark, M.Wood, GHOST)
	end
	for i = 0, 4 do
		local t = i / 5 * math.pi * 2
		part(
			g,
			"Round",
			v(5.6, 4.4, 5.6) * s * rand(0.85, 1.1),
			top * CFrame.new(math.cos(t) * 2.8 * s, (0.6 + i % 2 * 0.9) * s, math.sin(t) * 2.8 * s),
			a:Lerp(rgb(20, 60, 50), i % 3 * 0.09),
			LEAF,
			{ CanCollide = false }
		)
	end
	part(g, "Round", v(7, 5, 7) * s, top * CFrame.new(0, 2.6 * s, 0), a:Lerp(b, 0.4), LEAF, { CanCollide = false })
	part(g, "Round", v(4.6, 3.4, 4.6) * s, top * CFrame.new(0.5 * s, 4.6 * s, 0.3 * s), b, LEAF, { CanCollide = false })
end
function D.blossom(g, at, s)
	D.tree(g, at, s, rgb(255, 158, 200), rgb(255, 206, 226))
end
function D.bush(g, at, s, a)
	for i = 0, 3 do
		part(g, "Round", v(3, 2.3, 3) * s, at * CFrame.new(math.cos(i * 1.7) * 1.2 * s, 0.7 * s + i % 2 * 0.4, math.sin(i * 1.7) * 1.2 * s), a:Lerp(rgb(255, 255, 255), i * 0.05), LEAF, GHOST)
	end
	for i = 0, 4 do
		part(
			g,
			"Round",
			Vector3.one * 0.55 * s,
			at * CFrame.new(math.cos(i * 1.3) * 1.9 * s, (1.3 + i % 2 * 0.6) * s, math.sin(i * 1.3) * 1.9 * s),
			if i % 2 == 0 then rgb(255, 120, 150) else rgb(255, 240, 150),
			nil,
			GHOST
		)
	end
end
function D.palm(g, at, s)
	local cf = at * CFrame.new(0, -1, 0)
	for i = 1, 6 do
		cf = cf * CFrame.Angles(0, 0, -0.07) * CFrame.new(0, 2.2 * s, 0)
		part(g, "Cylinder", v(2.5, 1.7 - i * 0.11, 1.7 - i * 0.11) * s, cf * UP, if i % 2 == 0 then rgb(176, 130, 84) else rgb(160, 114, 72), M.Wood)
	end
	for i = 0, 2 do
		part(g, "Round", Vector3.one * 1.2 * s, cf * CFrame.new(math.cos(i * 2.1) * 0.8 * s, 0.4 * s, math.sin(i * 2.1) * 0.8 * s), rgb(120, 78, 50), nil, GHOST)
	end
	for i = 1, 8 do
		local leaf = cf * CFrame.Angles(0, i * math.pi / 4, 0) * CFrame.new(0, 1.1 * s, 0)
		part(g, "Round", v(1.9, 0.5, 5) * s, leaf * CFrame.Angles(0.3, 0, 0) * CFrame.new(0, 0, -2.2 * s), rgb(84, 190, 96), LEAF, GHOST)
		part(g, "Round", v(1.5, 0.4, 4) * s, leaf * CFrame.new(0, 0.3 * s, -5 * s) * CFrame.Angles(-0.65, 0, 0), rgb(110, 210, 104), LEAF, GHOST)
	end
end
function D.pine(g, at, s)
	rod(g, (at * CFrame.new(0, -1, 0)).Position, (at * CFrame.new(0, 11 * s, 0)).Position, 1.4 * s, rgb(108, 80, 64), M.Wood)
	for i = 0, 3 do
		local w = (9 - i * 2) * s
		part(g, "Round", v(w, 3.4 * s, w), at * CFrame.new(0, (4 + i * 2.6) * s, 0), rgb(54, 122, 106):Lerp(rgb(96, 168, 140), i * 0.2), LEAF, { CanCollide = false })
		part(g, "Round", v(w * 0.86, 1.7 * s, w * 0.86), at * CFrame.new(0, (5 + i * 2.6) * s, 0), rgb(246, 251, 255), M.Snow, { CanCollide = false })
	end
	part(g, "Round", v(1.6, 3, 1.6) * s, at * CFrame.new(0, 14.4 * s, 0), rgb(246, 251, 255), M.Snow, GHOST)
end
function D.mushroom(g, at, s, a)
	local cap = a:Lerp(rgb(90, 60, 130), 0.45)
	rod(g, (at * CFrame.new(0, -1, 0)).Position, (at * CFrame.new(rand(-1, 1), 7.4 * s, 0)).Position, 2 * s, rgb(236, 230, 210))
	part(g, "Round", v(3, 1.8, 3) * s, at * CFrame.new(0, 0.5 * s, 0), rgb(222, 214, 190), nil, GHOST)
	part(g, "Round", v(10, 5.4, 10) * s, at * CFrame.new(0, 8 * s, 0), cap)
	part(g, "Round", v(8.6, 1.5, 8.6) * s, at * CFrame.new(0, 6.6 * s, 0), a, M.Neon, GHOST)
	for i = 0, 5 do
		local t = i * 1.05
		part(
			g,
			"Round",
			v(1.7, 0.8, 1.7) * s,
			at * CFrame.new(math.cos(t) * 3.1 * s, 9.6 * s, math.sin(t) * 3.1 * s) * CFrame.Angles(math.sin(t) * 0.6, 0, -math.cos(t) * 0.6),
			a:Lerp(rgb(255, 255, 255), 0.4),
			M.Neon,
			GHOST
		)
	end
	for i = 0, 1 do
		part(g, "Cylinder", v(2, 0.6, 0.6) * s, at * CFrame.new((2.4 + i) * s, 0.8 * s, (i * 2 - 1) * s) * UP, rgb(236, 230, 210), nil, GHOST)
		part(g, "Round", v(2, 1.3, 2) * s, at * CFrame.new((2.4 + i) * s, 2 * s, (i * 2 - 1) * s), a, M.Neon, GHOST)
	end
end
local TIP = CFrame.Angles(-0.6155, 0, 0) * CFrame.Angles(0, 0, math.pi / 4) -- a cube standing on its corner
local function shard(g, cf, w, h, color, material)
	part(g, "Block", v(w, h, w), cf * CFrame.new(0, h / 2, 0), color, material, { Transparency = if material == M.Glass then 0.12 else 0 })
	part(g, "Block", Vector3.one * w * 0.8, cf * CFrame.new(0, h, 0) * TIP, color, material, GHOST)
end
function D.spire(g, at, s, a, b)
	for i, o in { { 0, 0, 11, 0 }, { 1.8, 0.8, 7, 0.4 }, { -1.7, -0.8, 6, -0.45 }, { 0.4, 1.9, 4, 0.2 }, { -0.6, -2, 3.4, -0.2 } } do
		shard(
			g,
			at * CFrame.new(o[1] * s, -1, o[2] * s) * CFrame.Angles(o[2] * 0.12, i, -o[4]),
			(2.4 - i * 0.2) * s,
			o[3] * s,
			if i % 2 == 1 then a else b:Lerp(rgb(255, 255, 255), 0.3),
			if i % 2 == 1 then M.Glass else M.Neon
		)
	end
	part(g, "Round", v(6.5, 1.6, 6) * s, at, b:Lerp(rgb(30, 24, 50), 0.35), M.Slate)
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
function D.lava(g, at, s, a) -- basalt columns around a pool of lava
	for k = 0, 6 do
		local t, r = k * 1.05, if k == 6 then 0 else 2.1
		local h = (if k == 6 then rand(9, 13) else rand(3, 9)) * s
		part(g, "Cylinder", v(h, 2.5 * s, 2.5 * s), at * CFrame.new(math.cos(t) * r * s, h / 2 - 1, math.sin(t) * r * s) * UP, rgb(74, 62, 70):Lerp(rgb(40, 32, 40), rand(0, 1)), M.Basalt)
		if k % 3 == 0 then
			part(g, "Cylinder", v(0.3, 2 * s, 2 * s), at * CFrame.new(math.cos(t) * r * s, h - 0.95, math.sin(t) * r * s) * UP, a, M.Neon, GHOST)
		end
	end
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
	part(g, "Round", v(5, 3.8, 4.4) * s, at * CFrame.new(0, 0.7, 0) * CFrame.Angles(0.3, 0.5, 0.2), rock:Lerp(rgb(255, 255, 255), 0.08), M.Slate)
	part(g, "Round", v(3, 2.4, 2.8) * s, at * CFrame.new(2.6 * s, 0.4, 0.8) * CFrame.Angles(0.1, 1.2, 0.4), rock:Lerp(rgb(255, 255, 255), 0.18), M.Slate)
	part(g, "Round", v(4, 0.8, 3.4) * s, at * CFrame.new(-0.1, 2.3 * s, 0) * CFrame.Angles(0.2, 0, 0.12), rgb(120, 176, 96), LEAF, GHOST)
end
function D.tuft(g, at, s, a)
	for i = 0, 3 do
		part(
			g,
			"Round",
			v(0.35, 1.9, 0.5) * s,
			at * CFrame.new(math.cos(i * 1.6) * 0.4, 0.6 * s, math.sin(i * 1.6) * 0.4) * CFrame.Angles(math.sin(i * 1.6) * 0.4, 0, -math.cos(i * 1.6) * 0.4),
			a,
			LEAF,
			GHOST
		)
	end
end
function D.flower(g, at, s, a)
	part(g, "Block", v(0.15, 1.6, 0.15) * s, at * CFrame.new(0, 0.7 * s, 0), rgb(84, 170, 84), nil, GHOST)
	for i = 0, 4 do
		local t = i / 5 * math.pi * 2
		part(g, "Round", v(0.55, 0.22, 0.55) * s, at * CFrame.new(math.cos(t) * 0.42 * s, 1.55 * s, math.sin(t) * 0.42 * s), a, nil, GHOST)
	end
	part(g, "Round", v(0.42, 0.34, 0.42) * s, at * CFrame.new(0, 1.62 * s, 0), rgb(255, 214, 80), nil, GHOST)
end
function D.lily(g, at, s)
	part(g, "Round", v(3, 0.2, 2.8) * s, at, rgb(86, 184, 96), nil, GHOST)
	for i = 0, 4 do
		part(g, "Round", v(0.4, 0.3, 1) * s, at * CFrame.new(0, 0.3 * s, 0) * CFrame.Angles(0, i * 1.257, 0) * CFrame.Angles(0.5, 0, 0) * CFrame.new(0, 0, -0.45 * s), rgb(255, 176, 210), nil, GHOST)
	end
end
-- Sugar Summit
local PINK, CREAM, CHERRY = rgb(255, 150, 196), rgb(255, 250, 240), rgb(236, 60, 96)
local SWEETS = { rgb(255, 120, 170), rgb(120, 210, 255), rgb(255, 214, 90), rgb(150, 226, 140), rgb(190, 150, 255) }
function D.lollipop(g, at, s)
	local tone = SWEETS[math.floor(rand(1, 5.99))]
	rod(g, (at * CFrame.new(0, -1, 0)).Position, (at * CFrame.new(0, 8 * s, 0)).Position, 0.8 * s, CREAM)
	local disk = at * CFrame.new(0, 11 * s, 0) * CFrame.Angles(0, math.pi / 2, 0)
	part(g, "Cylinder", v(1.5, 7.6, 7.6) * s, disk, tone)
	for i = 0, 8 do -- a swirl on both faces
		local t, r = i * 0.75, (0.3 + i * 0.34) * s
		part(g, "Ball", Vector3.one * (0.9 + i * 0.07) * s, disk * CFrame.new(0, math.cos(t) * r, math.sin(t) * r) * CFrame.new(0.55 * s, 0, 0), CREAM, nil, GHOST)
		part(g, "Ball", Vector3.one * (0.9 + i * 0.07) * s, disk * CFrame.new(-0.55 * s, math.cos(t) * r, math.sin(t) * r), CREAM, nil, GHOST)
	end
	part(g, "Round", v(2.6, 1, 0.7) * s, at * CFrame.new(0, 7.2 * s, 0) * CFrame.Angles(0, 0, 0.3), CHERRY, nil, GHOST)
end
function D.cane(g, at, s)
	local last = at * v(0, -1, 0)
	for i = 1, 12 do
		local next
		if i <= 6 then
			next = at * v(0, i * 1.6 * s, 0)
		else
			local t = (i - 6) / 6 * math.pi * 1.1
			next = at * v((1 - math.cos(t)) * 2 * s, (9.6 + math.sin(t) * 2.2) * s, 0)
		end
		rod(g, last, next, 1.3 * s, if i % 2 == 0 then CREAM else CHERRY, nil, { CanCollide = i < 7 })
		last = next
	end
end
function D.gumdrop(g, at, s)
	for i = 0, 2 do
		local size, tone = (1 - i * 0.22) * s, SWEETS[math.floor(rand(1, 5.99))]
		local spot = at * CFrame.new(math.cos(i * 2.2) * 2.4 * s, 0, math.sin(i * 2.2) * 2.4 * s)
		part(g, "Round", v(4.4, 5, 4.4) * size, spot * CFrame.new(0, 1.2 * size, 0), tone, M.Glass, { Transparency = 0.08 })
		for k = 0, 4 do
			part(
				g,
				"Block",
				Vector3.one * 0.3 * size,
				spot * CFrame.new(math.cos(k * 1.3) * 1.7 * size, (2 + k % 3 * 0.5) * size, math.sin(k * 1.3) * 1.7 * size) * CFrame.Angles(k, k, 0),
				CREAM,
				nil,
				GHOST
			)
		end
	end
end
function D.cupcake(g, at, s)
	for i = 0, 9 do
		local t = i / 10 * math.pi * 2
		part(
			g,
			"Block",
			v(2.1, 4.4, 1.2) * s,
			at * CFrame.new(math.cos(t) * 2.5 * s, 1.8 * s, math.sin(t) * 2.5 * s) * CFrame.Angles(0, math.pi / 2 - t, 0) * CFrame.Angles(0.16, 0, 0),
			if i % 2 == 0 then rgb(150, 94, 70) else rgb(180, 118, 88)
		)
	end
	for i = 0, 3 do
		local w = (8 - i * 2) * s
		part(g, "Round", v(w, 2.6 * s, w), at * CFrame.new(0, (4.6 + i * 1.6) * s, 0), if i % 2 == 0 then PINK else rgb(255, 206, 226))
	end
	part(g, "Ball", Vector3.one * 1.8 * s, at * CFrame.new(0, 11.4 * s, 0), CHERRY, nil, GHOST)
end
function D.candytree(g, at, s)
	D.tree(g, at, s, SWEETS[1], rgb(255, 214, 234))
end
-- Storm Spire
local CLOUD, STEEL, BOLT = rgb(232, 240, 252), rgb(84, 98, 132), rgb(255, 226, 80)
local function cloud(g, cf, s, tone)
	for i = 0, 4 do
		part(
			g,
			"Round",
			v(4.4 - i % 2, 2.8, 3.8) * s,
			cf * CFrame.new((i - 2) * 1.8 * s, (if i == 2 then 0.8 else i % 2 * 0.3) * s, (i % 2 - 0.5) * 1.6 * s),
			tone:Lerp(rgb(255, 255, 255), i % 3 * 0.12),
			nil,
			GHOST
		)
	end
end
local function bolt(g, cf, s)
	part(g, "Block", v(0.7, 3, 0.4) * s, cf * CFrame.new(0.3 * s, 1.9 * s, 0) * CFrame.Angles(0, 0, -0.4), BOLT, M.Neon, GHOST)
	part(g, "Block", v(2.2, 0.6, 0.4) * s, cf * CFrame.new(0, 0.6 * s, 0) * CFrame.Angles(0, 0, 0.3), BOLT, M.Neon, GHOST)
	part(g, "Block", v(0.6, 3, 0.4) * s, cf * CFrame.new(-0.3 * s, -0.8 * s, 0) * CFrame.Angles(0, 0, -0.4), BOLT, M.Neon, GHOST)
end
function D.stormrock(g, at, s) -- jagged rock with a small storm of its own
	for i, o in { { 0, 0, 13 }, { 2.4, 1, 8 }, { -2.2, -1, 9.5 }, { 0.6, -2.4, 6 } } do
		part(
			g,
			"Block",
			v(3.4 - i * 0.3, o[3], 3.2 - i * 0.3) * s,
			at * CFrame.new(o[1] * s, o[3] * 0.4 * s, o[2] * s) * CFrame.Angles(o[2] * 0.06, i, -o[1] * 0.06),
			STEEL:Lerp(rgb(140, 156, 196), i * 0.14),
			M.Slate
		)
	end
	cloud(g, at * CFrame.new(0, 15 * s, 0), 1.1 * s, rgb(150, 166, 200))
	bolt(g, at * CFrame.new(2.8 * s, 11 * s, -1), s)
end
function D.cloudpuff(g, at, s)
	cloud(g, at * CFrame.new(0, 1 * s, 0), 1.3 * s, CLOUD)
end
function D.turbine(g, at, s)
	rod(g, (at * CFrame.new(0, -1, 0)).Position, (at * CFrame.new(0, 16 * s, 0)).Position, 1.2 * s, rgb(238, 242, 250), M.Metal)
	local hub = at * CFrame.new(0, 16 * s, -1.2 * s)
	part(g, "Round", v(1.8, 1.8, 3) * s, hub * CFrame.new(0, 0, 0.6 * s), rgb(238, 242, 250), M.Metal, GHOST)
	for i = 0, 2 do
		part(g, "Round", v(1.1, 8, 0.35) * s, hub * CFrame.Angles(0, 0, i * 2.094 + 0.4) * CFrame.new(0, 4 * s, 0), rgb(255, 255, 255), nil, GHOST)
		part(g, "Round", v(0.8, 1.6, 0.4) * s, hub * CFrame.Angles(0, 0, i * 2.094 + 0.4) * CFrame.new(0, 7 * s, 0), rgb(255, 120, 90), nil, GHOST)
	end
end
function D.lightningrod(g, at, s)
	rod(g, (at * CFrame.new(0, -1, 0)).Position, (at * CFrame.new(0, 14 * s, 0)).Position, 0.9 * s, STEEL, M.Metal)
	for i = 0, 3 do
		part(
			g,
			"Cylinder",
			v(0.5, 3.6 - i * 0.7, 3.6 - i * 0.7) * s,
			at * CFrame.new(0, (5 + i * 2.4) * s, 0) * UP,
			if i % 2 == 0 then rgb(216, 150, 90) else BOLT,
			if i % 2 == 0 then M.Metal else M.Neon,
			GHOST
		)
	end
	part(g, "Ball", Vector3.one * 2.2 * s, at * CFrame.new(0, 14.8 * s, 0), rgb(150, 236, 255), M.Neon, GHOST)
	part(g, "Block", v(4, 1.6, 4) * s, at * CFrame.new(0, 0.3 * s, 0), STEEL, M.DiamondPlate)
end
-- Haunted Hollow
local DEAD, STONEY, GLOW = rgb(66, 50, 60), rgb(136, 134, 156), rgb(255, 200, 70)
function D.deadtree(g, at, s)
	local top = (at * CFrame.new(0.8 * s, 9 * s, 0)).Position
	rod(g, (at * CFrame.new(0, -1, 0)).Position, (at * CFrame.new(-0.6 * s, 5 * s, 0)).Position, 1.9 * s, DEAD, M.Wood)
	rod(g, (at * CFrame.new(-0.6 * s, 5 * s, 0)).Position, top, 1.4 * s, DEAD, M.Wood)
	for i = 0, 4 do
		local t = i * 1.257
		local from = (at * CFrame.new(0, (5 + i * 0.9) * s, 0)).Position
		local elbow = (at * CFrame.new(math.cos(t) * 3.4 * s, (7.4 + i * 0.9) * s, math.sin(t) * 3.4 * s)).Position
		rod(g, from, elbow, 0.75 * s, DEAD, M.Wood, GHOST)
		rod(g, elbow, (at * CFrame.new(math.cos(t + 0.5) * 5 * s, (10 + i * 0.9) * s, math.sin(t + 0.5) * 5 * s)).Position, 0.4 * s, DEAD, M.Wood, GHOST)
		rod(g, elbow, (at * CFrame.new(math.cos(t - 0.6) * 5.2 * s, (8 + i * 0.9) * s, math.sin(t - 0.6) * 5.2 * s)).Position, 0.35 * s, DEAD, M.Wood, GHOST)
	end
	local lamp = at * CFrame.new(3.6 * s, 5.8 * s, 0)
	part(g, "Block", v(0.1, 2.2, 0.1) * s, lamp * CFrame.new(0, 1.6 * s, 0), DEAD, nil, GHOST)
	part(g, "Round", v(1.7, 1.9, 1.7) * s, lamp, GLOW, M.Neon, GHOST)
end
function D.grave(g, at, s)
	for i = 0, 2 do
		local cf = at * CFrame.new((i - 1) * 3.6 * s, 0, i % 2 * 1.4 * s) * CFrame.Angles(0.08 * (i - 1), 0.2 * (i - 1), 0.1 * (1 - i))
		if i == 1 then
			part(g, "Block", v(0.9, 5, 0.8) * s, cf * CFrame.new(0, 2 * s, 0), STONEY, M.Slate)
			part(g, "Block", v(3, 0.9, 0.8) * s, cf * CFrame.new(0, 3.2 * s, 0), STONEY, M.Slate)
		else
			part(g, "Block", v(2.6, 2.8, 0.8) * s, cf * CFrame.new(0, 1 * s, 0), STONEY, M.Slate)
			part(g, "Cylinder", v(0.8, 2.6, 2.6) * s, cf * CFrame.new(0, 2.4 * s, 0) * CFrame.Angles(0, math.pi / 2, 0), STONEY, M.Slate)
			part(g, "Block", v(1.4, 0.24, 0.1) * s, cf * CFrame.new(0, 2.3 * s, -0.42 * s), rgb(70, 66, 90), nil, GHOST)
		end
		part(g, "Round", v(2.8, 0.8, 3.6) * s, cf * CFrame.new(0, 0, -2 * s), rgb(84, 66, 76), M.Ground, GHOST)
	end
end
function D.pumpkin(g, at, s)
	for k = 0, 1 do
		local w = (if k == 0 then 1 else 0.55) * s
		local cf = at * CFrame.new(k * 4.4 * s, 1.5 * w, k * 1.2 * s) * CFrame.Angles(0, -k * 0.5, 0)
		for i = 0, 5 do
			local t = i * 1.047
			part(
				g,
				"Round",
				v(3, 4.4, 3) * w,
				cf * CFrame.new(math.cos(t) * 1.3 * w, 0, math.sin(t) * 1.3 * w),
				if i % 2 == 0 then rgb(255, 138, 44) else rgb(230, 112, 34),
				nil,
				{ CanCollide = i % 2 == 0 }
			)
		end
		for _, side in { -1, 1 } do
			part(g, "Block", v(0.9, 0.9, 0.5) * w, cf * CFrame.new(side * 0.9 * w, 0.6 * w, -2.55 * w) * CFrame.Angles(0, 0, 0.785), GLOW, M.Neon, GHOST)
		end
		part(g, "Block", v(2.4, 0.5, 0.5) * w, cf * CFrame.new(0, -0.7 * w, -2.65 * w), GLOW, M.Neon, GHOST)
		part(g, "Block", v(0.6, 1.4, 0.6) * w, cf * CFrame.new(0, 2.6 * w, 0) * CFrame.Angles(0, 0, 0.25), rgb(90, 130, 60), nil, GHOST)
	end
end
function D.lantern(g, at, s)
	rod(g, (at * CFrame.new(0, -1, 0)).Position, (at * CFrame.new(0, 9 * s, 0)).Position, 0.7 * s, rgb(40, 34, 54), M.Metal)
	rod(g, (at * CFrame.new(0, 9 * s, 0)).Position, (at * CFrame.new(2.6 * s, 9.6 * s, 0)).Position, 0.5 * s, rgb(40, 34, 54), M.Metal, GHOST)
	part(g, "Block", v(1.7, 2.2, 1.7) * s, at * CFrame.new(2.6 * s, 7.6 * s, 0), rgb(150, 255, 150), M.Neon, GHOST)
	part(g, "Block", v(2.2, 0.4, 2.2) * s, at * CFrame.new(2.6 * s, 8.9 * s, 0), rgb(40, 34, 54), M.Metal, GHOST)
	for i = -2, 2 do -- a bit of crooked fence
		part(g, "Block", v(0.4, 3.4 + i % 2 * 0.6, 0.4) * s, at * CFrame.new(i * 1.7 * s, 1.2 * s, 2 * s) * CFrame.Angles(0, 0, i * 0.05), rgb(46, 38, 60), M.Metal, GHOST)
	end
	part(g, "Block", v(8, 0.35, 0.3) * s, at * CFrame.new(0, 2 * s, 2 * s), rgb(46, 38, 60), M.Metal, GHOST)
end
-- Neon City
local NEONS = { rgb(0, 236, 255), rgb(255, 62, 164), rgb(170, 110, 255), rgb(120, 255, 150) }
function D.tower(g, at, s)
	local h, w, tone = rand(16, 30) * s, rand(6, 8.4) * s, NEONS[math.floor(rand(1, 4.99))]
	local dark = rgb(38, 34, 66):Lerp(rgb(70, 60, 110), rand(0, 1))
	part(g, "Block", v(w, h, w), at * CFrame.new(0, h / 2 - 1.5, 0), dark, M.Metal)
	part(g, "Block", v(w * 0.7, h * 0.22, w * 0.7), at * CFrame.new(0, h * 1.08 - 1.5, 0), dark, M.Metal, { CanCollide = false })
	local rows = math.floor(h / 4)
	for i = 1, rows do -- bands of lit windows wrap all four sides
		part(
			g,
			"Block",
			v(w * (if i % 3 == 0 then 1.03 else 0.72), if i % 3 == 0 then 0.35 else 1.3, w * 1.02),
			at * CFrame.new(0, i * 4 - 2.4, 0),
			if i % 3 == 0 then tone else rgb(255, 226, 150),
			M.Neon,
			GHOST
		)
		if i % 3 ~= 0 then
			part(g, "Block", v(w * 1.02, 1.3, w * 0.72), at * CFrame.new(0, i * 4 - 2.4, 0), rgb(150, 220, 255), M.Neon, GHOST)
		end
	end
	rod(g, (at * CFrame.new(0, h * 1.18 - 1.5, 0)).Position, (at * CFrame.new(0, h * 1.18 + 3, 0)).Position, 0.4, rgb(120, 116, 160), M.Metal, GHOST)
	part(g, "Ball", Vector3.one * 1.1, at * CFrame.new(0, h * 1.18 + 3.4, 0), rgb(255, 70, 90), M.Neon, GHOST)
end
function D.neonpalm(g, at, s)
	local tone = NEONS[math.floor(rand(1, 4.99))]
	for i = 0, 4 do
		part(
			g,
			"Cylinder",
			v(2.3, 0.9, 0.9) * s,
			at * CFrame.new(i * i * 0.08 * s, (i * 2.1 + 0.4) * s, 0) * CFrame.Angles(0, 0, -i * 0.07) * UP,
			if i % 2 == 0 then rgb(255, 62, 164) else rgb(120, 60, 200),
			M.Neon
		)
	end
	for i = 0, 6 do
		local leaf = at * CFrame.new(1.5 * s, 10 * s, 0) * CFrame.Angles(0, i * 0.8976, 0)
		part(g, "Round", v(0.8, 0.3, 4) * s, leaf * CFrame.Angles(0.35, 0, 0) * CFrame.new(0, 0, -1.8 * s), tone, M.Neon, GHOST)
		part(g, "Round", v(0.65, 0.3, 3.2) * s, leaf * CFrame.new(0, 0.6 * s, -4.4 * s) * CFrame.Angles(-0.6, 0, 0), tone:Lerp(rgb(255, 255, 255), 0.25), M.Neon, GHOST)
	end
end
function D.sign(g, at, s)
	local tone = NEONS[math.floor(rand(1, 4.99))]
	for _, side in { -1, 1 } do
		rod(g, (at * CFrame.new(side * 2.6 * s, -1, 0)).Position, (at * CFrame.new(side * 2.6 * s, 7 * s, 0)).Position, 0.5 * s, rgb(90, 86, 130), M.Metal)
	end
	part(g, "Block", v(8.4, 5, 0.7) * s, at * CFrame.new(0, 8.6 * s, 0), rgb(24, 20, 48), M.Metal)
	for _, y in { 6.2, 11 } do
		part(g, "Block", v(8.6, 0.35, 0.9) * s, at * CFrame.new(0, y * s, 0), tone, M.Neon, GHOST)
	end
	for _, x in { -4.2, 4.2 } do
		part(g, "Block", v(0.35, 5, 0.9) * s, at * CFrame.new(x * s, 8.6 * s, 0), tone, M.Neon, GHOST)
	end
	for i = 0, 2 do -- arrows, readable from both sides
		part(g, "Block", v(0.5, 2, 0.95) * s, at * CFrame.new((i - 1) * 2 * s, 9.2 * s, 0) * CFrame.Angles(0, 0, 0.785), NEONS[i + 1], M.Neon, GHOST)
		part(g, "Block", v(0.5, 2, 0.95) * s, at * CFrame.new((i - 1) * 2 * s, 8 * s, 0) * CFrame.Angles(0, 0, -0.785), NEONS[i + 1], M.Neon, GHOST)
	end
end
function D.hologram(g, at, s)
	local tone = NEONS[math.floor(rand(1, 4.99))]
	part(g, "Cylinder", v(1.4, 4.4, 4.4) * s, at * CFrame.new(0, 0.3 * s, 0) * UP, rgb(50, 46, 84), M.DiamondPlate)
	part(g, "Cylinder", v(0.3, 3.4, 3.4) * s, at * CFrame.new(0, 1.1 * s, 0) * UP, tone, M.Neon, GHOST)
	for i = 0, 1 do
		part(
			g,
			"Block",
			Vector3.one * 2.6 * s,
			at * CFrame.new(0, 5 * s, 0) * CFrame.Angles(0.78 * i + 0.4, 0.6 * i, 0.6),
			tone,
			M.Neon,
			{ CanCollide = false, CanTouch = false, CastShadow = false, Transparency = 0.35 }
		)
	end
end
local THEMES = {
	{ "tree", "blossom", "tree", "rock", "bush" },
	{ "palm", "palm", "coral", "rock", "palm" },
	{ "cactus", "pillar", "cactus", "rock", "palm" },
	{ "pine", "pine", "spire", "rock", "pine" },
	{ "lava", "lava", "spire", "rock", "lava" },
	{ "mushroom", "mushroom", "tree", "rock", "mushroom" },
	{ "spire", "spire", "pillar", "rock", "spire" },
	{ "lollipop", "cane", "gumdrop", "cupcake", "candytree" },
	{ "stormrock", "cloudpuff", "turbine", "lightningrod", "cloudpuff" },
	{ "deadtree", "grave", "pumpkin", "deadtree", "lantern" },
	{ "tower", "neonpalm", "tower", "sign", "hologram" },
	{ "star", "star", "spire", "pillar", "rock" },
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
island(Vector3.zero, Config.HUB_RADIUS, rgb(98, 186, 78), M.Grass)
disc(hub, Vector3.zero, 63, 0.5, 1.4, rgb(150, 142, 176), M.Cobblestone)
disc(hub, Vector3.zero, 60, 0.6, 1.4, rgb(224, 218, 236), M.Pavement)
for ringIndex, ringRadius in { 22, 40, 57 } do -- inlaid rings
	local count = 24 + ringIndex * 12
	for k = 0, count - 1 do
		local t = k / count * math.pi * 2
		part(
			hub,
			"Block",
			v(ringRadius * 5 / count, 0.2, 1.6),
			CFrame.new(math.cos(t) * ringRadius, 0.56, math.sin(t) * ringRadius) * CFrame.Angles(0, math.pi / 2 - t, 0),
			if ringIndex == 2 then rgb(255, 206, 100) else rgb(176, 160, 220),
			M.Marble,
			GHOST
		)
	end
end
part(hub, "Block", v(18, 0.5, 76), CFrame.new(0, 0.2, 94), STONE, M.Cobblestone)
disc(hub, Vector3.zero, 13, 1.4, 1.6, rgb(150, 140, 190), M.Marble)
disc(hub, Vector3.zero, 11, 1.6, 0.6, rgb(110, 210, 255), M.Neon, GHOST)
disc(hub, Vector3.zero, 4, 6, 6, rgb(176, 166, 214), M.Marble)
for i = 0, 2 do
	part(hub, "Block", Vector3.one * 6.5, CFrame.new(0, 12, 0) * CFrame.Angles(i * 0.6, i * 0.9, i * 0.5), rgb(255, 224, 110), M.Neon, { Name = "HubStar", CanCollide = false })
end
local titleAnchor = part(hub, "Block", v(1, 1, 1), CFrame.new(0, 21, 0), rgb(255, 255, 255), nil, { Transparency = 1, CanCollide = false, Name = "Title" })
text(billboard(titleAnchor, v(34, 8, 0), Vector3.zero, 400), { Name = "Label", Size = UDim2.fromScale(1, 1), Text = "STARFALL ISLES", TextColor3 = rgb(255, 232, 130) })

local spawn = Instance.new("SpawnLocation")
spawn.Size, spawn.CFrame = v(14, 0.6, 14), CFrame.new(Config.SPAWN_POS.X, 0.5, Config.SPAWN_POS.Z) * CFrame.Angles(0, math.pi, 0)
spawn.Anchored, spawn.Neutral, spawn.Duration = true, true, 0
spawn.Color, spawn.Material = rgb(150, 230, 255), M.Neon
spawn.Transparency = 0.35
spawn.TopSurface = Enum.SurfaceType.Smooth
spawn.Parent = hub

local arena = Config.METEOR_POS
disc(hub, arena, 30, 0.85, 1.2, rgb(84, 74, 108), M.Slate)
disc(hub, arena, 27, 0.95, 1.2, rgb(66, 58, 88), M.Slate)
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
		D[if i % 4 == 0 then "blossom" else "tree"](hub, at, rand(0.9, 1.5), rgb(92, 186, 92), rgb(150, 214, 104))
	elseif math.abs(deg % 360) > 12 and math.abs(deg % 360) < 348 then
		D.tuft(hub, at, 1.2, rgb(150, 220, 110))
	end
end
for _ = 1, 70 do
	local t, r = rand(0, 6.28), rand(66, 120)
	local color = ({ rgb(255, 130, 170), rgb(255, 240, 150), rgb(170, 140, 255), rgb(255, 255, 255) })[math.floor(rand(1, 4.99))]
	D[if rand(0, 1) > 0.25 then "flower" else "bush"](hub, CFrame.new(math.sin(t) * r, 0, math.cos(t) * r), rand(0.8, 1.4), if color then color else STONE)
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
	for _, side in { -1, 1 } do -- open on every side: a glowing kerb instead of a fence
		part(plot, "Block", v(0.8, 0.3, s - 2), cf * CFrame.new(side * (s / 2 - 1), 0.6, 0), rgb(255, 190, 80), M.Neon, GHOST)
		part(plot, "Block", v(1.6, 14, 1.6), cf * CFrame.new(side * 12, 7, -s / 2 + 1.5), rgb(70, 66, 96), M.Metal)
		lamp(plot, (cf * CFrame.new(side * (s / 2 - 2.5), 0.5, s / 2 - 2.5)).Position, rgb(255, 200, 110))
	end
	part(plot, "Block", v(s - 2, 0.3, 0.8), cf * CFrame.new(0, 0.6, s / 2 - 1), rgb(255, 190, 80), M.Neon, GHOST)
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
	local pale = zone.accent:Lerp(Color3.new(1, 1, 1), 0.35)
	island(c, R, zone.color, zone.material)
	-- a path of loose slabs through the island
	for k = 0, 24 do
		local z = -R + 4 + k * 7.2
		for _, side in { -1, 1 } do
			part(
				g,
				"Block",
				v(rand(6.4, 7.8), 0.8, rand(5.8, 6.8)),
				CFrame.new(c + v(side * 3.8 + rand(-0.3, 0.3), 0, z + side)) * CFrame.Angles(0, rand(-0.06, 0.06), 0),
				zone.color:Lerp(zone.rock, rand(0.35, 0.6)),
				M.Cobblestone
			)
		end
	end

	local prevEdge = if i == 1 then v(0, 0, Config.HUB_RADIUS - 2) else Config.zoneCenter(i - 1) + v(0, 0, R - 2)
	local edge = c - v(0, 0, R - 2)
	bridge(g, prevEdge, edge, 20, zone.rock:Lerp(rgb(200, 150, 100), 0.5))

	-- the gate: a stone arch with a low curtain of light that disappears for good once the island is unlocked
	local gateZ = edge.Z - 5
	for _, side in { -1, 1 } do
		part(g, "Block", v(5, 2, 5), CFrame.new(side * 12, 0.6, gateZ), zone.rock:Lerp(Color3.new(), 0.2), M.Slate)
		part(g, "Cylinder", v(17, 3.2, 3.2), CFrame.new(side * 12, 9, gateZ) * UP, zone.rock:Lerp(Color3.new(1, 1, 1), 0.15), M.Slate)
		for k = 0, 2 do
			part(g, "Cylinder", v(0.7, 3.7, 3.7), CFrame.new(side * 12, 4 + k * 5, gateZ) * UP, zone.accent, M.Neon, GHOST)
		end
		part(g, "Round", Vector3.one * 3.4, CFrame.new(side * 12, 19, gateZ), pale, M.Neon, GHOST)
	end
	local arch = part(g, "Block", v(25, 5.6, 2.4), CFrame.new(0, 19, gateZ), zone.rock:Lerp(Color3.new(), 0.25), M.Slate, { Name = "Arch" })
	part(g, "Block", v(26, 0.7, 2.8), CFrame.new(0, 22, gateZ), zone.accent, M.Neon, GHOST)
	text(surface(arch, Enum.NormalId.Front), { Name = "Label", Size = UDim2.fromScale(0.94, 0.8), Position = UDim2.fromScale(0.03, 0.1), Text = zone.name, TextColor3 = pale })
	if i > 1 then
		part(g, "Block", v(20.5, 9, 0.6), CFrame.new(0, 4.5, gateZ), zone.accent, M.ForceField, { Name = "Gate", CastShadow = false, Transparency = 0.2 })
	end

	-- the island's egg, on a round stage with columns and floating lights
	local e = Config.eggPosition(i)
	local stand = group("EggStand", g)
	disc(stand, e, 14, 0.7, 1.8, zone.rock, M.Slate)
	disc(stand, e, 12, 1.3, 1.4, pale, M.Neon, GHOST)
	disc(stand, e, 11.2, 1.9, 1.6, zone.rock:Lerp(Color3.new(1, 1, 1), 0.3), M.Marble)
	disc(stand, e, 7.4, 2.7, 1.6, zone.rock:Lerp(Color3.new(1, 1, 1), 0.12), M.Slate)
	disc(stand, e, 6.6, 2.9, 0.6, zone.accent, M.Neon, GHOST)
	for k = 0, 7 do
		local t = k / 8 * math.pi * 2 + 0.39
		local at = e + v(math.cos(t) * 12.6, 0, math.sin(t) * 12.6)
		local tall = if k % 2 == 0 then 6.4 else 3.6
		part(stand, "Cylinder", v(tall, 1.5, 1.5), CFrame.new(at + v(0, tall / 2 + 0.4, 0)) * UP, zone.rock:Lerp(Color3.new(1, 1, 1), 0.35), M.Marble)
		part(stand, "Cylinder", v(0.5, 2.1, 2.1), CFrame.new(at + v(0, tall + 0.5, 0)) * UP, zone.accent, M.Neon, GHOST)
		part(stand, "Round", Vector3.one * 1.9, CFrame.new(at + v(0, tall + 2, 0)), if k % 2 == 0 then rgb(255, 214, 90) else pale, M.Neon, GHOST)
	end
	EggModel.build(i, CFrame.new(e + v(0, 9, 0)), 12).Parent = stand
	local tag = part(stand, "Block", v(1, 1, 1), CFrame.new(e + v(0, 22.5, 0)), rgb(255, 255, 255), nil, { Transparency = 1, CanCollide = false, Name = "Tag" })
	text(billboard(tag, v(20, 6, 0), Vector3.zero, 200), { Name = "Label", Size = UDim2.fromScale(1, 1), Text = zone.egg, TextColor3 = pale })

	-- the river falls off the edge
	local flow = Landscape.RIVER
	local glows = zone.water ~= nil and i ~= 8 -- lava, ghostly slime and neon
	local water = zone.water or rgb(120, 205, 255)
	local lip = c + flow * (R + 1.5)
	local face = CFrame.lookAt(lip, lip + flow)
	local fall = part(
		g,
		"Block",
		v(7.5, 62, 1.6),
		face * CFrame.new(0, -32.4, -0.5),
		water,
		if glows then M.Neon else M.Glass,
		{ Name = "Waterfall", CanCollide = false, Transparency = if i == 5 then 0 else 0.3, CastShadow = false }
	)
	for k = -1, 1 do
		part(
			g,
			"Block",
			v(0.9, 58, 0.5),
			face * CFrame.new(k * 2.3, -31 + k, -1.4),
			water:Lerp(if i == 5 then rgb(255, 240, 90) else Color3.new(1, 1, 1), 0.7),
			M.Neon,
			{ CanCollide = false, Transparency = 0.45, CastShadow = false }
		)
	end
	local mist = Instance.new("ParticleEmitter")
	mist.Color = roblox.ColorSequence.new(water:Lerp(Color3.new(1, 1, 1), if i == 5 then 0.3 else 0.8))
	mist.Size = roblox.NumberSequence.new(2.5, 6)
	mist.Transparency = roblox.NumberSequence.new(0.6, 1)
	mist.Lifetime = roblox.NumberRange.new(1, 2)
	mist.Speed = roblox.NumberRange.new(2, 6)
	mist.SpreadAngle = roblox.Vector2.new(60, 60)
	mist.Acceleration = v(0, -14, 0)
	mist.Rate = 14
	mist.LightEmission = 0.4
	mist.Parent = fall
	local pond = Config.pondPosition(i)
	for k = 0, 13 do -- stones around the pond, open towards the river
		local t = k / 14 * math.pi * 2
		local at = pond + v(math.cos(t), 0, math.sin(t)) * (Config.POND_RADIUS + 1)
		if v(math.cos(t), 0, math.sin(t)):Dot(flow) < 0.8 then
			part(g, "Round", v(rand(2.4, 4), rand(1.6, 2.6), rand(2.4, 3.6)), CFrame.new(at) * CFrame.Angles(0, t, 0), zone.rock:Lerp(Color3.new(1, 1, 1), rand(0.05, 0.25)), M.Slate)
		end
	end
	if i <= 2 or i == 6 then
		for k = 0, 4 do
			D.lily(g, CFrame.new(pond + v(math.cos(k * 1.9) * (4 + k), -0.75, math.sin(k * 1.9) * (4 + k))) * CFrame.Angles(0, k, 0), rand(0.8, 1.2))
		end
	end

	-- scenery on the hills around the rim, clear of the bridges, eggs and river
	local theme = THEMES[i]
	local function clear(at, gap)
		return (at - e).Magnitude > gap + 7 and math.abs(at.X) > gap and (at - pond).Magnitude > Config.POND_RADIUS + 5 and (at - c - flow * (R - 5)).Magnitude > 16
	end
	local green = if i == 1 then rgb(84, 178, 88) elseif i == 6 then rgb(74, 128, 98) else zone.accent
	for k = 0, 37 do
		local t = k / 38 * math.pi * 2 + rand(-0.06, 0.06)
		local r = rand(R - 16, R - 5)
		local at = c + v(math.sin(t) * r, 0, math.cos(t) * r)
		local ground = clear(at, 17) and grounded(at)
		local kind = theme[math.floor(rand(1, 5.999))]
		if ground then
			D[kind](
				g,
				CFrame.new(ground) * CFrame.Angles(0, rand(0, 6), 0),
				rand(0.8, 1.45),
				if kind == "mushroom" then zone.accent else green,
				if i == 1 then rgb(150, 214, 104) else zone.color:Lerp(zone.rock, 0.3),
				zone.rock
			)
		end
	end
	for k = 1, 34 do -- small things to look at in the middle
		local t, r = rand(0, 6.28), rand(16, R - 20)
		local at = c + v(math.sin(t) * r, 0, math.cos(t) * r)
		local ground = clear(at, 12) and grounded(at)
		if ground then
			local cf, s = CFrame.new(ground) * CFrame.Angles(0, rand(0, 6), 0), rand(0.7, 1.2)
			if i == 1 then
				D[if k % 3 == 0 then "tuft" else "flower"](g, cf, s, ({ rgb(255, 130, 170), rgb(255, 255, 255), rgb(170, 140, 255) })[k % 3 + 1])
			elseif i == 8 then
				if k % 3 == 0 then
					part(g, "Round", v(2, 1.7, 2) * s, cf * CFrame.new(0, 0.4 * s, 0), SWEETS[k % 5 + 1], nil, GHOST)
				else
					D.flower(g, cf, s, SWEETS[k % 5 + 1])
				end
			elseif i == 9 and k % 3 > 0 then
				cloud(g, cf, 0.42 * s, CLOUD)
			elseif i == 11 then
				part(g, "Block", v(3, 0.2, 3) * s, cf * CFrame.new(0, 0.2, 0), NEONS[k % 4 + 1], M.Neon, GHOST)
				part(g, "Block", v(2.4, 0.3, 2.4) * s, cf * CFrame.new(0, 0.2, 0), rgb(40, 36, 70), M.Metal, GHOST)
			elseif i >= 4 and k % 3 == 0 then
				shard(g, cf * CFrame.new(0, -0.3, 0) * CFrame.Angles(0.2, 0, 0.25), 0.7 * s, 1.6 * s, pale, M.Neon)
			else
				D.tuft(g, cf, s, zone.accent:Lerp(zone.color, 0.4))
			end
		end
	end
end

-- sky dressing -----------------------------------------------------------------------
local sky = group("Sky", map)
for k = 1, 60 do
	local side = if k % 2 == 0 then 1 else -1
	local at = v(side * rand(210, 420), rand(-50, 60), rand(-260, 3100))
	if at.Z < 260 then
		at = v(side * rand(330, 480), at.Y, at.Z)
	end
	if k % 5 == 0 then
		local r = rand(14, 26)
		disc(sky, at, r, at.Y, 4, rgb(118, 198, 110), M.Grass, { CanCollide = false })
		part(sky, "Round", v(r * 1.9, r * 1.7, r * 1.9), CFrame.new(at - v(0, r * 0.5 + 2, 0)), rgb(124, 104, 92), M.Slate, { CanCollide = false })
		D.tree(sky, CFrame.new(at), 1.6, rgb(92, 186, 92), rgb(150, 214, 104))
	end
end
for k = 1, 125 do -- a sea of clouds far below
	local at = v(rand(-620, 620), rand(-150, -115), rand(-420, 3300))
	for j = 0, 2 do
		local s = rand(70, 130)
		part(
			sky,
			"Round",
			v(s, s * 0.34, s * 0.8),
			CFrame.new(at + v(j * 46 - 46, rand(-6, 8), rand(-24, 24))),
			rgb(255, 255, 255):Lerp(rgb(214, 224, 255), rand(0, 0.7)),
			nil,
			{ CanCollide = false, CanQuery = false, CastShadow = false, Transparency = if k % 3 == 0 then 0.35 else 0.1 }
		)
	end
end

fs.writeDir("assets")
fs.writeFile("assets/Map.rbxm", roblox.serializeModel({ map }))
print(`Baked map: {#map:GetDescendants()} instances`)
