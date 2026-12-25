--!strict
-- Achievements: five tiers each, with gems for every tier and a title for the last one. Titles float over your head.
local Fish = require(script.Parent.Fish)
local LostStars = require(script.Parent.LostStars)

export type Award = {
	id: string,
	name: string,
	icon: string,
	text: string, -- %s is the goal
	goals: { number },
	title: string,
	color: Color3,
	tally: string?, -- counts this action (see Quests.track)
	value: ((any) -> number)?, -- or reads the profile
}
local rgb = Color3.fromRGB
local function count(map: { [any]: any }): number
	local n = 0
	for _ in map do
		n += 1
	end
	return n
end
local Awards = {}
Awards.GEMS = { 25, 75, 200, 500, 1_200 }
Awards.List = {
	{
		id = "rolls",
		name = "High Roller",
		icon = "dice",
		text = "Roll %s pets",
		goals = { 100, 2_500, 25_000, 100_000, 500_000 },
		title = "High Roller",
		color = rgb(255, 184, 32),
		value = function(p)
			return p.rolls
		end,
	},
	{
		id = "monsters",
		name = "Monster Masher",
		icon = "sword",
		text = "Beat %s monsters",
		goals = { 100, 2_500, 25_000, 100_000, 400_000 },
		title = "Monster Masher",
		color = rgb(255, 92, 92),
		value = function(p)
			return p.broken
		end,
	},
	{ id = "giants", name = "Giant Slayer", icon = "crown", text = "Help beat %s giants", goals = { 1, 10, 50, 150, 400 }, title = "Giant Slayer", color = rgb(255, 130, 60), tally = "boss" },
	{ id = "raids", name = "Rift Walker", icon = "swirl", text = "Win %s Rift Raids", goals = { 1, 5, 25, 75, 200 }, title = "Rift Walker", color = rgb(180, 90, 255), tally = "raid" },
	{ id = "races", name = "Speed Demon", icon = "flag", text = "Finish %s board races", goals = { 1, 10, 40, 120, 300 }, title = "Speed Demon", color = rgb(255, 214, 70), tally = "race" },
	{ id = "golden", name = "Gold Digger", icon = "coin", text = "Beat %s Golden monsters", goals = { 5, 50, 500, 2_500, 8_000 }, title = "Golden Touch", color = rgb(255, 214, 80), tally = "vault" },
	{ id = "meteor", name = "Stargazer", icon = "star", text = "Damage %s Titan Meteors", goals = { 1, 10, 50, 150, 400 }, title = "Meteor Breaker", color = rgb(255, 160, 90), tally = "meteor" },
	{
		id = "index",
		name = "Collector",
		icon = "book",
		text = "Discover %s pets",
		goals = { 10, 50, 120, 200, 290 },
		title = "Grand Collector",
		color = rgb(74, 218, 86),
		value = function(p)
			return count(p.index)
		end,
	},
	{
		id = "epic",
		name = "Lucky Streak",
		icon = "clover",
		text = "Roll %s Epic or better pets",
		goals = { 5, 100, 1_000, 5_000, 25_000 },
		title = "Born Lucky",
		color = rgb(110, 255, 130),
		tally = "epic",
	},
	{
		id = "legend",
		name = "Living Legend",
		icon = "crown",
		text = "Roll %s Legendary or better pets",
		goals = { 1, 10, 100, 500, 2_500 },
		title = "Living Legend",
		color = rgb(255, 184, 36),
		tally = "legendary",
	},
	{
		id = "secret",
		name = "Secret Keeper",
		icon = "lock",
		text = "Roll %s Secret or Divine pets",
		goals = { 1, 3, 10, 30, 100 },
		title = "Secret Keeper",
		color = rgb(80, 255, 214),
		tally = "secret",
	},
	{ id = "shiny", name = "Shiny Hunter", icon = "gem", text = "Roll %s Shiny pets", goals = { 5, 100, 1_000, 4_000, 20_000 }, title = "Shiny Hunter", color = rgb(150, 230, 255), tally = "shiny" },
	{ id = "rainbow", name = "Over the Rainbow", icon = "star", text = "Roll %s Rainbow pets", goals = { 1, 5, 25, 75, 200 }, title = "Rainbow Rider", color = rgb(255, 120, 220), tally = "rainbow" },
	{ id = "huge", name = "Think Big", icon = "arrow", text = "Roll %s Huge pets", goals = { 1, 5, 15, 40, 100 }, title = "Absolute Unit", color = rgb(255, 120, 70), tally = "huge" },
	{ id = "fuse", name = "Fusion Lab", icon = "paw", text = "Fuse %s times", goals = { 5, 100, 500, 2_000, 8_000 }, title = "Mad Scientist", color = rgb(255, 110, 190), tally = "fuse" },
	{ id = "enchant", name = "Enchanter", icon = "gem", text = "Enchant pets %s times", goals = { 1, 25, 100, 300, 1_000 }, title = "Archmage", color = rgb(190, 140, 255), tally = "enchant" },
	{ id = "fish", name = "Angler", icon = "fish", text = "Catch %s fish", goals = { 5, 50, 250, 1_000, 4_000 }, title = "Master Angler", color = rgb(70, 170, 255), tally = "fish" },
	{
		id = "fishkinds",
		name = "Marine Biologist",
		icon = "pearl",
		text = "Catch %s kinds of fish",
		goals = { 5, 20, 45, 75, 100 },
		title = "Ocean Sage",
		color = rgb(60, 230, 220),
		value = function(p)
			return Fish.found(p.fish)
		end,
	},
	{
		id = "lost",
		name = "Star Seeker",
		icon = "star",
		text = "Find %s lost stars",
		goals = { 3, 20, 60, 120, LostStars.COUNT },
		title = "Star Seeker",
		color = rgb(255, 240, 140),
		value = function(p)
			return LostStars.found(p.lost)
		end,
	},
	{ id = "trips", name = "Navigator", icon = "boat", text = "Welcome %s expeditions back", goals = { 1, 10, 50, 200, 600 }, title = "Admiral", color = rgb(90, 180, 255), tally = "trip" },
	{
		id = "cards",
		name = "Globetrotter",
		icon = "mail",
		text = "Collect %s postcards",
		goals = { 1, 6, 12, 18, 24 },
		title = "Globetrotter",
		color = rgb(255, 170, 120),
		value = function(p)
			return count(p.cards)
		end,
	},
	{
		id = "chests",
		name = "Treasure Hunter",
		icon = "bag",
		text = "Open %s hidden chests",
		goals = { 1, 6, 15, 25, 36 },
		title = "Treasure Hunter",
		color = rgb(230, 170, 90),
		value = function(p)
			return count(p.chests)
		end,
	},
	{
		id = "islands",
		name = "Explorer",
		icon = "island",
		text = "Reach island %s",
		goals = { 3, 8, 16, 26, 36 },
		title = "World Walker",
		color = rgb(24, 210, 202),
		value = function(p)
			return p.bestZone
		end,
	},
	{
		id = "rebirth",
		name = "Phoenix",
		icon = "star",
		text = "Rebirth %s times",
		goals = { 1, 5, 12, 22, 32 },
		title = "Reborn",
		color = rgb(168, 88, 255),
		value = function(p)
			return p.rebirths
		end,
	},
	{
		id = "machines",
		name = "Tycoon",
		icon = "factory",
		text = "Upgrade machines %s times",
		goals = { 10, 250, 1_500, 5_000, 15_000 },
		title = "Tycoon",
		color = rgb(255, 150, 60),
		tally = "machineLevel",
	},
	{
		id = "tap",
		name = "Busy Fingers",
		icon = "sword",
		text = "Tap monsters %s times",
		goals = { 50, 1_000, 5_000, 20_000, 60_000 },
		title = "Lightning Fingers",
		color = rgb(255, 240, 90),
		tally = "tap",
	},
	{
		id = "charms",
		name = "Charmed Life",
		icon = "charm",
		text = "Reach %s charm levels",
		goals = { 1, 10, 30, 60, 100 },
		title = "Charm Weaver",
		color = rgb(255, 110, 160),
		value = function(p)
			local n = 0
			for _, level in p.charms do
				n += level
			end
			return n
		end,
	},
} :: { Award }
Awards.ById = {} :: { [string]: Award }
for _, award in Awards.List do
	Awards.ById[award.id] = award
end
function Awards.value(profile: any, award: Award): number
	return if award.value then award.value(profile) else profile.tally[award.tally :: string] or 0
end
-- Is there something to claim?
function Awards.ready(profile: any, award: Award): boolean
	local goal = award.goals[(profile.awards[award.id] or 0) + 1]
	return goal ~= nil and Awards.value(profile, award) >= goal
end
return Awards
