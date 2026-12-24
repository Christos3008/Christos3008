--!strict
-- Global top-10 boards in the hub, refreshed every two minutes.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Format = require(ReplicatedStorage.Shared.Format)
local Data = require(script.Parent.Data)

local Leaderboards = {}
local BOARDS = {
	{ name = "Coins", key = "Top_Coins_v1", read = "lifetimeCoins" },
	{ name = "Rarest", key = "Top_Rarest_v1", read = "bestPull" },
	{ name = "Rolls", key = "Top_Hatches_v1", read = "hatched" },
	{ name = "Rebirths", key = "Top_Rebirths_v1", read = "rebirths" },
}
-- Ordered stores only hold integers, and coins outgrow them, so values are stored on a log scale.
function Leaderboards.encode(value: number): number
	return math.floor(math.log10(value + 1) * 1e12)
end
function Leaderboards.decode(value: number): number
	return 10 ^ (value / 1e12) - 1
end

local function valueOf(profile: any, board: any): number
	local value = profile[board.read]
	return if type(value) == "table" then value.x else value
end

local names: { [string]: string } = {}
local function nameOf(userId: string): string
	if not names[userId] then
		local ok, result = pcall(function()
			return Players:GetNameFromUserIdAsync(tonumber(userId) :: number)
		end)
		names[userId] = if ok then result else "Player"
	end
	return names[userId]
end

local function refresh(board: any)
	local rows = {}
	if Data.isLive() then
		local store = DataStoreService:GetOrderedDataStore(board.key)
		for _, player in Players:GetPlayers() do
			local profile = Data.get(player)
			if profile and valueOf(profile, board) > 0 then
				pcall(function()
					store:SetAsync(tostring(player.UserId), Leaderboards.encode(valueOf(profile, board)))
				end)
			end
		end
		local ok, page = pcall(function()
			return store:GetSortedAsync(false, 10):GetCurrentPage()
		end)
		if not ok then
			return
		end
		for _, entry in page do
			table.insert(rows, { name = nameOf(entry.key), value = Leaderboards.decode(entry.value) })
		end
	else
		for _, player in Players:GetPlayers() do
			local profile = Data.get(player)
			if profile then
				table.insert(rows, { name = player.DisplayName, value = valueOf(profile, board) })
			end
		end
		table.sort(rows, function(a, b)
			return a.value > b.value
		end)
	end
	local list = (workspace :: any).Map.Hub.Boards[board.name].Gui.List
	for i = 1, 10 do
		local row = rows[i]
		local label = list[`Row{i}`]
		label.Player.Text = if row then `{i}. {row.name}` else `{i}.`
		label.Value.Text = if not row then "" elseif board.name == "Rarest" then Format.oneIn(row.value) else Format.number(math.round(row.value))
	end
end

function Leaderboards.start()
	task.wait(10)
	while true do
		for _, board in BOARDS do
			task.spawn(refresh, board)
		end
		task.wait(120)
	end
end

return Leaderboards
