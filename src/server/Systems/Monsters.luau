--!strict
-- Spawns monsters on every island with players, runs combat on the server, and pays out loot by damage dealt.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Raid = require(ReplicatedStorage.Shared.Raid)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Net = require(script.Parent.Net)
local PetService = require(script.Parent.PetService)
local Quests = require(script.Parent.Quests)

local Monsters = {}
Monsters.GIANT_SCALE = 5
local JACKPOT = 10 -- times the coins
local RAID = #Config.Zones + 1 -- the "island" of raid monsters
export type Monster = {
	id: number,
	kind: string,
	zone: number,
	hp: number,
	maxHp: number,
	position: Vector3,
	model: PVInstance,
	damage: { [Player]: number },
	onDeath: ((Monster) -> ())?,
}

local COMBAT = Config.Combat
local rng = Random.new()
local folder = Instance.new("Folder")
folder.Name = "Monsters"
local byId: { [number]: Monster } = {}
local byZone: { { [number]: Monster } } = {}
local pending: { number } = {} -- respawns in flight per zone
local nextId = 0
local loot: { [Player]: { any } } = {}
local target: { [Player]: { id: number, since: number } } = {}

-- One invisible part per monster: where it is and how healthy. Every player's screen draws the real thing (MonsterFx).
local function body(position: Vector3, scale: number): Part
	local p = Instance.new("Part")
	p.Name = "Monster"
	p.Size = Vector3.new(3.4, 3.4, 3.4) * scale
	p.CFrame = CFrame.new(position + Vector3.new(0, 1.7 * scale, 0)) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
	p.Transparency = 1
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	return p
end

local function register(kind: string, zone: number, hp: number, position: Vector3, model: PVInstance, onDeath: ((Monster) -> ())?, look: number?): Monster
	nextId += 1
	local monster: Monster = { id = nextId, kind = kind, zone = zone, hp = hp, maxHp = hp, position = position, model = model, damage = {}, onDeath = onDeath }
	model:SetAttribute("MonsterId", nextId)
	model:SetAttribute("Kind", kind)
	model:SetAttribute("Zone", look or zone)
	model:SetAttribute("HP", hp)
	model:SetAttribute("MaxHP", hp)
	model.Parent = folder
	byId[nextId] = monster
	byZone[zone][nextId] = monster
	return monster
end

local function pickKind(): string
	local roll = rng:NextNumber(0, 100)
	for _, kind in { "Golden", "Captain", "Brute" } do
		roll -= (Config.Monsters :: any)[kind].weight
		if roll <= 0 then
			return kind
		end
	end
	return "Small"
end

local function spawnIn(zone: number)
	local center = Config.zoneCenter(zone)
	local spot: Vector3? = nil
	for _ = 1, 12 do
		local angle, radius = rng:NextNumber(0, math.pi * 2), math.sqrt(rng:NextNumber()) * (Config.ZONE_RADIUS - 22)
		local try = center + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
		local clear = (try - Config.pondPosition(zone)).Magnitude > Config.POND_RADIUS + 5
		clear = clear and (try - Config.stagePosition(zone)).Magnitude > 20 and radius > 14 -- the middle is for giants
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
		local def = (Config.Monsters :: any)[kind]
		register(kind, zone, Config.Zones[zone].hp * def.hp, spot, body(spot, def.scale))
	end
end

-- Used by the meteor event. Zone 0 means "anyone may attack".
function Monsters.addMeteor(hp: number, position: Vector3, model: Model, onDeath: (Monster) -> ()): Monster
	return register("Meteor", 0, hp, position, model, onDeath)
end
-- The giant of an island (see Giants). Everyone there attacks it first.
function Monsters.addGiant(zone: number, hp: number, onDeath: (Monster) -> ()): Monster
	local spot = Config.zoneCenter(zone)
	return register("Giant", zone, hp, spot, body(spot, Monsters.GIANT_SCALE), onDeath)
end
-- Raid monsters look like those of an island (theme), and have health in raid units (see Raid).
function Monsters.addRaider(kind: string, theme: number, hp: number, spot: Vector3, onDeath: (Monster) -> ()): Monster
	local scale = if kind == "Giant" then Monsters.GIANT_SCALE else (Config.Monsters :: any)[kind].scale
	local part = body(spot, scale)
	part:SetAttribute("Raid", true)
	return register(kind, RAID, hp, spot, part, onDeath, theme)
end
function Monsters.remove(monster: Monster)
	byId[monster.id] = nil
	byZone[monster.zone][monster.id] = nil
	monster.model:Destroy()
