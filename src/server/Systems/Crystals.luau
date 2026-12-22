--!strict
-- Spawns crystals, runs combat on the server, and pays out loot by damage dealt.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Net = require(script.Parent.Net)
local PetService = require(script.Parent.PetService)
local Quests = require(script.Parent.Quests)

local Crystals = {}
export type Crystal = {
	id: number,
	kind: string,
	zone: number,
	hp: number,
	maxHp: number,
	position: Vector3,
	model: Model,
	damage: { [Player]: number },
	onDeath: ((Crystal) -> ())?,
}

local COMBAT = Config.Combat
local rng = Random.new()
local folder = Instance.new("Folder")
folder.Name = "Crystals"
local byId: { [number]: Crystal } = {}
local byZone: { { [number]: Crystal } } = {}
local pending: { number } = {} -- respawns in flight per zone
local nextId = 0
local loot: { [Player]: { any } } = {}
local target: { [Player]: { id: number, since: number } } = {}

local KIND_COLOR = { Geode = Color3.fromRGB(190, 120, 255), Vault = Color3.fromRGB(255, 205, 70) }

local function buildModel(kind: string, zoneIndex: number, position: Vector3): Model
	local def = (Config.Crystals :: any)[kind]
	local scale = def.scale
	local color = (KIND_COLOR :: any)[kind] or Config.Zones[zoneIndex].accent
	local model = Instance.new("Model")
	model.Name = kind
	local function part(size: Vector3, cf: CFrame, partColor: Color3, material: Enum.Material): Part
		local p = Instance.new("Part")
		p.Size = size
		p.CFrame = CFrame.new(position) * cf
		p.Color = partColor
		p.Material = material
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = model
		return p
	end
	local turn = CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
	local core: Part
	if kind == "Vault" then
		core = part(Vector3.new(6, 3.6, 4), turn * CFrame.new(0, 1.8, 0), Color3.fromRGB(120, 76, 46), Enum.Material.WoodPlanks)
		part(Vector3.new(6.3, 1.4, 4.3), turn * CFrame.new(0, 4.1, 0), Color3.fromRGB(150, 96, 56), Enum.Material.WoodPlanks)
		part(Vector3.new(0.9, 5, 4.5), turn * CFrame.new(-1.9, 2.45, 0), color, Enum.Material.Metal)
		part(Vector3.new(0.9, 5, 4.5), turn * CFrame.new(1.9, 2.45, 0), color, Enum.Material.Metal)
		part(Vector3.new(1.2, 1.4, 0.4), turn * CFrame.new(0, 3.2, -2.2), color, Enum.Material.Neon)
	else
		-- a cluster of pointed shards: a glowing heart inside glass, on a rocky base
		local tip = CFrame.Angles(-0.6155, 0, 0) * CFrame.Angles(0, 0, math.pi / 4)
		local white = Color3.new(1, 1, 1)
		local function shard(cf: CFrame, width: number, height: number, shardColor: Color3, material: Enum.Material): Part
			local base = turn * CFrame.new(cf.Position * scale) * cf.Rotation
			local body = part(Vector3.new(width, height, width) * scale, base * CFrame.new(0, height / 2 * scale, 0), shardColor, material)
			part(Vector3.one * width * 0.8 * scale, base * CFrame.new(0, height * scale, 0) * tip, shardColor, material)
			return body
		end
		core = shard(CFrame.new(0, -0.2, 0) * CFrame.Angles(0.06, 0.7, 0.08), 1.6, 3.2, color, Enum.Material.Glass)
		core.Transparency = 0.15
		shard(CFrame.new(0, -0.2, 0) * CFrame.Angles(0.06, 0.7, 0.08), 0.9, 3, color:Lerp(white, 0.45), Enum.Material.Neon)
		shard(CFrame.new(0.7, -0.2, 0.2) * CFrame.Angles(0.1, 0.3, -0.5), 1, 2, color, Enum.Material.Glass)
		shard(CFrame.new(-0.6, -0.2, -0.3) * CFrame.Angles(-0.25, 0.9, 0.5), 0.9, 1.6, color:Lerp(Color3.new(), 0.12), Enum.Material.Glass)
		shard(CFrame.new(0.1, -0.2, -0.8) * CFrame.Angles(-0.6, 0.2, 0), 0.6, 1.1, color:Lerp(white, 0.3), Enum.Material.Neon)
		local rock = part(Vector3.new(3.6, 1.1, 3.2) * scale, turn, Config.Zones[zoneIndex].rock, Enum.Material.Slate)
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = rock
	end
	model.PrimaryPart = core
	return model
end

