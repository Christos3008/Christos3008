-- Trails, auras and hover boards: buy, wear, take off.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Boards = require(ReplicatedStorage.Shared.Boards)
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Format = require(ReplicatedStorage.Shared.Format)
local StarPass = require(ReplicatedStorage.Shared.StarPass)
local Styles = require(ReplicatedStorage.Shared.Styles)
local Art = require(script.Parent.Art)
local Celebrate = require(script.Parent.Celebrate)
local Kit = require(script.Parent.Kit)
local State = require(script.Parent.State)
local StorePanel = require(script.Parent.StorePanel)

local StylePanel = {}
local C = Kit.Colors

-- A small picture of the style: a flying ribbon, or a glow with sparks.
function StylePanel.swatch(parent, style, size, pos)
	local box = Kit.make("Frame", { Name = "Swatch", BackgroundColor3 = C.white, Size = size, Position = pos, ClipsDescendants = true }, parent)
	Kit.corner(box, 14)
	Kit.stroke(box, 2.6, Kit.deep(style.colors[1], 0.7))
	Kit.make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(44, 32, 108), Color3.fromRGB(92, 78, 190)) }, box)
	if Art.has("spark") then
		for i = 1, 7 do
			local r = Random.new(i * 7)
			local s = r:NextNumber(12, 30)
			Art.picture(box, "spark", { Size = UDim2.fromOffset(s, s), Position = UDim2.fromScale(r:NextNumber(0, 0.9), r:NextNumber(0, 0.8)), ImageTransparency = r:NextNumber(0.2, 0.6) })
		end
	end
	local keys = {}
	for i, color in style.colors do
		table.insert(keys, ColorSequenceKeypoint.new((i - 1) / (#style.colors - 1), color))
	end
	if style.kind == "trail" then
		local ribbon =
			Kit.make("Frame", { BackgroundColor3 = C.white, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.1, 0.46), Rotation = -14 }, box)
		Kit.corner(ribbon, 30)
		Kit.make("UIGradient", { Color = ColorSequence.new(keys), Transparency = NumberSequence.new(0, 0.55) }, ribbon)
	else
		local spots = { { 0.5, 0.52, 40 }, { 0.26, 0.3, 14 }, { 0.72, 0.24, 18 }, { 0.8, 0.66, 12 }, { 0.2, 0.7, 18 }, { 0.42, 0.14, 10 }, { 0.6, 0.86, 13 } }
		for i, spot in spots do
			if Art.has("glow") then
				Art.picture(box, "glow", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(spot[1], spot[2]),
					Size = UDim2.fromOffset(spot[3] * 2.2, spot[3] * 2.2),
					ImageColor3 = style.colors[i % #style.colors + 1],
				})
			end
			local dot = Kit.make(
				"Frame",
				{ BackgroundColor3 = style.colors[i % #style.colors + 1], AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(spot[1], spot[2]), Size = UDim2.fromOffset(spot[3], spot[3]) },
				box
			)
			Kit.corner(dot, 30)
		end
	end
	return box
end

-- hover boards: a picture that shows the real thing, its speed, and one button
local function boardCards(list)
	local profile = State.profile
	for order, board in Boards.List do
		local product = board.product and Catalog.find(board.product)
		local owned = profile.boards[board.id]
		if owned or not product or StorePanel.visible(product) then
			local picked = profile.board == board.id
			local card = Kit.card(list, { name = board.id, order = order, color = if picked then C.green else C.card })
			local box = Kit.stand(card, { color = board.glow:Lerp(C.ink, 0.2), size = UDim2.new(1, -20, 0, 88), pos = UDim2.fromOffset(10, 34) })
			Celebrate.modelView(box, Boards.build(board.id), { pos = UDim2.fromScale(0.5, 0.5), size = UDim2.fromScale(1.1, 1.3), far = 1.75, z = 2 })
			Kit.label(card, { text = board.name, height = 20, size = UDim2.new(1, -8, 0, 26), pos = UDim2.fromOffset(4, 5) })
			Kit.label(card, {
				name = "Speed",
				text = `{math.round(board.speed * 100 - 100)}% faster`,
				height = 15,
				color = Color3.fromRGB(170, 255, 230),
				size = UDim2.new(1, -8, 0, 22),
				pos = UDim2.fromOffset(4, 125),
			})
			local size, pos = UDim2.new(1, -20, 0, 48), UDim2.new(0, 10, 1, -58)
			if owned then
				Kit.button(card, {
					text = if picked then "Riding" else "Pick",
					color = if picked then C.grey else C.green,
					size = size,
					pos = pos,
					onClick = function()
						State.fire("PickBoard", board.id)
					end,
				})
			elseif product then
				StorePanel.buyButton(card, "product", product, size, pos)
			elseif board.gems or board.pearls then
				local currency = if board.gems then "gems" else "pearls"
				local cost = board.gems or board.pearls
				Kit.button(card, {
					icon = if board.gems then "gem" else "pearl",
					text = Format.number(cost),
					color = if profile[currency] >= cost then C.blue else C.grey,
					size = size,
					pos = pos,
					onClick = function()
						if State.profile[currency] < cost and board.gems and StorePanel.available() then
							StorePanel.open("Gems")
						else
							State.fire("BuyBoard", board.id)
						end
					end,
				})
			else
				Kit.button(card, { name = "Feat", icon = "lock", text = board.text, height = 15, color = C.gold, size = size, pos = pos })
			end
		end
	end
end

local NOTES = { trail = "Just for looks: trails never make you stronger.", aura = "Just for looks: auras never make you stronger.", board = "Press Q to ride. Boards glide over water too!" }
function StylePanel.start()
	local panel = Kit.panel("Style", { title = "Style", icon = "crown", color = C.pink, size = UDim2.fromOffset(960, 600) })
	local kind = "trail"
	local list
	local draw
	local tabs = {}
	for i, entry in { { "trail", "Trails" }, { "aura", "Auras" }, { "board", "Boards" } } do
		tabs[entry[1]] = Kit.button(panel.body, {
			name = entry[2],
			text = entry[2],
			size = UDim2.fromOffset(140, 48),
			pos = UDim2.fromOffset(4 + (i - 1) * 150, 0),
			onClick = function()
				kind = entry[1]
				draw()
			end,
		})
	end
	local note = Kit.label(panel.body, { name = "Note", height = 16, color = C.soft, size = UDim2.new(1, -470, 0, 48), pos = UDim2.fromOffset(462, 0) })
	function draw()
		local profile = State.profile
		panel.info.Text = `{Format.number(profile.gems)} gems`
		for id, tab in tabs do
			tab.set(tab.label.Text, true, if id == kind then C.teal else C.card)
		end
		note.Text = NOTES[kind]
		if list then
			list:Destroy()
		end
		list = Kit.scroll(panel.body, { cell = UDim2.fromOffset(214, 212), gap = 12, size = UDim2.new(1, 0, 1, -58), pos = UDim2.fromOffset(0, 58) })
		if kind == "board" then
			boardCards(list)
			return
		end
		for order, style in Styles.List do
			local product = style.product and Catalog.find(style.product)
			if style.kind == kind and (profile.styles[style.id] or not product or StorePanel.visible(product)) then
				local worn = profile.style[kind] == style.id
				local card = Kit.card(list, { name = style.id, order = order, color = if worn then C.green else C.card })
				StylePanel.swatch(card, style, UDim2.new(1, -20, 0, 104), UDim2.fromOffset(10, 36))
				Kit.label(card, { text = style.name, height = 20, size = UDim2.new(1, -8, 0, 28), pos = UDim2.fromOffset(4, 5) })
				local size, pos = UDim2.new(1, -20, 0, 48), UDim2.new(0, 10, 1, -58)
				if profile.styles[style.id] then
					Kit.button(card, {
						text = if worn then "Take off" else "Wear",
						color = if worn then C.grey else C.green,
						size = size,
						pos = pos,
						onClick = function()
							State.fire("WearStyle", style.id)
						end,
					})
				elseif product then
					StorePanel.buyButton(card, "product", product, size, pos)
				elseif style.gems then
					Kit.button(card, {
						icon = "gem",
						text = Format.number(style.gems),
						color = if profile.gems >= style.gems then C.blue else C.grey,
						size = size,
						pos = pos,
						onClick = function()
							if State.profile.gems >= style.gems then
								State.fire("BuyStyle", style.id)
							elseif StorePanel.available() then
								StorePanel.open("Gems")
							end
						end,
					})
				else
					Kit.button(card, {
						icon = "star",
						text = `Star Pass: {StarPass.Volumes[style.volume].name}`,
						height = 15,
						color = C.gold,
						size = size,
						pos = pos,
						onClick = function()
							Kit.panels.Star.open()
						end,
					})
				end
			end
		end
	end
	panel.onOpen = function()
		draw()
	end
	State.watch({ "styles", "style", "gems", "boards", "board", "pearls" }, function()
		if panel.isOpen then
			draw()
		end
	end)
end

return StylePanel
