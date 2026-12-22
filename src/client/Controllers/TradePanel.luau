-- Trade requests and the trade window.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Format = require(ReplicatedStorage.Shared.Format)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Pets = require(ReplicatedStorage.Shared.Pets)
local Kit = require(script.Parent.Kit)
local State = require(script.Parent.State)

local TradePanel = {}
local C = Kit.Colors
local LEFT = Enum.TextXAlignment.Left
local PAGE = 14

local function playerList()
	local panel = Kit.panel("Trade", { title = "Trade", icon = "trade", color = C.teal, size = UDim2.fromOffset(560, 480) })
	local list = Kit.scroll(panel.body, {})
	local function refresh()
		if not panel.isOpen then
			return
		end
		Kit.clear(list)
		local others = 0
		for _, other in Players:GetPlayers() do
			if other ~= Players.LocalPlayer then
				others += 1
				local row = Kit.card(list, { size = UDim2.new(1, 0, 0, 60), order = others })
				Kit.label(row, { text = other.DisplayName, height = 20, size = UDim2.new(1, -180, 1, 0), pos = UDim2.fromOffset(16, 0), align = LEFT })
				Kit.button(row, {
					text = "Ask to trade",
					height = 17,
					color = C.green,
					size = UDim2.fromOffset(150, 42),
					pos = UDim2.new(1, -162, 0, 9),
					onClick = function()
						State.fire("TradeRequest", other.UserId)
					end,
				})
			end
		end
		if others == 0 then
			Kit.label(list, { text = "Nobody else is here yet. Invite a friend!", height = 20, color = C.soft, size = UDim2.new(1, 0, 0, 80) })
		end
	end
	panel.onOpen = function()
		task.defer(refresh)
	end
	Players.PlayerAdded:Connect(refresh)
	Players.PlayerRemoving:Connect(function()
		task.defer(refresh)
	end)
end

function TradePanel.start()
	playerList()
	local panel = Kit.panel("TradeWindow", { title = "Trading", icon = "trade", color = C.teal, size = UDim2.fromOffset(980, 600) })
	local trade, ended, page = nil, true, 1

	local function side(x, title)
		local box = Kit.card(panel.body, { color = C.cardDark, size = UDim2.fromOffset(464, 226), pos = UDim2.fromOffset(x, 0) })
		local name = Kit.label(box, { text = title, height = 19, size = UDim2.new(0.6, 0, 0, 30), pos = UDim2.fromOffset(12, 4), align = LEFT })
		local gems = Kit.label(box, { height = 19, size = UDim2.new(0.4, -24, 0, 30), pos = UDim2.new(0.6, 12, 0, 4), align = Enum.TextXAlignment.Right })
		local grid = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -20, 1, -44), Position = UDim2.fromOffset(10, 38) }, box)
		Kit.make("UIGridLayout", { CellSize = UDim2.fromOffset(68, 84), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
		return { box = box, name = name, gems = gems, grid = grid }
	end
	local mine, theirs = side(0, "You"), side(484, "Them")
	local bag = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(948, 196), Position = UDim2.fromOffset(0, 236) }, panel.body)
	Kit.make("UIGridLayout", { CellSize = UDim2.fromOffset(126, 92), CellPadding = UDim2.fromOffset(9, 8), SortOrder = Enum.SortOrder.LayoutOrder }, bag)

	local refreshBag
	Kit.button(panel.body, {
		text = "◀",
		color = C.blue,
		size = UDim2.fromOffset(50, 50),
		pos = UDim2.new(0, 0, 1, -54),
		onClick = function()
			page -= 1
			refreshBag()
		end,
	})
	Kit.button(panel.body, {
		text = "▶",
		color = C.blue,
		size = UDim2.fromOffset(50, 50),
		pos = UDim2.new(0, 58, 1, -54),
		onClick = function()
			page += 1
			refreshBag()
		end,
	})
	local gemBox = Kit.make("TextBox", {
		BackgroundColor3 = C.ink,
		Text = "",
		PlaceholderText = "💎 Gems to offer",
		TextColor3 = C.white,
		FontFace = Kit.Title,
		TextSize = 18,
		Size = UDim2.fromOffset(210, 50),
		Position = UDim2.new(0, 124, 1, -54),
	}, panel.body)
	Kit.corner(gemBox, 12)
	gemBox.FocusLost:Connect(function()
		local amount = tonumber(gemBox.Text)
		if amount then
			State.fire("TradeGems", math.clamp(math.floor(amount), 0, State.profile.gems))
		end
	end)
	local status = Kit.label(panel.body, { height = 18, color = C.gold, size = UDim2.fromOffset(240, 50), pos = UDim2.new(0, 344, 1, -54), wrap = true })
	Kit.button(panel.body, { text = "Cancel", color = C.red, size = UDim2.fromOffset(150, 50), pos = UDim2.new(1, -350, 1, -54), onClick = panel.close })
	local ready = Kit.button(panel.body, {
		text = "",
		size = UDim2.fromOffset(184, 50),
		pos = UDim2.new(1, -188, 1, -54),
		onClick = function()
			if trade then
				State.fire("TradeReady", not trade.me.ready)
			end
		end,
	})

	function refreshBag()
		if not trade or not panel.isOpen then
			return
		end
		Kit.clear(bag)
		local offered = {}
		for _, pet in trade.me.pets do
			offered[pet.uid] = true
		end
		local list = {}
		for _, uid in Formulas.bestPets(State.profile.pets) do
			if not State.profile.pets[uid].lock and not offered[uid] and not Pets.isPaid(State.profile.pets[uid].id) then
				table.insert(list, uid)
			end
		end
		page = math.clamp(page, 1, math.max(1, math.ceil(#list / PAGE)))
		for i = (page - 1) * PAGE + 1, math.min(page * PAGE, #list) do
			local uid = list[i]
			local pet = State.profile.pets[uid]
			Kit.petCard(bag, pet, {
				order = i,
				text = Format.number(Formulas.petPower(pet)),
				onClick = function()
					State.fire("TradePet", uid)
				end,
			})
		end
	end
	local function drawSide(ui, data, clickable)
		ui.name.Text = `{data.name}{if data.ready then "  ✔ Ready" else ""}`
		ui.name.TextColor3 = if data.ready then C.green else C.white
		ui.gems.Text = `💎 {Format.number(data.gems)}`
		Kit.clear(ui.grid)
		for order, pet in data.pets do
			Kit.petCard(
				ui.grid,
				pet,
				{ order = order, text = Format.number(Formulas.petPower(pet)), onClick = if clickable
					then function()
						State.fire("TradePet", pet.uid)
					end
					else nil }
			)
		end
	end
	panel.onClose = function()
		if not ended then
			State.fire("TradeCancel")
		end
	end

	State.on("Trade", function(data)
		trade = data
		if not data then
			ended = true
			panel.close()
			return
		end
		if ended then
			ended = false
			page = 1
			gemBox.Text = ""
			panel.open()
		end
		drawSide(mine, data.me, true)
		drawSide(theirs, data.them, false)
		ready.set(if data.me.ready then "Not ready" else "Ready!", true, if data.me.ready then C.grey else C.green)
		status.Text = if data.countdown then `Trading in {data.countdown} seconds...` elseif data.them.ready then "They're ready!" else "Tap your pets to offer them"
		refreshBag()
	end)
	State.on("TradeAsk", function(userId, name)
		if State.profile.settings.trades then
			Kit.confirm(`🤝 {name} wants to trade with you.`, "Accept", function()
				State.fire("TradeRespond", userId, true)
			end)
		end
	end)
end

return TradePanel
