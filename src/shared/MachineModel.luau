--!strict
-- Foundry machines, each built from parts with its own silhouette. They stand on decks of ten, one behind the other.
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
local DECK_GAP = Config.PLOT_SIZE + 4
function MachineModel.deckOf(index: number): number
	return (index - 1) // Config.Foundry.DECK + 1
end
function MachineModel.slot(index: number): CFrame
	local slot = SLOTS[(index - 1) % Config.Foundry.DECK + 1]
	return CFrame.new(slot[1], 0.5, slot[2] + (MachineModel.deckOf(index) - 1) * DECK_GAP)
end

-- Machines 11 to 30. a: the part maker below, c: the machine's colour, d: dark metal
local SPECIAL: { (any, Color3, Color3) -> () } = {}
do
	local B, C, S = Enum.PartType.Block, Enum.PartType.Cylinder, Enum.PartType.Ball
	local neon, metal, glass, wood = Enum.Material.Neon, Enum.Material.Metal, Enum.Material.Glass, Enum.Material.WoodPlanks
	local up = CFrame.Angles(0, 0, math.pi / 2)
	local toward = CFrame.Angles(0, math.pi / 2, 0) -- a cylinder facing the viewer
	local function v(x: number, y: number, z: number): Vector3
		return Vector3.new(x, y, z)
	end
	local function at(x: number, y: number, z: number): CFrame
		return CFrame.new(x, y, z)
	end
	local white, gold, brown = Color3.fromRGB(245, 245, 250), Color3.fromRGB(255, 200, 70), Color3.fromRGB(126, 84, 56)
	local function tilt(x: number, y: number, z: number): CFrame
		return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
	end
	-- calls fn(cf, i) for n spots on a ring facing the viewer
	local function wheel(center: CFrame, radius: number, n: number, fn: (CFrame, number) -> ())
		for i = 0, n - 1 do
			fn(center * CFrame.Angles(0, 0, i / n * math.pi * 2) * CFrame.new(0, radius, 0), i)
		end
	end
	SPECIAL[1] = function(a, c) -- petal distillery: a pink flask with a flower on top
		a(S, v(5, 5, 5), at(0, 3.6, 0), c, glass).Transparency = 0.4
		a(S, v(3.6, 3.6, 3.6), at(0, 3.2, 0), c, neon, "Glow")
		a(C, v(3, 1.4, 1.4), at(0, 6.6, 0) * up, white, glass)
		wheel(at(0, 8.6, 0) * tilt(90, 0, 0), 1.3, 6, function(cf)
			a(S, v(1.5, 1.5, 1.5), cf, c)
		end)
		a(S, v(1.4, 1.4, 1.4), at(0, 8.8, 0), gold, neon)
	end
	SPECIAL[2] = function(a, c, d) -- fossil crusher: two jaws with teeth
		a(B, v(6, 1.6, 4.6), at(0, 1.8, 0), c)
		a(B, v(6, 1.8, 4.6), at(0, 6.4, 0.4) * tilt(-14, 0, 0), c)
		for i = -2, 2 do
			a(B, v(0.7, 1.4, 0.7), at(i * 1.2, 3, -1.8) * tilt(0, 45, 0), white)
			a(B, v(0.7, 1.4, 0.7), at(i * 1.2, 4.7, -1.9) * tilt(0, 45, 0), white)
		end
		a(B, v(1.2, 5, 1.2), at(0, 4, 2.4), d, metal)
		a(S, v(1.4, 1.4, 1.4), at(0, 3.9, 0), Color3.fromRGB(255, 150, 50), neon, "Glow")
	end
	SPECIAL[3] = function(a, c, d) -- cannon foundry
		a(B, v(5, 1.6, 4), at(0, 1.8, 0.6), brown, wood)
		a(C, v(7, 3, 3), at(0, 4.4, -0.4) * toward * tilt(0, 0, 18), d, metal)
		a(C, v(0.9, 3.7, 3.7), at(0, 5.4, -3.6) * toward * tilt(0, 0, 18), c, metal)
		a(C, v(0.5, 2.2, 2.2), at(0, 5.6, -4.05) * toward * tilt(0, 0, 18), Color3.fromRGB(255, 140, 50), neon, "Glow")
		for side = -1, 1, 2 do
			a(C, v(0.8, 3, 3), at(side * 2.9, 2.2, 0.8), c, metal)
		end
	end
	SPECIAL[4] = function(a, c) -- toy assembler: stacked building blocks
		local colors = { c, Color3.fromRGB(70, 160, 255), Color3.fromRGB(255, 210, 70), Color3.fromRGB(96, 214, 110) }
		for i, spot in { { -1.5, 2.2, 0, 3 }, { 1.6, 2.2, 0.3, 3 }, { 0, 5, 0.1, 2.8 }, { 0.3, 7.5, 0, 2.2 } } do
			a(B, v(spot[4], spot[4], spot[4]), at(spot[1], spot[2], spot[3]) * tilt(0, i * 17, 0), colors[i])
			a(C, v(0.5, 1.2, 1.2), at(spot[1], spot[2] + spot[4] / 2 + 0.2, spot[3]) * up, colors[i])
		end
		a(S, v(1.2, 1.2, 1.2), at(0.3, 9.4, 0), white, neon, "Glow")
	end
	SPECIAL[5] = function(a, c, d) -- clockwork loom: a big clock face with cogs
		a(B, v(5.6, 6.4, 2.4), at(0, 4.2, 0.6), brown, wood)
		a(C, v(0.6, 4.6, 4.6), at(0, 5, -0.8) * toward, white, nil, "Glow")
		a(B, v(0.3, 1.9, 0.3), at(0, 5.8, -1.2), d)
		a(B, v(1.5, 0.3, 0.3), at(0.7, 5, -1.2), d)
		for _, spot in { { -2.9, 7.6, 2.2 }, { 2.9, 2.6, 2.6 } } do
			a(C, v(0.6, spot[3], spot[3]), at(spot[1], spot[2], -0.7) * toward, c, metal)
			wheel(at(spot[1], spot[2], -0.7), spot[3] / 2, 6, function(cf)
				a(B, v(0.5, 0.7, 0.5), cf, c, metal)
			end)
		end
	end
	SPECIAL[6] = function(a, c) -- windmill
		a(C, v(6, 4.4, 4.4), at(0, 4, 0.6) * up, white)
		a(C, v(1, 5, 5), at(0, 7.4, 0.6) * up, c)
		a(S, v(3.6, 3.6, 3.6), at(0, 8, 0.6), c)
		wheel(at(0, 7, -2.2), 2.3, 4, function(cf)
			a(B, v(1.2, 4.2, 0.25), cf, c:Lerp(white, 0.4), wood)
		end)
		a(S, v(1.1, 1.1, 1.1), at(0, 7, -2.4), gold, neon, "Glow")
	end
	SPECIAL[7] = function(a, c) -- ticket machine: a striped booth
		for i = -2, 2 do
			a(B, v(1.1, 5, 4), at(i * 1.1, 3.4, 0.4), if i % 2 == 0 then c else white)
		end
		a(B, v(6.6, 1, 5), at(0, 6.4, 0.3), gold)
		a(B, v(3, 1.6, 0.4), at(0, 4.4, -1.7), Color3.fromRGB(255, 240, 150), neon, "Glow")
		a(B, v(1.6, 0.2, 3), at(0, 2.2, -2.6) * tilt(-20, 0, 0), white)
		a(S, v(1.6, 1.6, 1.6), at(0, 7.6, 0.3), c, neon)
	end
	SPECIAL[8] = function(a, c, d) -- jade polisher: a gem between two wheels
		for side = -1, 1, 2 do
			a(C, v(1.2, 4.6, 4.6), at(side * 2.5, 3.6, 0), d, metal)
			a(C, v(1.4, 2.2, 2.2), at(side * 2.5, 3.6, 0), gold, metal)
		end
		a(B, v(2.4, 2.4, 2.4), at(0, 3.8, 0) * tilt(45, 0, 45), c, neon, "Glow")
		a(B, v(6.4, 0.8, 1), at(0, 7, 0), c)
		a(B, v(0.8, 2, 0.8), at(0, 6, 0), c)
	end
	SPECIAL[9] = function(a, c, d) -- oracle pool: a bowl on pillars with a floating eye
		a(C, v(1.4, 6, 6), at(0, 2.6, 0) * up, white)
		a(C, v(0.3, 5.2, 5.2), at(0, 3.4, 0) * up, c, neon, "Glow")
		for i = 0, 3 do
			local turn = CFrame.Angles(0, i * math.pi / 2 + 0.78, 0)
			a(C, v(4.4, 0.8, 0.8), turn * at(3, 3.4, 0) * up, white)
		end
		a(S, v(2.4, 2.4, 2.4), at(0, 6.4, 0), white)
		a(S, v(1.2, 1.2, 1.2), at(0, 6.4, -0.8), c, neon)
		a(S, v(0.6, 0.6, 0.6), at(0, 6.4, -1.3), d)
	end
	SPECIAL[10] = function(a, c, d) -- dragonfire kiln: a brick dome shaped like a dragon's mouth
		a(S, v(6, 6, 6), at(0, 3.4, 0.6), c)
		a(C, v(1, 3.4, 3.4), at(0, 3, -2.2) * toward, Color3.fromRGB(255, 170, 50), neon, "Glow")
		for side = -1, 1, 2 do
			a(B, v(0.7, 2.6, 0.7), at(side * 1.6, 7.2, 0.6) * tilt(20, 0, side * -20), white)
			a(S, v(1, 1, 1), at(side * 1.5, 5.2, -1.7), gold, neon)
			a(B, v(0.6, 1.2, 0.6), at(side * 1, 4.4, -2.8) * tilt(0, 45, 0), white)
		end
		a(C, v(2.4, 1.6, 1.6), at(0, 7, 2) * up, d, metal)
	end
	SPECIAL[11] = function(a, c, d) -- moon drill
		for i = 0, 2 do
			local turn = CFrame.Angles(0, i * math.pi * 2 / 3, 0)
			a(B, v(0.7, 6.4, 0.7), turn * at(2.4, 3.8, 0) * tilt(0, 0, 18), d, metal)
		end
		a(C, v(3, 2.6, 2.6), at(0, 6.6, 0) * up, c, metal)
		for i = 0, 3 do
			a(C, v(0.9, 2 - i * 0.45, 2 - i * 0.45), at(0, 4.7 - i * 0.9, 0) * up, if i % 2 == 0 then gold else c, metal)
		end
		a(S, v(1.6, 1.6, 1.6), at(0, 8.8, 0), Color3.fromRGB(120, 220, 255), neon, "Glow")
	end
	SPECIAL[12] = function(a, c, d) -- scrap colossus: a robot bust eating scrap
		a(B, v(5, 3.4, 3.4), at(0, 2.8, 0.4), c, metal)
		a(B, v(3.8, 2.8, 3), at(0, 6.2, 0.2), c:Lerp(white, 0.15), metal)
		for side = -1, 1, 2 do
			a(C, v(0.5, 1, 1), at(side * 0.9, 6.6, -1.4) * toward, Color3.fromRGB(255, 210, 70), neon, if side == 1 then "Glow" else nil)
			a(C, v(3.6, 1.3, 1.3), at(side * 3.2, 2.8, -0.4) * up, d, metal)
		end
		a(B, v(2.4, 0.5, 0.4), at(0, 5.3, -1.4), d, metal)
		a(C, v(1.6, 0.3, 0.3), at(0, 8.2, 0.2) * up, d, metal)
	end
	SPECIAL[13] = function(a, c, d) -- echo organ: rising pipes over keys
		for i = -3, 3 do
			local height = 7.4 - math.abs(i) * 1.1
			a(C, v(height, 0.8, 0.8), at(i * 0.85, height / 2 + 1, 1) * up, gold, metal)
		end
		a(B, v(6.2, 2, 2.2), at(0, 2, -0.6), c)
		a(B, v(5.6, 0.3, 1.2), at(0, 3.1, -1.1), white, neon, "Glow")
		for i = -2, 2 do
			a(B, v(0.4, 0.35, 0.7), at(i * 1.05, 3.3, -0.9), d)
		end
	end
	SPECIAL[14] = function(a, c) -- paper folder: a giant folded crane
		local red = Color3.fromRGB(255, 120, 110)
		a(B, v(2.6, 2.6, 2.6), at(0, 4, 0.4) * tilt(45, 0, 45), c)
		for side = -1, 1, 2 do
			a(B, v(4.4, 0.25, 2.6), at(side * 2.5, 5.8, 0.4) * tilt(0, 0, side * 38), c)
			a(B, v(3, 0.28, 1.4), at(side * 2.7, 6.1, 0.4) * tilt(0, 0, side * 38), red)
		end
		a(B, v(0.5, 4, 0.9), at(0, 6, -1.8) * tilt(28, 0, 0), c)
		a(B, v(0.5, 0.8, 1.7), at(0, 7.6, -3.2) * tilt(-20, 0, 0), red)
		a(B, v(0.5, 3.4, 0.9), at(0, 5.8, 2.6) * tilt(-40, 0, 0), c)
		a(S, v(1.2, 1.2, 1.2), at(0, 1.9, 0.4), red, neon, "Glow")
	end
	SPECIAL[15] = function(a, c) -- royal oven with a cake on top
		a(B, v(5.6, 4, 4.4), at(0, 3, 0.2), c)
		a(B, v(3.6, 2, 0.4), at(0, 2.8, -2.1), Color3.fromRGB(255, 160, 60), neon, "Glow")
		a(C, v(1.6, 4.4, 4.4), at(0, 5.8, 0.2) * up, Color3.fromRGB(255, 190, 210))
		a(C, v(1.4, 3, 3), at(0, 7.2, 0.2) * up, white)
		a(S, v(1.3, 1.3, 1.3), at(0, 8.4, 0.2), Color3.fromRGB(255, 60, 80))
		wheel(at(0, 6.6, 0.2) * tilt(90, 0, 0), 2, 6, function(cf)
			a(S, v(0.8, 0.8, 0.8), cf, white)
		end)
	end
	SPECIAL[16] = function(a, c, d) -- rune anvil with a hovering hammer
		a(B, v(3, 2, 2.4), at(0, 2, 0), d, metal)
		a(B, v(6, 1.4, 2.8), at(0, 3.7, 0), d, metal)
		a(B, v(1.6, 0.3, 1.6), at(0, 4.5, 0), c, neon, "Glow")
		a(B, v(3.4, 2, 2), at(0.6, 7.4, 0) * tilt(0, 0, 22), Color3.fromRGB(170, 176, 196), metal)
		a(B, v(0.6, 3.4, 0.6), at(-0.5, 9.4, 0) * tilt(0, 0, 22), brown, wood)
		for side = -1, 1, 2 do
			a(B, v(0.8, 3.4, 0.8), at(side * 3, 2.6, 2.6), Color3.fromRGB(130, 136, 156), Enum.Material.Slate)
			a(B, v(0.3, 1.4, 0.2), at(side * 3, 3, 2.15), c, neon)
		end
	end
	SPECIAL[17] = function(a, c, d) -- void pump: a black hole in a frame
		a(S, v(3.6, 3.6, 3.6), at(0, 5, 0), Color3.fromRGB(14, 8, 26))
		wheel(at(0, 5, 0) * tilt(70, 0, 20), 3, 14, function(cf)
			a(B, v(1.5, 0.4, 0.4), cf, c, neon, "Glow")
		end)
		for side = -1, 1, 2 do
			a(B, v(0.8, 5.6, 1.2), at(side * 3.2, 3.8, 1.6) * tilt(0, 0, side * 10), d, metal)
		end
		a(C, v(1.8, 2.4, 2.4), at(0, 1.8, 0) * up, d, metal)
	end
	SPECIAL[18] = function(a, c) -- hourglass turbine
		for _, y in { 1.6, 8 } do
			a(C, v(0.8, 5, 5), at(0, y, 0) * up, brown, wood)
		end
		a(S, v(3.6, 3.6, 3.6), at(0, 3.4, 0), white, glass).Transparency = 0.5
		a(S, v(3.6, 3.6, 3.6), at(0, 6.2, 0), white, glass).Transparency = 0.5
		a(S, v(2.8, 2.8, 2.8), at(0, 3, 0), c, neon, "Glow")
		a(S, v(1.8, 1.8, 1.8), at(0, 6, 0), c, neon)
		for i = 0, 3 do
			a(C, v(6, 0.5, 0.5), CFrame.Angles(0, i * math.pi / 2 + 0.78, 0) * at(2.1, 4.8, 0) * up, gold, metal)
		end
	end
	SPECIAL[19] = function(a, c) -- halo generator: a winged orb under a halo
		a(C, v(2, 3.4, 3.4), at(0, 1.8, 0) * up, white)
		a(S, v(3.2, 3.2, 3.2), at(0, 4.6, 0), c, neon, "Glow")
		wheel(at(0, 7.8, 0) * tilt(82, 0, 0), 2, 12, function(cf)
			a(B, v(1.1, 0.4, 0.4), cf, gold, neon)
		end)
		for side = -1, 1, 2 do
			for i = 0, 2 do
				a(B, v(3 - i * 0.6, 0.8, 0.3), at(side * (2.9 - i * 0.2), 5.9 - i * 0.9, 0.6) * tilt(0, 0, side * (32 - i * 18)), white)
			end
		end
	end
	SPECIAL[20] = function(a, c, d) -- genesis core: a tiny universe in three rings
		a(S, v(2.6, 2.6, 2.6), at(0, 5.4, 0), white, neon, "Glow")
		local rings = { { 2.6, c, tilt(70, 0, 0) }, { 3.3, Color3.fromRGB(255, 140, 220), tilt(20, 60, 0) }, { 4, gold, tilt(-30, -40, 0) } }
		for _, ring in rings :: { any } do
			wheel(at(0, 5.4, 0) * ring[3], ring[1], 12, function(cf, i)
				a(B, v(ring[1] * 0.54, 0.25, 0.25), cf, ring[2], neon)
				if i == 0 then
					a(S, v(0.9, 0.9, 0.9), cf, ring[2])
				end
			end)
		end
		a(C, v(1.6, 4.6, 4.6), at(0, 1.6, 0) * up, d, metal)
	end
