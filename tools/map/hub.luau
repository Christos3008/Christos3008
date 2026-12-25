-- The hub: a harbour town around the star fountain, the meteor crater, the portals and twelve foundry plots.
local roblox = require("@lune/roblox")
local Kit = require("./kit")
local Scenery = require("./scenery")
local Isles = require("./isles")
local Races = require("./races")
local Instance, CFrame, Vector3, Color3, Enum, UDim2 = roblox.Instance, roblox.CFrame, roblox.Vector3, roblox.Color3, roblox.Enum, roblox.UDim2
local v, rgb = Vector3.new, Color3.fromRGB
local M = Enum.Material
local Config, D = Kit.Config, Scenery.D
local part, rod, disc, group, rand, ring, triangle = Kit.part, Kit.rod, Kit.disc, Kit.group, Kit.rand, Kit.ring, Kit.triangle
local UP, GHOST, SOFT, WHITE = Kit.UP, Kit.GHOST, Kit.SOFT, Kit.WHITE
local BLACK = Color3.new()
local BEAM, PLASTER, WARM = rgb(104, 72, 56), rgb(255, 244, 222), rgb(255, 214, 120)
local GOLD = rgb(255, 204, 82)
local Hub = {}

local function polar(deg, r, y)
	local t = math.rad(deg)
	return v(math.sin(t) * r, y or 0, math.cos(t) * r)
end

-- a timber-framed house with a pitched roof; its door faces -Z
function Hub.house(g, cf, s, roof, wall, tall)
	local w, d, h = 15 * s, 13 * s, (if tall then 15 else 9.5) * s
	part(g, "Block", v(w + 1.6, 2.4, d + 1.6), cf * CFrame.new(0, 0.2, 0), rgb(150, 142, 158), M.Cobblestone)
	part(g, "Block", v(w, h, d), cf * CFrame.new(0, 1.2 + h / 2, 0), wall or PLASTER, M.SmoothPlastic)
	for x = -1, 1, 2 do -- the timber frame
		for z = -1, 1, 2 do
			part(g, "Block", v(1.1, h, 1.1) * v(s, 1, s), cf * CFrame.new(x * w / 2, 1.2 + h / 2, z * d / 2), BEAM, M.Wood, GHOST)
		end
		part(g, "Block", v(0.5, 0.9 * s, d), cf * CFrame.new(x * w / 2, 1.4 + h, 0), BEAM, M.Wood, GHOST)
		part(g, "Block", v(w, 0.9 * s, 0.5), cf * CFrame.new(0, 1.4 + h, x * d / 2), BEAM, M.Wood, GHOST)
		if tall then
			part(g, "Block", v(w + 0.5, 0.8 * s, 0.5), cf * CFrame.new(0, 1.2 + h * 0.52, x * d / 2), BEAM, M.Wood, GHOST)
			part(g, "Block", v(0.5, 0.8 * s, d + 0.5), cf * CFrame.new(x * w / 2, 1.2 + h * 0.52, 0), BEAM, M.Wood, GHOST)
		end
	end
	local top, rise = 1.2 + h, 8 * s
	triangle(g, cf * CFrame.new(0, top, 0), w, rise * 0.92, d * 0.98, wall or PLASTER, nil, SOFT) -- gable
	local slope = math.atan2(rise, w / 2)
	local long = math.sqrt(rise ^ 2 + (w / 2) ^ 2) + 2.6 * s
	for side = -1, 1, 2 do
		for i = 0, 2 do -- shingles in three rows
			local along = -long / 2 + (i + 0.5) * long / 3
			part(
				g,
				"Block",
				v(long / 3 + 0.7, 0.8 * s, d + 3.4 * s),
				cf * CFrame.new(side * w / 4, top + rise / 2, 0) * CFrame.Angles(0, 0, -side * slope) * CFrame.new(side * (along + 0.9 * s), 0.5 * s - i * 0.12, 0),
				roof:Lerp(if i % 2 == 0 then BLACK else WHITE, 0.08),
				M.WoodPlanks,
				{ CanCollide = i == 1, CanTouch = false }
			)
		end
	end
	part(g, "Block", v(1.5 * s, 1 * s, d + 3.8 * s), cf * CFrame.new(0, top + rise + 0.7 * s, 0), roof:Lerp(BLACK, 0.25), M.Wood, GHOST)
	part(g, "Block", v(2.6, 9, 2.6) * s, cf * CFrame.new(w * 0.27, top + rise * 0.78, d * 0.2), rgb(168, 104, 92), M.Brick, GHOST)
	part(g, "Block", v(3.2, 0.9, 3.2) * s, cf * CFrame.new(w * 0.27, top + rise * 0.78 + 4.6 * s, d * 0.2), rgb(120, 112, 126), M.Slate, GHOST)
	-- door and windows
	part(g, "Block", v(4.4, 6.8, 0.8) * s, cf * CFrame.new(0, 1.2 + 3.2 * s, -d / 2), BEAM, M.Wood, GHOST)
	part(g, "Block", v(3.4, 6, 1) * s, cf * CFrame.new(0, 1.2 + 3 * s, -d / 2), roof:Lerp(BLACK, 0.2), M.WoodPlanks, GHOST)
	part(g, "Ball", Vector3.one * 0.5 * s, cf * CFrame.new(1.1 * s, 1.2 + 3 * s, -d / 2 - 0.6 * s), GOLD, M.Metal, GHOST)
	local rows = if tall then 2 else 1
	for row = 1, rows do
		for side = -1, 1, 2 do
			local at = cf * CFrame.new(side * 5 * s, 1.2 + (if row == 1 then 4.4 else 11.4) * s, -d / 2)
			part(g, "Block", v(3, 3.4, 0.6) * s, at, BEAM, M.Wood, GHOST)
			part(g, "Block", v(2.3, 2.7, 0.8) * s, at, WARM, M.Neon, GHOST)
			part(g, "Block", v(0.25, 2.7, 0.95) * s, at, BEAM, M.Wood, GHOST)
			part(g, "Block", v(3.3, 0.9, 1.2) * s, at * CFrame.new(0, -2 * s, -0.5 * s), rgb(150, 104, 70), M.Wood, GHOST)
			for i = -1, 1 do
				part(g, "Round", v(1.2, 1, 1.1) * s, at * CFrame.new(i * s, -1.3 * s, -0.6 * s), Scenery.TOY[(i + row + 3) % 5 + 1]:Lerp(WHITE, 0.2), nil, GHOST)
			end
			local far = cf * CFrame.new(side * w / 2, 1.2 + (if row == 1 then 4.6 else 11.4) * s, 0)
			part(g, "Block", v(0.6, 3.4, 3) * s, far, BEAM, M.Wood, GHOST)
			part(g, "Block", v(0.8, 2.7, 2.3) * s, far, WARM, M.Neon, GHOST)
		end
	end
	if tall then
		part(g, "Block", v(3, 3.2, 0.8) * s, cf * CFrame.new(0, 1.2 + 11.4 * s, -d / 2), BEAM, M.Wood, GHOST)
		part(g, "Block", v(2.2, 2.4, 1) * s, cf * CFrame.new(0, 1.2 + 11.4 * s, -d / 2), WARM, M.Neon, GHOST)
	end
end

