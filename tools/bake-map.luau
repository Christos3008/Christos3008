-- Generates assets/Map.rbxm: `lune run tools/bake-map`. The result can also be edited by hand in Studio.
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local Loader = require("./loader")
local load = Loader.shared()
local Config = load("Config")
local Landscape = load("Landscape")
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
-- Dreamtide and The Beyond ----------------------------------------------------
-- q(g, at, s) makes shape makers that work in the decoration's own space, already scaled:
-- box / o (ellipsoid) / cyl (upright cylinder) / wheel (cylinder facing the viewer), each (x, y, z, sx, sy, sz, color, material, rotation)
local function deg(x, y, z)
	return CFrame.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0))
end
local FACING = CFrame.Angles(0, math.pi / 2, 0)
local function q(g, at, s)
	local function maker(shape, pre, swap)
		return function(x, y, z, sx, sy, sz, color, material, rotation, props)
			local size = if swap then v(sy, sx, sz) elseif pre == FACING then v(sz, sy, sx) else v(sx, sy, sz)
			local soft = shape == "Round" or material == M.Neon or math.max(sx, sy, sz) < 2.4
			return part(g, shape, size * s, at * CFrame.new(x * s, y * s, z * s) * (rotation or CFrame.identity) * pre, color, material, props or (if soft then GHOST else nil))
		end
	end
	return { box = maker("Block", CFrame.identity), o = maker("Round", CFrame.identity), cyl = maker("Cylinder", UP, true), wheel = maker("Cylinder", FACING), wedge = maker("Wedge", CFrame.identity) }
end
local WHITE, BLACK, GOLD, BROWN = rgb(250, 250, 252), rgb(34, 30, 46), rgb(255, 204, 72), rgb(128, 86, 58)
local STEEL, RED, LEAFY = rgb(150, 158, 178), rgb(232, 70, 74), rgb(92, 182, 92)
local TOY = { rgb(255, 92, 92), rgb(76, 160, 255), rgb(255, 208, 70), rgb(96, 210, 112), rgb(190, 120, 255) }
local function toy()
	return TOY[math.floor(rand(1, 5.99))]
end
local function grove(trunk, tone, tip) -- a light tree: trunk and four puffs
	return function(g, at, s)
		local k = q(g, at, s)
		k.cyl(0, 3, 0, 1.4, 7.4, 1.4, trunk, M.Wood)
		for i = 0, 2 do
			k.o(math.cos(i * 2.1) * 2, 7.4 + i * 0.5, math.sin(i * 2.1) * 2, 5.4, 4, 5.4, tone, LEAF)
		end
		k.o(0, 9.8, 0, 5, 3.6, 5, tip, LEAF)
	end
end
D.sakura = grove(rgb(112, 76, 70), rgb(255, 160, 196), rgb(255, 208, 226))
D.jungle = grove(rgb(120, 86, 56), rgb(52, 142, 66), rgb(108, 190, 78))
D.olive = grove(rgb(150, 126, 98), rgb(130, 158, 96), rgb(176, 196, 126))
D.maple = grove(rgb(126, 84, 58), rgb(244, 138, 50), rgb(255, 190, 80))
D.paperTree = grove(WHITE, rgb(255, 160, 150), rgb(255, 212, 150))
function D.torii(g, at, s)
	local k = q(g, at, s)
	for side = -1, 1, 2 do
		k.cyl(side * 3, 4, 0, 1, 9, 1, RED, nil, deg(0, 0, side * 3))
	end
	k.box(0, 8.6, 0, 9.6, 1, 1.4, RED)
	k.box(0, 9.4, 0, 10.8, 0.6, 1.8, BLACK)
	k.box(0, 6.6, 0, 7.4, 0.7, 0.9, RED)
end
function D.bamboo(g, at, s)
	local k = q(g, at, s)
	for i = 0, 3 do
		local x, z = math.cos(i * 1.7) * 1.2, math.sin(i * 1.7) * 1.2
		k.cyl(x, 5 + i * 0.6, z, 0.7, 11 + i, 0.7, if i % 2 == 0 then rgb(126, 190, 88) else rgb(150, 206, 104), nil, deg(i * 3 - 4, 0, 4 - i * 3))
		k.o(x * 1.8, 10 + i * 0.5, z * 1.8, 3.4, 0.5, 1.2, LEAFY, LEAF, deg(0, i * 80, -18))
	end
end
function D.stoneLantern(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 0.4, 0, 3, 1, 3, STEEL, M.Slate)
	k.cyl(0, 2, 0, 1.1, 3, 1.1, STEEL, M.Slate)
	k.box(0, 4, 0, 1.9, 1.5, 1.9, rgb(255, 226, 150), M.Neon)
	k.box(0, 5.1, 0, 3.4, 0.7, 3.4, STEEL, M.Slate)
	k.o(0, 5.7, 0, 1, 1, 1, STEEL, M.Slate)
end
function D.fern(g, at, s)
	local k = q(g, at, s)
	for i = 0, 6 do
		k.o(math.sin(i * 0.9) * 2, 1.8, math.cos(i * 0.9) * 2, 1.2, 0.4, 5, if i % 2 == 0 then rgb(72, 160, 72) else rgb(104, 190, 84), LEAF, deg(0, math.deg(i * 0.9), 0) * deg(-32, 0, 0))
	end
end
function D.bones(g, at, s) -- ribs of something big
	local k = q(g, at, s)
	local bone = rgb(244, 234, 210)
	for i = 0, 3 do
		for side = -1, 1, 2 do
			k.o(side * 1.9, 2.4 - i * 0.2, i * 2.2 - 3, 0.7, 5.4 - i * 0.5, 0.7, bone, nil, deg(0, 0, side * -24))
		end
	end
	k.o(0, 4.6, 0.2, 0.9, 0.9, 8.8, bone)
	k.o(0, 1.6, -5.4, 3, 2.6, 3.8, bone)
	k.o(1, 2, -6.6, 0.9, 0.9, 0.9, BLACK)
	k.o(-1, 2, -6.6, 0.9, 0.9, 0.9, BLACK)
end
function D.wreck(g, at, s) -- the front half of a ship
	local k = q(g, at, s)
	k.box(0, 1.6, 0, 5, 3.4, 8, BROWN, M.WoodPlanks, deg(-10, 0, 8))
	k.wedge(0, 2.4, -5.6, 5, 3.4, 4, rgb(146, 100, 66), M.WoodPlanks, deg(-10, 180, -8))
	k.cyl(0, 7, 1, 0.8, 11, 0.8, rgb(150, 110, 76), M.Wood, deg(-8, 0, 6))
	k.box(-0.6, 8.6, 0.6, 5.4, 4.6, 0.25, BLACK, M.Fabric, deg(-8, 0, 6))
	k.o(-0.6, 8.8, 0.36, 1.7, 1.7, 0.3, WHITE)
end
function D.barrels(g, at, s)
	local k = q(g, at, s)
	for i, spot in { { 0, 1.4, 0 }, { 2.7, 1.4, 0.5 }, { 1.3, 4, 0.2 } } do
		k.cyl(spot[1], spot[2], spot[3], 2.3, 2.8, 2.3, if i == 2 then rgb(150, 104, 66) else BROWN, M.WoodPlanks)
		k.cyl(spot[1], spot[2], spot[3], 2.5, 0.4, 2.5, STEEL, M.Metal)
	end
end
function D.hoard(g, at, s) -- an open chest on a heap of gold
	local k = q(g, at, s)
	k.o(0, 0.2, 0, 6.4, 2.2, 5.6, GOLD, M.Metal)
	k.box(0, 2, 0.3, 3.2, 1.8, 2.2, BROWN, M.WoodPlanks)
	k.box(0, 3.5, 1.4, 3.2, 0.9, 2.2, rgb(150, 100, 60), M.WoodPlanks, deg(-60, 0, 0))
	k.o(0, 2.9, 0.2, 2.6, 1, 1.7, GOLD, M.Neon)
	k.box(1.9, 1.5, -1.6, 0.9, 0.9, 0.9, rgb(255, 90, 120), M.Neon, deg(45, 0, 45))
	k.box(-2, 1.3, -1.3, 0.8, 0.8, 0.8, rgb(90, 200, 255), M.Neon, deg(45, 0, 45))
end
function D.blocks(g, at, s)
	local k = q(g, at, s)
	local y = 1.7
	for i = 0, 3 do
		local size = 3.6 - i * 0.5
		k.box(rand(-0.3, 0.3), y, rand(-0.3, 0.3), size, size, size, TOY[i % 5 + 1], nil, deg(0, i * 21, 0))
		y += size - 0.25
	end
end
function D.crayon(g, at, s)
	local k = q(g, at, s)
	local tone = toy()
	k.cyl(0, 4, 0, 2.2, 9, 2.2, tone)
	k.cyl(0, 4, 0, 2.35, 5, 2.35, tone:Lerp(WHITE, 0.6))
	k.cyl(0, 9, 0, 1.4, 1.4, 1.4, tone)
	k.o(0, 9.8, 0, 1.3, 2, 1.3, tone)
