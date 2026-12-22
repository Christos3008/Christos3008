--!strict
-- Playing with friends pays: each friend in the server adds coins. The count is an attribute, so clients see it too.
local Players = game:GetService("Players")

local Social = {}
local friends: { [Player]: { [Player]: boolean } } = {}

local function count(player: Player)
	local n = 0
	for _ in friends[player] or {} do
		n += 1
	end
	player:SetAttribute("Friends", n)
end

local function added(player: Player)
	friends[player] = friends[player] or {}
	count(player)
	for _, other in Players:GetPlayers() do
		if other ~= player and friends[other] then
			local ok, yes = pcall(function()
				return player:IsFriendsWithAsync(other.UserId)
			end)
			if ok and yes and friends[player] and friends[other] then -- both are still here
				friends[player][other] = true
				friends[other][player] = true
				count(player)
				count(other)
			end
		end
	end
end

function Social.start()
	Players.PlayerAdded:Connect(added)
	Players.PlayerRemoving:Connect(function(player)
		friends[player] = nil
		for other, list in friends do
			if list[player] then
				list[player] = nil
				count(other)
			end
		end
	end)
	for _, player in Players:GetPlayers() do
		task.spawn(added, player)
	end
end

return Social
