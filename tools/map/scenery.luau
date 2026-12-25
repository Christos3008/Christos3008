-- Everything that stands on the islands: trees, rocks, houses and landmarks for all 36 themes.
-- Every maker is D.name(group, cframe on the ground, scale, colour, second colour, rock colour).
local roblox = require("@lune/roblox")
local Kit = require("./kit")
local Ships = require("./ships")
local CFrame, Vector3, Color3, Enum = roblox.CFrame, roblox.Vector3, roblox.Color3, roblox.Enum
local v, rgb = Vector3.new, Color3.fromRGB
local M = Enum.Material
local UP, GHOST = Kit.UP, Kit.GHOST
local part, rod, rand = Kit.part, Kit.rod, Kit.rand
local D = {}
local LEAF = M.LeafyGrass
local DEEP = rgb(24, 64, 74)
-- A crown of round puffs: deep colour underneath, light on top.
local function crown(g, top, s, a, b, wide)
	local w = wide or 1
	part(g, "Round", v(7.6 * w, 6.4, 7.6 * w) * s, top * CFrame.new(0, 1.8 * s, 0), a, LEAF, { CanCollide = false })
	local turn = rand(0, 6)
	for i = 0, 5 do
		local t = turn + i / 6 * math.pi * 2
		part(
			g,
			"Round",
			v(4.9, 4.3, 4.9) * s * rand(0.88, 1.12),
			top * CFrame.new(math.cos(t) * 3.3 * w * s, (0.2 + i % 2 * 0.9) * s, math.sin(t) * 3.3 * w * s),
			a:Lerp(DEEP, 0.3 - i % 3 * 0.1),
			LEAF,
			{ CanCollide = false }
		)
	end
	for i = 0, 3 do
		local t = turn + 0.5 + i / 4 * math.pi * 2
		part(
			g,
			"Round",
			v(4.3, 3.7, 4.3) * s * rand(0.9, 1.1),
			top * CFrame.new(math.cos(t) * 2.1 * w * s, (3.5 + i % 2 * 0.5) * s, math.sin(t) * 2.1 * w * s),
			a:Lerp(b, 0.45 + i % 2 * 0.25),
			LEAF,
			{ CanCollide = false }
		)
	end
	part(g, "Round", v(4.2, 3.4, 4.2) * s, top * CFrame.new(0.4 * s, 5.4 * s, 0.2 * s), b, LEAF, { CanCollide = false })
end
local function trunk(g, at, s, height, w, tone)
	local mid, top = at * CFrame.new(rand(-0.5, 0.5) * s, height * 0.5 * s, rand(-0.5, 0.5) * s), at * CFrame.new(rand(-0.9, 0.9) * s, height * s, rand(-0.6, 0.6) * s)
	Kit.limb(g, { { (at * CFrame.new(0, -1.4, 0)).Position, w * 1.2 * s }, { mid.Position, w * 0.98 * s }, { top.Position + v(0, 1.4 * s, 0), w * 0.66 * s } }, tone, M.Wood, nil, 12, 0.62)
	for i = 0, 3 do -- roots
		local t = i * 1.6 + 0.4
		rod(g, (at * CFrame.new(0, 1.1 * s, 0)).Position, (at * CFrame.new(math.cos(t) * w * 1.25 * s, -0.7, math.sin(t) * w * 1.25 * s)).Position, w * 0.52 * s, tone, M.Wood, Kit.as("skip", GHOST))
	end
	return top
end
function D.tree(g, at, s, a, b)
	local bark = rgb(132, 92, 64)
	local top = trunk(g, at, s, 7.6, 1.8, bark)
	for i = 0, 1 do
		local t = i * 3 + 0.8
		local tip = (top * CFrame.new(math.cos(t) * 2.8 * s, 0.9 * s, math.sin(t) * 2.8 * s)).Position
		Kit.limb(
			g,
			{ { (at * CFrame.new(0, 4.4 * s, 0)).Position, 0.95 * s }, { (at * CFrame.new(math.cos(t) * 1.3 * s, 6.2 * s, math.sin(t) * 1.3 * s)).Position, 0.75 * s }, { tip, 0.4 * s } },
			bark,
			M.Wood,
			GHOST,
			7
		)
	end
	crown(g, top, s, a, b)
end
-- Light versions that cover the hills: a handful of parts each.
function D.treelet(g, at, s, a, b)
	local lean, big = v(rand(-0.6, 0.6), 0, rand(-0.6, 0.6)), Kit.as("leaf 1.5", { CanCollide = false })
	Kit.limb(g, { { at * v(0, -1.5, 0), 1.7 * s }, { at * (lean * s + v(0, 2.6 * s, 0)), 1.4 * s }, { at * v(0, 7 * s, 0), 0.9 * s } }, rgb(118, 84, 62), M.Wood, Kit.SOFT, 9, 0.5)
	part(g, "Round", v(8, 6.4, 8) * s, at * CFrame.new(0, 8 * s, 0), a, LEAF, big)
	for i = 0, 2 do
		local t = i * 2.1 + s
		part(g, "Round", v(5, 4.4, 5) * s * rand(0.9, 1.15), at * CFrame.new(math.cos(t) * 2.9 * s, (6.8 + i * 0.4) * s, math.sin(t) * 2.9 * s), a:Lerp(DEEP, 0.24 - i * 0.08), LEAF, big)
	end
	part(g, "Round", v(5.4, 4, 5.4) * s, at * CFrame.new(rand(-0.8, 0.8) * s, 10.6 * s, rand(-0.8, 0.8) * s), b, LEAF, big)
end
function D.pinelet(g, at, s, a, b)
	Kit.limb(g, { { at * v(0, -1.5, 0), 1.4 * s }, { at * v(0, 5 * s, 0), 0.9 * s } }, rgb(104, 78, 64), M.Wood, Kit.SOFT, 8, 0.5)
	for i = 0, 3 do
		local w = (7.6 - i * 1.55) * s
		part(
			g,
			"Round",
			v(w, 4.4 * s, w),
			at * CFrame.new(0, (4 + i * 2.7) * s, 0) * CFrame.Angles(rand(-0.05, 0.05), i, rand(-0.05, 0.05)),
			a:Lerp(b, i * 0.3),
			LEAF,
			Kit.as(`skirt {10 - i} 0.34`, { CanCollide = false })
		)
	end
end
function D.palmlet(g, at, s)
	local top = at * CFrame.new(1.8 * s, 9.6 * s, 0)
	Kit.limb(g, { { at * v(0, -1.5, 0), 1.4 * s }, { at * v(0.3 * s, 4 * s, 0), 1.05 * s }, { top.Position, 0.8 * s } }, rgb(176, 130, 84), M.Wood, Kit.SOFT, 9, 0.35)
	for i = 0, 2 do
		part(g, "Round", Vector3.one * 0.9 * s, top * CFrame.new(math.cos(i * 2.1) * 0.6 * s, -0.4 * s, math.sin(i * 2.1) * 0.6 * s), rgb(120, 78, 50), nil, GHOST)
	end
	for i = 0, 6 do
		local way, droop = CFrame.Angles(0, i * 0.898 + 0.3, 0), rand(0, 0.8)
		part(
			g,
			"Block",
			Vector3.one * 0.2 * s,
			top,
			if i % 2 == 0 then rgb(76, 178, 92) else rgb(110, 206, 104),
			LEAF,
			Kit.as(`frond {1.7 * s} {Kit.path({ { v(0, 0, 0) }, { way * v(0, 1.3 * s, -2 * s) }, { way * v(0, (1 - droop) * s, -4.4 * s) }, { way * v(0, (-1.4 - droop) * s, -6.2 * s) } })}`, GHOST)
		)
	end
	for i = 0, 5 do
		part(
			g,
			"Round",
			v(1.8, 0.5, 6.4) * s,
			top * CFrame.Angles(0, i * 1.047, 0) * CFrame.Angles(-0.25, 0, 0) * CFrame.new(0, 0.3 * s, -2.8 * s),
			if i % 2 == 0 then rgb(76, 178, 92) else rgb(110, 206, 104),
			LEAF,
			Kit.as("skip", { CanCollide = false, CanTouch = false })
		)
	end
end
function D.shardlet(g, at, s, a, b)
	for i = 0, 2 do
		local h, w = ({ 9, 5.6, 4.2 })[i + 1] * s, ({ 2.6, 1.9, 1.6 })[i + 1] * s
		local cf = at * CFrame.Angles(0, i * 2.2, 0) * CFrame.Angles(i * 0.28, 0, 0)
		part(
			g,
			"Block",
			v(w, h, w),
			cf * CFrame.new(0, h / 2 - 1.4, 0),
			if i == 1 then b else a,
			if i == 1 then M.Neon else M.Glass,
			{ CanCollide = i == 0, Transparency = if i == 1 then 0 else 0.1, Form = "gem" }
		)
		part(
			g,
			"Block",
			Vector3.one * w * 0.8,
			cf * CFrame.new(0, h - 1.4, 0) * CFrame.Angles(-0.6155, 0, 0) * CFrame.Angles(0, 0, math.pi / 4),
			if i == 1 then b else a,
			if i == 1 then M.Neon else M.Glass,
			Kit.as("skip", GHOST)
		)
	end
end
function D.boulders(g, at, s, a)
	local tone = a or rgb(140, 134, 142)
	part(g, "Round", v(6, 4.6, 5.2) * s, at * CFrame.new(0, 0.6 * s, 0) * CFrame.Angles(0.3, 0.5, 0.2), tone, M.Slate)
	part(g, "Round", v(3.6, 3, 3.4) * s, at * CFrame.new(3.4 * s, 0.2 * s, 1 * s) * CFrame.Angles(0.1, 1.2, 0.4), tone:Lerp(rgb(255, 255, 255), 0.12), M.Slate)
	part(g, "Round", v(2.4, 1.8, 2.2) * s, at * CFrame.new(-2.8 * s, 0, 1.8 * s), tone:Lerp(rgb(0, 0, 0), 0.1), M.Slate)
end
function D.cypress(g, at, s, a, b)
	rod(g, (at * CFrame.new(0, -1.5, 0)).Position, (at * CFrame.new(0, 3 * s, 0)).Position, 0.9 * s, rgb(118, 90, 68), M.Wood, Kit.SOFT)
	part(g, "Round", v(3.6, 13, 3.6) * s, at * CFrame.new(0, 8 * s, 0), a, LEAF, Kit.as("leaf 1.15", { CanCollide = false }))
	part(g, "Round", v(2.6, 9, 2.6) * s, at * CFrame.new(0.3 * s, 10.4 * s, 0.3 * s), b, LEAF, Kit.as("leaf 1.15", { CanCollide = false }))
end
function D.deadlet(g, at, s, a)
	local tone = a or rgb(72, 56, 66)
	Kit.limb(g, { { at * v(0, -1.5, 0), 1.7 * s }, { at * v(0.4 * s, 2.6 * s, 0.2 * s), 1.2 * s }, { at * v(-0.5 * s, 6.4 * s, 0), 0.7 * s } }, tone, M.Wood, Kit.SOFT, 9, 0.6)
	for i = 0, 3 do
		local t = i * 1.7 + rand(-0.4, 0.4)
		Kit.limb(g, {
			{ at * v(0, (3.2 + i * 0.7) * s, 0.1 * s), 0.75 * s },
			{ at * v(math.cos(t) * 2.2 * s, (4.4 + i) * s, math.sin(t) * 2.2 * s), 0.5 * s },
			{ at * v(math.cos(t + 0.3) * 3.6 * s, (7 + i * 1.1) * s, math.sin(t + 0.3) * 3.6 * s), 0.16 * s },
		}, tone, M.Wood, GHOST, 6)
	end
end
function D.shroomlet(g, at, s, a, b)
	for i = 0, 1 do
		local k, x = (1 - i * 0.45) * s, i * 3.6 * s
		rod(g, (at * CFrame.new(x, -1.5, i * 1.4 * s)).Position, (at * CFrame.new(x, 6 * k, i * 1.4 * s)).Position, 1.7 * k, rgb(236, 230, 212), nil, Kit.SOFT)
		part(g, "Round", v(8, 4.6, 8) * k, at * CFrame.new(x, 6.8 * k, i * 1.4 * s), a, nil, { CanCollide = false })
		part(g, "Round", v(7, 1.2, 7) * k, at * CFrame.new(x, 5.6 * k, i * 1.4 * s), b, M.Neon, GHOST)
	end
end
function D.lollilet(g, at, s, a, b)
	rod(g, (at * CFrame.new(0, -1.5, 0)).Position, (at * CFrame.new(0, 7 * s, 0)).Position, 0.7 * s, rgb(255, 250, 240), nil, Kit.SOFT)
	local disk = at * CFrame.new(0, 9.6 * s, 0) * Kit.FACING
	part(g, "Cylinder", v(1.2, 6.4, 6.4) * s, disk, a, nil, { CanCollide = false })
	part(g, "Cylinder", v(1.3, 4.2, 4.2) * s, disk, b, nil, GHOST)
	part(g, "Cylinder", v(1.4, 2.1, 2.1) * s, disk, a, nil, GHOST)
end
function D.foldtree(g, at, s, a, b) -- a tree folded from paper
	rod(g, (at * CFrame.new(0, -1.5, 0)).Position, (at * CFrame.new(0, 3 * s, 0)).Position, 0.8 * s, rgb(250, 244, 232), nil, Kit.SOFT)
	for i = 0, 2 do
		local base = at * CFrame.new(0, (2 + i * 2.7) * s, 0) * CFrame.Angles(0, i * 0.4, 0)
		for k = 0, 1 do
			Kit.triangle(g, base * CFrame.Angles(0, k * math.pi / 2, 0), (7 - i * 1.7) * s, 4.6 * s, 0.35 * s, if k == 0 then a else b, nil, { CanCollide = false })
		end
	end
end
function D.blocktree(g, at, s, a, b) -- square and proud of it
	part(g, "Block", v(1.5, 7, 1.5) * s, at * CFrame.new(0, 2 * s, 0), rgb(120, 88, 66), nil, Kit.SOFT)
	part(g, "Block", v(6, 4, 6) * s, at * CFrame.new(0, 7 * s, 0), a, nil, { CanCollide = false })
	part(g, "Block", v(4, 3, 4) * s, at * CFrame.new(0.4 * s, 10 * s, 0.4 * s), a:Lerp(b, 0.6), nil, { CanCollide = false })
	part(g, "Block", v(2, 2, 2) * s, at * CFrame.new(-3 * s, 9 * s, 1 * s), b, nil, { CanCollide = false })
