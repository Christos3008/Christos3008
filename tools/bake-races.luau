-- Works out the race courses around the wild isles and writes src/shared/RacePaths.luau: `lune run tools/bake-races`.
-- Only needed again after the isles in Landscape or the routes below change.
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local load = require("./loader").shared()
local v = roblox.Vector3.new
if not fs.isFile("src/shared/RacePaths.luau") then
	fs.writeFile("src/shared/RacePaths.luau", "return {}")
end
local Race, Landscape, Config = load("Race"), load("Landscape"), load("Config")

local function open(x, z, margin) -- nothing but water around here
	if Landscape.height(x, z) then
		return false
	end
	for k = 0, 7 do
		local a = k / 8 * math.pi * 2
		if Landscape.height(x + math.sin(a) * margin, z + math.cos(a) * margin) then
			return false
		end
	end
	return true
end
-- the closest place beside a wild isle where a board can pass
local function beside(isle, side)
	local x, z = isle.center.X, isle.center.Z
	for r = isle.radius * 0.6, isle.radius * 2.2, 5 do
		if open(x + side * r, z, 24) then
			return v(x + side * r, 0, z)
		end
	end
	return v(x + side * isle.radius * 2, 0, z)
end
local function isles(world, side)
	local list, x = {}, (world - 1) * Config.WORLD_GAP
	for _, isle in Landscape.Isles do
		if isle.world == world and (isle.center.X - x) * side > 250 then
			table.insert(list, isle)
		end
	end
	table.sort(list, function(a, b)
		return a.center.Z < b.center.Z
	end)
	return list
end

-- Which side of every isle to pass: they alternate, but two isles that almost touch are passed on the same side.
local function sides(list, first)
	local out, side = {}, first
	for i, isle in list do
		if i > 1 then
			local before = list[i - 1]
			if isle.center.Z - isle.radius - before.center.Z - before.radius > 62 then
				side = -side
			end
		end
		out[i] = side
	end
	return out
end

-- The points a course swings through.
local ROUTE = {
	function(world, x) -- up around three isles on the east side and back
		local list = isles(world, 1)
		local s = sides(list, -1)
		return {
			v(x + 292, 0, 96),
			v(x + 296, 0, 170),
			beside(list[1], s[1]),
			beside(list[2], s[2]),
			beside(list[3], s[3]),
			v(list[3].center.X, 0, list[3].center.Z + list[3].radius + 58),
			beside(list[3], -s[3]),
			beside(list[2], -s[2]),
			beside(list[1], -s[1]),
			v(x + 372, 0, 120),
			v(x + 344, 0, 40),
		}
	end,
	function(world, x) -- a slalom up the west side, and the open sea back
		local list = isles(world, -1)
		local points, s = { v(x - 292, 0, 96), v(x - 300, 0, 170) }, sides(list, 1)
		for i = 1, 6 do
			table.insert(points, beside(list[i], s[i]))
		end
		table.insert(points, v(list[6].center.X, 0, list[6].center.Z + list[6].radius + 60))
		for i = 6, 1, -1 do
			table.insert(points, beside(list[i], -s[i]))
		end
		table.insert(points, v(x - 372, 0, 120))
		table.insert(points, v(x - 344, 0, 40))
		return points
	end,
	function(world, x) -- the whole world: up the east side, across, and down the west side
		local east, west = isles(world, 1), isles(world, -1)
		local points, up, down = { v(x + 330, 0, 20), v(x + 318, 0, 110) }, sides(east, 1), sides(west, -1)
		for i, isle in east do
			table.insert(points, beside(isle, up[i]))
		end
		table.insert(points, v(x + 190, 0, 3074))
		table.insert(points, v(x, 0, 3068))
		table.insert(points, v(x - 190, 0, 3074))
		for i = #west, 1, -1 do
			table.insert(points, beside(west[i], down[i]))
		end
		table.insert(points, v(x - 318, 0, 110))
		table.insert(points, v(x - 330, 0, 20))
		return points
	end,
}

-- Where the line still touches a beach it is bent away from that island, softly, together with the points around it.
local function clearLine(path, world)
	local near = {}
	for _, isle in Landscape.Isles do
		if isle.world == world then
			table.insert(near, isle)
		end
	end
	for _ = 1, 30 do
		local push = {}
		for i, at in path do
			if not open(at.X, at.Z, 15) then
				local closest, distance = nil, math.huge
				for _, isle in near do
					local far = (isle.center - at).Magnitude - isle.radius
					if far < distance then
						closest, distance = isle, far
					end
				end
				if closest then
					push[i] = (v(at.X, 0, at.Z) - v(closest.center.X, 0, closest.center.Z)).Unit * 6
				end
			end
		end
		if next(push) == nil then
			break
		end
		local moved = {}
		for i, by in push do
			for k = -9, 9 do
				if path[i + k] and i + k > 1 and i + k < #path then
					local part = by * (0.5 + 0.5 * math.cos(k / 10 * math.pi))
					local now = moved[i + k]
					if not now or part.Magnitude > now.Magnitude then
						moved[i + k] = part
					end
				end
			end
		end
		for i, by in moved do
			path[i] += by
		end
	end
end

local KEEP = 4 -- every fourth point is enough, the game draws the curve again
local out = { "-- Made by tools/bake-races. The racing lines, as x, z, x, z, ... from the middle of their world.\nreturn {" }
for _, def in Race.Courses do
	local x = (def.world - 1) * Config.WORLD_GAP
	local path = Race.curve(ROUTE[def.kind](def.world, x))
	clearLine(path, def.world)
	local flat = {}
	for i, at in path do
		if i % KEEP == 1 or i == #path then
			table.insert(flat, math.floor(at.X - x + 0.5))
			table.insert(flat, math.floor(at.Z + 0.5))
		end
	end
	table.insert(out, `\t["{def.id}"] = \{ {table.concat(flat, ", ")} \},`)
end
table.insert(out, "} :: { [string]: { number } }\n")
fs.writeFile("src/shared/RacePaths.luau", table.concat(out, "\n"))
print(`Baked {#Race.Courses} courses`)
