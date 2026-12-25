--!strict
-- Hover boards: owning, choosing and riding them. Screens draw the board (Ride); the server only sets the speed.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Boards = require(ReplicatedStorage.Shared.Boards)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Net = require(script.Parent.Net)
local Quests = require(script.Parent.Quests)

local BoardService = {}

local function humanoidOf(player: Player): Humanoid?
	local character = player.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end

-- Riding lifts the character: HipHeight is how far it stands above the ground.
local function setRiding(player: Player, id: string?)
	local humanoid = humanoidOf(player)
	if not humanoid then
		player:SetAttribute("Riding", nil)
		return
	end
	local rest = humanoid:GetAttribute("RestHeight") :: number?
	if not rest then
		rest = humanoid.HipHeight
		humanoid:SetAttribute("RestHeight", rest)
	end
	humanoid.HipHeight = (rest :: number) + (if id then Boards.HOVER else 0)
	player:SetAttribute("Riding", id)
	Economy.refresh(player)
end

function BoardService.stop(player: Player)
	if player:GetAttribute("Riding") then
		setRiding(player, nil)
	end
end

function BoardService.ride(player: Player)
	local profile = Data.get(player)
	if profile and not player:GetAttribute("Riding") then
		setRiding(player, profile.board)
	end
end

function BoardService.give(player: Player, id: string): boolean
	local profile = Data.get(player)
	local board = Boards.ById[id]
	if not profile or not board or profile.boards[id] then
		return false
	end
	profile.boards[id] = true
	profile.board = id
	Data.mark(player, "boards", "board")
	if player:GetAttribute("Riding") then
		setRiding(player, id)
	end
	Net.send(player, "Celebrate", "board", board.name, id)
	return true
end

function BoardService.init()
	Economy.rideSpeed = function(player: Player): number
		local board = Boards.ById[player:GetAttribute("Riding") :: any]
		return if board then board.speed else 1
	end
	Data.onLoaded(function(_, profile)
		profile.boards.drift = true
		if not profile.boards[profile.board] then
			profile.board = "drift"
		end
	end)
	Net.on("Ride", function(player)
		local profile = Data.get(player)
		if profile and not player:GetAttribute("RaidHearts") and not player:GetAttribute("Race") then -- raids are fought on foot, and nobody steps off in a race
			local riding = player:GetAttribute("Riding") ~= nil
			setRiding(player, if riding then nil else profile.board)
			if not riding then
				Quests.track(player, "ride")
			end
		end
	end)
	Net.on("PickBoard", function(player, rawId)
		local id = Net.str(rawId, 16)
		local profile = Data.get(player)
		if profile and id and Boards.ById[id] and profile.boards[id] and not player:GetAttribute("Race") then
			profile.board = id
			Data.mark(player, "board")
			if player:GetAttribute("Riding") then
				setRiding(player, id)
			end
		end
	end)
	Net.on("BuyBoard", function(player, rawId)
		local id = Net.str(rawId, 16)
		local profile = Data.get(player)
		local board = id and Boards.ById[id]
		if not profile or not board or profile.boards[id] or not (board.gems or board.pearls) then
			return
		end
		if Economy.spend(player, if board.gems then "gems" else "pearls", (board.gems or board.pearls) :: number) then
			BoardService.give(player, board.id)
		end
	end)
	local function added(player: Player)
		player.CharacterAdded:Connect(function()
			player:SetAttribute("Riding", nil)
		end)
	end
	Players.PlayerAdded:Connect(added)
	for _, player in Players:GetPlayers() do
		added(player)
	end
end

return BoardService