end
function D.top(g, at, s) -- a spinning top
	local k = q(g, at * CFrame.Angles(0.2, 0, 0.15), s)
	local tone = toy()
	k.o(0, 2.2, 0, 4.8, 3, 4.8, tone)
	k.cyl(0, 2.4, 0, 5, 0.7, 5, WHITE)
	k.o(0, 0.6, 0, 1.6, 2.6, 1.6, GOLD, M.Metal)
	k.cyl(0, 4.4, 0, 0.7, 2, 0.7, GOLD, M.Metal)
	k.o(0, 5.5, 0, 1.2, 1.2, 1.2, tone)
end
function D.drum(g, at, s)
	local k = q(g, at, s)
	local tone = toy()
	k.cyl(0, 1.7, 0, 5, 3.2, 5, tone)
	k.cyl(0, 3.3, 0, 5.3, 0.5, 5.3, GOLD, M.Metal)
	k.cyl(0, 0.3, 0, 5.3, 0.5, 5.3, GOLD, M.Metal)
	k.cyl(0, 3.6, 0, 4.8, 0.2, 4.8, WHITE)
	k.cyl(0.6, 4, 0, 0.4, 5, 0.4, BROWN, M.Wood, deg(70, 20, 0))
	k.o(1.4, 4.9, 2.2, 0.9, 0.9, 0.9, WHITE)
end
local function gear(k, x, y, z, r, tone)
	k.wheel(x, y, z, r * 2, r * 2, 1, tone, M.Metal)
	k.wheel(x, y, z, r * 0.8, r * 0.8, 1.2, rgb(90, 66, 48), M.Metal)
	for i = 0, 7 do
		local t = i / 8 * math.pi * 2
		k.box(x + math.cos(t) * r, y + math.sin(t) * r, z, 1, 1, 0.9, tone, M.Metal, CFrame.Angles(0, 0, t))
	end
end
function D.gears(g, at, s)
	local k = q(g, at, s)
	gear(k, 0, 3, 0, 3, rgb(214, 160, 72))
	gear(k, 3.9, 5.6, 0.2, 1.7, rgb(188, 112, 62))
end
function D.clockTower(g, at, s)
	local k = q(g, at, s)
	k.box(0, 5.6, 0, 4, 12, 4, rgb(150, 104, 70), M.Brick)
	k.box(0, 11.8, 0, 4.8, 0.7, 4.8, GOLD, M.Metal)
	for _, z in { -2.1, 2.1 } do
		k.wheel(0, 9, z, 3.1, 3.1, 0.3, rgb(255, 246, 214), M.Neon)
		k.box(0, 9.5, z * 1.08, 0.24, 1.2, 0.2, BLACK)
		k.box(0.4, 9, z * 1.08, 0.9, 0.24, 0.2, BLACK)
	end
	k.o(0, 13, 0, 4.4, 3.6, 4.4, rgb(188, 112, 62), M.Metal)
	k.cyl(0, 15.4, 0, 0.4, 2.4, 0.4, GOLD, M.Metal)
end
function D.boiler(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 2.6, 0, 4, 5.4, 4, rgb(188, 112, 62), M.Metal)
	k.o(0, 5.4, 0, 4, 2.6, 4, rgb(214, 160, 72), M.Metal)
	k.cyl(2.8, 4, 0, 0.9, 8, 0.9, STEEL, M.Metal)
	k.cyl(2.8, 8.2, 0, 1.4, 0.6, 1.4, GOLD, M.Metal)
	k.wheel(0, 3, -2, 1.7, 1.7, 0.4, WHITE, M.Neon)
	k.o(2.8, 9.4, 0, 1.8, 1.4, 1.8, WHITE, nil, nil, { CanCollide = false, Transparency = 0.45, CastShadow = false })
end
function D.hay(g, at, s)
	local k = q(g, at, s)
	k.wheel(0, 2, 0, 4.2, 4.2, 3.4, rgb(238, 200, 96), M.Fabric)
	k.wheel(0, 2, 0, 1.6, 1.6, 3.6, rgb(206, 160, 66), M.Fabric)
	k.box(3.6, 1, 0.6, 2.6, 2, 2, rgb(246, 212, 110), M.Fabric)
end
function D.windmill(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 5, 0, 5, 11, 5, rgb(250, 240, 222), M.Brick)
	k.cyl(0, 1, 0, 5.8, 2, 5.8, rgb(176, 120, 82), M.Brick)
	k.o(0, 11, 0, 5.6, 4.4, 5.6, RED)
	for i = 0, 3 do
		k.box(math.cos(i * math.pi / 2 + 0.6) * 3.2, 10.6 + math.sin(i * math.pi / 2 + 0.6) * 3.2, -3.4, 5.6, 1.7, 0.25, WHITE, M.Fabric, CFrame.Angles(0, 0, i * math.pi / 2 + 0.6))
	end
	k.o(0, 10.6, -3.5, 1.2, 1.2, 1.2, GOLD, M.Metal)
	k.box(0, 1.7, -2.5, 1.7, 3.2, 0.4, BROWN, M.WoodPlanks)
end
function D.corn(g, at, s)
	local k = q(g, at, s)
	for i = 0, 2 do
		local x, z = math.cos(i * 2.1) * 1.3, math.sin(i * 2.1) * 1.3
		k.cyl(x, 2.6, z, 0.4, 5.6, 0.4, rgb(110, 176, 76))
		k.o(x + 0.4, 3.8, z, 0.9, 2.2, 0.9, GOLD)
		k.o(x, 2, z, 3, 0.3, 0.9, LEAFY, LEAF, deg(0, i * 70, 24))
	end
end
function D.scarecrow(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 3, 0, 0.5, 7, 0.5, BROWN, M.Wood)
	k.box(0, 4.4, 0, 6, 0.7, 0.7, rgb(214, 90, 70), M.Fabric)
	k.box(0, 3.8, 0, 2, 2.6, 1.2, rgb(214, 90, 70), M.Fabric)
	k.o(0, 6.3, 0, 2, 2, 2, rgb(240, 208, 130), M.Fabric)
	k.cyl(0, 7.2, 0, 3.2, 0.3, 3.2, rgb(196, 150, 70), M.Fabric)
	k.o(0, 7.8, 0, 1.6, 1.4, 1.6, rgb(196, 150, 70), M.Fabric)
end
function D.tent(g, at, s)
	local k = q(g, at, s)
	local tone = toy()
	for i = 0, 7 do
		local t = i / 8 * math.pi * 2
		k.box(math.cos(t) * 3, 2, math.sin(t) * 3, 0.5, 4, 2.5, if i % 2 == 0 then tone else WHITE, M.Fabric, CFrame.Angles(0, -t, 0))
		k.box(math.cos(t) * 1.7, 5.3, math.sin(t) * 1.7, 0.4, 4.2, 2, if i % 2 == 0 then tone else WHITE, M.Fabric, CFrame.Angles(0, -t, 0) * deg(0, 0, 46))
	end
	k.cyl(0, 7.8, 0, 0.3, 2.6, 0.3, GOLD, M.Metal)
	k.wedge(0.9, 8.6, 0, 0.2, 1, 1.6, tone, nil, deg(0, 90, 0))
end
function D.ferris(g, at, s)
	local k = q(g, at, s)
	for i = 0, 11 do
		local t = i / 12 * math.pi * 2
		k.box(math.cos(t) * 6, 8 + math.sin(t) * 6, 0, 0.5, 3.3, 0.5, if i % 2 == 0 then GOLD else rgb(255, 90, 170), M.Neon, CFrame.Angles(0, 0, t))
		if i % 2 == 0 then
			k.box(math.cos(t) * 6, 7.2 + math.sin(t) * 6, 0, 1.5, 1.3, 1.8, TOY[i / 2 % 5 + 1])
			k.box(math.cos(t) * 3, 8 + math.sin(t) * 3, 0, 6, 0.3, 0.3, STEEL, M.Metal, CFrame.Angles(0, 0, t))
		end
	end
	for side = -1, 1, 2 do
		k.box(side * 1.9, 4, 1, 0.6, 9, 0.6, STEEL, M.Metal, deg(0, 0, side * 24))
	end
	k.o(0, 8, 0, 1.7, 1.7, 1.7, GOLD, M.Neon)
end
function D.balloons(g, at, s)
	local k = q(g, at, s)
	k.box(0, 0.6, 0, 1.2, 1.2, 1.2, GOLD)
	for i = 0, 4 do
		local x, y, z = math.cos(i * 1.26) * 1.5, 6 + i % 3 * 1.1, math.sin(i * 1.26) * 1.5
		k.o(x, y, z, 2, 2.5, 2, TOY[i + 1])
		k.cyl(x / 2, y / 2 - 0.2, z / 2, 0.1, y - 1.6, 0.1, WHITE, nil, CFrame.Angles(z / y, 0, -x / y))
	end
end
function D.pagoda(g, at, s)
	local k = q(g, at, s)
	for i = 0, 2 do
		local w = 5.4 - i * 1.2
		k.box(0, 1.6 + i * 3.4, 0, w, 2.8, w, rgb(226, 88, 72))
		k.box(0, 3.3 + i * 3.4, 0, w + 2.6, 0.6, w + 2.6, rgb(46, 146, 108))
		k.box(0, 3.7 + i * 3.4, 0, w + 1.2, 0.5, w + 1.2, rgb(70, 186, 138))
	end
	k.cyl(0, 11.6, 0, 0.5, 2.6, 0.5, GOLD, M.Metal)
	k.o(0, 12.8, 0, 0.9, 0.9, 0.9, GOLD, M.Neon)
