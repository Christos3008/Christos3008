--!strict
-- Owns player profiles: session-locked saving, and replication of changes to the owning client.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Pets = require(ReplicatedStorage.Shared.Pets)
local LegacyPets = require(script.Parent.LegacyPets)
local Net = require(script.Parent.Net)

local Data = {}

local STORE_NAME = "Profiles_v1"
local AUTOSAVE = 60
local LOCK_STALE = 200

local DEFAULT = {
	version = Config.VERSION,
	coins = 0,
	gems = 0,
	tokens = 0,
	lifetimeCoins = 0,
	broken = 0,
	hatched = 0, -- pets rolled
	rolls = 0, -- times the button was pressed; decides Lucky and Rainbow Rolls
	pool = 0, -- the island to roll from, 0 = always the newest
	bestPull = { x = 0 },
	rebirths = 0,
	zone = 1,
	bestZone = 1,
	pets = {},
	nextPet = 1,
	equipped = {},
	tree = {}, -- nodes of the skill tree
	dice = 0, -- one for every pet rolled; they pay for a part of the tree
	skills = {},
	receipts = {},
	bought = {},
	machines = {},
	foundryStored = 0,
	boosts = {},
	potions = {},
	index = {},
	indexClaimed = 0,
	pity = 0,
	main = 1,
	mainProgress = 0,
	daily = { day = 0, quests = {} },
	streak = { day = 0, count = 0 },
	codes = {},
	shards = 0, -- Boss Shards, for enchants
	mastery = {}, -- monsters beaten per island
	chests = {}, -- hidden chests opened
	-- autoRelease and cutscene are rarity tiers: release up to that tier, show a cutscene from that tier. 0 = never
	settings = { sfx = true, music = true, autoFarm = true, autoRoll = true, autoEquip = true, autoRelease = 0, cutscene = 6, otherPets = true, trades = true, lowDetail = false },
	star = { level = 0, stars = 0, free = 0, gold = { 0, 0, 0 } }, -- Star Pass; free and gold count claimed rewards
	style = { trail = "", aura = "" }, -- worn now
	styles = {}, -- owned
	boards = { drift = true }, -- hover boards owned
	board = "drift", -- the one to ride
	pearls = 0, -- from fishing
	mats = {}, -- what charms are forged from: { [id] = amount }
	worn = {}, -- charms
	races = {}, -- [course] = { t = best seconds, m = best medal }
	trips = {}, -- boats at sea, by dock: see shared Trips
	offers = {}, -- where they could go next
	offersAt = 0,
	sailed = 0, -- hours that boats were out
	cards = {}, -- postcards: [place] = most stars
	raidDepth = 1,
	raidWins = 0,
	rod = 1,
	lost = {}, -- lost stars found
	tally = {}, -- how often things were done, for achievements
	awards = {}, -- [achievement] = tiers claimed
	badges = {}, -- Roblox badges that were handed out
	charms = {}, -- [charm] = level
	title = "", -- the achievement whose title is worn
	fish = {}, -- [name] = { n = how many, kg = the biggest }
	passes = {}, -- passes that came from bundles or gifts
	gifting = {}, -- who a gift purchase in progress is for
	giftsOpened = {},
	freeDay = 0,
	clubDay = 0,
	savedAt = 0,
}
-- Where quest number `at` of an older version is in the list of the next version. Quests say which version added them.
local function moveQuest(at: number, from: number): number
	local old, new = 0, 0
	for _, quest in Config.MainQuests :: { any } do
		local since = quest.since or 1
		new += if since <= from + 1 then 1 else 0
		if since <= from then
			old += 1
			if old == at then
				return new
			end
		end
	end
	return new + 1
