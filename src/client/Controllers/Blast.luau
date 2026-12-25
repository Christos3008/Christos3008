-- Everything that flashes, sparks and smokes in a fight. Eight sets of particle emitters take turns; nothing is made anew.
local Kit = require(script.Parent.Kit)
local State = require(script.Parent.State)

local Blast = {}
local make = Kit.make
local TEXTURE = "rbxasset://textures/particles/%s_main.dds"
local WHITE = Color3.new(1, 1, 1)
local SETS = 8
local sets, turn = {}, 0

local function line(...) -- time, value, time, value …
	local points, list = {}, { ... }
	for i = 1, #list, 2 do
		table.insert(points, NumberSequenceKeypoint.new(list[i], list[i + 1]))
	end
	return NumberSequence.new(points)
end

local function build(folder, index)
	local part =
		make("Part", { Name = `Blast{index}`, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = Vector3.one * 0.5 }, folder)
	local function emitter(name, texture, props)
		props.Name, props.Texture, props.Rate, props.LightInfluence = name, string.format(TEXTURE, texture), 0, 0
		return make("ParticleEmitter", props, part)
	end
	return {
		part = part,
		-- a short white-hot flash
		flash = emitter(
			"Flash",
			"explosion01_core",
			{ LightEmission = 1, Lifetime = NumberRange.new(0.12, 0.16), Speed = NumberRange.new(0, 0), Transparency = line(0, 0, 0.5, 0.2, 1, 1), Rotation = NumberRange.new(0, 360), ZOffset = 2 }
		),
		-- a ring that runs outwards, turned to the camera
		ring = emitter(
			"Ring",
			"explosion01_shockwave",
			{ LightEmission = 0.9, Lifetime = NumberRange.new(0.26, 0.3), Speed = NumberRange.new(0, 0), Transparency = line(0, 0.1, 0.5, 0.4, 1, 1), ZOffset = 1 }
		),
		-- the same, flat over the ground
		wave = emitter("Wave", "explosion01_shockwave", {
			LightEmission = 0.6,
			Lifetime = NumberRange.new(0.45, 0.5),
			Speed = NumberRange.new(0.05, 0.05),
			EmissionDirection = Enum.NormalId.Top,
			Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
			Transparency = line(0, 0.1, 0.5, 0.45, 1, 1),
		}),
		-- streaks that fly off
		sparks = emitter("Sparks", "sparkles", {
			LightEmission = 1,
			Lifetime = NumberRange.new(0.2, 0.42),
			Speed = NumberRange.new(20, 42),
			Drag = 5,
			SpreadAngle = Vector2.new(180, 180),
			Orientation = Enum.ParticleOrientation.VelocityParallel,
			Squash = line(0, 1.6, 1, 0.4),
			Transparency = line(0, 0, 0.7, 0.1, 1, 1),
			ZOffset = 1.5,
		}),
		-- stars that rise, hang and fall
		stars = emitter("Stars", "sparkles", {
			LightEmission = 0.7,
			Lifetime = NumberRange.new(0.6, 1.15),
			Speed = NumberRange.new(10, 26),
			Drag = 2,
			Acceleration = Vector3.new(0, -26, 0),
			SpreadAngle = Vector2.new(180, 180),
			RotSpeed = NumberRange.new(-260, 260),
			Rotation = NumberRange.new(0, 360),
			Transparency = line(0, 0, 0.75, 0, 1, 1),
			ZOffset = 1,
		}),
		-- soft round clouds
		smoke = emitter("Smoke", "smoke", {
			LightEmission = 0.25,
			Lifetime = NumberRange.new(0.4, 0.8),
			Speed = NumberRange.new(7, 15),
			Drag = 6,
			Acceleration = Vector3.new(0, 5, 0),
			SpreadAngle = Vector2.new(180, 180),
			RotSpeed = NumberRange.new(-90, 90),
			Rotation = NumberRange.new(0, 360),
			Transparency = line(0, 0.25, 0.4, 0.5, 1, 1),
		}),
		light = make("PointLight", { Name = "Glow", Brightness = 0, Range = 24, Shadows = false }, part),
	}
