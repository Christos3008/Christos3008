-- Shared building blocks for the map: parts, labels, triangles, arches and lights.
local roblox = require("@lune/roblox")
local Loader = require("../loader")
local Kit = {}
Kit.load = Loader.shared()
Kit.Config = Kit.load("Config")
Kit.Landscape = Kit.load("Landscape")
local Landscape = Kit.Landscape
local Instance, CFrame, Vector3, Color3, Enum, UDim2 = roblox.Instance, roblox.CFrame, roblox.Vector3, roblox.Color3, roblox.Enum, roblox.UDim2
local v, rgb = Vector3.new, Color3.fromRGB
local M = Enum.Material
Kit.UP = CFrame.Angles(0, 0, math.pi / 2) -- turns a cylinder upright
Kit.FACING = CFrame.Angles(0, math.pi / 2, 0) -- turns a cylinder towards the viewer
Kit.WHITE = Color3.new(1, 1, 1)
Kit.GHOST = { CanCollide = false, CanTouch = false, CastShadow = false }
Kit.SOFT = { CanCollide = false, CanTouch = false }
local GHOST, UP = Kit.GHOST, Kit.UP

-- small deterministic random so every bake is identical
local seed = 20261
function Kit.rand(a, b)
	seed = (seed * 16807) % 2147483647
	return a + (b - a) * (seed / 2147483647)
end
function Kit.reseed(value)
	seed = value
end

Kit.map = Instance.new("Model")
Kit.map.Name = "Map"
function Kit.group(name, parent)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end
function Kit.part(parent, shape, size, cf, color, material, props)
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
local part = Kit.part
function Kit.disc(parent, center, radius, top, height, color, material, props)
	return part(parent, "Cylinder", v(height, radius * 2, radius * 2), CFrame.new(center.X, top - height / 2, center.Z) * UP, color, material, props)
end
function Kit.rod(g, from, to, w, color, material, props)
	local d = to - from
	local cf = CFrame.lookAt((from + to) / 2, to, if math.abs(d.Unit.Y) > 0.99 then v(1, 0, 0) else v(0, 1, 0)) * CFrame.Angles(0, math.pi / 2, 0)
	return part(g, "Cylinder", v(d.Magnitude + w * 0.3, w, w), cf, color, material, props)
end
function Kit.beam(g, from, to, w, h, color, material, props) -- a square bar between two points
	return part(g, "Block", v(w, h, (to - from).Magnitude), CFrame.lookAt((from + to) / 2, to), color, material, props)
end
-- an upright triangle standing on cf, pointing up, made of two wedges
function Kit.triangle(g, cf, base, height, thick, color, material, props)
	local x, y, z = cf.RightVector, cf.UpVector, -cf.LookVector
	part(g, "Wedge", v(thick, height, base / 2), CFrame.fromMatrix((cf * CFrame.new(base / 4, height / 2, 0)).Position, z, y, -x), color, material, props)
	part(g, "Wedge", v(thick, height, base / 2), CFrame.fromMatrix((cf * CFrame.new(-base / 4, height / 2, 0)).Position, -z, y, x), color, material, props)
end
-- a flat five-pointed star facing the viewer
function Kit.star(g, cf, size, thick, color, material, props)
	local inner = size * 0.4
	for i = 0, 4 do
		local arm = cf * CFrame.Angles(0, 0, i * math.pi * 0.4) * CFrame.new(0, inner * 0.79, 0)
		Kit.triangle(g, arm, inner * 1.2, size - inner * 0.79, thick, color, material, props)
	end
	part(g, "Cylinder", v(thick * 1.001, inner * 1.75, inner * 1.75), cf * Kit.FACING, color, material, props)
end
-- calls fn(cf, i, t) for n places on a circle around center, facing it
function Kit.ring(center, radius, n, fn, from)
	for i = 0, n - 1 do
		local t = (from or 0) + i / n * math.pi * 2
		local at = center + v(math.sin(t) * radius, 0, math.cos(t) * radius)
		fn(CFrame.lookAt(at, v(center.X, at.Y, center.Z)), i, t)
	end
end
-- the height of the land under a point, for standing scenery on hills; nil in the sea
function Kit.grounded(at)
	local height = Landscape.height(at.X, at.Z)
	return if height and height > -1.4 then v(at.X, height - 0.2, at.Z) else nil
end
function Kit.steep(at) -- how much the land rises within 5 studs
	local low, high = math.huge, -math.huge
	for _, d in { { 5, 0 }, { -5, 0 }, { 0, 5 }, { 0, -5 } } do
		local height = Landscape.height(at.X + d[1], at.Z + d[2]) or -4
		low, high = math.min(low, height), math.max(high, height)
	end
	return high - low
end
function Kit.text(parent, props)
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
function Kit.surface(p, face)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Gui"
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 30
	gui.LightInfluence = 0
	gui.Parent = p
	return gui
end
function Kit.billboard(p, size, offset, distance)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Gui"
	gui.Size = UDim2.fromScale(size.X, size.Y)
	gui.StudsOffsetWorldSpace = offset
	gui.MaxDistance = distance
	gui.LightInfluence = 0
	gui.Parent = p
	return gui
end
function Kit.glow(p, color, range, brightness)
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Shadows = color, range, brightness, false
	light.Parent = p
	return light
end
-- an invisible anchor for a floating label
function Kit.anchor(g, at, name)
	return part(g, "Block", v(1, 1, 1), CFrame.new(at), rgb(255, 255, 255), nil, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Name = name })
end
return Kit
