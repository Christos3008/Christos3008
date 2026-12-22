--!strict
-- The twelve eggs, one per island. Each has its own pattern and something growing out of it.
local EggModel = {}
local M = Enum.Material
local rgb = Color3.fromRGB
local WHITE, GOLD = rgb(255, 255, 255), rgb(255, 204, 70)

-- shell, pattern, accent
local COLORS = {
	{ rgb(150, 220, 120), rgb(240, 255, 214), rgb(255, 130, 176) },
	{ rgb(255, 170, 150), rgb(255, 238, 214), rgb(80, 205, 222) },
	{ rgb(240, 178, 84), rgb(46, 92, 150), rgb(64, 212, 190) },
	{ rgb(150, 212, 250), rgb(246, 251, 255), rgb(90, 150, 240) },
	{ rgb(70, 52, 58), rgb(255, 104, 34), rgb(255, 208, 70) },
	{ rgb(214, 226, 190), rgb(126, 82, 190), rgb(170, 255, 90) },
	{ rgb(150, 104, 230), rgb(255, 150, 240), rgb(130, 236, 255) },
	{ rgb(255, 178, 214), rgb(255, 250, 244), rgb(236, 60, 96) },
	{ rgb(82, 104, 168), rgb(226, 236, 250), rgb(255, 226, 74) },
	{ rgb(255, 140, 44), rgb(255, 226, 90), rgb(52, 38, 78) },
	{ rgb(36, 32, 66), rgb(0, 236, 255), rgb(255, 62, 164) },
	{ rgb(46, 48, 116), rgb(255, 232, 140), rgb(190, 150, 255) },
}

