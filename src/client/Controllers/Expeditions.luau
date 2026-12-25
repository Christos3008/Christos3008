-- Pet expeditions on screen: the window with the trips, the crew and the postcards, and what a boat brings back.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BoatModel = require(ReplicatedStorage.Shared.BoatModel)
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Format = require(ReplicatedStorage.Shared.Format)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local PetModel = require(ReplicatedStorage.Shared.PetModel)
local Places = require(ReplicatedStorage.Shared.Places)
local Trips = require(ReplicatedStorage.Shared.Trips)
local Celebrate = require(script.Parent.Celebrate)
local Kit = require(script.Parent.Kit)
local Shake = require(script.Parent.Shake)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)
local StorePanel = require(script.Parent.StorePanel)

local Expeditions = {}
local player = Players.LocalPlayer
local C, make, rgb = Kit.Colors, Kit.make, Color3.fromRGB
local LEFT = Enum.TextXAlignment.Left
local PAPER, INK, STAR = rgb(255, 250, 238), rgb(92, 70, 60), rgb(255, 214, 70)
local FLASK = { coins = "potionCoins", luck = "potionLuck", power = "potionPower" }
local GRID = 12 -- pets on a page
local BACK = TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local function fleet(): boolean
	return player:GetAttribute("Pass_fleet") == true
end
-- Boats that wait at the pier with cargo on board.
function Expeditions.ready(): number
	local n = 0
	for _, trip in State.profile.trips do
		n += if trip.t <= State.now() then 1 else 0
	end
	return n
end
function Expeditions.boats(): number
	return Trips.boats(State.profile.sailed, fleet())
end
-- Can a boat leave right now?
function Expeditions.idle(): boolean
	for dock = 1, Expeditions.boats() do
		if not State.profile.trips[tostring(dock)] then
			return true
		end
	end
	return false
end

-- pictures ------------------------------------------------------------------------------------
-- A place under its own sky. opts: size, pos, z, radius, dark (not found yet)
local function picture(parent, id, opts)
	local def = Trips.place(id)
	local frame = make("Frame", {
		Name = "Picture",
		BackgroundColor3 = C.white,
		Size = opts.size,
		Position = opts.pos or UDim2.new(),
		ZIndex = opts.z or 1,
		ClipsDescendants = true,
	}, parent)
	Kit.corner(frame, opts.radius or 12)
	local top, low = def.sky[1], def.sky[2]
	if opts.dark then
		top, low = top:Lerp(C.ink, 0.72), low:Lerp(C.ink, 0.6)
	end
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(top, low) }, frame)
	local view = make("ViewportFrame", {
		Name = "View",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Ambient = rgb(176, 176, 196),
		LightColor = C.white,
		LightDirection = Vector3.new(0.5, -1, 0.7),
		ImageColor3 = if opts.dark then rgb(58, 48, 104) else C.white,
	}, frame)
	Places.build(id).Parent = view
	view.CurrentCamera = make("Camera", { FieldOfView = opts.fov or 28, CFrame = CFrame.lookAt(Vector3.new(0, 5.2, -13.2), Vector3.new(0, 1, 0)) }, view)
	return frame
end
local function stars(parent, count, opts) -- three stars in a row, the earned ones in gold
	local row = make(
		"Frame",
		{ Name = "Stars", BackgroundTransparency = 1, Size = UDim2.fromOffset(opts.side * 3, opts.side), Position = opts.pos, AnchorPoint = opts.anchor or Vector2.zero, ZIndex = opts.z or 2 },
		parent
	)
	for i = 1, 3 do
		Kit.label(row, {
			name = `Star{i}`,
			text = "★",
			height = opts.side,
			font = Kit.Body,
			stroke = if i <= count then 2.4 else 1.6,
			edge = if i <= count then rgb(124, 62, 16) else rgb(30, 24, 66),
			color = if i <= count then STAR else rgb(92, 84, 140),
			size = UDim2.fromOffset(opts.side, opts.side),
			pos = UDim2.fromOffset((i - 1) * opts.side, 0),
			z = opts.z or 2,
		})
	end
	return row