local function register(kind: string, zone: number, hp: number, position: Vector3, model: Model, onDeath: ((Crystal) -> ())?): Crystal
	nextId += 1
	local crystal: Crystal = { id = nextId, kind = kind, zone = zone, hp = hp, maxHp = hp, position = position, model = model, damage = {}, onDeath = onDeath }
	model:SetAttribute("CrystalId", nextId)
	model:SetAttribute("Zone", zone)
	model:SetAttribute("HP", hp)
	model:SetAttribute("MaxHP", hp)
	model.Parent = folder
	byId[nextId] = crystal
	byZone[zone][nextId] = crystal
	return crystal
end

local function pickKind(): string
	local roll = rng:NextNumber(0, 100)
	for _, kind in { "Vault", "Geode", "Cluster" } do
		roll -= (Config.Crystals :: any)[kind].weight
		if roll <= 0 then
			return kind
		end
	end
	return "Shard"
end

local function spawnIn(zone: number)
	local center = Config.zoneCenter(zone)
	local spot: Vector3? = nil
	for _ = 1, 12 do
		local angle, radius = rng:NextNumber(0, math.pi * 2), math.sqrt(rng:NextNumber()) * (Config.ZONE_RADIUS - 22)
		local try = center + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
		local clear = (try - Config.pondPosition(zone)).Magnitude > Config.POND_RADIUS + 5
		for tier = 1, 3 do
			clear = clear and (try - Config.eggPosition((zone - 1) * 3 + tier)).Magnitude > 16
		end
		for _, other in byZone[zone] do
			if (other.position - try).Magnitude < 8 then
				clear = false
				break
			end
		end
		if clear then
			spot = try
			break
		end
	end
	if spot then
		local kind = pickKind()
		register(kind, zone, Config.Zones[zone].hp * (Config.Crystals :: any)[kind].hp, spot, buildModel(kind, zone, spot))
	end
end

-- Used by the meteor event. Zone 0 means "anyone may attack".
function Crystals.addBoss(hp: number, position: Vector3, model: Model, onDeath: (Crystal) -> ()): Crystal
	return register("Meteor", 0, hp, position, model, onDeath)
end
function Crystals.remove(crystal: Crystal)
	byId[crystal.id] = nil
	byZone[crystal.zone][crystal.id] = nil
	crystal.model:Destroy()
end

local function payout(crystal: Crystal)
	local def = (Config.Crystals :: any)[crystal.kind]
	local zone = Config.Zones[crystal.zone]
	for player, damage in crystal.damage do
		if player.Parent == Players and Data.get(player) then
			local share = math.min(1, damage / crystal.maxHp)
			local stats = Economy.stats(player)
			local coins = zone.coins * def.coins * stats.coins * share
			local gems = 0
			if rng:NextNumber() < def.gemChance * share then
				gems = math.max(1, math.floor(def.gems * stats.gems + rng:NextNumber()))
			end
			Economy.addCoins(player, coins)
			Economy.addGems(player, gems)
			local entry = { p = crystal.position, c = coins, g = gems }
			if def.potion > 0 and rng:NextNumber() < def.potion * share then
				local ids = { "coins", "luck", "power" }
				local id = ids[rng:NextInteger(1, 3)]
				Economy.addPotion(player, id, 1)
				Net.notify(player, `You found a {(Config.Potions :: any)[id].name}!`, "good")
			end
			local queue = loot[player]
			if not queue then
				queue = {}
				loot[player] = queue
			end
			table.insert(queue, entry)
			local profile = Data.get(player)
			profile.broken += 1
			PetService.addXp(player, math.ceil(def.hp))
			Quests.track(player, "break")
			if crystal.kind == "Vault" then
				Quests.track(player, "vault")
			end
		end
	end
end

function Crystals.hurt(player: Player, crystal: Crystal, amount: number)
	if crystal.hp <= 0 then
		return
	end
	local dealt = math.min(crystal.hp, amount)
	crystal.hp -= dealt
	crystal.damage[player] = (crystal.damage[player] or 0) + dealt
	if crystal.hp <= 0 then
		if crystal.onDeath then
			crystal.onDeath(crystal)
		else
			payout(crystal)
			local zone = crystal.zone
			pending[zone] += 1
			task.delay(COMBAT.RESPAWN, function()
				pending[zone] -= 1
			end)
		end
		Crystals.remove(crystal)
	else
		crystal.model:SetAttribute("HP", crystal.hp)
	end
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function zoneAt(position: Vector3): number?
	for index in Config.Zones do
		local offset = position - Config.zoneCenter(index)
		if math.sqrt(offset.X * offset.X + offset.Z * offset.Z) < Config.ZONE_RADIUS + 5 then
			return index
		end
	end
	if math.sqrt(position.X * position.X + position.Z * position.Z) < Config.HUB_RADIUS + 5 then
		return 0
	end
	return nil
