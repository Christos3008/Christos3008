-- Pet inventory: equip, lock, fuse, enchant, release.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Pets = require(ReplicatedStorage.Shared.Pets)
local Trips = require(ReplicatedStorage.Shared.Trips)
local Kit = require(script.Parent.Kit)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)

local PetsPanel = {}
local C = Kit.Colors
local PAGE = 20

function PetsPanel.start()
	local panel = Kit.panel("Pets", { title = "Pets", icon = "paw", color = C.pink, size = UDim2.fromOffset(920, 620) })
	local grid = Kit.make("Frame", { Name = "Grid", BackgroundTransparency = 1, Size = UDim2.fromOffset(620, 476), Position = UDim2.fromOffset(2, 2) }, panel.body)
	Kit.make("UIGridLayout", { CellSize = UDim2.fromOffset(113, 109), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
	local detail = Kit.card(panel.body, { name = "Detail", color = C.cardDark, size = UDim2.new(0, 256, 1, 0), pos = UDim2.new(1, -256, 0, 0) })
	local page, selected = 1, nil
	local refresh

	local pageLabel = Kit.label(panel.body, { height = 18, size = UDim2.fromOffset(90, 44), pos = UDim2.new(0, 50, 1, -46) })
	local function turn(by)
		return function()
			page += by
			refresh()
		end
	end
	Kit.button(panel.body, { text = "◀", color = C.blue, size = UDim2.fromOffset(46, 42), pos = UDim2.new(0, 2, 1, -46), onClick = turn(-1) })
	Kit.button(panel.body, { text = "▶", color = C.blue, size = UDim2.fromOffset(46, 42), pos = UDim2.new(0, 142, 1, -46), onClick = turn(1) })
	local function button(x, width, opts)
		opts.size, opts.pos, opts.height = UDim2.fromOffset(width, 42), UDim2.new(0, x, 1, -46), 16
		return Kit.button(panel.body, opts)
	end
	Kit.spots.equipBest = button(200, 128, {
		icon = "sword",
		text = "Equip Best",
		color = C.green,
		onClick = function()
			State.fire("EquipBest")
		end,
	}).frame
	button(334, 116, {
		icon = "star",
		text = "Fuse All",
		color = C.gold,
		onClick = function()
			State.fire("FuseAll")
		end,
	})
	button(456, 164, {
		text = "Release plain Common to Epic",
		color = C.red,
		onClick = function()
			local list = {}
			for uid, pet in State.profile.pets do
				local order = Config.Rarities[Pets.Defs[pet.id].rarity].order
				if order <= 4 and not pet.v and not pet.s and not pet.m and not pet.e and not pet.lock and not table.find(State.profile.equipped, uid) then
					table.insert(list, uid)
				end
			end
			if #list > 0 then
				Kit.confirm(`Release {#list} plain pets for coins?\nEquipped, locked, enchanted, mutated, Big and Shiny or better pets are kept.`, "Release", function()
					State.fire("DeletePets", list)
				end)
			end
		end,
	})

	local function drawDetail()
		Kit.clear(detail)
		local pet = selected and State.profile.pets[selected]
		if not pet then
			Kit.label(detail, { text = "Tap a pet to see its details.", height = 18, color = C.soft, wrap = true, size = UDim2.new(1, -30, 1, 0), pos = UDim2.fromOffset(15, 0) })
			return
		end
		local uid = selected
		local def = Pets.Defs[pet.id]
		local rarity = Config.Rarities[def.rarity]
		if rarity.order >= 5 or pet.v == "Inverted" then
			Kit.rays(detail, rarity.color, { pos = UDim2.fromOffset(128, 72), size = UDim2.fromOffset(200, 200) }).SizeConstraint = Enum.SizeConstraint.RelativeXY
		end
		Kit.petView(detail, pet, { size = UDim2.new(1, -20, 0, 138), pos = UDim2.fromOffset(10, 2), z = 2 })
		local trait = Trips.Traits[def.trait]
		Kit.chip(detail, { name = "Trait", icon = trait.icon, text = trait.name, tall = 26, height = 13, edge = trait.color, pos = UDim2.fromOffset(12, 10), z = 4 })
		Kit.label(detail, { text = Kit.petText(pet), height = 19, wrap = true, size = UDim2.new(1, -16, 0, 42), pos = UDim2.fromOffset(8, 138), z = 3 })
		Kit.label(detail, {
			text = if Pets.isPaid(pet.id) then "Exclusive, can't be traded" else `{def.rarity}   {Kit.oddsText(pet)}`,
			height = 16,
			color = rarity.color,
			size = UDim2.new(1, 0, 0, 20),
			pos = UDim2.fromOffset(0, 180),
		})
		Kit.label(detail, { text = `Power {Format.number(Formulas.petPower(pet))}`, height = 19, size = UDim2.new(1, 0, 0, 22), pos = UDim2.fromOffset(0, 200) })
		local level = pet.lv or 1
		local bar = Kit.bar(detail, { size = UDim2.new(1, -28, 0, 20), pos = UDim2.fromOffset(14, 226), color = C.blue })
		bar.set(level / Config.PET_MAX_LEVEL, if level >= Config.PET_MAX_LEVEL then "MAX LEVEL" else `Level {level}`)
		local enchant = pet.e and Formulas.levelOf(Config.Enchants, pet.e)
		Kit.label(detail, {
			name = "Enchant",
			text = if enchant then `{pet.e} {Config.EnchantLevels[pet.el].roman}: +{math.round(enchant.values[pet.el] * 100)}% {enchant.text}` else "No enchant",
			height = 15,
			color = if enchant then enchant.color else C.soft,
			size = UDim2.new(1, -8, 0, 22),
			pos = UDim2.fromOffset(4, 250),
		})
		local equipped = table.find(State.profile.equipped, uid) ~= nil
		local function row(y, opts)
			opts.size, opts.pos = UDim2.new(1, -28, 0, 42), UDim2.fromOffset(14, y)
			return Kit.button(detail, opts)
		end
		if pet.out then -- nothing can be done with it until the boat is back
			Kit.icon(detail, "boat", { size = UDim2.fromOffset(110, 110), anchor = Vector2.new(0.5, 0), pos = UDim2.new(0.5, 0, 0, 290) })
			Kit.label(detail, { name = "Away", text = "Out on an expedition", height = 18, color = C.soft, size = UDim2.new(1, 0, 0, 26), pos = UDim2.fromOffset(0, 400) })
			row(436, {
				text = "See the boats",
				color = C.blue,
				height = 17,
				onClick = function()
					Kit.panels.Trips.open()
				end,
			})
			return
		end
		row(276, {
			text = if equipped then "Unequip" else "Equip",
			color = if equipped then C.grey else C.green,
			onClick = function()
				State.fire("Equip", uid)
			end,
		})
		local into = Config.FUSE_INTO[pet.v or "Normal"]
		if into then
			local copies = 0
			for other, entry in State.profile.pets do
				if other == uid or entry.id == pet.id and entry.v == pet.v and not entry.lock and not entry.s then
					copies += 1
				end
			end
			local fuse = row(324, {
				text = "",
				color = C.gold,
				height = 17,
				onClick = function()
					State.fire("Fuse", uid)
				end,
			})
			fuse.set(`Fuse to {into} {math.min(copies, Config.FUSE_COUNT)}/{Config.FUSE_COUNT}`, copies >= Config.FUSE_COUNT)
		end
		local magic = row(372, {
			text = "",
			color = C.purple,
			height = 17,
			onClick = function()
				if enchant and pet.el >= 4 then
					Kit.confirm(`Replace {pet.e} {Config.EnchantLevels[pet.el].roman}? The old enchant is lost.`, "Enchant", function()
						State.fire("Enchant", uid)
					end)
				else
					State.fire("Enchant", uid)
				end
			end,
		})
		magic.set(`Enchant ({State.profile.shards}/{Config.ENCHANT_COST} shards)`, State.profile.shards >= Config.ENCHANT_COST)
		Kit.button(detail, {
			text = if pet.lock then "Unlock" else "Lock",
			height = 16,
			color = C.blue,
			size = UDim2.fromOffset(110, 40),
			pos = UDim2.fromOffset(14, 420),
			onClick = function()
				State.fire("LockPet", uid)
			end,
		})
		if not pet.lock and not equipped then
			Kit.button(detail, {
				text = "Release",
				height = 16,
				color = C.red,
				size = UDim2.fromOffset(110, 40),
				pos = UDim2.fromOffset(132, 420),
				onClick = function()
					Kit.confirm(`Release {Kit.petText(pet)} for coins? It will be gone forever.`, "Release", function()
						State.fire("DeletePets", { uid })
					end)
				end,
			})
		end
		local odds = {}
		for _, step in Config.EnchantLevels do
			table.insert(odds, `{step.roman} {math.round(step.chance * 1000) / 10}%`)
		end
		Kit.label(detail, {
			name = "EnchantOdds",
			text = `One of 8 enchants: {table.concat(odds, "  ")}\nGiants drop Boss Shards.`,
			height = 11,
			font = Kit.Body,
			stroke = 0,
			wrap = true,
			color = C.soft,
			size = UDim2.new(1, -16, 0, 44),
			pos = UDim2.fromOffset(8, 466),
		})
	end
	State.on("Enchanted", function(uid, kind, level)
		if panel.isOpen and uid == selected then
			local def = Formulas.levelOf(Config.Enchants, kind)
			Kit.burst(detail, def.color, 10 + level * 6, 90 + level * 25, UDim2.fromOffset(128, 72))
			Sound.play(if level >= 4 then "epic" else "good")
		end
	end)

	function refresh()
		if not panel.isOpen then
			return
		end
		local profile = State.profile
		local stats = State.stats()
		local order = Formulas.bestPets(profile.pets)
		-- Equipped pets come first.
		local sorted = {}
		for _, uid in order do
			if table.find(profile.equipped, uid) then
				table.insert(sorted, uid)
			end
		end
		for _, uid in order do
			if not table.find(profile.equipped, uid) then
				table.insert(sorted, uid)
			end
		end
		for uid, pet in profile.pets do -- and the ones at sea last
			if pet.out then
				table.insert(sorted, uid)
			end
		end
		local pages = math.max(1, math.ceil(#sorted / PAGE))
		page = math.clamp(page, 1, pages)
		pageLabel.Text = `{page} / {pages}`
		panel.info.Text = `Equipped {#profile.equipped}/{stats.slots}   Storage {#sorted}/{stats.storage}`
		Kit.clear(grid)
		for i = (page - 1) * PAGE + 1, math.min(page * PAGE, #sorted) do
			local uid = sorted[i]
			local pet = profile.pets[uid]
			Kit.petCard(grid, pet, {
				order = i,
				selected = uid == selected,
				equipped = table.find(profile.equipped, uid) ~= nil,
				text = if pet.out then "At sea" else Format.number(Formulas.petPower(pet)),
				onClick = function()
					selected = uid
					refresh()
				end,
			})
		end
		drawDetail()
	end
	panel.onOpen = function()
		panel.isOpen = true
		refresh()
	end
	-- auto roll changes pets every second or so: redraw at most twice a second
	local queued = false
	State.watch({ "pets", "equipped", "upgrades", "skills", "shards" }, function()
		if panel.isOpen and not queued then
			queued = true
			task.delay(0.15, function()
				queued = false
				refresh()
			end)
		end
	end)
end

return PetsPanel