end
function D.conelet(g, at, s, a, b) -- a toy tree
	rod(g, (at * CFrame.new(0, -1.5, 0)).Position, (at * CFrame.new(0, 3 * s, 0)).Position, 1 * s, rgb(236, 190, 120), nil, Kit.SOFT)
	for i = 0, 3 do
		local w = (7 - i * 1.7) * s
		part(g, "Cylinder", v(2.3 * s, w, w), at * CFrame.new(0, (3.4 + i * 2.2) * s, 0) * UP, if i % 2 == 0 then a else b, nil, { CanCollide = false })
	end
	part(g, "Ball", Vector3.one * 1.7 * s, at * CFrame.new(0, 12.4 * s, 0), rgb(255, 214, 80), M.Neon, GHOST)
end
function D.cloudlet(g, at, s)
	for i = 0, 3 do
		part(g, "Round", v(7 - i, 4.6, 6 - i * 0.6) * s, at * CFrame.new((i - 1.5) * 3 * s, (1 + (if i == 1 or i == 2 then 1.6 else 0)) * s, (i % 2) * 1.6 * s), rgb(255, 255, 255), nil, GHOST)
	end
end
function D.blossom(g, at, s)
	D.tree(g, at, s, rgb(255, 158, 200), rgb(255, 206, 226))
end
function D.bush(g, at, s, a)
	for i = 0, 3 do
		part(
			g,
			"Round",
			v(3.4, 2.9, 3.4) * s * (1 - i % 2 * 0.15),
			at * CFrame.new(math.cos(i * 1.7) * 1.3 * s, 0.8 * s + i % 2 * 0.5, math.sin(i * 1.7) * 1.3 * s),
			a:Lerp(if i < 2 then DEEP else rgb(255, 255, 255), 0.12),
			LEAF,
			GHOST
		)
	end
	for i = 0, 3 do
		part(
			g,
			"Round",
			Vector3.one * 0.6 * s,
			at * CFrame.new(math.cos(i * 1.6) * 2 * s, (1.6 + i % 2 * 0.7) * s, math.sin(i * 1.6) * 2 * s),
			if i % 2 == 0 then rgb(255, 120, 150) else rgb(255, 240, 150),
			nil,
			GHOST
		)
	end
end
function D.palm(g, at, s)
	local cf = at * CFrame.new(0, -1.4, 0)
	part(g, "Round", v(3.4, 1.6, 3.4) * s, cf * CFrame.new(0, 1.2, 0), rgb(150, 108, 70), M.Wood, GHOST)
	for i = 1, 6 do
		cf = cf * CFrame.Angles(0, 0, -0.075) * CFrame.new(0, 2.3 * s, 0)
		part(g, "Cylinder", v(2.6, 1.8 - i * 0.12, 1.8 - i * 0.12) * s, cf * UP, if i % 2 == 0 then rgb(186, 138, 90) else rgb(166, 118, 74), M.Wood, Kit.as("skip"))
		for k = 0, 1 do -- the scars of old leaves
			local w = (0.94 - (i + k * 0.5) * 0.06) * s
			local ring = `turn 9 0 0 {w * 0.9},{-0.66 * s};{w * 1.16},{0.5 * s};{w * 0.86},{0.66 * s}`
			part(
				g,
				"Block",
				v(1.2, 1.2, 1.2) * s,
				cf * CFrame.new(0, (k - 0.5) * 1.15 * s, 0) * CFrame.Angles(0, i + k, 0),
				if (i + k) % 2 == 0 then rgb(196, 148, 98) else rgb(174, 126, 80),
				M.SmoothPlastic,
				Kit.as(ring, GHOST)
			)
		end
	end
	for i = 0, 2 do
		part(g, "Round", Vector3.one * 1.3 * s, cf * CFrame.new(math.cos(i * 2.1) * 0.9 * s, 0.4 * s, math.sin(i * 2.1) * 0.9 * s), rgb(120, 78, 50), nil, GHOST)
	end
	for i = 1, 9 do -- fronds in three bending pieces
		local leaf = cf * CFrame.new(0, 1.1 * s, 0) * CFrame.Angles(0, i * math.pi * 2 / 9, 0)
		local tone = if i % 2 == 0 then rgb(70, 172, 86) else rgb(104, 200, 98)
		local off, low = Kit.as("skip", GHOST), rand(-0.6, 1)
		part(g, "Round", v(1.7, 0.45, 4) * s, leaf * CFrame.Angles(0.42, 0, 0) * CFrame.new(0, 0, -1.8 * s), tone, LEAF, off)
		part(g, "Round", v(1.9, 0.4, 3.8) * s, leaf * CFrame.new(0, 1.2 * s, -4.6 * s) * CFrame.Angles(-0.25, 0, 0), tone, LEAF, off)
		part(g, "Round", v(1.3, 0.35, 3.2) * s, leaf * CFrame.new(0, -0.1 * s, -6.9 * s) * CFrame.Angles(-0.95, 0, 0), tone:Lerp(rgb(220, 240, 120), 0.2), LEAF, off)
		part(
			g,
			"Block",
			Vector3.one * 0.2 * s,
			leaf,
			tone,
			LEAF,
			Kit.as(
				`frond {2.3 * s} {Kit.path({
					{ v(0, -0.4 * s, 0) },
					{ v(0, 1.3 * s, -2.4 * s) },
					{ v(0, (1.4 - low) * s, -5.2 * s) },
					{ v(0, (-0.7 - low) * s, -7.4 * s) },
					{ v(0, (-2.9 - low) * s, -8.6 * s) },
				})}`,
				GHOST
			)
		)
	end
end
function D.pine(g, at, s)
	Kit.limb(g, { { at * v(0, -1.4, 0), 1.9 * s }, { at * v(0, 9 * s, 0), 1.1 * s } }, rgb(112, 82, 64), M.Wood, nil, 10, 0.6)
	for i = 0, 4 do -- drooping skirts of needles, each with snow on it
		local w, y = (10.4 - i * 1.95) * s, (3.6 + i * 2.7) * s
		part(
			g,
			"Round",
			v(w, 4.2 * s, w),
			at * CFrame.new(0, y, 0) * CFrame.Angles(0, i, 0),
			rgb(38, 104, 96):Lerp(rgb(92, 168, 140), i * 0.2),
			LEAF,
			Kit.as(`skirt {13 - i * 2} 0.36`, { CanCollide = false })
		)
		part(g, "Round", v(w * 0.84, 2.6 * s, w * 0.84), at * CFrame.new(0.2 * s, y + 1.15 * s, 0.2 * s), rgb(246, 251, 255), M.Snow, Kit.as("skip", { CanCollide = false }))
		part(g, "Round", v(w * 0.86, 3.5 * s, w * 0.86), at * CFrame.new(0, y + 0.66 * s, 0) * CFrame.Angles(0, i, 0), rgb(246, 251, 255), M.Snow, Kit.as(`skirt {11 - i * 2} 0.3`, GHOST))
	end
	part(g, "Round", v(1.7, 3.4, 1.7) * s, at * CFrame.new(0, 17.2 * s, 0), rgb(246, 251, 255), M.Snow, Kit.as("skip", GHOST))
end
function D.mushroom(g, at, s, a)
	local cap = a:Lerp(rgb(90, 60, 130), 0.45)
	rod(g, (at * CFrame.new(0, -1, 0)).Position, (at * CFrame.new(rand(-1, 1), 7.4 * s, 0)).Position, 2 * s, rgb(236, 230, 210))
	part(g, "Round", v(3, 1.8, 3) * s, at * CFrame.new(0, 0.5 * s, 0), rgb(222, 214, 190), nil, GHOST)
	part(g, "Round", v(10, 5.4, 10) * s, at * CFrame.new(0, 8 * s, 0), cap)
	part(g, "Round", v(8.6, 1.5, 8.6) * s, at * CFrame.new(0, 6.6 * s, 0), a, M.Neon, GHOST)
	for i = 0, 5 do
		local t = i * 1.05
		part(
			g,
			"Round",
			v(1.7, 0.8, 1.7) * s,
			at * CFrame.new(math.cos(t) * 3.1 * s, 9.6 * s, math.sin(t) * 3.1 * s) * CFrame.Angles(math.sin(t) * 0.6, 0, -math.cos(t) * 0.6),
			a:Lerp(rgb(255, 255, 255), 0.4),
			M.Neon,
			GHOST
		)
	end
	for i = 0, 1 do
		part(g, "Cylinder", v(2, 0.6, 0.6) * s, at * CFrame.new((2.4 + i) * s, 0.8 * s, (i * 2 - 1) * s) * UP, rgb(236, 230, 210), nil, GHOST)
		part(g, "Round", v(2, 1.3, 2) * s, at * CFrame.new((2.4 + i) * s, 2 * s, (i * 2 - 1) * s), a, M.Neon, GHOST)
	end
end
local TIP = CFrame.Angles(-0.6155, 0, 0) * CFrame.Angles(0, 0, math.pi / 4) -- a cube standing on its corner
local function shard(g, cf, w, h, color, material)
	part(g, "Block", v(w, h, w), cf * CFrame.new(0, h / 2, 0), color, material, { Transparency = if material == M.Glass then 0.12 else 0, Form = "gem" })
	part(g, "Block", Vector3.one * w * 0.8, cf * CFrame.new(0, h, 0) * TIP, color, material, Kit.as("skip", GHOST))
end
function D.spire(g, at, s, a, b)
	for i, o in { { 0, 0, 11, 0 }, { 1.8, 0.8, 7, 0.4 }, { -1.7, -0.8, 6, -0.45 }, { 0.4, 1.9, 4, 0.2 }, { -0.6, -2, 3.4, -0.2 } } do
		shard(
			g,
			at * CFrame.new(o[1] * s, -1, o[2] * s) * CFrame.Angles(o[2] * 0.12, i, -o[4]),
			(2.4 - i * 0.2) * s,
			o[3] * s,
			if i % 2 == 1 then a else b:Lerp(rgb(255, 255, 255), 0.3),
			if i % 2 == 1 then M.Glass else M.Neon
		)
	end
	part(g, "Round", v(6.5, 1.6, 6) * s, at, b:Lerp(rgb(30, 24, 50), 0.35), M.Slate)
end
function D.pillar(g, at, s, a, b)
	local h = rand(8, 15) * s
	part(g, "Block", v(4.4, 1.2, 4.4) * s, at * CFrame.new(0, 0.6 * s, 0), b, M.Sandstone)
	part(g, "Cylinder", v(h, 2.8 * s, 2.8 * s), at * CFrame.new(0, h / 2, 0) * UP, b:Lerp(rgb(255, 240, 210), 0.3), M.Sandstone)
	part(g, "Block", v(4, 1.2, 4) * s, at * CFrame.new(0, h, 0), b, M.Sandstone)
	part(g, "Ball", Vector3.one * 2 * s, at * CFrame.new(0, h + 1.9 * s, 0), a, M.Neon, GHOST)
end
function D.cactus(g, at, s)
	local green = rgb(96, 150, 84)
	part(g, "Cylinder", v(8, 2, 2) * s, at * CFrame.new(0, 4 * s, 0) * UP, green)
	for _, side in { -1, 1 } do
		part(g, "Cylinder", v(2.4, 1.2, 1.2) * s, at * CFrame.new(side * 1.7 * s, (4 + side * 0.6) * s, 0), green)
		part(g, "Cylinder", v(3, 1.2, 1.2) * s, at * CFrame.new(side * 2.6 * s, (5.2 + side * 0.6) * s, 0) * UP, green)
	end
	part(g, "Ball", Vector3.one * 1.3 * s, at * CFrame.new(0, 8.3 * s, 0), rgb(255, 120, 160))
end
function D.lava(g, at, s, a) -- basalt columns around a pool of lava
	for k = 0, 6 do
		local t, r = k * 1.05, if k == 6 then 0 else 2.1
		local h = (if k == 6 then rand(9, 13) else rand(3, 9)) * s
		part(g, "Cylinder", v(h, 2.5 * s, 2.5 * s), at * CFrame.new(math.cos(t) * r * s, h / 2 - 1, math.sin(t) * r * s) * UP, rgb(74, 62, 70):Lerp(rgb(40, 32, 40), rand(0, 1)), M.Basalt)
		if k % 3 == 0 then
			part(g, "Cylinder", v(0.3, 2 * s, 2 * s), at * CFrame.new(math.cos(t) * r * s, h - 0.95, math.sin(t) * r * s) * UP, a, M.Neon, GHOST)
		end
	end
end
function D.star(g, at, s, a, b)
	part(g, "Cylinder", v(9, 1.4, 1.4) * s, at * CFrame.new(0, 4.5 * s, 0) * UP, b, M.Marble)
	for i = 0, 1 do
		part(g, "Block", Vector3.one * 2.8 * s, at * CFrame.new(0, 11 * s, 0) * CFrame.Angles(0.78 * i, 0.78 * i, 0.6), a, M.Neon, GHOST)
	end
	for i = 0, 9 do
		local t = i / 10 * math.pi * 2
		part(g, "Block", v(1.9, 0.3, 0.3) * s, at * CFrame.new(math.cos(t) * 2.9 * s, 11 * s, math.sin(t) * 2.9 * s) * CFrame.Angles(0, math.pi / 2 - t, 0), b, M.Metal, GHOST)
	end
end
function D.coral(g, at, s, a)
	for i = 0, 4 do
		local turn = at * CFrame.Angles(0, i * 1.3, 0) * CFrame.Angles(0, 0, 0.18 + i * 0.08)
		part(g, "Cylinder", v(4 + i, 1.1, 1.1) * s, turn * CFrame.new(0, (2 + i / 2) * s, 0) * UP, if i % 2 == 0 then a else rgb(255, 180, 110))
		part(g, "Ball", Vector3.one * 1.7 * s, turn * CFrame.new(0, (4 + i) * s, 0), if i % 2 == 0 then a else rgb(255, 180, 110))
	end
