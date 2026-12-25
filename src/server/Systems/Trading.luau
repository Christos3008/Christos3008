--!strict
-- Two-player trading. Any change un-readies both sides, and everything is re-checked at the moment of the swap.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Net = require(script.Parent.Net)
local PetService = require(script.Parent.PetService)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Pets = require(ReplicatedStorage.Shared.Pets)

local Trading = {}
local MAX_PETS = 12
local COUNTDOWN = 5

type Side = { player: Player, pets: { string }, gems: number, ready: boolean }
type Trade = { a: Side, b: Side, version: number, closed: boolean }
local trades: { [Player]: Trade } = {}
local requests: { [Player]: { [Player]: number } } = {} -- requests[to][from] = time sent

local function describe(side: Side): any
	local profile = Data.get(side.player)
	local pets = {}
	for _, uid in side.pets do
		local pet = profile and profile.pets[uid]
		if pet then
			table.insert(pets, { uid = uid, id = pet.id, v = pet.v, m = pet.m, lv = pet.lv })
		end
	end
	return { name = side.player.DisplayName, pets = pets, gems = side.gems, ready = side.ready }
end
local function push(trade: Trade, countdown: number?)
	Net.send(trade.a.player, "Trade", { me = describe(trade.a), them = describe(trade.b), countdown = countdown })
	Net.send(trade.b.player, "Trade", { me = describe(trade.b), them = describe(trade.a), countdown = countdown })
end
local function close(trade: Trade, message: string?, style: string?)
	if trade.closed then
		return
	end
	trade.closed = true
	trade.version += 1
	for _, side in { trade.a, trade.b } do
		trades[side.player] = nil
		if side.player.Parent == Players then
			Net.send(side.player, "Trade", nil)
			if message then
				Net.notify(side.player, message, style)
			end
		end
	end
end
local function mySide(player: Player): (Trade?, Side?)
	local trade = trades[player]
	if not trade then
		return nil, nil
	end
	return trade, if trade.a.player == player then trade.a else trade.b
end
local function changed(trade: Trade)
	trade.version += 1
	trade.a.ready = false
	trade.b.ready = false
	push(trade)
end

local function problemWith(giver: Side, receiver: Side): string?
	local from, to = Data.get(giver.player), Data.get(receiver.player)
	if not from or not to then
		return "Someone left."
	end
	for _, uid in giver.pets do
		local pet = from.pets[uid]
		if not pet or pet.lock or pet.out or Pets.isPaid(pet.id) then
			return "A traded pet is no longer available."
		end
	end
	if from.gems < giver.gems then
		return `{giver.player.DisplayName} doesn't have enough gems.`
	end
	if PetService.count(to) - #receiver.pets + #giver.pets > Economy.stats(receiver.player).storage then
		return `{receiver.player.DisplayName}'s backpack is too full.`
	end
	return nil
end

local function complete(trade: Trade)
	local problem = problemWith(trade.a, trade.b) or problemWith(trade.b, trade.a)
	if problem then
		close(trade, `Trade cancelled: {problem}`, "bad")
		return
	end
	-- No yields from here to the end, so the swap can't be interrupted half way.
	local function pull(side: Side): ({ Formulas.Pet }, boolean)
		local profile = Data.get(side.player)
		local moved, teamChanged = {}, false
		for _, uid in side.pets do
			table.insert(moved, profile.pets[uid])
			teamChanged = PetService.take(side.player, profile, uid) or teamChanged
		end
		profile.gems -= side.gems
		return moved, teamChanged
	end
	local fromA, teamA = pull(trade.a)
	local fromB, teamB = pull(trade.b)
	local function put(side: Side, pets: { Formulas.Pet }, gems: number, teamChanged: boolean)
		local profile = Data.get(side.player)
		for _, pet in pets do
			PetService.give(side.player, profile, pet)
		end
		profile.gems += gems
		Data.mark(side.player, "gems")
		if teamChanged then
			PetService.teamChanged(side.player, profile)
		end
	end
	put(trade.a, fromB, trade.b.gems, teamA)
	put(trade.b, fromA, trade.a.gems, teamB)
	local a, b = trade.a.player, trade.b.player
	close(trade, "🤝 Trade complete!", "epic")
	Data.saveNow(a)
	Data.saveNow(b)
