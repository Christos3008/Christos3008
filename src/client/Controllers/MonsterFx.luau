-- Draws the monsters (the server only keeps an invisible block for each), tapping, health bars, damage numbers,
-- knock-outs, the giant's boss bar and flying loot.
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local MonsterModel = require(ReplicatedStorage.Shared.MonsterModel)
local Blast = require(script.Parent.Blast)
local Drops = require(script.Parent.Drops)
local Hud = require(script.Parent.Hud)
local Kit = require(script.Parent.Kit)
local Meshes = require(script.Parent.Meshes)
local Rig = require(script.Parent.Rig)
local Shake = require(script.Parent.Shake)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)

local MonsterFx = {}
local player = Players.LocalPlayer
local monsters = {} -- [id] = entry
local falling = {} -- knocked out, still on screen for a moment
local effects = 0
local C = Kit.Colors
local random = Random.new()
local drawn -- folder for the models
local SEE = 230
local KNOCKOUT, COLLAPSE = 0.45, 1.7 -- seconds in the air; giants go down slowly

function MonsterFx.find(id)
	return monsters[id]
end

-- models are recycled: every island's foes look the same each time ------------------
local spare = {} -- ["zone/kind"] = { visual }
local function newVisual(name, zone, kind, scale)
	return { name = name, rig = Rig.new(MonsterModel.build(zone, kind), scale) }
end
local function takeVisual(zone, kind, scale)
	local name = `{zone}/{kind}`
	local list = spare[name]
	local visual = list and table.remove(list)
	if not visual then
		visual = newVisual(name, zone, kind, scale)
		Meshes.when(Meshes.foe(zone, kind), nil, 1, function() -- the sculpted model has arrived: swap all of this kind
			for _, old in spare[name] or {} do
				old.rig.model:Destroy()
			end
			spare[name] = nil
			for _, entry in monsters do
				if entry.visual and entry.visual.name == name and not entry.visual.rig.sizes then
					entry.visual.rig.model:Destroy()
					entry.visual = newVisual(name, zone, kind, scale)
					entry.visual.rig.model.Parent = drawn
				end
			end
		end)
	end
	visual.rig.model.Parent = drawn
	return visual
end
local function giveVisual(visual)
	Rig.squash(visual.rig, 0)
	local list = spare[visual.name] or {}
	spare[visual.name] = list
	if #list < 10 then
		visual.rig.model.Parent = nil
		table.insert(list, visual)
	else
		visual.rig.model:Destroy()
	end
end

local function anchorAt(position, life)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.Size = Vector3.one
	part.Position = position
	part.Parent = workspace.CurrentCamera
	Debris:AddItem(part, life)
	return part
end

-- how: { size, pop (starts bigger and lands), tilt, life }
local function floatText(position, text, color, how)
	if effects > 26 then
		return
	end
	effects += 1
	local life = how.life or 0.7
	local anchor = anchorAt(position + Vector3.new(random:NextNumber(-1.8, 1.8), random:NextNumber(-0.6, 0.6), random:NextNumber(-1.8, 1.8)), life + 0.1)
	local gui = Kit.make("BillboardGui", { Size = UDim2.fromOffset(340, how.size * 2), AlwaysOnTop = true, MaxDistance = 140, LightInfluence = 0 }, anchor)
	local label = Kit.label(gui, { text = text, color = color, height = how.size, stroke = if how.pop then 4 else 3 })
	label.Rotation = if how.tilt then random:NextNumber(-how.tilt, how.tilt) else 0
	local scale = Kit.make("UIScale", { Scale = if how.pop then how.pop else 0.6 }, label)
	Kit.tween(scale, { Scale = 1 }, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
	Kit.tween(gui, { StudsOffsetWorldSpace = Vector3.new(0, 4.5, 0) }, TweenInfo.new(life, Enum.EasingStyle.Quint, Enum.EasingDirection.Out))
	task.delay(life - 0.18, function()
		Kit.tween(scale, { Scale = 0 }, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.In))
	end)
	task.delay(life + 0.1, function()
		effects -= 1
	end)
end

