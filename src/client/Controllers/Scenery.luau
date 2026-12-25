-- Swaps the simple things of the map (trees, rocks, houses, lamps …) for their sculpted models, on this player's screen only.
-- Every one of them is a Model with a Look; its simple parts are named "Simple" and stay where they are: they carry the
-- collisions and are what is seen from far away, or when Roblox doesn't allow meshes made by scripts.
-- What looks largest from here goes first, until the budget of triangles for this device is used up.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LookInfo = require(ReplicatedStorage.Shared.LookInfo)
local Meshes = require(script.Parent.Meshes)
local State = require(script.Parent.State)

local Scenery = { shown = 0, triangles = 0 }
local BUDGET = { low = 110000, touch = 320000, full = 850000 }
local FAR = 620 -- nothing is swapped beyond this
local SMALLEST = 0.012 -- what is smaller than this on the screen stays simple
local KEEP = 1.3 -- what is swapped already counts as larger, so that things don't jump back and forth
local AHEAD = 8 -- models on their way at the same time
local STEP = 0.5 -- seconds between two looks around
local QUICK = 0.0015 -- seconds per frame for swapping

local props = {} -- { model, key, scale, position, reach, triangles, simple, made }
local queue = {} -- what still has to be swapped, both ways
local collected = false
Scenery.props = props

local function add(model)
	local key = model:IsA("Model") and model:GetAttribute("Look")
	local info = key and LookInfo[key]
	if info then
		local scale = model:GetAttribute("Scale") or 1
		table.insert(props, { model = model, key = key, scale = scale, position = model:GetPivot().Position, reach = info.reach * scale, triangles = info.triangles })
	end
end

function Scenery.collect(map)
	if collected then
		return
	end
	collected = true
	for _, model in map:GetDescendants() do
		add(model)
	end
end

-- The machines on the players' plots come and go: every player has a folder for them, see Systems/Foundry.
local function plots(folder)
	if not string.match(folder.Name, "^Foundry_") then
		return
	end
	local function machine(model)
		if model:IsA("Model") and model:WaitForChild("Core", 10) and model.Parent then -- its last part
			add(model)
		end
	end
	folder.ChildAdded:Connect(machine)
	for _, model in folder:GetChildren() do
		task.spawn(machine, model)
	end
end

local function simple(prop)
	local list = {}
	for _, part in prop.model:GetChildren() do
		if part.Name == "Simple" and part:IsA("BasePart") then
			table.insert(list, part)
		end
	end
	return list
end

local function swap(prop, wanted)
	if wanted == (prop.made ~= nil) then
		return
	end
	if not wanted then
		for _, part in prop.made do
			part:Destroy()
		end
		prop.made = nil
		for _, part in prop.simple do
			part.LocalTransparencyModifier = 0
		end
		Scenery.shown -= 1
		return
	end
	local copy = Meshes.make(prop.key)
	if not copy then
		return
	end
	-- the pivot is read again, for some things turn
	local cf, scale = prop.model:GetPivot(), prop.scale
	prop.made, prop.simple = {}, simple(prop)
	for _, part in copy:GetChildren() do
		if part:IsA("BasePart") then
			local at = part.CFrame
			part.Size *= scale
			part.CFrame = cf * (at + at.Position * (scale - 1))
			part.Parent = prop.model
			table.insert(prop.made, part)
		end
	end
	copy:Destroy()
	for _, part in prop.simple do
		part.LocalTransparencyModifier = 1
	end
	Scenery.shown += 1
end

local function budget()
	if State.profile.settings.lowDetail then
		return BUDGET.low
	end
	return if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then BUDGET.touch else BUDGET.full
end

-- Decides what should be sculpted from here and asks for the models that are missing.
local function look(eye)
	local list = {}
	for i = #props, 1, -1 do
		local prop = props[i]
		if not prop.model.Parent then -- a machine that is gone
			Scenery.shown -= if prop.made then 1 else 0
			props[i] = props[#props]
			props[#props] = nil
			continue
		end
		local far = (prop.position - eye).Magnitude
		local size = prop.reach / math.max(far - prop.reach, 6)
		if far < FAR + prop.reach and size > SMALLEST then
			prop.size = size * (if prop.made then KEEP else 1)
			table.insert(list, prop)
		elseif prop.made then
			prop.wanted = false
			table.insert(queue, prop)
		end
	end
	table.sort(list, function(a, b)
		return a.size > b.size
	end)
	local left, asked = budget(), {}
	local waiting = 0
	Scenery.triangles = 0
	for _, prop in list do
		left -= prop.triangles
		local wanted = left > 0
		if wanted then
			Scenery.triangles += prop.triangles
		end
		if wanted ~= (prop.made ~= nil) then
			prop.wanted = wanted
			table.insert(queue, prop)
			if wanted and not asked[prop.key] and waiting < AHEAD and not Meshes.ready(prop.key) and not Meshes.failed(prop.key) then
				asked[prop.key] = true
				waiting += 1
			end
		end
	end
	Scenery.waiting = waiting
	for key in asked do
		Meshes.want(key, nil, 3)
	end
end

function Scenery.start()
	Scenery.collect(workspace:WaitForChild("Map"))
	workspace.ChildAdded:Connect(plots)
	for _, folder in workspace:GetChildren() do
		task.spawn(plots, folder)
	end
	local since, last = STEP, 0
	RunService.Heartbeat:Connect(function(dt)
		if not Meshes.works then
			return
		end
		since += dt
		if since >= STEP then
			since = 0
			table.clear(queue)
			look(workspace.CurrentCamera.CFrame.Position)
			last = 0
		end
		local ends = os.clock() + QUICK
		while last < #queue and os.clock() < ends do
			last += 1
			local prop = queue[last]
			swap(prop, prop.wanted)
		end
	end)
end

return Scenery
