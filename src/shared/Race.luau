--!strict
-- Board races: three courses at sea in every world. Everyone rides at the same speed (a better board helps a little), so
-- the line through the rings and the boost orbs decide. The server times every run (Systems/Races).
local Boards = require(script.Parent.Boards)
local Config = require(script.Parent.Config)
local RacePaths = require(script.Parent.RacePaths)

export type Def = { id: string, name: string, world: number, kind: number, text: string }
export type Course = {
	def: Def,
	path: { Vector3 }, -- the racing line, a point every STEP studs
	length: number,
	rings: { CFrame }, -- in order; the last one is the finish
	orbs: { Vector3 },
	start: CFrame,
	medals: { number }, -- seconds for bronze, silver, gold and comet
}
local v = Vector3.new
local Race = {
	SPEED = 64,
	BOARD_BONUS = 24, -- extra speed per 1.0 of a board's own speed above the first board
	RING = 13, -- how wide the rings are, from the middle
	REACH = 16.5, -- how close counts as through
	GAP = 104, -- studs between rings
	ORB_REACH = 7,
	BOOST = 1.4,
	BOOST_TIME = 1.6,
	COUNT = 3.4, -- seconds before GO
	STEP = 8,
	Y = -4.4, -- where boards float
	MEDALS = {
		{ id = "bronze", name = "Bronze", color = Color3.fromRGB(222, 140, 84), gems = 30, pace = 1.35 },
		{ id = "silver", name = "Silver", color = Color3.fromRGB(206, 218, 240), gems = 60, pace = 1.1 },
		{ id = "gold", name = "Gold", color = Color3.fromRGB(255, 204, 64), gems = 120, pace = 0.98 },
		{ id = "comet", name = "Comet", color = Color3.fromRGB(110, 236, 255), gems = 240, pace = 0.915 },
	},
	BITS = 1, -- Star Bits for every finish, and more for a new medal
	MEDAL_BITS = 4,
	BOARD_GOLDS = 6, -- this many gold medals give the Tidebreaker
	Courses = {} :: { Def },
	ById = {} :: { [string]: Def },
}
local NAMES = {
	{ { "Coconut Sprint", "Palms, sand and salty air" }, { "Isle Slalom", "Left, right, left, right" }, { "Grand Isles Tour", "All the way up, all the way down" } },
	{ { "Pillow Dash", "Short, but wide awake" }, { "Lullaby Weave", "Between sleeping islands" }, { "Dreamer's Marathon", "Don't doze off" } },
	{ { "Orbit Sprint", "One small lap" }, { "Gravity Slalom", "Every planet pulls" }, { "The Long Voyage", "To the edge and back" } },
}
for world, names in NAMES do
	for kind, entry in names do
		local def = { id = `{world}_{kind}`, name = entry[1], world = world, kind = kind, text = entry[2] }
		table.insert(Race.Courses, def)
		Race.ById[def.id] = def
	end
end

function Race.curve(points: { Vector3 }): { Vector3 } -- a smooth line through all points, evenly spaced
	local dense = {}
	for i = 1, #points - 1 do
		local a, b, c, d = points[math.max(1, i - 1)], points[i], points[i + 1], points[math.min(#points, i + 2)]
		local span = (c - b).Magnitude
		local m1, m2 = (c - a).Unit * span * 0.9, (d - b).Unit * span * 0.9
		local n = math.ceil(span / 3)
		for k = 0, n - 1 do
			local t = k / n
			local t2, t3 = t * t, t * t * t
			table.insert(dense, b * (2 * t3 - 3 * t2 + 1) + m1 * (t3 - 2 * t2 + t) + c * (3 * t2 - 2 * t3) + m2 * (t3 - t2))
		end
	end
	table.insert(dense, points[#points])
	local path, carry = { dense[1] }, 0
	for i = 2, #dense do
		local from, to = dense[i - 1], dense[i]
		local long = (to - from).Magnitude
		while carry + long >= Race.STEP do
			local part = Race.STEP - carry
			from = from:Lerp(to, part / long)
			long -= part
			carry = 0
			table.insert(path, from)
		end
		carry += long
	end
	return path
end

local built: { [string]: Course } = {}
function Race.course(id: string): Course?
	local def = Race.ById[id]
	if not def then
		return nil
	end
	if built[id] then
		return built[id]
	end
	local points, flat = {}, RacePaths[id]
	for i = 1, #flat, 2 do
		table.insert(points, v(flat[i] + (def.world - 1) * Config.WORLD_GAP, 0, flat[i + 1]))
	end
	local path = Race.curve(points)
	local length = (#path - 1) * Race.STEP
	local function frame(index: number): CFrame
		local at = path[index]
		local from, to = path[math.max(1, index - 1)], path[math.min(#path, index + 1)]
		return CFrame.lookAt(v(at.X, Race.Y, at.Z), v(at.X, Race.Y, at.Z) + (to - from) * v(1, 0, 1))
	end
	local rings, orbs = {}, {}
	local count = math.max(2, math.floor(length / Race.GAP + 0.5))
	for i = 1, count do
		local index = math.clamp(math.floor(i / count * (#path - 1) + 1.5), 1, #path)
		rings[i] = frame(index)
		if i % 3 ~= 0 and i < count then -- orbs lie beside the line, on alternating sides
			local middle = frame(math.clamp(math.floor((i + 0.5) / count * (#path - 1) + 1.5), 1, #path))
			local spot = (middle * CFrame.new((if i % 2 == 0 then 1 else -1) * 9, 4.4, 0)).Position
			table.insert(orbs, spot)
		end
	end
	local medals = {}
	for i, medal in Race.MEDALS do
		medals[i] = math.floor(length / Race.SPEED * medal.pace * 10 + 0.5) / 10
	end
	local course = { def = def, path = path, length = length, rings = rings, orbs = orbs, start = frame(1), medals = medals }
	built[id] = course
	return course
end

function Race.speed(boardId: string): number
	local board = Boards.ById[boardId]
	return Race.SPEED + (if board then (board.speed - Boards.List[1].speed) * Race.BOARD_BONUS else 0)
end
-- 0 is no medal, 4 the comet
function Race.medal(course: Course, seconds: number): number
	local best = 0
	for i, limit in course.medals do
		if seconds <= limit then
			best = i
		end
	end
	return best
end
function Race.unlocked(def: Def, bestZone: number): boolean
	return def.world == 1 or bestZone > (def.world - 1) * Config.PER_WORLD
end
function Race.medalGems(def: Def, medal: number): number
	return Race.MEDALS[medal].gems * def.world * (1 + def.kind)
end
function Race.finishGems(def: Def): number
	return (4 + def.world * 4) * ({ 1, 2, 3 })[def.kind]
end
function Race.count(races: { [string]: any }, medal: number): number -- courses with at least this medal
	local n = 0
	for id, entry in races do
		n += if Race.ById[id] and (entry.m or 0) >= medal then 1 else 0
	end
	return n
end
function Race.total(races: { [string]: any }): number -- every medal counts: a gold is worth three
	local n = 0
	for id, entry in races do
		n += if Race.ById[id] then entry.m or 0 else 0
	end
	return n
end
return Race