end

function Trading.init()
	PetService.isTrading = function(player)
		return trades[player] ~= nil
	end
	Net.on("TradeRequest", function(player, rawId)
		local id = Net.int(rawId, -1000, 2 ^ 50)
		local other = id and Players:GetPlayerByUserId(id)
		if not other or other == player or not Data.get(player) then
			return
		end
		-- Gems can be bought, and some countries don't allow trading bought things.
		if not player:GetAttribute("CanTrade") or not other:GetAttribute("CanTrade") then
			Net.notify(player, "Trading isn't available for one of you, because of the rules in your region.", "bad")
			return
		end
		local theirs = Data.get(other)
		if not theirs or not theirs.settings.trades or trades[other] or trades[player] then
			Net.notify(player, `{other.DisplayName} can't trade right now.`, "bad")
			return
		end
		requests[other] = requests[other] or {}
		requests[other][player] = os.clock()
		Net.send(other, "TradeAsk", player.UserId, player.DisplayName)
		Net.notify(player, `Trade request sent to {other.DisplayName}.`, "info")
	end)
	Net.on("TradeRespond", function(player, rawId, accept)
		local id = Net.int(rawId, -1000, 2 ^ 50)
		local other = id and Players:GetPlayerByUserId(id)
		local mine = requests[player]
		local sent = other and mine and mine[other]
		if not other or not sent then
			return
		end
		mine[other] = nil
		if accept ~= true then
			Net.notify(other, `{player.DisplayName} declined the trade.`, "bad")
			return
		end
		if os.clock() - sent > 30 or trades[player] or trades[other] or not Data.get(other) or not Data.get(player) then
			Net.notify(player, "That trade request expired.", "bad")
			return
		end
		local trade: Trade = {
			a = { player = other, pets = {}, gems = 0, ready = false },
			b = { player = player, pets = {}, gems = 0, ready = false },
			version = 0,
			closed = false,
		}
		trades[player] = trade
		trades[other] = trade
		push(trade)
	end)
	Net.on("TradePet", function(player, rawUid)
		local uid = Net.str(rawUid, 16)
		local trade, side = mySide(player)
		local profile = Data.get(player)
		if not uid or not trade or not side or not profile then
			return
		end
		local at = table.find(side.pets, uid)
		if at then
			table.remove(side.pets, at)
		else
			local pet = profile.pets[uid]
			if pet and Pets.isPaid(pet.id) then
				Net.notify(player, "Pets from the store can't be traded.", "bad")
				return
			end
			if not pet or pet.lock or pet.out or #side.pets >= MAX_PETS then
				return
			end
			table.insert(side.pets, uid)
		end
		changed(trade)
	end)
	Net.on("TradeGems", function(player, rawAmount)
		local trade, side = mySide(player)
		local profile = Data.get(player)
		local amount = profile and Net.int(rawAmount, 0, profile.gems)
		if trade and side and amount then
			side.gems = amount
			changed(trade)
		end
	end)
	Net.on("TradeReady", function(player, ready)
		local trade, side = mySide(player)
		if not trade or not side or typeof(ready) ~= "boolean" then
			return
		end
		side.ready = ready
		trade.version += 1
		local version = trade.version
		if trade.a.ready and trade.b.ready then
			-- Both sides see the final offer for a few seconds and can still back out.
			push(trade, COUNTDOWN)
			task.delay(COUNTDOWN, function()
				if not trade.closed and trade.version == version then
					complete(trade)
				end
			end)
		else
			push(trade)
		end
	end)
	Net.on("TradeCancel", function(player)
		local trade = trades[player]
		if trade then
			close(trade, "Trade cancelled.", "bad")
		end
	end)
	local function leave(player: Player)
		local trade = trades[player]
		if trade then
			close(trade, "Trade cancelled: someone left.", "bad")
		end
		requests[player] = nil
		for _, from in requests do
			from[player] = nil
		end
	end
	Data.onLeaving(leave)
	Players.PlayerRemoving:Connect(leave)
end

return Trading
