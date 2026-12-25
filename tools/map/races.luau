-- Board races: a chequered gate at the start and the finish of every course, and the race club in the hub.
local roblox = require("@lune/roblox")
local Kit = require("./kit")
local CFrame, Vector3, Color3, Enum, UDim2 = roblox.CFrame, roblox.Vector3, roblox.Color3, roblox.Enum, roblox.UDim2
local v, rgb, M = Vector3.new, Color3.fromRGB, Enum.Material
local part, rod, disc, group = Kit.part, Kit.rod, Kit.disc, Kit.group
local UP, GHOST, SOFT, WHITE = Kit.UP, Kit.GHOST, Kit.SOFT, Kit.WHITE
local fine, turn, vine, OFF = Kit.fine, Kit.turn, Kit.vine, Kit.SKIP
local Race = Kit.load("Race")
local INK, GOLD = rgb(38, 34, 56), rgb(255, 204, 82)
local TONES = { { rgb(255, 92, 92), rgb(76, 170, 255) }, { rgb(255, 130, 200), rgb(140, 110, 255) }, { rgb(110, 236, 255), rgb(190, 80, 255) } }
local Races = {}

local function chequers(g, cf, columns, rows, size)
	for x = 0, columns - 1 do
		for y = 0, rows - 1 do
			part(g, "Block", v(size, size, 0.5), cf * CFrame.new((x - (columns - 1) / 2) * size, (y - (rows - 1) / 2) * size, 0), if (x + y) % 2 == 0 then INK else WHITE, M.SmoothPlastic, GHOST)
		end
	end
end

local function gate(parent, name, cf, tones, text)
	local home = group(name, parent)
	Kit.single(home, "Arch", cf, function(g)
		for side = -1, 1, 2 do
			local foot = cf * CFrame.new(side * 19, 0, 0)
			part(g, "Cylinder", v(3, 8.4, 8.4), foot * UP, tones[1], nil, OFF) -- a buoy
			part(g, "Cylinder", v(1.1, 8.8, 8.8), foot * CFrame.new(0, 0.6, 0) * UP, WHITE, nil, OFF)
			part(g, "Cylinder", v(2.2, 5.4, 5.4), foot * CFrame.new(0, 2.4, 0) * UP, tones[2], nil, OFF)
			turn(g, foot, { { 3, -2 }, { 4, -1.6 }, { 4.5, -0.6 }, { 4.5, 0.1 } }, tones[1], nil, 28)
			turn(g, foot, { { 4.5, 0.1 }, { 4.7, 0.3 }, { 4.7, 0.8 }, { 4.4, 1 } }, WHITE, nil, 28)
			turn(g, foot, { { 4.4, 1 }, { 4, 1.6 }, { 2.9, 2.2 }, { 2.7, 3 }, { 2.9, 3.4 }, { 2.2, 3.8 }, { 1.1, 4 } }, tones[2], nil, 28)
			for i = 0, 5 do -- rubber rings around the buoy
				local a = i / 6 * math.pi * 2
				vine(g, {
					{ foot * v(math.cos(a) * 3, 2.6, math.sin(a) * 3), 0.3 },
					{ foot * v(math.cos(a) * 3.7, 3.2, math.sin(a) * 3.7), 0.3 },
					{ foot * v(math.cos(a) * 2.6, 3.7, math.sin(a) * 2.6), 0.3 },
				}, GOLD, M.Metal, 6)
			end
			for i = 0, 5 do
				part(g, "Cylinder", v(3.4, 1.7, 1.7), foot * CFrame.new(0, 5 + i * 3.4, 0) * UP, if i % 2 == 0 then WHITE else tones[1], nil, GHOST)
			end
			local lamp = part(g, "Ball", v(3, 3, 3), foot * CFrame.new(0, 26.6, 0), GOLD, M.Neon, GHOST)
			turn(g, foot, { { 0.85, 24.8 }, { 1.4, 25 }, { 1.5, 25.4 }, { 1, 25.6 } }, tones[2], M.Metal, 16)
			if side == 1 then
				Kit.glow(lamp, GOLD, 26, 1)
			end
			Kit.triangle(g, foot * CFrame.new(side * 3.2, 23, 0) * CFrame.Angles(0, 0, side * -math.pi / 2), 4, 5, 0.3, tones[2], M.Fabric, GHOST)
		end
		chequers(g, cf * CFrame.new(0, 21, 0), 15, 2, 2.5)
		part(g, "Block", v(38, 0.7, 0.9), cf * CFrame.new(0, 24, 0), GOLD, M.Neon, GHOST)
		part(g, "Block", v(38, 0.7, 0.9), cf * CFrame.new(0, 18, 0), GOLD, M.Neon, GHOST)
	end)
	local spot = Kit.anchor(home, (cf * CFrame.new(0, 4, 0)).Position, "Spot")
	Kit.text(Kit.billboard(spot, v(34, 7, 0), v(0, 26, 0), 420), { Name = "Label", Size = UDim2.fromScale(1, 1), Text = text, TextColor3 = rgb(255, 236, 150) })
	return home
