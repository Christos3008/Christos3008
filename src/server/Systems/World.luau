--!strict
-- Island unlocking, teleports, spawning and void rescue.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Net = require(script.Parent.Net)
local PetService = require(script.Parent.PetService)
local Quests = require(script.Parent.Quests)

local World = {}
World.plotOf = function(_player: Player): number? -- replaced by Foundry
	return nil
end

function World.teleport(player: Player, position: Vector3, lookAt: Vector3?)
	local character = player.Character
	if character and character.PrimaryPart then
		local target = position + Vector3.new(0, 4, 0)
		local look = lookAt or (position + Vector3.zAxis)
		character:PivotTo(CFrame.lookAt(target, Vector3.new(look.X, target.Y, look.Z)))
		character.PrimaryPart.AssemblyLinearVelocity = Vector3.zero
	end
end

function World.goto(player: Player, destination: unknown)
	local profile = Data.get(player)
	if not profile then
		return
	end
	if destination == "hub" then
		World.teleport(player, Config.SPAWN_POS)
	elseif destination == "meteor" then
		World.teleport(player, Config.METEOR_POS + Vector3.new(0, 1, 34), Config.METEOR_POS)
	elseif destination == "foundry" then
		local plot = World.plotOf(player)
		if plot then
			local cf = Config.plotCFrame(plot)
			World.teleport(player, (cf * CFrame.new(0, 1, -Config.PLOT_SIZE / 2 + 7)).Position, cf.Position)
		end
	else
		local zone = Net.int(destination, 1, #Config.Zones)
		if zone and zone <= profile.zone then
			World.teleport(player, Config.zoneCenter(zone) + Vector3.new(0, 1, -Config.ZONE_RADIUS + 14))
		end
	end
end

local function onCharacter(player: Player, character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if humanoid and Data.get(player) then
		Economy.refresh(player)
	end
end

function World.init()
	Net.on("Teleport", World.goto)
	Net.on("UnlockZone", function(player)
		local profile = Data.get(player)
		local nextZone = profile and Config.Zones[profile.zone + 1]
		if not nextZone or not Economy.spend(player, "coins", nextZone.cost) then
			return
		end
		profile.zone += 1
		profile.bestZone = math.max(profile.bestZone, profile.zone)
		Data.mark(player, "zone", "bestZone")
		PetService.growPaid(player, profile)
		Quests.track(player, "zone", 0)
		Net.notify(player, `🏝️ {nextZone.name} unlocked!`, "epic")
	end)
	local function added(player: Player)
		player.CharacterAdded:Connect(function(character)
			onCharacter(player, character)
		end)
		if player.Character then
			task.spawn(onCharacter, player, player.Character)
		end
	end
	Players.PlayerAdded:Connect(added)
	for _, player in Players:GetPlayers() do
		added(player)
	end
end

function World.start()
	while true do
		task.wait(0.5)
		for _, player in Players:GetPlayers() do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") and root.Position.Y < -45 then
				-- Fell off: put them back on the nearest island they were above.
				local index = math.floor((root.Position.Z - 170) / 240) + 1
				local profile = Data.get(player)
				if profile and index >= 1 and math.abs(root.Position.X) < 150 then
					World.goto(player, math.clamp(index, 1, profile.zone))
				else
					World.teleport(player, Config.SPAWN_POS)
				end
			end
		end
	end
end

return World
