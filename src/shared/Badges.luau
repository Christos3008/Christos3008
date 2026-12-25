--!strict
-- Roblox badges for the big moments. Only five can be made for free per day, so the first five matter most.
-- `done` reads the saved profile, so a badge that is added later still reaches everyone who earned it long ago.
local Ids = require(script.Parent.Ids)
local LostStars = require(script.Parent.LostStars)

export type Badge = { key: string, name: string, text: string, done: (any) -> boolean }
local function tally(kind: string, goal: number): (any) -> boolean
	return function(profile)
		return (profile.tally[kind] or 0) >= goal
	end
end
local function island(zone: number): (any) -> boolean
	return function(profile)
		return profile.bestZone >= zone
	end
end
local Badges = {}
Badges.List = {
	{
		key = "welcome",
		name = "Welcome to Starfall Isles",
		text = "Play Starfall Isles for the first time.",
		done = function()
			return true
		end,
	},
	{ key = "coral", name = "Set Sail", text = "Unlock the second island, Coral Cove.", done = island(2) },
	{ key = "legendary", name = "Living Legend", text = "Roll a Legendary pet or better.", done = tally("legendary", 1) },
	{ key = "giant", name = "Giant Slayer", text = "Help beat a giant.", done = tally("boss", 1) },
	{
		key = "rebirth",
		name = "Reborn",
		text = "Rebirth for the first time.",
		done = function(profile)
			return profile.rebirths >= 1
		end,
	},
	{ key = "dream", name = "Dreamtide", text = "Reach the second world.", done = island(13) },
	{ key = "secret", name = "Keep It Secret", text = "Roll a Secret pet or better.", done = tally("secret", 1) },
	{ key = "raid", name = "Rift Walker", text = "Win a Rift Raid.", done = tally("raid", 1) },
	{ key = "race", name = "Finish Line", text = "Finish a board race.", done = tally("race", 1) },
	{ key = "angler", name = "Angler", text = "Catch 50 fish.", done = tally("fish", 50) },
	{ key = "beyond", name = "The Beyond", text = "Reach the third world.", done = island(25) },
	{ key = "genesis", name = "Genesis Core", text = "Reach the last island.", done = island(36) },
	{
		key = "collector",
		name = "Collector",
		text = "Discover 100 different pets.",
		done = function(profile)
			local n = 0
			for _ in profile.index do
				n += 1
			end
			return n >= 100
		end,
	},
	{ key = "huge", name = "Absolute Unit", text = "Roll a Huge pet.", done = tally("huge", 1) },
	{
		key = "stars",
		name = "Star Seeker",
		text = "Find every lost star.",
		done = function(profile)
			return LostStars.found(profile.lost) >= LostStars.COUNT
		end,
	},
} :: { Badge }
Badges.Ids = Ids.badges

return Badges
