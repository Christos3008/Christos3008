--!strict
-- Builds all 500 pets from smooth primitives, so the game needs no uploaded meshes.
-- A species decides the shape; the pet's colours and gear make it unique.
local Config = require(script.Parent.Config)
local Pets = require(script.Parent.Pets)
local PetModel = {}

local WHITE, BLACK = Color3.new(1, 1, 1), Color3.fromRGB(28, 24, 36)
local GOLD, PINK = Color3.fromRGB(255, 200, 60), Color3.fromRGB(255, 150, 170)
local BEAK = Color3.fromRGB(255, 176, 56)

type Look = { ears: string?, face: string?, tail: string?, back: string?, horns: string?, pattern: string?, feet: string?, body: Vector3?, head: Vector3?, eyes: number? }
local v = Vector3.new
local SPECIES: { [string]: Look } = {
	cat = { ears = "point", face = "muzzle whiskers", tail = "long" },
	dog = { ears = "flop", face = "snout", tail = "up", pattern = "patch" },
	bunny = { ears = "long", face = "muzzle teeth", tail = "puff" },
	bear = { ears = "round", face = "snout", tail = "puff", body = v(1.8, 1.7, 1.8) },
	fox = { ears = "big", face = "snout cheeks", tail = "bushy" },
	wolf = { ears = "big", face = "snout", tail = "bushy", back = "mane" },
	mouse = { ears = "disc", face = "muzzle whiskers", tail = "thin", body = v(1.3, 1.2, 1.5) },
	pig = { ears = "flop", face = "pig", tail = "curl", body = v(1.8, 1.6, 1.9) },
	cow = { ears = "side", face = "pig", tail = "tuft", horns = "short", pattern = "spots", body = v(1.8, 1.6, 2) },
	sheep = { ears = "side", face = "muzzle", tail = "puff", back = "wool" },
	goat = { ears = "side", face = "snout beard", tail = "up", horns = "curved" },
	ram = { ears = "side", face = "snout", tail = "puff", horns = "ram", back = "wool" },
	deer = { ears = "side", face = "snout", tail = "puff", horns = "antlers", pattern = "spots" },
	horse = { ears = "point", face = "snout", tail = "bushy", back = "ridge", body = v(1.4, 1.5, 2.1) },
	unicorn = { ears = "point", face = "snout", tail = "bushy", back = "ridge", horns = "unicorn", body = v(1.4, 1.5, 2) },
	lion = { ears = "round", face = "snout", tail = "tuft", back = "lionmane" },
	tiger = { ears = "round", face = "muzzle whiskers", tail = "long", pattern = "stripes", body = v(1.6, 1.5, 2) },
	panda = { ears = "round", face = "snout eyepatch", tail = "puff", pattern = "limbs", body = v(1.8, 1.7, 1.8) },
	raccoon = { ears = "point", face = "snout eyepatch", tail = "ringed" },
	monkey = { ears = "disc", face = "bigmuzzle", tail = "curl" },
	hedgehog = { ears = "round", face = "snout", back = "quills", body = v(1.7, 1.4, 1.9) },
	elephant = { ears = "huge", face = "trunk", tail = "thin", body = v(1.9, 1.7, 2), pattern = "tusks" },
	seal = { face = "muzzle whiskers", tail = "fluke", feet = "flippers", body = v(1.6, 1.2, 2.3) },
	whale = { face = "smile", tail = "fluke", feet = "flippers", back = "spout", body = v(2.1, 1.6, 2.4), head = v(2.2, 1.8, 1.9) },
	shark = { face = "teethrow", tail = "sharktail", feet = "flippers", back = "fin", body = v(1.5, 1.3, 2.4) },
	fish = { face = "smile", tail = "fishtail", feet = "flippers", back = "fin", body = v(1.2, 1.4, 1.6), pattern = "stripes" },
	axolotl = { ears = "gills", face = "smile", tail = "fishtail" },
	octopus = { face = "smile", feet = "tentacles", pattern = "spots", head = v(2.2, 2.1, 2), body = v(1.3, 0.8, 1.3) },
	crab = { face = "smile", feet = "crab", eyes = 1, body = v(2.3, 1.1, 1.5), head = v(1.7, 1.1, 1.3) },
	turtle = { face = "smile", tail = "thin", back = "shell" },
	snail = { face = "smile", feet = "slug", back = "spiral", eyes = 1 },
	frog = { face = "smile", eyes = 2, body = v(1.7, 1.2, 1.6), head = v(2, 1.4, 1.6) },
	lizard = { face = "smile", tail = "lizard", back = "ridge", pattern = "spots" },
	dino = { face = "snout", tail = "lizard", back = "spikes", body = v(1.6, 1.7, 1.8) },
	dragon = { face = "snout", tail = "lizard", horns = "dragon", back = "wings spikes", body = v(1.6, 1.6, 1.9) },
	wyrm = { face = "snout", tail = "lizard", horns = "dragon", back = "spikes", feet = "slug", body = v(1.3, 1.2, 2.4) },
	hydra = { face = "snout", tail = "lizard", horns = "dragon", back = "twinheads spikes", body = v(1.8, 1.6, 2) },
	bird = { face = "beak", tail = "feathers", back = "smallwings", feet = "bird", body = v(1.4, 1.4, 1.5) },
	duck = { face = "duckbill", tail = "feathers", back = "smallwings", feet = "bird", body = v(1.5, 1.3, 1.8) },
	owl = { ears = "tufts", face = "beak bigeyes", tail = "feathers", back = "smallwings", feet = "bird", body = v(1.6, 1.7, 1.5) },
	penguin = { face = "beak facemask", tail = "feathers", back = "smallwings", feet = "bird", body = v(1.6, 1.8, 1.5) },
	phoenix = { ears = "crest", face = "beak", tail = "flametail", back = "wings", feet = "bird" },
	griffin = { ears = "tufts", face = "beak", tail = "tuft", back = "wings mane" },
	bat = { ears = "big", face = "muzzle fangs", back = "batwings", feet = "bird", body = v(1.2, 1.2, 1.2) },
	bee = { ears = "antennae", face = "smile", tail = "stinger", back = "bugwings", pattern = "stripes", feet = "bird", body = v(1.5, 1.4, 1.9) },
	beetle = { ears = "antennae", face = "smile", horns = "beetle", back = "elytra", feet = "bug" },
	spider = { face = "fangs foureyes", feet = "spider", body = v(1.9, 1.6, 1.9), pattern = "spots", head = v(1.5, 1.3, 1.3) },
	slime = { face = "smile", feet = "slime", body = v(2.4, 1.3, 2.2), head = v(2.1, 1.7, 1.9) },
	ghost = { face = "smile", feet = "ghost", body = v(1.7, 1.5, 1.5), head = v(1.9, 1.9, 1.7) },
	golem = { ears = "bolts", face = "smile", back = "crystals", feet = "blocky", body = v(2, 1.8, 1.7) },
	imp = { ears = "side", face = "fangs", tail = "devil", horns = "dragon", back = "batwings" },
}

