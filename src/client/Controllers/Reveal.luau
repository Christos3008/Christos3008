-- The scenes for rare pulls. A star climbs from tier to tier, and nobody knows where it stops; every tier then has its own
-- ending: a sunrise (Legendary), a meteor (Mythic), a world that shatters (Secret), an eclipse (Divine). The rarer, the longer.
-- A tap skips to the pet, a second tap closes. Also the pillar of light that everybody sees around a lucky player.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local PetModel = require(ReplicatedStorage.Shared.PetModel)
local Pets = require(ReplicatedStorage.Shared.Pets)
local Art = require(script.Parent.Art)
local Kit = require(script.Parent.Kit)
local Meshes = require(script.Parent.Meshes)
local Rig = require(script.Parent.Rig)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)

local Reveal = {}
local C, make, rgb = Kit.Colors, Kit.make, Color3.fromRGB
local rng = Random.new()
local CENTER = UDim2.fromScale(0.5, 0.45)
local MIDDLE = Vector2.new(0.5, 0.5)
local LINEAR, SINE, QUAD, BACK, EXPO = Enum.EasingStyle.Linear, Enum.EasingStyle.Sine, Enum.EasingStyle.Quad, Enum.EasingStyle.Back, Enum.EasingStyle.Exponential
local IN, OUT, BOTH = Enum.EasingDirection.In, Enum.EasingDirection.Out, Enum.EasingDirection.InOut
local NAMES = {} -- [order] = name of the tier
for name, def in Config.Rarities do
	NAMES[def.order] = name
end
-- the sky of each tier, from top to bottom
local SKIES = {
	[1] = { rgb(24, 34, 74), rgb(86, 118, 178), rgb(190, 208, 236) },
	[2] = { rgb(6, 46, 44), rgb(26, 138, 84), rgb(150, 240, 140) },
	[3] = { rgb(8, 24, 86), rgb(28, 104, 220), rgb(130, 212, 255) },
	[4] = { rgb(30, 8, 84), rgb(116, 44, 214), rgb(228, 150, 255) },
	[5] = { rgb(104, 28, 6), rgb(238, 128, 22), rgb(255, 232, 140) },
	[6] = { rgb(34, 2, 22), rgb(186, 14, 58), rgb(255, 146, 70) },
	[7] = { rgb(2, 14, 40), rgb(6, 104, 128), rgb(120, 255, 226) },
	[8] = { rgb(44, 30, 140), rgb(168, 116, 240), rgb(255, 226, 170) },
	[9] = { rgb(26, 30, 160), rgb(62, 158, 255), rgb(255, 166, 226) },
}
local INVERTED = { rgb(250, 246, 255), rgb(160, 120, 236), rgb(20, 4, 44) }

local function info(time, style, direction, delay)
	return TweenInfo.new(time, style or QUAD, direction or OUT, 0, false, delay or 0)
end
-- A painted piece; when pictures aren't allowed there is just nothing in its place.
local function pic(parent, name, props)
	if Art.has(name) then
		return Art.picture(parent, name, props)
	end
	local plain = table.clone(props)
	plain.ImageColor3, plain.ImageTransparency, plain.BackgroundTransparency = nil, nil, 1
	return make("Frame", plain, parent)
end
local function fade(object, value, how)
	if object:IsA("ImageLabel") then
		Kit.tween(object, { ImageTransparency = value }, how)
	end
end
local function off(x, y)
	return UDim2.fromOffset(x, y)
end

-- Things grow and shrink around their anchor, so words have to be held in their middle.
local function centered(label)
	local size, move = label.Size, MIDDLE - label.AnchorPoint
	label.Position += UDim2.new(size.X.Scale * move.X, size.X.Offset * move.X, size.Y.Scale * move.Y, size.Y.Offset * move.Y)
	label.AnchorPoint = MIDDLE
	return label
end

-- the stage --------------------------------------------------------------------------
local Scene = {}
Scene.__index = Scene

local function open(root, pet)
	local rarity = Config.Rarities[Pets.Defs[pet.id].rarity]
	local self = setmetatable({ pet = pet, rarity = rarity, color = rarity.color, order = rarity.order, tapped = false, shake = 0, low = State.profile.settings.lowDetail, over = false }, Scene)
	self.dim = make(
		"TextButton",
		{ Name = "Scene", Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.new(), BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ClipsDescendants = true },
		root
	)
	self.dim.Activated:Connect(function()
		self.tapped = true
	end)
	self:clear()
	return self
end
-- A clean stage: sky, then whatever is put on it.
function Scene.clear(self)
	if self.stage then
		self.stage:Destroy()
	end
	self.stage = make("Frame", { Name = "Stage", BackgroundTransparency = 1, AnchorPoint = MIDDLE, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1) }, self.dim)
	self.sky = make(
		"Frame",
		{ Name = "Sky", BackgroundColor3 = C.white, BackgroundTransparency = 1, AnchorPoint = MIDDLE, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.2, 1.2), ZIndex = 0 },
		self.stage
	)
	self.gradient = make("UIGradient", { Rotation = 90 }, self.sky)
end
function Scene.paint(self, colors, clear)
	self.gradient.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, colors[1]), ColorSequenceKeypoint.new(0.55, colors[2]), ColorSequenceKeypoint.new(1, colors[3]) })
	if clear then
		Kit.tween(self.sky, { BackgroundTransparency = clear }, info(0.25))
	else
		self.sky.BackgroundTransparency = 0
	end
