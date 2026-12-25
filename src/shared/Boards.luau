--!strict
-- Hover boards: ride them over land and sea. Each one comes from one place: free, gems, pearls, the Robux store (product)
-- or a feat (feat, checked in Systems/Boards). Store boards are never faster than the ones you can earn.
export type Board = {
	id: string,
	name: string,
	speed: number, -- walk speed is multiplied by this
	glow: Color3, -- of the trail
	gems: number?,
	pearls: number?,
	product: string?,
	feat: string?,
	text: string,
}
local rgb, v, at, turn = Color3.fromRGB, Vector3.new, CFrame.new, CFrame.Angles
local M = Enum.Material

local List: { Board } = {
	{ id = "drift", name = "Driftwood", speed = 1.7, glow = rgb(255, 224, 160), text = "Everyone's first board" },
	{ id = "lily", name = "Lily Glider", speed = 1.76, glow = rgb(150, 255, 160), gems = 500, text = "Smells like a pond" },
	{ id = "comet", name = "Comet Deck", speed = 1.82, glow = rgb(120, 220, 255), gems = 2_000, text = "Wheels are so last year" },
	{ id = "cloud", name = "Cloud Nine", speed = 1.9, glow = rgb(255, 255, 255), gems = 6_000, text = "Soft, and a little damp" },
	{ id = "shell", name = "Pearl Shell", speed = 1.86, glow = rgb(255, 190, 220), pearls = 1_500, text = "Sold at the harbour" },
	{ id = "koi", name = "Golden Koi", speed = 1.96, glow = rgb(255, 200, 80), feat = "fish", text = "Catch 60 kinds of fish" },
	{ id = "moon", name = "Crescent", speed = 2.02, glow = rgb(255, 240, 150), feat = "stars", text = "Find 90 lost stars" },
	{ id = "rift", name = "Rift Blade", speed = 2.1, glow = rgb(190, 90, 255), feat = "raids", text = "Win 25 raids" },
	{ id = "tide", name = "Tidebreaker", speed = 2.12, glow = rgb(90, 230, 255), feat = "races", text = "Win 6 gold race medals" },
	{ id = "rocket", name = "Rocket Surfer", speed = 2, glow = rgb(255, 140, 60), product = "board1", text = "Goes whoosh" },
	{ id = "carpet", name = "Royal Carpet", speed = 2.05, glow = rgb(255, 80, 110), product = "board2", text = "Woven for kings" },
}
local ById: { [string]: Board } = {}
for _, board in List do
	ById[board.id] = board
end
local Boards = { List = List, ById = ById, HOVER = 1.3 }