-- a market stall with a striped awning
function Hub.stall(g, cf, color, goods)
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			rod(g, (cf * CFrame.new(x * 5, -0.6, z * 3)).Position, (cf * CFrame.new(x * 5, if z < 0 then 7.4 else 9.4, z * 3)).Position, 0.6, BEAM, M.Wood, SOFT)
		end
	end
	for i = 0, 6 do
		local stripe = if i % 2 == 0 then color else rgb(255, 252, 244)
		part(g, "Block", v(1.72, 0.4, 8.6), cf * CFrame.new((i - 3) * 1.7, 8.7, -0.4) * CFrame.Angles(-0.3, 0, 0), stripe, M.Fabric, GHOST)
		part(g, "Round", v(1.72, 1.8, 0.6), cf * CFrame.new((i - 3) * 1.7, 7.2, -4.5), stripe, M.Fabric, GHOST)
	end
	part(g, "Block", v(10.4, 3.2, 3), cf * CFrame.new(0, 1.5, -2.2), rgb(172, 122, 80), M.WoodPlanks)
	part(g, "Block", v(11, 0.5, 3.6), cf * CFrame.new(0, 3.3, -2.2), rgb(206, 156, 106), M.WoodPlanks)
	for i = 0, 8 do
		local at = cf * CFrame.new((i % 5 - 2) * 2, 4.1 + (i // 5) * 0.3, -2.8 + (i // 5) * 1.3)
		part(
			g,
			if goods == "crystal" then "Block" else "Round",
			v(1.3, 1.3, 1.3),
			at * CFrame.Angles(0.6, i, 0.4),
			Scenery.TOY[i % 5 + 1]:Lerp(WHITE, 0.12),
			if goods == "crystal" then M.Neon else nil,
			GHOST
		)
	end
	part(g, "Block", v(3.2, 3.2, 3.2), cf * CFrame.new(-6.8, 1.2, 1.4) * CFrame.Angles(0, 0.3, 0), rgb(160, 114, 76), M.WoodPlanks)
	part(g, "Cylinder", v(3.6, 2.8, 2.8), cf * CFrame.new(7, 1.4, 1.2) * UP, rgb(142, 98, 66), M.Wood)
	part(g, "Cylinder", v(0.4, 3, 3), cf * CFrame.new(7, 2.2, 1.2) * UP, rgb(84, 80, 96), M.Metal, GHOST)
end

local function bench(g, cf)
	for i = -1, 1 do
		part(g, "Block", v(6, 0.35, 0.8), cf * CFrame.new(0, 1.7, i * 0.9), rgb(176, 126, 82), M.WoodPlanks, SOFT)
	end
	part(g, "Block", v(6, 1.4, 0.35), cf * CFrame.new(0, 3, 1.5) * CFrame.Angles(0.15, 0, 0), rgb(176, 126, 82), M.WoodPlanks, SOFT)
	for x = -1, 1, 2 do
		part(g, "Block", v(0.5, 1.8, 2.6), cf * CFrame.new(x * 2.5, 0.8, 0.2), rgb(70, 66, 92), M.Metal, SOFT)
	end
end

local function flowerbed(g, cf, w, d, tones)
	part(g, "Block", v(w, 1.4, d), cf * CFrame.new(0, 0.5, 0), rgb(214, 206, 226), M.Marble)
	part(g, "Block", v(w - 1, 1.5, d - 1), cf * CFrame.new(0, 0.55, 0), rgb(110, 78, 60), M.Ground)
	local n = math.floor(w * d / 7)
	for i = 0, n - 1 do
		part(
			g,
			"Round",
			v(2, 1.8, 2),
			cf * CFrame.new(rand(-0.5, 0.5) * (w - 2), 1.7, rand(-0.5, 0.5) * (d - 2)),
			if i % 3 == 0 then rgb(96, 184, 92) else tones[i % #tones + 1],
			if i % 3 == 0 then M.LeafyGrass else nil,
			GHOST
		)
	end
end

local function windmill(g, cf)
	for i = 0, 4 do
		local w = 13 - i * 1.4
		part(g, "Cylinder", v(5.2, w, w), cf * CFrame.new(0, 1 + i * 5, 0) * UP, if i == 0 then rgb(150, 142, 158) else PLASTER, if i == 0 then M.Cobblestone else M.SmoothPlastic)
		if i > 0 then
			part(g, "Cylinder", v(0.8, w + 0.9, w + 0.9), cf * CFrame.new(0, i * 5 - 1.4, 0) * UP, BEAM, M.Wood, GHOST)
		end
	end
	for i = 0, 3 do
		local w = 9.6 - i * 2.4
		part(g, "Cylinder", v(2, w, w), cf * CFrame.new(0, 24.4 + i * 1.8, 0) * UP, rgb(214, 84, 78):Lerp(BLACK, i % 2 * 0.1), M.WoodPlanks, GHOST)
	end
	part(g, "Block", v(3.6, 6.2, 0.8), cf * CFrame.new(0, 3.2, -6.5), rgb(150, 72, 66), M.WoodPlanks, GHOST)
	part(g, "Block", v(2, 2.4, 0.8), cf * CFrame.new(0, 13, -5.1), WARM, M.Neon, GHOST)
	local hub = cf * CFrame.new(0, 22, -5.6)
	local sails = group("Sails", g) -- turned by the game
	part(sails, "Cylinder", v(3, 2.2, 2.2), hub * Kit.FACING, BEAM, M.Wood, { Name = "Hub", CanCollide = false, CanTouch = false })
	for i = 0, 3 do
		local arm = hub * CFrame.new(0, 0, -1) * CFrame.Angles(0, 0, i * math.pi / 2 + 0.4)
		part(sails, "Block", v(0.7, 15, 0.7), arm * CFrame.new(0, 8, 0), BEAM, M.Wood, GHOST)
		part(sails, "Block", v(4, 11.4, 0.25), arm * CFrame.new(2.1, 9.4, 0), rgb(252, 248, 238), M.Fabric, GHOST)
		for k = 0, 3 do
			part(sails, "Block", v(4.4, 0.3, 0.5), arm * CFrame.new(2.1, 4.6 + k * 3.2, 0), BEAM, M.Wood, GHOST)
		end
	end
end

local function banner(g, at, color, toward)
	rod(g, at - v(0, 1.4, 0), at + v(0, 17, 0), 0.7, rgb(240, 232, 246), M.Metal, SOFT)
	part(g, "Round", Vector3.one * 1.7, CFrame.new(at + v(0, 17.6, 0)), GOLD, M.Neon, GHOST)
	local cf = CFrame.lookAt(at + v(0, 11.4, 0), v(toward.X, at.Y + 11.4, toward.Z))
	rod(g, (cf * CFrame.new(0, 4.6, 0)).Position, (cf * CFrame.new(4.8, 4.6, 0)).Position, 0.4, GOLD, M.Metal, GHOST)
	part(g, "Block", v(4, 8.4, 0.25), cf * CFrame.new(2.6, 0.2, 0), color, M.Fabric, GHOST)
	triangle(g, cf * CFrame.new(2.6, -4, 0) * CFrame.Angles(0, 0, math.pi), 4, 2.4, 0.25, color, M.Fabric, GHOST)
	Kit.star(g, cf * CFrame.new(2.6, 0.8, -0.2), 1.5, 0.25, WARM, M.Neon, GHOST)
end

local function plaza(hub)
	local LIGHT, MID, DARK = rgb(234, 222, 232), rgb(168, 152, 202), rgb(108, 94, 150)
	disc(hub, Vector3.zero, 66, 0.35, 2, DARK, M.Cobblestone)
	disc(hub, Vector3.zero, 63.5, 0.6, 2, MID, M.Pavement)
	-- rings of real tiles
	for _, def in
		{
			{ 59.5, 7, 46, LIGHT, rgb(206, 190, 220) },
			{ 50.5, 6, 38, rgb(212, 196, 226), rgb(228, 214, 232) },
			{ 43, 5, 34, rgb(255, 222, 140), rgb(250, 206, 110) },
			{ 35, 6.6, 26, LIGHT, rgb(206, 190, 224) },
			{ 27, 6, 20, rgb(186, 170, 216), rgb(222, 208, 232) },
		}
	do
		ring(v(0, 0.45, 0), def[1], def[3], function(cf, i)
			part(hub, "Block", v(def[1] * math.pi * 2 / def[3] - 0.45, 0.62, def[2]), cf, if i % 2 == 0 then def[4] else def[5], M.Marble, GHOST)
		end)
	end
	for i = 0, 7 do -- star rays pointing out of the fountain
		local at = CFrame.new(0, 0.72, 0) * CFrame.Angles(0, i * math.pi / 4, 0) * CFrame.new(0, 0, -20) * CFrame.Angles(-math.pi / 2, 0, 0)
		triangle(hub, at, 9, if i % 2 == 0 then 22 else 13, 0.3, if i % 2 == 0 then rgb(150, 130, 220) else GOLD, M.Marble, GHOST)
	end
	-- the fountain
	disc(hub, Vector3.zero, 19.5, 1, 1.4, DARK:Lerp(WHITE, 0.2), M.Marble)
	disc(hub, Vector3.zero, 16.5, 2.4, 2.4, LIGHT, M.Marble)
	ring(v(0, 2.9, 0), 15.6, 24, function(cf, i)
		part(hub, "Block", v(4.2, 1.6, 2.2), cf, if i % 4 == 0 then GOLD else LIGHT:Lerp(DARK, 0.12), M.Marble)
	end)
	local pool = disc(hub, Vector3.zero, 14.8, 2.9, 0.5, rgb(96, 208, 255), M.Glass, { Name = "FountainWater", CanCollide = false, Transparency = 0.25, CastShadow = false })
	disc(hub, Vector3.zero, 14.6, 2.55, 0.2, rgb(60, 150, 230), M.Neon, GHOST)
	disc(hub, Vector3.zero, 6.6, 6.4, 5, LIGHT, M.Marble)
	disc(hub, Vector3.zero, 8, 6.9, 0.9, GOLD, M.Marble, SOFT)
	disc(hub, Vector3.zero, 7.2, 7.1, 0.4, rgb(96, 208, 255), M.Neon, GHOST)
	disc(hub, Vector3.zero, 3.4, 12, 5.6, LIGHT, M.Marble)
	disc(hub, Vector3.zero, 4.4, 12.6, 0.9, GOLD, M.Marble, SOFT)
	for i = 0, 7 do -- arcs of water
		local dir = CFrame.Angles(0, i * math.pi / 4 + 0.39, 0)
		local last
		for k = 0, 5 do
			local t = k / 5
			local at = dir * v(0, 7 + 9 * t - 13.4 * t * t, -(7 + t * 5.6))
			if last then
				rod(hub, last, at, 0.75 - t * 0.25, rgb(190, 236, 255), M.Glass, { CanCollide = false, CanTouch = false, CastShadow = false, Transparency = 0.25 })
			end
			last = at
		end
		part(hub, "Round", v(2.2, 0.5, 2.2), CFrame.new(last), WHITE, nil, { CanCollide = false, CanTouch = false, CastShadow = false, Transparency = 0.35 })
	end
	local spray = Instance.new("ParticleEmitter")
	spray.Name = "Spray"
	spray.Color = roblox.ColorSequence.new(rgb(220, 246, 255))
	spray.Size = roblox.NumberSequence.new(0.6, 1.8)
	spray.Transparency = roblox.NumberSequence.new(0.5, 1)
	spray.Lifetime = roblox.NumberRange.new(0.8, 1.5)
	spray.Speed = roblox.NumberRange.new(5, 9)
	spray.SpreadAngle = roblox.Vector2.new(50, 50)
	spray.Acceleration = v(0, -16, 0)
	spray.Rate = 24
	spray.LightEmission = 0.3
	spray.Parent = pool
	-- the star everything is named after
	local star = { Name = "HubStar", CanCollide = false, CanTouch = false, CastShadow = false }
	Kit.star(hub, CFrame.new(0, 21.4, 0), 8, 2.6, GOLD:Lerp(WHITE, 0.12), M.Neon, star)
	Kit.star(hub, CFrame.new(0, 21.4, 0), 5.4, 3.4, rgb(255, 246, 206), M.Neon, star)
	local core = part(hub, "Ball", Vector3.one * 3, CFrame.new(0, 21.4, 0), rgb(255, 250, 225), M.Neon, star)
	Kit.glow(core, rgb(255, 226, 140), 46, 1.6)
	for k = 0, 2 do -- rings of light around it
		local tilt = CFrame.new(0, 21.4, 0) * CFrame.Angles(0.5 + k * 0.5, k * 1.1, 0)
		for i = 0, 19 do
			if i % 5 < 3 then
				part(
					hub,
					"Block",
					v(3.2, 0.35, 0.5),
					tilt * CFrame.Angles(0, i / 20 * math.pi * 2, 0) * CFrame.new(0, 0, -10 - k * 0.8),
					if k == 1 then rgb(130, 220, 255) else rgb(255, 236, 170),
					M.Neon,
					{ Name = "HubStar", CanCollide = false, CanTouch = false, CastShadow = false }
				)
			end
		end
	end
	Kit.text(
		Kit.billboard(Kit.anchor(hub, v(0, 35, 0), "Title"), v(36, 8.4, 0), Vector3.zero, 420),
		{ Name = "Label", Size = UDim2.fromScale(1, 1), Text = "STARFALL ISLES", TextColor3 = rgb(255, 232, 130) }
	)
end

local function boards(hub)
	local set = group("Boards", hub)
	for i, def in { { "Rarest", "✨ RAREST ROLLS" }, { "Rolls", "🎲 MOST ROLLS" }, { "Coins", "🪙 TOP COLLECTORS" }, { "Rebirths", "🌟 TOP REBIRTHS" } } do
		local cf = CFrame.lookAt(polar(-62 - (i - 1) * 24, 77, 10.6), v(0, 10.6, 0))
		local board = part(set, "Block", v(18, 17, 1), cf, rgb(40, 32, 66), M.SmoothPlastic, { Name = def[1] })
		part(hub, "Block", v(24, 3, 6), cf * CFrame.new(0, -10, 0), rgb(206, 196, 228), M.Marble)
		part(hub, "Block", v(21, 1.4, 4.4), cf * CFrame.new(0, -8.4, 0), rgb(242, 236, 250), M.Marble)
		for side = -1, 1, 2 do
			part(hub, "Cylinder", v(19, 2, 2), cf * CFrame.new(side * 10.2, 0.8, 0) * UP, rgb(242, 236, 250), M.Marble)
			part(hub, "Block", v(3, 1.1, 3), cf * CFrame.new(side * 10.2, 10.6, 0), GOLD, M.Metal, GHOST)
			part(hub, "Round", Vector3.one * 2.2, cf * CFrame.new(side * 10.2, 12.2, 0), WARM, M.Neon, GHOST)
		end
		part(hub, "Block", v(22.6, 1.3, 2.4), cf * CFrame.new(0, 9.5, 0), GOLD, M.Metal, GHOST)
		triangle(hub, cf * CFrame.new(0, 10.1, 0), 19, 5.6, 2, rgb(242, 236, 250), M.Marble, GHOST)
		Kit.star(hub, cf * CFrame.new(0, 12, -1.1), 1.8, 0.5, GOLD, M.Neon, GHOST)
		local gui = Kit.surface(board, Enum.NormalId.Front)
		Kit.text(gui, { Name = "Title", Size = UDim2.fromScale(0.94, 0.13), Position = UDim2.fromScale(0.03, 0.02), Text = def[2], TextColor3 = rgb(255, 226, 120) })
		local list = Instance.new("Frame")
		list.Name, list.BackgroundTransparency = "List", 1
		list.Size, list.Position = UDim2.fromScale(0.92, 0.82), UDim2.fromScale(0.04, 0.16)
		list.Parent = gui
		for row = 1, 10 do
			local frame = Instance.new("Frame")
			frame.Name = `Row{row}`
			frame.Size, frame.Position = UDim2.fromScale(1, 0.092), UDim2.fromScale(0, (row - 1) * 0.1)
			frame.BackgroundColor3 = if row == 1
				then rgb(214, 158, 42)
				elseif row == 2 then rgb(128, 134, 166)
				elseif row == 3 then rgb(168, 104, 66)
				elseif row % 2 == 0 then rgb(60, 50, 96)
				else rgb(74, 62, 114)
			frame.BorderSizePixel = 0
			frame.Parent = list
			local corner = Instance.new("UICorner")
			corner.CornerRadius = roblox.UDim.new(0.24, 0)
			corner.Parent = frame
			Kit.text(frame, { Name = "Player", Size = UDim2.fromScale(0.62, 0.8), Position = UDim2.fromScale(0.03, 0.1), Text = `{row}.`, TextXAlignment = Enum.TextXAlignment.Left })
			Kit.text(
				frame,
				{ Name = "Value", Size = UDim2.fromScale(0.29, 0.8), Position = UDim2.fromScale(0.68, 0.1), Text = "", TextColor3 = rgb(255, 235, 150), TextXAlignment = Enum.TextXAlignment.Right }
			)
		end
	end
end

local function crater(hub) -- where the Titan Meteor comes down
	local arena = Config.METEOR_POS
	disc(hub, arena, 31, 0.62, 2, rgb(70, 60, 96), M.Slate)
	disc(hub, arena, 28.6, 0.8, 1.4, rgb(54, 46, 78), M.Basalt)
	disc(hub, arena, 20, 0.95, 1.2, rgb(90, 240, 255), M.Neon, GHOST)
	disc(hub, arena, 19.4, 1, 1.2, rgb(62, 54, 88), M.Basalt)
	for i = 0, 8 do -- glowing cracks
		local dir = CFrame.new(arena + v(0, 1, 0)) * CFrame.Angles(0, i * 0.698 + 0.3, 0)
		part(hub, "Block", v(0.7, 0.2, 8), dir * CFrame.new(0, 0, -6), rgb(110, 236, 255), M.Neon, GHOST)
		part(hub, "Block", v(0.6, 0.2, 6), dir * CFrame.new(1.6, 0, -12) * CFrame.Angles(0, 0.5, 0), rgb(110, 236, 255), M.Neon, GHOST)
		part(hub, "Block", v(0.5, 0.2, 5), dir * CFrame.new(-1.2, 0, -13) * CFrame.Angles(0, -0.45, 0), rgb(110, 236, 255), M.Neon, GHOST)
	end
	ring(arena, 29.6, 12, function(cf, i)
		local tall = 6 + i % 3 * 2.4
		local lean = cf * CFrame.new(0, tall / 2 - 0.6, 0) * CFrame.Angles(0.16, i * 0.3, 0)
		part(hub, "Block", v(3.4, tall, 3), lean, rgb(88, 76, 120), M.Slate)
		part(hub, "Block", v(3.6, 0.6, 3.2), lean * CFrame.new(0, tall * 0.2, 0), rgb(90, 240, 255), M.Neon, GHOST)
		Scenery.shard(hub, cf * CFrame.new(2.6, -0.4, 0.8) * CFrame.Angles(0.2, i, 0.2), 1, 3.4, rgb(120, 240, 255), M.Neon)
	end)
	Kit.text(
		Kit.billboard(Kit.anchor(hub, arena + v(0, 24, 0), "MeteorTimer"), v(26, 6, 0), Vector3.zero, 260),
		{ Name = "Label", Size = UDim2.fromScale(1, 1), Text = "☄️ Titan Meteor", TextColor3 = rgb(140, 240, 255) }
	)
end

local ROOFS = { rgb(222, 88, 80), rgb(76, 132, 206), rgb(94, 158, 104), rgb(226, 150, 62), rgb(146, 104, 200), rgb(70, 160, 164) }
local function town(hub)
	local walls = { PLASTER, rgb(255, 232, 206), rgb(232, 240, 250), rgb(250, 226, 226) }
	for k = 0, 10 do -- a quarter between every two streets
		local deg = 55 + k * 25
		local function facing(d, r, turn)
			local at = polar(d, r)
			return CFrame.lookAt(at, Vector3.zero) * CFrame.Angles(0, turn or 0, 0)
		end
		if k == 5 then
			windmill(hub, facing(deg, 134))
			D.tree(hub, facing(deg - 5.5, 116), 1.2, rgb(84, 176, 88), rgb(150, 214, 104))
			D.tree(hub, facing(deg + 6, 118), 1.1, rgb(74, 160, 84), rgb(140, 206, 104))
		else
			Hub.house(hub, facing(deg, 134, (k % 3 - 1) * 0.1), 1.05 + k % 3 * 0.08, ROOFS[k % 6 + 1], walls[k % 4 + 1], k % 2 == 0)
			if k % 2 == 1 then
				Hub.house(hub, facing(deg + 0.6, 160, math.pi), 0.92, ROOFS[(k + 3) % 6 + 1], walls[(k + 1) % 4 + 1], false)
			end
		end
		for side = -1, 1, 2 do -- gardens
			local kind = if (k + side) % 3 == 0 then "blossom" else "tree"
			D[kind](hub, facing(deg + side * 5.4, 151 + side * 4), rand(1.15, 1.45), rgb(80, 170, 86), rgb(146, 212, 104))
			D.bush(hub, facing(deg + side * 4.8, 122), rand(1.1, 1.4), rgb(84, 172, 88))
			flowerbed(hub, facing(deg + side * 5.6, 106), 9, 4, { Scenery.TOY[k % 5 + 1]:Lerp(WHITE, 0.25), rgb(255, 255, 255) })
		end
	end
	local stalls = { { 66, rgb(232, 74, 74), "fruit" }, { 89, rgb(76, 160, 255), "crystal" }, { 113, rgb(255, 170, 60), "fruit" }, { 138, rgb(150, 104, 220), "crystal" } }
	for _, def in stalls do
		Hub.stall(hub, CFrame.lookAt(polar(def[1], 81), Vector3.zero), def[2], def[3])
	end
	for k = 0, 11 do -- street lamps where each foundry street starts, benches between them
		local deg = 42.5 + k * 25
		for side = -1, 1, 2 do
			Isles.lamp(hub, polar(deg + side * 6, 90), WARM, rgb(74, 66, 104), 9, side > 0)
			Isles.lamp(hub, polar(deg + side * 3.2, 168), WARM, rgb(74, 66, 104), 8)
		end
	end
	for k = 0, 7 do
		local deg = 22.5 + k * 45
		Isles.lamp(hub, polar(deg, 64), WARM, rgb(74, 66, 104), 10, k % 2 == 0)
		if k ~= 3 and k ~= 4 then
			bench(hub, CFrame.lookAt(polar(deg + 12, 58), Vector3.zero))
		end
	end
	for k = 0, 23 do -- trees and hedges outside the streets
		local deg = 30 + k * 13
		local at = polar(deg, 246 + k % 2 * 6)
		local onStreet = math.abs((deg - 42.5 + 12.5) % 25 - 12.5)
		local ground = onStreet > 6.5 and Kit.grounded(at)
		if ground then
			D[if k % 3 == 0 then "palmlet" else "treelet"](hub, CFrame.new(ground), rand(1.2, 1.7), rgb(74, 160, 84), rgb(136, 208, 104))
		end
	end
	for _ = 1, 90 do
		local deg, r = rand(28, 332), rand(92, 240)
		local street = math.abs((deg - 42.5 + 12.5) % 25 - 12.5) * r * math.pi / 180
		local at = polar(deg, r)
		local ground = (if r > 172 then street > 33 else street > 9) and Kit.grounded(at)
		if ground then
			D[if rand(0, 1) > 0.3 then "flower" else "tuft"](
				hub,
				CFrame.new(ground),
				rand(0.9, 1.5),
				({ rgb(255, 130, 170), rgb(255, 224, 120), rgb(170, 140, 255), rgb(255, 255, 255) })[math.floor(rand(1, 4.99))]
			)
		end
	end
end

local function boulevard(hub) -- from the plaza to the first bridge
	for i = 0, 9 do
		for x = -1, 1 do
			part(hub, "Block", v(6, 0.8, 5.2), CFrame.new(x * 6.3, 0.12, 67 + i * 5.6), if (i + x) % 2 == 0 then rgb(236, 228, 246) else rgb(208, 198, 230), M.Pavement, GHOST)
		end
	end
	for side = -1, 1, 2 do
		part(hub, "Block", v(1.4, 1.2, 56), CFrame.new(side * 10.4, 0.2, 92), rgb(150, 138, 186), M.Slate, SOFT)
		for i = 0, 2 do
			local z = 72 + i * 19
			Isles.lamp(hub, v(side * 12.6, 0, z), WARM, rgb(74, 66, 104), 10, true)
			banner(hub, v(side * 14.4, 0, z + 9), ({ rgb(120, 96, 230), rgb(236, 92, 140), rgb(70, 160, 230) })[i + 1], v(side * 14.4, 0, z + 60))
		end
		flowerbed(hub, CFrame.new(side * 17.4, 0, 78) * CFrame.Angles(0, math.pi / 2, 0), 12, 4, { rgb(255, 150, 190), rgb(255, 226, 120) })
	end
end

local function harbour(hub) -- two piers in the bay, with boats, crates and nets
	for side = -1, 1, 2 do
		local cf = Config.pierCFrame(side)
		for i = -1, 12 do
			part(hub, "Block", v(11, 0.7, 2.9), cf * CFrame.new(rand(-0.3, 0.3), 0.1, -i * 3.1), rgb(178, 130, 86):Lerp(if i % 2 == 0 then BLACK else WHITE, rand(0.02, 0.1)), M.WoodPlanks)
		end
		for i = 0, 3 do
			for x = -1, 1, 2 do
				local at = (cf * CFrame.new(x * 5.6, 0, -1 - i * 10.4)).Position
				rod(hub, at - v(0, 22, 0), at + v(0, 2.6, 0), 1.5, rgb(116, 82, 60), M.Wood, SOFT)
				part(hub, "Cylinder", v(0.8, 1.9, 1.9), CFrame.new(at + v(0, 1.6, 0)) * UP, rgb(236, 214, 168), M.Fabric, GHOST)
			end
		end
		local tip = cf * CFrame.new(0, 0, -Config.PIER_LENGTH + 4)
		part(hub, "Block", v(24, 0.8, 16), tip * CFrame.new(0, 0.1, -4), rgb(172, 124, 82), M.WoodPlanks)
		for x = -1, 1, 2 do
			for z = -1, 1, 2 do
				local at = (tip * CFrame.new(x * 11, 0, -4 + z * 7)).Position
				rod(hub, at - v(0, 22, 0), at + v(0, 3.4, 0), 1.7, rgb(116, 82, 60), M.Wood, SOFT)
			end
			Isles.lamp(hub, (tip * CFrame.new(x * 9.6, 0.5, -10)).Position, WARM, rgb(98, 70, 54), 7, x > 0)
		end
		for i = 0, 3 do
			part(hub, "Block", v(3, 3, 3), tip * CFrame.new(-8 + i % 2 * 3.4, 2 + i // 2 * 3, 1.4 - i * 0.2) * CFrame.Angles(0, i * 0.4, 0), rgb(176, 126, 82), M.WoodPlanks)
		end
		part(hub, "Cylinder", v(3.6, 3, 3), tip * CFrame.new(8, 2.2, 1) * UP, rgb(142, 98, 66), M.Wood)
		if side > 0 then -- the boats at the other pier belong to the expeditions
			Isles.boat(hub, (tip * CFrame.new(11, 0, 19)).Position, 0.06, rgb(232, 74, 74))
			Isles.boat(hub, (tip * CFrame.new(17.5, 0, -4)).Position, 3.2, rgb(255, 196, 70))
		end
	end
end

-- where expeditions are planned: a lookout with a big telescope, and a table with the map of the world
local function tripOffice(hub)
	local g = group("TripOffice", hub)
	local cf = CFrame.lookAt(Config.TRIP_POS, Config.pierCFrame(-1).Position + v(4, 0, -6))
	local navy, brass, wood = rgb(44, 84, 150), rgb(236, 178, 84), rgb(176, 126, 82)
	disc(g, cf.Position, 11, 0.5, 2.2, rgb(150, 138, 186), M.Slate)
	disc(g, cf.Position, 10, 0.75, 1.6, rgb(232, 224, 210), M.Pavement)
	-- the round tower, white with blue bands
	local tower = cf * CFrame.new(0, 0, 5)
	for i = 0, 3 do
		part(g, "Cylinder", v(3.4, 9.6 - i * 0.7, 9.6 - i * 0.7), tower * CFrame.new(0, 2.2 + i * 3.4, 0) * UP, if i % 2 == 0 then PLASTER else navy, M.SmoothPlastic)
	end
	part(g, "Block", v(3.2, 5.4, 0.8), tower * CFrame.new(0, 3.2, -4.6), rgb(112, 78, 56), M.WoodPlanks, GHOST)
	part(g, "Round", v(3.2, 2.4, 0.8), tower * CFrame.new(0, 5.9, -4.56), rgb(112, 78, 56), M.WoodPlanks, GHOST)
	part(g, "Ball", v(0.6, 0.6, 0.6), tower * CFrame.new(1, 3.2, -5.1), brass, M.Metal, GHOST)
	for side = -1, 1, 2 do
		part(g, "Cylinder", v(0.7, 2.2, 2.2), tower * CFrame.Angles(0, side * 0.75, 0) * CFrame.new(0, 8.6, -4.3) * Kit.FACING, brass, M.Metal, GHOST)
		part(g, "Cylinder", v(0.8, 1.6, 1.6), tower * CFrame.Angles(0, side * 0.75, 0) * CFrame.new(0, 8.6, -4.34) * Kit.FACING, rgb(255, 226, 140), M.Neon, GHOST)
	end
	disc(g, tower.Position, 6, 15.2, 0.9, wood, M.WoodPlanks) -- the balcony
	for i = 0, 11 do
		local at = tower * CFrame.Angles(0, i * math.pi / 6, 0) * CFrame.new(0, 0, 5.4)
		rod(g, (at * CFrame.new(0, 15, 0)).Position, (at * CFrame.new(0, 17.2, 0)).Position, 0.4, WHITE, nil, GHOST)
		part(g, "Block", v(3, 0.4, 0.4), at * CFrame.new(0, 17.2, 0), WHITE, nil, GHOST)
	end
	-- a brass telescope looks out over the bay
	local eye = tower * CFrame.new(0, 18.4, 0) * CFrame.Angles(0.32, 0, 0)
	rod(g, (tower * CFrame.new(0, 15, 0)).Position, (tower * CFrame.new(0, 18.4, 0)).Position, 0.9, rgb(84, 74, 118), M.Metal, GHOST)
	for i, def in { { 2.6, 1.7, 2.4 }, { 3, 2.2, -0.3 }, { 3, 2.8, -3.2 } } do
		part(g, "Cylinder", v(def[1], def[2], def[2]), eye * CFrame.new(0, 0, def[3]) * Kit.FACING, if i == 2 then navy else brass, M.Metal, GHOST)
	end
	part(g, "Cylinder", v(0.5, 3.3, 3.3), eye * CFrame.new(0, 0, -4.8) * Kit.FACING, brass, M.Metal, GHOST)
	part(g, "Cylinder", v(0.3, 2.6, 2.6), eye * CFrame.new(0, 0, -5) * Kit.FACING, rgb(150, 230, 255), M.Neon, GHOST)
	-- the map: sea, isles, a dotted route and pins
	local map = cf * CFrame.new(-6.4, 3.3, -3) * CFrame.Angles(0, -0.5, 0) * CFrame.Angles(0.5, 0, 0)
	for x = -1, 1, 2 do
		rod(g, (map * CFrame.new(x * 3, 0, 0)).Position, (map * CFrame.new(x * 3, 0, 0)).Position - v(0, 3.4, 0), 0.6, rgb(112, 78, 56), M.Wood, GHOST)
	end
	part(g, "Block", v(8.6, 0.5, 5.8), map, rgb(112, 78, 56), M.WoodPlanks, SOFT)
	part(g, "Block", v(8, 0.5, 5.2), map * CFrame.new(0, 0.1, 0), rgb(240, 220, 172), M.Fabric, GHOST)
	part(g, "Block", v(7.4, 0.5, 4.6), map * CFrame.new(0, 0.14, 0), rgb(92, 186, 214), nil, GHOST)
	for i, isle in { { -2.4, -1, 1.7 }, { 0.6, 0.9, 1.4 }, { 2.4, -0.9, 1.9 }, { -1.6, 1.4, 1 } } do
		part(g, "Round", v(isle[3], 0.4, isle[3] * 0.8), map * CFrame.new(isle[1], 0.4, isle[2]), Scenery.TOY[i % 5 + 1]:Lerp(rgb(120, 200, 100), 0.6), nil, GHOST)
	end
	for i = 0, 6 do
		part(g, "Block", v(0.44, 0.1, 0.16), map * CFrame.new(-2.2 + i * 0.7, 0.45, math.sin(i * 0.9) * 0.9) * CFrame.Angles(0, math.cos(i * 0.9), 0), rgb(232, 74, 74), nil, GHOST)
	end
	for i, pin in { { -2.4, -1 }, { 2.4, -0.9 } } do
		rod(g, (map * CFrame.new(pin[1], 0.4, pin[2])).Position, (map * CFrame.new(pin[1], 1.5, pin[2])).Position, 0.14, WHITE, nil, GHOST)
		part(g, "Ball", v(0.6, 0.6, 0.6), map * CFrame.new(pin[1], 1.6, pin[2]), if i == 1 then rgb(74, 218, 86) else rgb(232, 74, 74), nil, GHOST)
	end
	-- luggage that is ready to go
	for i, def in { { 5.4, 1.6, -3.4, 2.6, wood }, { 7.6, 1.6, -1.6, 2.4, rgb(196, 92, 84) }, { 6.2, 3.7, -2.8, 1.8, rgb(84, 150, 170) } } do
		part(g, "Block", v(def[4] * 1.3, def[4] * 0.9, def[4]), cf * CFrame.new(def[1], def[2], def[3]) * CFrame.Angles(0, i * 0.7, 0), def[5], M.Fabric, SOFT)
		part(g, "Block", v(def[4] * 0.3, def[4] * 0.94, def[4] * 1.04), cf * CFrame.new(def[1], def[2], def[3]) * CFrame.Angles(0, i * 0.7, 0), rgb(96, 66, 52), M.Fabric, GHOST)
	end
	-- a mast with signal flags
	local top = (tower * CFrame.new(0, 27, 0)).Position
	rod(g, (tower * CFrame.new(3.4, 15, 0)).Position, (tower * CFrame.new(3.4, 27, 0)).Position, 0.5, WHITE, nil, GHOST)
	part(g, "Ball", v(1.1, 1.1, 1.1), tower * CFrame.new(3.4, 27.2, 0), brass, M.Metal, GHOST)
	for i = 0, 3 do
		Kit.triangle(g, tower * CFrame.new(3.4 - 1.6, 25.8 - i * 2.2, 0) * CFrame.Angles(0, 0, math.pi / 2), 1.9, 3, 0.16, Scenery.TOY[i + 1], M.Fabric, GHOST)
	end
	local spot = Kit.anchor(g, (cf * CFrame.new(0, 3.6, -5)).Position, "Spot")
	Kit.text(Kit.billboard(spot, v(16, 4.4, 0), v(0, top.Y - 0.6, 0), 170), { Name = "Label", Size = UDim2.fromScale(1, 1), Text = "EXPEDITIONS", TextColor3 = rgb(150, 224, 255) })
end

-- an open workshop where charms are made: anvil, kiln and a cloth roof, on a round stone floor
local function forge(hub)
	local g = group("Forge", hub)
	local cf = CFrame.lookAt(Config.FORGE_POS, Vector3.zero)
	local stone, dark, copper = rgb(150, 138, 186), rgb(84, 74, 118), rgb(224, 140, 88)
	disc(g, cf.Position, 11, 0.7, 2.4, stone:Lerp(BLACK, 0.2), M.Slate)
	disc(g, cf.Position, 9.4, 1, 1.6, stone:Lerp(WHITE, 0.2), M.Pavement)
	Kit.star(g, cf * CFrame.new(0, 1.06, -4.4) * CFrame.Angles(-math.pi / 2, 0, 0), 2.8, 0.2, rgb(214, 140, 255), M.Neon, GHOST)
	-- kiln with a chimney
	part(g, "Round", v(8.4, 9, 7.4), cf * CFrame.new(0, 3.4, 5.4), rgb(190, 116, 96), M.Brick, SOFT)
	part(g, "Cylinder", v(9, 2.8, 2.8), cf * CFrame.new(0, 9.4, 6) * UP, rgb(172, 102, 86), M.Brick, SOFT)
	part(g, "Cylinder", v(0.9, 3.8, 3.8), cf * CFrame.new(0, 14, 6) * UP, dark, M.Slate, GHOST)
	part(g, "Round", v(4.2, 4.4, 1.4), cf * CFrame.new(0, 3, 2.1), dark, M.Slate, GHOST)
	local fire = part(g, "Round", v(3.2, 3.4, 1.5), cf * CFrame.new(0, 2.8, 1.9), rgb(255, 150, 60), M.Neon, GHOST)
	part(g, "Round", v(1.8, 2.2, 1.6), cf * CFrame.new(0, 2.5, 1.8), rgb(255, 232, 140), M.Neon, GHOST)
	Kit.glow(fire, rgb(255, 160, 80), 26, 1.8)
	-- anvil
	part(g, "Block", v(2.2, 1.6, 2), cf * CFrame.new(0, 1.8, -1.6), dark, M.Metal, SOFT)
	part(g, "Block", v(4, 1.1, 1.9), cf * CFrame.new(0, 3, -1.6), rgb(116, 112, 146), M.Metal, SOFT)
	part(g, "Wedge", v(1.4, 0.9, 1.7), cf * CFrame.new(2.7, 3.1, -1.6) * CFrame.Angles(math.pi, math.pi / 2, 0), rgb(116, 112, 146), M.Metal, GHOST)
	Scenery.shard(g, cf * CFrame.new(-0.3, 3.5, -1.6) * CFrame.Angles(0.1, 0.4, 0.2), 0.5, 1.7, rgb(214, 120, 255), M.Neon)
	-- posts, beams and a striped cloth roof
	for x = -1, 1, 2 do
		rod(g, (cf * CFrame.new(x * 7.4, 0, -4)).Position, (cf * CFrame.new(x * 7.4, 9.4, -4)).Position, 0.9, BEAM, M.Wood, SOFT)
		rod(g, (cf * CFrame.new(x * 7.4, 0, 5)).Position, (cf * CFrame.new(x * 7.4, 11.4, 5)).Position, 0.9, BEAM, M.Wood, SOFT)
		part(g, "Ball", v(1.5, 1.5, 1.5), cf * CFrame.new(x * 7.4, 9.9, -4), copper, M.Metal, GHOST)
	end
	for i = 0, 8 do
		if math.abs(i - 4) > 0.5 then
			part(g, "Block", v(1.86, 0.4, 11), cf * CFrame.new((i - 4) * 1.84, 10.6, 0.2) * CFrame.Angles(-0.2, 0, 0), if i % 2 == 0 then rgb(150, 92, 226) else rgb(255, 246, 236), M.Fabric, GHOST)
		else
			part(g, "Block", v(1.86, 0.4, 7), cf * CFrame.new(0, 10.2, -1.8) * CFrame.Angles(-0.2, 0, 0), rgb(150, 92, 226), M.Fabric, GHOST)
		end
		part(g, "Round", v(1.84, 1.9, 0.6), cf * CFrame.new((i - 4) * 1.84, 8.9, -5.2), if i % 2 == 0 then rgb(150, 92, 226) else rgb(255, 246, 236), M.Fabric, GHOST)
	end
	-- jars and crystals on a side table
	part(g, "Block", v(2.6, 2.6, 6), cf * CFrame.new(-6.4, 2.2, 0.6), rgb(172, 122, 80), M.WoodPlanks, SOFT)
	for i, color in { rgb(120, 236, 214), rgb(196, 110, 255), rgb(255, 214, 90) } do
		part(g, "Cylinder", v(1.4, 1.2, 1.2), cf * CFrame.new(-6.4, 4.2, -2.6 + i * 1.6) * UP, color, M.Glass, { CanCollide = false, CanTouch = false, CastShadow = false, Transparency = 0.2 })
		part(g, "Ball", v(0.8, 0.8, 0.8), cf * CFrame.new(-6.4, 4.1, -2.6 + i * 1.6), color:Lerp(WHITE, 0.4), M.Neon, GHOST)
	end
	part(g, "Cylinder", v(2.6, 2.8, 2.8), cf * CFrame.new(6.2, 2.2, 0.8) * UP, rgb(142, 98, 66), M.Wood, SOFT)
	part(g, "Cylinder", v(0.3, 2.3, 2.3), cf * CFrame.new(6.2, 3.45, 0.8) * UP, rgb(96, 190, 236), M.Glass, GHOST)
	local spot = Kit.anchor(g, (cf * CFrame.new(0, 3.4, -3.4)).Position, "Spot")
	Kit.text(Kit.billboard(spot, v(16, 4.6, 0), v(0, 13.4, 0), 170), { Name = "Label", Size = UDim2.fromScale(1, 1), Text = "CHARM FORGE", TextColor3 = rgb(226, 178, 255) })
end
local function baitShop(hub) -- where the eastern pier begins
	local g = group("BaitShop", hub)
	local cf = CFrame.lookAt(v(58, 0, 116), v(36, 0, 124))
	Hub.stall(g, cf, rgb(48, 168, 196), "fruit")
	for i = 0, 2 do -- rods in a rack
		rod(
			g,
			(cf * CFrame.new(-8.6 - i * 0.7, 0, 0.6)).Position,
			(cf * CFrame.new(-7.6 - i * 1.2, 9.5, 2)).Position,
			0.24,
			({ rgb(226, 160, 90), rgb(90, 200, 160), rgb(230, 96, 120) })[i + 1],
			M.Wood,
			GHOST
		)
	end
	local fish = cf * CFrame.new(0, 13, -1.6)
	part(g, "Round", v(6, 3.4, 1.4), fish, rgb(66, 176, 255), nil, GHOST)
	part(g, "Round", v(4.6, 1.6, 1.44), fish * CFrame.new(-0.2, -0.7, 0), rgb(226, 246, 255), nil, GHOST)
	Kit.triangle(g, fish * CFrame.new(4.4, 0, 0) * CFrame.Angles(0, 0, math.pi / 2) * CFrame.new(0, -1.6, 0), 3.2, 2.6, 0.9, rgb(255, 170, 60), nil, GHOST)
	part(g, "Ball", v(0.9, 0.9, 0.9), fish * CFrame.new(-1.9, 0.5, -0.5), WHITE, nil, GHOST)
	part(g, "Ball", v(0.5, 0.5, 0.5), fish * CFrame.new(-2, 0.5, -0.86), BLACK, nil, GHOST)
	local spot = Kit.anchor(g, (cf * CFrame.new(0, 3.6, -5)).Position, "Spot")
	Kit.text(Kit.billboard(spot, v(14, 4, 0), v(0, 14.6, 0), 150), { Name = "Label", Size = UDim2.fromScale(1, 1), Text = "BAIT & RODS", TextColor3 = rgb(170, 230, 255) })
end

local function plots(map)
	local all = group("Plots", map)
	local s = Config.PLOT_SIZE
	for i = 1, Config.MAX_PLAYERS do
		local plot = group(`Plot{i}`, all)
		local cf = Config.plotCFrame(i)
		part(plot, "Block", v(s, 3, s), cf * CFrame.new(0, -1, 0), rgb(84, 88, 122), M.Concrete)
		part(plot, "Block", v(s - 4, 0.2, s - 4), cf * CFrame.new(0, 0.52, 0), rgb(120, 124, 158), M.DiamondPlate)
		part(plot, "Block", v(s - 16, 0.2, s - 16), cf * CFrame.new(0, 0.58, 0), rgb(98, 102, 136), M.Concrete, GHOST)
		for k = 0, 3 do -- rounded corner towers with a light on top
			local x, z = if k % 2 == 0 then -1 else 1, if k < 2 then -1 else 1
			local at = cf * CFrame.new(x * (s / 2 - 1.6), 0, z * (s / 2 - 1.6))
			part(plot, "Cylinder", v(6, 4.4, 4.4), at * CFrame.new(0, 1.4, 0) * UP, rgb(66, 68, 100), M.Metal)
			part(plot, "Cylinder", v(0.8, 4.8, 4.8), at * CFrame.new(0, 4.2, 0) * UP, rgb(255, 190, 80), M.Neon, GHOST)
			part(plot, "Round", v(3.6, 2.6, 3.6), at * CFrame.new(0, 4.9, 0), rgb(255, 214, 120), M.Neon, GHOST)
		end
		for side = -1, 1, 2 do -- open on every side: a glowing kerb instead of a fence
			part(plot, "Block", v(0.9, 0.5, s - 7), cf * CFrame.new(side * (s / 2 - 0.8), 0.6, 0), rgb(255, 190, 80), M.Neon, GHOST)
			part(plot, "Block", v(2, 14, 2), cf * CFrame.new(side * 13.6, 7, -s / 2 + 1.5), rgb(66, 68, 100), M.Metal)
			part(plot, "Block", v(0.5, 12, 2.2), cf * CFrame.new(side * 12.5, 7, -s / 2 + 1.5), rgb(255, 190, 80), M.Neon, GHOST)
			part(plot, "Cylinder", v(9, 3, 3), cf * CFrame.new(side * 17, 4.4, -s / 2 + 1.8) * UP, rgb(150, 98, 82), M.Brick, GHOST)
		end
		part(plot, "Block", v(s - 7, 0.5, 0.9), cf * CFrame.new(0, 0.6, s / 2 - 0.8), rgb(255, 190, 80), M.Neon, GHOST)
		part(plot, "Block", v(31, 6.8, 1.6), cf * CFrame.new(0, 15.4, -s / 2 + 1.8), rgb(66, 68, 100), M.Metal, GHOST)
		local sign = part(plot, "Block", v(28, 5.2, 1), cf * CFrame.new(0, 15.4, -s / 2 + 1), rgb(44, 36, 78), nil, { Name = "Sign", CanCollide = false })
		for k = -4, 4 do -- light bulbs along the top
			part(plot, "Ball", Vector3.one * 1.1, cf * CFrame.new(k * 3.4, 19.2, -s / 2 + 1.4), rgb(255, 232, 150), M.Neon, GHOST)
		end
		for side = -1, 1, 2 do -- a gear on each end of the sign
			local gear = cf * CFrame.new(side * 16.6, 15.4, -s / 2 + 1.2)
			part(plot, "Cylinder", v(1.2, 5.2, 5.2), gear * Kit.FACING, rgb(206, 150, 78), M.Metal, GHOST)
			for t = 0, 5 do
				part(plot, "Block", v(1.5, 6.8, 1.1), gear * CFrame.Angles(0, 0, t * math.pi / 6), rgb(190, 136, 70), M.Metal, GHOST)
			end
			part(plot, "Cylinder", v(1.4, 1.8, 1.8), gear * Kit.FACING, rgb(66, 68, 100), M.Metal, GHOST)
		end
		Kit.text(
			Kit.surface(sign, Enum.NormalId.Front),
			{ Name = "Label", Size = UDim2.fromScale(0.94, 0.8), Position = UDim2.fromScale(0.03, 0.1), Text = "Empty Foundry", TextColor3 = rgb(255, 226, 120) }
		)
		part(plot, "Cylinder", v(0.5, 12.4, 12.4), cf * CFrame.new(0, 0.72, -14) * UP, rgb(66, 68, 100), M.Metal, GHOST)
		local collector = part(plot, "Cylinder", v(0.6, 10, 10), cf * CFrame.new(0, 0.8, -14) * UP, rgb(120, 255, 150), M.Neon, { Name = "Collector", CanCollide = false })
		Kit.text(Kit.billboard(collector, v(14, 5, 0), v(0, 6, 0), 110), { Name = "Label", Size = UDim2.fromScale(1, 1), Text = "", TextColor3 = rgb(255, 235, 130) })
	end
end

function Hub.build(map)
	Kit.reseed(20262)
	local hub = group("Hub", map)
	plaza(hub)
	local spawn = Instance.new("SpawnLocation")
	spawn.Size, spawn.CFrame = v(12, 0.6, 12), CFrame.new(Config.SPAWN_POS.X, 0.55, Config.SPAWN_POS.Z) * CFrame.Angles(0, math.pi, 0)
	spawn.Anchored, spawn.Neutral, spawn.Duration = true, true, 0
	spawn.Transparency, spawn.CanCollide = 1, false
	spawn.TopSurface = Enum.SurfaceType.Smooth
	spawn.Parent = hub
	disc(hub, v(Config.SPAWN_POS.X, 0, Config.SPAWN_POS.Z), 7, 0.92, 0.5, rgb(150, 230, 255), M.Neon, GHOST)
	disc(hub, v(Config.SPAWN_POS.X, 0, Config.SPAWN_POS.Z), 6.4, 0.96, 0.5, rgb(246, 242, 255), M.Marble, GHOST)
	Kit.star(hub, CFrame.new(Config.SPAWN_POS.X, 1, Config.SPAWN_POS.Z) * CFrame.Angles(-math.pi / 2, 0, 0), 4.8, 0.2, rgb(150, 230, 255), M.Neon, GHOST)
	crater(hub)
	boards(hub)
	boulevard(hub)
	town(hub)
	harbour(hub)
	tripOffice(hub)
	forge(hub)
	baitShop(hub)
	Races.club(hub)
	Isles.portal(hub, CFrame.lookAt(Config.RIFT_POS, Vector3.zero), "Rift", rgb(190, 80, 255), "THE RIFT")
	for world = 2, #Config.Worlds do
		Isles.portal(hub, Config.portalCFrame(world), `Portal{world}`, Config.Worlds[world].color, string.upper(Config.Worlds[world].name))
	end
	plots(map)
end
return Hub
