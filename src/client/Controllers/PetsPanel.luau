-- Pet inventory: equip, lock, fuse, release.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Pets = require(ReplicatedStorage.Shared.Pets)
local Kit = require(script.Parent.Kit)
local State = require(script.Parent.State)

local PetsPanel = {}
local C = Kit.Colors
local PAGE = 20

function PetsPanel.start()
	local panel = Kit.panel("Pets", { title = "Pets", icon = "paw", color = C.pink })
	local grid = Kit.make("Frame", { Name = "Grid", BackgroundTransparency = 1, Size = UDim2.fromOffset(590, 412), Position = UDim2.fromOffset(2, 2) }, panel.body)
	Kit.make("UIGridLayout", { CellSize = UDim2.fromOffset(108, 94), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
	local detail = Kit.card(panel.body, { name = "Detail", color = C.cardDark, size = UDim2.new(0, 240, 1, 0), pos = UDim2.new(1, -240, 0, 0) })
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
	Kit.button(panel.body, {
		icon = "sword",
		text = "Equip Best",
		color = C.green,
		size = UDim2.fromOffset(150, 42),
		pos = UDim2.new(0, 206, 1, -46),
		onClick = function()
			State.fire("EquipBest")
		end,
	})
	Kit.button(panel.body, {
		text = "Release Common + Uncommon",
		height = 16,
		color = C.red,
		size = UDim2.fromOffset(216, 42),
		pos = UDim2.new(0, 370, 1, -46),
		onClick = function()
			local list = {}
			for uid, pet in State.profile.pets do
				local order = Config.Rarities[Pets.Defs[pet.id].rarity].order
				if order <= 2 and not pet.v and not pet.m and not pet.lock and not table.find(State.profile.equipped, uid) then
					table.insert(list, uid)
				end
			end
			if #list > 0 then
				Kit.confirm(`Release {#list} Common and Uncommon pets?\nEquipped, locked, Golden, Rainbow and mutated pets are kept.`, "Release", function()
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
		Kit.petView(detail, pet, { size = UDim2.new(1, -20, 0, 160), pos = UDim2.fromOffset(10, 4) })
		Kit.label(detail, { text = Kit.petText(pet), height = 20, wrap = true, size = UDim2.new(1, -16, 0, 44), pos = UDim2.fromOffset(8, 160) })
		Kit.label(
			detail,
			{ text = if Pets.isPaid(pet.id) then "Exclusive, can't be traded" else def.rarity, height = 18, color = rarity.color, size = UDim2.new(1, 0, 0, 20), pos = UDim2.fromOffset(0, 204) }
		)
		Kit.label(detail, { text = `Power {Format.number(Formulas.petPower(pet))}`, height = 20, size = UDim2.new(1, 0, 0, 22), pos = UDim2.fromOffset(0, 226) })
		local level = pet.lv or 1
		local bar = Kit.bar(detail, { size = UDim2.new(1, -28, 0, 20), pos = UDim2.fromOffset(14, 252), color = C.blue })
		bar.set(level / Config.PET_MAX_LEVEL, if level >= Config.PET_MAX_LEVEL then "MAX LEVEL" else `Level {level}`)
		local equipped = table.find(State.profile.equipped, uid) ~= nil
		Kit.button(detail, {
			text = if equipped then "Unequip" else "Equip",
			color = if equipped then C.grey else C.green,
			size = UDim2.new(1, -28, 0, 42),
			pos = UDim2.fromOffset(14, 282),
			onClick = function()
				State.fire("Equip", uid)
			end,
		})
		local copies = 0
		for _, other in State.profile.pets do
			if other.id == pet.id and other.v == pet.v and (not other.lock or other == pet) then
				copies += 1
			end
		end
		if pet.v ~= "Rainbow" then
			local fuse = Kit.button(detail, {
				text = "",
				color = C.gold,
				size = UDim2.new(1, -28, 0, 42),
				pos = UDim2.fromOffset(14, 332),
				onClick = function()
					State.fire("Fuse", uid)
				end,
			})
			fuse.set(`Fuse to {if pet.v then "Rainbow" else "Golden"} {copies}/{Config.FUSE_COUNT}`, copies >= Config.FUSE_COUNT)
			fuse.label.TextSize = 17
		end
		Kit.button(detail, {
			text = if pet.lock then "Unlock" else "Lock",
			height = 16,
			color = C.blue,
			size = UDim2.fromOffset(102, 40),
			pos = UDim2.fromOffset(14, 384),
			onClick = function()
				State.fire("LockPet", uid)
			end,
		})
		if not pet.lock and not equipped then
			Kit.button(detail, {
				text = "Release",
				height = 16,
				color = C.red,
				size = UDim2.fromOffset(102, 40),
				pos = UDim2.fromOffset(124, 384),
				onClick = function()
					Kit.confirm(`Release {Kit.petText(pet)}? It will be gone forever.`, "Release", function()
						State.fire("DeletePets", { uid })
					end)
				end,
			})
		end
	end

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
				text = Format.number(Formulas.petPower(pet)),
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
	State.watch({ "pets", "equipped", "upgrades", "skills" }, refresh)
end

return PetsPanel
