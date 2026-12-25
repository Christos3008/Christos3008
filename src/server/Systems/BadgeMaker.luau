--!strict
-- Hands out Roblox badges. Badges without an id are skipped, and a badge Roblox couldn't hand out is tried again later.
local BadgeService = game:GetService("BadgeService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Badges = require(ReplicatedStorage.Shared.Badges)
local Data = require(script.Parent.Data)

local BadgeMaker = {}
local EVERY = 5
local AGAIN = 120 -- seconds until a failed one is tried again
local failedAt: { [Player]: { [string]: number } } = {}

local function check(player: Player)
	local profile = Data.get(player)
	local mine = failedAt[player] or {}
	failedAt[player] = mine
	for _, badge in Badges.List do
		local id = Badges.Ids[badge.key]
		if not profile or Data.get(player) ~= profile then
			return
		end
		if id and id > 0 and not profile.badges[badge.key] and os.clock() - (mine[badge.key] or -AGAIN) >= AGAIN and badge.done(profile) then
			-- false also means "has it already"
			local ok, problem = pcall(function()
				return BadgeService:AwardBadgeAsync(player.UserId, id)
			end)
			if ok then
				profile.badges[badge.key] = true
			else
				mine[badge.key] = os.clock()
				warn(`[Badges] {badge.key}: {problem}`)
			end
		end
	end
end

function BadgeMaker.init()
	Players.PlayerRemoving:Connect(function(player)
		failedAt[player] = nil
	end)
end

function BadgeMaker.start()
	while true do
		task.wait(EVERY)
		for _, player in Players:GetPlayers() do
			if Data.get(player) then
				check(player)
			end
		end
	end
end

return BadgeMaker