end
-- A postcard: the picture on paper, with its name. opts: size, pos, anchor, z, stars, rotation, line
local function postcard(parent, id, opts)
	local def = Trips.place(id)
	local gold = opts.stars == 3
	local paper = make("Frame", {
		Name = "Postcard",
		BackgroundColor3 = if gold then rgb(255, 216, 104) else PAPER,
		Size = opts.size,
		Position = opts.pos or UDim2.new(),
		AnchorPoint = opts.anchor or Vector2.zero,
		Rotation = opts.rotation or 0,
		ZIndex = opts.z or 1,
	}, parent)
	Kit.corner(paper, 14)
	Kit.stroke(paper, 4, if gold then rgb(150, 86, 20) else rgb(120, 96, 80))
	picture(paper, id, { size = UDim2.new(1, -20, 1, -92), pos = UDim2.fromOffset(10, 10), z = 2, fov = 27 })
	Kit.label(paper, { name = "Place", text = `Greetings from {def.name}!`, height = 23, stroke = 0, color = INK, size = UDim2.new(1, -20, 0, 30), pos = UDim2.new(0, 10, 1, -80), z = 3 })
	Kit.label(
		paper,
		{ name = "Line", text = def.line, height = 15, font = Kit.Body, stroke = 0, color = INK:Lerp(PAPER, 0.25), wrap = true, size = UDim2.new(1, -30, 0, 42), pos = UDim2.new(0, 15, 1, -49), z = 3 }
	)
	-- the stamp, with waves of the postmark
	local stamp = make(
		"Frame",
		{ Name = "Stamp", BackgroundColor3 = C.white, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 20), Size = UDim2.fromOffset(62, 70), Rotation = 4, ZIndex = 4 },
		paper
	)
	Kit.corner(stamp, 5)
	Kit.stroke(stamp, 1.6, rgb(150, 130, 120))
	local inner = make("Frame", { Name = "Face", BackgroundColor3 = rgb(236, 92, 92), Position = UDim2.fromOffset(5, 5), Size = UDim2.new(1, -10, 1, -10) }, stamp)
	Kit.shade(inner, rgb(204, 186, 214))
	Kit.icon(inner, "paw", { size = UDim2.fromOffset(44, 44), anchor = Vector2.new(0.5, 0.5), pos = UDim2.fromScale(0.5, 0.5), z = 5 })
	if opts.stars then
		stars(paper, opts.stars, { side = 30, pos = UDim2.fromOffset(20, 16), z = 5 })
	end
	return paper
end

-- Everything a cargo holds: { icon, amount, what it is }
local function cargo(loot)
	local list = {}
	for _, id in { "glass", "dust", "bits", "teeth" } do
		if loot.mats[id] then
			table.insert(list, { id, `+{Format.number(loot.mats[id])}` })
		end
	end
	table.insert(list, { "gem", `+{Format.number(loot.gems)}` })
	table.insert(list, { "pearl", `+{Format.number(loot.pearls)}` })
	if loot.potion then
		table.insert(list, { FLASK[loot.potion], "+1" })
	end
	return list
end
Expeditions.cargo = cargo
local function lootOf(offer, count)
	local profile = State.profile
	return Trips.loot(offer.p, offer.h, count, profile.sailed, profile.bestZone, fleet())
end
local function petsOf(uids)
	local list = {}
	for _, uid in uids do
		local pet = State.profile.pets[uid]
		if pet then
			table.insert(list, pet)
		end
	end
	return list
end
local function granted(wish, crew)
	return Trips.stars({ wish }, crew) == 1