-- An egg about `size` studs tall (plus its topper), centred on `base`.
function EggModel.build(egg: number, base: CFrame, size: number): Model
	local shell, mark, accent = COLORS[egg][1], COLORS[egg][2], COLORS[egg][3]
	local model = Instance.new("Model")
	model.Name = "Egg"
	local function add(shape: string, x: number, y: number, z: number, cf: CFrame, color: Color3, material: Enum.Material?): Part
		local part = Instance.new("Part")
		part.Size = Vector3.new(x, y, z) * size
		part.CFrame = base * CFrame.new(cf.Position * size) * cf.Rotation
		part.Color = color
		part.Material = material or M.SmoothPlastic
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
	-- a point on the shell, facing outwards; angle 0 is the front
	local function at(y: number, angle: number, out: number?): CFrame
		local slope = if y > 0 then 0.35 else -0.15
		return CFrame.new(0, y, 0) * CFrame.Angles(0, math.rad(angle), 0) * CFrame.new(0, 0, -radius(y) - (out or 0)) * CFrame.Angles(slope, 0, 0)
	end
	local function ring(y: number, count: number, build: (CFrame, number) -> (), turn: number?, out: number?)
		for i = 0, count - 1 do
			build(at(y, i / count * 360 + (turn or 0), out), i)
		end
	end
	local function band(y: number, height: number, color: Color3, material: Enum.Material?)
		add("Round", radius(y) * 2.07, height, radius(y) * 2.07, CFrame.new(0, y, 0), color, material)
	end
	local function roll(degrees: number): CFrame
		return CFrame.Angles(0, 0, math.rad(degrees))
	end
	-- leans something outwards from the top of the egg
	local function top(angle: number, lean: number, up: number, base2: number?): CFrame
		return CFrame.new(0, base2 or 0.42, 0) * CFrame.Angles(0, math.rad(angle), 0) * CFrame.Angles(math.rad(-lean), 0, 0) * CFrame.new(0, up, 0)
	end

	if egg == 1 then -- meadow: spots, leaves and a flower
		for row, y in { -0.26, -0.02, 0.22 } do
			ring(y, 7 - row, function(cf, i)
				local s = 0.13 + (i + row) % 3 * 0.035
				add("Round", s, s, 0.05, cf, if (i + row) % 3 == 0 then accent else mark)
			end, row * 25)
		end
		for i = 0, 4 do
			add("Round", 0.15, 0.3, 0.05, top(i * 72, 62, 0.14), rgb(74, 172, 84))
			add("Round", 0.15, 0.17, 0.06, top(i * 72 + 36, 72, 0.1, 0.56), accent)
		end
		add("Round", 0.14, 0.1, 0.14, CFrame.new(0, 0.59, 0), GOLD)
	elseif egg == 2 then -- cove: waves, a starfish, coral
		band(-0.16, 0.2, accent)
		ring(-0.07, 9, function(cf)
			add("Round", 0.16, 0.12, 0.06, cf, WHITE)
		end)
		for i = 0, 4 do
			add("Round", 0.1, 0.2, 0.08, at(0.15, 0, 0.02) * roll(i * 72) * CFrame.new(0, 0.08, 0), rgb(255, 196, 70))
		end
		for i = 0, 4 do
			add("Round", 0.08, 0.3, 0.08, top(i * 72, 34, 0.12), rgb(255, 104, 130))
			add("Round", 0.12, 0.12, 0.12, top(i * 72, 34, 0.27), rgb(255, 150, 160))
		end
		add("Round", 0.17, 0.17, 0.17, CFrame.new(0, 0.6, 0), WHITE, M.Neon)
	elseif egg == 3 then -- dunes: a pharaoh's egg
		for i, y in { -0.28, -0.12, 0.26 } do
			band(y, 0.09, if i == 2 then accent else mark)
		end
		ring(0.07, 8, function(cf, i)
			add("Block", 0.12, 0.12, 0.05, cf * roll(45), if i % 2 == 0 then mark else accent, M.Neon)
		end)
		for i = 0, 3 do -- a small stepped pyramid
			add("Block", 0.42 - i * 0.1, 0.075, 0.42 - i * 0.1, CFrame.new(0, 0.46 + i * 0.075, 0), GOLD)
		end
		add("Block", 0.1, 0.1, 0.1, CFrame.new(0, 0.79, 0) * CFrame.Angles(0.6, 0.6, 0), accent, M.Neon)
		add("Round", 0.3, 0.13, 0.05, at(0.07, 0, 0.03), WHITE)
		add("Round", 0.12, 0.12, 0.05, at(0.07, 0, 0.05), rgb(30, 30, 50))
	elseif egg == 4 then -- frost: a snow cap, icicles, snowflakes
		add("Round", 0.66, 0.42, 0.66, CFrame.new(0, 0.34, 0), mark)
		ring(0.22, 9, function(cf, i)
			add("Round", 0.2, 0.18 + i % 3 * 0.07, 0.12, cf * CFrame.new(0, -0.03, 0), mark)
		end)
		for i = 0, 3 do
			for bar = 0, 2 do
				add("Block", 0.2, 0.03, 0.03, at(-0.13, i * 90) * roll(bar * 60), WHITE, M.Neon)
			end
		end
		for i = 0, 4 do
			local cf = top(i * 72, if i == 0 then 0 else 28, 0.12, 0.45)
			add("Block", 0.09, 0.32 - i * 0.03, 0.09, cf * CFrame.Angles(0, 0.8, 0), rgb(120, 220, 255), M.Neon)
		end
	elseif egg == 5 then -- caldera: glowing cracks, horns, fire
		for i = 0, 5 do
			for step = 0, 3 do
				add("Block", 0.045, 0.17, 0.05, at(-0.28 + step * 0.15, i * 60 + step % 2 * 9) * roll(if step % 2 == 0 then 28 else -28), mark, M.Neon)
			end
		end
		for _, side in { -1, 1 } do
			for step = 0, 3 do
				add("Round", 0.15 - step * 0.03, 0.17, 0.15 - step * 0.03, CFrame.new(side * (0.24 + step * 0.055), 0.4 + step * 0.1, 0) * roll(side * (-40 + step * 16)), rgb(40, 32, 40))
			end
		end
		for i = 0, 4 do
			add("Round", 0.15, 0.36 - i % 2 * 0.1, 0.15, top(i * 72, 18, 0.12), if i % 2 == 0 then mark else accent, M.Neon)
		end
	elseif egg == 6 then -- mire: wearing a mushroom cap
		add("Round", 0.96, 0.46, 0.96, CFrame.new(0, 0.38, 0), mark)
		add("Round", 0.84, 0.1, 0.84, CFrame.new(0, 0.26, 0), accent, M.Neon)
		for i = 0, 6 do
			local t = math.rad(i * 51)
			local r = if i == 6 then 0 else 0.29
			add("Round", 0.15, 0.08, 0.15, CFrame.new(math.cos(t) * r, if i == 6 then 0.6 else 0.53, math.sin(t) * r) * CFrame.Angles(math.sin(t) * 0.6, 0, -math.cos(t) * 0.6), accent, M.Neon)
		end
		for i = 0, 4 do
			add("Round", 0.07, 0.2, 0.07, at(-0.28, i * 72, 0.05), rgb(236, 230, 210))
			add("Round", 0.19, 0.1, 0.19, at(-0.18, i * 72, 0.03), if i % 2 == 0 then accent else mark, M.Neon)
		end
		for _, side in { -1, 1 } do
			add("Round", 0.09, 0.13, 0.05, at(0.04, side * 18), rgb(40, 30, 60))
		end
	elseif egg == 7 then -- hollow: crystals breaking through the shell
		ring(-0.02, 9, function(cf, i)
			add("Block", 0.13, 0.13, 0.06, cf * CFrame.new(0, if i % 2 == 0 then 0.09 else -0.09, 0) * roll(45), if i % 2 == 0 then mark else accent, M.Neon)
		end)
		for i = 0, 6 do
			add("Block", 0.13, 0.44 - i % 3 * 0.1, 0.13, top(i * 60, if i == 6 then 0 else 38, 0.12) * CFrame.Angles(0, 0.7, 0), ({ mark, accent, WHITE })[i % 3 + 1], M.Neon)
		end
		for i = 0, 6 do
			add("Block", 0.13, 0.36, 0.13, CFrame.new(0, -0.42, 0) * CFrame.Angles(0, i * 0.9, 0) * CFrame.Angles(-0.9, 0, 0) * CFrame.new(0, 0.38, 0), if i % 2 == 0 then accent else mark, M.Neon)
		end
	elseif egg == 8 then -- summit: whipped cream, sprinkles, a cherry
		for i = 0, 3 do
			local s = 0.74 - i * 0.17
			add("Round", s, 0.24, s, CFrame.new(0, 0.27 + i * 0.12, 0), mark)
		end
		ring(0.19, 9, function(cf)
			add("Round", 0.21, 0.19, 0.17, cf, mark)
		end)
		add("Round", 0.21, 0.21, 0.21, CFrame.new(0, 0.79, 0), accent)
		add("Block", 0.025, 0.17, 0.025, CFrame.new(0.03, 0.93, 0) * roll(-18), rgb(90, 160, 80))
		local sprinkles = { accent, rgb(255, 214, 70), rgb(90, 200, 255), rgb(120, 220, 130) }
		for row, y in { -0.3, -0.16, -0.02 } do
			ring(y, 8, function(cf, i)
				add("Round", 0.05, 0.14, 0.05, cf * roll(i * 67 + row * 40), sprinkles[(i + row) % 4 + 1])
			end, row * 20)
		end
	elseif egg == 9 then -- spire: clouds and lightning
		for i = 0, 8 do
			local t = math.rad(i * 40)
			add("Round", 0.32, 0.25, 0.32, CFrame.new(math.cos(t) * 0.34, -0.34 + i % 2 * 0.05, math.sin(t) * 0.34), mark)
		end
		for i = 0, 5 do
			local t = math.rad(i * 60)
			add("Round", 0.34, 0.27, 0.34, CFrame.new(math.cos(t) * 0.19, 0.46 + i % 2 * 0.05, math.sin(t) * 0.19), if i % 2 == 0 then mark else rgb(170, 186, 216))
		end
		add("Round", 0.4, 0.32, 0.4, CFrame.new(0, 0.58, 0), mark)
		for i = 0, 3 do
			add("Block", 0.07, 0.2, 0.05, at(0.17, i * 90) * roll(-24), accent, M.Neon)
			add("Block", 0.16, 0.05, 0.05, at(0.06, i * 90) * roll(18), accent, M.Neon)
			add("Block", 0.06, 0.2, 0.05, at(-0.05, i * 90, 0.01) * roll(-24), accent, M.Neon)
		end
	elseif egg == 10 then -- hollow: a grinning pumpkin in a witch's hat
		for i = 0, 7 do
			local t = math.rad(i * 45 + 22)
			add("Round", 0.32, 0.72, 0.32, CFrame.new(math.cos(t) * 0.25, -0.05, math.sin(t) * 0.25), if i % 2 == 0 then shell else shell:Lerp(rgb(150, 60, 20), 0.25))
		end
		for _, side in { -1, 1 } do
			add("Block", 0.13, 0.13, 0.08, at(0.08, side * 24, 0.03) * roll(45), mark, M.Neon)
			add("Block", 0.13, 0.08, 0.08, at(-0.12, side * 30, 0.03) * roll(side * -28), mark, M.Neon)
		end
		add("Block", 0.3, 0.08, 0.08, at(-0.16, 0, 0.03), mark, M.Neon)
		add("Round", 1, 0.09, 1, CFrame.new(0, 0.32, 0), accent)
		for i = 0, 4 do
			local s = 0.56 - i * 0.11
			add("Round", s, 0.27, s, CFrame.new(i * i * 0.012, 0.39 + i * 0.14, 0) * roll(-i * 6), accent)
		end
		add("Round", 0.6, 0.12, 0.6, CFrame.new(0, 0.4, 0), rgb(150, 90, 230))
		add("Block", 0.15, 0.13, 0.05, CFrame.new(0, 0.4, -0.3), GOLD, M.Metal)
	elseif egg == 11 then -- city: a grid of light and a visor
		for i, y in { -0.3, -0.1, 0.32 } do
			band(y, 0.035, if i == 2 then accent else mark, M.Neon)
		end
		for i = 0, 7 do
			for step = 0, 2 do
				if step < 2 or i % 2 == 1 then
					add("Block", 0.03, 0.16, 0.03, at(-0.24 + step * 0.17, i * 45 + 22), if i % 2 == 0 then mark else accent, M.Neon)
				end
			end
		end
		add("Block", 0.5, 0.17, 0.12, at(0.17, 0, -0.02), rgb(16, 14, 34))
		add("Block", 0.42, 0.06, 0.13, at(0.17, 0, -0.01), mark, M.Neon)
		for _, side in { -1, 1 } do
			add("Round", 0.1, 0.24, 0.24, CFrame.new(side * 0.35, 0.15, 0), accent)
			add("Block", 0.03, 0.32, 0.03, CFrame.new(side * 0.42, 0.4, 0) * roll(side * -10), rgb(120, 116, 160))
			add("Round", 0.09, 0.09, 0.09, CFrame.new(side * 0.45, 0.58, 0), if side == 1 then mark else accent, M.Neon)
		end
		add("Block", 0.1, 0.24, 0.36, CFrame.new(0, 0.52, 0), mark, M.Neon)
	else -- reach: stars, and a ring like a planet's
		for i = 0, 21 do
			local s = 0.04 + i % 3 * 0.022
			add("Round", s, s, 0.04, at(-0.34 + (i * 7 % 22) / 22 * 0.7, i * 137), if i % 4 == 0 then accent else mark, M.Neon)
		end
		for i = 0, 27 do
			local t = math.rad(i / 28 * 360)
			add(
				"Block",
				0.15,
				0.03,
				0.12,
				CFrame.Angles(0.28, 0, 0.2) * CFrame.new(math.cos(t) * 0.58, 0, math.sin(t) * 0.58) * CFrame.Angles(0, math.pi / 2 - t, 0),
				if i % 2 == 0 then GOLD else accent,
				M.Neon
			)
		end
		for i = 0, 4 do
			add("Round", 0.13, 0.27, 0.11, CFrame.new(0, 0.62, 0) * roll(i * 72) * CFrame.new(0, 0.1, 0), mark, M.Neon)
		end
	end
	return model
end
return EggModel