end
function D.rock(g, at, s, _, _, rock)
	local pale = rock:Lerp(rgb(255, 255, 255), 0.14)
	part(g, "Round", v(6, 4.6, 5) * s, at * CFrame.new(0, 0.8 * s, 0) * CFrame.Angles(0.3, 0.5, 0.2), pale, M.Slate)
	part(g, "Block", v(3.4, 3.6, 3) * s, at * CFrame.new(-1.6 * s, 0.8 * s, 1.4 * s) * CFrame.Angles(0.4, 0.8, 0.5), rock:Lerp(rgb(255, 255, 255), 0.04), M.Slate)
	part(g, "Round", v(3.4, 2.8, 3.2) * s, at * CFrame.new(3.2 * s, 0.4 * s, 0.9 * s) * CFrame.Angles(0.1, 1.2, 0.4), rock:Lerp(rgb(255, 255, 255), 0.24), M.Slate)
	part(g, "Round", v(4.2, 0.9, 3.6) * s, at * CFrame.new(-0.1 * s, 2.9 * s, 0) * CFrame.Angles(0.2, 0, 0.12), rgb(120, 176, 96), LEAF, GHOST)
end
function D.tuft(g, at, s, a)
	part(g, "Block", v(1.5, 2.2, 1.5) * s, at * CFrame.new(0, 0.9 * s, 0), a, LEAF, Kit.as("blades 9", { Transparency = 1, CanCollide = false, CanTouch = false, CastShadow = false }))
	for i = 0, 2 do
		part(
			g,
			"Round",
			v(0.5, 2, 0.6) * s,
			at * CFrame.new(math.cos(i * 2.1) * 0.4, 0.6 * s, math.sin(i * 2.1) * 0.4) * CFrame.Angles(math.sin(i * 2.1) * 0.45, 0, -math.cos(i * 2.1) * 0.45),
			a,
			LEAF,
			Kit.as("skip", GHOST)
		)
	end
end
function D.flower(g, at, s, a)
	part(g, "Block", v(0.15, 1.6, 0.15) * s, at * CFrame.new(0, 0.7 * s, 0), rgb(84, 170, 84), nil, Kit.as("skip", GHOST))
	for i = 0, 1 do -- four petals
		part(g, "Round", v(0.6, 0.24, 1.6) * s, at * CFrame.new(0, (1.55 + i * 0.03) * s, 0) * CFrame.Angles(0, i * math.pi / 2, 0), a, nil, Kit.as("skip", GHOST))
	end
	part(g, "Ball", v(0.46, 0.46, 0.46) * s, at * CFrame.new(0, 1.62 * s, 0), rgb(255, 214, 80), nil, Kit.as("skip", GHOST))
	for i = 0, 2 do -- the sculpted ones stand in small groups
		local t, k = i * 2.1 + rand(-0.4, 0.4), if i == 0 then 1 else rand(0.6, 0.85)
		local spot = if i == 0 then at else at * CFrame.new(math.cos(t) * 1.1 * s, 0, math.sin(t) * 1.1 * s)
		part(
			g,
			"Block",
			v(1.9, 2, 1.9) * s * k,
			spot * CFrame.new(0, 0.9 * s * k, 0) * CFrame.Angles(rand(-0.16, 0.16), t, rand(-0.16, 0.16)),
			a,
			nil,
			Kit.as(`flower {5 + i % 2} ffd650`, { Transparency = 1, CanCollide = false, CanTouch = false, CastShadow = false })
		)
	end
end
function D.lily(g, at, s)
	part(g, "Round", v(3, 0.2, 2.8) * s, at, rgb(86, 184, 96), nil, GHOST)
	for i = 0, 4 do
		part(g, "Round", v(0.4, 0.3, 1) * s, at * CFrame.new(0, 0.3 * s, 0) * CFrame.Angles(0, i * 1.257, 0) * CFrame.Angles(0.5, 0, 0) * CFrame.new(0, 0, -0.45 * s), rgb(255, 176, 210), nil, GHOST)
	end
end
-- Sugar Summit
local PINK, CREAM, CHERRY = rgb(255, 150, 196), rgb(255, 250, 240), rgb(236, 60, 96)
local SWEETS = { rgb(255, 120, 170), rgb(120, 210, 255), rgb(255, 214, 90), rgb(150, 226, 140), rgb(190, 150, 255) }
function D.lollipop(g, at, s)
	local tone = SWEETS[math.floor(rand(1, 5.99))]
	rod(g, (at * CFrame.new(0, -1, 0)).Position, (at * CFrame.new(0, 8 * s, 0)).Position, 0.8 * s, CREAM)
	local disk = at * CFrame.new(0, 11 * s, 0) * CFrame.Angles(0, math.pi / 2, 0)
	part(g, "Cylinder", v(1.5, 7.6, 7.6) * s, disk, tone)
	for i = 0, 8 do -- a swirl on both faces
		local t, r = i * 0.75, (0.3 + i * 0.34) * s
		part(g, "Ball", Vector3.one * (0.9 + i * 0.07) * s, disk * CFrame.new(0, math.cos(t) * r, math.sin(t) * r) * CFrame.new(0.55 * s, 0, 0), CREAM, nil, GHOST)
		part(g, "Ball", Vector3.one * (0.9 + i * 0.07) * s, disk * CFrame.new(-0.55 * s, math.cos(t) * r, math.sin(t) * r), CREAM, nil, GHOST)
	end
	part(g, "Round", v(2.6, 1, 0.7) * s, at * CFrame.new(0, 7.2 * s, 0) * CFrame.Angles(0, 0, 0.3), CHERRY, nil, GHOST)
end
function D.cane(g, at, s)
	local last = at * v(0, -1, 0)
	for i = 1, 12 do
		local next
		if i <= 6 then
			next = at * v(0, i * 1.6 * s, 0)
		else
			local t = (i - 6) / 6 * math.pi * 1.1
			next = at * v((1 - math.cos(t)) * 2 * s, (9.6 + math.sin(t) * 2.2) * s, 0)
		end
		rod(g, last, next, 1.3 * s, if i % 2 == 0 then CREAM else CHERRY, nil, { CanCollide = i < 7 })
		last = next
	end
end
function D.gumdrop(g, at, s)
	for i = 0, 2 do
		local size, tone = (1 - i * 0.22) * s, SWEETS[math.floor(rand(1, 5.99))]
		local spot = at * CFrame.new(math.cos(i * 2.2) * 2.4 * s, 0, math.sin(i * 2.2) * 2.4 * s)
		part(g, "Round", v(4.4, 5, 4.4) * size, spot * CFrame.new(0, 1.2 * size, 0), tone, M.Glass, { Transparency = 0.08 })
		for k = 0, 4 do
			part(
				g,
				"Block",
				Vector3.one * 0.3 * size,
				spot * CFrame.new(math.cos(k * 1.3) * 1.7 * size, (2 + k % 3 * 0.5) * size, math.sin(k * 1.3) * 1.7 * size) * CFrame.Angles(k, k, 0),
				CREAM,
				nil,
				GHOST
			)
		end
	end
end
function D.cupcake(g, at, s)
	for i = 0, 9 do
		local t = i / 10 * math.pi * 2
		part(
			g,
			"Block",
			v(2.1, 4.4, 1.2) * s,
			at * CFrame.new(math.cos(t) * 2.5 * s, 1.8 * s, math.sin(t) * 2.5 * s) * CFrame.Angles(0, math.pi / 2 - t, 0) * CFrame.Angles(0.16, 0, 0),
			if i % 2 == 0 then rgb(150, 94, 70) else rgb(180, 118, 88)
		)
	end
	for i = 0, 3 do
		local w = (8 - i * 2) * s
		part(g, "Round", v(w, 2.6 * s, w), at * CFrame.new(0, (4.6 + i * 1.6) * s, 0), if i % 2 == 0 then PINK else rgb(255, 206, 226))
	end
	part(g, "Ball", Vector3.one * 1.8 * s, at * CFrame.new(0, 11.4 * s, 0), CHERRY, nil, GHOST)
end
function D.candytree(g, at, s)
	D.tree(g, at, s, SWEETS[1], rgb(255, 214, 234))
end
-- Storm Spire
local CLOUD, STEEL, BOLT = rgb(232, 240, 252), rgb(84, 98, 132), rgb(255, 226, 80)
local function cloud(g, cf, s, tone)
	for i = 0, 4 do
		part(
			g,
			"Round",
			v(4.4 - i % 2, 2.8, 3.8) * s,
			cf * CFrame.new((i - 2) * 1.8 * s, (if i == 2 then 0.8 else i % 2 * 0.3) * s, (i % 2 - 0.5) * 1.6 * s),
			tone:Lerp(rgb(255, 255, 255), i % 3 * 0.12),
			nil,
			GHOST
		)
	end
end
local function bolt(g, cf, s)
	part(g, "Block", v(0.7, 3, 0.4) * s, cf * CFrame.new(0.3 * s, 1.9 * s, 0) * CFrame.Angles(0, 0, -0.4), BOLT, M.Neon, GHOST)
	part(g, "Block", v(2.2, 0.6, 0.4) * s, cf * CFrame.new(0, 0.6 * s, 0) * CFrame.Angles(0, 0, 0.3), BOLT, M.Neon, GHOST)
	part(g, "Block", v(0.6, 3, 0.4) * s, cf * CFrame.new(-0.3 * s, -0.8 * s, 0) * CFrame.Angles(0, 0, -0.4), BOLT, M.Neon, GHOST)
end
function D.stormrock(g, at, s) -- jagged rock with a small storm of its own
	for i, o in { { 0, 0, 13 }, { 2.4, 1, 8 }, { -2.2, -1, 9.5 }, { 0.6, -2.4, 6 } } do
		part(
			g,
			"Block",
			v(3.4 - i * 0.3, o[3], 3.2 - i * 0.3) * s,
			at * CFrame.new(o[1] * s, o[3] * 0.4 * s, o[2] * s) * CFrame.Angles(o[2] * 0.06, i, -o[1] * 0.06),
			STEEL:Lerp(rgb(140, 156, 196), i * 0.14),
			M.Slate
		)
	end
	cloud(g, at * CFrame.new(0, 15 * s, 0), 1.1 * s, rgb(150, 166, 200))
	bolt(g, at * CFrame.new(2.8 * s, 11 * s, -1), s)
end
function D.cloudpuff(g, at, s)
	cloud(g, at * CFrame.new(0, 1 * s, 0), 1.3 * s, CLOUD)
end
function D.turbine(g, at, s)
	rod(g, (at * CFrame.new(0, -1, 0)).Position, (at * CFrame.new(0, 16 * s, 0)).Position, 1.2 * s, rgb(238, 242, 250), M.Metal)
	local hub = at * CFrame.new(0, 16 * s, -1.2 * s)
	part(g, "Round", v(1.8, 1.8, 3) * s, hub * CFrame.new(0, 0, 0.6 * s), rgb(238, 242, 250), M.Metal, GHOST)
	for i = 0, 2 do
		part(g, "Round", v(1.1, 8, 0.35) * s, hub * CFrame.Angles(0, 0, i * 2.094 + 0.4) * CFrame.new(0, 4 * s, 0), rgb(255, 255, 255), nil, GHOST)
		part(g, "Round", v(0.8, 1.6, 0.4) * s, hub * CFrame.Angles(0, 0, i * 2.094 + 0.4) * CFrame.new(0, 7 * s, 0), rgb(255, 120, 90), nil, GHOST)
	end
end
function D.lightningrod(g, at, s)
	rod(g, (at * CFrame.new(0, -1, 0)).Position, (at * CFrame.new(0, 14 * s, 0)).Position, 0.9 * s, STEEL, M.Metal)
	for i = 0, 3 do
		part(
			g,
			"Cylinder",
			v(0.5, 3.6 - i * 0.7, 3.6 - i * 0.7) * s,
			at * CFrame.new(0, (5 + i * 2.4) * s, 0) * UP,
			if i % 2 == 0 then rgb(216, 150, 90) else BOLT,
			if i % 2 == 0 then M.Metal else M.Neon,
			GHOST
		)
	end
	part(g, "Ball", Vector3.one * 2.2 * s, at * CFrame.new(0, 14.8 * s, 0), rgb(150, 236, 255), M.Neon, GHOST)
	part(g, "Block", v(4, 1.6, 4) * s, at * CFrame.new(0, 0.3 * s, 0), STEEL, M.DiamondPlate)
end
-- Haunted Hollow
local DEAD, STONEY, GLOW = rgb(66, 50, 60), rgb(136, 134, 156), rgb(255, 200, 70)
function D.deadtree(g, at, s)
	local top = (at * CFrame.new(0.8 * s, 9 * s, 0)).Position
	rod(g, (at * CFrame.new(0, -1, 0)).Position, (at * CFrame.new(-0.6 * s, 5 * s, 0)).Position, 1.9 * s, DEAD, M.Wood)
	rod(g, (at * CFrame.new(-0.6 * s, 5 * s, 0)).Position, top, 1.4 * s, DEAD, M.Wood)
	for i = 0, 4 do
		local t = i * 1.257
		local from = (at * CFrame.new(0, (5 + i * 0.9) * s, 0)).Position
		local elbow = (at * CFrame.new(math.cos(t) * 3.4 * s, (7.4 + i * 0.9) * s, math.sin(t) * 3.4 * s)).Position
		rod(g, from, elbow, 0.75 * s, DEAD, M.Wood, GHOST)
		rod(g, elbow, (at * CFrame.new(math.cos(t + 0.5) * 5 * s, (10 + i * 0.9) * s, math.sin(t + 0.5) * 5 * s)).Position, 0.4 * s, DEAD, M.Wood, GHOST)
		rod(g, elbow, (at * CFrame.new(math.cos(t - 0.6) * 5.2 * s, (8 + i * 0.9) * s, math.sin(t - 0.6) * 5.2 * s)).Position, 0.35 * s, DEAD, M.Wood, GHOST)
	end
	local lamp = at * CFrame.new(3.6 * s, 5.8 * s, 0)
	part(g, "Block", v(0.1, 2.2, 0.1) * s, lamp * CFrame.new(0, 1.6 * s, 0), DEAD, nil, GHOST)
	part(g, "Round", v(1.7, 1.9, 1.7) * s, lamp, GLOW, M.Neon, GHOST)
