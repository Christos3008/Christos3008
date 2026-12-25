--!strict
-- The Star Pass: 90 levels in three volumes. It never expires, and rewards can be claimed at any time.
-- Everyone gets the free rewards; the gold ones need that volume's pass. Nothing in it is random.
local Styles = require(script.Parent.Styles)

local StarPass = {}
StarPass.PER_VOLUME = 30
StarPass.Volumes = {
	{ key = "star1", name = "Stargazer", pet = "Stargazer Raccoon" },
	{ key = "star2", name = "Clockwork", pet = "Steam Walrus" },
	{ key = "star3", name = "Cosmos", pet = "Cosmic Koi" },
}
StarPass.MAX = StarPass.PER_VOLUME * #StarPass.Volumes
-- Stars per action. Every minute of playing also counts.
StarPass.Stars = { minute = 10, rainbowroll = 3, boss = 15, meteor = 40, raid = 25, race = 15, trip = 15, zone = 40, rebirth = 100, main = 60, daily = 100, streak = 100 }

function StarPass.needed(level: number): number -- stars to go from level to level + 1
	return 122 + 22 * level
end
function StarPass.volumeOf(level: number): number
	return math.clamp((level - 1) // StarPass.PER_VOLUME + 1, 1, #StarPass.Volumes)
end

export type Reward = { gems: number?, tokens: number?, potion: string?, style: string?, pet: string? }
local POTIONS = { "coins", "power" }
local Free: { Reward }, Gold: { Reward } = {}, {}
for level = 1, StarPass.MAX do
	local volume = StarPass.volumeOf(level)
	local step = (level - 1) % StarPass.PER_VOLUME + 1
	if step % 10 == 0 then
		Free[level] = { gems = 75 * volume, tokens = 2 * volume }
	elseif step % 5 == 0 then
		Free[level] = { tokens = volume }
	elseif step % 3 == 0 then
		Free[level] = { potion = POTIONS[step // 3 % 2 + 1] }
	else
		Free[level] = { gems = 15 * volume }
	end
	if step % 5 == 0 then
		Gold[level] = { tokens = 3 * volume }
	elseif step % 2 == 0 then
		Gold[level] = { potion = POTIONS[step // 2 % 2 + 1] }
	else
		Gold[level] = { gems = 60 * volume }
	end
end
for volume, def in StarPass.Volumes do
	local first = (volume - 1) * StarPass.PER_VOLUME
	Gold[first + StarPass.PER_VOLUME] = { pet = def.pet }
	local at = { 1, 15 }
	for _, style in Styles.List do
		if style.volume == volume then
			Gold[first + (table.remove(at, 1) :: number)] = { style = style.id }
		end
	end
end
StarPass.Free, StarPass.Gold = Free, Gold

-- How many gold rewards of a volume a player at this level may take.
function StarPass.goldOpen(level: number, volume: number): number
	return math.clamp(level - (volume - 1) * StarPass.PER_VOLUME, 0, StarPass.PER_VOLUME)
end
-- Rewards waiting to be claimed.
function StarPass.waiting(profile: any): number
	local star = profile.star
	local n = star.level - star.free
	for volume, def in StarPass.Volumes do
		if profile.bought[def.key] then
			n += StarPass.goldOpen(star.level, volume) - star.gold[volume]
		end
	end
	return n
end

return StarPass
