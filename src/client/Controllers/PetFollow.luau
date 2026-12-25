-- Draws every player's equipped pets. The server never moves pets; each client animates them locally.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local PetModel = require(ReplicatedStorage.Shared.PetModel)
local Meshes = require(script.Parent.Meshes)
local MonsterFx = require(script.Parent.MonsterFx)
local Rig = require(script.Parent.Rig)
local State = require(script.Parent.State)

local PetFollow = {}
local localPlayer = Players.LocalPlayer
local folder
local teams = {} -- [player] = { pet }
local connections = {}
local VIEW_DISTANCE = 160
local FEW_PARTS = 34

local function clearTeam(player)
	for _, pet in teams[player] or {} do
		pet.rig.model:Destroy()
	end
	teams[player] = nil
end

-- entry: { id, finish, mutation, size } as in the player's "Team" attribute
local function dress(player, entry)
	local variant = if entry[2] ~= "" then entry[2] else nil
	local model = PetModel.build(entry[1], variant, if entry[3] ~= "" then entry[3] else nil)
	local root = model.PrimaryPart
	local low = State.profile.settings.lowDetail
	if root:IsA("MeshPart") then
		for _, part in model:GetChildren() do
			if low and part.Name == "Outline" then
				part:Destroy()
			end
		end
	elseif player ~= localPlayer or low then -- keep only the biggest parts and the eyes, to stay fast
		local parts = {}
		for _, part in model:GetChildren() do
			if part:IsA("BasePart") and part ~= root then
				table.insert(parts, part)
			end
		end
		local function weight(part)
			return if part.Name == "Eye" then math.huge else part.Size.Magnitude
		end
		table.sort(parts, function(x, y)
			return weight(x) > weight(y)
		end)
		for i = FEW_PARTS, #parts do
			parts[i]:Destroy()
		end
	end
	local rig = Rig.new(model, PetModel.scale(if entry[4] ~= "" then entry[4] else nil))
	model.Parent = folder
	return rig
end

local function rebuild(player)
	clearTeam(player)
	local raw = player:GetAttribute("Team")
	if not raw or (player ~= localPlayer and not State.profile.settings.otherPets) then
		return
	end
	local team = {}
	teams[player] = team
	for index, entry in HttpService:JSONDecode(raw) do
		local pet = { rig = dress(player, entry), size = PetModel.scale(if entry[4] ~= "" then entry[4] else nil), position = nil, facing = Vector3.zAxis, phase = index * 1.7 }
		team[index] = pet
		local function better() -- the sculpted model has arrived
			if teams[player] == team then
				pet.rig.model:Destroy()
				pet.rig = dress(player, entry)
			end
		end
		local importance, paint = if player == localPlayer then 1 else 2, Meshes.paint(entry[2])
		Meshes.when(Meshes.pet(entry[1]), nil, importance, better)
		if paint then
			Meshes.when(Meshes.pet(entry[1]), paint, importance, better)
		end
	end
end

local function watch(player)
	connections[player] = player:GetAttributeChangedSignal("Team"):Connect(function()
		rebuild(player)
	end)
	rebuild(player)
end

function PetFollow.start()
	folder = Instance.new("Folder")
	folder.Name = "ClientPets"
	folder.Parent = workspace
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(function(player)
		clearTeam(player)
		if connections[player] then
			connections[player]:Disconnect()
			connections[player] = nil
		end
	end)
	local showOthers, low = State.profile.settings.otherPets, State.profile.settings.lowDetail
	State.watch({ "settings" }, function()
		local settings = State.profile.settings
		if settings.otherPets ~= showOthers or settings.lowDetail ~= low then
			showOthers, low = settings.otherPets, settings.lowDetail
			for _, player in Players:GetPlayers() do
				rebuild(player)
			end
		end
	end)

	local allParts, allFrames = {}, {}
	RunService.Heartbeat:Connect(function(dt)
		table.clear(allParts)
		table.clear(allFrames)
		local clock = os.clock()
		local eye = workspace.CurrentCamera.CFrame.Position
		local follow = 1 - math.exp(-9 * dt)
		for player, team in teams do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root and (root.Position - eye).Magnitude < VIEW_DISTANCE then
				local targetId = player:GetAttribute("Target")
				local monster = targetId and MonsterFx.find(targetId)
				local count = #team
				for index, pet in team do
					local goal, look, bounce
					if monster then
						local angle = index / count * math.pi * 2 + 0.6
						local radius = monster.radius + 1.2 + pet.size
						local lunge = math.max(0, math.sin(clock * 9 + pet.phase)) * 1.3
						goal = monster.position + Vector3.new(math.cos(angle) * (radius - lunge), 0, math.sin(angle) * (radius - lunge))
						look = monster.position
						bounce = lunge * 0.8
					else
						local row = (index - 1) // 3
						local column = (index - 1) % 3 - (math.min(3, count - row * 3) - 1) / 2
						goal = (root.CFrame * CFrame.new(column * 4, -3, 5 + row * 4.4)).Position
						look = nil
						bounce = 0
					end
					local from = pet.position
					if not from or (from - goal).Magnitude > 120 then
						from = goal
					end
					local position = from:Lerp(goal, follow)
					local step = position - from
					pet.position = position
					local direction = if look then look - position else step
					direction = Vector3.new(direction.X, 0, direction.Z)
					if direction.Magnitude > 0.04 then
						pet.facing = pet.facing:Lerp(direction.Unit, math.min(1, follow * 1.5))
					end
					local moving = step.Magnitude / math.max(dt, 0.001) > 2
					local facing = if pet.facing.Magnitude > 0.05 then pet.facing else Vector3.zAxis
					local rig = pet.rig
					local hop, lean, flat = 0, 0, 0
					if rig.wings and not rig.legs then -- flies: floats up and down with every beat of its wings
						hop = 0.75 + math.sin(clock * 2.1 + pet.phase) * 0.16 - math.sin(rig.flap) * 0.1
						lean = -0.16 * rig.gait
					elseif rig.legs then -- trots
						hop = math.abs(math.sin(rig.step)) * 0.28 * rig.gait
						lean = math.sin(rig.step * 2) * 0.05 * rig.gait
					else -- hops, landing with a squash
						local beat = clock * 11 + pet.phase
						local up = math.abs(math.sin(beat))
						hop = up * 0.95 * rig.gait
						lean = math.sin(beat) * 0.1 * rig.gait
						flat = (if up < 0.35 then (0.35 - up) * 0.55 else -0.07) * rig.gait + math.sin(clock * 2.6 + pet.phase) * 0.022
					end
					if player == localPlayer and not low then
						Rig.squash(rig, flat)
					end
					local at = position + Vector3.new(0, (hop + bounce) * pet.size, 0)
					Rig.pose(rig, CFrame.lookAt(at, at + facing) * CFrame.Angles(lean, 0, 0), dt, if moving or monster then 1 else 0, allParts, allFrames)
				end
			end
		end
		if #allParts > 0 then
			workspace:BulkMoveTo(allParts, allFrames, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end)
end

return PetFollow
