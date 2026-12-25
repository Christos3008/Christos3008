--!strict
-- The expedition boats: one per dock, each in its own colours. Drawn small with Sculpt and scaled up. The bow points to
-- -Z and the water line is at y = 0. A boat that comes home carries a chest.
local Config = require(script.Parent.Config)
local Sculpt = require(script.Parent.Sculpt)
local v, rgb = Vector3.new, Color3.fromRGB
local METAL, WOOD, FABRIC = Enum.Material.Metal, Enum.Material.WoodPlanks, Enum.Material.Fabric

local BoatModel = {}
local SCALE = 3.1
-- sail, stripe, hull, trim
local COLORS = {
	{ rgb(255, 250, 240), rgb(255, 92, 92), rgb(168, 104, 66), rgb(236, 74, 82) },
	{ rgb(255, 250, 240), rgb(70, 160, 255), rgb(122, 92, 74), rgb(48, 128, 226) },
	{ rgb(255, 250, 240), rgb(92, 206, 104), rgb(150, 112, 70), rgb(54, 168, 92) },
	{ rgb(74, 48, 150), rgb(255, 204, 82), rgb(84, 60, 128), rgb(255, 196, 64) },
}
BoatModel.COLORS = COLORS
-- where the crew stands, and the chest
BoatModel.CREW = { v(-0.42, 0.62, -1.15), v(0.42, 0.62, -1.3), v(0, 0.62, -0.45) }