end
function D.grave(g, at, s)
	for i = 0, 2 do
		local cf = at * CFrame.new((i - 1) * 3.6 * s, 0, i % 2 * 1.4 * s) * CFrame.Angles(0.08 * (i - 1), 0.2 * (i - 1), 0.1 * (1 - i))
		if i == 1 then
			part(g, "Block", v(0.9, 5, 0.8) * s, cf * CFrame.new(0, 2 * s, 0), STONEY, M.Slate)
			part(g, "Block", v(3, 0.9, 0.8) * s, cf * CFrame.new(0, 3.2 * s, 0), STONEY, M.Slate)
		else
			part(g, "Block", v(2.6, 2.8, 0.8) * s, cf * CFrame.new(0, 1 * s, 0), STONEY, M.Slate)
			part(g, "Cylinder", v(0.8, 2.6, 2.6) * s, cf * CFrame.new(0, 2.4 * s, 0) * CFrame.Angles(0, math.pi / 2, 0), STONEY, M.Slate)
			part(g, "Block", v(1.4, 0.24, 0.1) * s, cf * CFrame.new(0, 2.3 * s, -0.42 * s), rgb(70, 66, 90), nil, GHOST)
		end
		part(g, "Round", v(2.8, 0.8, 3.6) * s, cf * CFrame.new(0, 0, -2 * s), rgb(84, 66, 76), M.Ground, GHOST)
	end
end
function D.pumpkin(g, at, s)
	for k = 0, 1 do
		local w = (if k == 0 then 1 else 0.55) * s
		local cf = at * CFrame.new(k * 4.4 * s, 1.5 * w, k * 1.2 * s) * CFrame.Angles(0, -k * 0.5, 0)
		for i = 0, 5 do
			local t = i * 1.047
			part(
				g,
				"Round",
				v(3, 4.4, 3) * w,
				cf * CFrame.new(math.cos(t) * 1.3 * w, 0, math.sin(t) * 1.3 * w),
				if i % 2 == 0 then rgb(255, 138, 44) else rgb(230, 112, 34),
				nil,
				{ CanCollide = i % 2 == 0 }
			)
		end
		for _, side in { -1, 1 } do
			part(g, "Block", v(0.9, 0.9, 0.5) * w, cf * CFrame.new(side * 0.9 * w, 0.6 * w, -2.55 * w) * CFrame.Angles(0, 0, 0.785), GLOW, M.Neon, GHOST)
		end
		part(g, "Block", v(2.4, 0.5, 0.5) * w, cf * CFrame.new(0, -0.7 * w, -2.65 * w), GLOW, M.Neon, GHOST)
		part(g, "Block", v(0.6, 1.4, 0.6) * w, cf * CFrame.new(0, 2.6 * w, 0) * CFrame.Angles(0, 0, 0.25), rgb(90, 130, 60), nil, GHOST)
	end
end
function D.lantern(g, at, s)
	rod(g, (at * CFrame.new(0, -1, 0)).Position, (at * CFrame.new(0, 9 * s, 0)).Position, 0.7 * s, rgb(40, 34, 54), M.Metal)
	rod(g, (at * CFrame.new(0, 9 * s, 0)).Position, (at * CFrame.new(2.6 * s, 9.6 * s, 0)).Position, 0.5 * s, rgb(40, 34, 54), M.Metal, GHOST)
	part(g, "Block", v(1.7, 2.2, 1.7) * s, at * CFrame.new(2.6 * s, 7.6 * s, 0), rgb(150, 255, 150), M.Neon, GHOST)
	part(g, "Block", v(2.2, 0.4, 2.2) * s, at * CFrame.new(2.6 * s, 8.9 * s, 0), rgb(40, 34, 54), M.Metal, GHOST)
	for i = -2, 2 do -- a bit of crooked fence
		part(g, "Block", v(0.4, 3.4 + i % 2 * 0.6, 0.4) * s, at * CFrame.new(i * 1.7 * s, 1.2 * s, 2 * s) * CFrame.Angles(0, 0, i * 0.05), rgb(46, 38, 60), M.Metal, GHOST)
	end
	part(g, "Block", v(8, 0.35, 0.3) * s, at * CFrame.new(0, 2 * s, 2 * s), rgb(46, 38, 60), M.Metal, GHOST)
end
-- Neon City
local NEONS = { rgb(0, 236, 255), rgb(255, 62, 164), rgb(170, 110, 255), rgb(120, 255, 150) }
function D.tower(g, at, s)
	local h, w, tone = rand(16, 30) * s, rand(6, 8.4) * s, NEONS[math.floor(rand(1, 4.99))]
	local dark = rgb(38, 34, 66):Lerp(rgb(70, 60, 110), rand(0, 1))
	part(g, "Block", v(w, h, w), at * CFrame.new(0, h / 2 - 1.5, 0), dark, M.Metal)
	part(g, "Block", v(w * 0.7, h * 0.22, w * 0.7), at * CFrame.new(0, h * 1.08 - 1.5, 0), dark, M.Metal, { CanCollide = false })
	local rows = math.floor(h / 4)
	for i = 1, rows do -- bands of lit windows wrap all four sides
		part(
			g,
			"Block",
			v(w * (if i % 3 == 0 then 1.03 else 0.72), if i % 3 == 0 then 0.35 else 1.3, w * 1.02),
			at * CFrame.new(0, i * 4 - 2.4, 0),
			if i % 3 == 0 then tone else rgb(255, 226, 150),
			M.Neon,
			GHOST
		)
		if i % 3 ~= 0 then
			part(g, "Block", v(w * 1.02, 1.3, w * 0.72), at * CFrame.new(0, i * 4 - 2.4, 0), rgb(150, 220, 255), M.Neon, GHOST)
		end
	end
	rod(g, (at * CFrame.new(0, h * 1.18 - 1.5, 0)).Position, (at * CFrame.new(0, h * 1.18 + 3, 0)).Position, 0.4, rgb(120, 116, 160), M.Metal, GHOST)
	part(g, "Ball", Vector3.one * 1.1, at * CFrame.new(0, h * 1.18 + 3.4, 0), rgb(255, 70, 90), M.Neon, GHOST)
end
function D.neonpalm(g, at, s)
	local tone = NEONS[math.floor(rand(1, 4.99))]
	for i = 0, 4 do
		part(
			g,
			"Cylinder",
			v(2.3, 0.9, 0.9) * s,
			at * CFrame.new(i * i * 0.08 * s, (i * 2.1 + 0.4) * s, 0) * CFrame.Angles(0, 0, -i * 0.07) * UP,
			if i % 2 == 0 then rgb(255, 62, 164) else rgb(120, 60, 200),
			M.Neon
		)
	end
	for i = 0, 6 do
		local leaf = at * CFrame.new(1.5 * s, 10 * s, 0) * CFrame.Angles(0, i * 0.8976, 0)
		part(g, "Round", v(0.8, 0.3, 4) * s, leaf * CFrame.Angles(0.35, 0, 0) * CFrame.new(0, 0, -1.8 * s), tone, M.Neon, GHOST)
		part(g, "Round", v(0.65, 0.3, 3.2) * s, leaf * CFrame.new(0, 0.6 * s, -4.4 * s) * CFrame.Angles(-0.6, 0, 0), tone:Lerp(rgb(255, 255, 255), 0.25), M.Neon, GHOST)
	end
end
function D.sign(g, at, s)
	local tone = NEONS[math.floor(rand(1, 4.99))]
	for _, side in { -1, 1 } do
		rod(g, (at * CFrame.new(side * 2.6 * s, -1, 0)).Position, (at * CFrame.new(side * 2.6 * s, 7 * s, 0)).Position, 0.5 * s, rgb(90, 86, 130), M.Metal)
	end
	part(g, "Block", v(8.4, 5, 0.7) * s, at * CFrame.new(0, 8.6 * s, 0), rgb(24, 20, 48), M.Metal)
	for _, y in { 6.2, 11 } do
		part(g, "Block", v(8.6, 0.35, 0.9) * s, at * CFrame.new(0, y * s, 0), tone, M.Neon, GHOST)
	end
	for _, x in { -4.2, 4.2 } do
		part(g, "Block", v(0.35, 5, 0.9) * s, at * CFrame.new(x * s, 8.6 * s, 0), tone, M.Neon, GHOST)
	end
	for i = 0, 2 do -- arrows, readable from both sides
		part(g, "Block", v(0.5, 2, 0.95) * s, at * CFrame.new((i - 1) * 2 * s, 9.2 * s, 0) * CFrame.Angles(0, 0, 0.785), NEONS[i + 1], M.Neon, GHOST)
		part(g, "Block", v(0.5, 2, 0.95) * s, at * CFrame.new((i - 1) * 2 * s, 8 * s, 0) * CFrame.Angles(0, 0, -0.785), NEONS[i + 1], M.Neon, GHOST)
	end
end
function D.hologram(g, at, s)
	local tone = NEONS[math.floor(rand(1, 4.99))]
	part(g, "Cylinder", v(1.4, 4.4, 4.4) * s, at * CFrame.new(0, 0.3 * s, 0) * UP, rgb(50, 46, 84), M.DiamondPlate)
	part(g, "Cylinder", v(0.3, 3.4, 3.4) * s, at * CFrame.new(0, 1.1 * s, 0) * UP, tone, M.Neon, GHOST)
	for i = 0, 1 do
		part(
			g,
			"Block",
			Vector3.one * 2.6 * s,
			at * CFrame.new(0, 5 * s, 0) * CFrame.Angles(0.78 * i + 0.4, 0.6 * i, 0.6),
			tone,
			M.Neon,
			{ CanCollide = false, CanTouch = false, CastShadow = false, Transparency = 0.35 }
		)
	end
end
-- Dreamtide and The Beyond ----------------------------------------------------
-- q(g, at, s) makes shape makers that work in the decoration's own space, already scaled:
-- box / o (ellipsoid) / cyl (upright cylinder) / wheel (cylinder facing the viewer), each (x, y, z, sx, sy, sz, color, material, rotation)
local function deg(x, y, z)
	return CFrame.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0))
end
local FACING = Kit.FACING
local SKIP = Kit.SKIP
local function q(g, at, s)
	local function maker(shape, pre, swap)
		return function(x, y, z, sx, sy, sz, color, material, rotation, props)
			local size = if swap then v(sy, sx, sz) elseif pre == FACING then v(sz, sy, sx) else v(sx, sy, sz)
			local soft = shape == "Round" or material == M.Neon or math.max(sx, sy, sz) < 2.4
			return part(g, shape, size * s, at * CFrame.new(x * s, y * s, z * s) * (rotation or CFrame.identity) * pre, color, material, props or (if soft then GHOST else nil))
		end
	end
	return { box = maker("Block", CFrame.identity), o = maker("Round", CFrame.identity), cyl = maker("Cylinder", UP, true), wheel = maker("Cylinder", FACING), wedge = maker("Wedge", CFrame.identity) }
end
local WHITE, BLACK, GOLD, BROWN = rgb(250, 250, 252), rgb(34, 30, 46), rgb(255, 204, 72), rgb(128, 86, 58)
local STEEL, RED, LEAFY = rgb(150, 158, 178), rgb(232, 70, 74), rgb(92, 182, 92)
local TOY = { rgb(255, 92, 92), rgb(76, 160, 255), rgb(255, 208, 70), rgb(96, 210, 112), rgb(190, 120, 255) }
local function toy()
	return TOY[math.floor(rand(1, 5.99))]
end
local function grove(bark, tone, tip, wide) -- the same full crown in every season
	return function(g, at, s)
		crown(g, trunk(g, at, s, 7.2, 1.7, bark), s, tone, tip, wide)
	end
end
D.sakura = grove(rgb(112, 76, 70), rgb(255, 160, 196), rgb(255, 208, 226))
D.jungle = grove(rgb(120, 86, 56), rgb(52, 142, 66), rgb(108, 190, 78))
D.olive = grove(rgb(150, 126, 98), rgb(130, 158, 96), rgb(176, 196, 126))
D.maple = grove(rgb(126, 84, 58), rgb(244, 138, 50), rgb(255, 190, 80))
D.paperTree = grove(WHITE, rgb(255, 160, 150), rgb(255, 212, 150))
function D.torii(g, at, s)
	local k = q(g, at, s)
	for side = -1, 1, 2 do
		k.cyl(side * 3, 4, 0, 1, 9, 1, RED, nil, deg(0, 0, side * 3))
	end
	k.box(0, 8.6, 0, 9.6, 1, 1.4, RED)
	k.box(0, 9.4, 0, 10.8, 0.6, 1.8, BLACK)
	k.box(0, 6.6, 0, 7.4, 0.7, 0.9, RED)
end
function D.bamboo(g, at, s)
	local k = q(g, at, s)
	for i = 0, 3 do
		local x, z = math.cos(i * 1.7) * 1.2, math.sin(i * 1.7) * 1.2
		k.cyl(x, 5 + i * 0.6, z, 0.7, 11 + i, 0.7, if i % 2 == 0 then rgb(126, 190, 88) else rgb(150, 206, 104), nil, deg(i * 3 - 4, 0, 4 - i * 3))
		k.o(x * 1.8, 10 + i * 0.5, z * 1.8, 3.4, 0.5, 1.2, LEAFY, LEAF, deg(0, i * 80, -18))
	end
end
function D.stoneLantern(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 0.4, 0, 3, 1, 3, STEEL, M.Slate)
	k.cyl(0, 2, 0, 1.1, 3, 1.1, STEEL, M.Slate)
	k.box(0, 4, 0, 1.9, 1.5, 1.9, rgb(255, 226, 150), M.Neon)
	k.box(0, 5.1, 0, 3.4, 0.7, 3.4, STEEL, M.Slate)
	k.o(0, 5.7, 0, 1, 1, 1, STEEL, M.Slate)
end
function D.fern(g, at, s)
	local k = q(g, at, s)
	for i = 0, 6 do
		k.o(math.sin(i * 0.9) * 2, 1.8, math.cos(i * 0.9) * 2, 1.2, 0.4, 5, if i % 2 == 0 then rgb(72, 160, 72) else rgb(104, 190, 84), LEAF, deg(0, math.deg(i * 0.9), 0) * deg(-32, 0, 0))
	end
end
function D.bones(g, at, s) -- ribs of something big
	local k = q(g, at, s)
	local bone = rgb(244, 234, 210)
	for i = 0, 3 do
		for side = -1, 1, 2 do
			k.o(side * 1.9, 2.4 - i * 0.2, i * 2.2 - 3, 0.7, 5.4 - i * 0.5, 0.7, bone, nil, deg(0, 0, side * -24))
		end
	end
	k.o(0, 4.6, 0.2, 0.9, 0.9, 8.8, bone)
	k.o(0, 1.6, -5.4, 3, 2.6, 3.8, bone)
	k.o(1, 2, -6.6, 0.9, 0.9, 0.9, BLACK)
	k.o(-1, 2, -6.6, 0.9, 0.9, 0.9, BLACK)
