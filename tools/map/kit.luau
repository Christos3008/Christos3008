-- Shared building blocks for the map: parts, labels, triangles, arches and lights.
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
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
		if key == "Form" then -- what the sculpted version makes of it, see tools/sculpt/scenery.cpp
			p:SetAttribute("Form", value)
		else
			p[key] = value
		end
	end
	p.Parent = parent
	return p
end
local part = Kit.part

-- Props ---------------------------------------------------------------------------
-- A prop is a small model that exists twice: here, out of simple parts, and as a sculpted model that tools/sculpt makes
-- from the same drawing. Near the player the game shows the sculpted one (src/client/Controllers/Scenery.luau).
-- Parts that belong to the simple version are called "Simple"; those with a name of their own or something inside
-- (lights, labels) stay as they are. Attributes of a prop: Look = the sculpted model, Scale = its size; its pivot is
-- where it stands, so props can be moved, turned and copied in Studio like any other model.
local SHAPES = { Ball = "S", Cylinder = "C", Wedge = "W", Block = "B" }
local looks, shelf, order = {}, {}, {}
local building = false
local function digits(value)
	local text = string.gsub(string.gsub(string.format("%.3f", value), "0+$", ""), "%.$", "")
	return if text == "-0" then "0" else text
end
local function plain(p) -- does this part have a sculpted version?
	if p.Name ~= "Part" and p.Name ~= "WedgePart" and p.Name ~= "Wedge" or p.Material == M.ForceField or p.Transparency > 0.96 and not p:GetAttribute("Form") then
		return false
	end
	for _, child in p:GetChildren() do
		if not child:IsA("SpecialMesh") then
			return false
		end
	end
	return true
end
-- writes the drawing down for the tool and marks its parts; `cf` is where the prop stands
local function record(model, cf, name, known)
	local rows, from = {}, cf:Inverse()
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") and plain(p) then
			local mesh = p:FindFirstChildOfClass("SpecialMesh")
			local n = { (from * p.CFrame):GetComponents() }
			for i, value in n do
				n[i] = digits(value)
			end
			local size, color = p.Size, p.Color
			table.insert(
				rows,
				`P {if p.ClassName == "WedgePart" then "W" elseif mesh then "E" else SHAPES[p.Shape.Name]} {digits(size.X)} {digits(size.Y)} {digits(size.Z)} {table.concat(n, " ")} {math.round(
					color.R * 255
				)} {math.round(color.G * 255)} {math.round(color.B * 255)} {p.Material.Name} {digits(p.Transparency)} {digits(p.Reflectance)} {p:GetAttribute("Form") or "-"}`
			)
			p.Name = "Simple"
		end
		if p:IsA("BasePart") and p:GetAttribute("Fine") then
			p:Destroy()
			continue
		end
		if p:IsA("BasePart") and p:GetAttribute("Form") then
			p:SetAttribute("Form", nil)
		end
	end
	if #rows == 0 then
		return
	end
	local text = table.concat(rows, "\n")
	local key = known or string.sub(serde.hash("sha256", text), 1, 12)
	if not looks[key] then
		looks[key] = true
		table.insert(order, { `{key} {string.gsub(name, " ", "_")}`, text })
	end
	model:SetAttribute("Look", key)
end
-- `make(group, cframe)` draws one of `kinds` versions of a prop at size 1; every one is drawn once and then copied
function Kit.prop(parent, name, cf, scale, kinds, make)
	if building then
		make(parent, cf, scale)
		return
	end
	local id = `{name}/{if kinds > 1 then math.floor(Kit.rand(1, kinds + 0.999)) else 1}`
	local first = shelf[id]
	if not first then
		local before = seed
		seed = 1 + tonumber(string.sub(serde.hash("sha256", id), 1, 7), 16)
		building = true
		first = Instance.new("Model")
		first.Name = string.match(name, "^%a+")
		make(first, CFrame.new(), 1)
		building = false
		seed = before
		record(first, CFrame.new(), id)
		shelf[id] = first
	end
	local model = first:Clone()
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			p.Size *= scale
			p.CFrame = cf * CFrame.new(p.CFrame.Position * scale) * p.CFrame.Rotation
		end
	end
	model:SetAttribute("Scale", scale)
	model.WorldPivotData, model.NeedsPivotMigration = cf, false
	model.Parent = parent
	return model
end
-- something there is only one of: `make(group)` draws it where it stands
function Kit.single(parent, name, cf, make)
	if building then
		make(parent)
		return
	end
	building = true
	local model = Instance.new("Model")
	model.Name = name
	make(model)
	building = false
	record(model, cf, name)
	model:SetAttribute("Scale", 1)
	model.WorldPivotData, model.NeedsPivotMigration = cf, false
	model.Parent = parent
	return model
end
-- a model that isn't on the map but is asked for by name, like the boats of the expeditions
function Kit.named(key, make)
	building = true
	local model = Instance.new("Model")
	make(model)
	building = false
	record(model, CFrame.new(), key, key)
end
function Kit.sail(g, cf, belly, points, color, stripe)
	local text = {}
	for i, p in points do
		text[i] = `{digits(p[1])},{digits(p[2])},{digits(p[3] or 0)}`
	end
	Kit.fine(g, "Block", v(1, 1, 1), cf, color, M.Fabric, `sail {digits(belly)} {if stripe then Kit.hex(stripe) else "-"} {table.concat(text, ";")}`)
end
-- a part that only the sculpted version has
function Kit.fine(g, shape, size, cf, color, material, form, props)
	if not building then
		return
	end
	local p = part(g, shape, size, cf, color, material, props)
	p:SetAttribute("Fine", true)
	p:SetAttribute("Form", form)
	return p