end

function Races.club(hub)
	local home = group("RaceClub", hub)
	local cf = CFrame.lookAt(Kit.Config.RACE_POS, v(-81.7, 0, 125.8)) * CFrame.new(0, 0, 3)
	Kit.single(home, "Podium", cf, function(g)
		disc(g, cf.Position, 11, 0.5, 2.2, rgb(150, 138, 186), M.Slate, { Form = "bricks 1 2.6 0.2" })
		disc(g, cf.Position, 10, 0.75, 1.6, rgb(236, 228, 246), M.Pavement)
		for i, step in { { 0, 4.2, 3 }, { -4.6, 3, 2 }, { 4.6, 2, 1 } } do -- the podium
			part(g, "Block", v(4.4, step[2], 4.4), cf * CFrame.new(step[1], 0.6 + step[2] / 2, 1), rgb(70, 62, 110), nil)
			part(g, "Block", v(4.7, 0.5, 4.7), cf * CFrame.new(step[1], 0.8 + step[2], 1), Race.MEDALS[step[3]].color, M.Neon, GHOST)
			Kit.star(g, cf * CFrame.new(step[1], 0.6 + step[2] / 2, -1.4), 0.9, 0.3, Race.MEDALS[step[3]].color, M.Neon, GHOST)
		end
		for side = -1, 1, 2 do -- an arch with flags
			rod(g, (cf * CFrame.new(side * 9, 0, 3.4)).Position, (cf * CFrame.new(side * 9, 15, 3.4)).Position, 1.1, WHITE, nil, SOFT)
			part(g, "Ball", v(2, 2, 2), cf * CFrame.new(side * 9, 15.8, 3.4), GOLD, M.Neon, GHOST)
			-- boards leaning in a rack
			for i = 0, 1 do
				local tone = TONES[1][i + 1]
				part(g, "Round", v(2, 8, 0.6), cf * CFrame.new(side * (7.6 + i * 2.2), 4.4, 2 - i * 1.4) * CFrame.Angles(0.16, 0, side * -0.1), tone, nil, Kit.as("smooth", GHOST))
				part(g, "Block", v(0.4, 6.6, 0.64), cf * CFrame.new(side * (7.6 + i * 2.2), 4.4, 1.96 - i * 1.4) * CFrame.Angles(0.16, 0, side * -0.1), WHITE, nil, GHOST)
			end
		end
		chequers(g, cf * CFrame.new(0, 13, 3.4), 9, 2, 2)
		local gold = Race.MEDALS[3].color -- a cup on the middle step
		turn(
			g,
			cf * CFrame.new(0, 5.3, 1),
			{ { 0.9, 0 }, { 0.9, 0.3 }, { 0.5, 0.5 }, { 0.24, 0.9 }, { 0.3, 1.3 }, { 0.9, 1.7 }, { 1.3, 2.5 }, { 1.4, 3.3 }, { 1.24, 3.36 }, { 1, 2.6, 0.7 }, { 0, 2, 0.6 } },
			gold,
			M.Metal,
			20
		)
		for side = -1, 1, 2 do
			vine(g, { { cf * v(side * 1.2, 8.3, 1), 0.2 }, { cf * v(side * 2, 8.2, 1), 0.2 }, { cf * v(side * 1.9, 7.4, 1), 0.2 }, { cf * v(side * 1, 7, 1), 0.2 } }, gold, M.Metal, 6)
		end
	end)
	local spot = Kit.anchor(home, (cf * CFrame.new(0, 3.6, -4)).Position, "Spot")
	Kit.text(Kit.billboard(spot, v(14, 4, 0), v(0, 15.2, 0), 150), { Name = "Label", Size = UDim2.fromScale(1, 1), Text = "RACE CLUB", TextColor3 = rgb(255, 236, 150) })
end

function Races.build(map)
	for world = 1, #Kit.Config.Worlds do
		local g = group(`Races{world}`, map.Skies)
		for _, def in Race.Courses do
			if def.world == world then
				local course = Race.course(def.id)
				gate(g, `Start_{def.id}`, course.start, TONES[world], string.upper(def.name))
				gate(g, `Finish_{def.id}`, course.rings[#course.rings], TONES[world], "FINISH")
			end
		end
	end
end

-- True where a racing line passes, so nothing solid is put there.
local lines = {}
for _, def in Race.Courses do
	for i, at in Race.course(def.id).path do
		if i % 2 == 1 then
			table.insert(lines, at)
		end
	end
end
function Races.crosses(at, gap)
	for _, point in lines do
		if (point.X - at.X) ^ 2 + (point.Z - at.Z) ^ 2 < gap * gap then
			return true
		end
	end
	return false
end
return Races