end
function D.wreck(g, at, s) -- the front half of a ship
	local k = q(g, at, s)
	k.box(0, 1.6, 0, 5, 3.4, 8, BROWN, M.WoodPlanks, deg(-10, 0, 8), SKIP)
	k.wedge(0, 2.4, -5.6, 5, 3.4, 4, rgb(146, 100, 66), M.WoodPlanks, deg(-10, 180, -8), SKIP)
	k.cyl(0, 7, 1, 0.8, 11, 0.8, rgb(150, 110, 76), M.Wood, deg(-8, 0, 6), SKIP)
	k.box(-0.6, 8.6, 0.6, 5.4, 4.6, 0.25, BLACK, M.Fabric, deg(-8, 0, 6), SKIP)
	k.o(-0.6, 8.8, 0.36, 1.7, 1.7, 0.3, WHITE, nil, nil, SKIP)
	Ships.wreck(g, at, s)
end
function D.barrels(g, at, s)
	local k = q(g, at, s)
	for i, spot in { { 0, 1.4, 0 }, { 2.7, 1.4, 0.5 }, { 1.3, 4, 0.2 } } do
		k.cyl(spot[1], spot[2], spot[3], 2.3, 2.8, 2.3, if i == 2 then rgb(150, 104, 66) else BROWN, M.WoodPlanks)
		k.cyl(spot[1], spot[2], spot[3], 2.5, 0.4, 2.5, STEEL, M.Metal)
	end
end
function D.hoard(g, at, s) -- an open chest on a heap of gold
	local k = q(g, at, s)
	k.o(0, 0.2, 0, 6.4, 2.2, 5.6, GOLD, M.Metal)
	k.box(0, 2, 0.3, 3.2, 1.8, 2.2, BROWN, M.WoodPlanks)
	k.box(0, 3.5, 1.4, 3.2, 0.9, 2.2, rgb(150, 100, 60), M.WoodPlanks, deg(-60, 0, 0))
	k.o(0, 2.9, 0.2, 2.6, 1, 1.7, GOLD, M.Neon)
	k.box(1.9, 1.5, -1.6, 0.9, 0.9, 0.9, rgb(255, 90, 120), M.Neon, deg(45, 0, 45))
	k.box(-2, 1.3, -1.3, 0.8, 0.8, 0.8, rgb(90, 200, 255), M.Neon, deg(45, 0, 45))
end
function D.blocks(g, at, s)
	local k = q(g, at, s)
	local y = 1.7
	for i = 0, 3 do
		local size = 3.6 - i * 0.5
		k.box(rand(-0.3, 0.3), y, rand(-0.3, 0.3), size, size, size, TOY[i % 5 + 1], nil, deg(0, i * 21, 0))
		y += size - 0.25
	end
end
function D.crayon(g, at, s)
	local k = q(g, at, s)
	local tone = toy()
	k.cyl(0, 4, 0, 2.2, 9, 2.2, tone)
	k.cyl(0, 4, 0, 2.35, 5, 2.35, tone:Lerp(WHITE, 0.6))
	k.cyl(0, 9, 0, 1.4, 1.4, 1.4, tone)
	k.o(0, 9.8, 0, 1.3, 2, 1.3, tone)
end
function D.top(g, at, s) -- a spinning top
	local k = q(g, at * CFrame.Angles(0.2, 0, 0.15), s)
	local tone = toy()
	k.o(0, 2.2, 0, 4.8, 3, 4.8, tone)
	k.cyl(0, 2.4, 0, 5, 0.7, 5, WHITE)
	k.o(0, 0.6, 0, 1.6, 2.6, 1.6, GOLD, M.Metal)
	k.cyl(0, 4.4, 0, 0.7, 2, 0.7, GOLD, M.Metal)
	k.o(0, 5.5, 0, 1.2, 1.2, 1.2, tone)
end
function D.drum(g, at, s)
	local k = q(g, at, s)
	local tone = toy()
	k.cyl(0, 1.7, 0, 5, 3.2, 5, tone)
	k.cyl(0, 3.3, 0, 5.3, 0.5, 5.3, GOLD, M.Metal)
	k.cyl(0, 0.3, 0, 5.3, 0.5, 5.3, GOLD, M.Metal)
	k.cyl(0, 3.6, 0, 4.8, 0.2, 4.8, WHITE)
	k.cyl(0.6, 4, 0, 0.4, 5, 0.4, BROWN, M.Wood, deg(70, 20, 0))
	k.o(1.4, 4.9, 2.2, 0.9, 0.9, 0.9, WHITE)
end
local function gear(k, x, y, z, r, tone)
	k.wheel(x, y, z, r * 2, r * 2, 1, tone, M.Metal)
	k.wheel(x, y, z, r * 0.8, r * 0.8, 1.2, rgb(90, 66, 48), M.Metal)
	for i = 0, 7 do
		local t = i / 8 * math.pi * 2
		k.box(x + math.cos(t) * r, y + math.sin(t) * r, z, 1, 1, 0.9, tone, M.Metal, CFrame.Angles(0, 0, t))
	end
end
function D.gears(g, at, s)
	local k = q(g, at, s)
	gear(k, 0, 3, 0, 3, rgb(214, 160, 72))
	gear(k, 3.9, 5.6, 0.2, 1.7, rgb(188, 112, 62))
end
function D.clockTower(g, at, s)
	local k = q(g, at, s)
	k.box(0, 5.6, 0, 4, 12, 4, rgb(150, 104, 70), M.Brick)
	k.box(0, 11.8, 0, 4.8, 0.7, 4.8, GOLD, M.Metal)
	for _, z in { -2.1, 2.1 } do
		k.wheel(0, 9, z, 3.1, 3.1, 0.3, rgb(255, 246, 214), M.Neon)
		k.box(0, 9.5, z * 1.08, 0.24, 1.2, 0.2, BLACK)
		k.box(0.4, 9, z * 1.08, 0.9, 0.24, 0.2, BLACK)
	end
	k.o(0, 13, 0, 4.4, 3.6, 4.4, rgb(188, 112, 62), M.Metal)
	k.cyl(0, 15.4, 0, 0.4, 2.4, 0.4, GOLD, M.Metal)
end
function D.boiler(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 2.6, 0, 4, 5.4, 4, rgb(188, 112, 62), M.Metal)
	k.o(0, 5.4, 0, 4, 2.6, 4, rgb(214, 160, 72), M.Metal)
	k.cyl(2.8, 4, 0, 0.9, 8, 0.9, STEEL, M.Metal)
	k.cyl(2.8, 8.2, 0, 1.4, 0.6, 1.4, GOLD, M.Metal)
	k.wheel(0, 3, -2, 1.7, 1.7, 0.4, WHITE, M.Neon)
	k.o(2.8, 9.4, 0, 1.8, 1.4, 1.8, WHITE, nil, nil, { CanCollide = false, Transparency = 0.45, CastShadow = false })
end
function D.hay(g, at, s)
	local k = q(g, at, s)
	k.wheel(0, 2, 0, 4.2, 4.2, 3.4, rgb(238, 200, 96), M.Fabric)
	k.wheel(0, 2, 0, 1.6, 1.6, 3.6, rgb(206, 160, 66), M.Fabric)
	k.box(3.6, 1, 0.6, 2.6, 2, 2, rgb(246, 212, 110), M.Fabric)
end
function D.windmill(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 5, 0, 5, 11, 5, rgb(250, 240, 222), M.Brick)
	k.cyl(0, 1, 0, 5.8, 2, 5.8, rgb(176, 120, 82), M.Brick)
	k.o(0, 11, 0, 5.6, 4.4, 5.6, RED)
	for i = 0, 3 do
		k.box(math.cos(i * math.pi / 2 + 0.6) * 3.2, 10.6 + math.sin(i * math.pi / 2 + 0.6) * 3.2, -3.4, 5.6, 1.7, 0.25, WHITE, M.Fabric, CFrame.Angles(0, 0, i * math.pi / 2 + 0.6))
	end
	k.o(0, 10.6, -3.5, 1.2, 1.2, 1.2, GOLD, M.Metal)
	k.box(0, 1.7, -2.5, 1.7, 3.2, 0.4, BROWN, M.WoodPlanks)
end
function D.corn(g, at, s)
	local k = q(g, at, s)
	for i = 0, 2 do
		local x, z = math.cos(i * 2.1) * 1.3, math.sin(i * 2.1) * 1.3
		k.cyl(x, 2.6, z, 0.4, 5.6, 0.4, rgb(110, 176, 76))
		k.o(x + 0.4, 3.8, z, 0.9, 2.2, 0.9, GOLD)
		k.o(x, 2, z, 3, 0.3, 0.9, LEAFY, LEAF, deg(0, i * 70, 24))
	end
end
function D.scarecrow(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 3, 0, 0.5, 7, 0.5, BROWN, M.Wood)
	k.box(0, 4.4, 0, 6, 0.7, 0.7, rgb(214, 90, 70), M.Fabric)
	k.box(0, 3.8, 0, 2, 2.6, 1.2, rgb(214, 90, 70), M.Fabric)
	k.o(0, 6.3, 0, 2, 2, 2, rgb(240, 208, 130), M.Fabric)
	k.cyl(0, 7.2, 0, 3.2, 0.3, 3.2, rgb(196, 150, 70), M.Fabric)
	k.o(0, 7.8, 0, 1.6, 1.4, 1.6, rgb(196, 150, 70), M.Fabric)
end
function D.tent(g, at, s)
	local k = q(g, at, s)
	local tone = toy()
	for i = 0, 7 do
		local t = i / 8 * math.pi * 2
		k.box(math.cos(t) * 3, 2, math.sin(t) * 3, 0.5, 4, 2.5, if i % 2 == 0 then tone else WHITE, M.Fabric, CFrame.Angles(0, -t, 0))
		k.box(math.cos(t) * 1.7, 5.3, math.sin(t) * 1.7, 0.4, 4.2, 2, if i % 2 == 0 then tone else WHITE, M.Fabric, CFrame.Angles(0, -t, 0) * deg(0, 0, 46))
	end
	k.cyl(0, 7.8, 0, 0.3, 2.6, 0.3, GOLD, M.Metal)
	k.wedge(0.9, 8.6, 0, 0.2, 1, 1.6, tone, nil, deg(0, 90, 0))
end
function D.ferris(g, at, s)
	local k = q(g, at, s)
	for i = 0, 11 do
		local t = i / 12 * math.pi * 2
		k.box(math.cos(t) * 6, 8 + math.sin(t) * 6, 0, 0.5, 3.3, 0.5, if i % 2 == 0 then GOLD else rgb(255, 90, 170), M.Neon, CFrame.Angles(0, 0, t))
		if i % 2 == 0 then
			k.box(math.cos(t) * 6, 7.2 + math.sin(t) * 6, 0, 1.5, 1.3, 1.8, TOY[i / 2 % 5 + 1])
			k.box(math.cos(t) * 3, 8 + math.sin(t) * 3, 0, 6, 0.3, 0.3, STEEL, M.Metal, CFrame.Angles(0, 0, t))
		end
	end
	for side = -1, 1, 2 do
		k.box(side * 1.9, 4, 1, 0.6, 9, 0.6, STEEL, M.Metal, deg(0, 0, side * 24))
	end
	k.o(0, 8, 0, 1.7, 1.7, 1.7, GOLD, M.Neon)
end
function D.balloons(g, at, s)
	local k = q(g, at, s)
	k.box(0, 0.6, 0, 1.2, 1.2, 1.2, GOLD)
	for i = 0, 4 do
		local x, y, z = math.cos(i * 1.26) * 1.5, 6 + i % 3 * 1.1, math.sin(i * 1.26) * 1.5
		k.o(x, y, z, 2, 2.5, 2, TOY[i + 1])
		k.cyl(x / 2, y / 2 - 0.2, z / 2, 0.1, y - 1.6, 0.1, WHITE, nil, CFrame.Angles(z / y, 0, -x / y))
	end
end
function D.pagoda(g, at, s)
	local k = q(g, at, s)
	for i = 0, 2 do
		local w = 5.4 - i * 1.2
		k.box(0, 1.6 + i * 3.4, 0, w, 2.8, w, rgb(226, 88, 72))
		k.box(0, 3.3 + i * 3.4, 0, w + 2.6, 0.6, w + 2.6, rgb(46, 146, 108))
		k.box(0, 3.7 + i * 3.4, 0, w + 1.2, 0.5, w + 1.2, rgb(70, 186, 138))
	end
	k.cyl(0, 11.6, 0, 0.5, 2.6, 0.5, GOLD, M.Metal)
	k.o(0, 12.8, 0, 0.9, 0.9, 0.9, GOLD, M.Neon)
end
function D.jade(g, at, s) -- a jade lion
	local k = q(g, at, s)
	local tone = rgb(96, 206, 156)
	k.box(0, 0.7, 0, 4.4, 1.6, 4.8, STEEL, M.Slate)
	k.o(0, 3, 0.6, 3, 3.6, 3.4, tone)
	k.o(0, 5.4, -0.6, 3.6, 3.2, 3, rgb(60, 164, 118))
	k.o(0, 5.3, -1.3, 2.4, 2.2, 2, tone)
	for side = -1, 1, 2 do
		k.o(side * 0.9, 2.2, -1.4, 1, 2.4, 1.2, tone)
		k.o(side * 0.5, 5.6, -2.2, 0.4, 0.5, 0.3, GOLD, M.Neon)
	end
end
function D.column(g, at, s, a)
	local k = q(g, at, s)
	local h = if rand(0, 1) > 0.4 then rand(9, 13) else rand(3, 5)
	k.box(0, 0.5, 0, 4, 1.2, 4, WHITE, M.Marble)
	k.cyl(0, h / 2 + 0.6, 0, 2.4, h, 2.4, rgb(246, 242, 232), M.Marble)
	if h > 6 then
		k.box(0, h + 0.8, 0, 3.8, 1, 3.8, WHITE, M.Marble)
		k.o(0, h + 2.3, 0, 1.8, 2.2, 1.8, a, M.Neon)
	else
		k.cyl(3.4, 1, 1, 2.2, 4, 2.2, rgb(246, 242, 232), M.Marble, deg(84, 30, 0))
	end
