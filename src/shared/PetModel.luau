--!strict
-- Turns the drawings in PetLooks into models made of smooth primitives, so the game needs no uploaded meshes.
local Config = require(script.Parent.Config)
local PetLooks = table.clone(require(script.Parent.PetLooks))
for _, more in { require(script.Parent.PetLooksDream), require(script.Parent.PetLooksBeyond) } do
	for name, draw in more do
		PetLooks[name] = draw
	end
end
local Pets = require(script.Parent.Pets)
local PetModel = {}

local WHITE, BLACK = Color3.new(1, 1, 1), Color3.fromRGB(28, 24, 36)
local GOLD, PINK = Color3.fromRGB(255, 200, 60), Color3.fromRGB(255, 150, 170)
local NEON, SMOOTH = Enum.Material.Neon, Enum.Material.SmoothPlastic
local KEEP = { Eye = true, Glint = true, Mouth = true } -- never recoloured by Golden and Rainbow
local rad = math.rad

-- The pet faces -Z and stands on y = -1. Its PrimaryPart is the first part that was drawn.
-- All parts are anchored; move the model with PivotTo or per-part offsets.
function PetModel.build(petId: string, variant: string?, mutation: string?): Model
	local def = Pets.Defs[petId]
	local model = Instance.new("Model")
	model.Name = petId

	local function add(shape: string, cf: CFrame, x: number, y: number, z: number, color: Color3, material: Enum.Material?, clear: number?): BasePart
		local part: BasePart = if shape == "Wedge" then Instance.new("WedgePart") else Instance.new("Part")
		part.Name = "Part"
		part.Size = Vector3.new(x, y, z)
		part.CFrame = cf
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
		a = def.colors[1],
		b = def.colors[2],
		c = def.colors[3],
		d = def.colors[4],
		white = WHITE,
		black = BLACK,
		gold = GOLD,
		pink = PINK,
		neon = NEON,
		o = maker("Round", false), -- ellipsoid
		oo = maker("Round", true), -- a mirrored pair of them
		box = maker("Block", false),
		boxes = maker("Block", true),
		wedge = maker("Wedge", false),
		wedges = maker("Wedge", true),
	}
	function k.dark(color: Color3, amount: number?): Color3
		return color:Lerp(BLACK, amount or 0.3)
	end
	function k.light(color: Color3, amount: number?): Color3
		return color:Lerp(WHITE, amount or 0.4)
	end

	-- `count` balls along a curve from p to r that bends towards q: tails, necks, tentacles, horns...
	-- `color` may be a list, used in turn.
	function k.chain(count: number, p: Vector3, q: Vector3, r: Vector3, from: number, to: number, color: any, material: Enum.Material?, flat: number?)
		local reach = (q - p).Magnitude + (r - q).Magnitude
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
	function k.wings(...)
		fan(1, ...)
		fan(-1, ...)
	end
	-- Leathery wings: an arm, fingers and skin between them.
	function k.batwings(x: number, y: number, z: number, size: number, bone: Color3, skin: Color3, sweep: number?)
		local s = sweep or 25
		k.wings(x, y, z, 1, size * 0.75, 0.2, 48, 48, bone, { sweep = s, thick = 0.2 })
		for side = -1, 1, 2 do
			local tip = CFrame.new(x * side, y, z) * CFrame.Angles(0, rad(-s * side), 0) * CFrame.new(math.sin(rad(48)) * size * 0.7 * side, math.cos(rad(48)) * size * 0.7, 0)
			for i = 0, 3 do
				local length = size * (1.05 - i * 0.12)
				local blade = tip * CFrame.Angles(0, 0, rad(-(75 + i * 33) * side)) * CFrame.new(0, length / 2, 0.02 * i)
				add("Round", blade, size * 0.42, length, 0.09, skin)
				add("Round", blade * CFrame.new(0, 0, -0.05), 0.1, length * 1.02, 0.1, bone)
			end
			add("Round", tip * CFrame.new(-side * size * 0.32, -size * 0.32, 0.08), size * 0.8, size * 0.75, 0.08, skin)
			add("Round", tip * CFrame.new(0, 0.14, 0), 0.14, 0.42, 0.14, bone)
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
		for i = 0, n - 1 do
			local t = i / n * math.pi * 2
			local spin = if plane == "flat" then CFrame.Angles(0, t, 0) else CFrame.Angles(0, 0, t)
			local cf = CFrame.new(x, y, z) * (tilt or CFrame.identity) * spin * CFrame.new(radius, 0, 0)
			local arc = math.pi * 2 * radius / n * 1.12
			add("Block", cf, thick, if plane == "flat" then thick * 0.6 else arc, if plane == "flat" then arc else thick * 0.8, color, material)
		end
	end

	-- Eyes, cheeks and mouth on a head-shaped ellipsoid. opts:
	-- eye (size), wide (0..1 spread), up, glow (neon colour), iris, lid (angry eyelids), sleepy, mouth ("smile", "fangs", "none"), blush = false
	function k.face(x: number, y: number, z: number, w: number, h: number, d: number, opts: any?)
		local o = opts or {}
		local s, wide, up = o.eye or 1, o.wide or 0.48, o.up or 0.05
		local function skin(px: number, py: number): number
			return z - math.sqrt(math.max(0.06, 1 - (px / (w / 2)) ^ 2 - (py / (h / 2)) ^ 2)) * d / 2
		end
		local function put(name: string, px: number, py: number, out: number, sx: number, sy: number, sz: number, color: Color3, rz: number?, material: Enum.Material?, shape: string?)
			local turn = math.atan2(px / (w / 2), 1.6) * 0.75
			add(shape or "Round", CFrame.new(x + px, y + py, skin(px, py) - out) * CFrame.Angles(0, -turn, rad(rz or 0)), sx, sy, sz, color, material).Name = name
		end
		for side = -1, 1, 2 do
			local ex, ey = side * w / 2 * wide, up * h
			if o.glow then
				put("Eye", ex, ey, 0, 0.44 * s, 0.36 * s, 0.2, o.glow, side * (if o.lid then 22 else 0), NEON)
			else
				if o.iris then
					put("Eye", ex, ey, -0.03, 0.54 * s, 0.66 * s, 0.22, o.iris)
				end
				put("Eye", ex, ey, 0, 0.4 * s, 0.54 * s, 0.24, BLACK)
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
			if o.mouth == "fangs" then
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
			for half = -1, 1, 2 do
				add("Wedge", ear * CFrame.new(half * 0.18 * size, 0, 0) * CFrame.Angles(0, -half * math.pi / 2, 0), 0.24, 0.8 * size, 0.36 * size, color)
				add("Wedge", ear * CFrame.new(half * 0.1 * size, -0.08, -0.12) * CFrame.Angles(0, -half * math.pi / 2, 0), 0.08, 0.48 * size, 0.2 * size, inner)
			end
		end
	end
	function k.legs(x: number, front: number, back: number, height: number, width: number, color: Color3, hoof: Color3?)
		for _, z in { front, back } do
			k.oo(x, -1 + height / 2 + 0.08, z, width, height + 0.2, width, color)
			k.oo(x, -0.88, z - 0.06, width * 1.15, 0.28, width * 1.3, hoof or color)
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

	PetLooks[petId](k)

	if variant == "Golden" or variant == "Rainbow" then
		for _, part in model:GetChildren() do
			if part:IsA("BasePart") and not KEEP[part.Name] then
				if variant == "Golden" then
					local shade = part.Color.R * 0.3 + part.Color.G * 0.55 + part.Color.B * 0.15
					part.Color = Color3.fromRGB(190, 112, 14):Lerp(Color3.fromRGB(255, 232, 130), shade)
					part.Reflectance = if part.Material == NEON then 0 else 0.25
				else
					local spot = part.Position
					part.Color = Color3.fromHSV((spot.Y * 0.16 + spot.Z * 0.12 + 0.6) % 1, 0.55, 1)
				end
			end
		end
	end
	local order = (Config.Rarities :: any)[def.rarity].order
	if variant or mutation or order >= 5 then
		local sparkle = Instance.new("ParticleEmitter")
		sparkle.Color = ColorSequence.new(
			if mutation then Config.Mutations[mutation].color elseif variant == "Golden" then GOLD elseif variant then Color3.fromRGB(255, 150, 240) else (Config.Rarities :: any)[def.rarity].color
		)
		sparkle.LightEmission = 0.8
		sparkle.Size = NumberSequence.new(0.35, 0)
		sparkle.Lifetime = NumberRange.new(0.6, 1)
		sparkle.Speed = NumberRange.new(0.5, 1.5)
		sparkle.SpreadAngle = Vector2.new(180, 180)
		sparkle.Rate = if mutation then 9 else 3 + math.max(0, order - 4) * 2
		sparkle.Parent = model.PrimaryPart
	end
	return model
end

-- Middle and radius of a model, so any shape of pet fits its picture.
function PetModel.bounds(model: Model): (Vector3, number)
	local low, high = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			local cf, half = part.CFrame, part.Size / 2
			local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
			local reach = Vector3.new(
				math.sqrt((r.X * half.X) ^ 2 + (u.X * half.Y) ^ 2 + (l.X * half.Z) ^ 2),
				math.sqrt((r.Y * half.X) ^ 2 + (u.Y * half.Y) ^ 2 + (l.Y * half.Z) ^ 2),
				math.sqrt((r.Z * half.X) ^ 2 + (u.Z * half.Y) ^ 2 + (l.Z * half.Z) ^ 2)
			)
			low, high = low:Min(cf.Position - reach), high:Max(cf.Position + reach)
		end
	end
	local size = high - low
	return (low + high) / 2, math.max(size.Y * 1.04 + size.Z * 0.14, size.X * 0.92 + size.Z * 0.42) / 2
end

return PetModel