end

-- What the player sees close by is the sculpted model of that name: tools/map/machines.luau draws it, and
-- src/client/Controllers/Scenery.luau puts it in the place of the simple parts.
function MachineModel.known(model: Model, look: string, origin: CFrame): Model
	model.PrimaryPart = nil
	for _, part in model:GetChildren() do
		part.Name = "Simple"
	end
	local core = Instance.new("Part") -- carries the pivot, the name and the prompt
	core.Name = "Core"
	core.Size = Vector3.new(1, 1, 1)
	core.CFrame = origin
	core.Transparency = 1
	core.Anchored = true
	core.CanCollide = false
	core.CanTouch = false
	core.CanQuery = false
	core.Parent = model
	model.PrimaryPart = core
	model:SetAttribute("Look", look)
	model:SetAttribute("Scale", 1)
	return model
end

-- The floor of deck 2 or 3. It appears with the first machine on it.
function MachineModel.deck(number: number, origin: CFrame): Model
	local model = Instance.new("Model")
	model.Name = `Deck{number}`
	local color = Config.Machines[(number - 1) * Config.Foundry.DECK + 1].color
	local function block(size: Vector3, cf: CFrame, partColor: Color3, material: Enum.Material)
		local p = Instance.new("Part")
		p.Size = size
		p.CFrame = origin * CFrame.new(0, 0, (number - 1) * DECK_GAP) * cf
		p.Color = partColor
		p.Material = material
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Anchored = true
		p.Parent = model
	end
	local size = Config.PLOT_SIZE
	block(Vector3.new(size, 2, size), CFrame.new(0, -0.5, 0), Color3.fromRGB(92, 98, 128), Enum.Material.SmoothPlastic)
	block(Vector3.new(size - 6, 0.2, size - 6), CFrame.new(0, 0.55, 0), color:Lerp(Color3.fromRGB(70, 74, 100), 0.72), Enum.Material.DiamondPlate)
	block(Vector3.new(14, 1.6, 6), CFrame.new(0, -0.4, -size / 2 - 2), Color3.fromRGB(120, 126, 156), Enum.Material.SmoothPlastic)
	for side = -1, 1, 2 do
		block(Vector3.new(1.2, 1, size), CFrame.new(side * (size / 2 - 0.6), 0.9, 0), color, Enum.Material.Neon)
	end
	block(Vector3.new(size, 1, 1.2), CFrame.new(0, 0.9, size / 2 - 0.6), color, Enum.Material.Neon)
	for x = -1, 1, 2 do -- it stands in the sea, like the plot itself
		for z = -1, 1, 2 do
			block(Vector3.new(5, 34, 5), CFrame.new(x * size * 0.36, -18.4, z * size * 0.36), Color3.fromRGB(112, 108, 134), Enum.Material.Slate)
			block(Vector3.new(7, 1.6, 7), CFrame.new(x * size * 0.36, -2.2, z * size * 0.36), Color3.fromRGB(150, 146, 172), Enum.Material.Slate)
		end
	end
	return model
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
	if index > 10 then
		SPECIAL[index - 10](add, def.color, dark)
	elseif kind == 0 then -- press / gravity-style column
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
	if index > 5 and index <= 10 then -- advanced machines get side coils
		for _, side in { -1, 1 } do
			add(C, v(4.6, 1.1, 1.1), CFrame.new(side * 3, 3.2, 2.8) * up, def.color, neon, "Glow")
		end
	end
	return MachineModel.known(model, `machine/{index}`, origin)
end

return MachineModel
