--!strict
-- The drawing kit behind every pet and monster: smooth shapes, curves, fans, faces. No uploaded meshes needed.
-- Things face -Z and stand on y = -1. The first part drawn becomes the model's PrimaryPart. All parts are anchored.
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.fromRGB(28, 24, 36)
local GOLD, PINK = Color3.fromRGB(255, 200, 60), Color3.fromRGB(255, 150, 170)
local NEON, SMOOTH = Enum.Material.Neon, Enum.Material.SmoothPlastic
local rad = math.rad

-- colors become k.a, k.b, k.c and k.d.
return function(model: Model, colors: { Color3 }): any
	-- For the sculpting tool: parts that move on their own remember which limb they belong to and where it turns.
	local tagged = model:GetAttribute("Recipe") == true
	local limb: string? = nil
	local function joint(name: string, x: number, y: number, z: number)
		limb = if tagged then string.format("%s@%.3f,%.3f,%.3f", name, x, y, z) else nil
	end
	local function add(shape: string, cf: CFrame, x: number, y: number, z: number, color: Color3, material: Enum.Material?, clear: number?): BasePart
		local part: BasePart = if shape == "Wedge" then Instance.new("WedgePart") else Instance.new("Part")
		part.Name = "Part"
		if shape == "Cylinder" then -- standing upright
			(part :: Part).Shape = Enum.PartType.Cylinder
			part.Size = Vector3.new(y, x, z)
			part.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
		else
			part.Size = Vector3.new(x, y, z)
			part.CFrame = cf
		end
		part.Color = color
		part.Material = material or SMOOTH
		part.Transparency = clear or 0
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = x * y * z > 1.2
		if limb then
			part:SetAttribute("Limb", limb)
		end
		if shape == "Round" then -- an ellipsoid: a sphere mesh stretches to the part's size
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = part
		end
		part.Parent = model
		if not model.PrimaryPart then
			part.Name = "Body"
			model.PrimaryPart = part
		end
		return part
	end
	-- One maker per shape: position, size, colour, rotation in degrees, material, transparency.
	local function maker(shape: string, mirrored: boolean)
		return function(x: number, y: number, z: number, sx: number, sy: number, sz: number, color: Color3, rx: number?, ry: number?, rz: number?, material: Enum.Material?, clear: number?)
			for _, side in if mirrored then { 1, -1 } else { 1 } do
				add(shape, CFrame.new(x * side, y, z) * CFrame.Angles(rad(rx or 0), rad((ry or 0) * side), rad((rz or 0) * side)), sx, sy, sz, color, material, clear)
			end
		end
	end

	local k: any = {
		a = colors[1],
		b = colors[2],
		c = colors[3],
		d = colors[4],
		white = WHITE,
		black = BLACK,
		gold = GOLD,
		pink = PINK,
		neon = NEON,
		o = maker("Round", false), -- ellipsoid
		oo = maker("Round", true), -- a mirrored pair of them
		box = maker("Block", false),
		boxes = maker("Block", true),
		cyl = maker("Cylinder", false),
		cyls = maker("Cylinder", true),
		wedge = maker("Wedge", false),
		wedges = maker("Wedge", true),
	}
	-- Flat markings such as veins and spots: the sculpting tool paints them onto whatever they touch.
	local function painter(mirrored: boolean)
		local draw = maker("Round", mirrored)
		return function(x: number, y: number, z: number, sx: number, sy: number, sz: number, ...)
			local before = #model:GetChildren()
			draw(x, y, z, sx, sy, if tagged then math.max(sz, 0.5) else sz, ...)
			if tagged then
				local parts = model:GetChildren()
				for i = before + 1, #parts do
					parts[i]:SetAttribute("Form", "P")
				end
			end
		end
	end
	k.paint, k.paints = painter(false), painter(true)
	function k.dark(color: Color3, amount: number?): Color3
		return color:Lerp(BLACK, amount or 0.3)
	end
	function k.light(color: Color3, amount: number?): Color3
		return color:Lerp(WHITE, amount or 0.4)
	end

	-- The sculpting tool gets chains as smooth tubes, striped when there are several colours.
	local function tube(count: number, p: Vector3, q: Vector3, r: Vector3, from: number, to: number, color: any, material: Enum.Material?, flat: number?)
		local striped = typeof(color) == "table" and #color > 1
		local pieces = if striped then count else 1
		local first = 0
		for last = 0, pieces - 1 do
			local tint = if typeof(color) == "table" then color[first % #color + 1] else color
			if last < pieces - 1 and tint == color[(last + 1) % #color + 1] then
				continue -- neighbours of one colour are one stripe
			end
			local points = {}
			local steps = if striped then 4 * (last - first + 1) else math.max(10, count * 2)
			for i = 0, steps do
				local t = (first + (last - first + 1) * i / steps) / pieces
				local spot = p:Lerp(q, t):Lerp(q:Lerp(r, t), t)
				table.insert(points, string.format("%.3f,%.3f,%.3f,%.3f", spot.X, spot.Y, spot.Z, (from + (to - from) * t) / 2))
			end
			local function heading(at: number): string -- stripes are cut straight across the curve
				local way = (q - p):Lerp(r - q, at / pieces)
				return string.format("%.4f,%.4f,%.4f", way.X, way.Y, way.Z)
			end
			local cuts = `{if first > 0 then heading(first) else "-"} {if last < pieces - 1 then heading(last + 1) else "-"}`
			local part = add("Block", CFrame.identity, 1, 1, 1, tint, material)
			part:SetAttribute("Form", `T {table.concat(points, ";")} {flat or 1} {cuts}`)
			first = last + 1
		end
	end
	-- `count` balls along a curve from p to r that bends towards q: tails, necks, tentacles, horns...
	-- `color` may be a list, used in turn.
	function k.chain(count: number, p: Vector3, q: Vector3, r: Vector3, from: number, to: number, color: any, material: Enum.Material?, flat: number?)
		local reach = (q - p).Magnitude + (r - q).Magnitude
		if tagged then
			local tail = not limb and count >= 4 and p.Z > 0.3 and r.Z > p.Z + 0.25 and math.abs(p.X) < 0.6
			if tail then
				joint("Tail", p.X, p.Y, p.Z)
			end
			tube(count, p, q, r, from, to, color, material, flat)
			if tail then
				limb = nil
			end
			return
		end
		for i = 0, count - 1 do
			local t = if count > 1 then i / (count - 1) else 0
			local spot = p:Lerp(q, t):Lerp(q:Lerp(r, t), t)
			local ahead = (q - p):Lerp(r - q, t)
			local size = from + (to - from) * t
			local cf = CFrame.lookAt(spot, spot + ahead + Vector3.new(0, 0.001, 0.002))
			add("Round", cf, size, size * (flat or 1), math.max(size, reach / count * 1.45), if typeof(color) == "table" then color[i % #color + 1] else color, material)
		end
	end
	function k.chains(count: number, p: Vector3, q: Vector3, r: Vector3, from: number, to: number, color: any, material: Enum.Material?, flat: number?)
		local flip = Vector3.new(-1, 1, 1)
		k.chain(count, p, q, r, from, to, color, material, flat)
		k.chain(count, p * flip, q * flip, r * flip, from, to, color, material, flat)
	end

	-- Blades spreading from one point: wings, crests, peacock tails, petals.
	-- Angles are degrees from straight up; `sweep` folds the fan backwards.
	local function fan(side: number, x: number, y: number, z: number, count: number, long: number, wide: number, first: number, last: number, color: any, opts: any?)
		local o = opts or {}
		local root = CFrame.new(x * side, y, z) * CFrame.Angles(0, rad(-(o.sweep or 0) * side), 0)
		for i = 0, count - 1 do
			local t = if count > 1 then i / (count - 1) else 0
			local length = long * (1 + ((o.taper or 1) - 1) * t)
			local cf = root * CFrame.Angles(0, 0, rad(-(first + (last - first) * t) * side)) * CFrame.new(0, length / 2 + (o.gap or 0), i * 0.03)
			add(o.shape or "Round", cf, wide, length, o.thick or 0.14, if typeof(color) == "table" then color[i % #color + 1] else color, o.material, o.clear)
			if o.tip then
				add("Round", cf * CFrame.new(0, length * 0.36, -0.05), wide * 0.6, wide * 0.6, (o.thick or 0.14) * 1.2, o.tip, o.tipMaterial)
			end
		end
	end
	function k.fan(...)
		fan(1, ...)
	end
	function k.wings(x: number, y: number, z: number, ...)
		for side = 1, -1, -2 do
			joint(if side > 0 then "WingR" else "WingL", x * side, y, z)
			fan(side, x, y, z, ...)
			limb = nil
		end
	end
	-- Leathery wings: an arm, fingers and skin between them.
	function k.batwings(x: number, y: number, z: number, size: number, bone: Color3, skin: Color3, sweep: number?)
		local s = sweep or 25
		for side = -1, 1, 2 do
			joint(if side > 0 then "WingR" else "WingL", x * side, y, z)
			fan(side, x, y, z, 1, size * 0.75, 0.2, 48, 48, bone, { sweep = s, thick = 0.2 })
			local tip = CFrame.new(x * side, y, z) * CFrame.Angles(0, rad(-s * side), 0) * CFrame.new(math.sin(rad(48)) * size * 0.7 * side, math.cos(rad(48)) * size * 0.7, 0)
			for i = 0, 3 do
				local length = size * (1.05 - i * 0.12)
				local blade = tip * CFrame.Angles(0, 0, rad(-(75 + i * 33) * side)) * CFrame.new(0, length / 2, 0.02 * i)
				add("Round", blade, size * 0.42, length, 0.09, skin)
				add("Round", blade * CFrame.new(0, 0, -0.05), 0.1, length * 1.02, 0.1, bone)
			end
			add("Round", tip * CFrame.new(-side * size * 0.32, -size * 0.32, 0.08), size * 0.8, size * 0.75, 0.08, skin)
			add("Round", tip * CFrame.new(0, 0.14, 0), 0.14, 0.42, 0.14, bone)
			limb = nil
		end
	end
	-- Calls fn(x, y, z, degrees, i) around a circle: "front" faces the viewer, "flat" lies down.
	function k.ring(x: number, y: number, z: number, radius: number, count: number, plane: string, fn: (number, number, number, number, number) -> ())
		for i = 0, count - 1 do
			local t = i / count * math.pi * 2
			local c, s = math.cos(t) * radius, math.sin(t) * radius
			if plane == "flat" then
				fn(x + c, y, z + s, -math.deg(t), i)
			else
				fn(x + c, y + s, z, math.deg(t), i)
			end
		end
	end
	-- A closed hoop.
	function k.hoop(x: number, y: number, z: number, radius: number, thick: number, plane: string, color: Color3, material: Enum.Material?, tilt: CFrame?, count: number?)
		local n = count or 14
		if tagged then
			local cf = CFrame.new(x, y, z) * (tilt or CFrame.identity) * (if plane == "flat" then CFrame.identity else CFrame.Angles(math.pi / 2, 0, 0))
			local part = add("Block", cf, radius * 2 + thick, thick, radius * 2 + thick, color, material)
			part:SetAttribute("Form", string.format("H %.4f,%.4f,%.4f", radius, thick, thick * (if plane == "flat" then 0.6 else 0.8)))
			return
		end
		for i = 0, n - 1 do
			local t = i / n * math.pi * 2
			local spin = if plane == "flat" then CFrame.Angles(0, t, 0) else CFrame.Angles(0, 0, t)
			local cf = CFrame.new(x, y, z) * (tilt or CFrame.identity) * spin * CFrame.new(radius, 0, 0)
			local arc = math.pi * 2 * radius / n * 1.12
			add("Block", cf, thick, if plane == "flat" then thick * 0.6 else arc, if plane == "flat" then arc else thick * 0.8, color, material)
		end
	end

	-- A closed band through a list of points: scarves and belts that follow any body.
	function k.band(points: { Vector3 }, thick: number, color: Color3, material: Enum.Material?)
		if tagged then
			local spots = {}
			for i = 0, #points do
				local p = points[i % #points + 1]
				table.insert(spots, string.format("%.3f,%.3f,%.3f,%.3f", p.X, p.Y, p.Z, thick / 2))
			end
			add("Block", CFrame.identity, 1, 1, 1, color, material):SetAttribute("Form", `T {table.concat(spots, ";")} 1 - -`)
			return
		end
		for i = 1, #points, 2 do
			local p, q = points[i], points[(i + 1) % #points + 1]
			add("Round", CFrame.lookAt((p + q) / 2, q), thick, thick, (q - p).Magnitude * 1.5, color, material)
		end
	end

	-- The colour that glows in the lower half of the eyes: the liveliest one the creature has.
	local function spark(iris: Color3?): Color3
		if iris then
			return iris:Lerp(WHITE, 0.3)
		end
		for _, color in colors do
			local hue, strength, value = color:ToHSV()
			if strength > 0.3 and value > 0.35 then
				return Color3.fromHSV(hue, math.clamp(strength, 0.5, 0.75), 1)
			end
		end
		return Color3.fromHSV(0.58, 0.55, 1)
	end
	local cheerful = (colors[1].R * 7 + colors[1].G * 13 + colors[1].B * 29) % 1 < 0.45

	-- Eyes, cheeks and mouth on a head-shaped ellipsoid. opts:
	-- eye (size), wide (0..1 spread), up, glow (neon colour), iris, lid (angry eyelids), sleepy, mouth ("smile", "fangs", "none"), blush = false,
	-- patch ({ colour, width, height, tilt }: a marking around each eye)
	function k.face(x: number, y: number, z: number, w: number, h: number, d: number, opts: any?)
		local o = opts or {}
		local s, wide, up = o.eye or 1, o.wide or 0.48, o.up or 0.05
		if tagged and s < 0.1 then
			return -- this creature draws its own eyes
		end
		local function skin(px: number, py: number): number
			return z - math.sqrt(math.max(0.06, 1 - (px / (w / 2)) ^ 2 - (py / (h / 2)) ^ 2)) * d / 2
		end
		local function put(name: string, px: number, py: number, out: number, sx: number, sy: number, sz: number, color: Color3, rz: number?, material: Enum.Material?, shape: string?)
			local turn = math.atan2(px / (w / 2), 1.6) * 0.75
			local part = add(shape or "Round", CFrame.new(x + px, y + py, skin(px, py) - out) * CFrame.Angles(0, -turn, rad(rz or 0)), sx, sy, sz, color, material)
			part.Name = name
			return part
		end
		-- For the sculpting tool: painted on the skin, minus the same shape moved up. A crescent, so a smile.
		local function crescent(name: string, px: number, py: number, out: number, sx: number, sy: number, sz: number, color: Color3, up: number)
			put(name, px, py, out, sx, sy, sz, color):SetAttribute("Form", string.format("C 0,%.4f", up))
		end
		for side = -1, 1, 2 do
			local ex, ey = side * w / 2 * wide, up * h
			if o.patch then
				local part = put("Patch", ex, ey, -0.06, o.patch[2], o.patch[3], if tagged then 0.5 else 0.24, o.patch[1], side * (o.patch[4] or 0))
				if tagged then
					part:SetAttribute("Form", "P")
				end
			end
			if o.glow then
				put("Eye", ex, ey, 0, 0.44 * s, 0.36 * s, 0.2, o.glow, side * (if o.lid then 22 else 0), NEON)
			else
				if o.iris then
					put("Eye", ex, ey, -0.03, 0.54 * s, 0.66 * s, 0.22, o.iris)
				end
				put("Eye", ex, ey, 0, 0.4 * s, 0.54 * s, 0.24, BLACK)
				if tagged then
					crescent("Iris", ex, ey - 0.035 * s, 0.1, 0.32 * s, 0.4 * s, 0.2, spark(o.iris), 0.12 * s)
				end
				put("Glint", ex + 0.07 * s, ey + 0.12 * s, 0.1, 0.17 * s, 0.2 * s, 0.1, WHITE, 0, NEON)
				put("Glint", ex - 0.07 * s, ey - 0.12 * s, 0.1, 0.09 * s, 0.1 * s, 0.08, WHITE, 0, NEON)
			end
			if o.lid then
				put("Lid", ex, ey + 0.26 * s, 0.04, 0.6 * s, 0.22 * s, 0.26, o.lid, side * 20)
			elseif o.sleepy then
				put("Lid", ex, ey + 0.17 * s, 0.03, 0.52 * s, 0.32 * s, 0.26, o.sleepy)
			end
			if o.blush ~= false then
				put("Cheek", side * w / 2 * math.min(0.8, wide + 0.24), ey - 0.32 * s, -0.02, 0.3, 0.18, 0.12, PINK)
			end
			local my = up * h - 0.4 * s
			if tagged and o.mouth ~= "none" then
				if side == 1 and o.mouth == "fangs" then
					crescent("Mouth", 0, my + 0.08, 0, 0.52, 0.26, 0.4, BLACK, 0.075)
				elseif side == 1 and cheerful and not o.lid and not o.sleepy then
					crescent("Mouth", 0, my + 0.03, 0, 0.32, 0.3, 0.4, Color3.fromRGB(112, 34, 58), 0.17)
					put("Tongue", 0, my - 0.075, 0, 0.17, 0.09, 0.3, Color3.fromRGB(255, 120, 140))
				elseif side == 1 then
					crescent("Mouth", 0, my + 0.09, 0, 0.34, 0.27, 0.4, BLACK, 0.065)
				end
				if o.mouth == "fangs" then
					put("Fang", side * 0.17, my - 0.09, 0.03, 0.11, 0.24, 0.1, WHITE)
				end
			elseif o.mouth == "fangs" then
				put("Mouth", side * 0.11, my, 0.02, 0.24, 0.06, 0.08, BLACK, side * 12, nil, "Block")
				put("Fang", side * 0.17, my - 0.09, 0.03, 0.11, 0.24, 0.1, WHITE)
			elseif o.mouth ~= "none" then
				put("Mouth", side * 0.08, my, 0.02, 0.19, 0.055, 0.06, BLACK, side * 26, nil, "Block")
			end
		end
	end
	function k.ears(x: number, y: number, z: number, size: number, color: Color3, inner: Color3, lean: number?)
		for side = -1, 1, 2 do -- two wedges make one triangular ear
			local ear = CFrame.new(x * side, y, z) * CFrame.Angles(0, 0, rad(-(lean or 16) * side))
			joint(if side > 0 then "EarR" else "EarL", x * side, y - 0.35 * size, z)
			for half = -1, 1, 2 do
				add("Wedge", ear * CFrame.new(half * 0.18 * size, 0, 0) * CFrame.Angles(0, -half * math.pi / 2, 0), 0.24, 0.8 * size, 0.36 * size, color)
				add("Wedge", ear * CFrame.new(half * 0.1 * size, -0.08, -0.12) * CFrame.Angles(0, -half * math.pi / 2, 0), 0.08, 0.48 * size, 0.2 * size, inner)
			end
			limb = nil
		end
	end
	function k.legs(x: number, front: number, back: number, height: number, width: number, color: Color3, hoof: Color3?)
		for index, z in { front, back } do
			for side = 1, -1, -2 do
				joint(`Leg{if index == 1 then "F" else "B"}{if side > 0 then "R" else "L"}`, x * side, -1 + height, z)
				k.o(x * side, -1 + height / 2 + 0.08, z, width, height + 0.2, width, color)
				k.o(x * side, -0.88, z - 0.06, width * 1.15, 0.28, width * 1.3, hoof or color)
				limb = nil
			end
		end
	end
	function k.crown(x: number, y: number, z: number, size: number, color: Color3?, gem: Color3?)
		k.ring(x, y, z, 0.42 * size, 8, "flat", function(px, py, pz, angle, i)
			k.box(px, py, pz, 0.12 * size, 0.28 * size, 0.33 * size, color or GOLD, 0, angle, 0, Enum.Material.Metal)
			if i % 2 == 0 then
				k.o(px, py + 0.24 * size, pz, 0.17 * size, 0.42 * size, 0.2 * size, color or GOLD, 0, angle)
				k.o(x + (px - x) * 1.16, py, z + (pz - z) * 1.16, 0.12 * size, 0.15 * size, 0.15 * size, gem or Color3.fromRGB(255, 70, 100), 0, angle, 0, NEON)
			end
		end)
	end
	function k.flower(x: number, y: number, z: number, size: number, color: Color3, rx: number?, ry: number?)
		local spot = CFrame.new(x, y, z) * CFrame.Angles(rad(rx or 0), rad(ry or 0), 0)
		for i = 0, 4 do
			local t = i / 5 * math.pi * 2
			add("Round", spot * CFrame.new(math.cos(t) * 0.24 * size, math.sin(t) * 0.24 * size, 0), 0.36 * size, 0.36 * size, 0.14 * size, color)
		end
		add("Round", spot * CFrame.new(0, 0, -0.05 * size), 0.26 * size, 0.26 * size, 0.2 * size, Color3.fromRGB(255, 220, 90))
	end
	return k
end