-- The model's PrimaryPart faces -Z. All parts are anchored; move it with PivotTo or per-part offsets.
function PetModel.build(petId: string, variant: string?, mutation: string?): Model
	local def = Pets.Defs[petId]
	local look = SPECIES[def.species]
	local model = Instance.new("Model")
	model.Name = petId
	local main, second, third = def.primary, def.secondary, def.accent
	local shine = 0
	if variant == "Golden" then
		main, second, third, shine = Color3.fromRGB(255, 196, 48), Color3.fromRGB(255, 238, 160), Color3.fromRGB(255, 160, 30), 0.35
	end
	local dark = main:Lerp(BLACK, 0.3)

	-- "Round" parts are ellipsoids: a sphere mesh stretches to the part's size.
	local function add(name: string, shape: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?): BasePart
		local part: BasePart = if shape == "Wedge" then Instance.new("WedgePart") else Instance.new("Part")
		part.Name = name
		part.Size = size
		part.CFrame = cf
		part.Color = color
		part.Material = material or Enum.Material.SmoothPlastic
		part.Reflectance = shine
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = name == "Body" or name == "Head"
		if shape == "Round" then
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = part
		end
		part.Parent = model
		return part
	end
	local function round(name: string, x: number, y: number, z: number, cf: CFrame, color: Color3, material: Enum.Material?)
		return add(name, "Round", v(x, y, z), cf, color, material)
	end
	local neon = Enum.Material.Neon
	local at, turn = CFrame.new, CFrame.Angles
	local function has(field: string?, word: string): boolean
		return field ~= nil and string.find(` {field} `, ` {word} `, 1, true) ~= nil
	end

	local bs = look.body or v(1.5, 1.4, 1.7)
	local hs = look.head or v(2, 1.75, 1.7)
	local floor = -1
	local bodyY = floor + 0.35 + bs.Y / 2
	if look.feet == "slime" or look.feet == "slug" then
		bodyY = floor + bs.Y / 2
	end
	local bodyZ = 0.45
	local body = round("Body", bs.X, bs.Y, bs.Z, at(0, bodyY, bodyZ), main)
	model.PrimaryPart = body
	round("Belly", bs.X * 0.78, bs.Y * 0.8, bs.Z * 0.8, at(0, bodyY - bs.Y * 0.12, bodyZ - bs.Z * 0.13), second)
	local hy = bodyY + bs.Y * 0.3 + hs.Y * 0.42
	local hz = -0.55
	local head = at(0, hy, hz) -- everything on the face is placed relative to the head
	round("Head", hs.X, hs.Y, hs.Z, head, main)
	-- z of the head's surface at a point on the face
	local function skin(x: number, y: number): number
		local d = 1 - (x / (hs.X / 2)) ^ 2 - (y / (hs.Y / 2)) ^ 2
		return -math.sqrt(math.max(0.05, d)) * hs.Z / 2
	end
	local top = hs.Y / 2

	for _, side in { -1, 1 } do
		-- eyes ------------------------------------------------------------
		local ex, ey = side * hs.X * 0.24, 0.08
		if look.eyes then -- on stalks (1) or on top of the head (2)
			ex, ey = side * hs.X * 0.27, top + (if look.eyes == 1 then 0.35 else 0.02)
			if look.eyes == 1 then
				add("Stalk", "Block", v(0.14, 0.6, 0.14), head * at(ex, top, -0.15), main)
			end
			round("EyeBall", 0.62, 0.62, 0.62, head * at(ex, ey, -0.2), if look.eyes == 1 then WHITE else main)
			round("Eye", 0.36, 0.44, 0.2, head * at(ex, ey, -0.45), BLACK)
			round("Glint", 0.14, 0.16, 0.08, head * at(ex + 0.06, ey + 0.1, -0.54), WHITE, neon)
		else
			local big = if has(look.face, "bigeyes") then 1.35 else 1
			local ez = skin(ex, ey)
			if has(look.face, "eyepatch") then
				round("Patch", 0.72, 0.8, 0.3, head * at(ex * 1.05, ey, ez + 0.1) * turn(0, 0, side * 0.4), second:Lerp(BLACK, 0.6))
			elseif big > 1 then
				round("EyeDisc", 0.86, 0.9, 0.3, head * at(ex * 1.05, ey, ez + 0.1), second)
			end
			round("Eye", 0.4 * big, 0.56 * big, 0.24, head * at(ex, ey, ez + 0.02), BLACK)
			round("Glint", 0.17 * big, 0.2 * big, 0.1, head * at(ex + 0.07, ey + 0.13, ez - 0.09), WHITE, neon)
			round("Glint", 0.08, 0.1, 0.08, head * at(ex - 0.07, ey - 0.12, ez - 0.09), WHITE, neon)
			if has(look.face, "foureyes") then
				round("Eye", 0.2, 0.24, 0.16, head * at(ex * 1.55, ey + 0.32, skin(ex * 1.55, ey + 0.32)), BLACK)
			end
		end
		round("Cheek", 0.32, 0.2, 0.12, head * at(side * hs.X * 0.35, -0.24, skin(hs.X * 0.35, -0.24) + 0.02), PINK)

		-- ears --------------------------------------------------------------
		local ears = look.ears
		if ears == "point" or ears == "big" or ears == "tufts" then
			local s = if ears == "big" then 1.35 elseif ears == "tufts" then 0.75 else 1
			local ear = head * at(side * hs.X * 0.3, top * 0.92 + 0.12 * s, 0) * turn(0, 0, -side * 0.28)
			for _, half in { -1, 1 } do -- two wedges make one triangular ear
				add("Ear", "Wedge", v(0.24, 0.72 * s, 0.36 * s), ear * at(half * 0.18 * s, 0, 0) * turn(0, -half * math.pi / 2, 0), main)
			end
			add("EarInner", "Wedge", v(0.08, 0.42 * s, 0.2 * s), ear * at(0.1 * s, -0.08, -0.12) * turn(0, -math.pi / 2, 0), second)
			add("EarInner", "Wedge", v(0.08, 0.42 * s, 0.2 * s), ear * at(-0.1 * s, -0.08, -0.12) * turn(0, math.pi / 2, 0), second)
		elseif ears == "long" then
			local ear = head * at(side * 0.42, top + 0.55, 0.05) * turn(0, 0, -side * 0.18)
			round("Ear", 0.5, 1.6, 0.34, ear, main)
			round("EarInner", 0.28, 1.15, 0.2, ear * at(0, -0.02, -0.11), PINK)
		elseif ears == "round" or ears == "disc" or ears == "huge" then
			local s = if ears == "round" then 0.68 elseif ears == "disc" then 1 else 1.5
			local ear = head * at(side * (hs.X * 0.36 + (s - 0.68) * 0.45), if ears == "huge" then 0.15 else top * 0.75, 0.1)
			round("Ear", s, s, 0.34, ear, main)
			round("EarInner", s * 0.62, s * 0.62, 0.2, ear * at(0, -0.02, -0.11), if ears == "round" then second else PINK)
		elseif ears == "flop" then
			round("Ear", 0.32, 1.05, 0.62, head * at(side * hs.X * 0.5, 0.08, 0) * turn(0, 0, side * 0.22), dark)
		elseif ears == "side" then
			round("Ear", 0.78, 0.34, 0.26, head * at(side * (hs.X * 0.5 + 0.2), 0.3, 0.05) * turn(0, 0, -side * 0.25), main)
			round("EarInner", 0.5, 0.18, 0.14, head * at(side * (hs.X * 0.5 + 0.22), 0.3, -0.06) * turn(0, 0, -side * 0.25), PINK)
		elseif ears == "gills" then
			for i = -1, 1 do
				round("Gill", 0.8, 0.2, 0.2, head * at(side * (hs.X * 0.5 + 0.22), 0.25 + i * 0.3, 0.15) * turn(0, 0, side * (0.2 + i * 0.35)), third)
			end
		elseif ears == "antennae" then
			add("Antenna", "Block", v(0.09, 0.7, 0.09), head * at(side * 0.34, top + 0.22, -0.2) * turn(-0.2, 0, -side * 0.35), BLACK)
			round("AntennaTip", 0.24, 0.24, 0.24, head * at(side * 0.47, top + 0.58, -0.27), third)
		elseif ears == "bolts" then
			add("Bolt", "Block", v(0.4, 0.5, 0.5), head * at(side * (hs.X * 0.5 + 0.05), 0.1, 0), third, Enum.Material.Metal)
		end

		-- horns -------------------------------------------------------------
		local horns = look.horns
		if horns == "short" then
			round("Horn", 0.24, 0.55, 0.24, head * at(side * 0.55, top * 0.98, 0) * turn(0, 0, -side * 0.5), Color3.fromRGB(245, 235, 210))
		elseif horns == "curved" or horns == "dragon" then
			local color = if horns == "dragon" then third else Color3.fromRGB(230, 215, 180)
			round("Horn", 0.3, 0.75, 0.3, head * at(side * 0.5, top + 0.12, 0.1) * turn(0.4, 0, -side * 0.3), color)
			round("Horn", 0.2, 0.6, 0.2, head * at(side * 0.66, top + 0.52, 0.36) * turn(0.9, 0, -side * 0.2), color)
		elseif horns == "ram" then
			for i = 0, 5 do
				local a = i * 0.85
				round(
					"Horn",
					0.46 - i * 0.045,
					0.46 - i * 0.045,
					0.4,
					head * at(side * (hs.X * 0.44 + i * 0.03), 0.42 + math.cos(a) * 0.36, 0.12 + math.sin(a) * 0.42),
					if i % 2 == 0 then third else third:Lerp(BLACK, 0.15)
				)
			end
		elseif horns == "antlers" then
			local wood = Color3.fromRGB(150, 104, 70)
			local antler = head * at(side * 0.4, top, 0.05) * turn(0, 0, -side * 0.42)
			round("Antler", 0.18, 1.2, 0.18, antler * at(0, 0.5, 0), wood)
			round("Antler", 0.14, 0.62, 0.14, antler * at(side * 0.22, 0.62, 0) * turn(0, 0, -side * 0.8), wood)
			round("Antler", 0.13, 0.5, 0.13, antler * at(-side * 0.16, 0.85, 0) * turn(0, 0, side * 0.7), wood)
		elseif horns == "beetle" then
			round("Horn", 0.22, 0.9, 0.22, head * at(side * 0.25, 0.25, -hs.Z * 0.6) * turn(-0.9, 0, side * 0.25), dark)
		end

		-- feet ---------------------------------------------------------------
		local feet = look.feet
		local limb = if look.pattern == "limbs" then second:Lerp(BLACK, 0.7) else dark
		if feet == nil or feet == "blocky" then
			for _, z in { -0.15, 1.0 } do
				if feet == "blocky" then
					add("Foot", "Block", v(0.72, 0.6, 0.72), at(side * bs.X * 0.32, floor + 0.3, z), limb, Enum.Material.Slate)
				else
					round("Foot", 0.58, 0.62, 0.68, at(side * bs.X * 0.3, floor + 0.3, z), limb)
				end
			end
		elseif feet == "bird" then
			round("Foot", 0.42, 0.24, 0.66, at(side * 0.34, floor + 0.12, 0.2), BEAK)
		elseif feet == "flippers" then
			round("Flipper", 1.1, 0.22, 0.6, at(side * (bs.X * 0.5 + 0.3), bodyY - bs.Y * 0.25, bodyZ - 0.2) * turn(0, side * 0.4, -side * 0.35), dark)
		elseif feet == "tentacles" then
			for i = 0, 3 do
				local a = i * 0.8 + 0.35
				round("Tentacle", 0.44, 0.4, 1.1, at(0, floor + 0.2, 0.2) * turn(0, side * a, 0) * at(0, 0, -0.95), if i % 2 == 0 then main else dark)
			end
		elseif feet == "crab" or feet == "spider" or feet == "bug" then
			for i = 0, 2 do
				round("Leg", 1.05, 0.2, 0.2, at(side * (bs.X * 0.5 + 0.25), floor + 0.42, bodyZ - 0.45 + i * 0.5) * turn(0, side * (i - 1) * -0.35, -side * 0.55), dark)
			end
			if feet == "crab" then
				round("Arm", 0.7, 0.26, 0.26, at(side * 1.3, bodyY + 0.2, -0.35) * turn(0, side * 0.6, side * 0.5), dark)
				round("Claw", 0.85, 0.72, 0.6, at(side * 1.62, bodyY + 0.62, -0.75), main)
				round("ClawTip", 0.3, 0.6, 0.35, at(side * 1.48, bodyY + 1.02, -0.85) * turn(0, 0, side * 0.35), second)
			end
		end

		-- wings ---------------------------------------------------------------
		local wings = if has(look.back, "wings") or has(def.gear, "wings")
			then "big"
			elseif has(look.back, "batwings") then "bat"
			elseif has(look.back, "smallwings") then "small"
			elseif has(look.back, "bugwings") then "bug"
			else nil
		if wings == "big" then
			local wing = at(side * bs.X * 0.4, bodyY + 0.45, bodyZ + 0.15) * turn(0.2, side * 0.35, side * 0.55)
			for i = 0, 3 do
				round("Wing", 1.7 - i * 0.22, 0.16, 0.5, wing * turn(0, -side * i * 0.27, 0) * at(side * (0.85 - i * 0.1), -i * 0.05, 0.15 + i * 0.12), if i % 2 == 0 then second else third)
			end
		elseif wings == "bat" then
			local wing = at(side * bs.X * 0.4, bodyY + 0.4, bodyZ + 0.1) * turn(0, side * 0.3, side * 0.5)
			round("Wing", 1.5, 0.14, 0.9, wing * at(side * 0.75, 0, 0), dark)
			round("Wing", 0.9, 0.12, 0.6, wing * at(side * 1.45, 0.12, 0.25) * turn(0, 0, side * 0.35), second)
		elseif wings == "small" then
			round("Wing", 0.28, 0.85, 1, at(side * bs.X * 0.5, bodyY + 0.05, bodyZ + 0.05) * turn(0.35, 0, side * 0.25), dark)
		elseif wings == "bug" then
			for i = 0, 1 do
				local p = round("Wing", 1.3 - i * 0.3, 0.1, 0.7, at(side * 0.75, bodyY + bs.Y * 0.5 + 0.2, bodyZ + 0.1 + i * 0.5) * turn(0, -side * (0.2 + i * 0.4), side * 0.5), WHITE)
				p.Transparency = 0.35
			end
		end
		if has(look.back, "elytra") then
			round("Shell", bs.X * 0.62, bs.Y * 0.9, bs.Z * 1.05, at(side * bs.X * 0.24, bodyY + 0.22, bodyZ + 0.12), third)
		end
		if has(look.back, "twinheads") then -- two extra heads for the hydra
			local extra = at(side * 1.25, hy + 0.15, 0.15)
			round("Neck", 0.5, 1.2, 0.5, at(side * 0.85, bodyY + 0.75, 0.35) * turn(0, 0, -side * 0.6), main)
			round("MiniHead", 1, 0.9, 1, extra, main)
			round("MiniSnout", 0.55, 0.4, 0.5, extra * at(0, -0.1, -0.5), second)
			round("Eye", 0.2, 0.28, 0.14, extra * at(-0.2, 0.1, -0.44), BLACK)
			round("Eye", 0.2, 0.28, 0.14, extra * at(0.2, 0.1, -0.44), BLACK)
		end
	end

	-- face -----------------------------------------------------------------------
	local face, my = look.face, -0.26
	local mz = skin(0, my)
	local mouth = false
	if has(face, "muzzle") or has(face, "bigmuzzle") then
		local s = if has(face, "bigmuzzle") then 1.6 else 1
		round("Muzzle", 0.72 * s, 0.46 * s, 0.4, head * at(0, my - 0.02, mz + 0.05), second)
		round("Nose", 0.22, 0.15, 0.14, head * at(0, my + 0.12, mz - 0.14), PINK)
		mouth = true
	elseif has(face, "snout") then
		round("Snout", 0.82, 0.6, 0.72, head * at(0, my, mz - 0.04), second)
		round("Nose", 0.32, 0.22, 0.2, head * at(0, my + 0.16, mz - 0.36), BLACK)
	elseif has(face, "pig") then
		round("Snout", 0.84, 0.56, 0.44, head * at(0, my, mz - 0.02), PINK)
		for _, side in { -1, 1 } do
			round("Nostril", 0.13, 0.2, 0.08, head * at(side * 0.16, my, mz - 0.23), Color3.fromRGB(180, 80, 104))
		end
	elseif has(face, "beak") then
		round("Beak", 0.46, 0.34, 0.66, head * at(0, my + 0.08, mz - 0.14), BEAK)
	elseif has(face, "duckbill") then
		round("Beak", 0.88, 0.22, 0.8, head * at(0, my + 0.06, mz - 0.2), BEAK)
		round("Beak", 0.7, 0.16, 0.6, head * at(0, my - 0.08, mz - 0.14), Color3.fromRGB(236, 140, 40))
	elseif has(face, "trunk") then
		for i = 0, 4 do
			round("Trunk", 0.5 - i * 0.05, 0.5, 0.5 - i * 0.05, head * at(0, my - i * 0.24, mz - 0.1 - math.sin(i * 0.55) * 0.35), main)
		end
	end
	if has(face, "facemask") then
		round("Mask", hs.X * 0.82, hs.Y * 0.66, 0.5, head * at(0, -0.08, -hs.Z * 0.3), second)
	end
	if has(face, "cheeks") then
		for _, side in { -1, 1 } do
			round("Fluff", 0.6, 0.7, 0.6, head * at(side * hs.X * 0.36, -0.36, -0.22) * turn(0, 0, side * 0.5), second)
		end
	end
	if has(face, "smile") or mouth then
		for _, side in { -1, 1 } do
			add("Mouth", "Block", v(0.2, 0.06, 0.05), head * at(side * 0.08, my - 0.08, mz - 0.16 + (if mouth then 0 else 0.12)) * turn(0, 0, side * 0.45), BLACK)
		end
	end
	if has(face, "whiskers") then
		for _, side in { -1, 1 } do
			for i = 0, 1 do
				add("Whisker", "Block", v(0.6, 0.035, 0.035), head * at(side * 0.66, my + 0.04 - i * 0.14, mz + 0.05) * turn(0, side * 0.3, side * (0.12 - i * 0.24)), WHITE)
			end
		end
	end
	if has(face, "teeth") then
		add("Teeth", "Block", v(0.2, 0.2, 0.06), head * at(0, my - 0.2, mz - 0.1), WHITE)
	elseif has(face, "fangs") or has(face, "teethrow") or look.pattern == "tusks" then
		local tusk = look.pattern == "tusks"
		for _, side in { -1, 1 } do
			round(
				"Fang",
				if tusk then 0.18 else 0.13,
				if tusk then 0.7 else 0.3,
				0.14,
				head * at(side * (if tusk then 0.42 else 0.2), my - 0.22, mz - 0.06) * turn(if tusk then -0.7 else 0, 0, 0),
				WHITE
			)
		end
	end
	if has(face, "beard") then
		round("Beard", 0.32, 0.6, 0.3, head * at(0, my - 0.5, mz + 0.05), second)
	end

	-- back and tail ----------------------------------------------------------------
	local rear = bodyZ + bs.Z / 2
	local ridge = bodyY + bs.Y / 2
	if has(look.back, "shell") then
		round("Shell", bs.X * 1.25, bs.Y * 1.1, bs.Z * 1.08, at(0, bodyY + 0.35, bodyZ + 0.14), third)
		round("ShellRim", bs.X * 1.36, 0.36, bs.Z * 1.18, at(0, bodyY + 0.08, bodyZ + 0.14), second)
		for i = 0, 4 do
			local a = i / 5 * math.pi * 2
			round("ShellSpot", 0.5, 0.2, 0.5, at(math.cos(a) * 0.5, bodyY + 0.98, bodyZ + 0.14 + math.sin(a) * 0.5), third:Lerp(BLACK, 0.25))
		end
	elseif has(look.back, "spiral") then
		for i = 0, 3 do
			local s = 1.9 - i * 0.42
			round("Shell", 0.95 + i * 0.12, s, s, at(0, bodyY + 0.8 + i * 0.03, bodyZ + 0.3 - i * 0.05), if i % 2 == 0 then third else second)
		end
	elseif has(look.back, "wool") then
		for i = 0, 8 do
			local a = i / 9 * math.pi * 2
			round("Wool", 0.95, 0.95, 0.95, at(math.cos(a) * bs.X * 0.4, bodyY + 0.2 + (i % 2) * 0.3, bodyZ + 0.1 + math.sin(a) * bs.Z * 0.4), second)
		end
		round("Wool", 1.1, 0.6, 0.9, head * at(0, top * 0.95, 0.05), second)
	elseif has(look.back, "quills") then
		for row = 0, 2 do
			for i = -2, 2 do
				round("Quill", 0.2, 0.95, 0.2, at(i * 0.32, bodyY + bs.Y * 0.46 - math.abs(i) * 0.12, bodyZ - 0.25 + row * 0.5) * turn(0.75, 0, -i * 0.32), if (row + i) % 2 == 0 then dark else third)
			end
		end
	elseif has(look.back, "lionmane") or has(look.back, "mane") then
		local count = if has(look.back, "lionmane") then 11 else 6
		for i = 0, count - 1 do
			local a = if count == 11 then i / 11 * math.pi * 2 else math.pi + i / 5 * math.pi
			local r = if count == 11 then 1.02 else 0.7
			round("Mane", 0.72, 0.72, 0.6, at(math.cos(a) * r, hy + math.sin(a) * r * 0.92 - (if count == 11 then 0 else 0.15), hz + 0.4), third)
		end
	elseif has(look.back, "crystals") then
		for i = 0, 2 do
			add("Crystal", "Block", v(0.42, 1.1 - i * 0.2, 0.42), at((i - 1) * 0.5, ridge + 0.15, bodyZ + 0.2) * turn(0.3, 0.7, (1 - i) * 0.4), third, neon)
		end
	elseif has(look.back, "fin") then
		add("Fin", "Wedge", v(0.18, 0.9, 1), at(0, ridge + 0.3, bodyZ), dark)
	elseif has(look.back, "spout") then
		for _, side in { -1, 0, 1 } do
			round("Spout", 0.2, 0.7, 0.2, head * at(side * 0.22, top + 0.35, 0.1) * turn(0, 0, -side * 0.6), Color3.fromRGB(170, 226, 255))
		end
	end
	if has(look.back, "ridge") then
		for i = 0, 3 do
			round("Ridge", 0.34, 0.62, 0.62, at(0, hy + top * 0.95 - i * 0.42, hz + 0.25 + i * 0.36), third)
		end
	elseif has(look.back, "spikes") then
		for i = 0, 3 do
			add("Spike", "Wedge", v(0.2, 0.5 - i * 0.04, 0.44), at(0, ridge + 0.16 - i * 0.05, bodyZ - 0.35 + i * 0.4), third)
		end
	end

	local tail = look.tail
	local function chain(count: number, size: number, shrink: number, rise: number, color: (number) -> Color3, curl: number?)
		for i = 0, count - 1 do
			local s = size - i * shrink
			round(
				"Tail",
				s,
				s,
				0.62,
				at(math.sin(i * (curl or 0)) * 0.3, bodyY + 0.05 + i * rise, rear + 0.05 + i * 0.3 * (if curl then 0.5 else 1)) * turn(if rise > 0 then 0.6 else -0.1, 0, 0),
				color(i)
			)
		end
	end
	if tail == "long" then
		chain(5, 0.34, 0.02, 0.2, function(i)
			return if i == 4 then second else main
		end)
	elseif tail == "thin" then
		chain(4, 0.18, 0.02, 0.1, function()
			return PINK
		end)
	elseif tail == "up" then
		round("Tail", 0.32, 0.95, 0.32, at(0, bodyY + 0.55, rear + 0.08) * turn(0.45, 0, 0), dark)
	elseif tail == "curl" then
		chain(5, 0.24, 0.02, 0.14, function()
			return dark
		end, 1.4)
	elseif tail == "puff" then
		round("Tail", 0.62, 0.62, 0.62, at(0, bodyY + 0.15, rear + 0.08), second)
	elseif tail == "bushy" then
		round("Tail", 0.72, 0.72, 1.5, at(0, bodyY + 0.42, rear + 0.5) * turn(0.7, 0, 0), main)
		round("TailTip", 0.56, 0.56, 0.75, at(0, bodyY + 0.86, rear + 0.98) * turn(0.7, 0, 0), second)
	elseif tail == "ringed" then
		chain(5, 0.56, 0.03, 0.16, function(i)
			return if i % 2 == 0 then dark else second
		end)
	elseif tail == "tuft" or tail == "devil" then
		chain(4, 0.18, 0, 0.2, function()
			return main
		end)
		round("TailTip", 0.44, 0.44, 0.5, at(0, bodyY + 0.8, rear + 1.15), third)
	elseif tail == "lizard" then
		chain(5, 0.78, 0.14, 0.02, function(i)
			return if i % 2 == 0 then main else dark
		end)
	elseif tail == "feathers" then
		for i = -1, 1 do
			round("Tail", 0.32, 0.18, 0.9, at(i * 0.2, bodyY + 0.12, rear + 0.2) * turn(0.5, -i * 0.35, 0), if i == 0 then third else dark)
		end
	elseif tail == "flametail" then
		for i = -1, 1 do
			round("Tail", 0.42, 0.26, 1.6, at(i * 0.32, bodyY + 0.25, rear + 0.5) * turn(0.45, -i * 0.35, 0), if i == 0 then third else second, neon)
		end
	elseif tail == "fluke" or tail == "sharktail" or tail == "fishtail" then
		round("Tail", 0.55, 0.5, 0.9, at(0, bodyY + 0.02, rear + 0.2), main)
		for _, side in { -1, 1 } do
			local flat = tail == "fluke"
			round(
				"Fluke",
				if flat then 0.95 else 0.18,
				if flat then 0.18 else 0.95,
				0.5,
				at(if flat then side * 0.42 else 0, bodyY + 0.05 + (if flat then 0 else side * 0.4), rear + 0.72) * turn(if flat then 0 else -side * 0.5, if flat then side * -0.45 else 0, 0),
				dark
			)
		end
	elseif tail == "stinger" then
		round("Tail", 0.24, 0.24, 0.7, at(0, bodyY - 0.05, rear + 0.15), BLACK)
	end
	if look.feet == "slug" then
		round("Foot", bs.X * 1.05, 0.42, bs.Z * 1.3, at(0, floor + 0.2, bodyZ), second)
	elseif look.feet == "slime" then
		round("Puddle", bs.X * 1.22, 0.36, bs.Z * 1.22, at(0, floor + 0.16, bodyZ - 0.1), dark)
	elseif look.feet == "ghost" then
		for i = -1, 1 do
			round("Wisp", 0.62, 0.95, 0.62, at(i * 0.5, floor + 0.5, bodyZ), main)
		end
	end
	if has(look.ears, "crest") then
		for i = -1, 1 do
			round("Crest", 0.24, 0.85, 0.3, head * at(i * 0.24, top + 0.28 - math.abs(i) * 0.1, 0.05) * turn(0.25, 0, -i * 0.4), if i == 0 then third else second, neon)
		end
	end

	-- markings ------------------------------------------------------------------------
	if look.pattern == "stripes" then
		for i = 0, 2 do
			round("Stripe", bs.X * (1.03 - math.abs(i - 1) * 0.12), bs.Y * (1.03 - math.abs(i - 1) * 0.12), 0.2, at(0, bodyY + 0.02, bodyZ - bs.Z * 0.22 + i * bs.Z * 0.25), dark:Lerp(BLACK, 0.4))
		end
		for i = -1, 1 do
			round("Stripe", 0.12, 0.42, 0.2, head * at(i * 0.24, top * 0.72, skin(i * 0.24, top * 0.72) + 0.04) * turn(-0.6, 0, 0), dark:Lerp(BLACK, 0.4))
		end
	elseif look.pattern == "spots" then
		for i = 0, 4 do
			local a, side = i * 1.3 + 0.4, if i % 2 == 0 then 1 else -1
			local y = math.sin(a) * bs.Y * 0.28
			round("Spot", 0.2, 0.42, 0.46, at(side * bs.X * 0.44, bodyY + 0.15 + y * 0.6, bodyZ - bs.Z * 0.25 + i * bs.Z * 0.13), third)
		end
	elseif look.pattern == "patch" and not look.eyes then
		round("Patch", 0.78, 0.86, 0.3, head * at(hs.X * 0.25, 0.1, skin(hs.X * 0.25, 0.1) + 0.11), dark)
	end

	-- gear from rarity --------------------------------------------------------------------
	local gear = def.gear
	local crown = head * at(0, top + (if look.eyes then 0.2 else 0.08), 0.05)
	if has(gear, "crown") then
		for i = 0, 7 do
			local a = i / 8 * math.pi * 2
			add("Crown", "Block", v(0.32, 0.3, 0.12), crown * turn(0, -a, 0) * at(0, 0, -0.42), GOLD, Enum.Material.Metal)
			if i % 2 == 0 then
				round("CrownTip", 0.2, 0.44, 0.16, crown * turn(0, -a, 0) * at(0, 0.24, -0.42), GOLD)
				round("CrownGem", 0.15, 0.15, 0.12, crown * turn(0, -a, 0) * at(0, 0.02, -0.5), Color3.fromRGB(255, 70, 100), neon)
			end
		end
	end
	if has(gear, "horns") and not look.horns then
		for _, side in { -1, 1 } do
			round("Horn", 0.26, 0.7, 0.26, head * at(side * 0.42, top + 0.12, 0) * turn(0, 0, -side * 0.35), third)
		end
	end
	if has(gear, "gem") then
		local gem = add("Gem", "Block", v(0.3, 0.3, 0.16), head * at(0, top * 0.56, skin(0, top * 0.56) - 0.02) * turn(0, 0, math.pi / 4), third, neon)
		gem.Reflectance = 0
	end
	if has(gear, "flower") or has(gear, "leaf") or has(gear, "bow") then
		local spot = head * at(hs.X * 0.3, top * 0.86, -0.25) * turn(-0.5, 0, -0.4)
		if has(gear, "flower") then
			for i = 0, 4 do
				local a = i / 5 * math.pi * 2
				round("Petal", 0.34, 0.34, 0.12, spot * at(math.cos(a) * 0.22, math.sin(a) * 0.22, 0), third)
			end
			round("Pollen", 0.24, 0.24, 0.18, spot * at(0, 0, -0.05), Color3.fromRGB(255, 220, 90))
		elseif has(gear, "leaf") then
			round("Leaf", 0.3, 0.75, 0.1, spot * turn(0, 0, 0.5) * at(0, 0.2, 0), Color3.fromRGB(94, 200, 90))
		else
			round("Bow", 0.46, 0.36, 0.18, spot * at(-0.24, 0, 0) * turn(0, 0, 0.3), third)
			round("Bow", 0.46, 0.36, 0.18, spot * at(0.24, 0, 0) * turn(0, 0, -0.3), third)
			round("Bow", 0.2, 0.2, 0.22, spot, third:Lerp(BLACK, 0.2))
		end
	end
	if has(gear, "scarf") or has(gear, "collar") then
		local wide = if has(gear, "scarf") then 0.42 else 0.24
		round("Collar", bs.X * 0.98, wide, 1.3, at(0, bodyY + bs.Y * 0.32, -0.12) * turn(-0.35, 0, 0), third)
		if has(gear, "collar") then
			round("Bell", 0.32, 0.32, 0.3, at(0, bodyY + bs.Y * 0.12, -0.74), GOLD)
		else
			round("ScarfEnd", 0.34, 0.8, 0.18, at(0.35, bodyY - 0.05, -0.6) * turn(-0.15, 0, 0.2), third)
		end
	end
	if has(gear, "halo") then
		for i = 0, 11 do
			local a = i / 12 * math.pi * 2
			add("Halo", "Block", v(0.38, 0.1, 0.12), crown * at(math.cos(a) * 0.66, 0.85, math.sin(a) * 0.66) * turn(0, math.pi / 2 - a, 0), GOLD, neon)
		end
	end
	if look.horns == "unicorn" then
		for i = 0, 3 do
			round("Horn", 0.34 - i * 0.07, 0.42, 0.34 - i * 0.07, head * at(0, top + 0.02 + i * 0.27, -0.42 - i * 0.12) * turn(-0.4, 0, 0), if i % 2 == 0 then GOLD else WHITE, neon)
		end
	end

	if variant == "Rainbow" then
		for _, part in model:GetChildren() do
			if part:IsA("BasePart") and part.Name ~= "Eye" and part.Name ~= "Glint" and part.Name ~= "Mouth" and part.Name ~= "Nose" then
				local spot = part.Position
				part.Color = Color3.fromHSV((spot.Y * 0.16 + spot.Z * 0.12 + 0.6) % 1, 0.55, 1)
			end
		end
	end
	if variant or mutation or has(gear, "aura") then
		local sparkle = Instance.new("ParticleEmitter")
		sparkle.Color = ColorSequence.new(if mutation then Config.Mutations[mutation].color elseif variant == "Golden" then GOLD elseif variant then Color3.fromRGB(255, 150, 240) else third)
		sparkle.LightEmission = 0.8
		sparkle.Size = NumberSequence.new(0.35, 0)
		sparkle.Lifetime = NumberRange.new(0.6, 1)
		sparkle.Speed = NumberRange.new(0.5, 1.5)
		sparkle.SpreadAngle = Vector2.new(180, 180)
		sparkle.Rate = if mutation then 9 else 5
		sparkle.Parent = body
	end
	return model
end

PetModel.Species = SPECIES
return PetModel
