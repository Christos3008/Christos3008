--!strict
-- Main quest line, daily quests, login streak, playtime gifts, index milestones and codes.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Awards = require(ReplicatedStorage.Shared.Awards)
local Charms = require(ReplicatedStorage.Shared.Charms)
local Config = require(ReplicatedStorage.Shared.Config)
local Fish = require(ReplicatedStorage.Shared.Fish)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local LostStars = require(ReplicatedStorage.Shared.LostStars)
local Race = require(ReplicatedStorage.Shared.Race)
local Trips = require(ReplicatedStorage.Shared.Trips)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Net = require(script.Parent.Net)

local Quests = {}
Quests.givePet = function(_player: Player, _id: string): boolean -- replaced by PetService
	return false
end
local TALLIED = {} -- actions that achievements count over a lifetime
for _, award in Awards.List do
	if award.tally then
		TALLIED[award.tally] = true
	end
end
local STREAK_PETS = { [7] = "Lucky Cat", [14] = "Birthday Bear" }
local joinedAt: { [Player]: number } = {}
local giftsClaimed: { [Player]: { [number]: boolean } } = {}

local function today(): number
	return os.time() // 86400
end

local function total(profile: any, kind: string): number
	if kind == "zone" then
		return profile.bestZone
	elseif kind == "rebirth" then
		return profile.rebirths
	elseif kind == "index" then
		return Formulas.indexCount(profile.index)
	elseif kind == "equipped" then
		return #profile.equipped
	elseif kind == "machines" then
		local n = 0
		for _ in profile.machines do
			n += 1
		end
		return n
	elseif kind == "mastery" then
		return Formulas.totalStars(profile.mastery)
	elseif kind == "fishkinds" then
		return Fish.found(profile.fish)
	elseif kind == "stars" then
		return LostStars.found(profile.lost)
	elseif kind == "medals" then
		return Race.total(profile.races)
	elseif kind == "cards" then
		return Trips.cards(profile.cards)
	elseif kind == "charms" then
		return Charms.levels(profile)
	elseif kind == "chest" then
		local n = 0
		for _ in profile.chests do
			n += 1
		end
		return n
	end
	return 0
end

local function syncTotal(player: Player, profile: any)
	local quest = Config.MainQuests[profile.main] :: any
	if quest and quest.total then
		-- Never goes down, so a rebirth can't undo progress that was already shown.
		local value = math.min(quest.goal, math.max(profile.mainProgress, total(profile, quest.kind)))
		if value ~= profile.mainProgress then
			profile.mainProgress = value
			Data.mark(player, "mainProgress")
		end
	end
end

Quests.tallied = {} :: { [Player]: boolean }
Quests.onAction = function(_player: Player, _kind: string, _amount: number) end -- replaced by Stars

-- Every system reports actions here.
function Quests.track(player: Player, kind: string, amount: number?)
	local profile = Data.get(player)
	if not profile then
		return
	end
	local count = amount or 1
	Quests.onAction(player, kind, count)
	if count > 0 and TALLIED[kind] then
		profile.tally[kind] = (profile.tally[kind] or 0) + count
		Quests.tallied[player] = true -- sent to the player now and then, not with every hit
	end
	local quest = Config.MainQuests[profile.main] :: any
	if quest and quest.kind == kind and not quest.total and profile.mainProgress < quest.goal then
		profile.mainProgress = math.min(quest.goal, profile.mainProgress + count)
		Data.mark(player, "mainProgress")
	end
	syncTotal(player, profile)
	for _, slot in profile.daily.quests do
		local def = Config.DailyQuests[slot.id]
		if def and def.kind == kind and slot.progress < def.goal then
			slot.progress = math.min(def.goal, slot.progress + count)
			Data.mark(player, "daily")
		end
	end
end

