--!strict
-- Where the lost stars are: "12_3" is the third star of island 12, "i2_17" the one on the seventeenth wild isle of world 2.
local Config = require(script.Parent.Config)
local Landscape = require(script.Parent.Landscape)

export type Star = { id: string, zone: number, world: number, position: Vector3 }
local LostStars = {
	List = {} :: { Star },
	ById = {} :: { [string]: Star },
	REACH = 9,
	STEP = 15, -- every this many stars: Star Tokens and luck, forever
	STEP_LUCK = 0.03,
	STEP_TOKENS = 2,
}
local function add(id: string, zone: number, world: number, x: number, z: number)
	local star = { id = id, zone = zone, world = world, position = Vector3.new(x, (Landscape.height(x, z) or Landscape.WATER_LEVEL) + 4, z) }
	table.insert(LostStars.List, star)
	LostStars.ById[id] = star
end
for zone in Config.Zones do
	for index = 1, 3 do
		local spot = Config.starSpot(zone, index)
		add(`{zone}_{index}`, zone, Config.worldOf(zone), spot.X, spot.Z)
	end
end
local counts: { [number]: number } = {}
for _, isle in Landscape.Isles do
	counts[isle.world] = (counts[isle.world] or 0) + 1
	add(`i{isle.world}_{counts[isle.world]}`, 0, isle.world, isle.center.X, isle.center.Z)
end
LostStars.COUNT = #LostStars.List

function LostStars.gems(star: Star): number
	return if star.zone > 0 then 10 + star.zone * 3 else 25 + star.world * 25
end
function LostStars.found(lost: { [string]: any }): number
	local n = 0
	for id in lost do
		n += if LostStars.ById[id] then 1 else 0
	end
	return n
end
return LostStars