local TITLE = { Captain = C.red, Golden = C.gold, Giant = C.pink }
local function healthBar(entry)
	if entry.kind == "Giant" then
		return -- it has the big bar at the top of the screen
	end
	if not entry.bar then
		local gui = Kit.make("BillboardGui", {
			Name = "Health",
			Size = UDim2.fromScale(6.5, 2.2),
			StudsOffsetWorldSpace = Vector3.new(0, entry.height * 0.5 + 1.8, 0),
			MaxDistance = 110,
			LightInfluence = 0,
			Adornee = entry.body,
		}, entry.body)
		if TITLE[entry.kind] then
			local title = Kit.label(gui, { text = MonsterModel.name(entry.zone, entry.kind), color = TITLE[entry.kind], size = UDim2.fromScale(1, 0.45) })
			title.TextScaled = true
		end
		local back = Kit.make("Frame", { BackgroundColor3 = C.ink, Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromScale(1, 0.5) }, gui)
		Kit.make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, back)
		Kit.make("UIStroke", { Thickness = 2, Color = C.ink }, back)
		local fill = Kit.make("Frame", { BackgroundColor3 = C.green, Size = UDim2.fromScale(1, 1) }, back)
		Kit.make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, fill)
		local label = Kit.label(back, { z = 2 })
		label.TextScaled = true
		entry.bar = { fill = fill, label = label }
	end
	local fraction = math.clamp(entry.hp / entry.maxHp, 0, 1)
	entry.bar.fill.Size = UDim2.fromScale(math.max(0.04, fraction), 1)
	entry.bar.fill.BackgroundColor3 = C.red:Lerp(C.green, fraction)
	entry.bar.label.Text = Format.number(math.ceil(entry.hp))
end

local function add(thing)
	local id = thing:GetAttribute("MonsterId")
	local body = if thing:IsA("BasePart") then thing else thing.PrimaryPart or thing:WaitForChild("Part", 5)
	if not id or not body then
		return
	end
	local kind, zone = thing:GetAttribute("Kind"), thing:GetAttribute("Zone")
	local def = Config.Monsters[kind]
	local entry = {
		id = id,
		kind = kind,
		zone = zone,
		thing = thing,
		body = body,
		position = Vector3.new(body.Position.X, 0, body.Position.Z),
		radius = math.max(body.Size.X, body.Size.Z) * 0.5 + 0.4,
		height = body.Size.Y,
		scale = if def then def.scale elseif kind == "Giant" then 5 else nil, -- nil: the meteor, which looks like itself
		hp = thing:GetAttribute("HP"),
		maxHp = thing:GetAttribute("MaxHP"),
		color = if zone > 0 then Config.Zones[zone].accent else body.Color,
		facing = random:NextNumber(0, 6.28),
		phase = random:NextNumber(0, 6.28),
		hitAt = 0,
		raid = thing:GetAttribute("Raid"), -- these walk
		born = os.clock(),
		bar = nil,
		visual = nil,
	}
	monsters[id] = entry
	thing:GetAttributeChangedSignal("HP"):Connect(function()
		local hp = thing:GetAttribute("HP")
		local lost = entry.hp - hp
		entry.hp = hp
		healthBar(entry)
		if lost > 0 then
			entry.hitAt = os.clock()
			if player:GetAttribute("Target") == id then
				local heavy = random:NextNumber() < 0.12
				entry.heavy = heavy
				floatText(
					body.Position + Vector3.new(0, entry.height * 0.4, 0),
					if heavy then `{Format.number(lost)}!` else Format.number(lost),
					if heavy then C.gold else C.white,
					if heavy then { size = 38, pop = 2.2, tilt = 10, life = 0.85 } else { size = 24, pop = 1.4, tilt = 5 }
				)
				Sound.play(if heavy then "crit" else "hit")
				local eye = workspace.CurrentCamera.CFrame.Position
				local toward = (eye - body.Position).Unit * entry.radius
				Blast.hit(body.Position + toward, entry.color, heavy)
				if heavy then
					Shake.add(if kind == "Giant" then 0.2 else 0.09)
				end
			end
		end
	end)
	if entry.hp < entry.maxHp or TITLE[kind] then
		healthBar(entry)
	end
end

