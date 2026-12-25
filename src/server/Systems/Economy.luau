--!strict
-- The only place currencies change, plus the cached multiplier stats for each player.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Format = require(ReplicatedStorage.Shared.Format)
local Charms = require(ReplicatedStorage.Shared.Charms)
local Config = require(ReplicatedStorage.Shared.Config)
local Data = require(script.Parent.Data)
local Net = require(script.Parent.Net)

local Economy = {}
Economy.passes = {} :: { [Player]: { [string]: boolean } }
Economy.weather = nil :: any
Economy.serverLuckUntil = 0
Economy.serverCoinsUntil = 0
Economy.rideSpeed = function(_player: Player): number -- replaced by Boards
	return 1
end
Economy.raceSpeed = function(_player: Player): number? -- replaced by Races
	return nil
end
Economy.onPotion = function(_player: Player) end -- replaced by Progression

local cache: { [Player]: { stats: Formulas.Stats, power: number } } = {}

-- Roblox's own subscription (called Premium for a long time).
local function subscriber(player: Player): boolean
	local ok, plus = pcall(function()
		return (player :: any).HasRobloxSubscription
	end)
	return player.MembershipType == Enum.MembershipType.Premium or (ok and plus == true)
end

local function compute(player: Player, profile: any)
	player:SetAttribute("Subscriber", subscriber(player))
	local stats = Formulas.stats(profile, {
		passes = Economy.passes[player] or {},
		weather = Economy.weather,
		now = os.time(),
		serverLuck = Economy.serverLuckUntil > os.time(),
		serverCoins = Economy.serverCoinsUntil > os.time(),
		premium = player:GetAttribute("Subscriber") == true,
		club = player:GetAttribute("Club") == true,
		friends = player:GetAttribute("Friends") :: number?,
	})
	local entry = { stats = stats, power = Formulas.teamPower(profile, stats) }
	cache[player] = entry
	player:SetAttribute("Power", entry.power)
	return entry
end
-- Call after anything that affects multipliers or the equipped team.
function Economy.refresh(player: Player)
	local profile = Data.get(player)
	if profile then
		local stats = compute(player, profile).stats
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = Economy.raceSpeed(player) or stats.speed * Economy.rideSpeed(player)
		end
	end
end
function Economy.stats(player: Player): Formulas.Stats
	return (cache[player] or compute(player, Data.get(player))).stats
end
function Economy.power(player: Player): number
	return (cache[player] or compute(player, Data.get(player))).power
end

local function board(player: Player, profile: any)
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		(stats :: any).Coins.Value = Format.number(profile.coins);
		(stats :: any).Rebirths.Value = profile.rebirths
	end
end
Economy.updateBoard = board

function Economy.addCoins(player: Player, amount: number)
	local profile = Data.get(player)
	if profile and amount > 0 then
		profile.coins += amount
		profile.lifetimeCoins += amount
		Data.mark(player, "coins")
		board(player, profile)
	end
end
function Economy.addGems(player: Player, amount: number)
	local profile = Data.get(player)
	if profile and amount > 0 then
		profile.gems += math.floor(amount)
		Data.mark(player, "gems")
	end
end
-- currency: "coins" | "gems" | "tokens" | "shards" | "pearls". Returns false and explains if the player can't afford it.
function Economy.spend(player: Player, currency: string, amount: number): boolean
	local profile = Data.get(player)
	if not profile or amount ~= amount or amount < 0 then
		return false
	end
	if profile[currency] < amount then
		local label = if currency == "tokens" then "Star Tokens" elseif currency == "shards" then "Boss Shards" else currency
		Net.notify(player, `You need {Format.number(math.ceil(amount - profile[currency]))} more {label}.`, "bad")
		return false
	end
	profile[currency] -= amount
	Data.mark(player, currency)
	board(player, profile)
	return true
end
function Economy.addTokens(player: Player, amount: number)
	local profile = Data.get(player)
	if profile and amount > 0 then
		profile.tokens += math.floor(amount)
		Data.mark(player, "tokens")
	end
end
function Economy.addPearls(player: Player, amount: number)
	local profile = Data.get(player)
	if profile and amount > 0 then
		profile.pearls += math.floor(amount)
		Data.mark(player, "pearls")
	end
end
-- what charms are forged from (see Charms.Materials)
function Economy.addMaterial(player: Player, id: string, amount: number)
	local profile = Data.get(player)
	if profile and amount > 0 and Charms.Material[id] then
		profile.mats[id] = (profile.mats[id] or 0) + math.floor(amount)
		Data.mark(player, "mats")
	end
end
function Economy.addPotion(player: Player, id: string, count: number)
	local profile = Data.get(player)
	if profile and (Config.Potions :: any)[id] then
		profile.potions[id] = (profile.potions[id] or 0) + count
		Data.mark(player, "potions")
	end
end
-- Pays a { gems, potion } reward table and returns its description.
function Economy.reward(player: Player, reward: any): string
	local parts = {}
	if reward.gems then
		Economy.addGems(player, reward.gems)
		table.insert(parts, `+{reward.gems} 💎`)
	end
	if reward.potion then
		Economy.addPotion(player, reward.potion, 1)
		local potion = (Config.Potions :: any)[reward.potion]
		table.insert(parts, `{potion.icon} {potion.name}`)
	end
	if reward.tokens then
		Economy.addTokens(player, reward.tokens)
		table.insert(parts, `+{reward.tokens} Star Tokens`)
	end
	return table.concat(parts, "  ")
end

function Economy.init()
	Data.onLoaded(function(player, profile)
		if not player:FindFirstChild("leaderstats") then
			local folder = Instance.new("Folder")
			folder.Name = "leaderstats"
			local coins = Instance.new("StringValue")
			coins.Name = "Coins"
			coins.Parent = folder
			local rebirths = Instance.new("IntValue")
			rebirths.Name = "Rebirths"
			rebirths.Parent = folder
			folder.Parent = player
		end
		board(player, profile)
		compute(player, profile)
	end)
	Net.on("UsePotion", function(player, rawId)
		local id = Net.str(rawId, 16)
		local profile = Data.get(player)
		local potion = id and (Config.Potions :: any)[id]
		if not profile or not potion or (profile.potions[id] or 0) < 1 then
			return
		end
		profile.potions[id] -= 1
		profile.boosts[id] = math.max(profile.boosts[id] or 0, os.time()) + math.floor(potion.seconds * Economy.stats(player).potion)
		Data.mark(player, "potions", "boosts")
		Economy.refresh(player)
		Economy.onPotion(player)
		Net.notify(player, `{potion.icon} {potion.text} active!`, "good")
	end)
	Players.PlayerRemoving:Connect(function(player)
		task.defer(function()
			cache[player] = nil
			Economy.passes[player] = nil
		end)
	end)
end

function Economy.start()
	-- Potions expire on their own, so re-check multipliers regularly.
	while true do
		task.wait(2)
		for _, player in Players:GetPlayers() do
			if Data.get(player) then
				Economy.refresh(player)
			end
		end
	end
end

return Economy