end
function D.jade(g, at, s) -- a jade lion
	local k = q(g, at, s)
	local tone = rgb(96, 206, 156)
	k.box(0, 0.7, 0, 4.4, 1.6, 4.8, STEEL, M.Slate)
	k.o(0, 3, 0.6, 3, 3.6, 3.4, tone)
	k.o(0, 5.4, -0.6, 3.6, 3.2, 3, rgb(60, 164, 118))
	k.o(0, 5.3, -1.3, 2.4, 2.2, 2, tone)
	for side = -1, 1, 2 do
		k.o(side * 0.9, 2.2, -1.4, 1, 2.4, 1.2, tone)
		k.o(side * 0.5, 5.6, -2.2, 0.4, 0.5, 0.3, GOLD, M.Neon)
	end
end
function D.column(g, at, s, a)
	local k = q(g, at, s)
	local h = if rand(0, 1) > 0.4 then rand(9, 13) else rand(3, 5)
	k.box(0, 0.5, 0, 4, 1.2, 4, WHITE, M.Marble)
	k.cyl(0, h / 2 + 0.6, 0, 2.4, h, 2.4, rgb(246, 242, 232), M.Marble)
	if h > 6 then
		k.box(0, h + 0.8, 0, 3.8, 1, 3.8, WHITE, M.Marble)
		k.o(0, h + 2.3, 0, 1.8, 2.2, 1.8, a, M.Neon)
	else
		k.cyl(3.4, 1, 1, 2.2, 4, 2.2, rgb(246, 242, 232), M.Marble, deg(84, 30, 0))
	end
end
function D.temple(g, at, s)
	local k = q(g, at, s)
	k.box(0, 0.5, 0, 9, 1.2, 7, WHITE, M.Marble)
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			k.cyl(x * 3.4, 4, z * 2.4, 1.1, 6, 1.1, rgb(246, 242, 232), M.Marble)
		end
	end
	k.box(0, 7.3, 0, 9, 0.9, 7, WHITE, M.Marble)
	k.wedge(0, 8.9, -1.75, 9, 2.4, 3.5, GOLD, M.Metal)
	k.wedge(0, 8.9, 1.75, 9, 2.4, 3.5, GOLD, M.Metal, deg(0, 180, 0))
	k.o(0, 2.8, 0, 1.7, 2.6, 1.7, GOLD, M.Neon)
end
function D.book(g, at, s)
	local k = q(g, at, s)
	local tone = toy():Lerp(BLACK, 0.2)
	k.box(0, 4, 0, 5.4, 7.6, 1.5, rgb(255, 248, 228))
	k.box(0, 4, -0.9, 6, 8.2, 0.4, tone)
	k.box(0, 4, 0.9, 6, 8.2, 0.4, tone)
	k.box(-2.9, 4, 0, 0.5, 8.2, 2.2, tone)
	k.box(0.2, 5, -1.15, 2.6, 2.6, 0.2, GOLD, M.Metal, deg(0, 0, 45))
end
function D.beanstalk(g, at, s)
	local k = q(g, at, s)
	for i = 0, 7 do
		local t = i * 1.1
		k.o(math.cos(t) * 0.9, 1.2 + i * 2, math.sin(t) * 0.9, 1.5, 3, 1.5, rgb(86, 168, 72), nil, CFrame.Angles(math.cos(t) * 0.35, 0, math.sin(t) * 0.35))
		if i % 2 == 0 then
			k.o(math.cos(t) * 2.4, 2.4 + i * 2, math.sin(t) * 2.4, 2.8, 0.4, 1.8, rgb(120, 206, 90), LEAF, CFrame.Angles(0, -t, 0.3))
		end
	end
	k.o(0, 17.6, 0, 6, 2.2, 5, WHITE)
	k.o(2.2, 17, 0.8, 4, 1.8, 3.6, rgb(232, 240, 255))
end
function D.toadHouse(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 2, 0, 4, 4.4, 4, rgb(255, 244, 222))
	k.o(0, 5, 0, 8, 4.4, 8, rgb(236, 78, 96))
	for i = 0, 4 do
		k.o(math.cos(i * 1.26) * 2.6, 6.2, math.sin(i * 1.26) * 2.6, 1.6, 0.8, 1.6, WHITE)
	end
	k.box(0, 1.5, -2, 1.5, 2.8, 0.4, BROWN, M.WoodPlanks)
	k.o(1.4, 3, -1.7, 0.9, 0.9, 0.5, rgb(255, 230, 130), M.Neon)
end
function D.waste(g, at, s, a) -- leaking barrels
	local k = q(g, at, s)
	for i = 0, 2 do
		local x, z = math.cos(i * 2.1) * 1.6, math.sin(i * 2.1) * 1.6
		k.cyl(x, 1.7, z, 2.4, 3.4, 2.4, if i == 1 then rgb(74, 78, 90) else rgb(246, 200, 50), M.Metal)
		k.cyl(x, 2.6, z, 2.55, 0.35, 2.55, BLACK, M.Metal)
	end
	k.cyl(1.2, 0.15, -2.4, 6, 0.3, 5, a, M.Neon)
	k.o(0, 3.7, 0, 1.4, 1, 1.4, a, M.Neon)
end
function D.cooling(g, at, s, a)
	local k = q(g, at, s)
	k.cyl(0, 1.6, 0, 7.4, 3.4, 7.4, rgb(172, 176, 170), M.Concrete)
	k.cyl(0, 5, 0, 5.8, 4, 5.8, rgb(186, 190, 184), M.Concrete)
	k.cyl(0, 8.6, 0, 6.6, 3.4, 6.6, rgb(172, 176, 170), M.Concrete)
	k.cyl(0, 10.3, 0, 5.4, 0.3, 5.4, a, M.Neon)
	k.cyl(0, 6.8, 0, 6.1, 0.6, 6.1, RED)
	k.o(0.5, 12.4, 0, 5, 3, 5, a:Lerp(WHITE, 0.5), nil, nil, { CanCollide = false, Transparency = 0.5, CastShadow = false })
end
function D.pipes(g, at, s, a)
	local k = q(g, at, s)
	k.cyl(-2, 2.6, 0, 1.5, 5.6, 1.5, rgb(110, 124, 96), M.Metal)
	k.cyl(2, 1.6, 0, 1.5, 3.6, 1.5, rgb(110, 124, 96), M.Metal)
	k.wheel(0, 5.4, 0, 1.5, 1.5, 5.6, rgb(130, 146, 112), M.Metal, deg(0, 90, 0))
	k.o(2.8, 5, 0, 2, 2, 2, rgb(130, 146, 112), M.Metal)
	k.o(2.8, 3.8, 0, 1.2, 1.6, 1.2, a, M.Neon)
	k.wheel(-2, 3.4, -1, 1.6, 1.6, 0.4, RED, M.Metal)
end
function D.keep(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 5, 0, 5, 11, 5, rgb(92, 78, 88), M.Cobblestone)
	for i = 0, 5 do
		k.box(math.cos(i * 1.047) * 2.5, 11, math.sin(i * 1.047) * 2.5, 1.2, 1.8, 1.2, rgb(112, 94, 104), M.Cobblestone, CFrame.Angles(0, -i * 1.047, 0))
	end
	k.box(0, 6.6, -2.5, 1.2, 2.2, 0.4, rgb(255, 160, 60), M.Neon)
	k.box(2.6, 7, 0, 0.3, 5, 2, RED, M.Fabric)
	k.cyl(0, 13, 0, 0.4, 4, 0.4, BROWN, M.Wood)
	k.o(0, 15, 0, 1.6, 2, 1.6, rgb(255, 150, 50), M.Neon)
end
function D.skull(g, at, s)
	local k = q(g, at, s)
	local bone = rgb(236, 224, 200)
	k.o(0, 2.6, 0, 5, 4.4, 5, bone)
	k.o(0, 1.6, -3.4, 3.4, 2.6, 4, bone)
	for side = -1, 1, 2 do
		k.o(side * 1.3, 3.2, -1.9, 1.3, 1.2, 1.2, rgb(255, 120, 40), M.Neon)
		k.o(side * 2.2, 4.8, 1.4, 0.9, 4.4, 0.9, bone, nil, deg(-40, 0, side * -20))
		k.o(side * 0.9, 0.5, -4.6, 0.5, 1.3, 0.5, WHITE)
	end
end
function D.char(g, at, s)
	local k = q(g, at, s)
	local coal = rgb(56, 44, 50)
	k.cyl(0, 3.6, 0, 1.4, 8, 1.4, coal, M.Wood, deg(4, 0, -6))
	k.cyl(1.7, 6.6, 0, 0.8, 4.6, 0.8, coal, M.Wood, deg(0, 0, -46))
	k.cyl(-1, 7.6, 0.8, 0.7, 4, 0.7, coal, M.Wood, deg(24, 0, 34))
	k.o(3.2, 8.2, 0, 1, 1.4, 1, rgb(255, 130, 40), M.Neon)
	k.o(-2, 9.2, 1.4, 0.8, 1.2, 0.8, rgb(255, 180, 60), M.Neon)