function BoatModel.build(dock: number, cargo: boolean?): Model
	local model = Instance.new("Model")
	model.Name = `Boat{dock}`
	local k: any = Sculpt(model, COLORS[dock] or COLORS[1])
	local deck, brown = rgb(226, 178, 118), rgb(110, 74, 52)
	k.o(0, -0.1, 0.1, 2, 1.3, 5.6, k.c, 0, 0, 0, WOOD)
	k.o(0, 0.2, 0.1, 2.12, 0.5, 5.75, k.d)
	k.o(0, 0.42, 0.1, 1.9, 0.34, 5.3, deck, 0, 0, 0, WOOD)
	-- a rail that rises towards the bow and the stern
	k.ring(0, 0, 0.1, 1, 22, "flat", function(x: number, _: number, z: number)
		local px, pz = x * 1.02, 0.1 + (z - 0.1) * 2.76
		local lift = 0.66 + math.abs(pz - 0.1) ^ 2.4 * 0.035
		k.box(px, lift, pz, 0.12, 0.34, 0.12, brown)
		k.o(px, lift + 0.2, pz, 0.2, 0.16, 0.86, k.d, 0, math.deg(math.atan2(-(z - 0.1) * 1.02, x * 2.76)))
	end)
	k.chain(4, v(0, 0.3, -2.5), v(0, 0.7, -3), v(0, 1.35, -3.1), 0.42, 0.26, k.c)
	k.o(0, 1.5, -3.12, 0.44, 0.44, 0.44, k.gold, 0, 0, 0, METAL) -- the figurehead
	-- mast, sail and flag
	k.cyl(0, 2.7, 0.25, 0.17, 4.6, 0.17, brown)
	k.box(0, 4.35, 0.22, 2.5, 0.12, 0.12, brown)
	k.box(0, 1.85, 0.22, 2.1, 0.1, 0.1, brown)
	for i = 0, 4 do
		local wide = 2.3 - math.abs(i - 1) * 0.05
		k.o(0, 4.1 - i * 0.5, 0.02 - math.sin((i + 0.6) / 5 * math.pi) * 0.3, wide, 0.84, 0.32, if i % 2 == 0 then k.a else k.b, 0, 0, 0, FABRIC)
	end
	for i = 0, 4 do -- a star on it
		local t = math.rad(i * 72)
		k.o(math.sin(t) * 0.19, 3.1 + math.cos(t) * 0.19, -0.42, 0.2, 0.46, 0.12, k.gold, 0, 0, -i * 72)
	end
	k.cyl(0, 4.78, 0.25, 0.6, 0.3, 0.6, brown)
	k.box(0.42, 5.22, 0.25, 0.8, 0.42, 0.05, k.d, 0, 0, 0, FABRIC)
	k.o(0, 5.1, 0.25, 0.2, 0.2, 0.2, k.gold, 0, 0, 0, METAL)
	-- the cabin
	k.box(0, 0.95, 1.6, 1.15, 0.85, 1.05, k.white)
	k.box(0, 1.42, 1.6, 1.35, 0.14, 1.25, k.d)
	k.oo(0.35, 1, 1.06, 0.26, 0.26, 0.06, rgb(255, 230, 140), 0, 0, 0, k.neon)
	k.box(0, 0.86, 1.06, 0.3, 0.62, 0.06, brown)
	k.cyl(0.72, 1.2, 2.3, 0.1, 1.3, 0.1, brown)
	k.o(0.72, 1.95, 2.3, 0.3, 0.36, 0.3, rgb(255, 214, 110), 0, 0, 0, k.neon)
	k.cyl(-0.66, 0.76, 0.75, 0.42, 0.5, 0.42, brown, 0, 0, 0, WOOD)
	k.hoop(0.98, 0.42, -0.9, 0.2, 0.1, "front", rgb(255, 255, 255), nil, CFrame.Angles(0, math.pi / 2, 0), 9)
	if cargo then
		k.box(0, 0.86, -0.85, 1.05, 0.5, 0.72, rgb(178, 104, 58), 0, 0, 0, WOOD)
		k.o(0, 1.14, -0.85, 0.96, 0.4, 0.62, k.gold, 0, 0, 0, METAL)
		k.box(0, 1.36, -0.6, 1.05, 0.16, 0.66, rgb(178, 104, 58), -52, 0, 0, WOOD)
		for i = 0, 5 do
			local t = i / 6 * math.pi * 2
			k.o(
				math.cos(t) * 0.3,
				1.3 + (i % 2) * 0.12,
				-0.9 + math.sin(t) * 0.16,
				0.22,
				0.22,
				0.22,
				if i % 3 == 0 then rgb(110, 224, 255) elseif i % 3 == 1 then rgb(255, 120, 190) else k.gold,
				0,
				0,
				0,
				k.neon
			)
		end
		k.boxes(0.36, 0.86, -0.85, 0.1, 0.56, 0.76, k.gold, 0, 0, 0, METAL)
	end
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			part.Size *= SCALE
			part.CFrame = part.CFrame + part.CFrame.Position * (SCALE - 1)
		end
	end
	return model
end
BoatModel.SCALE = SCALE

-- The way out to sea: along the pier, around its end and through the channel.
local OUT = { v(-75, 0, 191.5), v(-87, 0, 202), v(-101, 0, 215), v(-109, 0, 222), v(-117, 0, 228.5), v(-126, 0, 234), v(-137, 0, 238), v(-152, 0, 240), v(-215, 0, 236), v(-300, 0, 230) }
local START = {
	{ v(-19, 0, 160), v(-15.5, 0, 170), v(-19, 0, 178), v(-32, 0, 181), v(-47, 0, 181.5), v(-62, 0, 184.5) },
	{ v(-56.5, 0, 157.5), v(-61.5, 0, 163.5), v(-65.5, 0, 170), v(-68, 0, 178), v(-70.5, 0, 186) }, -- behind the fourth boat
	{ v(-26, 0, 179), v(-36, 0, 181), v(-48, 0, 181.5), v(-62, 0, 184.5) },
	{ v(-61, 0, 178), v(-66, 0, 185) },
}
function BoatModel.path(dock: number): { Vector3 }
	local list = { Config.dockCFrame(dock).Position }
	for _, part in { START[dock], OUT } do
		for _, at in part do
			table.insert(list, at)
		end
	end
	return list
end
return BoatModel
