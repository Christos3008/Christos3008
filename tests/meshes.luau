-- The sculpted models: unpacking, building, memory, limbs, and the plain drawings when meshes aren't allowed.
-- Run with: lune run tests/meshes
local Harness = require("./harness")
local H = Harness
local passed, failed = 0, 0
local function check(name, ok, detail)
	if ok then
		passed += 1
	else
		failed += 1
		print(`FAIL {name}{if detail ~= nil then `  ({detail})` else ""}`)
	end
end

H.maxTiles = 4
local game_ = H.build("StarfallIsles.rbxl")
H.meshes = true
H.startServer()
H.advance(2)
local function clientModule(name, player)
	return H.module(name, player)
end
local anna = H.join("Anna", 501)
H.advance(6)
local Meshes = clientModule("Meshes", anna)
check("meshes work here", Meshes.works == true)

local function parts(model)
	local mesh, plain, outline = 0, 0, 0
	for _, part in model:GetDescendants() do
		if part.ClassName == "MeshPart" then
			mesh += 1
			outline += if part.Name == "Outline" then 1 else 0
		elseif part:IsA("BasePart") then
			plain += 1
		end
	end
	return mesh, plain, outline
end

-- pets that follow ------------------------------------------------------------------
local Data = H.module("Data")
local Pets = H.module("Pets")
local PetService = H.module("PetService")
local winged, walker = nil, nil
do
	local PetModel = clientModule("PetModel", anna)
	for id in Pets.Defs do
		local model = PetModel.draw(id)
		for _, part in model:GetChildren() do
			local limb = part:GetAttribute("Limb")
			if limb and string.find(limb, "WingR") and (not winged or id < winged) then
				winged = id
			elseif limb and string.find(limb, "LegFR") and (not walker or id < walker) then
				walker = id
			end
		end
	end
