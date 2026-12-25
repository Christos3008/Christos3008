-- The fishing window: a log of every fish, and the rods.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Fish = require(ReplicatedStorage.Shared.Fish)
local Format = require(ReplicatedStorage.Shared.Format)
local Celebrate = require(script.Parent.Celebrate)
local Kit = require(script.Parent.Kit)
local State = require(script.Parent.State)

local FishPanel = {}
local C = Kit.Colors
-- Where pictures are taken from: the side, but flat fish from above.
function FishPanel.angle(def)
	return if def.shape == "ray" then Vector3.new(-0.8, 1.3, -0.7) else Vector3.new(-0.5, 0.35, -1)
end

function FishPanel.color(tier)
	return Config.Rarities[Fish.Tiers[tier]].color
end
-- How rare a fish is at home, with the player's rod.
function FishPanel.odds(def)
	local pool = Fish.pool(def.world, def.zone)
	return Fish.chances(State.profile.rod)[def.tier] / #pool[def.tier]
end

local function log(holder, world)
	local profile = State.profile
	local list = Kit.scroll(holder, { cell = UDim2.fromOffset(172, 176), gap = 10 })
	for _, def in Fish.List do
		if def.world == world then
			local entry = profile.fish[def.name]
			local color = FishPanel.color(def.tier)
			local card = Kit.card(list, { name = def.name, order = def.tier * 1000 + def.order, color = if entry then color:Lerp(C.ink, 0.45) else C.cardDark })
			local model = Fish.build(def.name)
			if not entry then
				for _, part in model:GetChildren() do
					part.Color, part.Material = C.ink, Enum.Material.SmoothPlastic
				end
			end
			Celebrate.modelView(card, model, { pos = UDim2.new(0.5, 0, 0, 66), size = UDim2.fromOffset(160, 106), from = FishPanel.angle(def), far = 1.95, z = 2 })
			Kit.label(card, { text = if entry then def.name else "???", height = 16, size = UDim2.new(1, -8, 0, 22), pos = UDim2.fromOffset(4, 4), z = 3 })
			Kit.label(card, { name = "Tier", text = Fish.Tiers[def.tier], height = 14, color = color, size = UDim2.new(1, -8, 0, 18), pos = UDim2.fromOffset(4, 114), z = 3 })
			Kit.label(card, {
				name = "Home",
				text = if def.everywhere then "All over this world" elseif def.zone == 0 then "Harbour and open sea" else Config.Zones[def.zone].name,
				height = 12,
				font = Kit.Body,
				stroke = 0,
				color = C.soft,
				size = UDim2.new(1, -8, 0, 16),
				pos = UDim2.fromOffset(4, 133),
			})
			Kit.label(card, {
				name = "Best",
				text = if entry then `x{Format.number(entry.n)}   best {Fish.kgText(entry.kg)}` else `1 in {Format.number(math.max(1, math.floor(1 / FishPanel.odds(def) + 0.5)))}`,
				height = 12,
				font = Kit.Body,
				stroke = 0,
				size = UDim2.new(1, -8, 0, 16),
				pos = UDim2.fromOffset(4, 151),
			})
		end
	end
end

local function rods(holder)
	local profile = State.profile
	local list = Kit.scroll(holder, { cell = UDim2.fromOffset(217, 196), gap = 10, size = UDim2.new(1, 0, 1, -40) })
	for index, rod in Fish.Rods do
		local owned, next_ = index <= profile.rod, index == profile.rod + 1
		local card = Kit.card(list, { name = `Rod{index}`, order = index, color = if index == profile.rod then C.green else C.card })
		local box = Kit.make("Frame", { Name = "Swatch", BackgroundColor3 = rod.tip:Lerp(C.ink, 0.6), Size = UDim2.new(1, -20, 0, 76), Position = UDim2.fromOffset(10, 32) }, card)
		Kit.corner(box, 14)
		Kit.shade(box)
		Celebrate.modelView(box, Fish.buildRod(index), { pos = UDim2.fromScale(0.5, 0.5), size = UDim2.fromScale(1, 1.4), from = Vector3.new(-1, 0.35, 0.1), far = 1.25, z = 2 })
		Kit.label(card, { text = rod.name, height = 19, size = UDim2.new(1, -8, 0, 24), pos = UDim2.fromOffset(4, 5) })
		Kit.label(card, {
			name = "Stats",
			text = `Fish luck x{rod.luck}   Speed x{rod.speed}`,
			height = 14,
			color = Color3.fromRGB(170, 255, 230),
			size = UDim2.new(1, -8, 0, 20),
			pos = UDim2.fromOffset(4, 112),
		})
		Kit.button(card, {
			name = "Buy",
			icon = if owned then nil else "pearl",
			text = if index == profile.rod then "In your hands" elseif owned then "Owned" else Format.number(rod.cost),
			color = if next_ and profile.pearls >= rod.cost then C.blue else C.grey,
			size = UDim2.new(1, -20, 0, 48),
			pos = UDim2.new(0, 10, 1, -58),
			onClick = function()
				if next_ then
					State.fire("BuyRod")
				end
			end,
		})
	end
	local parts = {}
	for tier, chance in Fish.chances(profile.rod) do
		table.insert(parts, `{Fish.Tiers[tier]} {string.format(if chance < 0.001 then "%.3f" else "%.1f", chance * 100)}%`)
	end
	Kit.label(holder, { name = "Odds", text = table.concat(parts, "   "), height = 14, font = Kit.Body, stroke = 0, color = C.soft, size = UDim2.new(1, 0, 0, 30), pos = UDim2.new(0, 0, 1, -34) })
end

function FishPanel.start()
	local panel = Kit.panel("Fishing", { title = "Fishing", icon = "fish", color = C.blue, size = UDim2.fromOffset(960, 620) })
	local holder = Kit.make("Frame", { Name = "Holder", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -56), Position = UDim2.fromOffset(0, 56) }, panel.body)
	local page = 1
	local tabs = {}
	local refresh
	local names = { "Rods" }
	for _, world in Config.Worlds do
		table.insert(names, world.name)
	end
	for i, name in names do
		tabs[i] = Kit.button(panel.body, {
			name = `Tab{i}`,
			text = name,
			height = 19,
			color = C.card,
			size = UDim2.fromOffset(if i == 1 then 110 else 158, 46),
			pos = UDim2.fromOffset(if i == 1 then 4 else 124 + (i - 2) * 168, 0),
			onClick = function()
				page = i
				refresh()
			end,
		})
	end
	local count = Kit.label(panel.body, { name = "Count", height = 15, color = C.soft, size = UDim2.new(1, -640, 0, 46), pos = UDim2.fromOffset(632, 0) })
	function refresh()
		if not panel.isOpen then
			return
		end
		for i, tab in tabs do
			tab.set(tab.label.Text, true, if i == page then C.teal else C.card)
		end
		local found = Fish.found(State.profile.fish)
		local goal = math.min(Fish.COUNT, (found // Fish.STEP + 1) * Fish.STEP)
		count.Text = if found >= Fish.COUNT then "Every fish caught!" else `{found} / {Fish.COUNT} kinds, gift at {goal}`
		panel.info.Text = `{Format.number(State.profile.pearls)} pearls`
		Kit.clear(holder)
		if page == 1 then
			rods(holder)
		else
			log(holder, page - 1)
		end
	end
	panel.onOpen = refresh
	function FishPanel.open(index)
		page = index or page
		if panel.isOpen then
			refresh()
		else
			panel.open()
		end
	end
	State.watch({ "rod", "pearls", "fish" }, refresh)
end

return FishPanel