end

-- what: { flash = size, ring = size, wave = size, sparks = { count, size }, stars = { count, size }, smoke = { count, size }, light = brightness }
local function burst(position, color, what)
	if #sets == 0 then
		return
	end
	turn = turn % SETS + 1
	local set = sets[turn]
	local few = State.profile.settings.lowDetail
	set.part.Position = position
	local bright = color:Lerp(WHITE, 0.45)
	if what.flash then
		set.flash.Size, set.flash.Color = line(0, what.flash * 0.5, 0.3, what.flash, 1, what.flash * 0.7), ColorSequence.new(WHITE, bright)
		set.flash:Emit(1)
	end
	if what.ring then
		set.ring.Size, set.ring.Color = line(0, what.ring * 0.15, 0.4, what.ring * 0.8, 1, what.ring), ColorSequence.new(WHITE, bright)
		set.ring:Emit(1)
	end
	if what.wave then
		set.wave.Size, set.wave.Color = line(0, what.wave * 0.1, 0.4, what.wave * 0.75, 1, what.wave), ColorSequence.new(bright, color)
		set.wave:Emit(1)
	end
	for _, name in { "sparks", "stars", "smoke" } do
		local def = what[name]
		if def then
			local emitter, size = set[name], def[2]
			if name == "smoke" then
				emitter.Size, emitter.Color = line(0, size * 0.5, 0.3, size, 1, size * 1.25), ColorSequence.new(color:Lerp(WHITE, 0.75), color:Lerp(WHITE, 0.4))
			else
				emitter.Size, emitter.Color = line(0, size, 0.6, size * 0.7, 1, 0), ColorSequence.new(if name == "sparks" then WHITE else bright, color)
			end
			emitter:Emit(if few then math.ceil(def[1] / 3) else def[1])
		end
	end
	if what.light and not few then
		set.light.Color, set.light.Brightness = bright, what.light
		Kit.tween(set.light, { Brightness = 0 }, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
	end
end

function Blast.hit(position, color, heavy)
	if heavy then
		burst(position, Kit.Colors.gold, { flash = 4.5, ring = 7, sparks = { 16, 1.3 }, light = 3 })
	else
		burst(position, color, { flash = 2.2, sparks = { 6, 0.8 } })
	end
end
-- a monster takes off
function Blast.knock(position, color, size)
	burst(position, color, { flash = 3 + size * 2, wave = 7 + size * 4, sparks = { 10, 1 }, smoke = { 5, 1.6 + size } })
end
-- and bursts in the air
function Blast.pop(position, color, size, rich)
	burst(
		position,
		color,
		{ flash = 2.5 + size * 2, ring = 5 + size * 3, stars = { if rich then 26 else 12, 0.8 + size * 0.3 }, smoke = { if rich then 12 else 7, 1.8 + size }, light = if rich then 4 else 2 }
	)
end
function Blast.big(position, color)
	burst(position, color, { flash = 26, ring = 40, wave = 60, sparks = { 40, 2.6 }, stars = { 60, 2.2 }, smoke = { 30, 8 }, light = 8 })
	burst(position + Vector3.new(0, 6, 0), Kit.Colors.gold, { ring = 26, stars = { 40, 1.8 } })
end
function Blast.jackpot(position)
	burst(position, Kit.Colors.gold, { flash = 10, ring = 16, wave = 22, stars = { 44, 1.7 }, light = 7 })
	burst(position + Vector3.new(0, 3, 0), Kit.Colors.pink, { ring = 10, sparks = { 24, 1.7 } })
end

function Blast.start()
	local folder = make("Folder", { Name = "Blasts" }, workspace)
	for i = 1, SETS do
		sets[i] = build(folder, i)
	end
end

return Blast
