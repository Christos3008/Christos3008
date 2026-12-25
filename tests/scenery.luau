-- The sculpted scenery: near things are swapped for their models, far ones stay simple, within a budget.
-- Run with: lune run tests/scenery
local H = require("./harness")
local passed, failed = 0, 0
local function check(name, ok, detail)
	if ok then
		passed += 1
	else
		failed += 1
		print(`FAIL {name}{if detail ~= nil then `  ({detail})` else ""}`)
	end
end
local CFrame = H.roblox.CFrame

H.maxTiles = 4
H.build("StarfallIsles.rbxl")
H.meshes = true
H.startServer()
H.advance(2)

local anna = H.join("Anna", 501)
H.advance(2)
local Scenery = H.module("Scenery", anna)
local Meshes = H.module("Meshes", anna)
check("meshes work here", Meshes.works == true)
-- what is in the file
local LookInfo = H.module("LookInfo", anna)
local map = H.service("Workspace"):FindFirstChild("Map")
local store = H.service("ServerStorage"):FindFirstChild("Looks")
local looks, unknown, missing = 0, 0, 0
local known = {}
for _, holder in store:GetChildren() do
	known[holder.Name] = true
end
for _, model in map:GetDescendants() do
	local key = model.ClassName == "Model" and model:GetAttribute("Look")
	if key then
		looks += 1
		unknown += if LookInfo[key] then 0 else 1
		missing += if known[key] then 0 else 1
	end
end
check("the map is full of things with a sculpted look", looks > 4000, looks)
check("the game knows the size of every look", unknown == 0, unknown)
check("every look has its model", missing == 0, missing)

local root = anna.Character:FindFirstChild("HumanoidRootPart")
local function visit(at, seconds)
	root.CFrame = CFrame.new(at)
	H.camera.CFrame = CFrame.new(at + H.roblox.Vector3.new(0, 12, 20))
	H.advance(seconds, 30)
end
local function state(parent)
	local made, hidden, wrong = 0, 0, 0
	for _, model in parent:GetDescendants() do
		if model.ClassName == "Model" and model:GetAttribute("Look") then
			local mesh, simple, dark = 0, 0, 0
			for _, part in model:GetChildren() do
				if part.ClassName == "MeshPart" then
					mesh += 1
				elseif part.Name == "Simple" then
					simple += 1
					dark += if part.LocalTransparencyModifier == 1 then 1 else 0
				end
			end
			made += if mesh > 0 then 1 else 0
			hidden += if mesh == 0 and dark == 0 then 1 else 0
			wrong += if (mesh > 0 and dark ~= simple) or (mesh == 0 and dark > 0) then 1 else 0
		end
	end
	return made, hidden, wrong
end
visit(H.roblox.Vector3.new(0, 3, 40), 45)
local made, _, wrong = state(map.Hub)
check("the town is sculpted", made > 90, made)
check("and never shows both versions of a thing", wrong == 0, wrong)
check("within the budget", Scenery.triangles <= 850000, Scenery.triangles)

-- the fountain star and the windmill turn as a whole
local star = map.Hub:FindFirstChild("HubStar")
local before = star:FindFirstChildOfClass("MeshPart")
local was = before and before.CFrame
H.advance(1, 30)
check("the star over the fountain turns with its model", before ~= nil and (before.CFrame.LookVector - was.LookVector).Magnitude > 0.05)
check("the windmill has its model", map.Hub:FindFirstChild("Sails"):FindFirstChildOfClass("MeshPart") ~= nil)

-- a small budget on slow devices
local State = H.module("State", anna)
State.profile.settings.lowDetail = true
H.advance(3, 30)
check("low detail keeps far less", Scenery.triangles <= 110000 and Scenery.shown > 5, `{Scenery.triangles} in {Scenery.shown}`)
local _, _, wrongLow = state(map.Hub)
check("the rest is simple again", wrongLow == 0, wrongLow)
State.profile.settings.lowDetail = false

-- out on an island, the town goes back
local Config = H.shared("Config")
visit(Config.zoneCenter(3) + H.roblox.Vector3.new(0, 3, 0), 30)
local onIsland = state(map.Zones.Zone3)
local inTown, _, wrongTown = state(map.Hub)
check("the island is sculpted", onIsland > 25, onIsland)
check("the town far away is simple again", wrongTown == 0 and inTown < made / 2, inTown)

-- machines on a plot appear while the game runs, get their model and leave no trace
local Foundry, Data = H.module("Foundry"), H.module("Data")
local profile = Data.get(anna)
for index in Config.Machines do
	profile.machines[tostring(index)] = 1
end
Foundry.redraw(anna, profile)
local folder = H.service("Workspace"):FindFirstChild("Foundry_501")
local machines, spot = {}, Config.plotCFrame(anna:GetAttribute("Plot"))
for _, model in folder:GetChildren() do
	if model:GetAttribute("Look") then
		table.insert(machines, model)
	end
end
check("all machines stand on the plot", #machines == #Config.Machines, #machines)
visit(spot.Position + H.roblox.Vector3.new(0, 4, 40), 45)
local ready, both = 0, 0
for _, model in machines do
	local mesh = model:FindFirstChildOfClass("MeshPart") ~= nil
	ready += if mesh then 1 else 0
	for _, part in model:GetChildren() do
		if part.Name == "Simple" and (part.LocalTransparencyModifier == 1) ~= mesh then
			both += 1
		end
	end
end
check("the machines of a plot are sculpted", ready >= 28, ready)
check("and hide their simple parts", both == 0, both)
for index in Config.Machines do
	profile.machines[tostring(index)] = nil
end
Foundry.redraw(anna, profile)
H.advance(2, 30)
local ghosts = 0
for _, prop in Scenery.props do
	ghosts += if prop.model.Parent then 0 else 1
end
check("machines that are gone are forgotten", ghosts == 0 and #folder:GetChildren() == 0, `{ghosts}, {#folder:GetChildren()}`)

print(`{passed} passed, {failed} failed (scenery)`)
if failed > 0 then
	require("@lune/process").exit(1)
end