end
-- Runs step(t, dt) every frame, t from 0 to 1. False when somebody tapped.
function Scene.run(self, seconds, step)
	local started, last = os.clock(), os.clock()
	while true do
		local now = os.clock()
		local t = math.min(1, (now - started) / seconds)
		if step then
			step(t, now - last)
		end
		local s = self.shake
		self.shake *= math.exp(-6 * (now - last))
		self.stage.Position = UDim2.fromScale(0.5, 0.5) + off(math.noise(now * 26, 3.5) * 60 * s, math.noise(now * 26, 8.5) * 60 * s)
		self.stage.Rotation = math.noise(now * 20, 1.5) * 4 * s
		last = now
		if self.tapped then
			return false
		elseif t >= 1 then
			return true
		end
		task.wait()
	end
end
function Scene.flash(self, color, time, from)
	local sheet = make("Frame", { Name = "Flash", BackgroundColor3 = color or C.white, BackgroundTransparency = from or 0, Size = UDim2.fromScale(1, 1), ZIndex = 20 }, self.dim)
	Kit.tween(sheet, { BackgroundTransparency = 1 }, info(time or 0.6))
	task.delay(time or 0.6, sheet.Destroy, sheet)
end
-- a wave that runs outwards
function Scene.ring(self, color, size, time, delay, at)
	local wave = pic(self.stage, "fx_ring", { AnchorPoint = MIDDLE, Position = at or CENTER, Size = off(20, 20), ImageColor3 = color, ImageTransparency = 0, ZIndex = 3 })
	Kit.tween(wave, { Size = off(size, size) }, info(time, QUAD, OUT, delay))
	fade(wave, 1, info(time, QUAD, IN, delay))
	task.delay(time + (delay or 0) + 0.05, wave.Destroy, wave)
end
-- lines that stream into the middle
function Scene.streaks(self, color, count, time)
	for _ = 1, if self.low then math.ceil(count / 3) else count do
		local angle, far = rng:NextNumber(0, math.pi * 2), rng:NextNumber(430, 800)
		local line = make("Frame", {
			Name = "Streak",
			BackgroundColor3 = if rng:NextNumber() < 0.4 then C.white else color,
			AnchorPoint = MIDDLE,
			Position = CENTER + off(math.cos(angle) * far, math.sin(angle) * far),
			Size = off(rng:NextNumber(70, 190), rng:NextNumber(2, 5)),
			Rotation = math.deg(angle),
			ZIndex = 1,
		}, self.stage)
		make("UIGradient", { Transparency = NumberSequence.new(0, 1) }, line)
		Kit.tween(line, { Position = CENTER, Size = off(8, 2) }, info(time, QUAD, IN))
		task.delay(time, line.Destroy, line)
	end
