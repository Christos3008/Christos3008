-- The charm forge: materials, twelve charms, what they do now and next, forging and wearing.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Charms = require(ReplicatedStorage.Shared.Charms)
local Celebrate = require(script.Parent.Celebrate)
local Format = require(ReplicatedStorage.Shared.Format)
local Kit = require(script.Parent.Kit)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)

local CharmPanel = {}
local C, make = Kit.Colors, Kit.make
local LEFT = Enum.TextXAlignment.Left

function CharmPanel.ready() -- something can be forged
	for _, def in Charms.List do
		if Charms.canForge(State.profile, def) then
			return true
		end
	end
	return false
end

local function levelDots(parent, pos, size, gap)
	local dots = {}
	for i = 1, Charms.MAX do
		local dot = make("Frame", { Name = `Level{i}`, Position = pos + UDim2.fromOffset((i - 1) * gap, 0), Size = UDim2.fromOffset(size, size), ZIndex = 3 }, parent)
		Kit.corner(dot, size // 2)
		dots[i] = dot
	end
	return function(level, color)
		for i, dot in dots do
			dot.BackgroundColor3 = if i <= level then color else C.ink
		end
	end
end

function CharmPanel.start()
	local panel = Kit.panel("Charms", { title = "Charms", icon = "charm", color = C.purple, size = UDim2.fromOffset(1000, 640) })
	local body = panel.body
	local selected = Charms.List[1]
	-- materials on top
	local shelf = make("Frame", { Name = "Shelf", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 62) }, body)
	local amounts = {}
	for i, material in Charms.Materials do
		local box = Kit.card(shelf, { name = material.id, color = material.color:Lerp(C.panel, 0.66), size = UDim2.fromOffset(230, 58), pos = UDim2.fromOffset((i - 1) * 242 + 4, 0) })
		Kit.icon(box, material.id, { size = UDim2.fromOffset(60, 60), pos = UDim2.fromOffset(2, -3) })
		amounts[material.id] = Kit.label(box, { name = "Amount", height = 21, align = LEFT, size = UDim2.new(1, -72, 0, 26), pos = UDim2.fromOffset(66, 5) })
		Kit.label(box, { name = "From", text = material.from, height = 13, font = Kit.Body, stroke = 0, color = C.soft, align = LEFT, size = UDim2.new(1, -72, 0, 18), pos = UDim2.fromOffset(66, 32) })
	end
	-- the charms
	local grid = make("Frame", { Name = "Grid", BackgroundTransparency = 1, Position = UDim2.fromOffset(4, 76), Size = UDim2.fromOffset(620, 470) }, body)
	make("UIGridLayout", { CellSize = UDim2.fromOffset(146, 148), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
	local cards = {}
	local refresh
	for order, def in Charms.List do
		local card = Kit.card(grid, { name = def.id, color = def.color:Lerp(C.panel, 0.58), order = order })
		Kit.icon(card, `c_{def.id}`, { size = UDim2.fromOffset(100, 100), anchor = Vector2.new(0.5, 0), pos = UDim2.new(0.5, 0, 0, 2) })
		Kit.label(card, { text = def.name, height = 14, size = UDim2.new(1, -8, 0, 20), pos = UDim2.new(0, 4, 1, -44), z = 3 })
		local setDots = levelDots(card, UDim2.new(0, 13, 1, -18), 9, 12)
		local tag = make("Frame", { Name = "Worn", BackgroundColor3 = C.green, Position = UDim2.fromOffset(-6, -6), Size = UDim2.fromOffset(58, 24), Rotation = -8, ZIndex = 4 }, card)
		Kit.corner(tag, 10)
		Kit.stroke(tag, 2.4, Kit.deep(C.green, 0.8))
		Kit.label(tag, { text = "WORN", height = 14, z = 5 })
		local dot = make("Frame", { Name = "Dot", BackgroundColor3 = C.red, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 6, 0, -6), Size = UDim2.fromOffset(28, 28), ZIndex = 4 }, card)
		Kit.corner(dot, 14)
		Kit.stroke(dot, 2.6, C.white)
		Kit.label(dot, { text = "!", height = 18, z = 5 })
		local edge = card:FindFirstChildOfClass("UIStroke")
		local plain = edge.Color
		make("TextButton", { Name = "Pick", Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 6 }, card).Activated:Connect(function()
			selected = def
			Sound.play("tab")
			refresh()
		end)
		cards[def.id] = function(profile)
			setDots(profile.charms[def.id] or 0, def.color:Lerp(C.white, 0.35))
			tag.Visible = table.find(profile.worn, def.id) ~= nil
			dot.Visible = Charms.canForge(profile, def)
			edge.Color = if selected == def then C.white else plain
			edge.Thickness = if selected == def then 4 else 2.6
		end
	end
	-- the chosen one
	local side = Kit.card(body, { name = "Side", size = UDim2.fromOffset(326, 464), pos = UDim2.fromOffset(638, 76) })
	local stand = make("Frame", { Name = "Stand", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 170) }, side)
	local name = Kit.label(side, { name = "Name", height = 26, size = UDim2.new(1, -20, 0, 32), pos = UDim2.fromOffset(10, 166) })
	local setDots = levelDots(side, UDim2.fromOffset(52, 204), 18, 23)
	local now = Kit.label(side, { name = "Now", height = 18, color = C.white, size = UDim2.new(1, -20, 0, 24), pos = UDim2.fromOffset(10, 234) })
	local nextUp = Kit.label(side, { name = "Next", height = 16, color = C.green, size = UDim2.new(1, -20, 0, 22), pos = UDim2.fromOffset(10, 258) })
	local prices = {}
	for i = 1, 2 do
		local box =
			make("Frame", { Name = `Price{i}`, BackgroundColor3 = C.ink, BackgroundTransparency = 0.4, Position = UDim2.fromOffset(14 + (i - 1) * 152, 290), Size = UDim2.fromOffset(146, 46) }, side)
		Kit.corner(box, 14)
		prices[i] = { box = box, icon = nil, label = Kit.label(box, { height = 16, align = LEFT, size = UDim2.new(1, -52, 1, 0), pos = UDim2.fromOffset(48, 0) }) }
	end
	local forge = Kit.button(side, {
		name = "Forge",
		text = "Forge",
		color = C.green,
		size = UDim2.new(1, -28, 0, 56),
		pos = UDim2.fromOffset(14, 344),
		onClick = function()
			State.fire("ForgeCharm", selected.id)
		end,
	})
	local wear = Kit.button(side, {
		name = "Wear",
		text = "Wear",
		color = C.blue,
		height = 20,
		size = UDim2.new(1, -28, 0, 46),
		pos = UDim2.fromOffset(14, 408),
		onClick = function()
			State.fire("WearCharm", selected.id)
		end,
	})
	local shown = nil
	function refresh()
		if not panel.isOpen then
			return
		end
		local profile = State.profile
		for _, material in Charms.Materials do
			amounts[material.id].Text = `{Format.number(profile.mats[material.id] or 0)} {material.name}`
		end
		for _, update in cards do
			update(profile)
		end
		local slots = Charms.slots(profile)
		local goal = Charms.MORE[slots - Charms.SLOTS + 1]
		panel.info.Text = `Worn {#profile.worn} / {slots}` .. (if goal then `   Next slot: {Charms.levels(profile)} / {goal} levels` else "")
		local def, level = selected, profile.charms[selected.id] or 0
		if shown ~= def then
			shown = def
			Kit.clear(stand)
			Kit.rays(stand, def.color, { pos = UDim2.fromScale(0.5, 0.5), size = UDim2.fromOffset(170, 170), width = 14 })
			Kit.icon(stand, `c_{def.id}`, { size = UDim2.fromOffset(176, 176), anchor = Vector2.new(0.5, 0.5), pos = UDim2.fromScale(0.5, 0.5), z = 3 })
			for i, id in { def.a, def.b } do
				if prices[i].icon then
					prices[i].icon:Destroy()
				end
				prices[i].icon = Kit.icon(prices[i].box, id, { size = UDim2.fromOffset(48, 48), pos = UDim2.fromOffset(0, -1) })
			end
			name.Text = def.name
			name.TextColor3 = def.color:Lerp(C.white, 0.4)
		end
		setDots(level, def.color:Lerp(C.white, 0.25))
		now.Text = if level > 0 then Charms.effect(def, level) else "Not forged yet"
		local full = level >= Charms.MAX
		nextUp.Text = if full then "As strong as it gets!" else `{if level > 0 then "Next" else "Gives"}: {Charms.effect(def, level + 1)}`
		local cost = Charms.cost(def, math.min(level, Charms.MAX - 1))
		for i, id in { def.a, def.b } do
			local have = profile.mats[id] or 0
			prices[i].box.Visible = not full
			prices[i].label.Text = `{Format.number(math.min(have, 99999))} / {cost[id]}`
			prices[i].label.TextColor3 = if have >= cost[id] then C.green else C.red:Lerp(C.white, 0.35)
		end
		forge.set(if full then "Complete" elseif level > 0 then `Improve to {level + 1}` else "Forge", true, if Charms.canForge(profile, def) then C.green else C.grey)
		local worn = table.find(profile.worn, def.id) ~= nil
		wear.set(if worn then "Take off" else "Wear", true, if level == 0 then C.grey elseif worn then C.red else C.blue)
	end
	panel.onOpen = refresh
	State.watch({ "mats", "charms", "worn" }, refresh)
	State.on("Forged", function(id, level)
		local def = Charms.ById[id]
		Sound.play("build")
		if panel.isOpen then
			Kit.burst(side, def.color, 22, 300, UDim2.fromOffset(163, 86))
		end
		if level == 1 or level == Charms.MAX then
			panel.close()
			Celebrate.show({
				top = if level == 1 then "NEW CHARM" else "PERFECT CHARM",
				title = def.name,
				sub = Charms.effect(def, level),
				color = def.color:Lerp(C.ink, 0.15),
				sound = "unlock",
				time = 2.4,
			})
		end
	end)
end

return CharmPanel