end
function D.temple(g, at, s)
	local k = q(g, at, s)
	k.box(0, 0.5, 0, 9, 1.2, 7, WHITE, M.Marble)
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			k.cyl(x * 3.4, 4, z * 2.4, 1.1, 6, 1.1, rgb(246, 242, 232), M.Marble)
		end
	end
	k.box(0, 7.3, 0, 9, 0.9, 7, WHITE, M.Marble)
	k.wedge(0, 8.9, -1.75, 9, 2.4, 3.5, GOLD, M.Metal)
	k.wedge(0, 8.9, 1.75, 9, 2.4, 3.5, GOLD, M.Metal, deg(0, 180, 0))
	k.o(0, 2.8, 0, 1.7, 2.6, 1.7, GOLD, M.Neon)
end
function D.book(g, at, s)
	local k = q(g, at, s)
	local tone = toy():Lerp(BLACK, 0.2)
	k.box(0, 4, 0, 5.4, 7.6, 1.5, rgb(255, 248, 228))
	k.box(0, 4, -0.9, 6, 8.2, 0.4, tone)
	k.box(0, 4, 0.9, 6, 8.2, 0.4, tone)
	k.box(-2.9, 4, 0, 0.5, 8.2, 2.2, tone)
	k.box(0.2, 5, -1.15, 2.6, 2.6, 0.2, GOLD, M.Metal, deg(0, 0, 45))
end
function D.beanstalk(g, at, s)
	local k = q(g, at, s)
	for i = 0, 7 do
		local t = i * 1.1
		k.o(math.cos(t) * 0.9, 1.2 + i * 2, math.sin(t) * 0.9, 1.5, 3, 1.5, rgb(86, 168, 72), nil, CFrame.Angles(math.cos(t) * 0.35, 0, math.sin(t) * 0.35))
		if i % 2 == 0 then
			k.o(math.cos(t) * 2.4, 2.4 + i * 2, math.sin(t) * 2.4, 2.8, 0.4, 1.8, rgb(120, 206, 90), LEAF, CFrame.Angles(0, -t, 0.3))
		end
	end
	k.o(0, 17.6, 0, 6, 2.2, 5, WHITE)
	k.o(2.2, 17, 0.8, 4, 1.8, 3.6, rgb(232, 240, 255))
end
function D.toadHouse(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 2, 0, 4, 4.4, 4, rgb(255, 244, 222))
	k.o(0, 5, 0, 8, 4.4, 8, rgb(236, 78, 96))
	for i = 0, 4 do
		k.o(math.cos(i * 1.26) * 2.6, 6.2, math.sin(i * 1.26) * 2.6, 1.6, 0.8, 1.6, WHITE)
	end
	k.box(0, 1.5, -2, 1.5, 2.8, 0.4, BROWN, M.WoodPlanks)
	k.o(1.4, 3, -1.7, 0.9, 0.9, 0.5, rgb(255, 230, 130), M.Neon)
end
function D.waste(g, at, s, a) -- leaking barrels
	local k = q(g, at, s)
	for i = 0, 2 do
		local x, z = math.cos(i * 2.1) * 1.6, math.sin(i * 2.1) * 1.6
		k.cyl(x, 1.7, z, 2.4, 3.4, 2.4, if i == 1 then rgb(74, 78, 90) else rgb(246, 200, 50), M.Metal)
		k.cyl(x, 2.6, z, 2.55, 0.35, 2.55, BLACK, M.Metal)
	end
	k.cyl(1.2, 0.15, -2.4, 6, 0.3, 5, a, M.Neon)
	k.o(0, 3.7, 0, 1.4, 1, 1.4, a, M.Neon)
end
function D.cooling(g, at, s, a)
	local k = q(g, at, s)
	k.cyl(0, 1.6, 0, 7.4, 3.4, 7.4, rgb(172, 176, 170), M.Concrete)
	k.cyl(0, 5, 0, 5.8, 4, 5.8, rgb(186, 190, 184), M.Concrete)
	k.cyl(0, 8.6, 0, 6.6, 3.4, 6.6, rgb(172, 176, 170), M.Concrete)
	k.cyl(0, 10.3, 0, 5.4, 0.3, 5.4, a, M.Neon)
	k.cyl(0, 6.8, 0, 6.1, 0.6, 6.1, RED)
	k.o(0.5, 12.4, 0, 5, 3, 5, a:Lerp(WHITE, 0.5), nil, nil, { CanCollide = false, Transparency = 0.5, CastShadow = false })
end
function D.pipes(g, at, s, a)
	local k = q(g, at, s)
	k.cyl(-2, 2.6, 0, 1.5, 5.6, 1.5, rgb(110, 124, 96), M.Metal)
	k.cyl(2, 1.6, 0, 1.5, 3.6, 1.5, rgb(110, 124, 96), M.Metal)
	k.wheel(0, 5.4, 0, 1.5, 1.5, 5.6, rgb(130, 146, 112), M.Metal, deg(0, 90, 0))
	k.o(2.8, 5, 0, 2, 2, 2, rgb(130, 146, 112), M.Metal)
	k.o(2.8, 3.8, 0, 1.2, 1.6, 1.2, a, M.Neon)
	k.wheel(-2, 3.4, -1, 1.6, 1.6, 0.4, RED, M.Metal)
end
function D.keep(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 5, 0, 5, 11, 5, rgb(92, 78, 88), M.Cobblestone)
	for i = 0, 5 do
		k.box(math.cos(i * 1.047) * 2.5, 11, math.sin(i * 1.047) * 2.5, 1.2, 1.8, 1.2, rgb(112, 94, 104), M.Cobblestone, CFrame.Angles(0, -i * 1.047, 0))
	end
	k.box(0, 6.6, -2.5, 1.2, 2.2, 0.4, rgb(255, 160, 60), M.Neon)
	k.box(2.6, 7, 0, 0.3, 5, 2, RED, M.Fabric)
	k.cyl(0, 13, 0, 0.4, 4, 0.4, BROWN, M.Wood)
	k.o(0, 15, 0, 1.6, 2, 1.6, rgb(255, 150, 50), M.Neon)
end
function D.skull(g, at, s)
	local k = q(g, at, s)
	local bone = rgb(236, 224, 200)
	k.o(0, 2.6, 0, 5, 4.4, 5, bone)
	k.o(0, 1.6, -3.4, 3.4, 2.6, 4, bone)
	for side = -1, 1, 2 do
		k.o(side * 1.3, 3.2, -1.9, 1.3, 1.2, 1.2, rgb(255, 120, 40), M.Neon)
		k.o(side * 2.2, 4.8, 1.4, 0.9, 4.4, 0.9, bone, nil, deg(-40, 0, side * -20))
		k.o(side * 0.9, 0.5, -4.6, 0.5, 1.3, 0.5, WHITE)
	end
end
function D.char(g, at, s)
	local k = q(g, at, s)
	local coal = rgb(56, 44, 50)
	k.cyl(0, 3.6, 0, 1.4, 8, 1.4, coal, M.Wood, deg(4, 0, -6))
	k.cyl(1.7, 6.6, 0, 0.8, 4.6, 0.8, coal, M.Wood, deg(0, 0, -46))
	k.cyl(-1, 7.6, 0.8, 0.7, 4, 0.7, coal, M.Wood, deg(24, 0, 34))
	k.o(3.2, 8.2, 0, 1, 1.4, 1, rgb(255, 130, 40), M.Neon)
	k.o(-2, 9.2, 1.4, 0.8, 1.2, 0.8, rgb(255, 180, 60), M.Neon)
end
function D.boulder(g, at, s, _, b)
	local k = q(g, at, s)
	k.o(0, 1.6, 0, 6, 4.6, 5.4, b, M.Slate, deg(12, 30, 8))
	k.o(-1.2, 3, -1.8, 1.8, 1.8, 1.2, b:Lerp(BLACK, 0.25), M.Slate)
	k.o(1.3, 2, -2.2, 1.3, 1.3, 0.9, b:Lerp(BLACK, 0.25), M.Slate)
	k.o(3, 0.8, 1, 2.8, 2, 2.6, b:Lerp(WHITE, 0.15), M.Slate)
end
function D.lander(g, at, s)
	local k = q(g, at, s)
	for i = 0, 3 do
		local t = i * math.pi / 2 + 0.78
		k.cyl(math.cos(t) * 3, 1.8, math.sin(t) * 3, 0.5, 4.8, 0.5, STEEL, M.Metal, CFrame.Angles(math.sin(t) * -0.5, 0, math.cos(t) * 0.5))
		k.cyl(math.cos(t) * 4, 0.2, math.sin(t) * 4, 1.6, 0.4, 1.6, GOLD, M.Metal)
	end
	k.cyl(0, 3.8, 0, 5, 1.8, 5, GOLD, M.Foil)
	k.o(0, 6, 0, 4.4, 4, 4.4, WHITE)
	k.o(0, 6.2, -1.6, 2, 1.8, 1.6, rgb(90, 200, 255), M.Neon)
	k.cyl(0, 8.8, 0, 0.25, 2.4, 0.25, STEEL, M.Metal)
	k.o(0, 10, 0, 0.8, 0.8, 0.8, RED, M.Neon)
end
function D.dome(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 0.7, 0, 8, 1.6, 8, STEEL, M.Metal)
	k.o(0, 1.4, 0, 7.4, 8, 7.4, rgb(160, 226, 255), M.Glass, nil, { CanCollide = false, Transparency = 0.55, CastShadow = false })
	k.cyl(0, 2.4, 0, 0.8, 2.4, 0.8, BROWN, M.Wood)
	k.o(0, 4, 0, 3, 2.4, 3, LEAFY, LEAF)
	k.box(0, 1.6, -4, 2.2, 3, 1.4, STEEL, M.Metal)
end
function D.flag(g, at, s, a)
	local k = q(g, at, s)
	k.cyl(0, 3.6, 0, 0.35, 8, 0.35, STEEL, M.Metal)
	k.box(1.9, 6.4, 0, 3.6, 2.2, 0.2, a, M.Fabric)
	k.o(1.9, 6.4, -0.1, 1.1, 1.1, 0.3, WHITE)
	k.o(0, 0.2, 0, 2, 1, 2, rgb(170, 174, 190), M.Slate)
end
function D.scrap(g, at, s)
	local k = q(g, at, s)
	k.box(0, 1.4, 0, 4.4, 2.8, 3.4, rgb(190, 104, 64), M.CorrodedMetal, deg(6, 20, 8))
	k.box(1.8, 3.4, 0.6, 2.6, 1.8, 3, STEEL, M.Metal, deg(-10, 60, 20))
	gear(k, -2.4, 2.6, -1.8, 1.6, rgb(160, 96, 66))
	k.cyl(-0.6, 4.4, 0.6, 0.8, 4.4, 0.8, STEEL, M.Metal, deg(24, 0, 28))
end
function D.dish(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 2.6, 0, 0.9, 5.6, 0.9, STEEL, M.Metal)
	k.o(0, 6.4, -0.4, 6.4, 6.4, 1.6, WHITE, nil, deg(-34, 0, 0))
	k.o(0, 6.9, -1, 5.2, 5.2, 1, rgb(214, 126, 84), nil, deg(-34, 0, 0))
	k.cyl(0, 7.8, -2.2, 0.3, 3, 0.3, STEEL, M.Metal, deg(-124, 0, 0))
	k.o(0, 8.6, -3.4, 0.9, 0.9, 0.9, RED, M.Neon)
end
function D.mesa(g, at, s, _, b)
	local k = q(g, at, s)
	for i = 0, 3 do
		k.cyl(rand(-0.4, 0.4), 1.4 + i * 2.6, rand(-0.4, 0.4), 6.4 - i * 0.9, 2.8, 6 - i * 0.8, b:Lerp(if i % 2 == 0 then rgb(150, 70, 50) else rgb(250, 170, 110), 0.35), M.Sandstone)
	end
end
function D.note(g, at, s, a)
	local k = q(g, at, s)
	local tone = if rand(0, 1) > 0.5 then a else rgb(120, 226, 240)
	k.o(-1.9, 1.7, 0, 3, 2.3, 1.7, tone, nil, deg(0, 0, 18))
	k.o(2.4, 2.4, 0, 3, 2.3, 1.7, tone, nil, deg(0, 0, 18))
	k.box(-0.7, 5, 0, 0.6, 6.4, 0.6, tone)
	k.box(3.6, 5.7, 0, 0.6, 6.4, 0.6, tone)
	k.box(1.45, 8.4, 0, 4.9, 1.5, 0.7, tone, nil, deg(0, 0, 9))
end
function D.piano(g, at, s)
	local k = q(g, at, s)
	for i = -3, 3 do
		k.box(i * 1.05, 0.6, 0, 1, 1, 5, WHITE)
	end
	for _, i in { -2.5, -1.5, 0.5, 1.5, 2.5 } do
		k.box(i * 1.05, 1.2, 0.9, 0.6, 0.9, 3, BLACK)
	end
end
function D.speaker(g, at, s, a)
	local k = q(g, at, s)
	k.box(0, 4, 0, 4.4, 8, 3.4, rgb(64, 50, 110))
	k.wheel(0, 2.7, -1.7, 3.4, 3.4, 0.4, BLACK)
	k.wheel(0, 2.7, -1.9, 1.5, 1.5, 0.4, a, M.Neon)
	k.wheel(0, 6.2, -1.7, 2, 2, 0.4, BLACK)
	k.wheel(0, 6.2, -1.9, 0.9, 0.9, 0.4, rgb(120, 226, 240), M.Neon)
end
function D.crane(g, at, s)
	local k = q(g, at, s)
	local tone = if rand(0, 1) > 0.5 then WHITE else rgb(255, 150, 140)
	k.box(0, 3, 0, 2, 2, 2, tone, nil, deg(45, 0, 45))
	for side = -1, 1, 2 do
		k.box(side * 2.4, 4.6, 0, 4.2, 0.3, 2.4, tone, nil, deg(0, 0, side * 34))
	end
	k.box(0, 4.8, -2, 0.5, 3.6, 0.8, tone, nil, deg(30, 0, 0))
	k.box(0, 6.2, -3.3, 0.5, 0.7, 1.6, GOLD, nil, deg(-16, 0, 0))
	k.box(0, 4.6, 2.2, 0.5, 3.4, 0.8, tone, nil, deg(-42, 0, 0))
end
function D.pinwheel(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 4, 0, 0.5, 9, 0.5, WHITE)
	for i = 0, 3 do
		local t = i * math.pi / 2
		k.wedge(math.cos(t) * 1.7, 8.6 + math.sin(t) * 1.7, -0.5, 0.4, 2.4, 2.8, TOY[i + 1], nil, CFrame.Angles(0, 0, t) * FACING)
	end
	k.o(0, 8.6, -0.8, 0.9, 0.9, 0.7, GOLD)
