--!strict
-- Rift Raids: every few minutes a rift opens for everyone. Whoever steps in fights five waves and a boss together, dodging
-- attacks that are drawn on the floor first. The server keeps the hearts, moves the monsters and decides every hit.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Raid = require(ReplicatedStorage.Shared.Raid)
local Boards = require(script.Parent.Boards)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Monsters = require(script.Parent.Monsters)
local Net = require(script.Parent.Net)
local Quests = require(script.Parent.Quests)
local World = require(script.Parent.World)

local Raids = {}
type Member = { hearts: number, safe: number, down: number?, hits: number }
local crew: { [Player]: Member } = {}
local foes: { [number]: Monsters.Monster } = {}
local phase = "closed" -- "closed" | "open" | "fight" | "over"
local called = false
local rng = Random.new()
local STEP = 0.2

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end
local function count(): number
	local n = 0
	for _ in crew do
		n += 1
	end
	return n
end
local function publish(newPhase: string, at: number)
	phase = newPhase
	workspace:SetAttribute("RaidPhase", newPhase)
	workspace:SetAttribute("RaidAt", at)
end

-- Takes a player out of the raid without moving them.
local function drop(player: Player)
	if crew[player] then
		crew[player] = nil
		player:SetAttribute("RaidHearts", nil)
		workspace:SetAttribute("RaidCrew", count())
	end
end
local function enter(player: Player)
	local a = rng:NextNumber(-0.7, 0.7)
	World.teleport(player, Raid.POS + Vector3.new(math.sin(a) * 40, 1, -math.cos(a) * 40), Raid.POS)
end

function Raids.join(player: Player)
	local profile = Data.get(player)
	if not profile or crew[player] or phase ~= "open" or not rootOf(player) then
		return
	end
	World.leaving(player) -- ends a race
	Boards.stop(player)
	crew[player] = { hearts = Raid.HEARTS, safe = 0, down = nil, hits = 0 }
	player:SetAttribute("RaidHearts", Raid.HEARTS)
	workspace:SetAttribute("RaidCrew", count())
	enter(player)
end

function Raids.strike(player: Player)
	local member = crew[player]
	local now = os.clock()
	if not member or member.down or now < member.safe or phase ~= "fight" then
		return
	end
	member.hearts -= 1
	member.hits += 1
	member.safe = now + 1.6
	player:SetAttribute("RaidHearts", member.hearts)
	Net.send(player, "RaidHurt", member.hearts)
	if member.hearts <= 0 then
		member.down = now + Raid.BACK
		World.teleport(player, Raid.STAND, Raid.POS)
	end
end

local function warn(shapes: { Raid.Shape }, delay: number)
	for player in crew do
		Net.send(player, "RaidStrike", shapes, delay)
	end
	task.delay(delay + 0.1, function() -- the extra moment makes up for the time messages travel
		if phase ~= "fight" then
			return
		end
		for player in crew do
			local root = rootOf(player)
			if root and root.Position.Y < Raid.POS.Y + 12 then
				for _, shape in shapes do
					if Raid.hits(shape, root.Position.X, root.Position.Z, 1.2) then
						Raids.strike(player)
						break
					end
				end
			end
		end
	end)
end
local function standing(): { Vector3 }
	local list = {}
	for player, member in crew do
		local root = rootOf(player)
		if root and not member.down then
			table.insert(list, root.Position)
		end
	end
	return list
end

local function spawn(kind: string, theme: number, hp: number, position: Vector3)
	local monster
	monster = Monsters.addRaider(kind, theme, hp, position, function(beaten)
		foes[beaten.id] = nil
	end)
	foes[monster.id] = monster