end
function D.boulder(g, at, s, _, b)
	local k = q(g, at, s)
	k.o(0, 1.6, 0, 6, 4.6, 5.4, b, M.Slate, deg(12, 30, 8))
	k.o(-1.2, 3, -1.8, 1.8, 1.8, 1.2, b:Lerp(BLACK, 0.25), M.Slate)
	k.o(1.3, 2, -2.2, 1.3, 1.3, 0.9, b:Lerp(BLACK, 0.25), M.Slate)
	k.o(3, 0.8, 1, 2.8, 2, 2.6, b:Lerp(WHITE, 0.15), M.Slate)
end
function D.lander(g, at, s)
	local k = q(g, at, s)
	for i = 0, 3 do
		local t = i * math.pi / 2 + 0.78
		k.cyl(math.cos(t) * 3, 1.8, math.sin(t) * 3, 0.5, 4.8, 0.5, STEEL, M.Metal, CFrame.Angles(math.sin(t) * -0.5, 0, math.cos(t) * 0.5))
		k.cyl(math.cos(t) * 4, 0.2, math.sin(t) * 4, 1.6, 0.4, 1.6, GOLD, M.Metal)
	end
	k.cyl(0, 3.8, 0, 5, 1.8, 5, GOLD, M.Foil)
	k.o(0, 6, 0, 4.4, 4, 4.4, WHITE)
	k.o(0, 6.2, -1.6, 2, 1.8, 1.6, rgb(90, 200, 255), M.Neon)
	k.cyl(0, 8.8, 0, 0.25, 2.4, 0.25, STEEL, M.Metal)
	k.o(0, 10, 0, 0.8, 0.8, 0.8, RED, M.Neon)
end
function D.dome(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 0.7, 0, 8, 1.6, 8, STEEL, M.Metal)
	k.o(0, 1.4, 0, 7.4, 8, 7.4, rgb(160, 226, 255), M.Glass, nil, { CanCollide = false, Transparency = 0.55, CastShadow = false })
	k.cyl(0, 2.4, 0, 0.8, 2.4, 0.8, BROWN, M.Wood)
	k.o(0, 4, 0, 3, 2.4, 3, LEAFY, LEAF)
	k.box(0, 1.6, -4, 2.2, 3, 1.4, STEEL, M.Metal)
end
function D.flag(g, at, s, a)
	local k = q(g, at, s)
	k.cyl(0, 3.6, 0, 0.35, 8, 0.35, STEEL, M.Metal)
	k.box(1.9, 6.4, 0, 3.6, 2.2, 0.2, a, M.Fabric)
	k.o(1.9, 6.4, -0.1, 1.1, 1.1, 0.3, WHITE)
	k.o(0, 0.2, 0, 2, 1, 2, rgb(170, 174, 190), M.Slate)
end
function D.scrap(g, at, s)
	local k = q(g, at, s)
	k.box(0, 1.4, 0, 4.4, 2.8, 3.4, rgb(190, 104, 64), M.CorrodedMetal, deg(6, 20, 8))
	k.box(1.8, 3.4, 0.6, 2.6, 1.8, 3, STEEL, M.Metal, deg(-10, 60, 20))
	gear(k, -2.4, 2.6, -1.8, 1.6, rgb(160, 96, 66))
	k.cyl(-0.6, 4.4, 0.6, 0.8, 4.4, 0.8, STEEL, M.Metal, deg(24, 0, 28))
end
function D.dish(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 2.6, 0, 0.9, 5.6, 0.9, STEEL, M.Metal)
	k.o(0, 6.4, -0.4, 6.4, 6.4, 1.6, WHITE, nil, deg(-34, 0, 0))
	k.o(0, 6.9, -1, 5.2, 5.2, 1, rgb(214, 126, 84), nil, deg(-34, 0, 0))
	k.cyl(0, 7.8, -2.2, 0.3, 3, 0.3, STEEL, M.Metal, deg(-124, 0, 0))
	k.o(0, 8.6, -3.4, 0.9, 0.9, 0.9, RED, M.Neon)
end
function D.mesa(g, at, s, _, b)
	local k = q(g, at, s)
	for i = 0, 3 do
		k.cyl(rand(-0.4, 0.4), 1.4 + i * 2.6, rand(-0.4, 0.4), 6.4 - i * 0.9, 2.8, 6 - i * 0.8, b:Lerp(if i % 2 == 0 then rgb(150, 70, 50) else rgb(250, 170, 110), 0.35), M.Sandstone)
	end
end
function D.note(g, at, s, a)
	local k = q(g, at, s)
	local tone = if rand(0, 1) > 0.5 then a else rgb(120, 226, 240)
	k.o(-1.9, 1.7, 0, 3, 2.3, 1.7, tone, nil, deg(0, 0, 18))
	k.o(2.4, 2.4, 0, 3, 2.3, 1.7, tone, nil, deg(0, 0, 18))
	k.box(-0.7, 5, 0, 0.6, 6.4, 0.6, tone)
	k.box(3.6, 5.7, 0, 0.6, 6.4, 0.6, tone)
	k.box(1.45, 8.4, 0, 4.9, 1.5, 0.7, tone, nil, deg(0, 0, 9))
end
function D.piano(g, at, s)
	local k = q(g, at, s)
	for i = -3, 3 do
		k.box(i * 1.05, 0.6, 0, 1, 1, 5, WHITE)
	end
	for _, i in { -2.5, -1.5, 0.5, 1.5, 2.5 } do
		k.box(i * 1.05, 1.2, 0.9, 0.6, 0.9, 3, BLACK)
	end
end
function D.speaker(g, at, s, a)
	local k = q(g, at, s)
	k.box(0, 4, 0, 4.4, 8, 3.4, rgb(64, 50, 110))
	k.wheel(0, 2.7, -1.7, 3.4, 3.4, 0.4, BLACK)
	k.wheel(0, 2.7, -1.9, 1.5, 1.5, 0.4, a, M.Neon)
	k.wheel(0, 6.2, -1.7, 2, 2, 0.4, BLACK)
	k.wheel(0, 6.2, -1.9, 0.9, 0.9, 0.4, rgb(120, 226, 240), M.Neon)
end
function D.crane(g, at, s)
	local k = q(g, at, s)
	local tone = if rand(0, 1) > 0.5 then WHITE else rgb(255, 150, 140)
	k.box(0, 3, 0, 2, 2, 2, tone, nil, deg(45, 0, 45))
	for side = -1, 1, 2 do
		k.box(side * 2.4, 4.6, 0, 4.2, 0.3, 2.4, tone, nil, deg(0, 0, side * 34))
	end
	k.box(0, 4.8, -2, 0.5, 3.6, 0.8, tone, nil, deg(30, 0, 0))
	k.box(0, 6.2, -3.3, 0.5, 0.7, 1.6, GOLD, nil, deg(-16, 0, 0))
	k.box(0, 4.6, 2.2, 0.5, 3.4, 0.8, tone, nil, deg(-42, 0, 0))
end
function D.pinwheel(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 4, 0, 0.5, 9, 0.5, WHITE)
	for i = 0, 3 do
		local t = i * math.pi / 2
		k.wedge(math.cos(t) * 1.7, 8.6 + math.sin(t) * 1.7, -0.5, 0.4, 2.4, 2.8, TOY[i + 1], nil, CFrame.Angles(0, 0, t) * FACING)
	end
	k.o(0, 8.6, -0.8, 0.9, 0.9, 0.7, GOLD)
end
function D.fold(g, at, s, _, b) -- a folded paper mountain
	local k = q(g, at, s)
	for i, spot in { { 0, 5, 8 }, { 2.8, 3, 5 }, { -2.8, 3.4, 5.6 } } do
		local tone = if i == 1 then b else rgb(150, 206, 255)
		k.wedge(spot[1], spot[2] / 2, -spot[3] / 4, 3, spot[2], spot[3] / 2, tone)
		k.wedge(spot[1], spot[2] / 2, spot[3] / 4, 3, spot[2], spot[3] / 2, tone:Lerp(BLACK, 0.1), nil, deg(0, 180, 0))
	end
end
function D.burger(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 0.9, 0, 6.4, 1.6, 6.4, rgb(236, 168, 88))
	k.cyl(0, 2.1, 0, 7, 0.6, 7, rgb(120, 206, 90))
	k.cyl(0, 2.9, 0, 6.6, 1.1, 6.6, rgb(120, 70, 46))
	k.box(0, 3.6, 0, 5.6, 0.3, 5.6, GOLD, nil, deg(0, 45, 0))
	k.o(0, 4.2, 0, 6.8, 4, 6.8, rgb(242, 178, 96))
	for i = 0, 4 do
		k.o(math.cos(i * 1.26) * 1.7, 5.9, math.sin(i * 1.26) * 1.7, 0.4, 0.3, 0.6, WHITE)
	end