type Add = (string, Vector3, CFrame, Color3, Enum.Material?, number?) -> BasePart
-- Boards point along -Z and are about 7 long. Their top is at y = 0.
local BUILD: { [string]: (Add) -> () } = {
	drift = function(add)
		local wood = { rgb(186, 132, 84), rgb(164, 112, 70), rgb(204, 152, 100) }
		for i, x in { -0.85, 0, 0.85 } do
			add("Block", v(0.8, 0.4, if i == 2 then 7.4 else 6.4), at(x, -0.2, if i == 2 then -0.2 else 0.1), wood[i], M.Wood)
			add("Cylinder", v(0.4, 0.8, 0.8), at(x, -0.2, if i == 2 then -3.9 else -3.1) * turn(0, 0, math.pi / 2), wood[i], M.Wood)
		end
		for _, z in { -2, 2 } do
			add("Block", v(2.8, 0.56, 0.4), at(0, -0.2, z), rgb(240, 226, 190), M.Fabric)
		end
		add("Block", v(0.16, 1.1, 1.2), at(0, -0.7, 3) * turn(-0.4, 0, 0), rgb(90, 190, 230))
	end,
	lily = function(add)
		add("Cylinder", v(0.34, 4.6, 4.6), at(0, -0.2, 0.4) * turn(0, 0, math.pi / 2), rgb(74, 190, 96))
		add("Cylinder", v(0.36, 3.6, 3.6), at(0, -0.17, 0.4) * turn(0, 0, math.pi / 2), rgb(112, 220, 122))
		add("Wedge", v(0.4, 1.6, 2), at(0, -0.2, -2.6) * turn(0, math.pi, math.pi / 2), rgb(74, 190, 96))
		for i = 0, 5 do
			local a = i / 6 * math.pi * 2
			add("Round", v(0.6, 0.35, 1.2), at(1.3, 0.2, 1.5) * turn(0, a, 0) * at(0, 0, 0.45) * turn(-0.5, 0, 0), rgb(255, 156, 206))
		end
		add("Round", v(0.6, 0.6, 0.6), at(1.3, 0.35, 1.5), rgb(255, 224, 90))
	end,
	comet = function(add)
		local dark, ice = rgb(40, 48, 92), rgb(110, 224, 255)
		add("Block", v(2.2, 0.4, 5.2), at(0, -0.2, 0), dark)
		for _, z in { -1, 1 } do
			add("Cylinder", v(0.4, 2.2, 2.2), at(0, -0.2, z * 2.6) * turn(0, 0, math.pi / 2), dark)
			add("Block", v(1.7, 0.3, 0.6), at(0, -0.55, z * 1.8), rgb(196, 206, 230), M.Metal)
			for _, x in { -1, 1 } do
				add("Ball", v(0.8, 0.8, 0.8), at(x * 0.95, -0.7, z * 1.8), ice, M.Neon)
			end
		end
		add("Block", v(2.4, 0.16, 4.8), at(0, -0.34, 0), ice, M.Neon)
		add("Block", v(0.5, 0.06, 5), at(0, 0.02, 0), rgb(255, 214, 90))
	end,
	cloud = function(add)
		local spots = { { 0, 0, 3, 2.6 }, { -0.9, 1.4, 2.4, 2 }, { 0.9, 1.2, 2.5, 2 }, { 0, -1.8, 2.6, 2.4 }, { -0.7, -0.6, 2.2, 2 }, { 0.8, -0.8, 2.4, 2 }, { 0, 2.6, 1.9, 1.9 }, { 0, -3, 1.6, 1.7 } }
		for i, s in spots do
			add("Round", v(s[3], 1.3, s[4]), at(s[1], -0.6, s[2]), if i % 3 == 0 then rgb(226, 238, 255) else rgb(255, 255, 255))
		end
	end,
	shell = function(add)
		for i = -3, 3 do
			local a = i * 0.26
			add("Round", v(0.95, 0.6, 5.4 - math.abs(i) * 0.4), at(0, -0.3, 2.2) * turn(0, a, 0) * at(0, 0, -2.4), if i % 2 == 0 then rgb(255, 196, 214) else rgb(255, 226, 232))
		end
		add("Round", v(1.8, 0.7, 1.2), at(0, -0.3, 2.4), rgb(255, 170, 196))
		add("Ball", v(0.9, 0.9, 0.9), at(0, 0.2, 2.5), rgb(250, 246, 255), M.Glass)
	end,
	koi = function(add)
		local gold, white = rgb(255, 184, 44), rgb(255, 246, 226)
		add("Round", v(2.5, 1.1, 5.4), at(0, -0.5, -0.4), gold)
		add("Round", v(2, 0.9, 1.8), at(0, -0.36, -2.3), white)
		add("Round", v(1.3, 0.4, 1.6), at(0.2, -0.05, 0.4), white)
		for _, x in { -1, 1 } do
			add("Ball", v(0.5, 0.5, 0.5), at(x * 0.75, -0.2, -2.6), rgb(30, 24, 48))
			add("Wedge", v(0.2, 1.2, 1.5), at(x * 1.6, -0.6, -0.4) * turn(0, if x > 0 then 0.5 else -0.5, x * 1.4), rgb(255, 140, 40))
			add("Wedge", v(0.24, 1.4, 1.9), at(x * 0.7, -0.4, 3) * turn(0, x * 0.5, x * 1.3), rgb(255, 140, 40))
		end
	end,
	moon = function(add)
		for i = -4, 4 do
			local a = i / 4 * 1.25
			add("Block", v(1.9 - math.abs(i) * 0.33, 0.4, 1.15), at(2.4, -0.2, 0) * turn(0, a, 0) * at(-3, 0, 0), rgb(255, 232, 130), if i % 2 == 0 then M.Neon else M.SmoothPlastic)
		end
		add("Ball", v(0.7, 0.7, 0.7), at(1, 0.1, -1.4), rgb(255, 255, 255), M.Neon)
		add("Ball", v(0.4, 0.4, 0.4), at(1.4, 0.4, 0.6), rgb(160, 220, 255), M.Neon)
	end,
	rift = function(add)
		local dark, hot = rgb(44, 26, 74), rgb(190, 80, 255)
		add("Block", v(1.6, 0.36, 4.6), at(0, -0.2, 0.4), dark)
		for _, x in { -1, 1 } do
			add("Wedge", v(0.36, 0.8, 2.4), at(x * 0.4, -0.2, -3.1) * turn(0, 0, x * math.pi / 2), dark)
			add("Wedge", v(0.36, 1.2, 2.6), at(x * 1.4, -0.2, 1.4) * turn(0, math.pi, x * math.pi / 2), rgb(66, 38, 110))
			add("Block", v(0.12, 0.4, 4.2), at(x * 0.82, -0.2, 0.2), hot, M.Neon)
		end
		add("Block", v(0.7, 0.44, 0.7), at(0, -0.2, 0.2) * turn(0, math.pi / 4, 0), hot, M.Neon)
	end,
	tide = function(add)
		local deep, foam = rgb(28, 120, 196), rgb(150, 244, 255)
		add("Round", v(2.3, 0.6, 7.6), at(0, -0.3, 0), deep)
		add("Round", v(1.7, 0.4, 6.4), at(0, -0.12, -0.2), rgb(244, 250, 255))
		for i = 0, 2 do
			add("Block", v(1.7 - i * 0.3, 0.14, 0.36), at(0, 0.02, -1.6 + i * 1.3) * turn(0, 0, 0), if i == 1 then rgb(255, 196, 70) else foam, M.Neon)
		end
		for _, x in { -1, 1 } do -- two curling waves at the nose
			for i = 0, 3 do
				add(
					"Round",
					v(0.7 - i * 0.12, 0.7 - i * 0.12, 1.5),
					at(x * (0.9 + i * 0.24), 0.1 + i * 0.26, -2.5 + i * 0.7) * turn(0.3, x * 0.3, 0),
					if i % 2 == 0 then foam else deep,
					if i % 2 == 0 then M.Neon else nil
				)
			end
			add("Wedge", v(0.2, 1.2, 1.4), at(x * 0.8, -0.8, 2.6) * turn(math.pi, 0, x * 0.2), rgb(255, 196, 70))
		end
	end,
	rocket = function(add)
		local red = rgb(240, 70, 70)
		add("Cylinder", v(5, 1.7, 1.7), at(0, -0.85, 0.2) * turn(0, math.pi / 2, 0), rgb(240, 244, 255))
		add("Round", v(1.7, 1.7, 2.8), at(0, -0.85, -2.4), red)
		add("Block", v(1.9, 0.24, 3.2), at(0, -0.1, 0.2), rgb(70, 84, 130))
		for _, x in { -1, 1 } do
			add("Wedge", v(0.24, 1.4, 1.8), at(x * 1.3, -1, 2.2) * turn(0, 0, x * 1.4), red)
		end
		add("Cylinder", v(0.7, 1.3, 1.3), at(0, -0.85, 2.9) * turn(0, math.pi / 2, 0), rgb(70, 74, 96), M.Metal)
		add("Round", v(0.9, 0.9, 2.2), at(0, -0.85, 3.9), rgb(255, 190, 60), M.Neon)
	end,
	carpet = function(add)
		for i = -3, 3 do
			local z = i * 0.98
			add("Block", v(3, 0.2, 1.02), at(0, -0.2 + math.sin(i * 1.3) * 0.16, z) * turn(math.cos(i * 1.3) * -0.16, 0, 0), rgb(196, 36, 66), M.Fabric)
			add("Block", v(2.2, 0.22, 0.4), at(0, -0.18 + math.sin(i * 1.3) * 0.16, z) * turn(math.cos(i * 1.3) * -0.16, 0, 0), rgb(255, 200, 70), M.Fabric)
		end
		for _, z in { -1, 1 } do
			for i = -2, 2 do
				add("Block", v(0.22, 0.14, 0.8), at(i * 0.6, -0.3, z * 3.75), rgb(255, 214, 100), M.Fabric)
			end
		end
	end,
}

function Boards.build(id: string): Model
	local model = Instance.new("Model")
	model.Name = "Board"
	local function add(shape: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, transparency: number?): BasePart
		local part: BasePart
		if shape == "Wedge" then
			part = Instance.new("WedgePart")
		else
			local block = Instance.new("Part")
			if shape == "Ball" then
				block.Shape = Enum.PartType.Ball
			elseif shape == "Cylinder" then
				block.Shape = Enum.PartType.Cylinder
			elseif shape == "Round" then
				local mesh = Instance.new("SpecialMesh")
				mesh.MeshType = Enum.MeshType.Sphere
				mesh.Parent = block
			end
			part = block
		end
		part.Size, part.CFrame, part.Color = size, cf, color
		part.Material = material or M.SmoothPlastic
		part.Transparency = transparency or 0
		part.Anchored = true
		part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		part.Parent = model
		return part
	end
	BUILD[id](add)
	return model
end

return Boards