end
function D.fold(g, at, s, _, b) -- a folded paper mountain
	local k = q(g, at, s)
	for i, spot in { { 0, 5, 8 }, { 2.8, 3, 5 }, { -2.8, 3.4, 5.6 } } do
		local tone = if i == 1 then b else rgb(150, 206, 255)
		k.wedge(spot[1], spot[2] / 2, -spot[3] / 4, 3, spot[2], spot[3] / 2, tone)
		k.wedge(spot[1], spot[2] / 2, spot[3] / 4, 3, spot[2], spot[3] / 2, tone:Lerp(BLACK, 0.1), nil, deg(0, 180, 0))
	end
end
function D.burger(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 0.9, 0, 6.4, 1.6, 6.4, rgb(236, 168, 88))
	k.cyl(0, 2.1, 0, 7, 0.6, 7, rgb(120, 206, 90))
	k.cyl(0, 2.9, 0, 6.6, 1.1, 6.6, rgb(120, 70, 46))
	k.box(0, 3.6, 0, 5.6, 0.3, 5.6, GOLD, nil, deg(0, 45, 0))
	k.o(0, 4.2, 0, 6.8, 4, 6.8, rgb(242, 178, 96))
	for i = 0, 4 do
		k.o(math.cos(i * 1.26) * 1.7, 5.9, math.sin(i * 1.26) * 1.7, 0.4, 0.3, 0.6, WHITE)
	end
end
function D.donut(g, at, s)
	local k = q(g, at, s)
	local glaze = SWEETS[math.floor(rand(1, 5.99))]
	for i = 0, 9 do
		local t = i / 10 * math.pi * 2
		k.o(math.cos(t) * 2.6, 3.8 + math.sin(t) * 2.6, 0, 2.6, 2.6, 2.4, rgb(232, 170, 96))
		k.o(math.cos(t) * 2.6, 3.8 + math.sin(t) * 2.6, -0.5, 2.3, 2.3, 2, glaze)
	end
end
function D.fries(g, at, s)
	local k = q(g, at, s)
	k.box(0, 1.8, 0, 4, 3.8, 2.4, RED, nil, deg(0, 0, 0))
	k.o(0, 2, -1.2, 1.7, 1.7, 0.4, GOLD)
	for i = 0, 7 do
		k.box((i % 4 - 1.5) * 0.9, 4.4 + i % 3 * 0.6, if i < 4 then -0.5 else 0.5, 0.65, 3.6, 0.65, rgb(255, 216, 110), nil, deg(i % 3 * 5 - 5, 0, i % 4 * 6 - 9))
	end
end
function D.soda(g, at, s)
	local k = q(g, at, s)
	local tone = toy()
	k.cyl(0, 3, 0, 3.4, 6, 3.4, tone)
	k.cyl(0, 3, 0, 3.55, 1.7, 3.55, WHITE)
	k.cyl(0, 6.2, 0, 3.9, 0.6, 3.9, WHITE)
	k.cyl(0.6, 8, 0, 0.6, 3.6, 0.6, RED, nil, deg(0, 0, -10))
end
function D.cone(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 1, 0, 1.4, 2.4, 1.4, rgb(230, 170, 100))
	k.cyl(0, 3, 0, 2.6, 2, 2.6, rgb(236, 180, 110))
	k.cyl(0, 4.3, 0, 3.6, 1, 3.6, rgb(230, 170, 100))
	k.o(0, 6, 0, 4, 3.6, 4, SWEETS[math.floor(rand(1, 5.99))])
	k.o(0, 8.2, 0, 3, 2.8, 3, SWEETS[math.floor(rand(1, 5.99))])
	k.o(0, 9.9, 0, 1.1, 1.1, 1.1, CHERRY)
end
function D.longship(g, at, s)
	local k = q(g, at, s)
	k.o(0, 1.6, 0, 4, 3.6, 12, BROWN, M.Wood, nil, SKIP)
	k.box(0, 2.6, 0, 3.4, 0.6, 9, rgb(170, 122, 80), M.WoodPlanks, nil, SKIP)
	k.cyl(0, 6, 0, 0.5, 8, 0.5, BROWN, M.Wood, nil, SKIP)
	k.box(0, 7, 0, 6, 4, 0.3, WHITE, M.Fabric, nil, SKIP)
	k.box(0, 7, -0.05, 1.6, 4, 0.34, RED, M.Fabric, nil, SKIP)
	k.o(0, 4, -5.8, 1, 5, 1.3, rgb(150, 104, 66), M.Wood, deg(16, 0, 0), SKIP)
	k.o(0, 6.4, -6.8, 1.2, 1.2, 2.4, rgb(150, 104, 66), M.Wood, nil, SKIP)
	for i = -1, 1 do
		k.wheel(2, 2.8, i * 2.4, 1.8, 1.8, 0.4, if i == 0 then RED else GOLD, M.Metal, deg(0, 90, 0), SKIP)
	end
	Ships.longship(g, at, s)
end
function D.runestone(g, at, s, a)
	local k = q(g, at, s)
	k.box(0, 3, 0, 3.4, 7, 1.5, rgb(126, 134, 154), M.Slate, deg(4, 0, 5))
	k.o(-0.3, 6.4, 0, 3.2, 2.4, 1.6, rgb(126, 134, 154), M.Slate)
	k.box(-0.1, 4.4, -0.8, 0.3, 2.4, 0.2, a, M.Neon, deg(4, 0, 5))
	k.box(0.4, 4.8, -0.8, 1.2, 0.3, 0.2, a, M.Neon, deg(0, 0, 40))
	k.box(-0.1, 2, -0.65, 1.3, 0.3, 0.2, a, M.Neon, deg(0, 0, -30))
end
function D.hut(g, at, s)
	local k = q(g, at, s)
	k.box(0, 1.8, 0, 6, 3.6, 7, BROWN, M.WoodPlanks)
	for side = -1, 1, 2 do
		k.box(side * 1.9, 4.9, 0, 5.4, 0.7, 8, rgb(238, 245, 252), M.Snow, deg(0, 0, side * -42))
	end
	k.box(0, 1.5, -3.5, 1.7, 3, 0.4, rgb(255, 200, 110), M.Neon)
	k.cyl(1.6, 6.2, 1.8, 0.9, 2.6, 0.9, STEEL, M.Slate)
end
function D.acacia(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 3.6, 0, 1.1, 8, 1.1, rgb(142, 104, 70), M.Wood, deg(6, 0, -8))
	k.cyl(-1.2, 6.8, 0, 0.7, 4, 0.7, rgb(142, 104, 70), M.Wood, deg(0, 0, 38))
	k.o(1, 8.6, 0, 9, 2, 8, rgb(150, 178, 72), LEAF)
	k.o(-2.6, 8, 0.8, 6, 1.6, 5.6, rgb(126, 156, 60), LEAF)
	k.o(1.4, 9.6, 0, 5.6, 1.4, 5, rgb(186, 204, 92), LEAF)
end
function D.totem(g, at, s)
	local k = q(g, at, s)
	for i = 0, 2 do
		k.cyl(0, 1.6 + i * 2.8, 0, 3 - i * 0.2, 2.7, 3 - i * 0.2, TOY[(i * 2 + 1) % 5 + 1]:Lerp(BROWN, 0.35), M.Wood)
		for side = -1, 1, 2 do
			k.o(side * 0.6, 2 + i * 2.8, -1.4, 0.7, 0.7, 0.4, WHITE)
			k.o(side * 0.6, 2 + i * 2.8, -1.6, 0.35, 0.35, 0.3, BLACK)
		end
	end
	k.box(0, 8, 0, 7, 1.2, 0.5, GOLD, M.Wood)
end
function D.mound(g, at, s, _, b)
	local k = q(g, at, s)
	k.o(0, 2, 0, 4.4, 7, 4.2, b:Lerp(BROWN, 0.35), M.Sandstone)
	k.o(1.6, 1, 0.8, 3, 4.6, 2.8, b:Lerp(BROWN, 0.45), M.Sandstone)
	k.o(0.2, 1.6, -1.9, 1, 1.4, 0.6, BLACK)
end
function D.voidrock(g, at, s, a)
	local k = q(g, at, s)
	for i = 0, 2 do
		local y = 2 + i * 4
		k.o(math.cos(i * 2) * 1.2, y, math.sin(i * 2) * 1.2, 4.4 - i, 3 - i * 0.5, 4 - i, rgb(52, 38, 86), M.Slate)
		k.box(math.cos(i * 2) * 1.2, y - 1.4, math.sin(i * 2) * 1.2, 0.9, 1.9, 0.9, a, M.Neon, deg(10, 45, 10))
	end
end
function D.tentacle(g, at, s, a)
	local k = q(g, at, s)
	for i = 0, 6 do
		local w = 2.6 - i * 0.32
		k.o(math.sin(i * 0.55) * 1.6, i * 1.7, 0, w, 2.6, w, rgb(58, 34, 100):Lerp(a, i * 0.09), nil, deg(0, 0, -math.cos(i * 0.55) * 26))
	end
	k.o(math.sin(3.6) * 1.6, 11.2, 0, 1, 1, 1, a, M.Neon)
end
function D.eye(g, at, s, a)
	local k = q(g, at, s)
	k.o(0, 6, 0, 5, 5, 5, WHITE)
	k.o(0, 6, -1.6, 2.8, 2.8, 2.2, a, M.Neon)
	k.o(0, 6, -2.4, 1.2, 1.8, 1, BLACK)
	k.o(0, 7.5, -0.2, 5.4, 3, 5.2, rgb(58, 34, 100))
	k.cyl(0, 0.2, 0, 4.6, 0.5, 4.6, a, M.Neon)
end
function D.hourglass(g, at, s, a)
	local k = q(g, at, s)
	for _, y in { 0.5, 9.5 } do
		k.cyl(0, y, 0, 5, 1, 5, BROWN, M.WoodPlanks)
	end
	k.o(0, 3, 0, 4, 4.6, 4, rgb(220, 244, 255), M.Glass, nil, { CanCollide = false, Transparency = 0.5, CastShadow = false })
	k.o(0, 7, 0, 4, 4.6, 4, rgb(220, 244, 255), M.Glass, nil, { CanCollide = false, Transparency = 0.5, CastShadow = false })
	k.o(0, 2, 0, 3.4, 2.4, 3.4, a, M.Neon)
	for i = 0, 2 do
		k.cyl(math.cos(i * 2.1) * 2.1, 5, math.sin(i * 2.1) * 2.1, 0.5, 8.4, 0.5, GOLD, M.Metal)
	end
end
function D.ruinClock(g, at, s)
	local k = q(g, at, s)
	k.wheel(0, 3.4, 0, 7.4, 7.4, 1.2, rgb(214, 190, 144), M.Sandstone, deg(8, 0, 12))
	k.wheel(0, 3.4, -0.4, 6, 6, 1, rgb(248, 236, 208), M.Marble, deg(8, 0, 12))
	k.box(0.4, 4.6, -1.1, 0.4, 2.6, 0.3, BLACK, nil, deg(8, 0, -14))
	k.box(-0.7, 3.6, -1.1, 1.9, 0.4, 0.3, BLACK, nil, deg(8, 0, -22))
	k.box(-3.6, 0.7, 1.4, 2.6, 1.7, 2, rgb(196, 170, 124), M.Sandstone, deg(10, 40, 16))
end
function D.obelisk(g, at, s, a)
	local k = q(g, at, s)
	k.box(0, 0.6, 0, 4, 1.4, 4, rgb(196, 170, 124), M.Sandstone)
	k.box(0, 5.6, 0, 2.4, 9, 2.4, rgb(224, 200, 152), M.Sandstone)
	k.box(0, 10.6, 0, 1.7, 1.7, 1.7, GOLD, M.Metal, deg(0, 45, 0))
	for i = 0, 2 do
		k.box(0, 3 + i * 2.2, -1.25, 1, 0.9, 0.2, a, M.Neon, deg(0, 0, i * 30))
	end
end
function D.harp(g, at, s)
	local k = q(g, at, s)
	k.cyl(-2, 4, 0, 0.8, 8, 0.8, GOLD, M.Metal, deg(0, 0, 8))
	k.box(0.4, 7.8, 0, 6, 0.9, 0.9, GOLD, M.Metal, deg(0, 0, 16))
	k.box(0.9, 1.6, 0, 7, 1.1, 1.1, GOLD, M.Metal, deg(0, 0, 36))
	for i = 0, 4 do
		k.cyl(-1 + i * 0.8, 4.6 + i * 0.4, 0, 0.12, 6 - i * 0.7, 0.12, WHITE, M.Neon)
	end
	k.o(0, 0, 0, 5, 1.6, 4, WHITE)
end
function D.arch(g, at, s)
	local k = q(g, at, s)
	for i = 0, 8 do
		local t = i / 8 * math.pi
		k.box(math.cos(t) * 3.8, 4 + math.sin(t) * 3.8, 0, 1, 1.8, 1, GOLD, M.Metal, CFrame.Angles(0, 0, t))
	end
	for side = -1, 1, 2 do
		k.cyl(side * 3.8, 1.8, 0, 1.2, 4.4, 1.2, WHITE, M.Marble)
	end
	k.o(0, 8.9, 0, 1.4, 1.4, 1.4, WHITE, M.Neon)
	k.o(-4, 0.2, 0, 3.4, 1.8, 3, WHITE)
	k.o(4, 0.2, 0, 3.4, 1.8, 3, WHITE)
end
function D.voxels(g, at, s, a) -- a tree that failed to load
	local k = q(g, at, s)
	local tones = { a, rgb(255, 63, 168), rgb(42, 42, 74), rgb(244, 255, 90) }
	for i = 0, 2 do
		k.box(rand(-0.4, 0.4), 1.4 + i * 2.2, 0, 1.4, 2, 1.4, tones[3])
	end
	for i = 0, 6 do
		k.box(math.cos(i * 1.1) * 2.2, 7 + i % 3 * 1.9, math.sin(i * 1.1) * 2.2, 2.3, 2.3, 2.3, tones[i % 2 * i % 4 + 1], if i % 3 == 0 then M.Neon else nil)
	end