end

local function payout(monster: Monster)
	local def = (Config.Monsters :: any)[monster.kind]
	local zone = Config.Zones[monster.zone]
	for player, damage in monster.damage do
		if player.Parent == Players and Data.get(player) then
			local share = math.min(1, damage / monster.maxHp)
			local stats = Economy.stats(player)
			local coins = zone.coins * def.coins * stats.coins * share
			local jackpot = rng:NextNumber() < stats.jackpot
			if jackpot then
				coins *= JACKPOT
			end
			local gems = 0
			if rng:NextNumber() < def.gemChance * share then
				gems = math.max(1, math.floor(def.gems * stats.gems + rng:NextNumber()))
			end
			Economy.addCoins(player, coins)
			Economy.addGems(player, gems)
			local entry = { p = monster.position, c = coins, g = gems, j = if jackpot then true else nil }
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
			local key = tostring(monster.zone)
			local stars = Formulas.stars(profile.mastery[key] or 0)
			profile.mastery[key] = (profile.mastery[key] or 0) + 1
			if Formulas.stars(profile.mastery[key]) > stars then
				Economy.refresh(player)
				Quests.track(player, "mastery", 0)
				Net.notify(player, `⭐ {zone.name} mastery star {stars + 1}! +{Config.Mastery.bonus * 100}% coins and luck forever`, "epic")
			end
			Data.mark(player, "mastery")
			PetService.addXp(player, math.ceil(def.hp))
			Quests.track(player, "break")
			if monster.kind == "Golden" then
				Quests.track(player, "vault")
			elseif monster.kind == "Captain" then
				Quests.track(player, "captain")
			end
		end
	end
end

function Monsters.hurt(player: Player, monster: Monster, amount: number)
	if monster.hp <= 0 then
		return
	end
	if monster.kind == "Giant" then
		local boss = Economy.stats(player).boss
		amount *= if monster.zone == RAID then boss ^ 0.35 else boss
	end
	local dealt = math.min(monster.hp, amount)
	monster.hp -= dealt
	monster.damage[player] = (monster.damage[player] or 0) + dealt
	if monster.hp <= 0 then
		if monster.onDeath then
			monster.onDeath(monster)
		else
			payout(monster)
			local zone = monster.zone
			pending[zone] += 1
			task.delay(COMBAT.RESPAWN, function()
				pending[zone] -= 1
			end)
		end
		monster.model:SetAttribute("Beaten", true) -- so screens know a knock-out from a clean-up
		Monsters.remove(monster)
	else
		monster.model:SetAttribute("HP", monster.hp)
	end
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

-- The island someone stands on: 0 for the hub, nil in between.
local function zoneAt(position: Vector3): number?
	if Config.inRaid(position) then
		return RAID
	end
	local world, zone = Config.locate(position)
	local center = if zone > 0 then Config.zoneCenter(zone) elseif world == 1 then Vector3.zero else nil
	if center then
		local offset = position - center
		if math.sqrt(offset.X * offset.X + offset.Z * offset.Z) < (if zone > 0 then Config.ZONE_RADIUS else Config.HUB_RADIUS) + 5 then
			return zone
		end
	end
	return nil
end
local population: { [number]: number } = {}
-- Everything alive, by id.
function Monsters.all(): { [number]: Monster }
	return byId
end
-- How many players are on an island right now.
function Monsters.population(zone: number): number
	return population[zone] or 0
end

-- What a player's team does in a second here. In a raid everyone is about equally strong.
local function powerAt(player: Player, profile: any, zone: number): number
	local power = Economy.power(player)
	return if zone == RAID then Raid.UNIT * Raid.strength(power, profile.bestZone) * Economy.stats(player).raid else power
end

local punches: { [Player]: number } = {}
local function tapDamage(stats: Formulas.Stats, power: number): number
	return power * COMBAT.TAP_SHARE * stats.tap * (if rng:NextNumber() < stats.crit then stats.critDamage else 1)
end

local function setTarget(player: Player, id: number?)
	if id then
		target[player] = { id = id, since = os.clock() }
	else
		target[player] = nil
	end
	player:SetAttribute("Target", id)
end

