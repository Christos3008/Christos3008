--!strict
-- Foundry machines, each built from parts with its own silhouette.
local Config = require(script.Parent.Config)
local MachineModel = {}

local SLOTS = {
	{ 0, 17 },
	{ -15, 17 },
	{ 15, 17 },
	{ -15, 3 },
	{ 15, 3 },
	{ 0, 4 },
	{ -22, -10 },
	{ 22, -10 },
	{ -23.5, 10 },
	{ 23.5, 10 },
}
function MachineModel.slot(index: number): CFrame
	return CFrame.new(SLOTS[index][1], 0.5, SLOTS[index][2])
end

function MachineModel.build(index: number, origin: CFrame): Model
	local def = Config.Machines[index]
	local model = Instance.new("Model")
	local dark = Color3.fromRGB(62, 64, 80)
	local function add(shape: Enum.PartType, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, name: string?): Part
		local p = Instance.new("Part")
		p.Name = name or "Part"
		p.Shape = shape
		p.Size = size
		p.CFrame = origin * cf
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Anchored = true
		p.Parent = model
		return p
	end
	local B, C, S = Enum.PartType.Block, Enum.PartType.Cylinder, Enum.PartType.Ball
	local up = CFrame.Angles(0, 0, math.pi / 2)
	local neon, metal = Enum.Material.Neon, Enum.Material.Metal
	local v = Vector3.new

	model.PrimaryPart = add(B, v(7, 1, 7), CFrame.new(0, 0.5, 0), dark, metal)
	local kind = (index - 1) % 5
	if kind == 0 then -- press / gravity-style column
		add(B, v(1, 6, 1), CFrame.new(-2.4, 4, 0), dark, metal)
		add(B, v(1, 6, 1), CFrame.new(2.4, 4, 0), dark, metal)
		add(B, v(6.4, 1.2, 3), CFrame.new(0, 7.2, 0), def.color)
		add(B, v(3.4, 2, 2.6), CFrame.new(0, 4.9, 0), def.color, metal)
		add(B, v(3, 0.6, 2.4), CFrame.new(0, 1.3, 0), def.color, neon, "Glow")
	elseif kind == 1 then -- smelter with chimney
		add(B, v(5.4, 4, 5), CFrame.new(0, 3, 0), def.color)
		add(C, v(5, 1.8, 1.8), CFrame.new(1.4, 7, 1.2) * up, dark, metal)
		add(C, v(0.6, 2.4, 2.4), CFrame.new(1.4, 9.6, 1.2) * up, def.color, metal)
		add(B, v(2.6, 2, 0.4), CFrame.new(-0.6, 2.4, -2.6), Color3.fromRGB(255, 140, 50), neon, "Glow")
	elseif kind == 2 then -- drum
		add(C, v(5.6, 4.6, 4.6), CFrame.new(0, 3.6, 0), def.color, metal)
		add(C, v(0.8, 5.2, 5.2), CFrame.new(-2, 3.6, 0), dark, metal)
		add(C, v(0.8, 5.2, 5.2), CFrame.new(2, 3.6, 0), dark, metal)
		add(S, v(2, 2, 2), CFrame.new(0, 6.6, 0), def.color, neon, "Glow")
	elseif kind == 3 then -- glass tank
		add(C, v(5.4, 4.6, 4.6), CFrame.new(0, 3.7, 0) * up, def.color, Enum.Material.Glass).Transparency = 0.45
		add(C, v(4.6, 3, 3), CFrame.new(0, 3.5, 0) * up, def.color, neon, "Glow")
		add(C, v(0.8, 5.2, 5.2), CFrame.new(0, 6.7, 0) * up, dark, metal)
		add(B, v(1, 2.4, 1), CFrame.new(0, 8, 0), def.color)
	else -- reactor orb
		add(C, v(2, 5, 5), CFrame.new(0, 2, 0) * up, def.color, metal)
		add(S, v(4, 4, 4), CFrame.new(0, 5.6, 0), def.color, neon, "Glow")
		for i = 0, 3 do
			local turn = CFrame.Angles(0, i * math.pi / 2, 0)
			add(B, v(0.7, 6, 0.7), turn * CFrame.new(2.7, 4, 0) * CFrame.Angles(0, 0, 0.12), dark, metal)
		end
	end
	if index > 5 then -- advanced machines get side coils
		for _, side in { -1, 1 } do
			add(C, v(4.6, 1.1, 1.1), CFrame.new(side * 3, 3.2, 2.8) * up, def.color, neon, "Glow")
		end
	end
	return model
end

return MachineModel