end

local function setTarget(player: Player, id: number?)
	if id then
		target[player] = { id = id, since = os.clock() }
	else
		target[player] = nil
	end
	player:SetAttribute("Target", id)
end

local reachable: { Crystal } = {}
local distance: { [Crystal]: number } = {}
local function attack(player: Player)
	local profile = Data.get(player)
	local root = rootOf(player)
	local current = target[player]
	if not profile or not root then
		return
	end
	local zone = zoneAt(root.Position)
	if not zone or zone > profile.zone then
		if current then
			setTarget(player, nil)
		end
		return
	end
	table.clear(reachable)
	table.clear(distance)
	for _, crystal in byZone[zone] do
		local d = (crystal.position - root.Position).Magnitude
		if d <= COMBAT.REACH then
			distance[crystal] = d
			table.insert(reachable, crystal)
		end
	end
	local main = current and byId[current.id]
	if not main or not distance[main] then
		main = nil
		if profile.settings.autoFarm then
			for _, crystal in reachable do
				if not main or distance[crystal] < distance[main :: Crystal] then
					main = crystal
				end
			end
		end
		setTarget(player, if main then main.id else nil)
		return -- pets need a moment to run there
	end
	if os.clock() - (current :: any).since < COMBAT.TRAVEL_TIME then
		return
	end
	-- Strong teams spill leftover damage onto crystals next to the main target.
	local mainCrystal = main :: Crystal
	table.sort(reachable, function(a, b)
		local da, db = (a.position - mainCrystal.position).Magnitude, (b.position - mainCrystal.position).Magnitude
		if da == db then
			return a.id < b.id
		end
		return da < db
	end)
	local budget = Economy.power(player) * COMBAT.TICK
	for i = 1, math.min(Economy.stats(player).targets, #reachable) do
		local crystal = reachable[i]
		local dealt = math.min(budget, crystal.hp)
		Crystals.hurt(player, crystal, dealt)
		budget -= dealt
		if budget <= 0 or not profile.settings.autoFarm then
			break
		end
	end
end

function Crystals.init()
	folder.Parent = workspace
	for zone = 0, #Config.Zones do
		byZone[zone] = {}
		pending[zone] = 0
	end
	Net.on("Tap", function(player, rawId)
		local id = Net.int(rawId, 1, 2 ^ 40)
		local crystal = id and byId[id]
		local profile = Data.get(player)
		local root = rootOf(player)
		if not crystal or not profile or not root or crystal.zone > profile.zone then
			return
		end
		if (root.Position - crystal.position).Magnitude > COMBAT.REACH then
			return
		end
		local current = target[player]
		if not current or current.id ~= id then
			setTarget(player, id)
		end
		local stats = Economy.stats(player)
		local damage = Economy.power(player) * COMBAT.TAP_SHARE * stats.tap
		if rng:NextNumber() < stats.crit then
			damage *= stats.critDamage
		end
		Crystals.hurt(player, crystal, damage)
	end)
	Players.PlayerRemoving:Connect(function(player)
		target[player] = nil
		loot[player] = nil
		for _, crystal in byId do
			crystal.damage[player] = nil
		end
	end)
end

function Crystals.start()
	for zone in Config.Zones do
		for _ = 1, COMBAT.PER_ZONE do
			spawnIn(zone)
		end
	end
	local sinceSpawn = 0
	while true do
		task.wait(COMBAT.TICK)
		local inZone: { [number]: number } = {}
		for _, player in Players:GetPlayers() do
			attack(player)
			local root = rootOf(player)
			local zone = root and zoneAt(root.Position)
			if zone then
				inZone[zone] = (inZone[zone] or 0) + 1
			end
			local queue = loot[player]
			if queue and #queue > 0 then
				loot[player] = {}
				Net.send(player, "Loot", queue)
			end
		end
		sinceSpawn += COMBAT.TICK
		if sinceSpawn >= 0.5 then
			sinceSpawn = 0
			for zone in Config.Zones do
				local want = math.min(COMBAT.ZONE_CAP, COMBAT.PER_ZONE + COMBAT.PER_PLAYER * (inZone[zone] or 0)) - pending[zone]
				local have = 0
				for _ in byZone[zone] do
					have += 1
				end
				for _ = have + 1, want do
					spawnIn(zone)
				end
			end
		end
	end
end

return Crystals