end
function D.donut(g, at, s)
	local k = q(g, at, s)
	local glaze = SWEETS[math.floor(rand(1, 5.99))]
	for i = 0, 9 do
		local t = i / 10 * math.pi * 2
		k.o(math.cos(t) * 2.6, 3.8 + math.sin(t) * 2.6, 0, 2.6, 2.6, 2.4, rgb(232, 170, 96))
		k.o(math.cos(t) * 2.6, 3.8 + math.sin(t) * 2.6, -0.5, 2.3, 2.3, 2, glaze)
	end
end
function D.fries(g, at, s)
	local k = q(g, at, s)
	k.box(0, 1.8, 0, 4, 3.8, 2.4, RED, nil, deg(0, 0, 0))
	k.o(0, 2, -1.2, 1.7, 1.7, 0.4, GOLD)
	for i = 0, 7 do
		k.box((i % 4 - 1.5) * 0.9, 4.4 + i % 3 * 0.6, if i < 4 then -0.5 else 0.5, 0.65, 3.6, 0.65, rgb(255, 216, 110), nil, deg(i % 3 * 5 - 5, 0, i % 4 * 6 - 9))
	end
end
function D.soda(g, at, s)
	local k = q(g, at, s)
	local tone = toy()
	k.cyl(0, 3, 0, 3.4, 6, 3.4, tone)
	k.cyl(0, 3, 0, 3.55, 1.7, 3.55, WHITE)
	k.cyl(0, 6.2, 0, 3.9, 0.6, 3.9, WHITE)
	k.cyl(0.6, 8, 0, 0.6, 3.6, 0.6, RED, nil, deg(0, 0, -10))
end
function D.cone(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 1, 0, 1.4, 2.4, 1.4, rgb(230, 170, 100))
	k.cyl(0, 3, 0, 2.6, 2, 2.6, rgb(236, 180, 110))
	k.cyl(0, 4.3, 0, 3.6, 1, 3.6, rgb(230, 170, 100))
	k.o(0, 6, 0, 4, 3.6, 4, SWEETS[math.floor(rand(1, 5.99))])
	k.o(0, 8.2, 0, 3, 2.8, 3, SWEETS[math.floor(rand(1, 5.99))])
	k.o(0, 9.9, 0, 1.1, 1.1, 1.1, CHERRY)
end
function D.longship(g, at, s)
	local k = q(g, at, s)
	k.o(0, 1.6, 0, 4, 3.6, 12, BROWN, M.Wood)
	k.box(0, 2.6, 0, 3.4, 0.6, 9, rgb(170, 122, 80), M.WoodPlanks)
	k.cyl(0, 6, 0, 0.5, 8, 0.5, BROWN, M.Wood)
	k.box(0, 7, 0, 6, 4, 0.3, WHITE, M.Fabric)
	k.box(0, 7, -0.05, 1.6, 4, 0.34, RED, M.Fabric)
	k.o(0, 4, -5.8, 1, 5, 1.3, rgb(150, 104, 66), M.Wood, deg(16, 0, 0))
	k.o(0, 6.4, -6.8, 1.2, 1.2, 2.4, rgb(150, 104, 66), M.Wood)
	for i = -1, 1 do
		k.wheel(2, 2.8, i * 2.4, 1.8, 1.8, 0.4, if i == 0 then RED else GOLD, M.Metal, deg(0, 90, 0))
	end
end
function D.runestone(g, at, s, a)
	local k = q(g, at, s)
	k.box(0, 3, 0, 3.4, 7, 1.5, rgb(126, 134, 154), M.Slate, deg(4, 0, 5))
	k.o(-0.3, 6.4, 0, 3.2, 2.4, 1.6, rgb(126, 134, 154), M.Slate)
	k.box(-0.1, 4.4, -0.8, 0.3, 2.4, 0.2, a, M.Neon, deg(4, 0, 5))
	k.box(0.4, 4.8, -0.8, 1.2, 0.3, 0.2, a, M.Neon, deg(0, 0, 40))
	k.box(-0.1, 2, -0.65, 1.3, 0.3, 0.2, a, M.Neon, deg(0, 0, -30))
end
function D.hut(g, at, s)
	local k = q(g, at, s)
	k.box(0, 1.8, 0, 6, 3.6, 7, BROWN, M.WoodPlanks)
	for side = -1, 1, 2 do
		k.box(side * 1.9, 4.9, 0, 5.4, 0.7, 8, rgb(238, 245, 252), M.Snow, deg(0, 0, side * -42))
	end
	k.box(0, 1.5, -3.5, 1.7, 3, 0.4, rgb(255, 200, 110), M.Neon)
	k.cyl(1.6, 6.2, 1.8, 0.9, 2.6, 0.9, STEEL, M.Slate)
end
function D.acacia(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 3.6, 0, 1.1, 8, 1.1, rgb(142, 104, 70), M.Wood, deg(6, 0, -8))
	k.cyl(-1.2, 6.8, 0, 0.7, 4, 0.7, rgb(142, 104, 70), M.Wood, deg(0, 0, 38))
	k.o(1, 8.6, 0, 9, 2, 8, rgb(150, 178, 72), LEAF)
	k.o(-2.6, 8, 0.8, 6, 1.6, 5.6, rgb(126, 156, 60), LEAF)
	k.o(1.4, 9.6, 0, 5.6, 1.4, 5, rgb(186, 204, 92), LEAF)
end
function D.totem(g, at, s)
	local k = q(g, at, s)
	for i = 0, 2 do
		k.cyl(0, 1.6 + i * 2.8, 0, 3 - i * 0.2, 2.7, 3 - i * 0.2, TOY[(i * 2 + 1) % 5 + 1]:Lerp(BROWN, 0.35), M.Wood)
		for side = -1, 1, 2 do
			k.o(side * 0.6, 2 + i * 2.8, -1.4, 0.7, 0.7, 0.4, WHITE)
			k.o(side * 0.6, 2 + i * 2.8, -1.6, 0.35, 0.35, 0.3, BLACK)
		end
	end
	k.box(0, 8, 0, 7, 1.2, 0.5, GOLD, M.Wood)
end
function D.mound(g, at, s, _, b)
	local k = q(g, at, s)
	k.o(0, 2, 0, 4.4, 7, 4.2, b:Lerp(BROWN, 0.35), M.Sandstone)
	k.o(1.6, 1, 0.8, 3, 4.6, 2.8, b:Lerp(BROWN, 0.45), M.Sandstone)
	k.o(0.2, 1.6, -1.9, 1, 1.4, 0.6, BLACK)
end
function D.voidrock(g, at, s, a)
	local k = q(g, at, s)
	for i = 0, 2 do
		local y = 2 + i * 4
		k.o(math.cos(i * 2) * 1.2, y, math.sin(i * 2) * 1.2, 4.4 - i, 3 - i * 0.5, 4 - i, rgb(52, 38, 86), M.Slate)
		k.box(math.cos(i * 2) * 1.2, y - 1.4, math.sin(i * 2) * 1.2, 0.9, 1.9, 0.9, a, M.Neon, deg(10, 45, 10))
	end
end
function D.tentacle(g, at, s, a)
	local k = q(g, at, s)
	for i = 0, 6 do
		local w = 2.6 - i * 0.32
		k.o(math.sin(i * 0.55) * 1.6, i * 1.7, 0, w, 2.6, w, rgb(58, 34, 100):Lerp(a, i * 0.09), nil, deg(0, 0, -math.cos(i * 0.55) * 26))
	end
	k.o(math.sin(3.6) * 1.6, 11.2, 0, 1, 1, 1, a, M.Neon)
end
function D.eye(g, at, s, a)
	local k = q(g, at, s)
	k.o(0, 6, 0, 5, 5, 5, WHITE)
	k.o(0, 6, -1.6, 2.8, 2.8, 2.2, a, M.Neon)
	k.o(0, 6, -2.4, 1.2, 1.8, 1, BLACK)
	k.o(0, 7.5, -0.2, 5.4, 3, 5.2, rgb(58, 34, 100))
	k.cyl(0, 0.2, 0, 4.6, 0.5, 4.6, a, M.Neon)
end
function D.hourglass(g, at, s, a)
	local k = q(g, at, s)
	for _, y in { 0.5, 9.5 } do
		k.cyl(0, y, 0, 5, 1, 5, BROWN, M.WoodPlanks)
	end
	k.o(0, 3, 0, 4, 4.6, 4, rgb(220, 244, 255), M.Glass, nil, { CanCollide = false, Transparency = 0.5, CastShadow = false })
	k.o(0, 7, 0, 4, 4.6, 4, rgb(220, 244, 255), M.Glass, nil, { CanCollide = false, Transparency = 0.5, CastShadow = false })
	k.o(0, 2, 0, 3.4, 2.4, 3.4, a, M.Neon)
	for i = 0, 2 do
		k.cyl(math.cos(i * 2.1) * 2.1, 5, math.sin(i * 2.1) * 2.1, 0.5, 8.4, 0.5, GOLD, M.Metal)
	end
end
function D.ruinClock(g, at, s)
	local k = q(g, at, s)
	k.wheel(0, 3.4, 0, 7.4, 7.4, 1.2, rgb(214, 190, 144), M.Sandstone, deg(8, 0, 12))
	k.wheel(0, 3.4, -0.4, 6, 6, 1, rgb(248, 236, 208), M.Marble, deg(8, 0, 12))
	k.box(0.4, 4.6, -1.1, 0.4, 2.6, 0.3, BLACK, nil, deg(8, 0, -14))
	k.box(-0.7, 3.6, -1.1, 1.9, 0.4, 0.3, BLACK, nil, deg(8, 0, -22))
	k.box(-3.6, 0.7, 1.4, 2.6, 1.7, 2, rgb(196, 170, 124), M.Sandstone, deg(10, 40, 16))