end
local MIX = { { "Small" }, { "Small", "Small", "Brute" }, { "Small", "Brute" }, { "Small", "Brute", "Brute", "Captain" }, { "Brute", "Brute", "Captain" } }
local function spawnWave(wave: number, theme: number, depth: number)
	local people = math.max(1, count())
	local total = Raid.crewHp(people, depth) * Raid.WAVE_SECONDS[wave]
	local kinds, weight = {}, 0
	for i = 1, math.min(26, 5 + wave + people * 2) do
		local kind = MIX[wave][(i - 1) % #MIX[wave] + 1]
		table.insert(kinds, kind)
		weight += (Config.Monsters :: any)[kind].hp
	end
	for i, kind in kinds do
		local a = i / #kinds * math.pi * 2
		local r = Raid.RADIUS - 10 - i % 3 * 6
		spawn(kind, theme, total * (Config.Monsters :: any)[kind].hp / weight, Raid.POS + Vector3.new(math.sin(a) * r, 0, math.cos(a) * r))
	end
end

-- Monsters walk to the nearest player; touching one costs a heart.
local SPEED = { Small = 12, Brute = 9, Captain = 7 }
local function walk(dt: number)
	for _, foe in foes do
		local speed = SPEED[foe.kind]
		if not speed then
			continue
		end
		local best, target: Player? = math.huge, nil
		for player, member in crew do
			local root = rootOf(player)
			if root and not member.down then
				local d = ((root.Position - foe.position) * Vector3.new(1, 0, 1)).Magnitude
				if d < best then
					best, target = d, player
				end
			end
		end
		local root = target and rootOf(target)
		if target and root then
			local flat = Vector3.new(root.Position.X, 0, root.Position.Z)
			local reach = (Config.Monsters :: any)[foe.kind].scale * 1.7 + 1.6
			if best < reach and root.Position.Y < Raid.POS.Y + 9 then
				Raids.strike(target)
				local away = foe.position - flat
				foe.position += (if away.Magnitude > 0.1 then away.Unit else Vector3.zAxis) * 14 -- bounces off
			elseif best > 0.5 then
				foe.position += (flat - foe.position).Unit * math.min(speed * dt, best)
			end
			local out = foe.position - Raid.POS
			if out.Magnitude > Raid.RADIUS then
				foe.position = Raid.POS + out.Unit * Raid.RADIUS
			end
			(foe.model :: BasePart).CFrame = CFrame.new(foe.position + Vector3.new(0, (foe.model :: BasePart).Size.Y / 2, 0))
		end
	end
end
-- Brings people back from the balcony, and up again if they fell off.
local function look()
	local now = os.clock()
	for player, member in crew do
		local root = rootOf(player)
		if member.down and now >= member.down then
			member.down = nil
			member.hearts = Raid.BACK_HEARTS
			member.safe = now + 3
			player:SetAttribute("RaidHearts", member.hearts)
			enter(player)
		elseif root and not Config.inRaid(root.Position) then -- respawned somewhere else
			enter(player)
		elseif root and root.Position.Y < Raid.POS.Y - 12 then
			enter(player)
			Raids.strike(player)
		end
	end
end

local function finish(won: boolean, waves: number, theme: number, depth: number)
	publish("over", os.time() + 8)
	for _, foe in foes do
		Monsters.remove(foe)
	end
	table.clear(foes)
	for player, member in crew do
		local profile = Data.get(player)
		if not profile then
			continue
		end
		local stats = Economy.stats(player)
		local share = if won then 1 else waves / (Raid.WAVES + 1) * 0.5
		local flawless = won and member.hits == 0
		local dust = if won then math.floor(Raid.dust(depth) * (if flawless then Raid.FLAWLESS else 1)) else waves
		local gems = math.floor(Raid.GEMS * share * stats.gems)
		local coins = Config.Zones[profile.zone].coins * Raid.COINS * share * stats.coins
		Economy.addMaterial(player, "dust", dust)
		Economy.addGems(player, gems)
		Economy.addCoins(player, coins)
		local deeper = false
		if won then
			profile.raidWins += 1
			if depth >= profile.raidDepth then
				profile.raidDepth = depth + 1
				deeper = true
			end
			Data.mark(player, "raidWins", "raidDepth")
			Quests.track(player, "raid")
			if profile.raidWins >= Raid.BLADE_WINS then
				Boards.give(player, "rift")
			end
		end
		Net.send(player, "RaidOver", { won = won, depth = depth, waves = waves, dust = dust, gems = gems, coins = coins, flawless = flawless, deeper = deeper, theme = theme })
	end
end

local function fight(theme: number, depth: number)
	local ends = os.clock() + Raid.LENGTH
	publish("fight", os.time() + Raid.LENGTH)
	local waves, won = 0, false
	local quiet = os.clock() + 5
	local turn = 0
	for wave = 1, Raid.WAVES + 1 do
		workspace:SetAttribute("RaidWave", wave)
		task.wait(2)
		if wave <= Raid.WAVES then
			spawnWave(wave, theme, depth)
		else
			spawn("Giant", theme, Raid.crewHp(math.max(1, count()), depth) * Raid.BOSS_SECONDS, Raid.POS)
			quiet = os.clock() + 2.5
		end
		while next(foes) and os.clock() < ends and next(crew) do
			local dt = task.wait(STEP)
			walk(math.min(dt, 0.5))
			look()
			if os.clock() >= quiet and wave > 1 then
				local targets = standing()
				local boss = wave > Raid.WAVES
				turn += 1
				local pattern = if boss then Raid.ORDER[(turn - 1) % #Raid.ORDER + 1] else "rain"
				local shapes, delay = Raid.Patterns[pattern](rng, targets, if boss then 10 else wave)
				warn(shapes, delay)
				quiet = os.clock() + (if boss then math.max(2.2, 3.4 - depth * 0.05) else 5.5)
			end
		end
		if next(foes) or not next(crew) then
			break
		end
		waves = wave
		won = wave > Raid.WAVES
	end
	finish(won, math.min(waves, Raid.WAVES), theme, depth)
	task.wait(8)
	for player in crew do
		drop(player)
		World.teleport(player, Config.SPAWN_POS)
	end
	table.clear(crew)
end

-- One rift, from opening to closing.
function Raids.run()
	local best = 1
	for _, player in Players:GetPlayers() do
		local profile = Data.get(player)
		best = math.max(best, if profile then profile.bestZone else 1)
	end
	local theme = rng:NextInteger(1, best)
	workspace:SetAttribute("RaidTheme", theme)
	workspace:SetAttribute("RaidWave", 0)
	workspace:SetAttribute("RaidCrew", 0)
	publish("open", os.time() + Raid.LOBBY)
	Net.notifyAll("A Rift has opened! Step in to raid it together.", "epic")
	local ends = os.clock() + Raid.LOBBY
	while os.clock() < ends do
		task.wait(0.5)
		look()
		for _, player in Players:GetPlayers() do -- walking into the rift in the hub works too
			local root = rootOf(player)
			if root and not crew[player] and (root.Position - Config.RIFT_POS).Magnitude < 10 then
				Raids.join(player)
			end
		end
	end
	if next(crew) then
		local sum = 0 -- as deep as the crew is used to
		for player in crew do
			sum += Data.get(player).raidDepth
		end
		local depth = math.max(1, math.floor(sum / count()))
		workspace:SetAttribute("RaidDepth", depth)
		fight(theme, depth)
	end
end
-- Opens the next rift right away.
function Raids.call()
	called = true
end

function Raids.init()
	publish("closed", os.time() + 200)
	World.leaving = drop
	Net.on("JoinRaid", function(player)
		Raids.join(player)
	end)
	Net.on("LeaveRaid", function(player)
		if crew[player] then
			drop(player)
			World.teleport(player, Config.SPAWN_POS)
		end
	end)
	Players.PlayerRemoving:Connect(drop)
end

function Raids.start()
	local nextAt = os.clock() + 200
	while true do
		task.wait(1)
		if called or os.clock() >= nextAt then
			called = false
			Raids.run()
			nextAt = os.clock() + Raid.EVERY
			publish("closed", os.time() + Raid.EVERY)
		end
	end
end

return Raids
