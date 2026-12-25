-- The big moments: a new island, a rebirth, a new board. A ribbon with rays and confetti that never blocks the game.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Awards = require(ReplicatedStorage.Shared.Awards)
local Boards = require(ReplicatedStorage.Shared.Boards)
local Kit = require(script.Parent.Kit)
local Shake = require(script.Parent.Shake)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)

local Celebrate = {}
local C = Kit.Colors
local make = Kit.make
local root
local queue, busy = {}, false
local CONFETTI = { C.gold, C.pink, C.teal, C.green, C.purple, C.blue }

-- A 3D thing in a frame, filling it. model stands around its own middle.
function Celebrate.modelView(parent, model, opts)
	local view = make("ViewportFrame", {
		Name = "View",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = opts.pos,
		Size = opts.size,
		Ambient = Color3.fromRGB(190, 190, 205),
		LightColor = C.white,
		LightDirection = Vector3.new(-0.6, -1, 0.8),
		ZIndex = opts.z or 3,
	}, parent)
	model.Parent = view
	local box, size = model:GetBoundingBox()
	local far = math.max(size.X, size.Y, size.Z) * (opts.far or 1.9)
	view.CurrentCamera = make("Camera", { FieldOfView = 34, CFrame = CFrame.lookAt(box.Position + (opts.from or Vector3.new(-0.7, 0.75, -0.75)).Unit * far, box.Position) }, view)
	return view
end

local function confetti(parent)
	for i = 1, 46 do
		local x, size = math.random(), math.random(8, 16)
		local bit = make("Frame", {
			Name = "Confetti",
			BackgroundColor3 = CONFETTI[i % #CONFETTI + 1],
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(x, 0, -0.05, -math.random(0, 160)),
			Size = UDim2.fromOffset(size, size * 0.6),
			Rotation = math.random(0, 180),
			ZIndex = 6,
		}, parent)
		Kit.corner(bit, 3)
		local time = 1.8 + math.random() * 1.6
		Kit.tween(
			bit,
			{ Position = UDim2.fromScale(x + (math.random() - 0.5) * 0.2, 1.1), Rotation = bit.Rotation + math.random(-700, 700) },
			TweenInfo.new(time, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
		)
		task.delay(time, bit.Destroy, bit)
	end
end

local function play(show)
	local color = show.color
	local holder = make("Frame", { Name = "Party", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, root)
	local at = UDim2.fromScale(0.5, 0.3)
	local rays = Kit.rays(holder, color, { pos = at, size = UDim2.fromScale(1.05, 1.05), width = 46 })
	local group = make("Frame", { Name = "Banner", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = at, Size = UDim2.fromOffset(760, 200), ZIndex = 3 }, holder)
	local scale = make("UIScale", { Scale = 0.3 }, group)
	for side = -1, 1, 2 do -- ribbon tails
		local tail = make("Frame", {
			Name = "Tail",
			BackgroundColor3 = Kit.deep(color, 0.45),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, side * 330, 0.5, 18),
			Size = UDim2.fromOffset(150, 62),
			Rotation = side * 5,
			ZIndex = 1,
		}, group)
		Kit.corner(tail, 12)
		Kit.stroke(tail, 4, Kit.deep(color, 0.84))
	end
	local ribbon =
		make("Frame", { Name = "Ribbon", BackgroundColor3 = color, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(640, 88), ZIndex = 2 }, group)
	Kit.corner(ribbon, 26)
	Kit.stroke(ribbon, 5, Kit.deep(color, 0.84))
	Kit.shade(ribbon, Color3.fromRGB(196, 170, 224))
	Kit.rim(ribbon, 26, 5, nil, 0.3)
	Kit.glint(ribbon, 26)
	Kit.label(
		group,
		{ name = "Top", text = show.top, height = 26, stroke = 4, edge = Kit.deep(color, 0.84), color = color:Lerp(C.white, 0.6), size = UDim2.new(1, 0, 0, 34), pos = UDim2.fromOffset(0, 14), z = 4 }
	)
	Kit.label(ribbon, { name = "Title", text = show.title, height = if #show.title > 24 then 32 else 44, stroke = 5, edge = Kit.deep(color, 0.8), z = 4 })
	Kit.label(group, { name = "Sub", text = show.sub or "", height = 22, stroke = 3.4, size = UDim2.new(1, 0, 0, 30), pos = UDim2.fromOffset(0, 152), z = 4 })
	if show.model then
		Celebrate.modelView(group, show.model(), { pos = UDim2.new(0.5, 0, 0.5, 190), size = UDim2.fromOffset(330, 230) })
	end
	Kit.tween(scale, { Scale = 1 }, TweenInfo.new(0.5, Enum.EasingStyle.Back))
	Kit.burst(holder, color, 26, 460, at)
	confetti(holder)
	Sound.duck(2.5)
	Sound.play(show.sound or "unlock")
	Shake.add(0.25)
	task.wait(show.time or 3)
	Kit.tween(scale, { Scale = 0 }, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In))
	Kit.tween(rays, { Size = UDim2.fromScale(0, 0) }, TweenInfo.new(0.25))
	task.wait(0.3)
	holder:Destroy()
end

-- show: { top, title, sub, color, model (makes a 3D model), sound, time }
function Celebrate.show(show)
	if #queue < 4 then
		table.insert(queue, show)
	end
	if busy then
		return
	end
	busy = true
	while #queue > 0 do
		play(table.remove(queue, 1))
	end
	busy = false
end

-- what the server can celebrate: kind, name, extra
Celebrate.kinds = {
	zone = function(name, zone)
		local world = Config.worldOf(zone)
		return {
			top = if (zone - 1) % Config.PER_WORLD == 0 then `WELCOME TO {string.upper(Config.Worlds[world].name)}` else "NEW ISLAND",
			title = name,
			sub = `{Config.Zones[zone].blurb}  New pets to roll!`,
			color = Config.Zones[zone].accent:Lerp(Config.Zones[zone].color, 0.2),
		}
	end,
	rebirth = function(name, count)
		return { top = `REBIRTH {count}`, title = name, sub = "Everything you earn is stronger now", color = C.purple, sound = "jackpot" }
	end,
	title = function(name, id)
		return { top = "NEW TITLE", title = name, sub = "Everyone can see it over your head", color = Awards.ById[id].color, sound = "jackpot" }
	end,
	board = function(name, id)
		return {
			top = "NEW HOVER BOARD",
			title = name,
			sub = Boards.ById[id].text,
			color = C.teal,
			model = function()
				return Boards.build(id)
			end,
		}
	end,
}

function Celebrate.start()
	root = Kit.screen("Celebrate", 20)
	State.on("Celebrate", function(kind, name, extra)
		local make_ = Celebrate.kinds[kind]
		if make_ then
			Celebrate.show(make_(name, extra))
		end
	end)
end

return Celebrate