end
function D.obelisk(g, at, s, a)
	local k = q(g, at, s)
	k.box(0, 0.6, 0, 4, 1.4, 4, rgb(196, 170, 124), M.Sandstone)
	k.box(0, 5.6, 0, 2.4, 9, 2.4, rgb(224, 200, 152), M.Sandstone)
	k.box(0, 10.6, 0, 1.7, 1.7, 1.7, GOLD, M.Metal, deg(0, 45, 0))
	for i = 0, 2 do
		k.box(0, 3 + i * 2.2, -1.25, 1, 0.9, 0.2, a, M.Neon, deg(0, 0, i * 30))
	end
end
function D.harp(g, at, s)
	local k = q(g, at, s)
	k.cyl(-2, 4, 0, 0.8, 8, 0.8, GOLD, M.Metal, deg(0, 0, 8))
	k.box(0.4, 7.8, 0, 6, 0.9, 0.9, GOLD, M.Metal, deg(0, 0, 16))
	k.box(0.9, 1.6, 0, 7, 1.1, 1.1, GOLD, M.Metal, deg(0, 0, 36))
	for i = 0, 4 do
		k.cyl(-1 + i * 0.8, 4.6 + i * 0.4, 0, 0.12, 6 - i * 0.7, 0.12, WHITE, M.Neon)
	end
	k.o(0, 0, 0, 5, 1.6, 4, WHITE)
end
function D.arch(g, at, s)
	local k = q(g, at, s)
	for i = 0, 8 do
		local t = i / 8 * math.pi
		k.box(math.cos(t) * 3.8, 4 + math.sin(t) * 3.8, 0, 1, 1.8, 1, GOLD, M.Metal, CFrame.Angles(0, 0, t))
	end
	for side = -1, 1, 2 do
		k.cyl(side * 3.8, 1.8, 0, 1.2, 4.4, 1.2, WHITE, M.Marble)
	end
	k.o(0, 8.9, 0, 1.4, 1.4, 1.4, WHITE, M.Neon)
	k.o(-4, 0.2, 0, 3.4, 1.8, 3, WHITE)
	k.o(4, 0.2, 0, 3.4, 1.8, 3, WHITE)
end
function D.voxels(g, at, s, a) -- a tree that failed to load
	local k = q(g, at, s)
	local tones = { a, rgb(255, 63, 168), rgb(42, 42, 74), rgb(244, 255, 90) }
	for i = 0, 2 do
		k.box(rand(-0.4, 0.4), 1.4 + i * 2.2, 0, 1.4, 2, 1.4, tones[3])
	end
	for i = 0, 6 do
		k.box(math.cos(i * 1.1) * 2.2, 7 + i % 3 * 1.9, math.sin(i * 1.1) * 2.2, 2.3, 2.3, 2.3, tones[i % 2 * i % 4 + 1], if i % 3 == 0 then M.Neon else nil)
	end
end
function D.monitor(g, at, s)
	local k = q(g, at, s)
	k.box(0, 4, 0, 7, 5.2, 0.9, rgb(36, 38, 62), nil, deg(0, 0, 5))
	k.box(0, 4, -0.5, 6.3, 4.4, 0.2, rgb(40, 90, 255), M.Neon, deg(0, 0, 5))
	k.box(-1.4, 4.8, -0.65, 0.6, 1, 0.2, WHITE, M.Neon, deg(0, 0, 5))
	k.box(0.4, 4.9, -0.65, 0.6, 1, 0.2, WHITE, M.Neon, deg(0, 0, 5))
	k.box(-0.3, 2.9, -0.65, 2.4, 0.5, 0.2, WHITE, M.Neon, deg(0, 0, 5))
	k.box(0, 0.8, 0, 1.2, 1.8, 1.2, rgb(36, 38, 62))
end
function D.cubes(g, at, s, a)
	local k = q(g, at, s)
	for i = 0, 5 do
		k.box(
			math.cos(i * 2.4) * (1 + i * 0.4),
			1 + i * 1.6,
			math.sin(i * 2.4) * (1 + i * 0.4),
			2.2 - i * 0.24,
			2.2 - i * 0.24,
			2.2 - i * 0.24,
			if i % 2 == 0 then a else rgb(38, 50, 78),
			if i % 2 == 0 then M.Neon else nil
		)
	end
end
function D.orrery(g, at, s, a)
	local k = q(g, at, s)
	k.cyl(0, 1.6, 0, 1, 3.6, 1, GOLD, M.Metal)
	k.o(0, 6.4, 0, 3.4, 3.4, 3.4, rgb(255, 224, 130), M.Neon)
	for i = 0, 11 do
		local t = i / 12 * math.pi * 2
		k.box(math.cos(t) * 4.4, 6.4 + math.sin(t) * 1.2, math.sin(t) * 4.2, 0.25, 0.25, 2.4, a, M.Neon, CFrame.Angles(0, -t, 0))
	end
	k.o(4.4, 6.4, 0, 1.6, 1.6, 1.6, rgb(120, 180, 255))
	k.o(-3, 5.4, -3, 1.2, 1.2, 1.2, rgb(255, 130, 180))
end
function D.helix(g, at, s, a)
	local k = q(g, at, s)
	for i = 0, 7 do
		local t = i * 0.6
		local x, z, y = math.cos(t) * 1.7, math.sin(t) * 1.7, 1 + i * 1.5
		k.o(x, y, z, 1.3, 1.3, 1.3, a, M.Neon)
		k.o(-x, y, -z, 1.3, 1.3, 1.3, rgb(255, 130, 210), M.Neon)
		k.box(0, y, 0, 3.2, 0.25, 0.25, WHITE, nil, CFrame.Angles(0, -t, 0))
	end
end
function D.lifeTree(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 4, 0, 1.7, 9, 1.7, rgb(206, 214, 255), M.Marble)
	for i = 0, 4 do
		k.o(math.cos(i * 1.26) * 2.8, 8.6 + i % 2, math.sin(i * 1.26) * 2.8, 4.4, 3.4, 4.4, Color3.fromHSV(0.45 + i * 0.1, 0.45, 1), if i % 2 == 0 then M.Neon else nil)
	end
	k.o(0, 11, 0, 4, 3, 4, WHITE, M.Neon)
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
	{ "sakura", "torii", "bamboo", "sakura", "stoneLantern" },
	{ "jungle", "fern", "bones", "jungle", "palm" },
	{ "palm", "wreck", "barrels", "hoard", "palm" },
	{ "blocks", "crayon", "top", "drum", "blocks" },
	{ "gears", "clockTower", "boiler", "gears", "pipes" },
	{ "hay", "windmill", "corn", "scarecrow", "maple" },
	{ "tent", "ferris", "balloons", "tent", "lantern" },
	{ "pagoda", "bamboo", "jade", "stoneLantern", "bamboo" },
	{ "column", "temple", "column", "olive", "olive" },
	{ "book", "beanstalk", "toadHouse", "jungle", "book" },
	{ "waste", "cooling", "pipes", "waste", "deadtree" },
	{ "keep", "skull", "char", "char", "rock" },
	{ "boulder", "lander", "dome", "flag", "boulder" },
	{ "scrap", "dish", "mesa", "mesa", "scrap" },
	{ "note", "piano", "speaker", "note", "drum" },
	{ "crane", "paperTree", "pinwheel", "fold", "paperTree" },
	{ "burger", "donut", "fries", "soda", "cone" },
	{ "longship", "runestone", "hut", "pine", "pine" },
	{ "acacia", "totem", "mound", "acacia", "rock" },
	{ "voidrock", "tentacle", "eye", "voidrock", "tentacle" },
	{ "hourglass", "ruinClock", "obelisk", "column", "ruinClock" },
	{ "cloudpuff", "harp", "arch", "column", "cloudpuff" },
	{ "voxels", "monitor", "cubes", "voxels", "sign" },
	{ "orrery", "helix", "lifeTree", "helix", "spire" },
}

