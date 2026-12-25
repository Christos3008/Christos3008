--!strict
-- Robux purchases. Roblox may call ProcessReceipt more than once for the same purchase, so every receipt is
-- remembered in the profile, and a purchase is only confirmed after the profile has really been saved.
local AdService = game:GetService("AdService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Config = require(ReplicatedStorage.Shared.Config)
local Boards = require(script.Parent.Boards)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Events = require(script.Parent.Events)
local Gifts = require(script.Parent.Gifts)
local Net = require(script.Parent.Net)
local PetService = require(script.Parent.PetService)
local StarPass = require(ReplicatedStorage.Shared.StarPass)
local Stars = require(script.Parent.Stars)
local Wardrobe = require(script.Parent.Wardrobe)

local Store = {}
local MAX_RECEIPTS = 60
local MAX_WAITING = 2 -- bought events that may queue up

-- The golden tag VIPs and Club members wear above their heads.
local function nameTag(player: Player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local old = root:FindFirstChild("VipTag")
	if old then
		old:Destroy()
	end
	local vip, club = Economy.passes[player] and Economy.passes[player].vip, player:GetAttribute("Club")
	if not vip and not club then
		return
	end
	local gui = Instance.new("BillboardGui")
	gui.Name = "VipTag"
	gui.Size = UDim2.fromScale(if vip and club then 6.5 else 4, 1.3)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 4.6, 0)
	gui.MaxDistance = 90
	gui.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = if vip and club then "★ VIP CLUB ★" elseif vip then "★ VIP ★" else "★ CLUB ★"
	label.TextScaled = true
	label.FontFace = Font.fromEnum(Enum.Font.FredokaOne)
	label.TextColor3 = Color3.fromRGB(255, 206, 70)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Color = Color3.fromRGB(80, 44, 10)
	stroke.Parent = label
	label.Parent = gui
	gui.Parent = root
end

local function grantPass(player: Player, key: string)
	Economy.passes[player] = Economy.passes[player] or {}
	Economy.passes[player][key] = true
	player:SetAttribute(`Pass_{key}`, true)
	Economy.refresh(player)
	nameTag(player)
end
local function refreshAll()
	for _, other in Players:GetPlayers() do
		if Data.get(other) then
			Economy.refresh(other)
		end
	end
end

local function owns(player: Player, profile: any, item: any, kind: string): boolean
	if kind == "pass" then
		return player:GetAttribute(`Pass_{item.key}`) == true
	end
	return item.once == true and profile.bought[item.key] == true
end

-- Why this player can't have this item right now, or nil. `them` words it for a gift.
local function problemWith(player: Player, profile: any, item: any, kind: string, gift: boolean?): string?
	local who = if gift then player.DisplayName else "You"
	if owns(player, profile, item, kind) then
		return `{who} already own{if gift then "s" else ""} this.`
	elseif Catalog.sellsLuck(item) and not player:GetAttribute("CanBuyLuck") then
		return if gift then `{who} can't receive this in their region.` else "This isn't available in your region."
	elseif item.zone and profile.bestZone < item.zone then
		return `{who} need{if gift then "s" else ""} to reach {Config.Zones[item.zone].name} first.`
	elseif item.volume and profile.star.level < (item.volume - 1) * StarPass.PER_VOLUME then
		return `{who} need{if gift then "s" else ""} to finish the volume before it first.`
	elseif item.starLevels and profile.star.level + item.starLevels > StarPass.MAX then
		return "There aren't that many Star Pass levels left."
	elseif item.event and Events.waiting() >= MAX_WAITING then
		return "Other events are already waiting. Try again in a few minutes."
	end
	for _, key in item.passes or {} do
		if player:GetAttribute(`Pass_{key}`) then
			return `{who} already own{if gift then "s" else ""} part of this bundle.`
		end
	end
	return nil
end

-- Hands over any item. A purchase can't be refused here any more, so a duplicate becomes gems instead.
local function deliver(player: Player, profile: any, item: any, kind: string)
	if owns(player, profile, item, kind) then
		local gems = item.price * Catalog.DUPLICATE_GEMS
		Economy.addGems(player, gems)
		Net.notify(player, `You already had {item.name}, so you got {gems} gems instead.`, "epic")
		return
	end
	if kind == "pass" then -- a real pass bought by the player is remembered by Roblox; this one is a gift
		profile.passes[item.key] = true
		Data.mark(player, "passes")
		grantPass(player, item.key)
		return
	end
	for _, key in item.passes or {} do
		profile.passes[key] = true
		Data.mark(player, "passes")
		grantPass(player, key)
	end
	if item.gems then
		Economy.addGems(player, item.gems)
	end
	if item.tokens then
		Economy.addTokens(player, item.tokens)
	end
	if item.potions then
		for id in Config.Potions :: any do
			Economy.addPotion(player, id, item.potions)
		end
	end
	for id, count in item.grant or {} do
		Economy.addPotion(player, id, count)
	end
	if item.pet then
		-- Paid pets arrive even if the backpack is full.
		PetService.give(player, profile, { id = item.pet })
	end
	if item.style then
		Wardrobe.give(player, profile, item.style)
	end
	if item.board then
		Boards.give(player, item.board)
	end
	if item.starLevels then
		Stars.addLevels(player, profile, item.starLevels)
	end
	if item.serverLuck then
		Economy.serverLuckUntil = math.max(Economy.serverLuckUntil, os.time()) + item.serverLuck
		workspace:SetAttribute("ServerLuckEnds", Economy.serverLuckUntil)
		refreshAll()
		Net.notifyAll(`{player.DisplayName} gave EVERYONE 2x luck for 15 minutes!`, "epic")
	end
	if item.serverCoins then
		Economy.serverCoinsUntil = math.max(Economy.serverCoinsUntil, os.time()) + item.serverCoins
		workspace:SetAttribute("ServerCoinsEnds", Economy.serverCoinsUntil)
		refreshAll()
		Net.notifyAll(`{player.DisplayName} gave EVERYONE 2x coins for 15 minutes!`, "epic")
	end
	if item.party then
		for _, other in Players:GetPlayers() do
			Economy.addGems(other, item.party)
		end
		Net.notifyAll(`{player.DisplayName} threw a Gem Party: +{item.party} gems for EVERYONE!`, "epic")
	end
	if item.event then
		Events.call(item.event)
		Net.notifyAll(`{player.DisplayName} called a {if item.event == "meteor" then "Titan Meteor" else item.event}!`, "epic")
	end
	if item.once then
		profile.bought[item.key] = true
		Data.mark(player, "bought")
	end
end

Gifts.open = function(player, profile, gift)
	local item, kind = Catalog.find(gift.key)
	if item and kind then
		Net.notify(player, `{gift.from} gave you a present: {item.name}!`, "epic")
		deliver(player, profile, item, kind)
	end
end

local function processReceipt(receipt: any): Enum.ProductPurchaseDecision
	local later = Enum.ProductPurchaseDecision.NotProcessedYet
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	local profile = player and Data.get(player)
	if not player or not profile then
		return later
	end
	local item: any, kind, isGift = nil, "product", false
	for listKind, list in { pass = Catalog.Passes, product = Catalog.Products } :: { [string]: { any } } do
		for _, entry in list do
			if listKind == "product" and entry.id > 0 and entry.id == receipt.ProductId then
				item, kind, isGift = entry, listKind, false
			elseif entry.giftId and entry.giftId > 0 and entry.giftId == receipt.ProductId then
				item, kind, isGift = entry, listKind, true
			end
		end
	end
	if not item then
		warn(`[Store] Unknown product {receipt.ProductId}. Add its id to Catalog.`)
		return later
	end
	if not table.find(profile.receipts, receipt.PurchaseId) then
		local target = if isGift then profile.gifting[item.key] else nil
		if target then
			if not Gifts.send(target.id, { id = receipt.PurchaseId, key = item.key, from = player.DisplayName }) then
				return later
			end
			if Data.get(player) ~= profile or table.find(profile.receipts, receipt.PurchaseId) then
				return later -- left meanwhile; the mailbox ignores a second copy
			end
			profile.gifting[item.key] = nil
		end
		table.insert(profile.receipts, receipt.PurchaseId)
		if #profile.receipts > MAX_RECEIPTS then
			table.remove(profile.receipts, 1)
		end
		if target then
			Net.notify(player, `{target.name} received {item.name}. That was kind!`, "epic")
		else
			deliver(player, profile, item, kind)
			Net.notify(player, `{item.name} received. Thank you!`, "epic")
		end
	end
	return if Data.saveAndWait(player) then Enum.ProductPurchaseDecision.PurchaseGranted else later
end

local function checkClub(player: Player)
	if Catalog.Club.id == "" then
		return
	end
	local ok, status = pcall(function()
		return MarketplaceService:GetUserSubscriptionStatusAsync(player, Catalog.Club.id)
	end)
	if ok and Data.get(player) then
		player:SetAttribute("Club", status.IsSubscribed == true)
		Economy.refresh(player)
		nameTag(player)
	end
end

function Store.init()
	MarketplaceService.ProcessReceipt = processReceipt
	Data.onLoaded(function(player, profile)
		player.CharacterAdded:Connect(function(character)
			character:WaitForChild("HumanoidRootPart", 10)
			nameTag(player)
		end)
		-- Some countries restrict paid random items or trading bought things.
		-- Both are only switched on once Roblox says they are fine for this player.
		task.spawn(function()
			local ok, policy = pcall(function()
				return PolicyService:GetPolicyInfoForPlayerAsync(player)
			end)
			player:SetAttribute("CanBuyLuck", if ok then not policy.ArePaidRandomItemsRestricted else RunService:IsStudio())
			player:SetAttribute("CanTrade", if ok then policy.IsPaidItemTradingAllowed == true else RunService:IsStudio())
		end)
		task.spawn(checkClub, player)
		for key in profile.passes do
			grantPass(player, key)
		end
		for _, pass in Catalog.Passes do
			if pass.id > 0 then
				task.spawn(function()
					local ok, has = pcall(function()
						return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.id)
					end)
					if ok and has then
						grantPass(player, pass.key)
					end
				end)
			end
		end
	end)
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, bought)
		for _, pass in Catalog.Passes do
			if bought and pass.id == passId and pass.id > 0 then
				grantPass(player, pass.key)
				Net.notify(player, `{pass.name} unlocked. Thank you!`, "epic")
			end
		end
	end)
	Players.UserSubscriptionStatusChanged:Connect(function(player, id)
		if id == Catalog.Club.id then
			checkClub(player)
		end
	end)
	Net.on("Buy", function(player, kind, rawKey)
		local key = Net.str(rawKey, 24)
		local profile = Data.get(player)
		local item, itemKind = Catalog.find(key or "")
		if not profile or not item or itemKind ~= kind or item.section == "Ad" then
			return
		end
		local problem = problemWith(player, profile, item, kind :: string)
		if problem then
			Net.notify(player, problem, "bad")
		elseif item.id > 0 and kind == "pass" then
			MarketplaceService:PromptGamePassPurchase(player, item.id)
		elseif item.id > 0 then
			MarketplaceService:PromptProductPurchase(player, item.id)
		elseif RunService:IsStudio() then -- not set up yet: free test in Studio only
			deliver(player, profile, item, kind :: string)
			Net.notify(player, `{item.name} received (free test).`, "epic")
		end
	end)
	Net.on("GiftItem", function(player, rawKey, rawId)
		local key, id = Net.str(rawKey, 24), Net.int(rawId, -1000, 2 ^ 50)
		local profile = Data.get(player)
		local item, kind = Catalog.find(key or "")
		local friend = id and Players:GetPlayerByUserId(id)
		local theirs = friend and Data.get(friend)
		if not profile or not item or not kind or not item.giftId or not friend or not theirs or friend == player then
			return
		end
		local problem = problemWith(friend, theirs, item, kind, true)
		if problem then
			Net.notify(player, problem, "bad")
		elseif item.giftId > 0 then
			-- Saved before the purchase starts, so the gift finds its way even if this server closes.
			profile.gifting[item.key] = { id = friend.UserId, name = friend.DisplayName }
			if Data.saveAndWait(player) then
				MarketplaceService:PromptProductPurchase(player, item.giftId)
			else
				Net.notify(player, "Gifts aren't available right now. Please try again later.", "bad")
			end
		elseif RunService:IsStudio() then
			Gifts.open(friend, theirs, { id = "test", key = item.key, from = player.DisplayName })
		end
	end)
	Net.on("JoinClub", function(player)
		if player:GetAttribute("Club") then
			Net.notify(player, "You're already in the Club. Thank you!", "good")
		elseif Catalog.Club.id ~= "" then
			MarketplaceService:PromptSubscriptionPurchase(player, Catalog.Club.id)
		elseif RunService:IsStudio() and Data.get(player) then
			player:SetAttribute("Club", true)
			Economy.refresh(player)
			nameTag(player)
		end
	end)
	Net.on("WatchAd", function(player)
		local item = Catalog.find("ad")
		if item.id > 0 and Data.get(player) then
			-- The reward itself arrives through ProcessReceipt.
			local ok, problem = pcall(function()
				AdService:ShowRewardedVideoAdAsync(player, AdService:CreateAdRewardFromDevProductId(item.id))
			end)
			if not ok then
				warn(`[Store] Ad failed: {problem}`)
			end
		end
	end)
	Net.on("ClaimFree", function(player)
		local profile = Data.get(player)
		local today = os.time() // 86400
		if not profile then
			return
		end
		if profile.freeDay < today then
			profile.freeDay = today
			Data.mark(player, "freeDay")
			Net.notify(player, `Free gift: {Economy.reward(player, Config.FREE_GIFT)}`, "good")
		end
		if player:GetAttribute("Club") and profile.clubDay < today then
			profile.clubDay = today
			Data.mark(player, "clubDay")
			Net.notify(player, `Club gift: {Economy.reward(player, Catalog.Club.daily)}`, "epic")
		end
	end)
end

function Store.start()
	-- When a server-wide boost ends, everyone's numbers are recalculated by Economy's regular refresh.
	workspace:SetAttribute("ServerLuckEnds", 0)
	workspace:SetAttribute("ServerCoinsEnds", 0)
end

return Store
