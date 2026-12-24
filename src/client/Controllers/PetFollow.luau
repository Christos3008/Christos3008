-- Draws every player's equipped pets. The server never moves pets; each client animates them locally.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local PetModel = require(ReplicatedStorage.Shared.PetModel)
local MonsterFx = require(script.Parent.MonsterFx)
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
		pet.model:Destroy()
	end
	teams[player] = nil
end

local function rebuild(player)
	clearTeam(player)
	local raw = player:GetAttribute("Team")
	if not raw or (player ~= localPlayer and not State.profile.settings.otherPets) then
		return
	end
	local team = {}
	for index, entry in HttpService:JSONDecode(raw) do
		local model = PetModel.build(entry[1], if entry[2] ~= "" then entry[2] else nil, if entry[3] ~= "" then entry[3] else nil)
		local root = model.PrimaryPart
		local size = PetModel.scale(if entry[4] ~= "" then entry[4] else nil)
		local lift = 0 -- bigger pets still stand on the ground
		if size ~= 1 then
			lift = (size - 1) * (1 + root.Position.Y)
			model:ScaleTo(size)
		end
		local parts, offsets = {}, {}
		for _, part in model:GetChildren() do
			if part:IsA("BasePart") then
				table.insert(parts, part)
			end
		end
		if player ~= localPlayer or State.profile.settings.lowDetail then -- keep only the biggest parts and the eyes, to stay fast
			local function weight(part)
				return if part.Name == "Eye" then math.huge else part.Size.Magnitude
			end
			table.sort(parts, function(x, y)
				return weight(x) > weight(y)
			end)
			for i = #parts, FEW_PARTS + 1, -1 do
				if parts[i] ~= root then
					parts[i]:Destroy()
					table.remove(parts, i)
				end
			end
		end
		for i, part in parts do
			offsets[i] = root.CFrame:ToObjectSpace(part.CFrame)
		end
		model.Parent = folder
		team[index] = { model = model, parts = parts, offsets = offsets, lift = lift, size = size, position = nil, facing = Vector3.zAxis, phase = index * 1.7 }
	end
	teams[player] = team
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
						goal = monster.position + Vector3.new(math.cos(angle) * (radius - lunge), 1, math.sin(angle) * (radius - lunge))
						look = monster.position
						bounce = lunge * 0.8
					else
						local row = (index - 1) // 3
						local column = (index - 1) % 3 - (math.min(3, count - row * 3) - 1) / 2
						goal = (root.CFrame * CFrame.new(column * 4, -2, 5 + row * 4.4)).Position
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
					local hop = if moving then math.abs(math.sin(clock * 11 + pet.phase)) * 0.9 else math.sin(clock * 2.5 + pet.phase) * 0.12 + 0.12
					local at = position + Vector3.new(0, hop + bounce + pet.lift, 0)
					local facing = if pet.facing.Magnitude > 0.05 then pet.facing else Vector3.zAxis
					local frame = CFrame.lookAt(at, at + facing) * CFrame.Angles(if moving then math.sin(clock * 11 + pet.phase) * 0.14 else 0, 0, 0)
					for i, part in pet.parts do
						table.insert(allParts, part)
						table.insert(allFrames, frame * pet.offsets[i])
					end
				end
			end
		end
		if #allParts > 0 then
			workspace:BulkMoveTo(allParts, allFrames, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end)
end

return PetFollow