end
-- One wish as a line: icon, text, and a tick when the crew grants it.
local function wishLine(parent, wish, done, opts)
	local text, icon, color = Trips.wish(wish)
	local row = make(
		"Frame",
		{ Name = "Wish", BackgroundColor3 = if done then rgb(34, 104, 66) else C.ink, BackgroundTransparency = if done then 0.15 else 0.5, Position = opts.pos, Size = opts.size, ZIndex = 2 },
		parent
	)
	local tall = opts.size.Y.Offset
	Kit.corner(row, tall // 2)
	Kit.icon(row, icon, { size = UDim2.fromOffset(tall + 6, tall + 6), pos = UDim2.fromOffset(-3, -3), z = 3 })
	Kit.label(row, {
		text = text,
		height = opts.height or 14,
		color = if done then rgb(190, 255, 190) else color:Lerp(C.white, 0.45),
		align = LEFT,
		size = UDim2.new(1, -tall - 32, 1, 0),
		pos = UDim2.fromOffset(tall + 8, 0),
		z = 3,
	})
	Kit.label(
		row,
		{ name = "Tick", text = if done then "✓" else "", height = (opts.height or 14) + 3, color = rgb(210, 255, 190), size = UDim2.fromOffset(20, tall), pos = UDim2.new(1, -24, 0, 0), z = 3 }
	)
	return row
end

-- the window ----------------------------------------------------------------------------------
local panel, holder
local view, slot, crew, page = "trips", 1, {}, 1
local draw

local function leftColumn(body)
	local column = make("Frame", { Name = "Boats", BackgroundTransparency = 1, Size = UDim2.fromOffset(290, 534) }, body)
	local head = Kit.card(column, { name = "Captain", size = UDim2.fromOffset(286, 76), pos = UDim2.fromOffset(2, 0) })
	Kit.icon(head, "crown", { size = UDim2.fromOffset(62, 62), pos = UDim2.fromOffset(6, 5), rotation = -8 })
	local rank = Kit.label(head, { name = "Rank", height = 20, align = LEFT, size = UDim2.new(1, -82, 0, 26), pos = UDim2.fromOffset(74, 8), z = 2 })
	local bar = Kit.bar(head, { size = UDim2.fromOffset(200, 24), pos = UDim2.fromOffset(74, 40), color = C.gold, height = 13 })
	local rows = {}
	for dock = 1, #Trips.BOATS + 1 do
		local row = Kit.card(column, { name = `Boat{dock}`, color = C.cardDark, size = UDim2.fromOffset(286, 106), pos = UDim2.fromOffset(2, 86 + (dock - 1) * 112) })
		local frame = make("Frame", { Name = "Holder", BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 9), Size = UDim2.fromOffset(92, 88), ZIndex = 2 }, row)
		local title = Kit.label(row, { name = "Title", height = 18, align = LEFT, size = UDim2.new(1, -116, 0, 24), pos = UDim2.fromOffset(110, 10), z = 2 })
		local line = Kit.label(row, {
			name = "Line",
			height = 13,
			font = Kit.Body,
			stroke = 0,
			color = C.soft,
			align = LEFT,
			wrap = true,
			valign = Enum.TextYAlignment.Top,
			size = UDim2.new(1, -120, 0, 52),
			pos = UDim2.fromOffset(110, 38),
			z = 2,
		})
		local clock = Kit.bar(row, { size = UDim2.fromOffset(164, 28), pos = UDim2.fromOffset(110, 58), color = C.blue, height = 16 })
		local open = Kit.button(row, {
			name = "Open",
			text = "OPEN",
			icon = "chest",
			height = 22,
			color = C.green,
			glint = true,
			size = UDim2.fromOffset(164, 52),
			pos = UDim2.fromOffset(110, 42),
			z = 3,
			onClick = function()
				State.fire("OpenTrip", dock)
			end,
		})
		local pass = nil
		if dock > #Trips.BOATS then
			for _, item in Catalog.Passes do
				if item.key == "fleet" and StorePanel.visible(item) then
					pass = StorePanel.buyButton(row, "pass", item, UDim2.fromOffset(164, 40), UDim2.fromOffset(110, 58))
				end
			end
		end
		rows[dock] = { row = row, frame = frame, title = title, line = line, clock = clock, open = open, pass = pass }
	end
	return function()
		local profile, now = State.profile, State.now()
		local level = Trips.captain(profile.sailed)
		rank.Text = `Captain level {level}`
		if level >= Trips.MAX_CAPTAIN then
			bar.set(1, "MAX LEVEL")
		else
			local from, to = Trips.hoursFor(level), Trips.hoursFor(level + 1)
			local function hours(x)
				return math.floor(x * 10 + 0.5) / 10
			end
			bar.set((profile.sailed - from) / (to - from), `{hours(profile.sailed)} / {hours(to)} hours at sea`)
		end
		local owned = Trips.boats(profile.sailed, fleet())
		for dock, ui in rows do
			local trip = profile.trips[tostring(dock)]
			local have = dock <= owned or trip ~= nil
			local back = trip ~= nil and trip.t <= now
			local shown = if trip then trip.p elseif have then "boat" else "locked"
			if ui.shown ~= shown then
				ui.shown = shown
				Kit.clear(ui.frame)
				if trip then
					picture(ui.frame, trip.p, { size = UDim2.fromScale(1, 1), fov = 31 })
				else
					local boat =
						Celebrate.modelView(ui.frame, BoatModel.build(dock), { pos = UDim2.fromScale(0.5, 0.5), size = UDim2.fromScale(1.15, 1.15), far = 1.75, from = Vector3.new(-0.8, 0.35, -0.75) })
					boat.ImageColor3 = if have then C.white else rgb(70, 60, 120)
					if not have then
						Kit.icon(ui.frame, "lock", { size = UDim2.fromOffset(46, 46), anchor = Vector2.new(0.5, 0.5), pos = UDim2.fromScale(0.5, 0.55), z = 4 })
					end
				end
			end
			-- the fourth boat comes with the pass, the others with the captain's level
			local paid = dock > #Trips.BOATS or (Trips.BOATS[dock] or 0) > level
			ui.row.Visible = have or ui.pass ~= nil or dock <= #Trips.BOATS
			ui.title.Text = if trip then Trips.place(trip.p).name elseif have then `Boat {dock}` elseif ui.pass then "Captain's Fleet" else `Boat {dock}`
			ui.open.frame.Visible = back
			ui.clock.frame.Visible = trip ~= nil and not back
			ui.line.Visible = not trip
			if ui.pass then
				ui.pass.frame.Visible = not have
			end
			if trip and not back then
				ui.clock.set(1 - (trip.t - now) / Trips.seconds(trip.h, fleet()), Format.time(trip.t - now))
			elseif not trip then
				ui.line.Text = if have then "Ready to sail. Pick a trip!" elseif paid and ui.pass then "+1 boat, 25% faster" else `Comes with captain level {Trips.BOATS[dock] or "?"}`
			end
		end
	end
end