end
check("some pets have wings and some have legs", winged ~= nil and walker ~= nil)
local profile = Data.get(anna)
local team = {}
H.call(function()
	for _, pet in { { id = winged }, { id = walker }, { id = "Sprinkle Donut", s = "Big" }, { id = "Monarch Queen", v = "Rainbow" }, { id = "Monarch Queen", v = "Golden" } } do
		PetService.give(anna, profile, pet)
		table.insert(team, `["{pet.id}","{pet.v or ""}","","{pet.s or ""}"]`)
	end
	anna:SetAttribute("Team", `[{table.concat(team, ",")}]`)
end)
H.camera.CFrame = H.roblox.CFrame.new(0, 20, 50) -- in town, far from any monster
anna.Character:FindFirstChild("HumanoidRootPart").CFrame = H.roblox.CFrame.new(0, 3, 40)
H.advance(10, 30)
local folder = H.service("Workspace"):FindFirstChild("ClientPets")
local models = folder:GetChildren()
check("the team follows", #models == 5, #models)
local allMesh = true
for _, model in models do
	local mesh, plain, outline = parts(model)
	allMesh = allMesh and mesh > 2 and plain == 0 and outline > 0 and model.PrimaryPart ~= nil
end
check("every pet that follows is a real model with an outline", allMesh)

local function find(id)
	for _, model in folder:GetChildren() do
		if model.Name == `pet/{id}` then
			return model
		end
	end
	return nil
end
local function limbTilt(id, limb, step)
	local model = find(id)
	local least, most = math.huge, -math.huge
	for _ = 1, 30 do
		if step then
			step()
		end
		H.advance(0.05, 60)
		local body = model.PrimaryPart.CFrame
		for _, part in model:GetChildren() do
			local name = part:GetAttribute("Limb")
			if name and string.find(name, limb) then
				local up = body:VectorToObjectSpace(part.CFrame.UpVector)
				local tilt = if limb == "LegFR" then up.Z else up.X
				least, most = math.min(least, tilt), math.max(most, tilt)
			end
		end
	end
	return most - least
end
if winged and find(winged) then
	check("wings flap", limbTilt(winged, "WingR") > 0.15)
end
if walker and find(walker) then
	local before = limbTilt(walker, "LegFR")
	check("legs stand still when nobody walks", before < 0.05, before)
	local root = anna.Character:FindFirstChild("HumanoidRootPart")
	local function step()
		root.CFrame += H.roblox.Vector3.new(0, 0, 0.8)
	end
	limbTilt(walker, "LegFR", step)
	local tilt = limbTilt(walker, "LegFR", step)
	check("legs trot on the way", tilt > 0.3, tilt)
end

-- finishes ----------------------------------------------------------------------------
do
	local rainbow, golden = nil, nil
	for _, model in folder:GetChildren() do
		if model.Name == "pet/Monarch Queen" then
			for _, part in model:GetChildren() do
				if part.Name == "Body" and part.ClassName == "MeshPart" then
					if part.Color == H.roblox.Color3.new(1, 1, 1) then
						rainbow = part
					else
						golden = part
					end
				end
			end
		end
	end
	check("a rainbow pet has its colours in the model", rainbow ~= nil)
	if golden then
		check("a golden pet is golden", golden.Color.R > golden.Color.B and golden.Reflectance > 0.1)
	end
end

-- monsters ----------------------------------------------------------------------------
H.camera.CFrame = H.roblox.CFrame.new(0, 20, 270)
anna.Character:FindFirstChild("HumanoidRootPart").CFrame = H.roblox.CFrame.new(0, 3, 262)
H.advance(8, 30)
local monsters = H.service("Workspace"):FindFirstChild("MonsterModels")
local near, real = 0, 0
for _, model in monsters:GetChildren() do
	if model.ClassName == "Model" then
		near += 1
		local mesh, plain = parts(model)
		real += if mesh > 2 and plain == 0 then 1 else 0
	end
end
check("monsters nearby are real models", near > 5 and real == near, `{real} of {near}`)

-- menus -------------------------------------------------------------------------------
H.callAs(anna, function()
	clientModule("Kit", anna).panels.Pets.open()
end)
H.advance(6, 30)
local cards, sculpted = 0, 0
for _, view in anna:FindFirstChild("PlayerGui"):GetDescendants() do
	if view.ClassName == "ViewportFrame" and view.Name == "Pet" then
		cards += 1
		local mesh, plain = parts(view)
		sculpted += if mesh > 2 and plain == 0 then 1 else 0
	end
end
check("pet cards show the models", cards >= 5 and sculpted == cards, `{sculpted} of {cards}`)
check("finished meshes give their memory back", H.meshCount == 0, H.meshCount)
check("few are open at the same time", H.meshMost <= 12, H.meshMost)

-- the server only hands out what exists, and not again and again ------------------------
do
	local before = H.sent.Model
	H.fire(anna, "Want", "pet/Monarch Queen")
	H.fire(anna, "Want", { 5, {}, "nothing", "Meshes", string.rep("x", 500) })
	H.fire(anna, "Want")
	H.advance(1)
	check("strange requests are ignored", H.sent.Model == before, H.sent.Model - before)
	for _ = 1, 9 do
		H.fire(anna, "Want", { "pet/Monarch Queen" })
		H.advance(0.5)
	end
	check("the same model is sent three times at most", H.sent.Model - before <= 3, H.sent.Model - before)
end

-- a device with hardly any memory for meshes -------------------------------------------
H.bakes, H.meshRoom = false, H.meshCount + 40
local ben = H.join("Ben", 502)
H.advance(12, 20)
do
	local module = clientModule("Meshes", ben)
	check("a full device stops asking", module.works == false)
	local seen = 0
	for _, model in H.service("Workspace"):GetChildren() do
		if model.Name == "MonsterModels" then
			seen += #model:GetChildren()
		end
	end
	check("and still shows monsters", seen > 5)
end
H.leave(ben)
H.bakes, H.meshRoom = true, math.huge

-- a game that isn't allowed to make meshes -----------------------------------------------
H.leave(anna)
H.advance(1)
H.meshes = false
H.meshCount = 0
local sentBefore = H.sent.Model
local owner = H.join("Owner", 1)
H.advance(8, 20)
do
	check("without permission nothing is asked for", H.sent.Model == sentBefore)
	check("and the plain drawings show", clientModule("Meshes", owner).works == false)
	local text = ""
	for _, label in owner:FindFirstChild("PlayerGui"):GetDescendants() do
		if label.ClassName == "TextLabel" and string.find(label.Text, "Allow Mesh") then
			text = label.Text
		end
	end
	check("the owner is told how to switch them on", text ~= "")
end

for _, message in H.errors do
	failed += 1
	print("run:", message)
end
print(`{passed} passed, {failed} failed (meshes)`)
if failed > 0 then
	require("@lune/process").exit(1)
end