local function rollDaily(player: Player, profile: any)
	if profile.daily.day == today() then
		return
	end
	local rng = Random.new(player.UserId % 1_000_000 + today())
	local pool = {}
	for id in Config.DailyQuests do
		table.insert(pool, id)
	end
	local quests = {}
	for _ = 1, 3 do
		local id = table.remove(pool, rng:NextInteger(1, #pool)) :: number
		table.insert(quests, { id = id, progress = 0, claimed = false })
	end
	profile.daily = { day = today(), quests = quests }
	Data.mark(player, "daily")
end

function Quests.init()
	Data.onLoaded(function(player, profile)
		joinedAt[player] = joinedAt[player] or os.time()
		giftsClaimed[player] = giftsClaimed[player] or {}
		player:SetAttribute("JoinedAt", joinedAt[player])
		rollDaily(player, profile)
		syncTotal(player, profile)
	end)
	Net.on("ClaimMain", function(player)
		local profile = Data.get(player)
		local quest = profile and Config.MainQuests[profile.main] :: any
		if not quest or profile.mainProgress < quest.goal then
			return
		end
		profile.main += 1
		profile.mainProgress = 0
		Data.mark(player, "main", "mainProgress")
		Quests.onAction(player, "main", 1)
		Net.notify(player, `Quest complete! {Economy.reward(player, quest)}`, "good")
		syncTotal(player, profile)
	end)
	Net.on("ClaimDaily", function(player, rawSlot)
		local slot = Net.int(rawSlot, 1, 3)
		local profile = Data.get(player)
		local entry = profile and slot and profile.daily.quests[slot]
		local def = entry and Config.DailyQuests[entry.id]
		if not def or entry.claimed or entry.progress < def.goal then
			return
		end
		entry.claimed = true
		Quests.onAction(player, "daily", 1)
		Data.mark(player, "daily")
		Net.notify(player, `Daily quest done! {Economy.reward(player, def)}`, "good")
	end)
	Net.on("ClaimStreak", function(player)
		local profile = Data.get(player)
		if not profile or profile.streak.day >= today() then
			return
		end
		local count = if profile.streak.day == today() - 1 then profile.streak.count + 1 else 1
		profile.streak = { day = today(), count = count }
		Data.mark(player, "streak")
		Quests.onAction(player, "streak", 1)
		local reward = Config.DailyRewards[(count - 1) % #Config.DailyRewards + 1]
		if Economy.passes[player] and Economy.passes[player].vip then
			Economy.addGems(player, 50)
		end
		local pet = STREAK_PETS[count]
		if pet and Quests.givePet(player, pet) then
			Net.notify(player, `{count} days in a row! You received {pet}!`, "epic")
		end
		Net.notify(player, `Day {count} reward! {Economy.reward(player, reward)}`, "good")
	end)
	Net.on("ClaimGift", function(player, rawIndex)
		local index = Net.int(rawIndex, 1, #Config.Gifts)
		local claimed = giftsClaimed[player]
		if not index or not claimed or claimed[index] or not Data.get(player) then
			return
		end
		local gift = Config.Gifts[index]
		if os.time() - joinedAt[player] < gift.minutes * 60 then
			return
		end
		claimed[index] = true
		player:SetAttribute(`Gift{index}`, true)
		Net.notify(player, `Gift opened! {Economy.reward(player, gift)}`, "good")
	end)
	Net.on("ClaimIndex", function(player)
		local profile = Data.get(player)
		local milestone = profile and Config.IndexMilestones[profile.indexClaimed + 1]
		if not milestone or Formulas.indexCount(profile.index) < milestone then
			return
		end
		profile.indexClaimed += 1
		Data.mark(player, "indexClaimed")
		Economy.addGems(player, milestone * Config.INDEX_GEMS)
		Economy.addTokens(player, 2)
		Economy.refresh(player)
		Net.notify(player, `Index milestone! +{milestone * Config.INDEX_GEMS} 💎, +2 Star Tokens, +{Config.INDEX_POWER * 100}% power and +{Config.INDEX_LUCK * 100}% luck forever`, "epic")
	end)
	Net.on("Redeem", function(player, rawCode)
		local text = Net.str(rawCode, 32)
		local profile = Data.get(player)
		if not text or not profile then
			return
		end
		local code = string.upper((string.gsub(text, "%s", "")))
		local reward = (Config.Codes :: any)[code]
		if not reward then
			Net.notify(player, "That code doesn't exist.", "bad")
		elseif profile.codes[code] then
			Net.notify(player, "You already used that code.", "bad")
		else
			profile.codes[code] = true
			Data.mark(player, "codes")
			Net.notify(player, `Code redeemed! {Economy.reward(player, reward)}`, "good")
		end
	end)
	Net.on("Setting", function(player, key, value)
		local profile = Data.get(player)
		if not profile or typeof(key) ~= "string" then
			return
		end
		local now = profile.settings[key]
		if typeof(now) == "number" then -- a rarity tier: 0 is off
			value = Net.int(value, 0, 9)
		end
		if now ~= nil and typeof(value) == typeof(now) then
			profile.settings[key] = value
			Data.mark(player, "settings")
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		joinedAt[player] = nil
		giftsClaimed[player] = nil
	end)
end

function Quests.start()
	while true do
		task.wait(30)
		for _, player in Players:GetPlayers() do
			local profile = Data.get(player)
			if profile then
				rollDaily(player, profile)
			end
		end
	end
end

return Quests