-- Hops, turns, flinches and knock-outs, all in one go per frame.
local function animate()
	local parts, frames = {}, {}
	local mark = Kit.make(
		"Highlight",
		{ Name = "TargetMark", FillTransparency = 1, FillColor = C.white, OutlineColor = C.white, OutlineTransparency = 0.1, DepthMode = Enum.HighlightDepthMode.Occluded, Enabled = false },
		drawn
	)
	local sort = 0
	RunService.Heartbeat:Connect(function(dt)
		table.clear(parts)
		table.clear(frames)
		local clock = os.clock()
		local eye = workspace.CurrentCamera.CFrame.Position
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local hero = if root then root.Position else eye
		sort += dt
		local check = sort > 0.3
		if check then
			sort = 0
		end
		local targetId = player:GetAttribute("Target")
		local marked, glare = nil, 0
		for id, entry in monsters do
			if entry.scale then
				if entry.raid then
					local goal = entry.body.Position
					entry.position = entry.position:Lerp(Vector3.new(goal.X, 0, goal.Z), math.min(1, dt * 7))
				end
				if check then
					local near = (entry.position - eye).Magnitude < SEE
					if near and not entry.visual then
						entry.visual = takeVisual(entry.zone, entry.kind, entry.scale)
					elseif not near and entry.visual then
						giveVisual(entry.visual)
						entry.visual = nil
					end
				end
				local visual = entry.visual
				if visual then
					local offset = hero - entry.position
					local fighting = id == targetId
					if offset.Magnitude < 60 or fighting then
						local want = math.atan2(-offset.X, -offset.Z)
						local gap = (want - entry.facing + math.pi) % (math.pi * 2) - math.pi
						entry.facing += gap * math.min(1, dt * 5)
					end
					if fighting then
						marked = visual.rig.model
					end
					local size = entry.scale
					local t = clock * (if size > 3 then 1.6 else 3.4) + entry.phase
					local beat = math.sin(t)
					local hop = math.max(0, beat) * 0.55 * math.sqrt(size)
					local flinch = math.max(0, 1 - (clock - entry.hitAt) / 0.18)
					if fighting then -- the whole monster lights up when it is hit
						glare = flinch * (if entry.heavy then 0.85 else 0.5)
					end
					local grow = math.min(1, (clock - entry.born) / 0.35)
					local at = CFrame.new(entry.position + Vector3.new(0, hop - (1 - grow) * size * 2.5, 0))
						* CFrame.Angles(0, entry.facing, 0)
						* CFrame.Angles(flinch * 0.22, 0, math.sin(t * 0.5) * 0.05)
						* CFrame.new(0, 0, flinch * 0.6)
					if offset.Magnitude < 90 then -- crouches before every hop, stretches in the air, flattens when hit
						Rig.squash(visual.rig, (if beat < 0 then math.sin(t * 2 + math.pi) * -0.09 else beat * -0.07) + flinch * 0.24)
					end
					Rig.pose(visual.rig, at, dt, if hop > 0 then 0.6 else 0.15, parts, frames)
				end
			end
		end
		for i = #falling, 1, -1 do -- knocked out: up, over and gone
			local entry = falling[i]
			local giant = entry.kind == "Giant"
			local t = (clock - entry.diedAt) / (if giant then COLLAPSE else KNOCKOUT)
			if t >= 1 then
				giveVisual(entry.visual)
				table.remove(falling, i)
				if giant then
					Blast.big(entry.position + Vector3.new(0, 6, 0), entry.color)
					Shake.add(0.6)
					Sound.play("boom")
				else
					Blast.pop(entry.position + entry.away * 14 + Vector3.new(0, 7, 0), entry.color, entry.scale, TITLE[entry.kind] ~= nil)
				end
			elseif giant then -- trembles, bursts here and there, and sinks to its knees
				if clock > (entry.nextPop or 0) then
					entry.nextPop = clock + 0.24
					local reach = entry.radius * 0.8
					Blast.pop(
						entry.position + Vector3.new(random:NextNumber(-reach, reach), random:NextNumber(3, math.max(4, entry.height)), random:NextNumber(-reach, reach)),
						entry.color,
						1.6,
						false
					)
					Shake.add(0.12 + t * 0.15)
				end
				local shiver = math.sin(clock * 70) * 0.35 * (0.3 + t)
				local at = CFrame.new(entry.position + Vector3.new(shiver, -t * t * 2, 0)) * CFrame.Angles(0, entry.facing, 0) * CFrame.Angles(t * t * 0.5, 0, shiver * 0.08)
				Rig.squash(entry.visual.rig, t * 0.3)
				Rig.pose(entry.visual.rig, at, dt, 0.2, parts, frames)
			else
				Rig.squash(entry.visual.rig, 0.4 - t * 0.7)
				local at = CFrame.new(entry.position + entry.away * t * 14 + Vector3.new(0, math.sin(t * math.pi * 0.8) * 9, 0)) * CFrame.Angles(0, entry.facing, 0) * CFrame.Angles(t * 7, 0, t * 3)
				Rig.pose(entry.visual.rig, at, dt, 1, parts, frames)
			end
		end
		if mark.Adornee ~= marked then
			mark.Adornee = marked
			mark.Enabled = marked ~= nil
		end
		mark.FillTransparency = 1 - glare
		if #parts > 0 then
			workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end)
end