end
-- Things that drift: name, colours, how many, and where to. Every one starts at its own moment.
function Scene.drift(self, name, colors, count, make_)
	for i = 1, if self.low then math.ceil(count / 3) else count do
		local size, from, to, time, turn, z = make_(i)
		local bit = pic(
			self.stage,
			name,
			{ AnchorPoint = MIDDLE, Position = from, Size = size, ImageColor3 = colors[i % #colors + 1], ImageTransparency = 0.05, Rotation = rng:NextNumber(-40, 40), ZIndex = z or 2 }
		)
		local how = TweenInfo.new(time, LINEAR, OUT, -1, false, rng:NextNumber(0, time * 0.6))
		Kit.tween(bit, { Position = to, Rotation = bit.Rotation + (turn or 0) }, how)
	end
end
function Scene.word(self, text, color, size)
	if self.shout then
		self.shout:Destroy()
	end
	local label = Kit.label(self.stage, { name = "Word", text = text, height = size, stroke = 6, color = color, size = UDim2.new(1, 0, 0, size + 14), pos = UDim2.new(0, 0, 0.72, 0), z = 7 })
	local scale = make("UIScale", { Scale = 2.4 }, centered(label))
	Kit.tween(scale, { Scale = 1 }, info(0.22, BACK))
	self.shout = label
	return label
end

-- the climb --------------------------------------------------------------------------
-- How far does it go? { word, colour, sky }
local function steps(self)
	local list, order = {}, self.order
	local first = if order >= 5 and order <= 8 then 3 else order
	for tier = first, order do
		local name = NAMES[tier]
		table.insert(list, { word = string.upper(name) .. string.rep("!", math.max(0, tier - 4)), color = Config.Rarities[name].color, sky = SKIES[tier] })
	end
	if self.pet.v == "Rainbow" then
		table.insert(list, { word = "RAINBOW!", color = Config.Variants.Rainbow.color, sky = SKIES[9], rainbow = true })
	elseif self.pet.v == "Inverted" then
		table.insert(list, { word = "INVERTED!!!", color = Config.Variants.Inverted.color, sky = INVERTED })
	end
	if self.pet.s == "Huge" then
		table.insert(list, { word = "HUGE!!", color = Config.Sizes.Huge.color, sky = SKIES[5] })
	end
	return list
end

local function climb(self)
	local list = steps(self)
	local printed = Formulas.oneIn(self.pet) -- none for exclusive pets
	local dark = pic(self.dim, "fx_edge", { Size = UDim2.fromScale(1, 1), ImageColor3 = C.white, ZIndex = 8 })
	self.edge = dark
	local halo = pic(self.stage, "glow", { AnchorPoint = MIDDLE, Position = CENTER, Size = off(100, 100), ImageColor3 = list[1].color, ImageTransparency = 0.3, ZIndex = 2 })
	local fan = pic(self.stage, "rays", { AnchorPoint = MIDDLE, Position = CENTER, Size = off(300, 300), ImageColor3 = list[1].color, ImageTransparency = 0.75, ZIndex = 1 })
	local star = pic(self.stage, "fx_flare", { AnchorPoint = MIDDLE, Position = CENTER, Size = off(40, 40), ImageColor3 = C.white, ZIndex = 4 })
	local odds = Kit.label(self.stage, { name = "Climb", height = 34, stroke = 4, size = UDim2.new(1, 0, 0, 44), pos = UDim2.fromScale(0, 0.84), z = 7 })
	local count = #list
	Sound.duck(count * 0.8 + self.order + 4)
	Sound.play("charge")
	local shown = 40
	for i, step in list do
		local last = i == count
		-- it goes on: a jolt, a wave, a new colour
		self:paint(step.sky, 0.12)
		if i > 1 then
			self:flash(step.color:Lerp(C.white, 0.5), 0.35, 0.25)
			self.shake = 0.12 + i * 0.09
			Kit.burst(self.stage, step.color, 10 + i * 3, 260 + i * 60, CENTER)
			Sound.play("crit", 0.8 + i * 0.12)
		end
		self:ring(step.color, 420 + i * 130, 0.6)
		local word = self:word(step.word, step.color, 40 + i * 5)
		if step.rainbow then
			word.TextColor3 = C.white
			Kit.rainbow(word)
		end
		Sound.play("good", 0.75 + i * 0.13)
		Sound.play("rise", 1.5 + i * 0.12)
		if halo:IsA("ImageLabel") then
			halo.ImageColor3, fan.ImageColor3, star.ImageColor3 = step.color, step.color, step.color:Lerp(C.white, 0.72)
		end
		local size = 150 + i * 44
		local hold = 0.52 + i * 0.07 + (if last then 0.35 else 0)
		local ticks = 0
		local went = self:run(hold, function(t, dt)
			ticks += dt
			if ticks > 0.07 then
				ticks = 0
				self:streaks(step.color, 2 + i, 0.42)
				Sound.play("tick", 0.7 + (i - 1 + t) / count * 1.2)
			end
			-- towards the end it shrinks, as if that was all
			local breath = if t < 0.55 then 1 + math.sin(t * 26) * 0.04 else 1 - (t - 0.55) * (if last then 1.6 else 0.9)
			shown += (size * math.max(0.12, breath) - shown) * math.min(1, dt * 14)
			local jitter = (i + t) * 1.3
			star.Size, star.Rotation = off(shown * 1.7, shown * 1.7), (i + t) * 24
			star.Position = CENTER + off(rng:NextNumber(-jitter, jitter), rng:NextNumber(-jitter, jitter))
			halo.Size, fan.Size, fan.Rotation = off(shown * 2.6, shown * 2.6), off(shown * 4.4, shown * 4.4), -(i + t) * 40
			odds.Text = if printed then Format.oneIn(math.max(2, printed ^ (((i - 1 + t) / count) ^ 0.8))) else ""
			odds.TextColor3 = C.white:Lerp(step.color, 0.4)
		end)
		if not went then
			return
		end
	end
end

-- the endings ------------------------------------------------------------------------
local function sunrise(self) -- Legendary: the star opens like a sun
	self:clear()
	self:paint({ rgb(60, 12, 20), self.color:Lerp(rgb(200, 60, 0), 0.5), self.color })
	local sun = pic(self.stage, "fx_flare", { AnchorPoint = MIDDLE, Position = UDim2.fromScale(0.5, 0.45), Size = off(60, 60), ImageColor3 = rgb(255, 246, 206), ZIndex = 5 })
	local fans = {}
	for i = 1, 3 do
		fans[i] = pic(
			self.stage,
			"rays",
			{ AnchorPoint = MIDDLE, Position = CENTER, Size = off(60, 60), ImageColor3 = if i == 2 then C.white else self.color, ImageTransparency = 0.3 + i * 0.12, ZIndex = 2 }
		)
	end
	Sound.play("epic")
	self:ring(C.white, 1500, 0.9)
	self:ring(self.color, 1200, 0.9, 0.18)
	self.shake = 0.35
	self:run(0.85, function(t)
		local grow = 1 - (1 - t) ^ 3
		sun.Size, sun.Rotation = off(120 + 900 * grow, 120 + 900 * grow), t * 60
		for i, fan in fans do
			fan.Size, fan.Rotation = off(300 + 1500 * grow, 300 + 1500 * grow), (if i == 2 then -1 else 1) * t * 50 + i * 13
		end
	end)
end

local function meteor(self) -- Mythic: the star leaves, and comes back as fire
	self:clear()
	self:paint({ rgb(10, 2, 16), rgb(58, 4, 30), rgb(150, 30, 28) })
	local star = pic(self.stage, "fx_flare", { AnchorPoint = MIDDLE, Position = CENTER, Size = off(260, 260), ImageColor3 = rgb(255, 190, 170), ZIndex = 5 })
	Kit.tween(star, { Position = UDim2.fromScale(1.05, -0.2), Size = off(30, 30) }, info(0.42, QUAD, IN))
	Sound.play("swoosh")
	self:drift("fx_ember", { rgb(255, 150, 60), rgb(255, 80, 60), rgb(255, 220, 130) }, 34, function()
		local x, s = rng:NextNumber(0, 1), rng:NextNumber(8, 26)
		return off(s, s), UDim2.fromScale(x, 1.05), UDim2.fromScale(x + rng:NextNumber(-0.1, 0.1), -0.1), rng:NextNumber(1.4, 3)
	end)
	if not self:run(0.75) then
		return
	end
	local ball =
		pic(self.stage, "fx_meteor", { AnchorPoint = Vector2.new(0.18, 0.5), Position = UDim2.fromScale(1.1, -0.25), Size = off(200, 76), ImageColor3 = rgb(255, 176, 96), Rotation = -36, ZIndex = 6 })
	local heart = pic(
		self.stage,
		"fx_meteor",
		{ AnchorPoint = Vector2.new(0.18, 0.5), Position = UDim2.fromScale(1.1, -0.25), Size = off(120, 46), ImageColor3 = rgb(255, 250, 220), Rotation = -36, ZIndex = 7 }
	)
	Sound.play("falling", 1.3)
	local puffs = 0
	if
		not self:run(0.72, function(t, dt)
			local k = t * t
			local at = UDim2.fromScale(1.1 - 0.6 * k, -0.25 + 0.7 * k)
			local w = 240 + 900 * k
			ball.Position, ball.Size = at, off(w, w * 0.375)
			heart.Position, heart.Size = at, off(w * 0.62, w * 0.23)
			self.shake = math.max(self.shake, 0.3 * t)
			puffs += dt
			if puffs > 0.03 and not self.low then
				puffs = 0
				local s = rng:NextNumber(40, 110) * (0.4 + k)
				local puff = pic(self.stage, "fx_ember", {
					AnchorPoint = MIDDLE,
					Position = at + off(rng:NextNumber(20, 60), rng:NextNumber(-60, -10)),
					Size = off(s, s),
					ImageColor3 = rgb(255, 110, 60),
					ImageTransparency = 0.2,
					ZIndex = 5,
				})
				Kit.tween(puff, { Size = off(6, 6), Position = puff.Position + off(rng:NextNumber(0, 90), rng:NextNumber(-90, 0)) }, info(0.6))
				fade(puff, 1, info(0.6))
				task.delay(0.6, puff.Destroy, puff)
			end
		end)
	then
		return
	end
	ball:Destroy()
	heart:Destroy()
	Sound.play("boom")
	Sound.play("rocks")
	self:flash(rgb(255, 240, 210), 0.7)
	self.shake = 1.1
	local crack = pic(self.stage, "fx_crack", { AnchorPoint = MIDDLE, Position = CENTER, Size = off(300, 300), ImageColor3 = rgb(255, 200, 110), ZIndex = 4 })
	Kit.tween(crack, { Size = off(1100, 1100) }, info(0.3, EXPO))
	for i = 0, 2 do
		self:ring(if i == 1 then C.white else rgb(255, 120, 60), 1300 - i * 160, 0.8, i * 0.12)
	end
	Kit.burst(self.stage, rgb(255, 140, 60), 40, 760, CENTER)
	self:paint(SKIES[6])
	self:run(0.7)
end

local function shatter(self) -- Secret, Inverted: the picture breaks, and something is behind it
	self:clear()
	local glow = if self.pet.v == "Inverted" then C.white else self.color
	-- it gets dark and quiet
	self:paint({ rgb(4, 4, 14), rgb(8, 10, 30), rgb(12, 18, 44) })
	local dot = pic(self.stage, "fx_flare", { AnchorPoint = MIDDLE, Position = CENTER, Size = off(240, 240), ImageColor3 = glow, ZIndex = 5 })
	Kit.tween(dot, { Size = off(26, 26) }, info(0.35))
	if not self:run(0.8) then
		return
	end
	local cracks = {}
	for i = 1, 4 do
		local crack = pic(self.stage, "fx_crack", { AnchorPoint = MIDDLE, Position = CENTER, Size = off(120 * i, 120 * i), Rotation = i * 83, ImageColor3 = glow:Lerp(C.white, 0.35), ZIndex = 4 })
		Kit.tween(crack, { Size = off(250 + i * 270, 250 + i * 270) }, info(0.12, EXPO))
		table.insert(cracks, crack)
		dot.Size = off(60 + i * 70, 60 + i * 70)
		self.shake = 0.22 + i * 0.13
		self:flash(glow, 0.22, 0.75 - i * 0.1)
		Sound.play("shatter", 0.6 + i * 0.12)
		Sound.play(if i % 2 == 0 then "thunder" else "crit", 0.8 + i * 0.1)
		if not self:run(0.44 - i * 0.05) then
			return
		end
	end
	-- everything flies apart
	Sound.play("boom")
	Sound.play("shatter", 0.7)
	self:flash(C.white, 0.5)
	self.shake = 0.9
	for _, crack in cracks do
		crack:Destroy()
	end
	self:paint(if self.pet.v == "Inverted" then INVERTED else SKIES[7])
	dot.Size = off(900, 900)
	local pieces = if self.low then 14 else 40
	for i = 1, pieces do
		local a, r, s = i / pieces * math.pi * 2 * 3, rng:NextNumber(60, 420), rng:NextNumber(70, 230)
		local shard = pic(self.stage, "fx_shard", {
			AnchorPoint = MIDDLE,
			Position = CENTER + off(math.cos(a) * r, math.sin(a) * r * 0.7),
			Size = off(s, s * 1.25),
			Rotation = rng:NextNumber(0, 360),
			ImageColor3 = glow:Lerp(rgb(20, 30, 80), rng:NextNumber(0, 0.6)),
			ZIndex = 6,
		})
		Kit.tween(
			shard,
			{ Position = CENTER + off(math.cos(a) * (r * 1.6 + 700), math.sin(a) * (r + 460) + 200), Rotation = shard.Rotation + rng:NextNumber(-300, 300), Size = off(s * 1.7, s * 2.1) },
			info(rng:NextNumber(0.7, 1.1), QUAD, OUT)
		)
		fade(shard, 1, info(0.5, QUAD, IN, 0.45))
		task.delay(1.15, shard.Destroy, shard)
	end
	self:ring(C.white, 1400, 0.7)
	self:run(0.75)
end

local function eclipse(self) -- Divine: a black sun, pillars of light, and then the sky opens
	self:clear()
	self:paint({ rgb(4, 2, 16), rgb(18, 10, 52), rgb(52, 24, 96) })
	local gold, night = rgb(255, 236, 170), rgb(196, 160, 255)
	local crown = pic(self.stage, "rays", { AnchorPoint = MIDDLE, Position = CENTER, Size = off(200, 200), ImageColor3 = gold, ImageTransparency = 0.7, ZIndex = 1 })
	local sun = pic(self.stage, "fx_eclipse", { AnchorPoint = MIDDLE, Position = UDim2.fromScale(0.5, 1.4), Size = off(520, 520), ImageColor3 = gold, ZIndex = 4 })
	Sound.play("giant", 0.8)
	Sound.play("portal", 0.7)
	if
		not self:run(1.25, function(t)
			local k = 1 - (1 - t) ^ 3
			sun.Position = UDim2.fromScale(0.5, 1.4 - 0.95 * k)
			sun.Rotation = t * 14
			crown.Size, crown.Rotation = off(300 + 1500 * k, 300 + 1500 * k), t * 30
			crown.Position = sun.Position
		end)
	then
		return
	end
	for i, x in { 0.14, 0.86, 0.32, 0.68, 0.5 } do -- one pillar after the other
		local last = i == 5
		local width = if last then 620 else 250
		local beam = pic(self.stage, "fx_beam", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(x, -0.02),
			Size = UDim2.new(0, width * 2.4, 0, 0),
			ImageColor3 = if i % 2 == 0 then night else gold,
			ImageTransparency = 0.05,
			ZIndex = if last then 6 else 3,
		})
		Kit.tween(beam, { Size = UDim2.new(0, width, 1.12, 0) }, info(0.16, EXPO))
		self:ring(if i % 2 == 0 then night else gold, if last then 1500 else 420, 0.6, 0.08, UDim2.fromScale(x, 0.94))
		self.shake = 0.3 + i * 0.12
		self:flash(gold, 0.25, 0.86 - i * 0.07)
		Sound.play("boom", 0.7 + i * 0.12)
		Sound.play("gem", 0.6 + i * 0.12)
		if not self:run(if last then 0.7 else 0.42 - i * 0.03, function(t)
			sun.Rotation += 0.3
			if last then
				sun.Size = off(520 + 900 * t * t, 520 + 900 * t * t)
			end
		end) then
			return
		end
	end
	local sheet = make("Frame", { Name = "White", BackgroundColor3 = rgb(255, 252, 240), BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 19 }, self.dim)
	Kit.tween(sheet, { BackgroundTransparency = 0 }, info(0.35))
	Sound.play("epic", 1.2)
	self:run(0.5)
	sheet:Destroy()
end

local function summon(self) -- Exclusive: a circle of old signs opens, and calls it
	self:clear()
	self:paint({ rgb(14, 8, 60), rgb(48, 40, 170), rgb(150, 70, 200) })
	local pink, blue = rgb(255, 130, 224), self.color
	local seals = {}
	for i = 1, 3 do
		seals[i] =
			pic(self.stage, "fx_seal", { AnchorPoint = MIDDLE, Position = CENTER, Size = off(10, 10), ImageColor3 = if i == 2 then pink else blue, ImageTransparency = 0.1 + i * 0.12, ZIndex = 3 })
	end
	local core = pic(self.stage, "fx_flare", { AnchorPoint = MIDDLE, Position = CENTER, Size = off(120, 120), ImageColor3 = C.white, ZIndex = 5 })
	Sound.play("portal")
	Sound.play("charge", 1.2)
	local ticks = 0
	if
		not self:run(1.3, function(t, dt)
			local grow = 1 - (1 - t) ^ 3
			for i, seal in seals do
				local size = (260 + i * 220) * math.clamp(grow * 3 - i * 0.6, 0.02, 1)
				seal.Size, seal.Rotation = off(size, size), (if i == 2 then -1 else 1) * (t * 120 + t * t * 200) / i
			end
			core.Size, core.Rotation = off(120 + 220 * t, 120 + 220 * t), t * 90
			ticks += dt
			if ticks > 0.06 then
				ticks = 0
				self:streaks(if t > 0.5 then pink else blue, 4, 0.4)
			end
		end)
	then
		return
	end
	for i, seal in seals do -- it opens
		Kit.tween(seal, { Size = off(1500 + i * 200, 1500 + i * 200), Rotation = seal.Rotation + 90 }, info(0.6, EXPO, OUT, i * 0.05))
		fade(seal, 1, info(0.6))
	end
	Sound.play("boom")
	self.shake = 0.6
	self:flash(C.white, 0.6)
	self:ring(blue, 1500, 0.7)
	self:ring(pink, 1300, 0.7, 0.12)
	self:run(0.5, function(t)
		core.Size = off(340 + 700 * t, 340 + 700 * t)
	end)
end

-- the pet ----------------------------------------------------------------------------
-- Alive in a window of its own: it hops when it lands, flaps and wags, and turns to show itself.
local function actor(self, side)
	local pet = self.pet
	local view = make("ViewportFrame", {
		Name = "Pet",
		BackgroundTransparency = 1,
		AnchorPoint = MIDDLE,
		Position = CENTER,
		Size = off(side, side),
		Ambient = rgb(186, 184, 205),
		LightColor = C.white,
		LightDirection = Vector3.new(-0.6, -1, 0.8),
		ZIndex = 5,
	}, self.stage)
	local camera = make("Camera", { FieldOfView = 30 }, view)
	view.CurrentCamera = camera
	local rig, center, radius, stale = nil, nil, nil, true
	local function better()
		stale = true
	end
	Meshes.when(Meshes.pet(pet.id), nil, 1, better)
	if Meshes.paint(pet.v) then
		Meshes.when(Meshes.pet(pet.id), pet.v, 1, better)
	end
	local parts, frames = {}, {}
	local function step(time, dt)
		if stale then
			stale = false
			if rig then
				rig.model:Destroy()
			end
			local model = PetModel.build(pet.id, pet.v, nil)
			center, radius = PetModel.bounds(model)
			rig = Rig.new(model, 1)
			model.Parent = view
		end
		-- lands, bounces, and jumps for joy now and then
		local beat = time % 2.6
		local hop = if time < 0.5 then 0 elseif beat < 0.5 then math.sin(beat / 0.5 * math.pi) elseif beat < 0.9 then math.sin((beat - 0.5) / 0.4 * math.pi) * 0.45 else 0
		local flat = if beat > 0.9 and beat < 1.15 then math.sin((beat - 0.9) / 0.25 * math.pi) * 0.12 else 0
		Rig.squash(rig, flat)
		table.clear(parts)
		table.clear(frames)
		local ground = CFrame.new(0, -1 + hop * radius * 0.24, 0)
		Rig.pose(rig, ground * CFrame.Angles(0, if beat < 0.5 and time > 2.6 then beat / 0.5 * math.pi * 2 else 0, 0), dt, if hop > 0 then 1 else 0.25, parts, frames)
		for i, part in parts do
			part.CFrame = frames[i]
		end
		local around = CFrame.Angles(0, math.sin(time * 1.1) * 0.5, 0)
		camera.CFrame = CFrame.lookAt(center + around * (Vector3.new(-0.42, 0.24, -0.88) * radius * 4.15), center + Vector3.new(0, radius * 0.16, 0))
	end
	return view, step
end

local function finale(self)
	self:clear()
	self.tapped = false
	if self.edge then
		self.edge:Destroy()
	end
	local pet, order, color, stage = self.pet, self.order, self.color, self.stage
	local inverted = pet.v == "Inverted"
	self:paint(if inverted then INVERTED else SKIES[order])
	Sound.play("boom")
	Sound.reveal(order)
	self:flash(C.white, 0.8)
	self.shake = 0.3

	-- what is behind it
	if order >= 6 then
		for i, side in if order >= 8 then { 640, 1080 } else { 640 } do
			local seal = pic(stage, "fx_seal", {
				AnchorPoint = MIDDLE,
				Position = CENTER,
				Size = off(side, side),
				ImageColor3 = if inverted then rgb(120, 70, 220) else color:Lerp(C.white, 0.6),
				ImageTransparency = 0.3 + i * 0.12,
				ZIndex = 3,
			})
			Kit.tween(seal, { Rotation = if i == 1 then 360 else -360 }, TweenInfo.new(30 * i, LINEAR, OUT, -1))
		end
	end
	Kit.rays(stage, color, { pos = CENTER, size = UDim2.fromScale(1.9, 1.9), width = 64, fade = if order >= 6 then 0.5 else 0.3 })
	Kit.light(stage, { pos = CENTER, size = off(780, 780), z = 2 })(color, 0.1)
	Kit.light(stage, { pos = CENTER, size = off(480, 480), z = 2 })(C.white, 0.3)
	local orbit = {}
	if order == 8 then
		for i, x in { 0.1, 0.27, 0.73, 0.9 } do
			local beam = pic(stage, "fx_beam", {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(x, -0.12),
				Size = UDim2.new(0, 230, 1.2, 0),
				ImageColor3 = if i % 2 == 0 then rgb(255, 214, 246) else rgb(255, 244, 196),
				ImageTransparency = 0.35,
				Rotation = (0.5 - x) * 18,
				ZIndex = 1,
			})
			Kit.tween(
				beam,
				{ Rotation = beam.Rotation + (if i % 2 == 0 then 5 else -5), ImageTransparency = beam:IsA("ImageLabel") and 0.6 or nil },
				TweenInfo.new(2.2 + i * 0.3, SINE, BOTH, -1, true)
			)
		end
		for i, spot in { { 0.12, 1.02, 640 }, { 0.88, 1.03, 700 }, { 0.42, 1.09, 620 }, { 0.66, 1.1, 560 } } do
			local cloud = pic(stage, "fx_cloud", {
				AnchorPoint = MIDDLE,
				Position = UDim2.fromScale(spot[1], spot[2]),
				Size = off(spot[3], spot[3] * 0.4375),
				ImageColor3 = if i > 2 then C.white else rgb(255, 232, 246),
				ZIndex = if i > 2 then 6 else 3,
			})
			Kit.tween(cloud, { Position = cloud.Position + off(if i % 2 == 0 then -50 else 50, 0) }, TweenInfo.new(7, SINE, BOTH, -1, true))
		end
		self:drift("fx_feather", { C.white, rgb(255, 240, 214), rgb(240, 226, 255) }, 16, function()
			local x, s = rng:NextNumber(0.02, 0.98), rng:NextNumber(18, 34)
			return off(s, s * 2), UDim2.fromScale(x, -0.15), UDim2.fromScale(x + rng:NextNumber(-0.12, 0.12), 1.15), rng:NextNumber(4, 7), rng:NextNumber(-260, 260), 6
		end)
	elseif order == 7 or inverted then
		for i = 1, 9 do
			local s = 40 + i % 3 * 22
			orbit[i] = pic(
				stage,
				"fx_shard",
				{ AnchorPoint = MIDDLE, Position = CENTER, Size = off(s, s * 1.25), ImageColor3 = if inverted then rgb(150, 100, 240) else color:Lerp(C.white, i % 3 * 0.25), ImageTransparency = 0.05 }
			)
		end
	elseif order == 6 then
		self:drift("fx_ember", { rgb(255, 170, 70), rgb(255, 90, 60), rgb(255, 230, 150) }, 44, function()
			local x, s = rng:NextNumber(0, 1), rng:NextNumber(10, 34)
			return off(s, s), UDim2.fromScale(x, 1.08), UDim2.fromScale(x + rng:NextNumber(-0.12, 0.12), -0.1), rng:NextNumber(1.8, 4)
		end)
		self:drift("fx_meteor", { rgb(255, 190, 120) }, 4, function(i)
			return off(210, 79), UDim2.fromScale(0.5 + i * 0.22, -0.2), UDim2.fromScale(0.5 + i * 0.22 - 1.2, 1.1), 2.6 + i * 0.5, 0, 1
		end)
		for _, bit in stage:GetChildren() do
			if bit.Name == "fx_meteor" then
				bit.Rotation = -32
			end
		end
	end
	if order ~= 6 then -- slow glitter
		for _ = 1, if self.low then 8 else 24 do
			local side = rng:NextNumber(18, 74)
			local spark = pic(stage, "spark", {
				AnchorPoint = MIDDLE,
				Position = UDim2.fromScale(if rng:NextNumber() < 0.5 then rng:NextNumber(0.03, 0.3) else rng:NextNumber(0.7, 0.97), rng:NextNumber(0.05, 0.95)),
				Size = off(side, side),
				ImageTransparency = 1,
				ZIndex = 3,
			})
			if spark:IsA("ImageLabel") then
				Kit.tween(spark, { ImageTransparency = 0.1, Rotation = 30 }, TweenInfo.new(rng:NextNumber(0.5, 1.1), SINE, BOTH, -1, true, rng:NextNumber(0, 1)))
			end
		end
	end

	-- first only its shadow against the light, then itself
	local huge = pet.s == "Huge"
	local view, step = actor(self, if huge then 640 else 530)
	local pop = make("UIScale", { Scale = if huge then 3.2 else 0.3 }, view) -- a huge one drops onto the stage
	Kit.tween(pop, { Scale = 1 }, if huge then info(0.42, QUAD, IN) else info(0.5, BACK))
	view.ImageColor3 = Color3.new()
	local shy = if order >= 5 then 0.55 + (order - 5) * 0.12 else 0.3
	local time = 0
	local function move(_, dt)
		time += dt
		step(time, dt)
		for i, shard in orbit do
			local a = time * 0.7 + i / #orbit * math.pi * 2
			local z = math.sin(a)
			shard.Position = CENTER + off(math.cos(a) * (330 + i % 2 * 50), z * 84 + math.sin(time * 2 + i) * 12)
			shard.Rotation = time * 40 + i * 50
			shard.ZIndex = if z > 0 then 6 else 3
		end
	end
	self:run(shy, move)
	self.tapped = false
	view.ImageColor3 = C.white
	self:flash(C.white, 0.45, 0.15)
	if huge then
		Sound.play("giant")
		local crack = pic(stage, "fx_crack", { AnchorPoint = MIDDLE, Position = UDim2.fromScale(0.5, 0.6), Size = off(200, 120), ImageColor3 = C.white, ImageTransparency = 0.1, ZIndex = 4 })
		Kit.tween(crack, { Size = off(1300, 700) }, info(0.25, EXPO))
		fade(crack, 0.75, info(1.6, QUAD, OUT, 0.5))
	end
	self.shake = if huge then 1.1 else 0.45
	Sound.play("jackpot")
	for i = 0, if order >= 6 then 2 else 0 do
		self:ring(if i == 1 then C.white else color, 1250 - i * 180, 0.8, i * 0.13)
	end
	Kit.burst(stage, color, 34, 660, CENTER)

	local function slam(label, delay)
		local scale = make("UIScale", { Scale = 0 }, centered(label))
		Kit.tween(scale, { Scale = 1 }, info(0.3, BACK, OUT, delay))
	end
	local title = Kit.label(stage, {
		name = "PetName",
		text = Kit.petText(pet),
		height = 62,
		stroke = 6,
		color = if inverted then C.white else color:Lerp(C.white, 0.25),
		size = UDim2.new(1, -40, 0, 74),
		pos = UDim2.new(0, 20, 1, -166),
		z = 8,
	})
	if order >= 7 or pet.v == "Rainbow" or inverted then
		title.TextColor3 = C.white
		Kit.rainbow(title)
	end
	slam(title, 0.08)
	local plate = make("Frame", { Name = "Plate", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Size = off(430, 84), Position = UDim2.new(0.5, 0, 0, 22), ZIndex = 8 }, stage)
	if Art.has("ribbon") then
		Kit.skin(plate, "ribbon", { color = color:Lerp(C.ink, 0.12) })
	end
	Kit.label(plate, { name = "Rarity", text = string.upper(Pets.Defs[pet.id].rarity), height = 42, stroke = 4, size = UDim2.new(1, 0, 0, 58), pos = off(0, 7), z = 2 })
	slam(plate, 0.2)
	if pet.new then
		local tag = Kit.label(stage, { name = "New", text = "NEW PET!", height = 28, stroke = 4, color = C.gold, size = off(200, 36), pos = UDim2.new(0.5, 190, 0, 92), z = 9 })
		tag.Rotation = 12
		slam(tag, 0.5)
	end
	slam(Kit.label(stage, { name = "Odds", text = Kit.oddsText(pet), height = 40, stroke = 5, size = UDim2.new(1, 0, 0, 48), pos = UDim2.new(0, 0, 1, -92), z = 8 }), 0.32)
	if self:run(2, move) then
		Kit.label(stage, { name = "Hint", text = "Tap to continue", height = 18, stroke = 3, color = C.soft, size = UDim2.new(1, 0, 0, 24), pos = UDim2.new(0, 0, 1, -36), z = 8 })
		self:run(1.6 + math.max(0, order - 4) * 0.5, move)
	end
	view:Destroy() -- before it fades, for the window can't
	Kit.tween(self.dim, { BackgroundTransparency = 1 }, info(0.25))
	self:clear()
	task.wait(0.25)
end

local ENDINGS = { [5] = sunrise, [6] = meteor, [7] = shatter, [8] = eclipse, [9] = summon }
-- Plays the whole scene for one pet and comes back when it is over.
function Reveal.play(root, pet)
	local self = open(root, pet)
	local ok, problem = pcall(function()
		Kit.tween(self.dim, { BackgroundTransparency = 0.04 }, info(0.3))
		climb(self)
		local ending = if pet.v == "Inverted" then shatter else ENDINGS[self.order]
		if ending and not self.tapped then
			ending(self)
		end
		finale(self)
	end)
	self.dim:Destroy()
	if not ok then
		warn(`The scene for {pet.id} stopped: {problem}`)
	end
end

-- what everybody else sees -------------------------------------------------------------
local FAR = 500
-- A pillar of light around whoever was that lucky, with the pet over their head.
function Reveal.pillar(who, pet, x)
	local eye = workspace.CurrentCamera.CFrame.Position
	local root = nil
	for _, player in Players:GetPlayers() do
		local part = player.DisplayName == who and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if part and (part.Position - eye).Magnitude < FAR then
			root = part
		end
	end
	if not root then
		return
	end
	local rarity = Config.Rarities[Pets.Defs[pet.id].rarity]
	local color, order = rarity.color, rarity.order
	local folder = make("Folder", { Name = "Pillar" }, workspace)
	local foot = root.Position - Vector3.new(0, 3, 0)
	local UP = CFrame.Angles(0, 0, math.pi / 2)
	local function solid(size, at, tone, clear)
		return make("Part", {
			Shape = Enum.PartType.Cylinder,
			Size = size,
			CFrame = CFrame.new(at) * UP,
			Color = tone,
			Material = Enum.Material.Neon,
			Transparency = clear,
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			CastShadow = false,
		}, folder)
	end
	local high = 260
	for i, width in { 2.2, 4.4, 8 } do -- a white heart in two shells of colour
		local beam = solid(Vector3.new(high, 0.2, 0.2), foot + Vector3.new(0, high / 2, 0), if i == 1 then C.white else color, 0.15 + i * 0.22)
		Kit.tween(beam, { Size = Vector3.new(high, width, width) }, info(0.35, BACK))
		task.delay(2.6 + order * 0.2, function()
			Kit.tween(beam, { Size = Vector3.new(high, 0.1, 0.1), Transparency = 1 }, info(0.6, QUAD, IN))
		end)
	end
	for i = 0, math.max(1, order - 5) do -- rings that run over the ground
		task.delay(i * 0.22, function()
			local ring = solid(Vector3.new(0.3, 2, 2), foot + Vector3.new(0, 0.3 + i * 0.1, 0), if i % 2 == 0 then color else C.white, 0.35)
			Kit.tween(ring, { Size = Vector3.new(0.1, 60, 60), Transparency = 1 }, info(0.9))
		end)
	end
	local core = make(
		"Part",
		{ Name = "Core", Size = Vector3.one, Transparency = 1, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CFrame = CFrame.new(foot + Vector3.new(0, 2, 0)) },
		folder
	)
	make("PointLight", { Color = color, Range = 40, Brightness = 4 }, core)
	local sparks = make("ParticleEmitter", {
		Color = ColorSequence.new(C.white, color),
		LightEmission = 1,
		Size = NumberSequence.new(1.6, 0),
		Lifetime = NumberRange.new(1, 2.2),
		Speed = NumberRange.new(14, 34),
		SpreadAngle = Vector2.new(70, 70),
		Acceleration = Vector3.new(0, 6, 0),
		Rate = 40,
	}, core)
	sparks:Emit(if State.profile.settings.lowDetail then 20 else 80)
	Sound.at("epic", core)
	local tag = make("BillboardGui", { Name = "Tag", Size = UDim2.fromScale(12, 14), StudsOffsetWorldSpace = Vector3.new(0, 9, 0), LightInfluence = 0, MaxDistance = 260, AlwaysOnTop = false }, core)
	Kit.petView(tag, pet, { size = UDim2.fromScale(1, 0.72), pos = UDim2.fromScale(0, 0) })
	local name = Kit.label(tag, { name = "PetName", text = Kit.petText(pet), stroke = 3, color = color, size = UDim2.fromScale(1, 0.15), pos = UDim2.fromScale(0, 0.71) })
	local odds = Kit.label(tag, { name = "Odds", text = Format.oneIn(x), stroke = 3, size = UDim2.fromScale(1, 0.13), pos = UDim2.fromScale(0, 0.86) })
	name.TextScaled, odds.TextScaled = true, true
	task.delay(3 + order * 0.3, function()
		sparks.Enabled = false
	end)
	task.delay(5 + order * 0.3, folder.Destroy, folder)
end

return Reveal
