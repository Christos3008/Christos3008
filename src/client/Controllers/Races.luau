-- Board races on screen: the window with the courses, rings and orbs on the water, a ghost that rides at the pace of the
-- next medal, the clock, and the result.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Boards = require(ReplicatedStorage.Shared.Boards)
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Landscape = require(ReplicatedStorage.Shared.Landscape)
local Race = require(ReplicatedStorage.Shared.Race)
local Hud = require(script.Parent.Hud)
local Kit = require(script.Parent.Kit)
local Shake = require(script.Parent.Shake)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)

local Races = {}
local player = Players.LocalPlayer
local C, make, rgb = Kit.Colors, Kit.make, Color3.fromRGB
local LEFT, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
local GOLD, NEXT, LATER, ORB = rgb(255, 214, 70), rgb(255, 236, 130), rgb(150, 220, 255), rgb(110, 255, 214)
local AWAY = CFrame.new(0, -500, 0)
local folder
local runs = 0 -- counts races, so a finished one can tell that it is over

local function clockText(seconds: number): string
	return string.format("%d:%05.2f", seconds // 60, seconds % 60)
end
Races.clockText = clockText

-- things on the water ---------------------------------------------------------------------
local function ghostPart(shape, size, color, transparency, material)
	return make("Part", {
		Shape = shape,
		Size = size,
		Color = color,
		Transparency = transparency or 0,
		Material = material or Enum.Material.Neon,
		CFrame = AWAY,
		Anchored = true,
		CanCollide = false,
		CanTouch = false,
		CanQuery = false,
		CastShadow = false,
	}, folder)
end
-- a group of parts that moves as one
local function piece(list)
	local parts, offsets = {}, {}
	for i, entry in list do
		parts[i], offsets[i] = entry[1], entry[2]
	end
	return {
		parts = parts,
		move = function(cf)
			local frames = {}
			for i, offset in offsets do
				frames[i] = cf * offset
			end
			workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
		end,
		paint = function(color, transparency)
			for _, part in parts do
				part.Color, part.Transparency = color, transparency
			end
		end,
	}
end
local function newRing()
	local list, count = {}, 18
	for i = 0, count - 1 do
		local a = i / count * math.pi * 2
		local wide = 2 * math.pi * Race.RING / count + 0.6
		table.insert(list, { ghostPart(Enum.PartType.Block, Vector3.new(wide, 1.5, 1.5), NEXT), CFrame.Angles(0, 0, a) * CFrame.new(0, Race.RING, 0) })
	end
	return piece(list)
end
local function newArrow()
	local list = {}
	for side = -1, 1, 2 do
		table.insert(list, { ghostPart(Enum.PartType.Block, Vector3.new(1.1, 0.16, 4), NEXT, 0.35), CFrame.Angles(0, side * 0.72, 0) * CFrame.new(0, 0, 1.6) })
	end
	return piece(list)
end
local function newOrb()
	return piece({
		{ ghostPart(Enum.PartType.Ball, Vector3.one * 2.6, ORB), CFrame.new() },
		{ ghostPart(Enum.PartType.Ball, Vector3.one * 4.6, ORB, 0.72), CFrame.new() },
		{ ghostPart(Enum.PartType.Cylinder, Vector3.new(0.3, 7, 7), C.white, 0.5), CFrame.Angles(0, 0, 1.2) },
		{ ghostPart(Enum.PartType.Cylinder, Vector3.new(0.34, 5.8, 5.8), ORB, 0.4), CFrame.Angles(0, 0, 1.2) },
	})
end
local function newGhost(name, color)
	local model = Boards.build("comet")
	local list = {}
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			part.Transparency = 0.45
			part.Color = part.Color:Lerp(color, 0.55)
			table.insert(list, { part, part.CFrame })
			part.Parent = folder
		end
	end
	local body = ghostPart(Enum.PartType.Block, Vector3.new(2, 2.2, 1), color, 0.45, Enum.Material.ForceField)
	table.insert(list, { body, CFrame.new(0, 3.2, 0) * CFrame.Angles(0, 1.1, 0) })
	table.insert(list, { ghostPart(Enum.PartType.Ball, Vector3.one * 1.5, color, 0.35), CFrame.new(0, 5.1, 0) })
	table.insert(list, { ghostPart(Enum.PartType.Block, Vector3.new(0.9, 2.2, 0.9), color, 0.45), CFrame.new(-0.3, 1.1, 0.8) })
	table.insert(list, { ghostPart(Enum.PartType.Block, Vector3.new(0.9, 2.2, 0.9), color, 0.45), CFrame.new(0.3, 1.1, -0.8) })
	model:Destroy()
	local tag = make("BillboardGui", { Name = "Tag", Size = UDim2.fromOffset(180, 34), StudsOffsetWorldSpace = Vector3.new(0, 4.4, 0), LightInfluence = 0, MaxDistance = 500 }, body)
	Kit.label(tag, { text = name, height = 20, color = color, stroke = 3 })
	return piece(list)
end

local function flash(cf, color) -- a ring that was passed opens up and fades
	local disc = ghostPart(Enum.PartType.Cylinder, Vector3.new(0.4, Race.RING * 1.8, Race.RING * 1.8), color, 0.45)
	disc.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
	Kit.tween(disc, { Size = Vector3.new(0.2, Race.RING * 3, Race.RING * 3), Transparency = 1 }, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
	task.wait(0.45)
	disc:Destroy()
end

local WINDOW, ARROWS = 4, 14
local rings, arrows, orbs, used = {}, {}, {}, false
local function setup()
	if used then
		return
	end
	used = true
	for i = 1, WINDOW do
		rings[i] = newRing()
	end
	for i = 1, ARROWS do
		arrows[i] = newArrow()
	end
	for i = 1, 5 do
		orbs[i] = newOrb()
	end
end
local function hideAll()
	for _, list in { rings, arrows, orbs } do
		for _, thing in list do
			thing.move(AWAY)
		end
	end
end

-- the picture on every course card: isles, the line and the start
local function drawMap(parent, course)
	local wide, tall = 264, 118
	local frame = make("Frame", { Name = "Track", BackgroundColor3 = rgb(38, 96, 164), Size = UDim2.fromOffset(wide, tall), Position = UDim2.fromOffset(12, 74), ClipsDescendants = true }, parent)
	Kit.corner(frame, 14)
	Kit.stroke(frame, 2.6, rgb(20, 44, 92))
	local low, high = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, at in course.path do
		low, high = low:Min(at), high:Max(at)
	end
	-- the long way of the world runs from left to right
	local scale = math.min((wide - 28) / (high.Z - low.Z), (tall - 24) / (high.X - low.X))
	local left, top = (wide - (high.Z - low.Z) * scale) / 2, (tall - (high.X - low.X) * scale) / 2
	local function spot(at)
		return Vector2.new(left + (at.Z - low.Z) * scale, top + (at.X - low.X) * scale)
	end
	local function land(center, w, h, color)
		local at = spot(center)
		if at.X > -20 and at.X < wide + 20 and at.Y > -20 and at.Y < tall + 20 then
			local dot = make(
				"Frame",
				{ Name = "Isle", BackgroundColor3 = color, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(at.X, at.Y), Size = UDim2.fromOffset(math.max(4, w), math.max(4, h)) },
				frame
			)
			Kit.corner(dot, 40)
		end
	end
	for _, isle in Landscape.Isles do
		if isle.world == course.def.world then
			land(isle.center, isle.radius * 2 * scale, isle.radius * 2 * scale, Config.Zones[isle.theme].color:Lerp(C.white, 0.15))
		end
	end
	for zone = (course.def.world - 1) * Config.PER_WORLD + 1, course.def.world * Config.PER_WORLD do
		land(Config.zoneCenter(zone), 170 * scale, 360 * scale, Config.Zones[zone].color:Lerp(C.white, 0.05))
	end
	local every = math.max(1, #course.path // 60)
	local before = spot(course.path[1])
	for i = 1 + every, #course.path, every do
		local at = spot(course.path[i])
		local middle, way = (before + at) / 2, at - before
		local line = make("Frame", {
			Name = "Line",
			BackgroundColor3 = NEXT,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(middle.X, middle.Y),
			Size = UDim2.fromOffset(way.Magnitude + 2, 3),
			Rotation = math.deg(math.atan2(way.Y, way.X)),
			ZIndex = 2,
		}, frame)
		Kit.corner(line, 2)
		before = at
	end
	for i, at in { spot(course.path[1]), spot(course.path[#course.path]) } do
		local dot = make("Frame", {
			Name = "End",
			BackgroundColor3 = if i == 1 then C.green else C.red,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(at.X, at.Y),
			Size = UDim2.fromOffset(11, 11),
			ZIndex = 3,
		}, frame)
		Kit.corner(dot, 6)
		Kit.stroke(dot, 2, C.white)
	end
end

local function window()
	local panel = Kit.panel("Races", { title = "Board Races", icon = "flag", color = C.blue, size = UDim2.fromOffset(940, 600) })
	local world, tabs, cards, draw = 1, {}, nil, nil
	for i, def in Config.Worlds do
		tabs[i] = Kit.button(panel.body, {
			name = `World{i}`,
			text = def.name,
			height = 19,
			size = UDim2.fromOffset(180, 46),
			pos = UDim2.fromOffset(4 + (i - 1) * 190, 0),
			onClick = function()
				world = i
				draw()
			end,
		})
	end
	Kit.label(panel.body, {
		text = "Everyone rides at the same speed. Orbs give a boost!",
		height = 15,
		font = Kit.Body,
		stroke = 0,
		color = C.soft,
		align = RIGHT,
		size = UDim2.new(1, -584, 0, 46),
		pos = UDim2.fromOffset(574, 0),
	})
	function draw()
		local profile = State.profile
		panel.info.Text = `{Race.total(profile.races)} / {#Race.Courses * #Race.MEDALS} medals`
		for i, tab in tabs do
			tab.set(tab.label.Text, true, if i == world then C.teal else C.card)
		end
		if cards then
			cards:Destroy()
		end
		cards = make("Frame", { Name = "Cards", BackgroundTransparency = 1, Position = UDim2.fromOffset(4, 60), Size = UDim2.new(1, -8, 1, -60) }, panel.body)
		for _, def in Race.Courses do
			if def.world == world then
				local course, entry = Race.course(def.id), profile.races[def.id] or {}
				local card = Kit.card(cards, { name = def.id, size = UDim2.fromOffset(288, 434), pos = UDim2.fromOffset((def.kind - 1) * 302, 0) })
				Kit.label(card, { text = def.name, height = 22, size = UDim2.new(1, -10, 0, 28), pos = UDim2.fromOffset(5, 10) })
				Kit.label(card, {
					text = `{def.text}  •  {math.floor(course.length / 10) * 10} studs`,
					height = 13,
					font = Kit.Body,
					stroke = 0,
					color = C.soft,
					size = UDim2.new(1, -10, 0, 20),
					pos = UDim2.fromOffset(5, 40),
				})
				drawMap(card, course)
				for m, medal in Race.MEDALS do
					local x = 12 + (m - 1) * 66
					local slot =
						make("Frame", { Name = `Medal{m}`, BackgroundColor3 = C.ink, BackgroundTransparency = 0.5, Position = UDim2.fromOffset(x, 202), Size = UDim2.fromOffset(62, 92) }, card)
					Kit.corner(slot, 12)
					local icon = Kit.icon(slot, `medal{m}`, { size = UDim2.fromOffset(56, 56), pos = UDim2.fromOffset(3, 0) })
					local got = (entry.m or 0) >= m
					icon.ImageColor3 = if got then C.white else rgb(70, 62, 100)
					Kit.label(
						slot,
						{ text = clockText(course.medals[m]):sub(1, -2), height = 14, color = if got then medal.color else C.soft, size = UDim2.new(1, 0, 0, 18), pos = UDim2.fromOffset(0, 52) }
					)
					Kit.label(slot, {
						text = if got then "✓" else `+{Format.number(Race.medalGems(def, m))}`,
						height = 13,
						color = if got then C.green else rgb(150, 224, 255),
						size = UDim2.new(1, 0, 0, 18),
						pos = UDim2.fromOffset(0, 70),
					})
				end
				Kit.label(card, {
					name = "Best",
					text = if entry.t then `Your best  {clockText(entry.t)}` else "Not raced yet",
					height = 17,
					color = if entry.t then NEXT else C.soft,
					size = UDim2.new(1, -10, 0, 24),
					pos = UDim2.fromOffset(5, 300),
				})
				local record = workspace:GetAttribute(`Record_{def.id}`)
				local parts = if record then string.split(record, "|") else nil
				Kit.label(card, {
					name = "Record",
					text = if parts then `Server record  {clockText(tonumber(parts[1]) or 0)}  {parts[2]}` else "No server record yet",
					height = 13,
					font = Kit.Body,
					stroke = 0,
					color = C.soft,
					size = UDim2.new(1, -10, 0, 20),
					pos = UDim2.fromOffset(5, 324),
				})
				local ready = Race.unlocked(def, profile.bestZone)
				Kit.button(card, {
					name = "Start",
					text = if ready then "RACE" else "Locked",
					icon = if ready then nil else "lock",
					height = 26,
					color = if ready then C.green else C.grey,
					glint = ready,
					size = UDim2.new(1, -24, 0, 62),
					pos = UDim2.new(0, 12, 1, -76),
					onClick = function()
						if Race.unlocked(def, State.profile.bestZone) then
							panel.close()
							State.fire("StartRace", def.id)
						else
							Sound.play("bad")
						end
					end,
				})
			end
		end
	end
	panel.onOpen = function()
		world = math.max(1, Config.locate(workspace.CurrentCamera.CFrame.Position))
		draw()
	end
	State.watch({ "races", "bestZone" }, function()
		if panel.isOpen then
			draw()
		end
	end)
end

-- the clock, the rings left and the medal within reach --------------------------------------
local function panel()
	local card = make("Frame", { Name = "RacePanel", BackgroundColor3 = rgb(20, 26, 66), BackgroundTransparency = 0.1, Size = UDim2.fromOffset(500, 88), LayoutOrder = 0, Visible = false }, Hud.stack)
	Kit.corner(card, 24)
	Kit.stroke(card, 3.4, GOLD)
	local time = Kit.label(card, { name = "Time", height = 38, stroke = 3.4, align = LEFT, size = UDim2.fromOffset(190, 46), pos = UDim2.fromOffset(20, 4), z = 2 })
	local medal = Kit.icon(card, "medal1", { size = UDim2.fromOffset(52, 52), pos = UDim2.fromOffset(212, 0), z = 3 })
	local goal = Kit.label(card, { name = "Goal", height = 18, align = LEFT, size = UDim2.fromOffset(130, 24), pos = UDim2.fromOffset(266, 14), z = 2 })
	local bar = Kit.bar(card, { size = UDim2.fromOffset(372, 22), pos = UDim2.fromOffset(20, 55), color = C.teal, height = 14 })
	Kit.button(card, {
		name = "Stop",
		text = "Stop",
		height = 16,
		color = C.red,
		size = UDim2.fromOffset(80, 40),
		anchor = Vector2.new(1, 0.5),
		pos = UDim2.new(1, -12, 0.5, 0),
		z = 3,
		onClick = function()
			State.fire("LeaveRace")
		end,
	})
	local shown = 1
	return card,
		function(course, seconds, ring)
			time.Text = clockText(math.max(0, seconds))
			local best = 0
			for i, limit in course.medals do
				if seconds <= limit then
					best = i
				end
			end
			if best ~= shown then
				shown = best
				medal:Destroy()
				medal = Kit.icon(card, `medal{math.max(1, best)}`, { size = UDim2.fromOffset(52, 52), pos = UDim2.fromOffset(212, 0), z = 3 })
				medal.ImageColor3 = if best > 0 then C.white else rgb(70, 62, 100)
				if best > 0 and seconds > 1 then
					Sound.play("tab", 0.7)
				end
			end
			goal.Text = if best > 0 then clockText(course.medals[best]) else "no medal"
			goal.TextColor3 = if best > 0 then Race.MEDALS[best].color else C.soft
			bar.set((ring - 1) / #course.rings, `Ring {math.min(ring, #course.rings)} of {#course.rings}`)
		end
end

local function countdown(root, go, mine)
	local label = Kit.label(root, { name = "Count", height = 120, stroke = 8, anchor = Vector2.new(0.5, 0.5), size = UDim2.fromOffset(500, 160), pos = UDim2.fromScale(0.5, 0.4), z = 5 })
	local scale = make("UIScale", {}, label)
	local before = nil
	while runs == mine do
		local left = go - workspace:GetServerTimeNow()
		local show = if left > 0 then math.min(3, math.ceil(left)) else 0
		if show ~= before then
			before = show
			label.Text = if show > 0 then tostring(show) else "GO!"
			label.TextColor3 = ({ [0] = C.green, C.gold, C.orange or C.gold, C.red })[show]
			scale.Scale = 1.7
			Kit.tween(scale, { Scale = 1 }, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
			Sound.play(if show > 0 then "tick" else "unlock", if show > 0 then 0.8 else 1.2, if show > 0 then 3 else nil)
		end
		if show == 0 then
			break
		end
		task.wait()
	end
	task.wait(0.6)
	Kit.tween(label, { TextTransparency = 1 }, TweenInfo.new(0.3))
	task.wait(0.3)
	label:Destroy()
end

-- the result ----------------------------------------------------------------------------
local function result(root, info)
	local def, course = Race.ById[info.id], Race.course(info.id)
	local medal = Race.MEDALS[info.medal]
	local tone = if medal then medal.color else C.blue
	local old = root:FindFirstChild("Result")
	if old then
		old:Destroy()
	end
	local card =
		Kit.window(root, tone, { Name = "Result", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromOffset(500, 366), ZIndex = 6, Active = true }, 8)
	local scale = make("UIScale", { Scale = 0.6 }, card)
	Kit.tween(scale, { Scale = 1 }, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
	Kit.label(card, { text = def.name, height = 22, color = C.soft, size = UDim2.new(1, 0, 0, 28), pos = UDim2.fromOffset(0, 14), z = 2 })
	Kit.label(card, { name = "Time", text = clockText(info.time), height = 58, stroke = 5, color = C.white, size = UDim2.new(1, 0, 0, 66), pos = UDim2.fromOffset(0, 40), z = 2 })
	Kit.label(card, {
		name = "Line",
		text = if info.record then "SERVER RECORD!" elseif info.newBest then "NEW BEST!" else `Your best  {clockText(info.best)}`,
		height = 20,
		color = if info.record or info.newBest then NEXT else C.soft,
		size = UDim2.new(1, 0, 0, 26),
		pos = UDim2.fromOffset(0, 106),
		z = 2,
	})
	for m, entry in Race.MEDALS do
		local got = info.medal >= m
		local slot = make("Frame", { Name = `Medal{m}`, BackgroundTransparency = 1, Position = UDim2.fromOffset(46 + (m - 1) * 104, 138), Size = UDim2.fromOffset(96, 112), ZIndex = 2 }, card)
		local icon = Kit.icon(slot, `medal{m}`, { size = UDim2.fromOffset(88, 88), pos = UDim2.fromOffset(4, 0), z = 3 })
		icon.ImageColor3 = if got then C.white else rgb(60, 52, 92)
		Kit.label(
			slot,
			{ text = clockText(course.medals[m]):sub(1, -2), height = 15, color = if got then entry.color else C.soft, size = UDim2.new(1, 0, 0, 20), pos = UDim2.fromOffset(0, 88), z = 3 }
		)
		if got then
			icon.Visible = false
			task.delay(0.35 + m * 0.22, function()
				icon.Visible = true
				icon.Size = UDim2.fromOffset(150, 150)
				icon.Position = UDim2.fromOffset(-27, -31)
				Kit.tween(icon, { Size = UDim2.fromOffset(88, 88), Position = UDim2.fromOffset(4, 0) }, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
				Sound.play("good", 0.8 + m * 0.15)
				Shake.add(0.12)
			end)
		end
	end
	Kit.label(card, {
		name = "Reward",
		text = `+{Format.number(info.gems)} gems   +{info.bits} Star Bits`,
		height = 18,
		color = rgb(150, 224, 255),
		size = UDim2.new(1, 0, 0, 24),
		pos = UDim2.fromOffset(0, 254),
		z = 2,
	})
	local function close()
		card:Destroy()
	end
	Kit.button(card, {
		name = "Again",
		text = "Race again",
		height = 22,
		color = C.green,
		size = UDim2.fromOffset(220, 56),
		pos = UDim2.fromOffset(22, 292),
		z = 3,
		onClick = function()
			close()
			State.fire("StartRace", info.id)
		end,
	})
	Kit.button(card, { name = "Done", text = "Done", height = 22, color = C.blue, size = UDim2.fromOffset(220, 56), pos = UDim2.fromOffset(258, 292), z = 3, onClick = close })
	Sound.play(if info.won then "jackpot" else "epic")
	if info.won then
		Kit.burst(card, tone, 24, 300, UDim2.fromScale(0.5, 0.4))
	end
	task.delay(14, function()
		if card.Parent then
			close()
		end
	end)
end

-- a race, from the countdown to the end --------------------------------------------------------
local function run(root, card, update, id)
	runs += 1
	local mine = runs
	local course = Race.course(id)
	if not course then
		return
	end
	setup()
	hideAll()
	local go = player:GetAttribute("RaceGo") or workspace:GetServerTimeNow() + Race.COUNT
	local entry = State.profile.races[id]
	local target = math.min(((entry and entry.m) or 0) + 1, #Race.MEDALS)
	local pace = course.medals[target]
	local ghost = newGhost(`{Race.MEDALS[target].name} pace`, Race.MEDALS[target].color)
	local old = root:FindFirstChild("Result")
	if old then
		old:Destroy()
	end
	card.Visible = true
	task.spawn(countdown, root, go, mine)
	local ring, taken, spin = 1, {}, 0
	local function place() -- the next rings, and arrows along the line to them
		for i = 0, WINDOW - 1 do
			local index = ring + i
			local thing = rings[index % WINDOW + 1]
			if course.rings[index] then
				thing.move(course.rings[index] * CFrame.new(0, 3.4, 0))
				thing.paint(if index == #course.rings then C.white elseif i == 0 then NEXT else LATER, if i == 0 then 0 else 0.35 + i * 0.15)
			else
				thing.move(AWAY)
			end
		end
		local first = math.floor((ring - 1) / #course.rings * (#course.path - 1)) + 2
		for i, arrow in arrows do
			local index = first + (i - 1) * 2
			local at, to = course.path[index], course.path[index + 1]
			if at and to then
				local from = Vector3.new(at.X, Landscape.WATER_LEVEL + 0.5, at.Z)
				arrow.move(CFrame.lookAt(from, Vector3.new(to.X, from.Y, to.Z)))
			else
				arrow.move(AWAY)
			end
		end
	end
	place()
	local shownOrbs = {}
	while runs == mine and player:GetAttribute("Race") == id do
		local dt = task.wait()
		local now = workspace:GetServerTimeNow() - go
		local character = player.Character
		local body = character and character:FindFirstChild("HumanoidRootPart")
		if body and now >= 0 then
			local at = body.Position
			local ahead = course.rings[ring]
			if ahead and ((ahead.Position - at) * Vector3.new(1, 0, 1)).Magnitude < Race.REACH then
				task.spawn(flash, ahead * CFrame.new(0, 3.4, 0), if ring == #course.rings then C.white else NEXT)
				ring += 1
				Sound.play("gem", 0.8 + (ring % 8) * 0.07)
				if ring <= #course.rings then
					place()
				end
			elseif (player:GetAttribute("RaceRing") or 1) > ring then -- the server saw one we did not
				ring = player:GetAttribute("RaceRing")
				place()
			end
			for i, orb in course.orbs do
				if not taken[i] and ((orb - at) * Vector3.new(1, 0, 1)).Magnitude < Race.ORB_REACH then
					taken[i] = true
					Sound.play("rise", 1.8, 0.8)
					Sound.play("swoosh", 1.5)
					Shake.add(0.25)
				end
			end
			-- the five orbs that are closest ahead
			spin += dt
			table.clear(shownOrbs)
			local slot = 0
			for i, orb in course.orbs do
				if slot < #orbs and not taken[i] and (orb - at).Magnitude < 330 then
					slot += 1
					orbs[slot].move(CFrame.new(orb + Vector3.new(0, math.sin(spin * 3 + i) * 0.6, 0)) * CFrame.Angles(0, spin * 2.4, 0))
				end
			end
			for i = slot + 1, #orbs do
				orbs[i].move(AWAY)
			end
		end
		-- the ghost keeps the pace of the medal to beat
		local far = math.clamp(now / pace, 0, 1) * (#course.path - 1) + 1
		local index = math.min(#course.path - 1, math.floor(far))
		local from, to = course.path[index], course.path[index + 1]
		local spot = from:Lerp(to, far - index)
		local frame = CFrame.lookAt(Vector3.new(spot.X, Landscape.WATER_LEVEL + 1.4, spot.Z), Vector3.new(spot.X, Landscape.WATER_LEVEL + 1.4, spot.Z) + (to - from))
		ghost.move(frame * CFrame.new(5, math.sin(spin * 4) * 0.2, 0))
		update(course, now, ring)
	end
	for _, part in ghost.parts do
		part:Destroy()
	end
	if runs == mine then
		card.Visible = false
		hideAll()
	end
end

function Races.racing()
	return player:GetAttribute("Race") ~= nil
end

function Races.start()
	folder = make("Folder", { Name = "RaceFx" }, workspace)
	window()
	local root = Kit.screen("Race", 12)
	local card, update = panel()
	local function changed()
		local id = player:GetAttribute("Race")
		if id then
			run(root, card, update, id)
		end
	end
	player:GetAttributeChangedSignal("Race"):Connect(changed)
	State.on("RaceOver", function(info)
		runs += 1 -- the race on screen is over
		card.Visible = false
		if used then
			hideAll()
		end
		result(root, info)
	end)
end

return Races
