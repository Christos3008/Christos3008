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

World.leaving = function(_player: Player) end -- replaced by Raids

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
	World.leaving(player)
	if destination == "hub" then
		World.teleport(player, Config.SPAWN_POS)
	elseif destination == "world2" or destination == "world3" then
		local world = if destination == "world2" then 2 else 3
		if profile.zone >= (world - 1) * Config.PER_WORLD then
			World.teleport(player, Config.arrivalCenter(world) + Vector3.new(0, 1, -10))
		else
			Net.notify(player, `Unlock {Config.Zones[(world - 1) * Config.PER_WORLD].name} to open this portal.`, "bad")
		end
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
		PetService.growPaid(player, profile) -- also refreshes luck, which grows with every new island
		Quests.track(player, "zone", 0)
		Net.send(player, "Celebrate", "zone", nextZone.name, profile.zone)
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

-- Far out at sea, or under it: back onto the island they were at, or the start of that world.
local function rescue(player: Player, position: Vector3)
	local profile = Data.get(player)
	local world, zone = Config.locate(position)
	if profile and zone > 0 and zone <= profile.zone then
		World.goto(player, zone)
	elseif world > 1 then
		World.teleport(player, Config.arrivalCenter(world))
	else
		World.teleport(player, Config.SPAWN_POS)
	end
end
World.SEA_WIDTH, World.SEA_START, World.SEA_END = 700, -860, 3420 -- how far anyone can swim

-- Swimming around a gate gets you onto a locked island, but not for long.
local function turnBack(player: Player, zone: number)
	local profile = Data.get(player)
	if not profile then
		return
	end
	Net.notify(player, `🔒 {Config.Zones[zone].name} is locked. Unlock it at its gate.`, "bad")
	if zone == profile.zone + 1 then
		World.teleport(player, Config.zoneCenter(zone) - Vector3.new(0, 0, Config.ZONE_RADIUS + 14))
	else
		World.goto(player, profile.zone)
	end
end

function World.start()
	local wasInPortal: { [Player]: boolean } = {}
	local trespass: { [Player]: number } = {}
	Players.PlayerRemoving:Connect(function(player)
		wasInPortal[player] = nil
		trespass[player] = nil
	end)
	while true do
		task.wait(0.5)
		for _, player in Players:GetPlayers() do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") and Config.inRaid(root.Position) then
				if not player:GetAttribute("RaidHearts") then
					World.goto(player, "hub")
				end
			elseif root and root:IsA("BasePart") then
				local at = root.Position
				local world, zone = Config.locate(at)
				local off = math.abs(at.X - (world - 1) * Config.WORLD_GAP)
				if at.Y < -45 then
					rescue(player, at)
				elseif off > World.SEA_WIDTH or at.Z < World.SEA_START or at.Z > World.SEA_END then
					rescue(player, at)
					Net.notify(player, "🌊 The current carried you back to shore.", "info")
				end
				local profile = Data.get(player)
				local gate = Config.zoneCenter(math.max(1, zone)).Z - Config.ZONE_RADIUS
				if profile and zone > profile.zone and at.Z > gate and at.Y > -2 then
					trespass[player] = (trespass[player] or 0) + 1
					if trespass[player] >= 3 then
						trespass[player] = nil
						turnBack(player, zone)
					end
				else
					trespass[player] = nil
				end
				local inside = false
				for world = 2, #Config.Worlds do
					if (root.Position - Config.portalCFrame(world).Position).Magnitude < Config.PORTAL_REACH then
						inside = true
						if not wasInPortal[player] then -- once per visit, so a locked portal doesn't nag
							World.goto(player, `world{world}`)
						end
					elseif (root.Position - Config.returnPortal(world).Position).Magnitude < Config.PORTAL_REACH then
						inside = true
						World.goto(player, "hub")
					end
				end
				wasInPortal[player] = inside
			end
		end
	end
end

return World
