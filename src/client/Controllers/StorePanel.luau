-- The Robux store. Items without an id are hidden in live servers and free to test in Studio.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Kit = require(script.Parent.Kit)
local State = require(script.Parent.State)

local StorePanel = {}
local C = Kit.Colors
local LEFT = Enum.TextXAlignment.Left
local ROBUX = utf8.char(0xE002)
local player = Players.LocalPlayer
local TABS =
	{ { "Featured", "gift", C.gold }, { "Pets", "paw", C.pink }, { "Luck", "clover", C.green }, { "Passes", "crown", C.purple }, { "Gems", "gem", C.blue }, { "Boosts", "potionLuck", C.teal } }

local function visible(item)
	return (item.id > 0 or RunService:IsStudio()) and (not Catalog.sellsLuck(item) or player:GetAttribute("CanBuyLuck") == true)
end
function StorePanel.sellsLuck()
	for _, list in { Catalog.Passes, Catalog.Products } do
		for _, item in list do
			if item.luck and visible(item) then
				return true
			end
		end
	end
	return false
end
function StorePanel.available()
	for _, list in { Catalog.Passes, Catalog.Products } do
		for _, item in list do
			if visible(item) then
				return true
			end
		end
	end
	return false
end

function StorePanel.start()
	local panel = Kit.panel("Store", { title = "Store", icon = "cart", color = C.pink, size = UDim2.fromOffset(960, 580) })
	local content = Kit.make("Frame", { Name = "Content", BackgroundTransparency = 1, Position = UDim2.fromOffset(176, 0), Size = UDim2.new(1, -176, 1, 0) }, panel.body)
	local current = "Featured"
	local prices = {}
	local buttons = {}
	local draw

	local function owned(kind, item)
		return if kind == "pass" then player:GetAttribute(`Pass_{item.key}`) == true else item.once and State.profile.bought[item.key] == true
	end
	-- Real prices come from Roblox, so changing one on the dashboard never leaves a wrong number here.
	local function priceText(kind, item)
		if owned(kind, item) then
			return "Owned"
		elseif item.id == 0 then
			return `TEST  {ROBUX}{item.price}`
		end
		return if prices[item] then `{ROBUX} {prices[item]}` else `{ROBUX} ...`
	end
	local function buyButton(parent, kind, item, size, pos, anchor)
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
		table.insert(buttons, function()
			button.set(priceText(kind, item), not owned(kind, item))
		end)
		if item.id > 0 and not prices[item] then
			task.spawn(function()
				local ok, info = pcall(function()
					return MarketplaceService:GetProductInfo(item.id, if kind == "pass" then Enum.InfoType.GamePass else Enum.InfoType.Product)
				end)
				if ok and info and info.PriceInRobux then
					prices[item] = info.PriceInRobux
					if button.frame.Parent then
						button.set(priceText(kind, item), not owned(kind, item))
					end
				end
			end)
		end
	end
	local function tile(parent, kind, item, order, color)
		local card = Kit.card(parent, { color = color, order = order })
		if item.pet then
			Kit.petView(card, { id = item.pet }, { size = UDim2.new(1, 0, 1, -76), pos = UDim2.fromOffset(0, 24) })
		else
			Kit.icon(card, item.icon, { size = UDim2.fromOffset(92, 92), anchor = Vector2.new(0.5, 0), pos = UDim2.new(0.5, 0, 0, 28) })
			Kit.label(card, { text = item.text, height = 15, font = Kit.Body, stroke = 0, wrap = true, size = UDim2.new(1, -12, 0, 56), pos = UDim2.new(0, 6, 1, -112) })
		end
		Kit.label(card, { text = item.name, height = 20, size = UDim2.new(1, -8, 0, 28), pos = UDim2.fromOffset(4, 6), z = 3 })
		buyButton(card, kind, item, UDim2.new(1, -20, 0, 46), UDim2.new(0, 10, 1, -54))
	end
	local function grid(width, height)
		return Kit.scroll(content, { cell = UDim2.fromOffset(width, height), gap = 12 })
	end
	local function find(key)
		for _, item in Catalog.Products do
			if item.key == key then
				return item
			end
		end
		return nil
	end

	local tabs = {}
	function draw()
		Kit.clear(content)
		table.clear(buttons)
		for name, tab in tabs do
			tab.set(name, true, if name == current then tab.tone else C.card)
		end
		if current == "Featured" then
			local starter, server, dragon = find("starter"), find("server"), find("pet5")
			if visible(starter) then
				local card = Kit.card(content, { color = C.gold, size = UDim2.new(1, -8, 0, 262), pos = UDim2.fromOffset(4, 4) })
				Kit.petView(card, { id = starter.pet }, { size = UDim2.fromOffset(270, 250), pos = UDim2.fromOffset(4, 6) })
				Kit.label(card, { text = "STARTER PACK", height = 38, stroke = 3, size = UDim2.new(1, -300, 0, 46), pos = UDim2.fromOffset(284, 16), align = LEFT })
				Kit.label(card, { text = "One time only", height = 17, color = C.ink, stroke = 0, size = UDim2.new(1, -300, 0, 22), pos = UDim2.fromOffset(286, 60), align = LEFT })
				for i, line in { { "paw", starter.pet }, { "gem", `{starter.gems} gems` }, { "potionLuck", `{starter.potions} of every potion` } } do
					Kit.icon(card, line[1], { size = UDim2.fromOffset(32, 32), pos = UDim2.fromOffset(284, 56 + i * 34) })
					Kit.label(card, { text = line[2], height = 20, size = UDim2.new(1, -340, 0, 32), pos = UDim2.fromOffset(324, 56 + i * 34), align = LEFT })
				end
				buyButton(card, "product", starter, UDim2.fromOffset(230, 58), UDim2.new(0, 284, 1, -68))
			end
			for i, item in { server, dragon } do
				if visible(item) then
					local card = Kit.card(content, { color = if i == 1 then C.blue else C.red, size = UDim2.new(0.5, -10, 0, 206), pos = UDim2.new((i - 1) * 0.5, if i == 1 then 4 else 6, 0, 282) })
					if item.pet then
						Kit.petView(card, { id = item.pet }, { size = UDim2.fromOffset(150, 150), pos = UDim2.fromOffset(2, 46) })
					else
						Kit.icon(card, item.icon, { size = UDim2.fromOffset(120, 120), pos = UDim2.fromOffset(12, 58) })
					end
					Kit.label(card, { text = item.name, height = 26, size = UDim2.new(1, -20, 0, 36), pos = UDim2.fromOffset(10, 8) })
					Kit.label(card, {
						text = if item.pet then "Only in this store, never in an egg. It grows with you on every new island." else item.text,
						height = 15,
						font = Kit.Body,
						stroke = 0,
						wrap = true,
						size = UDim2.new(1, -170, 0, 72),
						pos = UDim2.fromOffset(158, 52),
					})
					buyButton(card, "product", item, UDim2.fromOffset(190, 50), UDim2.new(1, -202, 1, -62))
				end
			end
		elseif current == "Passes" then
			local list = grid(174, 230)
			for order, item in Catalog.Passes do
				if visible(item) and not item.section then
					tile(list, "pass", item, order, C.purple)
				end
			end
		elseif current == "Luck" then
			local list = grid(236, 240)
			for kind, items in { pass = Catalog.Passes, product = Catalog.Products } do
				for order, item in items do
					if item.section == "Luck" and visible(item) then
						tile(list, kind, item, order + (if kind == "pass" then 0 else 100), if kind == "pass" then C.green else C.blue)
					end
				end
			end
			if #list:GetChildren() <= 2 then
				Kit.label(content, { text = "Nothing here right now.", height = 20, size = UDim2.new(1, 0, 0, 40), pos = UDim2.fromOffset(0, 200) })
			end
		else
			local list = if current == "Pets" then grid(236, 236) elseif current == "Gems" then grid(360, 232) else grid(236, 240)
			for order, item in Catalog.Products do
				if item.section == current and visible(item) then
					tile(list, "product", item, order, if current == "Gems" then C.purple elseif current == "Boosts" then C.teal else C.pink)
				end
			end
		end
	end
	for i, tab in TABS do
		local button = Kit.button(panel.body, {
			text = tab[1],
			icon = tab[2],
			color = tab[3],
			size = UDim2.fromOffset(162, 60),
			pos = UDim2.fromOffset(2, 4 + (i - 1) * 70),
			onClick = function()
				current = tab[1]
				draw()
			end,
		})
		tabs[tab[1]] = { set = button.set, tone = tab[3] }
	end
	Kit.label(panel.body, { text = "Premium members earn +10% coins", height = 14, color = C.gold, wrap = true, size = UDim2.fromOffset(160, 44), pos = UDim2.new(0, 2, 1, -50) })
	panel.onOpen = function()
		draw()
	end
	function StorePanel.open(section)
		current = section or "Featured"
		if panel.isOpen then
			draw()
		else
			panel.open()
		end
	end
	local function update()
		if panel.isOpen then
			for _, refresh in buttons do
				refresh()
			end
		end
	end
	State.watch({ "bought" }, update)
	player:GetAttributeChangedSignal("CanBuyLuck"):Connect(function()
		if panel.isOpen then
			draw()
		end
	end)
	for _, pass in Catalog.Passes do
		player:GetAttributeChangedSignal(`Pass_{pass.key}`):Connect(update)
	end
end

return StorePanel