end
function D.monitor(g, at, s)
	local k = q(g, at, s)
	k.box(0, 4, 0, 7, 5.2, 0.9, rgb(36, 38, 62), nil, deg(0, 0, 5))
	k.box(0, 4, -0.5, 6.3, 4.4, 0.2, rgb(40, 90, 255), M.Neon, deg(0, 0, 5))
	k.box(-1.4, 4.8, -0.65, 0.6, 1, 0.2, WHITE, M.Neon, deg(0, 0, 5))
	k.box(0.4, 4.9, -0.65, 0.6, 1, 0.2, WHITE, M.Neon, deg(0, 0, 5))
	k.box(-0.3, 2.9, -0.65, 2.4, 0.5, 0.2, WHITE, M.Neon, deg(0, 0, 5))
	k.box(0, 0.8, 0, 1.2, 1.8, 1.2, rgb(36, 38, 62))
end
function D.cubes(g, at, s, a)
	local k = q(g, at, s)
	for i = 0, 5 do
		k.box(
			math.cos(i * 2.4) * (1 + i * 0.4),
			1 + i * 1.6,
			math.sin(i * 2.4) * (1 + i * 0.4),
			2.2 - i * 0.24,
			2.2 - i * 0.24,
			2.2 - i * 0.24,
			if i % 2 == 0 then a else rgb(38, 50, 78),
			if i % 2 == 0 then M.Neon else nil
		)
	end
end
function D.orrery(g, at, s, a)
	local k = q(g, at, s)
	k.cyl(0, 1.6, 0, 1, 3.6, 1, GOLD, M.Metal)
	k.o(0, 6.4, 0, 3.4, 3.4, 3.4, rgb(255, 224, 130), M.Neon)
	for i = 0, 11 do
		local t = i / 12 * math.pi * 2
		k.box(math.cos(t) * 4.4, 6.4 + math.sin(t) * 1.2, math.sin(t) * 4.2, 0.25, 0.25, 2.4, a, M.Neon, CFrame.Angles(0, -t, 0))
	end
	k.o(4.4, 6.4, 0, 1.6, 1.6, 1.6, rgb(120, 180, 255))
	k.o(-3, 5.4, -3, 1.2, 1.2, 1.2, rgb(255, 130, 180))
end
function D.helix(g, at, s, a)
	local k = q(g, at, s)
	for i = 0, 7 do
		local t = i * 0.6
		local x, z, y = math.cos(t) * 1.7, math.sin(t) * 1.7, 1 + i * 1.5
		k.o(x, y, z, 1.3, 1.3, 1.3, a, M.Neon)
		k.o(-x, y, -z, 1.3, 1.3, 1.3, rgb(255, 130, 210), M.Neon)
		k.box(0, y, 0, 3.2, 0.25, 0.25, WHITE, nil, CFrame.Angles(0, -t, 0))
	end
end
function D.lifeTree(g, at, s)
	local k = q(g, at, s)
	k.cyl(0, 4, 0, 1.7, 9, 1.7, rgb(206, 214, 255), M.Marble)
	for i = 0, 4 do
		k.o(math.cos(i * 1.26) * 2.8, 8.6 + i % 2, math.sin(i * 1.26) * 2.8, 4.4, 3.4, 4.4, Color3.fromHSV(0.45 + i * 0.1, 0.45, 1), if i % 2 == 0 then M.Neon else nil)
	end
	k.o(0, 11, 0, 4, 3, 4, WHITE, M.Neon)
end

local THEMES = {
	{ "tree", "blossom", "tree", "rock", "bush" },
	{ "palm", "palm", "coral", "rock", "palm" },
	{ "cactus", "pillar", "cactus", "rock", "palm" },
	{ "pine", "pine", "spire", "rock", "pine" },
	{ "lava", "lava", "spire", "rock", "lava" },
	{ "mushroom", "mushroom", "tree", "rock", "mushroom" },
	{ "spire", "spire", "pillar", "rock", "spire" },
	{ "lollipop", "cane", "gumdrop", "cupcake", "candytree" },
	{ "stormrock", "cloudpuff", "turbine", "lightningrod", "cloudpuff" },
	{ "deadtree", "grave", "pumpkin", "deadtree", "lantern" },
	{ "tower", "neonpalm", "tower", "sign", "hologram" },
	{ "star", "star", "spire", "pillar", "rock" },
	{ "sakura", "torii", "bamboo", "sakura", "stoneLantern" },
	{ "jungle", "fern", "bones", "jungle", "palm" },
	{ "palm", "wreck", "barrels", "hoard", "palm" },
	{ "blocks", "crayon", "top", "drum", "blocks" },
	{ "gears", "clockTower", "boiler", "gears", "pipes" },
	{ "hay", "windmill", "corn", "scarecrow", "maple" },
	{ "tent", "ferris", "balloons", "tent", "lantern" },
	{ "pagoda", "bamboo", "jade", "stoneLantern", "bamboo" },
	{ "column", "temple", "column", "olive", "olive" },
	{ "book", "beanstalk", "toadHouse", "jungle", "book" },
	{ "waste", "cooling", "pipes", "waste", "deadtree" },
	{ "keep", "skull", "char", "char", "rock" },
	{ "boulder", "lander", "dome", "flag", "boulder" },
	{ "scrap", "dish", "mesa", "mesa", "scrap" },
	{ "note", "piano", "speaker", "note", "drum" },
	{ "crane", "paperTree", "pinwheel", "fold", "paperTree" },
	{ "burger", "donut", "fries", "soda", "cone" },
	{ "longship", "runestone", "hut", "pine", "pine" },
	{ "acacia", "totem", "mound", "acacia", "rock" },
	{ "voidrock", "tentacle", "eye", "voidrock", "tentacle" },
	{ "hourglass", "ruinClock", "obelisk", "column", "ruinClock" },
	{ "cloudpuff", "harp", "arch", "column", "cloudpuff" },
	{ "voxels", "monitor", "cubes", "voxels", "sign" },
	{ "orrery", "helix", "lifeTree", "helix", "spire" },
}
-- What grows on the mountains: { maker, colour, second colour }
local WILD = {
	{
		{ "treelet", rgb(74, 160, 84), rgb(136, 208, 104) },
		{ "treelet", rgb(58, 142, 86), rgb(110, 190, 102) },
		{ "treelet", rgb(255, 158, 200), rgb(255, 206, 226) },
		{ "boulders", rgb(142, 130, 118) },
	},
	{ { "palmlet" }, { "palmlet" }, { "boulders", rgb(214, 184, 142) } },
	{ { "cactus" }, { "boulders", rgb(206, 126, 72) }, { "boulders", rgb(226, 150, 88) } },
	{ { "pinelet", rgb(52, 116, 112), rgb(238, 246, 255) }, { "pinelet", rgb(70, 136, 128), rgb(246, 251, 255) }, { "boulders", rgb(150, 168, 200) } },
	{ { "boulders", rgb(66, 54, 60) }, { "shardlet", rgb(60, 48, 54), rgb(255, 110, 40) }, { "deadlet", rgb(52, 42, 46) } },
	{ { "shroomlet", rgb(98, 128, 176), rgb(170, 255, 90) }, { "treelet", rgb(54, 104, 96), rgb(96, 158, 118) }, { "shroomlet", rgb(150, 104, 170), rgb(120, 255, 200) } },
	{ { "shardlet", rgb(190, 140, 255), rgb(255, 170, 250) }, { "shardlet", rgb(140, 170, 255), rgb(210, 230, 255) }, { "boulders", rgb(150, 116, 214) } },
	{ { "lollilet", rgb(255, 110, 168), rgb(255, 250, 240) }, { "treelet", rgb(255, 170, 208), rgb(255, 232, 242) }, { "lollilet", rgb(120, 200, 255), rgb(255, 250, 240) } },
	{ { "pinelet", rgb(66, 88, 118), rgb(130, 154, 190) }, { "boulders", rgb(116, 130, 168) }, { "turbine" } },
	{ { "deadlet", rgb(66, 50, 66) }, { "pinelet", rgb(54, 44, 82), rgb(92, 76, 126) }, { "grave" } },
	{ { "tower" }, { "tower" }, { "neonpalm" } },
	{ { "shardlet", rgb(110, 130, 240), rgb(255, 232, 150) }, { "boulders", rgb(100, 104, 170) }, { "pinelet", rgb(60, 66, 130), rgb(140, 150, 230) } },
	{ { "treelet", rgb(255, 150, 190), rgb(255, 206, 224) }, { "treelet", rgb(255, 176, 206), rgb(255, 228, 238) }, { "treelet", rgb(110, 176, 96), rgb(176, 214, 126) } },
	{ { "treelet", rgb(40, 124, 60), rgb(96, 182, 74) }, { "palmlet" }, { "treelet", rgb(56, 146, 74), rgb(142, 204, 84) } },
	{ { "palmlet" }, { "boulders", rgb(176, 146, 112) }, { "palmlet" } },
	{ { "conelet", rgb(255, 92, 92), rgb(255, 244, 230) }, { "conelet", rgb(76, 160, 255), rgb(255, 214, 80) }, { "blocktree", rgb(96, 210, 112), rgb(255, 214, 80) } },
	{ { "pinelet", rgb(110, 104, 62), rgb(170, 152, 84) }, { "boulders", rgb(150, 116, 84) }, { "gears" } },
	{ { "treelet", rgb(240, 138, 52), rgb(255, 190, 84) }, { "treelet", rgb(222, 96, 54), rgb(250, 150, 72) }, { "treelet", rgb(214, 176, 64), rgb(246, 220, 120) } },
	{ { "treelet", rgb(110, 66, 160), rgb(180, 120, 230) }, { "lollilet", rgb(255, 79, 139), rgb(255, 226, 130) }, { "treelet", rgb(80, 56, 140), rgb(255, 120, 180) } },
	{ { "treelet", rgb(58, 146, 108), rgb(130, 214, 156) }, { "pinelet", rgb(44, 112, 92), rgb(110, 190, 150) }, { "boulders", rgb(106, 138, 120) } },
	{ { "cypress", rgb(70, 124, 78), rgb(108, 160, 96) }, { "boulders", rgb(226, 220, 210) }, { "treelet", rgb(130, 158, 96), rgb(184, 204, 134) } },
	{ { "treelet", rgb(92, 170, 90), rgb(160, 220, 110) }, { "shroomlet", rgb(232, 70, 74), rgb(255, 244, 220) }, { "treelet", rgb(150, 110, 220), rgb(214, 180, 255) } },
	{ { "deadlet", rgb(74, 72, 58) }, { "boulders", rgb(96, 104, 78) }, { "shroomlet", rgb(96, 110, 60), rgb(180, 255, 46) } },
	{ { "deadlet", rgb(48, 40, 46) }, { "pinelet", rgb(66, 56, 66), rgb(110, 92, 96) }, { "boulders", rgb(92, 82, 96) } },
	{ { "boulders", rgb(176, 180, 196) }, { "boulders", rgb(150, 154, 174) } },
	{ { "boulders", rgb(186, 92, 58) }, { "shardlet", rgb(150, 72, 48), rgb(125, 255, 176) }, { "boulders", rgb(206, 116, 72) } },
	{ { "treelet", rgb(110, 214, 196), rgb(190, 246, 226) }, { "treelet", rgb(196, 120, 240), rgb(236, 190, 255) }, { "treelet", rgb(255, 120, 180), rgb(255, 196, 220) } },
	{ { "foldtree", rgb(255, 132, 120), rgb(255, 176, 160) }, { "foldtree", rgb(255, 214, 140), rgb(255, 236, 190) }, { "foldtree", rgb(140, 200, 240), rgb(196, 230, 250) } },
	{ { "treelet", rgb(86, 168, 74), rgb(140, 206, 96) }, { "lollilet", rgb(255, 120, 90), rgb(255, 226, 150) }, { "conelet", rgb(236, 182, 104), rgb(255, 240, 240) } },
	{ { "pinelet", rgb(48, 100, 92), rgb(236, 244, 252) }, { "pinelet", rgb(62, 122, 104), rgb(246, 251, 255) }, { "boulders", rgb(126, 142, 158) } },
	{ { "acacia" }, { "boulders", rgb(204, 148, 88) }, { "acacia" } },
	{ { "shardlet", rgb(72, 44, 122), rgb(190, 100, 255) }, { "deadlet", rgb(58, 40, 90) }, { "boulders", rgb(70, 50, 112) } },
	{ { "cypress", rgb(110, 122, 76), rgb(150, 156, 96) }, { "boulders", rgb(186, 164, 124) }, { "deadlet", rgb(128, 104, 76) } },
	{ { "cloudlet" }, { "treelet", rgb(255, 224, 140), rgb(255, 246, 206) }, { "cloudlet" } },
	{ { "blocktree", rgb(0, 190, 130), rgb(0, 255, 180) }, { "blocktree", rgb(200, 40, 170), rgb(255, 110, 230) }, { "cubes" } },
	{ { "shardlet", rgb(120, 220, 255), rgb(255, 190, 240) }, { "treelet", rgb(140, 120, 240), rgb(255, 170, 220) }, { "shardlet", rgb(255, 200, 120), rgb(255, 250, 210) } },
}

local LANDMARKS = {
	"blossom",
	"palm",
	"pillar",
	"pine",
	"lava",
	"mushroom",
	"spire",
	"cupcake",
	"turbine",
	"pumpkin",
	"tower",
	"star",
	"torii",
	"bones",
	"wreck",
	"blocks",
	"clockTower",
	"windmill",
	"ferris",
	"pagoda",
	"temple",
	"toadHouse",
	"cooling",
	"skull",
	"lander",
	"dish",
	"note",
	"fold",
	"burger",
	"longship",
	"totem",
	"eye",
	"ruinClock",
	"arch",
	"monitor",
	"orrery",
}

-- every maker draws a few versions of its thing, and those are copied all over the islands
local KINDS =
	{ tree = 5, treelet = 4, blossom = 4, candytree = 4, pinelet = 4, pine = 3, palm = 3, palmlet = 4, cypress = 3, deadlet = 4, boulders = 4, rock = 4, tuft = 3, flower = 3, shardlet = 4, bush = 3 }
for name, make in table.clone(D) do
	D[name] = function(g, at, s, a, b, rock)
		Kit.prop(g, `{name}:{Kit.hex(a, b, rock)}`, at, s, KINDS[name] or 2, function(to, cf, scale)
			make(to, cf, scale, a, b, rock)
		end)
	end
end

return {
	D = D,
	THEMES = THEMES,
	LANDMARKS = LANDMARKS,
	WILD = WILD,
	SWEETS = SWEETS,
	NEONS = NEONS,
	TOY = TOY,
	cloud = cloud,
	shard = shard,
	q = q,
	deg = deg,
}