end
-- leaves a simple part out of the sculpted version
Kit.SKIP = { CanCollide = false, CanTouch = false, CastShadow = false, Form = "off" }
function Kit.recipes()
	local text = {}
	for _, look in order do
		table.insert(text, `M {look[1]}\n{look[2]}`)
	end
	return table.concat(text, "\n"), #order
end
function Kit.hex(...)
	local text = ""
	for i = 1, select("#", ...) do
		local color = select(i, ...)
		text ..= if color then string.format("%02x%02x%02x", math.round(color.R * 255), math.round(color.G * 255), math.round(color.B * 255)) else "-"
	end
	return text
end
local function path(points)
	local text = {}
	for _, p in points do
		table.insert(text, `{digits(p[1].X)},{digits(p[1].Y)},{digits(p[1].Z)},{digits(p[2] or 0)}`)
	end
	return table.concat(text, ";")
end
Kit.path = path
-- the same properties with a form for the sculpted version
function Kit.as(form, props)
	local copy = table.clone(props or {})
	copy.Form = form
	return copy
end
-- a trunk, branch or rope through { point, thickness } …; flare > 0 lets it grow roots
function Kit.limb(g, points, color, material, props, sides, flare)
	local first
	for i = 1, #points - 1 do
		local copy = table.clone(props or {})
		copy.Form = if i > 1 then "skip" else nil
		local p = Kit.rod(g, points[i][1], points[i + 1][1], (points[i][2] + points[i + 1][2]) / 2, color, material, copy)
		first = first or p
	end
	local radii, from = {}, first.CFrame:Inverse()
	for i, p in points do
		radii[i] = { from * p[1], p[2] / 2 }
	end
	first:SetAttribute("Form", `limb {sides or 9} {flare or 0} {path(radii)}`)
end
-- the same, but only in the sculpted version
function Kit.vine(g, points, color, material, sides)
	if building then
		local before = #g:GetChildren()
		Kit.limb(g, points, color, material, GHOST, sides or 6)
		for i, p in g:GetChildren() do
			if i > before then
				p:SetAttribute("Fine", true)
			end
		end
	end
end
-- a turned shape standing on cf: outline = { radius, height, light } from the bottom up; only in the sculpted version
function Kit.turn(g, cf, outline, color, material, sides, lobes, depth)
	if building then
		local wide, low, high = 0, math.huge, -math.huge
		for _, o in outline do
			wide, low, high = math.max(wide, o[1]), math.min(low, o[2]), math.max(high, o[2])
		end
		local mid, text = (low + high) / 2, {}
		for i, o in outline do
			text[i] = `{digits(o[1])},{digits(o[2] - mid)},{digits(o[3] or 1)}`
		end
		Kit.fine(
			g,
			"Cylinder",
			v(math.max(high - low, 0.05), wide * 2, wide * 2),
			cf * CFrame.new(0, mid, 0) * UP,
			color,
			material,
			`turn {sides or 20} {lobes or 0} {depth or 0} {table.concat(text, ";")}`
		)
	end
end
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
	if building and not (props and props.Form) then
		local whole = table.clone(props or {})
		whole.Form = if material == M.Fabric and thick < 0.4
			then `sail {digits(math.min(base, height) * 0.05)} - {digits(-base / 2)},{digits(-height / 2)};{digits(base / 2)},{digits(-height / 2)};0,{digits(height / 2)}`
			else `cut {digits(math.min(thick * 0.25, 0.14))} {digits(-base / 2)},{digits(-height / 2)};{digits(base / 2)},{digits(-height / 2)};0,{digits(height / 2)}`
		part(g, "Block", v(0.2, 0.2, thick), cf * CFrame.new(0, height / 2, 0), color, material, whole)
		props = table.clone(props or {})
		props.Form = "skip"
	end
	part(g, "Wedge", v(thick, height, base / 2), CFrame.fromMatrix((cf * CFrame.new(base / 4, height / 2, 0)).Position, z, y, -x), color, material, props)
	part(g, "Wedge", v(thick, height, base / 2), CFrame.fromMatrix((cf * CFrame.new(-base / 4, height / 2, 0)).Position, -z, y, x), color, material, props)
end
-- a flat five-pointed star facing the viewer
function Kit.star(g, cf, size, thick, color, material, props)
	local inner, outline = size * 0.4, {}
	for i = 0, 9 do
		local t, r = i * math.pi / 5, if i % 2 == 0 then size else inner * 1.18
		table.insert(outline, { v(math.sin(t) * r, math.cos(t) * r, 0) })
	end
	local rest = table.clone(props or {})
	rest.Form = "skip"
	for i = 0, 4 do
		local arm = cf * CFrame.Angles(0, 0, i * math.pi * 0.4) * CFrame.new(0, inner * 0.79, 0)
		Kit.triangle(g, arm, inner * 1.2, size - inner * 0.79, thick, color, material, rest)
	end
	part(g, "Cylinder", v(thick * 1.001, inner * 1.75, inner * 1.75), cf * Kit.FACING, color, material, rest)
	local whole = table.clone(props or {})
	whole.Form = `cut {digits(math.min(thick * 0.3, size * 0.08))} {path(outline)}`
	part(g, "Block", v(inner, inner, thick), cf, color, material, whole)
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
	if building then -- a lamp of its own, so that the shining part can be sculpted
		p = part(
			p.Parent,
			"Block",
			v(0.4, 0.4, 0.4),
			CFrame.new(p.CFrame.Position),
			color,
			nil,
			{ Transparency = 1, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false, Name = "Light" }
		)
	end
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
