--!strict
-- Lost stars, achievements, and the tags over players' heads.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Awards = require(ReplicatedStorage.Shared.Awards)
local LostStars = require(ReplicatedStorage.Shared.LostStars)
local Boards = require(script.Parent.Boards)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Net = require(script.Parent.Net)
local PetService = require(script.Parent.PetService)
local Quests = require(script.Parent.Quests)

local Achievements = {}
local MOON_STARS = 90 -- for the Crescent board

local function showTitle(player: Player, profile: any)
	local award = Awards.ById[profile.title]
	player:SetAttribute("Title", if award then award.id else nil)
end

function Achievements.init()
	Data.onLoaded(function(player, profile)
		showTitle(player, profile)
	end)
	Net.on("TakeStar", function(player, rawId)
		local id = Net.str(rawId, 12)
		local star = id and LostStars.ById[id]
		local profile = Data.get(player)
		if not star or not profile or profile.lost[star.id] or star.zone > profile.bestZone then
			return
		end
		if not PetService.near(player, star.position, LostStars.REACH + 10) then
			return
		end
		profile.lost[star.id] = true
		Data.mark(player, "lost")
		local found, gems = LostStars.found(profile.lost), LostStars.gems(star)
		Economy.addGems(player, gems)
		Economy.addMaterial(player, "bits", 3)
		Quests.track(player, "star")
		Net.send(player, "StarTaken", star.id, gems, found)
		if found % LostStars.STEP == 0 then
			Economy.addTokens(player, LostStars.STEP_TOKENS)
			Economy.refresh(player)
			Net.notify(player, `{found} lost stars! +{LostStars.STEP_TOKENS} Star Tokens and {math.round(LostStars.STEP_LUCK * 100)}% more luck forever`, "epic")
		end
		if found >= MOON_STARS then
			Boards.give(player, "moon")
		end
	end)
	Net.on("ClaimAward", function(player, rawId)
		local id = Net.str(rawId, 16)
		local award = id and Awards.ById[id]
		local profile = Data.get(player)
		if not award or not profile or not Awards.ready(profile, award) then
			return
		end
		local tier = (profile.awards[award.id] or 0) + 1
		profile.awards[award.id] = tier
		Data.mark(player, "awards")
		Economy.addGems(player, Awards.GEMS[tier])
		if tier == #award.goals then
			Net.send(player, "Celebrate", "title", award.title, award.id)
			Net.notifyAll(`{player.DisplayName} earned the title "{award.title}"!`, "epic")
			if profile.title == "" then
				profile.title = award.id
				Data.mark(player, "title")
				showTitle(player, profile)
			end
		end
	end)
	Net.on("WearTitle", function(player, rawId)
		local id = Net.str(rawId, 16)
		local award = id and Awards.ById[id]
		local profile = Data.get(player)
		if award and profile and (profile.awards[award.id] or 0) >= #award.goals then
			profile.title = if profile.title == award.id then "" else award.id
			Data.mark(player, "title")
			showTitle(player, profile)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		player:SetAttribute("Title", nil)
	end)
end

function Achievements.start()
	while true do
		task.wait(3)
		for player in Quests.tallied do
			Data.mark(player, "tally", "broken")
		end
		table.clear(Quests.tallied)
	end
end

return Achievements