local LANDMARKS = {
	"blossom",
	"palm",
	"pillar",
	"pine",
	"lava",
	"mushroom",
	"spire",
	"cupcake",
	"turbine",
	"pumpkin",
	"tower",
	"star",
	"torii",
	"bones",
	"wreck",
	"blocks",
	"clockTower",
	"windmill",
	"ferris",
	"pagoda",
	"temple",
	"toadHouse",
	"cooling",
	"skull",
	"lander",
	"dish",
	"note",
	"fold",
	"burger",
	"longship",
	"totem",
	"eye",
	"ruinClock",
	"arch",
	"monitor",
	"orrery",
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
for i, def in { { "Rarest", "✨ RAREST ROLLS" }, { "Rolls", "🎲 MOST ROLLS" }, { "Coins", "🪙 TOP COLLECTORS" }, { "Rebirths", "🌟 TOP REBIRTHS" } } do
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
	at = v(at.X, 0, at.Z)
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

-- portals to the other worlds: a stone ring with a glowing pool standing in it
local function portal(parent, cf, name, color, label)
	local g = group(name, parent)
	disc(g, cf.Position, 9, 0.9, 1.6, rgb(120, 110, 150), M.Slate)
	disc(g, cf.Position, 7.6, 1.05, 0.6, color, M.Neon, GHOST)
	for i = 0, 15 do
		local t = i / 16 * math.pi * 2
		part(
			g,
			"Block",
			v(2.2, 3.6, 2.6),
			cf * CFrame.new(math.cos(t) * 7.4, 8.6 + math.sin(t) * 7.4, 0) * CFrame.Angles(0, 0, t),
			if i % 2 == 0 then rgb(104, 94, 136) else rgb(126, 114, 160),
			M.Slate
		)
		part(g, "Block", v(0.5, 2.6, 2.9), cf * CFrame.new(math.cos(t) * 6.2, 8.6 + math.sin(t) * 6.2, 0) * CFrame.Angles(0, 0, t), color, M.Neon, GHOST)
	end
	part(
		g,
		"Cylinder",
		v(0.5, 12, 12),
		cf * CFrame.new(0, 8.6, 0) * CFrame.Angles(0, math.pi / 2, 0),
		color,
		M.ForceField,
		{ Name = "Swirl", CanCollide = false, CanTouch = false, CastShadow = false }
	)
	part(
		g,
		"Cylinder",
		v(0.3, 11.6, 11.6),
		cf * CFrame.new(0, 8.6, 0) * CFrame.Angles(0, math.pi / 2, 0),
		color:Lerp(Color3.new(1, 1, 1), 0.35),
		M.Neon,
		{ Name = "Pool", CanCollide = false, CanTouch = false, CastShadow = false, Transparency = 0.45 }
	)
	local tag = part(g, "Block", v(1, 1, 1), cf * CFrame.new(0, 20.5, 0), rgb(255, 255, 255), nil, { Transparency = 1, CanCollide = false, Name = "Tag" })
	text(billboard(tag, v(24, 7, 0), Vector3.zero, 320), { Name = "Label", Size = UDim2.fromScale(1, 1), Text = label, TextColor3 = color:Lerp(Color3.new(1, 1, 1), 0.3) })
	return g
end
for world = 2, #Config.Worlds do
	portal(hub, Config.portalCFrame(world), `Portal{world}`, Config.Worlds[world].color, string.upper(Config.Worlds[world].name))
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
local arrivals = group("Arrivals", map)
for world = 2, #Config.Worlds do -- where the portals lead
	local def = Config.Worlds[world]
	local c, g = Config.arrivalCenter(world), group(`World{world}`, arrivals)
	local first = Config.Zones[(world - 1) * Config.PER_WORLD + 1]
	local glow = def.color
	island(c, Config.ARRIVAL_RADIUS, first.color, first.material)
	disc(g, c, 26, 0.5, 1.4, first.rock, M.Cobblestone)
	disc(g, c, 24, 0.65, 1.4, first.color:Lerp(Color3.new(1, 1, 1), 0.5), M.Marble)
	disc(g, c, 14, 0.75, 0.6, glow, M.Neon, GHOST)
	disc(g, c, 12.8, 0.85, 0.7, first.color:Lerp(Color3.new(1, 1, 1), 0.6), M.Marble)
	part(g, "Block", v(14, 0.5, 30), CFrame.new(c + v(0, 0.25, 40)), first.rock:Lerp(Color3.new(1, 1, 1), 0.3), M.Cobblestone)
	portal(g, Config.returnPortal(world), "Return", Config.Worlds[1].color, "BACK TO THE HUB")
	local title = part(g, "Block", v(1, 1, 1), CFrame.new(c + v(0, 24, 20)), rgb(255, 255, 255), nil, { Transparency = 1, CanCollide = false, Name = "Title" })
	text(billboard(title, v(36, 9, 0), Vector3.zero, 420), { Name = "Label", Size = UDim2.fromScale(1, 1), Text = string.upper(def.name), TextColor3 = glow:Lerp(Color3.new(1, 1, 1), 0.3) })
	for i = 0, 7 do
		local t = (i + 0.5) / 8 * math.pi * 2
		lamp(g, c + v(math.cos(t) * 28, 0, math.sin(t) * 28), glow:Lerp(Color3.new(1, 1, 1), 0.3))
	end
	local theme = THEMES[(world - 1) * Config.PER_WORLD + 1]
	for i = 0, 15 do
		local t = (i + 0.5) / 16 * math.pi * 2
		if math.abs(math.sin(t)) > 0.42 then
			local kind = theme[i % 5 + 1]
			D[kind](g, CFrame.new(c + v(math.sin(t) * 43, 0, math.cos(t) * 43)) * CFrame.Angles(0, t + math.pi, 0), rand(0.8, 1.1), first.accent, first.color:Lerp(first.rock, 0.3), first.rock)
		end
	end
end

local zones = group("Zones", map)
for i, zone in Config.Zones do
	local g = group(`Zone{i}`, zones)
	local c = Config.zoneCenter(i)
	local X, late = c.X, i > Config.PER_WORLD -- the newer islands get by with fewer parts
	local R = Config.ZONE_RADIUS
	local pale = zone.accent:Lerp(Color3.new(1, 1, 1), 0.35)
	island(c, R, zone.color, zone.material)
	-- a path of loose slabs through the island
	for k = 0, if late then 12 else 24 do
		local z = -R + 4 + k * (if late then 14 else 7.2)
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

	local prevEdge = if i == 1
		then v(0, 0, Config.HUB_RADIUS - 2)
		elseif i % Config.PER_WORLD == 1 then Config.arrivalCenter(Config.worldOf(i)) + v(0, 0, Config.ARRIVAL_RADIUS - 2)
		else Config.zoneCenter(i - 1) + v(0, 0, R - 2)
	local edge = c - v(0, 0, R - 2)
	bridge(g, prevEdge, edge, 20, zone.rock:Lerp(rgb(200, 150, 100), 0.5))

	-- the gate: a stone arch with a low curtain of light that disappears for good once the island is unlocked
	local gateZ = edge.Z - 5
	for _, side in { -1, 1 } do
		part(g, "Block", v(5, 2, 5), CFrame.new(X + side * 12, 0.6, gateZ), zone.rock:Lerp(Color3.new(), 0.2), M.Slate)
		part(g, "Cylinder", v(17, 3.2, 3.2), CFrame.new(X + side * 12, 9, gateZ) * UP, zone.rock:Lerp(Color3.new(1, 1, 1), 0.15), M.Slate)
		for k = 0, 2 do
			part(g, "Cylinder", v(0.7, 3.7, 3.7), CFrame.new(X + side * 12, 4 + k * 5, gateZ) * UP, zone.accent, M.Neon, GHOST)
		end
		part(g, "Round", Vector3.one * 3.4, CFrame.new(X + side * 12, 19, gateZ), pale, M.Neon, GHOST)
	end
	local arch = part(g, "Block", v(25, 5.6, 2.4), CFrame.new(X, 19, gateZ), zone.rock:Lerp(Color3.new(), 0.25), M.Slate, { Name = "Arch" })
	part(g, "Block", v(26, 0.7, 2.8), CFrame.new(X, 22, gateZ), zone.accent, M.Neon, GHOST)
	text(surface(arch, Enum.NormalId.Front), { Name = "Label", Size = UDim2.fromScale(0.94, 0.8), Position = UDim2.fromScale(0.03, 0.1), Text = zone.name, TextColor3 = pale })
	if i > 1 then
		part(g, "Block", v(20.5, 9, 0.6), CFrame.new(X, 4.5, gateZ), zone.accent, M.ForceField, { Name = "Gate", CastShadow = false, Transparency = 0.2 })
	end

	-- a round stage with columns and floating lights; the game shows the island's best pet on it
	local e = Config.stagePosition(i)
	local stand = group("Stage", g)
	disc(stand, e, 14, 0.7, 1.8, zone.rock, M.Slate)
	disc(stand, e, 12, 1.3, 1.4, pale, M.Neon, GHOST)
	disc(stand, e, 11.2, 1.9, 1.6, zone.rock:Lerp(Color3.new(1, 1, 1), 0.3), M.Marble)
	disc(stand, e, 7.4, 2.7, 1.6, zone.rock:Lerp(Color3.new(1, 1, 1), 0.12), M.Slate)
	disc(stand, e, 6.6, 2.9, 0.6, zone.accent, M.Neon, GHOST)
	for k = 0, if late then 5 else 7 do
		local t = k / (if late then 6 else 8) * math.pi * 2 + 0.39
		local at = e + v(math.cos(t) * 12.6, 0, math.sin(t) * 12.6)
		local tall = if k % 2 == 0 then 6.4 else 3.6
		part(stand, "Cylinder", v(tall, 1.5, 1.5), CFrame.new(at + v(0, tall / 2 + 0.4, 0)) * UP, zone.rock:Lerp(Color3.new(1, 1, 1), 0.35), M.Marble)
		part(stand, "Cylinder", v(0.5, 2.1, 2.1), CFrame.new(at + v(0, tall + 0.5, 0)) * UP, zone.accent, M.Neon, GHOST)
		part(stand, "Round", Vector3.one * 1.9, CFrame.new(at + v(0, tall + 2, 0)), if k % 2 == 0 then rgb(255, 214, 90) else pale, M.Neon, GHOST)
	end
	local tag = part(stand, "Block", v(1, 1, 1), CFrame.new(e + v(0, 22.5, 0)), rgb(255, 255, 255), nil, { Transparency = 1, CanCollide = false, Name = "Tag" })
	text(billboard(tag, v(20, 6, 0), Vector3.zero, 200), { Name = "Label", Size = UDim2.fromScale(1, 1), Text = `{zone.name} pets`, TextColor3 = pale })

	-- the river falls off the edge
	local flow = Landscape.RIVER
	local glows = zone.water ~= nil and i ~= 8 and i ~= 15 -- lava, ghostly slime, neon, waste and void
	local hot = i == 5 or i == 23 or i == 32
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
		{ Name = "Waterfall", CanCollide = false, Transparency = if hot then 0 else 0.3, CastShadow = false }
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
	mist.Color = roblox.ColorSequence.new(water:Lerp(Color3.new(1, 1, 1), if hot then 0.3 else 0.8))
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
	for k = 0, if late then 8 else 13 do -- stones around the pond, open towards the river
		local t = k / (if late then 9 else 14) * math.pi * 2
		local at = pond + v(math.cos(t), 0, math.sin(t)) * (Config.POND_RADIUS + 1)
		if v(math.cos(t), 0, math.sin(t)):Dot(flow) < 0.8 then
			part(g, "Round", v(rand(2.4, 4), rand(1.6, 2.6), rand(2.4, 3.6)), CFrame.new(at) * CFrame.Angles(0, t, 0), zone.rock:Lerp(Color3.new(1, 1, 1), rand(0.05, 0.25)), M.Slate)
		end
	end
	if i <= 2 or i == 6 or i == 13 or i == 14 then
		for k = 0, 4 do
			D.lily(g, CFrame.new(pond + v(math.cos(k * 1.9) * (4 + k), -0.75, math.sin(k * 1.9) * (4 + k))) * CFrame.Angles(0, k, 0), rand(0.8, 1.2))
		end
	end

	-- scenery on the hills around the rim, clear of the bridges, stage and river
	local theme = THEMES[i]
	local function clear(at, gap)
		return (at - e).Magnitude > gap + 7 and math.abs(at.X - X) > gap and (at - pond).Magnitude > Config.POND_RADIUS + 5 and (at - c - flow * (R - 5)).Magnitude > 16
	end
	local green = if i == 1 then rgb(84, 178, 88) elseif i == 6 then rgb(74, 128, 98) else zone.accent
	local ring = if late then 27 else 38
	local big = 0
	for _, turn in { 0.62, -0.62, 2.35, -2.35, 1.6, -1.6 } do -- two landmarks that can be seen from far away
		local at = c + v(math.sin(turn), 0, math.cos(turn)) * (R - 25)
		local ground = big < 2 and clear(at, 24) and grounded(at)
		if ground then
			big += 1
			local flat = v(c.X, ground.Y, c.Z)
			D[LANDMARKS[i]](g, CFrame.lookAt(ground, flat), 2.7 - big * 0.35, green, zone.color:Lerp(zone.rock, 0.3), zone.rock)
		end
	end
	for k = 0, ring - 1 do
		local t = k / ring * math.pi * 2 + rand(-0.06, 0.06)
		local r = rand(R - 16, R - 5)
		local at = c + v(math.sin(t) * r, 0, math.cos(t) * r)
		local ground = clear(at, 17) and grounded(at)
		local kind = theme[math.floor(rand(1, 5.999))]
		if ground then
			D[kind](
				g,
				CFrame.new(ground) * CFrame.Angles(0, rand(0, 6), 0),
				if late then rand(1.15, 1.9) else rand(0.8, 1.45),
				if kind == "mushroom" then zone.accent else green,
				if i == 1 then rgb(150, 214, 104) else zone.color:Lerp(zone.rock, 0.3),
				zone.rock
			)
		end
	end
	for k = 1, if late then 26 else 34 do -- small things to look at in the middle
		local t, r = rand(0, 6.28), rand(16, R - 20)
		local at = c + v(math.sin(t) * r, 0, math.cos(t) * r)
		local ground = clear(at, 12) and grounded(at)
		if ground then
			local cf, s = CFrame.new(ground) * CFrame.Angles(0, rand(0, 6), 0), rand(0.7, 1.2)
			if i == 13 or i == 22 then
				D[if k % 3 == 0 then "tuft" else "flower"](g, cf, s, TOY[k % 5 + 1]:Lerp(WHITE, 0.3))
			elseif i == 16 or i == 19 or i == 28 or i == 29 then -- toys, confetti, paper scraps, sprinkles
				part(g, "Block", v(1.5, 1.5, 1.5) * s, cf * CFrame.new(0, 0.4 * s, 0) * CFrame.Angles(0.5, 0, 0.3), TOY[k % 5 + 1], nil, GHOST)
			elseif i == 34 then
				part(g, "Round", v(4, 1.8, 3.4) * s, cf * CFrame.new(0, 0.4, 0), WHITE, nil, GHOST)
			elseif i == 35 then
				part(g, "Block", v(1.6, 1.6, 1.6) * s, cf * CFrame.new(0, rand(0.6, 4), 0), if k % 2 == 0 then zone.accent else rgb(255, 63, 168), M.Neon, GHOST)
			elseif i == 1 then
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
			elseif i >= 4 and k % 3 == 0 and i ~= 18 and i ~= 31 then
				shard(g, cf * CFrame.new(0, -0.3, 0) * CFrame.Angles(0.2, 0, 0.25), 0.7 * s, 1.6 * s, pale, M.Neon)
			else
				D.tuft(g, cf, s, zone.accent:Lerp(zone.color, 0.4))
			end
		end
	end
end

-- sky dressing -----------------------------------------------------------------------
local skies = group("Skies", map)
local LOOK = { -- cloud colours, and what floats past
	{ rgb(255, 255, 255), rgb(214, 224, 255), rgb(118, 198, 110), rgb(124, 104, 92), "tree" },
	{ rgb(255, 238, 246), rgb(255, 204, 226), rgb(255, 190, 214), rgb(140, 104, 124), "sakura" },
	{ rgb(120, 104, 190), rgb(74, 62, 140), rgb(126, 112, 196), rgb(66, 56, 104), "spire" },
}
for world, look in LOOK do
	local sky = group(`Sky{world}`, skies)
	local x = (world - 1) * Config.WORLD_GAP
	for k = 1, 12 do -- little islands in the distance
		local side = if k % 2 == 0 then 1 else -1
		local at = v(x + side * rand(230, 420), rand(-50, 60), 280 + k * 220 + rand(-60, 60))
		local r = rand(14, 26)
		disc(sky, at, r, at.Y, 4, look[3], M.Grass, { CanCollide = false })
		part(sky, "Round", v(r * 1.9, r * 1.7, r * 1.9), CFrame.new(at - v(0, r * 0.5 + 2, 0)), look[4], M.Slate, { CanCollide = false })
		D[look[5]](sky, CFrame.new(at), 1.6, rgb(92, 186, 92), rgb(150, 214, 104))
	end
	for k = 1, if world == 1 then 125 else 80 do -- a sea of clouds far below
		local at = v(x + rand(-620, 620), rand(-150, -115), rand(-420, 3300))
		for j = 0, 2 do
			local s = rand(70, 130)
			part(
				sky,
				"Round",
				v(s, s * 0.34, s * 0.8),
				CFrame.new(at + v(j * 46 - 46, rand(-6, 8), rand(-24, 24))),
				look[1]:Lerp(look[2], rand(0, 1)),
				nil,
				{ CanCollide = false, CanQuery = false, CastShadow = false, Transparency = if k % 3 == 0 then 0.35 else 0.1 }
			)
		end
	end
	if world == 3 then -- planets
		for k = 1, 9 do
			local size = rand(60, 190)
			local at = v(x + (if k % 2 == 0 then 1 else -1) * rand(420, 760), rand(90, 380), k * 360 - 200)
			local tone = Color3.fromHSV(rand(0, 1), 0.5, 0.95)
			part(sky, "Round", Vector3.one * size, CFrame.new(at), tone, nil, GHOST)
			part(sky, "Round", v(size * 1.01, size * 0.18, size * 1.01), CFrame.new(at + v(0, size * 0.1, 0)), tone:Lerp(WHITE, 0.35), nil, GHOST)
			if k % 2 == 1 then
				for j = 0, 23 do
					local t = j / 24 * math.pi * 2
					part(
						sky,
						"Block",
						v(size * 0.12, size * 0.015, size * 0.21),
						CFrame.new(at) * CFrame.Angles(0.4, 0, 0.3) * CFrame.Angles(0, t, 0) * CFrame.new(size * 0.76, 0, 0),
						tone:Lerp(WHITE, 0.55),
						M.Neon,
						GHOST
					)
				end
			end
		end
	end
end

fs.writeDir("assets")
fs.writeFile("assets/Map.rbxm", roblox.serializeModel({ map }))
print(`Baked map: {#map:GetDescendants()} instances`)
