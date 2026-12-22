--!strict
-- The Star Pass: collects stars from everything a player does and hands out the rewards.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarPass = require(ReplicatedStorage.Shared.StarPass)
local Styles = require(ReplicatedStorage.Shared.Styles)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Net = require(script.Parent.Net)
local PetService = require(script.Parent.PetService)
local Quests = require(script.Parent.Quests)
local Wardrobe = require(script.Parent.Wardrobe)

local Stars = {}

local function levelUp(player: Player, profile: any)
	Data.mark(player, "star")
	Net.notify(player, `Star Pass level {profile.star.level}! Your reward is waiting.`, "epic")
end
function Stars.add(player: Player, amount: number)
	local profile = Data.get(player)
	if not profile or profile.star.level >= StarPass.MAX or amount <= 0 then
		return
	end
	local star = profile.star
	local before = star.level
	star.stars += amount
	while star.level < StarPass.MAX and star.stars >= StarPass.needed(star.level) do
		star.stars -= StarPass.needed(star.level)
		star.level += 1
	end
	Data.mark(player, "star")
	if star.level > before then
		levelUp(player, profile)
	end
end
function Stars.addLevels(player: Player, profile: any, count: number)
	profile.star.level = math.min(StarPass.MAX, profile.star.level + count)
	levelUp(player, profile)
end

local function claim(player: Player)
	local profile = Data.get(player)
	if not profile then
		return
	end
	local star = profile.star
	local total = { gems = 0, tokens = 0 }
	local extra = {}
	local count = 0
	local function pay(reward: StarPass.Reward)
		count += 1
		total.gems += reward.gems or 0
		total.tokens += reward.tokens or 0
		if reward.potion then
			Economy.addPotion(player, reward.potion, 1)
			extra.potions = (extra.potions or 0) + 1
		end
		if reward.style and Wardrobe.give(player, profile, reward.style) then
			Net.notify(player, `New style: {Styles.ById[reward.style].name}!`, "epic")
		end
		if reward.pet then
			PetService.give(player, profile, { id = reward.pet })
			Net.notifyAll(`{player.DisplayName} earned the {reward.pet} from the Star Pass!`, "epic")
		end
	end
	while star.free < star.level do
		star.free += 1
		pay(StarPass.Free[star.free])
	end
	for volume, def in StarPass.Volumes do
		if profile.bought[def.key] then
			while star.gold[volume] < StarPass.goldOpen(star.level, volume) do
				star.gold[volume] += 1
				pay(StarPass.Gold[(volume - 1) * StarPass.PER_VOLUME + star.gold[volume]])
			end
		end
	end
	if count == 0 then
		return
	end
	Data.mark(player, "star")
	Economy.addGems(player, total.gems)
	Economy.addTokens(player, total.tokens)
	local text = `{count} Star Pass reward{if count == 1 then "" else "s"}: +{total.gems} 💎`
	if total.tokens > 0 then
		text ..= `, +{total.tokens} Star Tokens`
	end
	if extra.potions then
		text ..= `, {extra.potions} potion{if extra.potions == 1 then "" else "s"}`
	end
	Net.notify(player, text, "good")
end

function Stars.init()
	Quests.onAction = function(player, kind, amount)
		local each = (StarPass.Stars :: any)[kind]
		if each then
			-- Rebirths and islands are reported as totals, without an amount.
			Stars.add(player, each * (if kind == "rebirth" or kind == "zone" then 1 else amount))
		end
	end
	Net.on("ClaimStars", claim)
end

function Stars.start()
	while true do
		task.wait(60)
		for _, player in Players:GetPlayers() do
			Stars.add(player, StarPass.Stars.minute)
		end
	end
end

return Stars