local reachable: { Monster } = {}
local distance: { [Monster]: number } = {}
local function attack(player: Player)
	local profile = Data.get(player)
	local root = rootOf(player)
	local current = target[player]
	if not profile or not root then
		return
	end
	local zone = zoneAt(root.Position)
	if not zone or zone > profile.zone and zone ~= RAID or zone == RAID and not player:GetAttribute("RaidHearts") then
		if current then
			setTarget(player, nil)
		end
		return
	end
	table.clear(reachable)
	table.clear(distance)
	for _, monster in byZone[zone] do
		local d = (monster.position - root.Position).Magnitude
		if d <= COMBAT.REACH then
			distance[monster] = d
			table.insert(reachable, monster)
		end
	end
	local main = current and byId[current.id]
	if not main or not distance[main] then
		main = nil
		if profile.settings.autoFarm then
			-- Near ones first, but nobody gets stuck: monsters that would take long are left for a stronger team, and a giant
			-- is only worth it if the players here can beat it in time. Tapping picks any of them.
			local power, best = math.max(1, powerAt(player, profile, zone)), math.huge
			for _, monster in reachable do
				local seconds = monster.hp / power
				local score = distance[monster] + math.max(0, seconds - COMBAT.PATIENCE) * 20
				if monster.kind == "Giant" and zone ~= RAID then
					score = if seconds < Config.Boss.LENGTH * 0.8 * Monsters.population(zone) then -1 else math.huge
				end
				if score < best then
					main, best = monster, score
				end
			end
		end
		setTarget(player, if main then main.id else nil)
		return -- pets need a moment to run there
	end
	if os.clock() - (current :: any).since < COMBAT.TRAVEL_TIME then
		return
	end
	-- Strong teams spill leftover damage onto monsters next to the main target.
	local mainMonster = main :: Monster
	table.sort(reachable, function(a, b)
		local da, db = (a.position - mainMonster.position).Magnitude, (b.position - mainMonster.position).Magnitude
		if da == db then
			return a.id < b.id
		end
		return da < db
	end)
	local stats, power = Economy.stats(player), powerAt(player, profile, zone)
	if stats.punch > 0 then -- the skill tree's Auto Punch
		punches[player] = (punches[player] or 0) + stats.punch * COMBAT.TICK
		while punches[player] >= 1 and mainMonster.hp > 0 do
			punches[player] -= 1
			Monsters.hurt(player, mainMonster, tapDamage(stats, power))
		end
		if mainMonster.hp <= 0 then
			return
		end
	end
	local budget = power * COMBAT.TICK
	for i = 1, math.min(stats.targets, #reachable) do
		local monster = reachable[i]
		local dealt = math.min(budget, monster.hp)
		Monsters.hurt(player, monster, dealt)
		budget -= dealt
		if budget <= 0 or not profile.settings.autoFarm then
			break
		end
	end
end

function Monsters.init()
	folder.Parent = workspace
	for zone = 0, RAID do
		byZone[zone] = {}
		pending[zone] = 0
	end
	Net.on("Tap", function(player, rawId)
		local id = Net.int(rawId, 1, 2 ^ 40)
		local monster = id and byId[id]
		local profile = Data.get(player)
		local root = rootOf(player)
		if not monster or not profile or not root or monster.zone > profile.zone and monster.zone ~= RAID or player:GetAttribute("RaidHearts") == 0 then
			return
		end
		if (root.Position - monster.position).Magnitude > COMBAT.REACH then
			return
		end
		local current = target[player]
		if not current or current.id ~= id then
			setTarget(player, id)
		end
		local stats = Economy.stats(player)
		Monsters.hurt(player, monster, tapDamage(stats, powerAt(player, profile, monster.zone)))
		Quests.track(player, "tap")
	end)
	Players.PlayerRemoving:Connect(function(player)
		target[player] = nil
		loot[player] = nil
		punches[player] = nil
		for _, monster in byId do
			monster.damage[player] = nil
		end
	end)
end

function Monsters.start()
	local sinceSpawn = 0
	while true do
		task.wait(COMBAT.TICK)
		table.clear(population)
		for _, player in Players:GetPlayers() do
			attack(player)
			local root = rootOf(player)
			local zone = root and zoneAt(root.Position)
			if zone then
				population[zone] = (population[zone] or 0) + 1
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
				local here = population[zone] or 0
				if here == 0 then -- nobody is watching: an empty island costs nothing
					for _, monster in byZone[zone] do
						if monster.kind ~= "Giant" then
							Monsters.remove(monster)
						end
					end
					continue
				end
				local want = math.min(COMBAT.ZONE_CAP, COMBAT.PER_ZONE + COMBAT.PER_PLAYER * here) - pending[zone]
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

return Monsters