local function send(index, uids)
	local offer = State.profile.offers[index]
	if not offer then
		return
	elseif #uids == 0 then
		Sound.play("bad")
		require(script.Parent.Hud).notify("You have no spare pets. Roll some more first!", "bad")
	elseif not Expeditions.idle() then
		Sound.play("bad")
		require(script.Parent.Hud).notify("All your boats are out at sea.", "bad")
	else
		State.fire("SendTrip", index, offer.p, uids)
		Sound.play("splash")
		Sound.play("swoosh", 0.8)
		view, crew = "trips", {}
	end
end

-- five trips to choose from
local function drawTrips()
	local profile = State.profile
	local idle = Expeditions.idle()
	for index, offer in profile.offers do
		local def, number = Trips.place(offer.p)
		local best = Trips.pick(profile, offer.w)
		local team = petsOf(best)
		local count = Trips.stars(offer.w, team)
		local row = Kit.card(holder, { name = `Trip{index}`, size = UDim2.fromOffset(784, 90), pos = UDim2.fromOffset(0, (index - 1) * 97) })
		picture(row, offer.p, { size = UDim2.fromOffset(132, 78), pos = UDim2.fromOffset(6, 6), z = 2, fov = 24 })
		if profile.cards[offer.p] == nil and number > 0 then
			local tag = make("Frame", { Name = "New", BackgroundColor3 = C.pink, Position = UDim2.fromOffset(-6, -6), Size = UDim2.fromOffset(54, 24), Rotation = -8, ZIndex = 5 }, row)
			Kit.corner(tag, 10)
			Kit.stroke(tag, 2.4, Kit.deep(C.pink, 0.8))
			Kit.label(tag, { text = "NEW", height = 15, edge = Kit.deep(C.pink, 0.75), z = 6 })
		end
		Kit.label(row, { name = "Place", text = def.name, height = 19, align = LEFT, size = UDim2.fromOffset(190, 26), pos = UDim2.fromOffset(150, 8), z = 2 })
		Kit.chip(row, { name = "Clock", icon = "clock", text = Trips.hoursText(offer.h / (if fleet() then Trips.FLEET else 1)), tall = 28, height = 15, pos = UDim2.fromOffset(152, 48), z = 2 })
		for i, wish in offer.w do
			wishLine(row, wish, granted(wish, team), { size = UDim2.fromOffset(190, 24), pos = UDim2.fromOffset(330, 5 + (i - 1) * 27), height = 13 })
		end
		for i, item in cargo(lootOf(offer, count)) do
			local x, y = 528 + (i - 1) % 2 * 76, 5 + (i - 1) // 2 * 27
			Kit.icon(row, item[1], { size = UDim2.fromOffset(26, 26), pos = UDim2.fromOffset(x, y), z = 3 })
			Kit.label(row, { name = "Amount", text = string.sub(item[2], 2), height = 14, align = LEFT, size = UDim2.fromOffset(48, 26), pos = UDim2.fromOffset(x + 27, y), z = 3 })
		end
		local go = Kit.button(row, {
			name = "Sail",
			text = "SAIL",
			height = 20,
			color = C.green,
			glint = idle and count == 3,
			size = UDim2.fromOffset(96, 44),
			pos = UDim2.fromOffset(682, 5),
			z = 3,
			onClick = function()
				send(index, best)
			end,
		})
		go.set("SAIL", idle and #best > 0)
		Kit.button(row, {
			name = "Crew",
			text = "Crew",
			height = 15,
			color = C.blue,
			size = UDim2.fromOffset(96, 32),
			pos = UDim2.fromOffset(682, 52),
			z = 3,
			onClick = function()
				view, slot, crew, page = "crew", index, table.clone(best), 1
				draw()
			end,
		})
		stars(row, count, { side = 18, pos = UDim2.fromOffset(268, 53), z = 3 })
	end
end

-- who goes along
local function drawCrew()
	local profile = State.profile
	local offer = profile.offers[slot]
	if not offer then
		view = "trips"
		return drawTrips()
	end
	for i = #crew, 1, -1 do -- somebody may have been released or equipped in the meantime
		local pet = profile.pets[crew[i]]
		if not pet or pet.out or table.find(profile.equipped, crew[i]) then
			table.remove(crew, i)
		end
	end
	local def = Trips.place(offer.p)
	local team = petsOf(crew)
	local count = Trips.stars(offer.w, team)
	-- left: the place and the cargo
	picture(holder, offer.p, { size = UDim2.fromOffset(262, 168), pos = UDim2.fromOffset(2, 2), radius = 18, fov = 26 })
	stars(holder, count, { side = 34, pos = UDim2.fromOffset(133, 156), anchor = Vector2.new(0.5, 0.5), z = 5 })
	Kit.label(holder, { name = "Place", text = def.name, height = 24, size = UDim2.fromOffset(262, 30), pos = UDim2.fromOffset(2, 180) })
	Kit.label(holder, { name = "Line", text = def.line, height = 14, font = Kit.Body, stroke = 0, wrap = true, color = C.soft, size = UDim2.fromOffset(250, 38), pos = UDim2.fromOffset(8, 210) })
	local hold = Kit.card(holder, { name = "Cargo", color = C.cardDark, size = UDim2.fromOffset(262, 172), pos = UDim2.fromOffset(2, 254) })
	Kit.label(hold, { text = "They bring back", height = 15, color = C.soft, size = UDim2.new(1, 0, 0, 24), pos = UDim2.fromOffset(0, 6), z = 2 })
	local loot = lootOf(offer, count)
	for i, item in cargo(loot) do
		local x, y = 16 + (i - 1) % 2 * 122, 32 + (i - 1) // 2 * 36
		Kit.icon(hold, item[1], { size = UDim2.fromOffset(38, 38), pos = UDim2.fromOffset(x, y), z = 3 })
		Kit.label(hold, { name = "Amount", text = item[2], height = 19, align = LEFT, size = UDim2.fromOffset(78, 36), pos = UDim2.fromOffset(x + 44, y), z = 3 })
	end
	Kit.label(hold, {
		name = "Xp",
		text = `+{Format.number(loot.xp)} XP for every pet`,
		height = 14,
		font = Kit.Body,
		stroke = 0,
		color = rgb(170, 255, 170),
		size = UDim2.new(1, 0, 0, 22),
		pos = UDim2.new(0, 0, 1, -28),
		z = 3,
	})
	Kit.button(holder, {
		name = "Back",
		text = "Back",
		height = 19,
		color = C.grey,
		size = UDim2.fromOffset(262, 44),
		pos = UDim2.fromOffset(2, 434),
		onClick = function()
			view = "trips"
			draw()
		end,
	})
	-- right: three places on deck, and the wishes
	for i = 1, Trips.CREW do
		local at = UDim2.fromOffset(280 + (i - 1) * 104, 2)
		local pet = team[i]
		if pet then
			Kit.petCard(holder, pet, {
				size = UDim2.fromOffset(96, 104),
				text = `Lv {pet.lv or 1}`,
				trait = true,
				onClick = function()
					table.remove(crew, i)
					draw()
				end,
			}).Position =
				at
		else
			local empty = make("Frame", { Name = "Empty", BackgroundColor3 = C.ink, BackgroundTransparency = 0.45, Position = at, Size = UDim2.fromOffset(96, 104) }, holder)
			Kit.corner(empty, 18)
			Kit.stroke(empty, 2.6, C.soft).Transparency = 0.55
			Kit.icon(empty, "paw", { size = UDim2.fromOffset(54, 54), anchor = Vector2.new(0.5, 0.5), pos = UDim2.fromScale(0.5, 0.5) }).ImageColor3 = rgb(96, 84, 150)
		end
	end
	for i, wish in offer.w do
		wishLine(holder, wish, granted(wish, team), { size = UDim2.fromOffset(192, 32), pos = UDim2.fromOffset(592, 2 + (i - 1) * 36), height = 13 })
	end
	-- the spare pets, those with a wish to grant first
	local list = Trips.spare(profile)
	local rank = {}
	for _, uid in list do
		local pet = profile.pets[uid]
		rank[uid] = Trips.stars(offer.w, { pet }) * 1e9 - math.log10(1 + Formulas.petPower(pet)) * 1e6
	end
	table.sort(list, function(a, b)
		return if rank[a] == rank[b] then a < b else rank[a] > rank[b]
	end)
	local pages = math.max(1, math.ceil(#list / GRID))
	page = math.clamp(page, 1, pages)
	Kit.label(holder, { name = "Spare", text = `Spare pets: {#list}`, height = 17, align = LEFT, size = UDim2.fromOffset(180, 38), pos = UDim2.fromOffset(284, 112) })
	Kit.button(holder, {
		name = "Auto",
		text = "Pick for me",
		icon = "star",
		height = 16,
		color = C.purple,
		size = UDim2.fromOffset(160, 38),
		pos = UDim2.fromOffset(464, 113),
		onClick = function()
			crew = Trips.pick(State.profile, offer.w)
			draw()
		end,
	})
	local function turn(by)
		return function()
			page += by
			draw()
		end
	end
	Kit.button(holder, { name = "Before", text = "◀", height = 17, color = C.blue, size = UDim2.fromOffset(40, 38), pos = UDim2.fromOffset(634, 113), onClick = turn(-1) }).set("◀", page > 1)
	Kit.label(holder, { name = "Page", text = `{page}/{pages}`, height = 16, size = UDim2.fromOffset(62, 38), pos = UDim2.fromOffset(676, 112) })
	Kit.button(holder, { name = "Next", text = "▶", height = 17, color = C.blue, size = UDim2.fromOffset(40, 38), pos = UDim2.fromOffset(742, 113), onClick = turn(1) }).set("▶", page < pages)
	local grid = make("Frame", { Name = "Grid", BackgroundTransparency = 1, Position = UDim2.fromOffset(280, 160), Size = UDim2.fromOffset(504, 262) }, holder)
	make("UIGridLayout", { CellSize = UDim2.fromOffset(77, 124), CellPadding = UDim2.fromOffset(8, 10), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
	for i = (page - 1) * GRID + 1, math.min(page * GRID, #list) do
		local uid = list[i]
		local pet = profile.pets[uid]
		local at = table.find(crew, uid)
		Kit.petCard(grid, pet, {
			order = i,
			text = `Lv {pet.lv or 1}`,
			equipped = at ~= nil,
			trait = true,
			selected = rank[uid] > 0,
			onClick = function()
				if at then
					table.remove(crew, at)
				elseif #crew < Trips.CREW then
					table.insert(crew, uid)
				else
					crew[Trips.CREW] = uid
				end
				draw()
			end,
		})
	end
	if #list == 0 then
		Kit.label(holder, {
			name = "Nobody",
			text = "All your pets are busy.\nRoll more pets, then send them out!",
			height = 20,
			color = C.soft,
			wrap = true,
			size = UDim2.fromOffset(504, 200),
			pos = UDim2.fromOffset(280, 170),
		})
	end
	local idle = Expeditions.idle()
	Kit.button(holder, {
		name = "Sail",
		text = "",
		icon = "boat",
		height = 24,
		color = C.green,
		glint = idle and #crew > 0,
		size = UDim2.fromOffset(504, 50),
		pos = UDim2.fromOffset(280, 428),
		onClick = function()
			send(slot, table.clone(crew))
		end,
	}).set(
		if not idle then "All boats are at sea" elseif #crew == 0 then "Pick at least one pet" else `SET SAIL  ({Trips.hoursText(offer.h / (if fleet() then Trips.FLEET else 1))})`,
		idle and #crew > 0
	)
end

local overlay
local function showCard(id) -- one postcard, large
	overlay = overlay or Kit.screen("Postcard", 14, 560)
	Kit.clear(overlay)
	local cover = make("TextButton", {
		Name = "Dim",
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = rgb(12, 6, 34),
		BackgroundTransparency = 0.35,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 0, 1, 200),
	}, overlay)
	local card = postcard(cover, id, { size = UDim2.fromOffset(580, 440), pos = UDim2.fromScale(0.5, 0.5), anchor = Vector2.new(0.5, 0.5), stars = State.profile.cards[id], rotation = -2, z = 2 })
	local scale = make("UIScale", { Scale = 0.6 }, card)
	Kit.tween(scale, { Scale = 1 }, BACK)
	Sound.play("open")
	cover.Activated:Connect(function()
		cover:Destroy()
		Sound.play("close")
	end)
end

local function drawCards()
	local profile = State.profile
	local have = Trips.cards(profile.cards)
	for i, prize in Trips.PRIZES do
		local done = have >= prize.cards
		local card = Kit.card(holder, { name = `Prize{i}`, color = if done then rgb(48, 142, 92) else C.card, size = UDim2.fromOffset(254, 84), pos = UDim2.fromOffset((i - 1) * 265, 2) })
		local pet = Kit.petView(card, { id = prize.pet }, { size = UDim2.fromOffset(86, 80), pos = UDim2.fromOffset(4, 0), z = 2 })
		pet.ImageColor3 = if done then C.white else rgb(190, 184, 224)
		Kit.label(card, { name = "Pet", text = prize.pet, height = 16, align = LEFT, size = UDim2.new(1, -96, 0, 24), pos = UDim2.fromOffset(92, 12), z = 2 })
		Kit.bar(card, { size = UDim2.fromOffset(146, 26), pos = UDim2.fromOffset(92, 42), color = if done then C.green else C.gold, height = 14 })
			.set(have / prize.cards, if done then "✓ Yours" else `{have} / {prize.cards}`)
	end
	local scroll = Kit.scroll(holder, { size = UDim2.fromOffset(790, 386), pos = UDim2.fromOffset(-2, 94), cell = UDim2.fromOffset(120, 122), gap = 9 })
	for index, def in Places.List do
		local best = profile.cards[def.id]
		local cell = make(
			"TextButton",
			{ Name = def.id, Text = "", AutoButtonColor = false, BackgroundColor3 = if best == 3 then rgb(255, 216, 104) elseif best then PAPER else rgb(58, 50, 112), LayoutOrder = index },
			scroll
		)
		Kit.corner(cell, 14)
		Kit.stroke(cell, 3, if best == 3 then rgb(150, 86, 20) elseif best then rgb(120, 96, 80) else C.ink)
		picture(cell, def.id, { size = UDim2.new(1, -12, 0, 76), pos = UDim2.fromOffset(6, 6), radius = 10, dark = not best, z = 2, fov = 26 })
		local open = profile.bestZone >= Trips.opensAt(index)
		if best then
			Kit.label(cell, { name = "Place", text = def.name, height = 13, stroke = 0, color = INK, size = UDim2.new(1, -6, 0, 18), pos = UDim2.fromOffset(3, 83), z = 3 })
			stars(cell, best, { side = 16, pos = UDim2.new(0.5, 0, 0, 101), anchor = Vector2.new(0.5, 0), z = 3 })
			cell.Activated:Connect(function()
				showCard(def.id)
			end)
		else
			if open then
				Kit.label(cell, { name = "Unknown", text = "?", height = 44, stroke = 4, size = UDim2.new(1, 0, 0, 76), pos = UDim2.fromOffset(0, 6), z = 4 })
			else
				Kit.icon(cell, "lock", { size = UDim2.fromOffset(46, 46), anchor = Vector2.new(0.5, 0.5), pos = UDim2.new(0.5, 0, 0, 44), z = 4 })
			end
			Kit.label(cell, {
				name = "Place",
				text = if open then "Not found yet" else `Island {Trips.opensAt(index)}`,
				height = 13,
				color = C.soft,
				size = UDim2.new(1, -6, 0, 30),
				pos = UDim2.fromOffset(3, 86),
				z = 3,
			})
		end
	end
end

local function window()
	panel = Kit.panel("Trips", { title = "Expeditions", icon = "boat", color = C.blue, size = UDim2.fromOffset(1120, 620) })
	local left = leftColumn(panel.body)
	holder = make("Frame", { Name = "Page", BackgroundTransparency = 1, Position = UDim2.fromOffset(302, 54), Size = UDim2.fromOffset(786, 480) }, panel.body)
	local tabs = {}
	for i, def in { { "trips", "Trips" }, { "cards", "Postcards" } } do
		tabs[i] = Kit.button(panel.body, {
			name = def[2],
			text = def[2],
			height = 19,
			size = UDim2.fromOffset(150, 44),
			pos = UDim2.fromOffset(302 + (i - 1) * 160, 0),
			onClick = function()
				view = def[1]
				draw()
			end,
		})
	end
	local renew = Kit.button(panel.body, {
		name = "New",
		text = "",
		height = 17,
		color = C.teal,
		size = UDim2.fromOffset(196, 44),
		pos = UDim2.fromOffset(890, 0),
		onClick = function()
			if State.now() - State.profile.offersAt >= Trips.RENEW then
				view = "trips"
				State.fire("NewTrips")
				Sound.play("swoosh", 1.2)
			else
				Sound.play("bad")
			end
		end,
	})
	local function clock()
		left()
		local wait = State.profile.offersAt + Trips.RENEW - State.now()
		renew.set(if wait > 0 then `New trips in {Format.time(wait)}` else "New trips", wait <= 0)
	end
	function draw()
		if not panel.isOpen then
			return
		end
		Kit.clear(holder)
		for i, tab in tabs do
			local on = (view == "cards") == (i == 2)
			tab.set(tab.label.Text, true, if on then C.gold else C.card)
		end
		panel.info.Text = `{Trips.cards(State.profile.cards)} / {#Places.List} postcards`
		if view == "crew" then
			drawCrew()
		elseif view == "cards" then
			drawCards()
		else
			drawTrips()
		end
		clock()
	end
	panel.onOpen = function()
		view = "trips"
		draw()
		task.spawn(function()
			while panel.isOpen do
				clock()
				task.wait(0.5)
			end
		end)
	end
	panel.onClose = function()
		Kit.clear(holder)
	end
	-- auto roll brings new pets every second or so: draw again at most twice a second, and only what shows pets
	local queued = false
	State.watch({ "trips", "offers", "sailed", "cards", "pets", "equipped", "bestZone" }, function()
		if panel.isOpen and not queued then
			queued = true
			task.delay(0.2, function()
				queued = false
				draw()
			end)
		end
	end)
end

-- a boat is unloaded ----------------------------------------------------------------------------
local function reveal(root, info)
	Kit.clear(root)
	local cover = make("TextButton", {
		Name = "Dim",
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = rgb(12, 6, 34),
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 0, 1, 200),
	}, root)
	Kit.tween(cover, { BackgroundTransparency = 0.4 }, TweenInfo.new(0.2))
	local tone = if info.s == 3 then C.gold else C.blue
	Kit.rays(cover, tone, { pos = UDim2.fromScale(0.5, 0.48), size = UDim2.fromScale(1.3, 1.3), width = 50 })
	local card =
		Kit.window(cover, tone, { Name = "TripBack", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(960, 480), ZIndex = 3, Active = true }, 10)
	local scale = make("UIScale", { Scale = 0.6 }, card)
	Kit.tween(scale, { Scale = 1 }, BACK)
	Sound.play("chest")
	Sound.duck(2)
	Kit.label(card, {
		name = "Top",
		text = "WELCOME BACK!",
		height = 34,
		stroke = 4.4,
		edge = Kit.deep(tone, 0.82),
		color = tone:Lerp(C.white, 0.55),
		size = UDim2.new(1, 0, 0, 44),
		pos = UDim2.fromOffset(0, 12),
		z = 3,
	})
	local mail = postcard(card, info.p, { size = UDim2.fromOffset(440, 330), pos = UDim2.fromOffset(250, 242), anchor = Vector2.new(0.5, 0.5), stars = info.s, rotation = -9, z = 3 })
	Kit.tween(mail, { Rotation = -3 }, TweenInfo.new(0.7, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out))
	if info.new then
		local ribbon = make(
			"Frame",
			{ Name = "New", BackgroundColor3 = C.pink, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(250, 424), Size = UDim2.fromOffset(330, 42), Rotation = 2, ZIndex = 6 },
			card
		)
		Kit.corner(ribbon, 16)
		Kit.stroke(ribbon, 3.4, Kit.deep(C.pink, 0.8))
		Kit.shade(ribbon)
		Kit.label(ribbon, { text = `New postcard!   +{Format.number(info.gems)} gems`, height = 19, edge = Kit.deep(C.pink, 0.76), z = 7 })
	end
	-- the cargo pops out piece by piece
	local items = cargo(info.l)
	local wide = if #items == 4 then 2 else 3
	for i, item in items do
		local x, y = 720 + ((i - 1) % wide - (wide - 1) / 2) * 148, 115 + (i - 1) // wide * 100
		local tile = make("Frame", {
			Name = `Loot{i}`,
			BackgroundColor3 = C.ink,
			BackgroundTransparency = 0.5,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(136, 90),
			ZIndex = 3,
		}, card)
		Kit.corner(tile, 18)
		Kit.rim(tile, 18, 3, tone, 0.4)
		Kit.icon(tile, item[1], { size = UDim2.fromOffset(68, 68), anchor = Vector2.new(0.5, 0), pos = UDim2.new(0.5, 0, 0, -6), z = 4 })
		Kit.label(tile, { name = "Amount", text = item[2], height = 23, stroke = 3, size = UDim2.new(1, 0, 0, 28), pos = UDim2.new(0, 0, 1, -32), z = 5 })
		local pop = make("UIScale", { Scale = 0 }, tile)
		task.delay(0.25 + i * 0.13, function()
			if tile.Parent then
				Kit.tween(pop, { Scale = 1 }, BACK)
				Sound.play("gem", 0.8 + i * 0.09)
			end
		end)
	end
	-- the crew has learned something
	for i, member in info.crew do
		local pet = State.profile.pets[member.uid]
		if pet then
			local tile = Kit.petCard(card, pet, { size = UDim2.fromOffset(104, 116), text = if member.to > member.from then `Lv {member.from} ▸ {member.to}` else `Lv {member.to}` })
			tile.Position = UDim2.fromOffset(668 + (i - (#info.crew + 1) / 2) * 122, 274)
			tile.ZIndex = 4
			if member.to > member.from then
				task.delay(0.5 + (#items + i) * 0.13, function()
					if tile.Parent then
						Kit.burst(tile, C.green, 10, 70, UDim2.fromScale(0.5, 0.5))
						Sound.play("good", 0.9 + i * 0.1)
					end
				end)
			end
		end
	end
	local function close()
		if not cover.Parent then
			return
		end
		cover:Destroy()
		if info.captain then
			Celebrate.show({
				top = "CAPTAIN LEVEL UP",
				title = `Captain level {info.captain}`,
				sub = if info.boat then "A new boat is waiting at the pier!" else `+{math.floor((info.captain - 1) * Trips.BONUS * 100 + 0.5)}% cargo from every trip`,
				color = C.blue,
				model = if info.boat
					then function()
						return BoatModel.build(math.min(#Trips.BOATS, Trips.boats(State.profile.sailed)))
					end
					else nil,
			})
		end
		if info.prize then
			Celebrate.show({
				top = `{Trips.cards(State.profile.cards)} POSTCARDS`,
				title = info.prize,
				sub = "This exclusive pet has moved in with you!",
				color = C.gold,
				sound = "jackpot",
				time = 4,
				model = function()
					return PetModel.build(info.prize)
				end,
			})
		end
	end
	Kit.button(card, {
		name = "Again",
		text = "New trip",
		icon = "boat",
		height = 20,
		color = C.blue,
		size = UDim2.fromOffset(204, 56),
		pos = UDim2.fromOffset(500, 406),
		z = 4,
		onClick = function()
			close()
			panel.open()
		end,
	})
	Kit.button(card, { name = "Done", text = "Nice!", height = 24, color = C.green, glint = true, size = UDim2.fromOffset(222, 56), pos = UDim2.fromOffset(714, 406), z = 4, onClick = close })
	if info.s == 3 then
		task.delay(0.4, function()
			if card.Parent then
				Kit.burst(card, STAR, 26, 420, UDim2.fromOffset(250, 230))
				Shake.add(0.2)
			end
		end)
	end
	cover.Activated:Connect(close)
	if info.new then
		Sound.play("epic")
	end
end

function Expeditions.start()
	window()
	local root = Kit.screen("TripBack", 13, 560)
	State.on("TripBack", function(info)
		-- the state of the crew arrives a moment later
		task.wait(0.15)
		reveal(root, info)
	end)
end

return Expeditions