end
-- What the gem upgrades of version 7 cost: { first level, growth }
local OLD_UPGRADES: { [string]: { number } } = {
	autoroll = { 20, 1 },
	rollspeed = { 15, 1.35 },
	luck = { 20, 1.32 },
	hatch = { 60, 5 },
	power = { 15, 1.32 },
	coins = { 15, 1.32 },
	special = { 25, 1.36 },
	slots = { 250, 8 },
	crit = { 20, 1.4 },
	tap = { 10, 1.3 },
	speed = { 20, 1.45 },
	storage = { 20, 1.4 },
	power2 = { 400, 1.24 },
	coins2 = { 400, 1.24 },
	luck2 = { 500, 1.24 },
	bonus = { 600, 1.5 },
	gems = { 500, 1.3 },
	xp = { 300, 1.3 },
	foundry = { 400, 1.3 },
	boss = { 400, 1.35 },
	power3 = { 6_000, 1.16 },
	coins3 = { 6_000, 1.16 },
	luck3 = { 7_000, 1.16 },
	rollspeed2 = { 7_000, 1.2 },
	critdamage = { 5_000, 1.2 },
	mutate = { 5_000, 1.2 },
	shards = { 8_000, 1.4 },
}
-- MIGRATIONS[n] upgrades a version n profile to n + 1. Add one whenever Config.VERSION goes up.
local MIGRATIONS: { [number]: (any) -> () } = {
	[1] = function(profile) -- talents became the skill tree: refund every token spent
		local old = { tPower = { 1, 1.25 }, tCoins = { 1, 1.25 }, tLuck = { 1, 1.3 }, tGems = { 1, 1.4 }, tFoundry = { 1, 1.25 }, tOffline = { 2, 1.5 }, tSlots = { 5, 2.5 }, tStart = { 3, 1.8 } }
		for id, level in profile.talents or {} do
			for step = 0, (if old[id] then level else 0) - 1 do
				profile.tokens += math.floor(old[id][1] * old[id][2] ^ step + 0.5)
			end
		end
		profile.talents = nil
		-- the index has bigger milestones now
		local found = 0
		for _ in profile.index do
			found += 1
		end
		profile.indexClaimed = math.min(profile.indexClaimed, found // 25)
	end,
	[2] = function(profile) -- 24 eggs of 20 pets became one egg of 8 per island
		local function current(id: string): string
			local old = LegacyPets[id]
			if old then
				return Pets.ByIsland[old.zone][old.tier]
			end
			return if Pets.Defs[id] then id else "Titan Whelp" -- a meteor pet that was retired
		end
		for _, pet in profile.pets do
			pet.id = current(pet.id)
		end
		local index, found = {}, 0
		for id in profile.index do
			local now = current(id)
			found += if index[now] then 0 else 1
			index[now] = true
		end
		profile.index = index
		profile.indexClaimed = math.min(profile.indexClaimed, found // 4, #Config.IndexMilestones)
	end,
	[3] = function(profile) -- new quests were added in between: stay at the same quest
		profile.main = moveQuest(profile.main, 3)
	end,
	[4] = function(profile) -- eggs became rolls, crystals became monsters, and two worlds were added
		profile.main = moveQuest(profile.main, 4)
		profile.mainProgress = 0
		profile.daily = { day = 0, quests = {} }
		local renamed = { autohatch = "turbo", golden = "special" }
		for old, new in renamed do
			if profile.passes and profile.passes[old] then
				profile.passes[old], profile.passes[new] = nil, true
			end
		end
	end,
	[5] = function(profile) -- boards, fishing, lost stars, raids and charms got quests of their own
		profile.main = moveQuest(profile.main, 5)
	end,
	[6] = function(profile) -- expeditions
		profile.main = moveQuest(profile.main, 6)
	end,
	[7] = function(profile) -- the list of gem upgrades became the skill tree: refund every gem, and start with some dice
		for id, level in profile.upgrades or {} do
			local old = OLD_UPGRADES[id]
			for step = 0, (if old then level else 0) - 1 do
				profile.gems += math.floor(old[1] * old[2] ^ step + 0.5)
			end
		end
		profile.tree = { auto1 = if profile.upgrades and profile.upgrades.autoroll then true else nil }
		profile.dice = math.floor((profile.hatched or 0) * 0.5)
		profile.upgrades = nil
	end,
}

type Session = { profile: any, dirty: { [string]: boolean }, pets: { [string]: boolean }, ready: boolean, released: boolean }
local sessions: { [Player]: Session } = {}
local loadedCallbacks: { (Player, any) -> () } = {}
local leavingCallbacks: { (Player, any) -> () } = {}
local store: DataStore? = nil

local function deepCopy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for k, v in value do
		copy[k] = deepCopy(v)
	end
	return copy
end

local function retry(attempts: number, fn: () -> any): (boolean, any)
	local wait, ok, result = 1, false, nil
	for attempt = 1, attempts do
		ok, result = pcall(fn)
		if ok then
			return true, result
		end
		warn(`[Data] attempt {attempt}/{attempts} failed: {result}`)
		if attempt < attempts then
			task.wait(wait)
			wait *= 2
		end
	end
	return false, result
end

local function prepare(profile: any): any
	while profile.version < Config.VERSION do
		MIGRATIONS[profile.version](profile)
		profile.version += 1
	end
	for key, value in DEFAULT :: any do
		if profile[key] == nil then
			profile[key] = deepCopy(value)
		end
	end
	for key, value in DEFAULT.settings :: any do
		if profile.settings[key] == nil then
			profile.settings[key] = value
		end
	end
	return profile
end

-- Returns the profile, or nil plus a reason that is shown when the player is kicked.
local function load(player: Player): (any, string?)
	if not store then
		return prepare(deepCopy(DEFAULT)), nil
	end
	for attempt = 1, 6 do
		local locked = false
		local ok, result = retry(4, function()
			locked = false
			return (store :: DataStore):UpdateAsync(tostring(player.UserId), function(old: any)
				local value = old or { data = deepCopy(DEFAULT) }
				local lock = value.lock
				if lock and lock.job ~= game.JobId and os.time() - lock.time < LOCK_STALE then
					locked = true
					return nil
				end
				locked = false
				value.lock = { job = game.JobId, time = os.time() }
				return value
			end)
		end)
		if not ok then
			return nil, "Your data couldn't be loaded. Nothing was lost, please rejoin."
		elseif not locked and result then
			return prepare(result.data), nil
		end
		if player.Parent ~= Players then
			return nil, "left"
		end
		task.wait(3 + attempt)
	end
	return nil, "Your data is still saving on another server. Please rejoin in a minute."
end

local function save(player: Player, release: boolean): boolean
	local session = sessions[player]
	if not session or not session.ready or session.released then
		return false
	end
	if release then
		session.released = true
	end
	if not store then
		return true
	end
	local profile = session.profile
	local lost = false
	local ok = retry(if release then 5 else 2, function()
		return (store :: DataStore):UpdateAsync(tostring(player.UserId), function(old: any)
			if session.released and not release then
				return nil -- the final save already happened; a late autosave must not overwrite it
			end
			if old and old.lock and old.lock.job ~= game.JobId then
				lost = true -- another server took over; never overwrite it
				return nil
			end
			-- Copied here, not earlier, so a retried save always writes the newest progress.
			profile.savedAt = os.time()
			return { data = deepCopy(profile), lock = if release then nil else { job = game.JobId, time = os.time() } }
		end)
	end)
	if lost and not release then
		session.released = true
		player:Kick("Your data was opened on another server. Please rejoin.")
	end
	return ok and not lost and (release or not session.released)
end
function Data.saveNow(player: Player)
	task.spawn(save, player, false)
end
-- Waits for the save and says whether it worked. Purchases use this before telling Roblox they were delivered.
function Data.saveAndWait(player: Player): boolean
	return save(player, false)
end

function Data.get(player: Player): any
	local session = sessions[player]
	return if session and session.ready and not session.released then session.profile else nil
end
-- Queue top-level profile keys for replication.
function Data.mark(player: Player, ...: string)
	local session = sessions[player]
	if session then
		for _, key in { ... } do
			session.dirty[key] = true
		end
	end
end
function Data.markPet(player: Player, uid: string)
	local session = sessions[player]
	if session then
		session.pets[uid] = true
	end
end
function Data.onLoaded(callback: (Player, any) -> ())
	table.insert(loadedCallbacks, callback)
end
function Data.onLeaving(callback: (Player, any) -> ())
	table.insert(leavingCallbacks, callback)
end
function Data.isLive(): boolean
	return store ~= nil
end
-- Dev only: wipe a profile back to a new player's.
function Data.reset(player: Player)
	local session = sessions[player]
	if session and session.ready then
		table.clear(session.profile)
		for key, value in DEFAULT :: any do
			session.profile[key] = deepCopy(value)
		end
		for _, callback in loadedCallbacks do
			callback(player, session.profile)
		end
		Net.send(player, "State", { full = session.profile })
	end
end

local function flush()
	for player, session in sessions do
		if session.ready and (next(session.dirty) or next(session.pets)) then
			local set, pets = {}, {}
			for key in session.dirty do
				set[key] = session.profile[key]
			end
			for uid in session.pets do
				pets[uid] = session.profile.pets[uid] or false
			end
			session.dirty, session.pets = {}, {}
			Net.send(player, "State", { set = set, pets = pets })
		end
	end
end

local function onAdded(player: Player)
	if sessions[player] then
		return
	end
	local session: Session = { profile = nil, dirty = {}, pets = {}, ready = false, released = false }
	sessions[player] = session
	local profile, problem = load(player)
	if not profile then
		sessions[player] = nil
		if player.Parent == Players then
			player:Kick(problem)
		end
		return
	end
	session.profile = profile
	session.ready = true
	if player.Parent ~= Players then -- left while loading: just give the lock back
		save(player, true)
		sessions[player] = nil
		return
	end
	-- Boost timers pause while offline.
	local away = if profile.savedAt > 0 then os.time() - profile.savedAt else 0
	for id, expires in profile.boosts do
		profile.boosts[id] = expires + away
	end
	for _, callback in loadedCallbacks do
		callback(player, profile)
	end
	player:SetAttribute("Loaded", true)
	Net.send(player, "State", { full = profile })
	task.spawn(function()
		task.wait(player.UserId % AUTOSAVE)
		while sessions[player] == session and not session.released do
			save(player, false)
			task.wait(AUTOSAVE)
		end
	end)
end

local function onRemoving(player: Player)
	local session = sessions[player]
	if session and session.ready then
		if not session.released then
			for _, callback in leavingCallbacks do
				callback(player, session.profile)
			end
			save(player, true)
		end
		sessions[player] = nil
	end
end

function Data.init()
	local ok, result = pcall(function()
		local s = DataStoreService:GetDataStore(STORE_NAME)
		if RunService:IsStudio() then
			s:GetAsync("probe") -- throws when Studio has no DataStore access
		end
		return s
	end)
	if ok then
		store = result
	elseif RunService:IsStudio() then
		warn("[Data] Saving is OFF in this Studio session. Publish the game and enable Game Settings > Security > Studio Access to API Services to test saving.")
	else
		error(result)
	end
	Net.on("Ready", function(player)
		local profile = Data.get(player)
		if profile then
			Net.send(player, "State", { full = profile })
		end
	end)
end

function Data.start()
	Players.PlayerAdded:Connect(onAdded)
	Players.PlayerRemoving:Connect(onRemoving)
	for _, player in Players:GetPlayers() do
		task.spawn(onAdded, player)
	end
	game:BindToClose(function()
		local waiting = 0
		for player in sessions do
			waiting += 1
			task.spawn(function()
				pcall(onRemoving, player)
				waiting -= 1
			end)
		end
		local deadline = os.clock() + 25
		while waiting > 0 and os.clock() < deadline do
			task.wait(0.1)
		end
	end)
	while true do
		task.wait(0.2)
		flush()
	end
end

return Data
