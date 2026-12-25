-- The Robux store. Items without an id are hidden in live servers and free to test in Studio.
local AdService = game:GetService("AdService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Config = require(ReplicatedStorage.Shared.Config)
local StarPass = require(ReplicatedStorage.Shared.StarPass)
local Art = require(script.Parent.Art)
local Kit = require(script.Parent.Kit)
local State = require(script.Parent.State)

local StorePanel = {}
local C = Kit.Colors
local LEFT = Enum.TextXAlignment.Left
local ROBUX = utf8.char(0xE002)
local player = Players.LocalPlayer
local TABS = {
	{ "Featured", "gift", C.gold },
	{ "Club", "crown", C.red },
	{ "Pets", "paw", C.pink },
	{ "Luck", "clover", C.green },
	{ "Passes", "crown", C.purple },
	{ "Gems", "gem", C.blue },
	{ "Boosts", "potionCoins", C.teal },
	{ "Server", "island", C.blue },
}
local prices = {} -- [id] = real price from Roblox
local buttons = {} -- refreshed when something is bought
local picker

local function owned(kind, item)
	return if kind == "pass" then player:GetAttribute(`Pass_{item.key}`) == true else item.once and State.profile.bought[item.key] == true
end
StorePanel.owned = owned
-- Can this player be offered the item at all?
local function visible(item)
	return (item.id > 0 or RunService:IsStudio()) and (not Catalog.sellsLuck(item) or player:GetAttribute("CanBuyLuck") == true)
end
StorePanel.visible = visible
local function offered(item) -- also at the right point of the game, and not a bundle of things they partly own
	if not visible(item) or owned("product", item) or (item.zone and State.profile.bestZone < item.zone) then
		return false
	end
	for _, key in item.passes or {} do
		if player:GetAttribute(`Pass_{key}`) then
			return false
		end
	end
	return true
end
local function clubOpen()
	return Catalog.Club.id ~= "" or RunService:IsStudio()
end
local function any(test)
	for _, list in { Catalog.Passes, Catalog.Products } do
		for _, item in list do
			if item.section ~= "Ad" and visible(item) and test(item) then
				return true
			end
		end
	end
	return false
end
function StorePanel.sellsLuck()
	return any(function(item)
		return item.luck == true
	end)
end
function StorePanel.available()
	return clubOpen() or any(function()
		return true
	end)
end

-- Real prices come from Roblox, so changing one on the dashboard never leaves a wrong number here.
local function fetchPrice(id, info, done)
	if prices[id] then
		return
	end
	task.spawn(function()
		local ok, result = pcall(function()
			return MarketplaceService:GetProductInfo(id, info)
		end)
		if ok and result and result.PriceInRobux then
			prices[id] = result.PriceInRobux
			done()
		end
	end)
end
local function priceText(kind, item)
	if owned(kind, item) then
		return "Owned"
	elseif item.id == 0 then
		return `TEST  {ROBUX}{item.price}`
	end
	return if prices[item.id] then `{ROBUX} {prices[item.id]}` else `{ROBUX} ...`
end
function StorePanel.buyButton(parent, kind, item, size, pos, anchor)
	local button = Kit.button(parent, {
		text = priceText(kind, item),
		color = C.green,
		height = 21,
		size = size,
		pos = pos,
		anchor = anchor,
		onClick = function()
			if not owned(kind, item) then
				State.fire("Buy", kind, item.key)
			end
		end,
	})
	local function refresh()
		if button.frame.Parent then
			button.set(priceText(kind, item), not owned(kind, item))
		end
	end
	table.insert(buttons, refresh)
	if item.id > 0 then
		fetchPrice(item.id, if kind == "pass" then Enum.InfoType.GamePass else Enum.InfoType.Product, refresh)
	end
	return button
end
local buyButton = StorePanel.buyButton

-- Choose who gets a present.
local function openPicker(item)
	picker = picker or Kit.screen("GiftPicker", 12)
	Kit.clear(picker)
	local dim = Kit.make("TextButton", { Name = "Dim", Text = "", AutoButtonColor = false, BackgroundColor3 = C.ink, BackgroundTransparency = 0.35, Size = UDim2.fromScale(1, 1) }, picker)
	local box = Kit.window(dim, C.pink, { Name = "Box", Active = true, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(460, 440) })
	Kit.icon(box, "gift", { size = UDim2.fromOffset(96, 96), pos = UDim2.fromOffset(-26, -32), rotation = -8 })
	Kit.label(box, { text = `Give {item.name}`, height = 26, size = UDim2.new(1, -90, 0, 36), pos = UDim2.fromOffset(66, 12), align = LEFT })
	Kit.label(box, {
		text = if item.giftId > 0 then `Price: {ROBUX} {prices[item.giftId] or "..."}` else `TEST  {ROBUX}{item.price}`,
		height = 17,
		color = C.gold,
		size = UDim2.new(1, -90, 0, 22),
		pos = UDim2.fromOffset(66, 46),
		align = LEFT,
	})
	local list = Kit.scroll(box, { size = UDim2.new(1, -28, 1, -154), pos = UDim2.fromOffset(14, 78), gap = 8 })
	local others = 0
	for _, other in Players:GetPlayers() do
		if other ~= player then
			others += 1
			Kit.button(list, {
				text = other.DisplayName,
				color = C.blue,
				size = UDim2.new(1, -4, 0, 48),
				onClick = function()
					Kit.clear(picker)
					State.fire("GiftItem", item.key, other.UserId)
				end,
			})
		end
	end
	if others == 0 then
		Kit.label(list, { text = "Nobody else is here right now.\nInvite a friend first!", height = 19, wrap = true, size = UDim2.new(1, 0, 0, 90) })
	end
	Kit.button(box, {
		text = "Cancel",
		color = C.grey,
		size = UDim2.fromOffset(180, 50),
		anchor = Vector2.new(0.5, 1),
		pos = UDim2.new(0.5, 0, 1, -14),
		onClick = function()
			Kit.clear(picker)
		end,
	})
end
local function giftButton(parent, item, pos, anchor)
	if item.giftId and (item.giftId > 0 or RunService:IsStudio()) then
		local button = Kit.button(parent, {
			name = "Gift",
			text = "",
			color = C.pink,
			size = UDim2.fromOffset(48, 46),
			pos = pos,
			anchor = anchor,
			onClick = function()
				openPicker(item)
			end,
		})
		Kit.icon(button.frame, "gift", { size = UDim2.fromOffset(38, 38), anchor = Vector2.new(0.5, 0.5), pos = UDim2.new(0.5, 0, 0.5, -3), z = 3 })
		if item.giftId > 0 then
			fetchPrice(item.giftId, Enum.InfoType.Product, function() end)
		end
		return true
	end
	return false
end

-- things show the same picture as on their Roblox page (assets/store)
local function pictureOf(item): string
	return if Art.has(`i/p_{item.key}`) then `p_{item.key}` else item.icon
end

local function tile(parent, kind, item, order, color)
	local card = Kit.card(parent, { name = item.key, color = color, order = order })
	if item.pet then
		Kit.spotlight(card, UDim2.new(0.5, 0, 0.5, -14), 170)
		Kit.petView(card, { id = item.pet }, { size = UDim2.new(1, 0, 1, -76), pos = UDim2.fromOffset(0, 24) })
	else
		local own = Art.has(`i/p_{item.key}`)
		local side = if own then 90 else 84
		Kit.icon(card, pictureOf(item), { size = UDim2.fromOffset(side, side), anchor = Vector2.new(0.5, 0), pos = UDim2.new(0.5, 0, 0, if own then 33 else 28) })
		Kit.label(card, { text = item.text, height = if #item.text > 80 then 13 else 15, font = Kit.Body, stroke = 0, wrap = true, size = UDim2.new(1, -12, 1, -180), pos = UDim2.fromOffset(6, 122) })
	end
	Kit.label(card, { text = item.name, height = 20, size = UDim2.new(1, -8, 0, 28), pos = UDim2.fromOffset(4, 6), z = 3 })
	local gift = giftButton(card, item, UDim2.new(1, -8, 1, -8), Vector2.new(1, 1))
	buyButton(card, kind, item, UDim2.new(1, if gift then -72 else -20, 0, 46), UDim2.new(0, 10, 1, -54))
	return card
end

function StorePanel.start()
	local panel = Kit.panel("Store", { title = "Store", icon = "cart", color = C.green, size = UDim2.fromOffset(980, 600) })
	local content = Kit.make("Frame", { Name = "Content", BackgroundTransparency = 1, Position = UDim2.fromOffset(176, 0), Size = UDim2.new(1, -176, 1, 0) }, panel.body)
	local current = "Featured"
	local adReady = false
	local draw

	local function grid(width, height)
		return Kit.scroll(content, { cell = UDim2.fromOffset(width, height), gap = 12 })
	end
	local function section(list, name, color, height)
		for order, item in Catalog.Products do
			if item.section == name and visible(item) then
				tile(list, "product", item, order, color)
			end
		end
		return height
	end
	local function empty(list)
		if #list:GetChildren() <= 2 then
			Kit.label(content, { text = "Nothing here right now.", height = 20, size = UDim2.new(1, 0, 0, 40), pos = UDim2.fromOffset(0, 200) })
		end
	end

	-- A wide card for a pack with a pet.
	local function hero(item)
		local card = Kit.card(content, { name = "Hero", color = C.gold, size = UDim2.new(1, -8, 0, 262), pos = UDim2.fromOffset(4, 4) })
		Kit.spotlight(card, UDim2.fromOffset(140, 130), 250)
		Kit.petView(card, { id = item.pet }, { size = UDim2.fromOffset(270, 250), pos = UDim2.fromOffset(4, 6) })
		Kit.label(card, { text = string.upper(item.name), height = 38, stroke = 3, size = UDim2.new(1, -300, 0, 46), pos = UDim2.fromOffset(284, 14), align = LEFT })
		Kit.label(card, { text = "Once per player", height = 17, color = C.ink, stroke = 0, size = UDim2.new(1, -300, 0, 22), pos = UDim2.fromOffset(286, 58), align = LEFT })
		local lines = { { "paw", `{item.pet}, only in this pack` }, { "gem", `{item.gems} gems` } }
		if item.potions then
			table.insert(lines, { "potionCoins", `{item.potions} of every potion` })
		end
		if item.tokens then
			table.insert(lines, { "star", `{item.tokens} Star Tokens` })
		end
		for i, line in lines do
			Kit.icon(card, line[1], { size = UDim2.fromOffset(32, 32), pos = UDim2.fromOffset(284, 52 + i * 34) })
			Kit.label(card, { text = line[2], height = 20, size = UDim2.new(1, -340, 0, 32), pos = UDim2.fromOffset(324, 52 + i * 34), align = LEFT })
		end
		buyButton(card, "product", item, UDim2.fromOffset(230, 58), UDim2.new(0, 284, 1, -68))
		giftButton(card, item, UDim2.new(0, 526, 1, -62))
	end
	local function free(width, x)
		local card = Kit.card(content, { name = "Free", color = C.green, size = UDim2.new(0, width, 0, 206), pos = UDim2.fromOffset(x, 282) })
		Kit.spotlight(card, UDim2.new(0.5, 0, 0, 86), 150)
		Kit.icon(card, "gift", { size = UDim2.fromOffset(104, 104), anchor = Vector2.new(0.5, 0), pos = UDim2.new(0.5, 0, 0, 34) })
		Kit.label(card, { text = "Free gift", height = 24, size = UDim2.new(1, -8, 0, 32), pos = UDim2.fromOffset(4, 6) })
		local button = Kit.button(card, {
			text = "",
			color = C.gold,
			size = UDim2.new(1, -20, 0, 50),
			pos = UDim2.new(0, 10, 1, -58),
			onClick = function()
				State.fire("ClaimFree")
			end,
		})
		local function refresh()
			if button.frame.Parent then
				local ready = StorePanel.freeReady()
				button.set(if ready then `+{Config.FREE_GIFT.gems} gems` else "Back tomorrow", ready)
			end
		end
		table.insert(buttons, refresh)
		refresh()
	end
	local function featured()
		local top
		for _, item in Catalog.Products do
			if item.section == "Packs" and offered(item) then
				top = item
				break
			end
		end
		local wide = nil
		if not top then -- every pack is bought: show the best store pet instead
			top = Catalog.find("pet5")
			wide = visible(top) and top or nil
		end
		if wide then
			local card = Kit.card(content, { name = "Hero", color = C.red, size = UDim2.new(1, -8, 0, 262), pos = UDim2.fromOffset(4, 4) })
			Kit.spotlight(card, UDim2.fromOffset(140, 130), 250)
			Kit.petView(card, { id = wide.pet }, { size = UDim2.fromOffset(270, 250), pos = UDim2.fromOffset(4, 6) })
			Kit.label(card, { text = wide.name, height = 36, stroke = 3, size = UDim2.new(1, -300, 0, 46), pos = UDim2.fromOffset(284, 20), align = LEFT })
			Kit.label(card, {
				text = "Only in this store, never from a roll. It grows with you on every new island.",
				height = 17,
				font = Kit.Body,
				stroke = 0,
				wrap = true,
				size = UDim2.new(1, -310, 0, 70),
				pos = UDim2.fromOffset(286, 76),
				align = LEFT,
			})
			buyButton(card, "product", wide, UDim2.fromOffset(230, 58), UDim2.new(0, 284, 1, -68))
			giftButton(card, wide, UDim2.new(0, 526, 1, -62))
		elseif top and offered(top) then
			hero(top)
		end
		free(180, 4)
		local cards = {}
		for _, key in { "bundle", "luckbundle", "star1", "star2", "star3", "servercoins", "gems3" } do
			local item = Catalog.find(key)
			if #cards < 2 and offered(item) and (not item.volume or StarPass.volumeOf(State.profile.star.level) == item.volume) then
				table.insert(cards, item)
			end
		end
		for i, item in cards do
			local card = Kit.card(content, { name = item.key, color = if i == 1 then C.purple else C.blue, size = UDim2.fromOffset(280, 206), pos = UDim2.fromOffset(194 + (i - 1) * 290, 282) })
			Kit.icon(card, pictureOf(item), { size = UDim2.fromOffset(88, 88), pos = UDim2.fromOffset(2, 44) })
			Kit.label(card, { text = item.name, height = 22, size = UDim2.new(1, -12, 0, 32), pos = UDim2.fromOffset(6, 6) })
			Kit.label(card, { text = item.text, height = 14, font = Kit.Body, stroke = 0, wrap = true, size = UDim2.new(1, -100, 0, 100), pos = UDim2.fromOffset(92, 40) })
			local gift = giftButton(card, item, UDim2.new(1, -8, 1, -8), Vector2.new(1, 1))
			buyButton(card, "product", item, UDim2.new(1, if gift then -72 else -20, 0, 48), UDim2.new(0, 10, 1, -56))
		end
	end
	local function club()
		local def = Catalog.Club
		if clubOpen() then
			local card = Kit.card(content, { name = "Club", color = C.red, size = UDim2.new(1, -8, 0, 330), pos = UDim2.fromOffset(4, 4) })
			Kit.spotlight(card, UDim2.fromOffset(120, 160), 230)
			Kit.icon(card, "crown", { size = UDim2.fromOffset(210, 210), pos = UDim2.fromOffset(16, 56) })
			Kit.label(card, { text = def.name, height = 38, stroke = 3, size = UDim2.new(1, -260, 0, 48), pos = UDim2.fromOffset(244, 14), align = LEFT })
			for i, line in
				{
					{ "coin", `+{def.coins * 100}% coins` },
					{ "gem", `+{def.gems * 100}% gems` },
					{ "gift", `{def.daily.gems} gems and a {Config.Potions[def.daily.potion].name} every day` },
					{ "crown", "The golden Club name tag" },
				}
			do
				Kit.icon(card, line[1], { size = UDim2.fromOffset(34, 34), pos = UDim2.fromOffset(244, 34 + i * 38) })
				Kit.label(card, { text = line[2], height = 20, size = UDim2.new(1, -300, 0, 34), pos = UDim2.fromOffset(288, 34 + i * 38), align = LEFT })
			end
			local price = if def.id == "" then `TEST  {ROBUX}{def.price}` else "..."
			local button = Kit.button(card, {
				text = "",
				color = C.green,
				size = UDim2.fromOffset(260, 60),
				pos = UDim2.new(0, 244, 1, -100),
				onClick = function()
					State.fire(if player:GetAttribute("Club") then "ClaimFree" else "JoinClub")
				end,
			})
			local function refresh()
				if button.frame.Parent then
					local member = player:GetAttribute("Club") == true
					local ready = member and State.profile.clubDay < State.now() // 86400
					button.set(if not member then `{price} / month` elseif ready then "Claim daily gift" else "Gift claimed today", not member or ready)
				end
			end
			table.insert(buttons, refresh)
			refresh()
			Kit.label(card, {
				text = "Renews every month until you cancel. You can cancel any time in your Roblox settings.",
				height = 13,
				font = Kit.Body,
				stroke = 0,
				size = UDim2.new(1, -250, 0, 24),
				pos = UDim2.new(0, 246, 1, -32),
				align = LEFT,
			})
			if def.id ~= "" then
				task.spawn(function()
					local ok, info = pcall(function()
						return MarketplaceService:GetSubscriptionProductInfoAsync(def.id)
					end)
					if ok and info and info.DisplayPrice then
						price = info.DisplayPrice
						refresh()
					end
				end)
			end
		else
			Kit.label(content, { text = "Nothing here right now.", height = 20, size = UDim2.new(1, 0, 0, 40), pos = UDim2.fromOffset(0, 150) })
		end
		local plus = Kit.card(content, { name = "Premium", color = C.gold, size = UDim2.new(1, -8, 0, 84), pos = UDim2.fromOffset(4, 348) })
		Kit.icon(plus, "star", { size = UDim2.fromOffset(70, 70), pos = UDim2.fromOffset(10, 7) })
		Kit.label(plus, {
			text = `Roblox subscribers earn +{Catalog.PREMIUM_COINS * 100}% coins here{if player:GetAttribute("Subscriber") then ". That's you, thank you!" else "."}`,
			height = 19,
			wrap = true,
			size = UDim2.new(1, -110, 1, 0),
			pos = UDim2.fromOffset(92, 0),
			align = LEFT,
		})
	end

	local tabs = {}
	function draw()
		Kit.clear(content)
		table.clear(buttons)
		for name, tab in tabs do
			tab.set(name, true, if name == current then tab.tone else C.card)
		end
		if current == "Featured" then
			featured()
		elseif current == "Club" then
			club()
		elseif current == "Passes" then
			local list = grid(240, 236)
			for order, item in Catalog.Passes do
				if visible(item) and not item.section then
					tile(list, "pass", item, order, C.purple)
				end
			end
			empty(list)
		elseif current == "Luck" then
			local list = grid(240, 240)
			for order, item in Catalog.Passes do
				if item.section == "Luck" and visible(item) then
					tile(list, "pass", item, order, C.green)
				end
			end
			section(list, "Luck", C.blue)
			empty(list)
		elseif current == "Boosts" then
			local list = grid(240, 236)
			local ad = Catalog.find("ad")
			if adReady then
				local card = Kit.card(list, { name = "Ad", color = C.green, order = 0 })
				Kit.icon(card, pictureOf(ad), { size = UDim2.fromOffset(84, 84), anchor = Vector2.new(0.5, 0), pos = UDim2.new(0.5, 0, 0, 28) })
				Kit.label(card, { text = ad.name, height = 20, size = UDim2.new(1, -8, 0, 28), pos = UDim2.fromOffset(4, 6) })
				Kit.label(card, {
					text = "Watch a video ad (up to 30 seconds) to get one Coin Potion",
					height = 14,
					font = Kit.Body,
					stroke = 0,
					wrap = true,
					size = UDim2.new(1, -12, 0, 60),
					pos = UDim2.fromOffset(6, 114),
				})
				Kit.button(card, {
					text = "Watch ad",
					color = C.gold,
					size = UDim2.new(1, -20, 0, 46),
					pos = UDim2.new(0, 10, 1, -54),
					onClick = function()
						adReady = false
						State.fire("WatchAd")
						draw()
					end,
				})
			end
			section(list, "Boosts", C.teal)
			empty(list)
		elseif current == "Server" then
			local list = grid(240, 244)
			section(list, "Server", C.blue)
			if Catalog.PRIVATE_SERVERS then
				local card = Kit.card(list, { name = "Private", color = C.purple, order = 1000 })
				Kit.icon(card, "home", { size = UDim2.fromOffset(84, 84), anchor = Vector2.new(0.5, 0), pos = UDim2.new(0.5, 0, 0, 28) })
				Kit.label(card, { text = "Private server", height = 20, size = UDim2.new(1, -8, 0, 28), pos = UDim2.fromOffset(4, 6) })
				Kit.label(card, {
					text = `Your own islands. Every friend there gives you +{Config.FRIEND_COINS * 100}% coins, up to {Config.FRIEND_MAX}`,
					height = 14,
					font = Kit.Body,
					stroke = 0,
					wrap = true,
					size = UDim2.new(1, -12, 0, 60),
					pos = UDim2.fromOffset(6, 114),
				})
				Kit.button(card, {
					text = "Open",
					color = C.green,
					size = UDim2.new(1, -20, 0, 46),
					pos = UDim2.new(0, 10, 1, -54),
					onClick = function()
						MarketplaceService:PromptVIPServerPurchase(player)
					end,
				})
			end
			empty(list)
		else
			local list = if current == "Gems" then grid(240, 236) else grid(240, 236)
			section(list, current, if current == "Gems" then C.purple else C.pink)
			empty(list)
		end
	end
	for i, tab in TABS do
		local button = Kit.button(panel.body, {
			name = tab[1],
			text = tab[1],
			icon = tab[2],
			color = tab[3],
			size = UDim2.fromOffset(162, 56),
			pos = UDim2.fromOffset(2, 2 + (i - 1) * 63),
			onClick = function()
				current = tab[1]
				draw()
			end,
		})
		tabs[tab[1]] = { set = button.set, tone = tab[3] }
	end
	-- Roblox asks games to check for an ad only when the player could watch it.
	local function checkAd()
		if Catalog.find("ad").id == 0 then
			return
		end
		task.spawn(function()
			local ok, result = pcall(function()
				return AdService:GetAdAvailabilityNowAsync(Enum.AdFormat.RewardedVideo)
			end)
			adReady = ok and result.AdAvailabilityResult == Enum.AdAvailabilityResult.IsAvailable
			if adReady and panel.isOpen and current == "Boosts" then
				draw()
			end
		end)
	end
	panel.onOpen = function()
		draw()
		checkAd()
	end
	function StorePanel.open(name)
		current = name or "Featured"
		if panel.isOpen then
			draw()
		else
			panel.open()
		end
	end
	local function update()
		for _, refresh in buttons do
			refresh()
		end
	end
	local function redraw()
		if panel.isOpen then
			draw()
		end
	end
	State.watch({ "freeDay", "clubDay" }, update)
	State.watch({ "bought" }, function()
		if panel.isOpen and current == "Featured" then
			draw()
		else
			update()
		end
	end)
	for _, name in { "CanBuyLuck", "Club" } do
		player:GetAttributeChangedSignal(name):Connect(redraw)
	end
	for _, pass in Catalog.Passes do
		player:GetAttributeChangedSignal(`Pass_{pass.key}`):Connect(update)
	end
end
function StorePanel.freeReady()
	return State.profile.freeDay < State.now() // 86400
end
StorePanel.giftButton = giftButton

return StorePanel