-- the giant's name and health at the top of the screen
local function bossBar()
	local row = Kit.make("Frame", { Name = "Boss", BackgroundTransparency = 1, Size = UDim2.fromOffset(560, 62), LayoutOrder = 1, Visible = false }, Hud.stack)
	local title = Kit.label(row, { name = "Title", height = 24, stroke = 3.5, color = C.gold, size = UDim2.new(1, 0, 0, 30) })
	local bar = Kit.bar(row, { size = UDim2.new(1, 0, 0, 28), pos = UDim2.fromOffset(0, 32), color = C.red, height = 17 })
	while true do
		task.wait(0.15)
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local here = nil
		if root then
			for _, entry in monsters do
				if entry.kind == "Giant" and (entry.position - root.Position).Magnitude < 150 then
					here = entry
				end
			end
		end
		row.Visible = here ~= nil
		Sound.boss(here ~= nil)
		if here then
			local left = (workspace:GetAttribute(if here.raid then "RaidAt" else `Giant{here.zone}`) or 0) - State.now()
			title.Text = `{MonsterModel.name(here.zone, "Giant")}   {Format.time(left)}`
			bar.set(here.hp / here.maxHp, `{Format.number(here.hp)} / {Format.number(here.maxHp)}`)
		end
	end
end

function MonsterFx.start()
	local folder = workspace:WaitForChild("Monsters")
	drawn = Instance.new("Folder")
	drawn.Name = "MonsterModels"
	drawn.Parent = workspace
	folder.ChildAdded:Connect(add)
	folder.ChildRemoved:Connect(function(thing)
		local id = thing:GetAttribute("MonsterId")
		local entry = id and monsters[id]
		if entry then
			monsters[id] = nil
			local eye = workspace.CurrentCamera.CFrame.Position
			if entry.visual then
				if thing:GetAttribute("Beaten") and (entry.position - eye).Magnitude < 150 then
					local away = Vector3.new(entry.position.X - eye.X, 0, entry.position.Z - eye.Z)
					entry.away = if away.Magnitude > 0.1 then away.Unit else Vector3.zAxis
					entry.diedAt = os.clock()
					table.insert(falling, entry)
					Blast.knock(entry.position + Vector3.new(0, 1.2, 0), entry.color, entry.scale)
				else
					giveVisual(entry.visual)
				end
			elseif not entry.scale then
				Blast.big(entry.position + Vector3.new(0, 6, 0), entry.color)
			end
		end
	end)
	for _, thing in folder:GetChildren() do
		task.spawn(add, thing)
	end
	animate()
	task.spawn(bossBar)

	State.on("Loot", function(list)
		local total = 0
		for index, item in list do
			total += item.c
			if index <= 3 then
				floatText(item.p + Vector3.new(0, 4, 0), `+{Format.number(item.c)}`, C.gold, { size = if item.big or item.j then 46 else 28, life = 0.9 })
				if item.g > 0 then
					floatText(item.p + Vector3.new(0, 6, 0), `+{Format.number(item.g)} 💎`, C.blue, { size = 28, life = 0.9 })
				end
				if item.j then
					floatText(item.p + Vector3.new(0, 8, 0), "JACKPOT!", C.pink, { size = 56, pop = 2.6, tilt = 6, life = 1.6 })
					Blast.jackpot(item.p + Vector3.new(0, 3, 0))
					Sound.play("jackpot")
				end
				Drops.burst(item.p, "coin", if item.big or item.j then 26 elseif item.c > 0 then 4 + math.min(5, item.g) else 0)
				if item.g > 0 then
					Drops.burst(item.p, "gem", math.min(8, math.ceil(item.g / 2)))
				end
			end
		end
		if total > 0 then
			Sound.play("shatter")
		end
	end)

	-- tapping: click, hold, or touch a monster
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { folder }
	local function tapAt(ray)
		local hit = workspace:Raycast(ray.Origin, ray.Direction * 400, params)
		local thing = hit and (if hit.Instance:GetAttribute("MonsterId") then hit.Instance else hit.Instance:FindFirstAncestorOfClass("Model"))
		local id = thing and thing:GetAttribute("MonsterId")
		if id then
			State.fire("Tap", id)
		end
	end
	local holding = false
	UserInputService.InputBegan:Connect(function(input, processed)
		if input.UserInputType == Enum.UserInputType.MouseButton1 and not processed then
			holding = true
			while holding do
				local mouse = UserInputService:GetMouseLocation()
				tapAt(workspace.CurrentCamera:ViewportPointToRay(mouse.X, mouse.Y))
				task.wait(0.14)
			end
		elseif input.KeyCode == Enum.KeyCode.ButtonR2 and not processed then -- gamepads hit whatever the pets are on
			local id = player:GetAttribute("Target")
			if id then
				State.fire("Tap", id)
			end
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			holding = false
		end
	end)
	UserInputService.TouchTapInWorld:Connect(function(position, processed)
		if not processed then
			tapAt(workspace.CurrentCamera:ScreenPointToRay(position.X, position.Y)) -- touch positions exclude the top bar
		end
	end)
end

return MonsterFx
