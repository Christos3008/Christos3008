-- Generates assets/Map.rbxm: `lune run tools/bake-map`. The result can also be edited by hand in Studio.
-- The pieces live in tools/map: kit (building blocks), scenery (trees to temples), isles and hub.
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Kit = require("./map/kit")
local Isles = require("./map/isles")
local Hub = require("./map/hub")
local Machines = require("./map/machines")
local Ships = require("./map/ships")
local Arena = require("./map/arena")
local Vector3, CFrame, Color3, Enum = roblox.Vector3, roblox.CFrame, roblox.Color3, roblox.Enum
local M = Enum.Material
local Config, Landscape = Kit.Config, Kit.Landscape

-- Only for editing in Studio: flat shapes where the real terrain appears when the game runs.
local preview = Kit.group("GroundPreview", Kit.map)
for _, island in Landscape.Islands do
	local zone = Config.Zones[island.theme]
	local reach = island.reach
	local color = if island.zone == 0 and island.world == 1 then Color3.fromRGB(98, 186, 78) else zone.color
	for shape, def in { { 1.04, -1, Color3.fromRGB(246, 222, 164) }, { 0.94, 0, color } } do
		Kit.part(
			preview,
			"Round",
			Vector3.new(reach.X * 2 * def[1], 3, reach.Y * 2 * def[1]),
			CFrame.new(island.center + Vector3.new(0, def[2] - 1.5, 0)),
			def[3],
			if shape == 2 then zone.material else M.Sand,
			{ Name = "Ground" }
		)
	end
end
for world = 1, #Config.Worlds do
	Kit.part(preview, "Block", Vector3.new(1600, 1, 2000), CFrame.new((world - 1) * Config.WORLD_GAP, -4.6, 300), Color3.fromRGB(52, 148, 196), nil, { Name = "Sea" })
	Kit.part(preview, "Block", Vector3.new(1600, 1, 2000), CFrame.new((world - 1) * Config.WORLD_GAP, -4.6, 2300), Color3.fromRGB(52, 148, 196), nil, { Name = "Sea" })
end

Hub.build(Kit.map)
Isles.build(Kit.map)
Arena.build(Kit.map)
for dock, colors in Kit.load("BoatModel").COLORS do -- the ships of the expeditions, see src/client/Controllers/Docks.luau
	for _, cargo in { false, true } do
		Kit.named(`ship/{dock}{if cargo then "/chest" else ""}`, function(g)
			Ships.explorer(g, colors, cargo)
		end)
	end
end
Machines.build()

fs.writeDir("assets")
local out = process.args[1] -- where the drawings for tools/sculpt go
local recipes, count = Kit.recipes()
if out then
	fs.writeFile(out, recipes)
end
fs.writeFile("assets/Map.rbxm", roblox.serializeModel({ Kit.map }))
local parts, groups = 0, {}
for _, child in Kit.map:GetChildren() do
	local count = 0
	for _, item in child:GetDescendants() do
		if item:IsA("BasePart") then
			count += 1
		end
	end
	parts += count
	table.insert(groups, `{child.Name} {count}`)
end
print(`Baked map: {#Kit.map:GetDescendants()} instances, {parts} parts, {count} looks ({table.concat(groups, ", ")})`)
