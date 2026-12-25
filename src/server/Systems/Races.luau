--!strict
-- Board races against the clock. A run lives on the server: it holds the rider until GO, follows them through every ring
-- and orb by their own position, and stops the clock at the last ring. The screen only draws (client Races).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Race = require(ReplicatedStorage.Shared.Race)
local Boards = require(script.Parent.Boards)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Net = require(script.Parent.Net)
local Quests = require(script.Parent.Quests)
local World = require(script.Parent.World)

local Races = {}
type Run = {
	course: Race.Course,
	character: Model,
	go: number,
	started: boolean,
	ring: number,
	ringAt: number,
	taken: { [number]: boolean },
	boost: number,
	boosting: boolean,
	hasty: number,
}
local runs: { [Player]: Run } = {}
local records: { [string]: number } = {} -- the best time on this server

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

function Races.stop(player: Player)
	local run = runs[player]
	if not run then
		return
	end
	runs[player] = nil
	player:SetAttribute("Race", nil)
	local root = rootOf(player)
	if root and not run.started then
		root.Anchored = false
	end
	if player.Parent then
		Economy.refresh(player)
	end
end

function Races.begin(player: Player, id: string): boolean
	local profile = Data.get(player)
	local course = Race.course(id)
	local root = rootOf(player)
	if not profile or not course or not root or not player.Character then
		return false
	end
	if player:GetAttribute("RaidHearts") then
		Net.notify(player, "Finish your raid first!", "bad")
		return false
	end
	if not Race.unlocked(course.def, profile.bestZone) then
		Net.notify(player, "Unlock this world to race here.", "bad")
		return false
	end
	World.leaving(player)
	Boards.ride(player)
	World.teleport(player, course.start.Position, course.start.Position + course.start.LookVector)
	root.Anchored = true -- until GO, so nobody drifts off or sinks before their board is there
	local go = workspace:GetServerTimeNow() + Race.COUNT
	runs[player] = { course = course, character = player.Character, go = go, started = false, ring = 1, ringAt = go, taken = {}, boost = 0, boosting = false, hasty = 0 }
	player:SetAttribute("RaceRing", 1)
	player:SetAttribute("RaceGo", go)
	player:SetAttribute("Race", id)
	return true
end

local function finish(player: Player, run: Run, now: number)
	local def = run.course.def
	local profile = Data.get(player)
	local seconds = math.floor((now - run.go) * 100 + 0.5) / 100
	Races.stop(player)
	if not profile then
		return
	end
	local entry = profile.races[def.id] or { m = 0 }
	local medal, before = Race.medal(run.course, seconds), entry.m or 0
	local newBest = entry.t == nil or seconds < entry.t
	local gems, bits = Race.finishGems(def), Race.BITS
	for m = before + 1, medal do
		gems += Race.medalGems(def, m)
		bits += Race.MEDAL_BITS
	end
	profile.races[def.id] = { t = if newBest then seconds else entry.t, m = math.max(before, medal) }
	Data.mark(player, "races")
	Economy.addGems(player, gems)
	Economy.addMaterial(player, "bits", bits)
	Quests.track(player, "race")
	local record = records[def.id] == nil or seconds < records[def.id]
	if record then
		records[def.id] = seconds
		workspace:SetAttribute(`Record_{def.id}`, `{string.format("%.2f", seconds)}|{player.DisplayName}`)
		if #Players:GetPlayers() > 1 then
			Net.notifyAll(`🏁 {player.DisplayName} set the server record on {def.name}: {string.format("%.2f", seconds)} s`, "epic")
		end
	end
	Net.send(player, "RaceOver", { id = def.id, time = seconds, medal = medal, won = medal > before, best = profile.races[def.id].t, newBest = newBest, record = record, gems = gems, bits = bits })
	if Race.count(profile.races, 3) >= Race.BOARD_GOLDS then
		Boards.give(player, "tide")
	end
end

local function flat(a: Vector3, b: Vector3): number
	return ((a - b) * Vector3.new(1, 0, 1)).Magnitude
end
local function step(player: Player, run: Run, now: number)
	local root = rootOf(player)
	if not root or player.Character ~= run.character then
		Races.stop(player)
		return
	end
	if now < run.go then
		return
	end
	if not run.started then
		run.started = true
		root.Anchored = false
		Economy.refresh(player)
	end
	local at = root.Position
	for i, orb in run.course.orbs do
		if not run.taken[i] and flat(orb, at) < Race.ORB_REACH + 2 then
			run.taken[i] = true
			run.boost = now + Race.BOOST_TIME
		end
	end
	local boosting = now < run.boost
	if boosting ~= run.boosting then
		run.boosting = boosting
		Economy.refresh(player)
	end
	local ring = run.course.rings[run.ring]
	if flat(ring.Position, at) < Race.REACH then
		-- nobody crosses the gap between two rings this fast by riding
		local fastest = (Race.GAP - Race.REACH * 2) / (Race.speed("tide") * Race.BOOST * 1.3)
		if run.ring > 1 and now - run.ringAt < fastest then
			run.hasty += 1
			if run.hasty >= 3 then
				Races.stop(player)
				Net.notify(player, "That run was too fast to be true, so it doesn't count.", "bad")
				return
			end
		end
		run.ring += 1
		run.ringAt = now
		if run.ring > #run.course.rings then
			finish(player, run, now)
			return
		end
		player:SetAttribute("RaceRing", run.ring)
	elseif now - run.go > run.course.medals[1] * 3 or now - run.ringAt > 60 then
		Races.stop(player)
		Net.notify(player, "The race is over. Try again!", "info")
	end
end

function Races.init()
	-- walk speed while racing: the same for everybody, whatever they have bought
	Economy.raceSpeed = function(player: Player): number?
		local run = runs[player]
		return if run then Race.speed(player:GetAttribute("Riding") :: any) * (if run.boosting then Race.BOOST else 1) else nil
	end
	Net.on("StartRace", function(player, rawId)
		local id = Net.str(rawId, 8)
		if id then
			Races.begin(player, id)
		end
	end)
	Net.on("LeaveRace", function(player)
		Races.stop(player)
	end)
	Players.PlayerRemoving:Connect(function(player)
		runs[player] = nil
	end)
end

function Races.start()
	local leaving = World.leaving
	World.leaving = function(player: Player) -- any teleport ends the run
		leaving(player)
		Races.stop(player)
	end
	RunService.Heartbeat:Connect(function()
		if next(runs) then
			local now = workspace:GetServerTimeNow()
			for player, run in table.clone(runs) do
				step(player, run, now)
			end
		end
	end)
end

return Races
