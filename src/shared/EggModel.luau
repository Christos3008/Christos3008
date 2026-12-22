--!strict
-- The 24 eggs. Colours come from the pets inside; the decoration gets richer with each tier.
local Config = require(script.Parent.Config)
local Pets = require(script.Parent.Pets)
local EggModel = {}
local GOLD = Color3.fromRGB(255, 204, 70)

-- An egg about `size` studs tall, centred on `base`.
function EggModel.build(egg: number, base: CFrame, size: number): Model
	local _, tier = Config.eggZone(egg)
	local ids = Pets.ByEgg[egg]
	local shell, mark, accent = Pets.Defs[ids[1]].primary, Pets.Defs[ids[2]].primary, Pets.Defs[ids[4]].primary
	local model = Instance.new("Model")
	model.Name = "Egg"
	local function add(shape: string, x: number, y: number, z: number, cf: CFrame, color: Color3, material: Enum.Material?): Part
		local part = Instance.new("Part")
		part.Size = Vector3.new(x, y, z) * size
		part.CFrame = base * CFrame.new(cf.Position * size) * cf.Rotation
		part.Color = color
		part.Material = material or Enum.Material.SmoothPlastic
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		part.Anchored, part.CanCollide, part.CanTouch = true, false, false
		if shape == "Round" then
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = part
		end
		part.Parent = model
		return part
	end
	-- three overlapping ellipsoids { height of centre, half height, half width } make a real egg shape
	local shells = { { -0.12, 0.38, 0.39 }, { 0, 0.42, 0.37 }, { 0.1, 0.42, 0.325 } }
	local function radius(y: number): number -- of the shell at height y
		local widest = 0
		for _, s in shells do
			widest = math.max(widest, s[3] * math.sqrt(math.max(0, 1 - ((y - s[1]) / s[2]) ^ 2)))
		end
		return widest
	end
	for index, s in shells do
		local part = add("Round", s[3] * 2, s[2] * 2, s[3] * 2, CFrame.new(0, s[1], 0), shell)
		part.Name = "Shell"
		if index == 1 then
			model.PrimaryPart = part
		end
	end
	local function ring(y: number, count: number, build: (CFrame, number) -> ())
		for i = 0, count - 1 do
			local angle = (i + y * 3) / count * math.pi * 2
			local slope = if y > 0 then 0.35 else -0.15
			build(CFrame.new(0, y, 0) * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -radius(y)) * CFrame.Angles(slope, 0, 0), i)
		end
	end
	if tier == 1 then
		for row, y in { -0.26, -0.03, 0.2 } do
			ring(y, 6 - row, function(cf, i)
				local s = 0.15 + (i + row) % 3 * 0.035
				add("Round", s, s, 0.05, cf, if (i + row) % 2 == 0 then mark else accent)
			end)
		end
	elseif tier == 2 then
		for row, y in { -0.2, 0.12 } do
			add("Round", radius(y) * 2.06, 0.15, radius(y) * 2.06, CFrame.new(0, y, 0), if row == 1 then mark else accent)
		end
		ring(-0.04, 10, function(cf, i)
			add("Block", 0.1, 0.1, 0.05, cf * CFrame.Angles(0, 0, math.pi / 4), if i % 2 == 0 then mark else accent, Enum.Material.Neon)
		end)
	else
		add("Round", radius(-0.06) * 2.08, 0.17, radius(-0.06) * 2.08, CFrame.new(0, -0.06, 0), GOLD, Enum.Material.Metal)
		ring(-0.06, 8, function(cf, i)
			add("Block", 0.11, 0.11, 0.08, cf * CFrame.new(0, 0, -0.02) * CFrame.Angles(0, 0, math.pi / 4), if i % 2 == 0 then mark else accent, Enum.Material.Neon)
		end)
		ring(0.22, 6, function(cf)
			add("Round", 0.07, 0.24, 0.05, cf, mark)
		end)
		for i = 0, 5 do
			add("Round", 0.06, 0.17, 0.06, CFrame.Angles(0, i * math.pi / 3, 0) * CFrame.new(0, 0.47, -0.13) * CFrame.Angles(-0.25, 0, 0), GOLD, Enum.Material.Metal)
		end
	end
	return model
end
return EggModel
