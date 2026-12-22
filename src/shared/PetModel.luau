--!strict
-- Builds every pet from simple parts, so the game needs no uploaded meshes.
local Config = require(script.Parent.Config)
local Pets = require(script.Parent.Pets)
local PetModel = {}

local WHITE, BLACK = Color3.new(1, 1, 1), Color3.fromRGB(25, 22, 32)
local GOLD = Color3.fromRGB(255, 200, 60)

-- Returns a model whose PrimaryPart faces -Z. All parts are anchored; move it with PivotTo or per-part offsets.
function PetModel.build(petId: string, variant: string?, mutation: string?): Model
	local def = Pets.Defs[petId]
	local model = Instance.new("Model")
	model.Name = petId
	local main, second = def.primary, def.secondary
	local material = Enum.Material.SmoothPlastic
	if variant == "Golden" then
		main, second, material = GOLD, Color3.fromRGB(255, 236, 150), Enum.Material.Foil
	end

	local function add(name: string, shape: string, size: Vector3, cf: CFrame, color: Color3, mat: Enum.Material?): BasePart
		local part: BasePart
		if shape == "Wedge" then
			part = Instance.new("WedgePart")
		else
			local p = Instance.new("Part")
			p.Shape = if shape == "Ball" then Enum.PartType.Ball elseif shape == "Cylinder" then Enum.PartType.Cylinder else Enum.PartType.Block
			part = p
		end
		part.Name = name
		part.Size = size
		part.CFrame = cf
		part.Color = color
		part.Material = mat or material
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Parent = model
		return part
	end
	local function v(x: number, y: number, z: number): Vector3
		return Vector3.new(x, y, z)
	end
	local function has(extra: string): boolean
		return string.find(` {def.extras} `, ` {extra} `, 1, true) ~= nil
	end

	local body = add("Body", "Block", v(1.3, 1.1, 1.5), CFrame.new(0, 0, 0.35), main)
	model.PrimaryPart = body
	add("Belly", "Block", v(0.9, 0.7, 1.52), CFrame.new(0, -0.2, 0.33), second)
	add("Head", "Block", v(1.7, 1.5, 1.4), CFrame.new(0, 0.95, -0.7), main)
	add("Face", "Block", v(1.1, 0.55, 0.1), CFrame.new(0, 0.62, -1.42), second)
	for _, side in { -1, 1 } do
		add("Eye", "Block", v(0.28, 0.46, 0.08), CFrame.new(side * 0.5, 1.12, -1.42), BLACK)
		add("Glint", "Block", v(0.12, 0.14, 0.05), CFrame.new(side * 0.5 + 0.05, 1.24, -1.47), WHITE, Enum.Material.Neon)
		add("FrontPaw", "Block", v(0.42, 0.45, 0.5), CFrame.new(side * 0.42, -0.72, -0.15), second)
		add("BackPaw", "Block", v(0.42, 0.45, 0.5), CFrame.new(side * 0.42, -0.72, 0.85), second)
		if def.ears == "cat" then
			add("Ear", "Wedge", v(0.2, 0.6, 0.55), CFrame.new(side * 0.58, 1.98, -0.6), main)
		elseif def.ears == "bunny" then
			add("Ear", "Block", v(0.38, 1.35, 0.22), CFrame.new(side * 0.42, 2.25, -0.6) * CFrame.Angles(0, 0, -side * 0.15), main)
			add("EarInner", "Block", v(0.18, 0.95, 0.06), CFrame.new(side * 0.42, 2.22, -0.73) * CFrame.Angles(0, 0, -side * 0.15), second)
		elseif def.ears == "bear" then
			add("Ear", "Ball", v(0.65, 0.65, 0.65), CFrame.new(side * 0.68, 1.75, -0.6), main)
		elseif def.ears == "dog" then
			add("Ear", "Block", v(0.24, 0.85, 0.5), CFrame.new(side * 0.95, 1.2, -0.6) * CFrame.Angles(0, 0, side * 0.2), second)
		end
		if has("wings") then
			local wing = CFrame.new(side * 0.65, 0.5, 0.5) * CFrame.Angles(0, side * 0.35, side * 0.45)
			add("Wing", "Block", v(1.5, 0.14, 0.95), wing * CFrame.new(side * 0.75, 0, 0), second)
			add("Wing", "Block", v(0.8, 0.13, 0.6), wing * CFrame.new(side * 1.75, 0, 0.12), main)
		end
		if has("horns") then
			add("Horn", "Block", v(0.24, 0.75, 0.24), CFrame.new(side * 0.55, 1.95, -0.7) * CFrame.Angles(-0.35, 0, -side * 0.35), second)
		end
		if has("antlers") then
			add("Antler", "Block", v(0.18, 1.0, 0.18), CFrame.new(side * 0.55, 2.1, -0.6) * CFrame.Angles(0, 0, -side * 0.45), second)
			add("Antler", "Block", v(0.16, 0.5, 0.16), CFrame.new(side * 0.95, 2.4, -0.6) * CFrame.Angles(0, 0, side * 0.5), second)
		end
		if has("claws") then
			add("Claw", "Ball", v(0.8, 0.8, 0.8), CFrame.new(side * 1.25, 0.1, -0.9), main)
			add("Claw", "Block", v(0.3, 0.45, 0.3), CFrame.new(side * 1.25, 0.55, -1.05), second)
		end
	end
	if has("horn") then
		add("Horn", "Block", v(0.24, 1.1, 0.24), CFrame.new(0, 2.05, -1.1) * CFrame.Angles(-0.4, 0, 0), GOLD, Enum.Material.Neon)
	end
	if has("beak") then
		add("Beak", "Wedge", v(0.5, 0.35, 0.5), CFrame.new(0, 0.78, -1.62), Color3.fromRGB(255, 180, 60))
	end
	if has("shell") then
		add("Shell", "Ball", v(1.7, 1.7, 1.7), CFrame.new(0, 0.65, 0.65), second)
	end
	if has("fin") then
		add("Fin", "Wedge", v(0.18, 0.75, 0.9), CFrame.new(0, 0.9, 0.55), second)
	end
	if has("spikes") then
		for i = 0, 2 do
			add("Spike", "Wedge", v(0.22, 0.5, 0.4), CFrame.new(0, 0.78, 0.15 + i * 0.4), second, Enum.Material.Neon)
		end
	end
	if has("leaf") then
		add("Leaf", "Block", v(0.5, 0.1, 0.8), CFrame.new(0.15, 1.85, -0.5) * CFrame.Angles(0.4, 0.5, 0), Color3.fromRGB(80, 200, 90))
	end
	if has("crown") then
		add("Crown", "Block", v(0.95, 0.25, 0.85), CFrame.new(0, 1.82, -0.7), GOLD, Enum.Material.Foil)
		for _, x in { -0.36, 0, 0.36 } do
			add("Crown", "Block", v(0.2, 0.35, 0.2), CFrame.new(x, 2.08, -1.02), GOLD, Enum.Material.Foil)
		end
	end
	if has("halo") then
		for i = 0, 7 do
			local a = i / 8 * math.pi * 2
			add("Halo", "Block", v(0.5, 0.12, 0.14), CFrame.new(math.cos(a) * 0.6, 2.7, -0.6 + math.sin(a) * 0.6) * CFrame.Angles(0, math.pi / 2 - a, 0), GOLD, Enum.Material.Neon)
		end
	end
	add("Tail", "Block", v(0.28, 0.28, 0.9), CFrame.new(0, 0.3, 1.4) * CFrame.Angles(0.6, 0, 0), second)

	if variant == "Rainbow" then
		local hue = 0
		for _, part in model:GetChildren() do
			if part:IsA("BasePart") and part.Name ~= "Eye" and part.Name ~= "Glint" then
				part.Color = Color3.fromHSV(hue % 1, 0.55, 1)
				hue += 0.09
			end
		end
	end
	if variant or mutation then
		local sparkle = Instance.new("ParticleEmitter")
		local color = if mutation then Config.Mutations[mutation].color elseif variant == "Golden" then GOLD else Color3.fromRGB(255, 150, 240)
		sparkle.Color = ColorSequence.new(color)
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

return PetModel
