-- All sound: layered effects, rarity stings, the ambience of each island and music that crossfades between worlds.
-- Every effect names a sound from the Roblox library and one that ships with Roblox in case the first can't load.
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Config = require(ReplicatedStorage.Shared.Config)
local State = require(script.Parent.State)

local Sound = {}
local PING, CLICK, SNAP, BASS = "electronicpingshort.wav", "clickfast.wav", "snap.mp3", "bass.wav"
local SWOOSH, VICTORY, FLASH, CRASH, PAGE = "swoosh.wav", "victory.wav", "flashbulb.wav", "collide.wav", "pageturn.wav"

-- name = { layers = { { id, fallback, volume, speed, stop after (seconds) } }, vary = pitch spread, gap = seconds }
local LIST = {
	-- menus
	hover = { layers = { { 10066931761, CLICK, 0.16, 1.1 } }, vary = 0.04, gap = 0.04 },
	click = { layers = { { 10066968815, CLICK, 0.5, 1 } }, vary = 0.05 },
	open = { layers = { { 9126228631, PAGE, 0.3, 1.15 }, { 10066931761, CLICK, 0.25, 0.8 } } },
	close = { layers = { { 9126228631, PAGE, 0.2, 0.9 } } },
	tab = { layers = { { 10066968815, CLICK, 0.35, 1.25 } } },
	purchase = { layers = { { 10066947742, PING, 0.6, 1 }, { 9126072433, PING, 0.25, 1 } } },
	bad = { layers = { { 9126084837, BASS, 0.35, 0.75, 0.5 } } },
	good = { layers = { { 9126073011, PING, 0.4, 1 } } },
	epic = { layers = { { 9126072433, VICTORY, 0.45, 1 }, { 9126073011, PING, 0.3, 1.33 } } },
	-- rolling
	tick = { layers = { { 10066931761, CLICK, 0.22, 1.4 } }, vary = 0, gap = 0.03 },
	pop = { layers = { { 9113263649, PING, 0.3, 1.15 } }, vary = 0.1 },
	rise = { layers = { { 9113081793, SWOOSH, 0.55, 2.2 } }, gap = 0.5 },
	charge = { layers = { { 9116420445, BASS, 0.5, 1.1 } }, gap = 0.5 },
	swoosh = { layers = { { 12222200, SWOOSH, 0.3, 1 } } },
	-- fighting
	hit = { layers = { { 9113511616, SNAP, 0.2, 1.25, 0.35 } }, vary = 0.14, gap = 0.06 },
	crit = { layers = { { 9117969687, SNAP, 0.4, 1.1, 0.6 }, { 9113964719, CRASH, 0.2, 1 } }, vary = 0.08 },
	shatter = { layers = { { 9113263649, FLASH, 0.3, 0.85 }, { 9120591135, FLASH, 0.12, 1.3 } }, vary = 0.12, gap = 0.08 },
	coin = { layers = { { 9126073011, PING, 0.12, 1.5, 0.4 } }, vary = 0, gap = 0.05 },
	gem = { layers = { { 9126073011, PING, 0.25, 2, 0.6 }, { 9126072433, PING, 0.12, 1.6, 0.6 } }, vary = 0.03 },
	-- the world
	unlock = { layers = { { 9119219346, VICTORY, 0.4, 1 }, { 9116384799, SWOOSH, 0.5, 1 } } },
	chest = { layers = { { 9120907213, SNAP, 0.4, 0.9 }, { 9116397511, VICTORY, 0.5, 1, 3 } } },
	build = { layers = { { 9120907213, SNAP, 0.5, 1 }, { 9113964719, CRASH, 0.25, 0.8, 0.5 } } },
	portal = { layers = { { 9126232612, SWOOSH, 0.55, 0.8 }, { 9116384799, SWOOSH, 0.35, 0.8 } } },
	giant = { layers = { { 9113804436, BASS, 0.5, 0.6, 3 }, { 9125402735, CRASH, 0.6, 0.8 } } },
	boom = { layers = { { 9120705982, CRASH, 0.7, 1 }, { 9125402735, CRASH, 0.5, 0.9 } } },
	falling = { layers = { { 12222095, SWOOSH, 0.6, 0.6 }, { 9114440738, SWOOSH, 0.5, 0.7 } } },
	rocks = { layers = { { 9118627630, CRASH, 0.5, 1 } } },
	thunder = { layers = { { 9120019553, CRASH, 0.5, 1, 9 }, { 9126069842, FLASH, 0.25, 1 } } },
	splash = { layers = { { 9120584388, FLASH, 0.35, 1.2, 1.4 } }, vary = 0.15 },
	reel = { layers = { { 9126065684, CLICK, 0.2, 1.3, 0.3 } }, gap = 0.1 },
	jackpot = { layers = { { 9119219346, VICTORY, 0.6, 1 }, { 9112766203, VICTORY, 0.3, 1, 4 } } },
}
-- one sting per tier, each bigger than the last
local STINGS = {
	{ "pop" },
	{ "pop", "gem" },
	{ "good" },
	{ "good", "gem" },
	{ "epic" },
	{ "epic", "unlock" },
	{ "epic", "jackpot" },
	{ "epic", "jackpot", "boom" },
}

-- What an island sounds like when nobody does anything: { id, volume, speed }, up to two of them.
local WIND, FOREST, BIRDS, RAIN = 9116258071, 9112781510, 9112742473, 9112854440
local EERIE, SPACE, EAST, HUM = 9112775175, 9125351660, 9125515917, 9116386540
local BEDS = {
	town = { { BIRDS, 0.16, 1 }, { WIND, 0.1, 0.8 } },
	meadow = { { FOREST, 0.24, 1 }, { WIND, 0.08, 0.9 } },
	shore = { { WIND, 0.2, 0.7 }, { BIRDS, 0.08, 1 } },
	desert = { { WIND, 0.22, 0.55 } },
	snow = { { WIND, 0.26, 0.75 } },
	fire = { { HUM, 0.12, 0.5 }, { WIND, 0.12, 0.5 } },
	swamp = { { RAIN, 0.14, 0.8 }, { FOREST, 0.12, 0.8 } },
	magic = { { HUM, 0.1, 1 }, { SPACE, 0.12, 1 } },
	storm = { { RAIN, 0.3, 1 }, { WIND, 0.24, 1.1 } },
	eerie = { { EERIE, 0.22, 1 }, { WIND, 0.1, 0.6 } },
	city = { { HUM, 0.1, 0.8 } },
	space = { { SPACE, 0.24, 1 } },
	east = { { EAST, 0.16, 1 }, { BIRDS, 0.1, 1 } },
}
local ZONE_BEDS = {
	"meadow",
	"shore",
	"desert",
	"snow",
	"fire",
	"swamp",
	"magic",
	"town",
	"storm",
	"eerie",
	"city",
	"space",
	"east",
	"meadow",
	"shore",
	"town",
	"city",
	"meadow",
	"town",
	"east",
	"shore",
	"magic",
	"swamp",
	"fire",
	"space",
	"desert",
	"magic",
	"town",
	"town",
	"snow",
	"desert",
	"eerie",
	"desert",
	"shore",
	"city",
	"space",
}

local groups = {}
local built = {} -- [name] = { Sound }
local last = {}
local function group(name, volume)
	local g = Instance.new("SoundGroup")
	g.Name, g.Volume = `{name}Group`, volume
	g.Parent = SoundService
	groups[name] = g
	return g
end

-- A sound from the library; if it can't be loaded it quietly becomes the one that ships with Roblox.
local waiting = {}
local function newSound(id, fallback, volume, speed, groupName)
	local sound = Instance.new("Sound")
	sound.SoundId = `rbxassetid://{id}`
	sound.Volume = volume
	sound.PlaybackSpeed = speed
	sound.SoundGroup = groups[groupName]
	table.insert(waiting, { sound = sound, fallback = fallback })
	return sound
end
local function preload()
	while true do
		local batch = waiting
		waiting = {}
		if #batch > 0 then
			local list, fallbackOf = {}, {}
			for _, entry in batch do
				table.insert(list, entry.sound)
				fallbackOf[entry.sound.SoundId] = entry.fallback
			end
			pcall(function()
				ContentProvider:PreloadAsync(list, function(content, status)
					if status == Enum.AssetFetchStatus.Failure or status == Enum.AssetFetchStatus.TimedOut then
						for _, sound in list do
							if sound.SoundId == content then
								sound.SoundId = if fallbackOf[content] then `rbxasset://sounds/{fallbackOf[content]}` else ""
							end
						end
					end
				end)
			end)
		end
		task.wait(1)
	end
end

local function layersOf(name)
	local def = LIST[name]
	local list = built[name]
	if def and not list then
		list = {}
		for index, layer in def.layers do
			local sound = newSound(layer[1], layer[2], layer[3], layer[4], "Effects")
			sound.Name = `{name}{index}`
			sound.Parent = SoundService
			list[index] = sound
		end
		built[name] = list
	end
	return def, list
end

-- pitch: how much higher or lower than usual, 1 is unchanged
function Sound.play(name, pitch, volume)
	local def, list = layersOf(name)
	if not def or State.profile and State.profile.settings.sfx == false or os.clock() - (last[name] or 0) < (def.gap or 0.05) then
		return
	end
	last[name] = os.clock()
	local vary = def.vary or 0.03
	local shift = (pitch or 1) * (1 - vary + math.random() * vary * 2)
	for index, sound in list do
		local layer = def.layers[index]
		sound.PlaybackSpeed = layer[4] * shift
		sound.Volume = layer[3] * (volume or 1)
		sound.TimePosition = 0
		sound:Play()
		if layer[5] then
			local started = last[name]
			task.delay(layer[5], function()
				if last[name] == started then
					sound:Stop()
				end
			end)
		end
	end
end
-- a sound that comes from somewhere in the world
function Sound.at(name, parent, pitch)
	local def = LIST[name]
	if not def or not State.profile or State.profile.settings.sfx == false then
		return
	end
	for _, layer in def.layers do
		local sound = newSound(layer[1], layer[2], layer[3] * 1.4, layer[4] * (pitch or 1) * (0.95 + math.random() * 0.1), "Effects")
		sound.RollOffMode = Enum.RollOffMode.InverseTapered
		sound.RollOffMinDistance, sound.RollOffMaxDistance = 14, 130
		sound.PlayOnRemove = false
		sound.Parent = parent
		sound:Play()
		task.delay(layer[5] or 4, sound.Destroy, sound)
	end
end

-- coins ring higher and higher while they keep coming
local combo, comboAt = 0, 0
function Sound.coin()
	combo = if os.clock() - comboAt < 1.6 then math.min(combo + 1, 14) else 0
	comboAt = os.clock()
	local scale = { 0, 2, 4, 7, 9 } -- pentatonic, so it always sounds right
	Sound.play("coin", 2 ^ ((scale[combo % 5 + 1] + 12 * (combo // 5)) / 12 * 0.75))
end
function Sound.reveal(tier)
	for _, name in STINGS[math.clamp(tier, 1, #STINGS)] do
		Sound.play(name)
	end
	if tier >= 5 then
		Sound.duck(1.6 + tier * 0.3)
	end
end

-- music and ambience -----------------------------------------------------------------
local FADE = TweenInfo.new(2.4, Enum.EasingStyle.Sine)
local MUSIC_VOLUME = 0.32
local ducked = 0
local world, zone, boss = 1, 0, false
local track = nil -- { sound, name }
local position = {} -- [playlist] = index of the next song
function Sound.hasMusic()
	return #Config.Music[1] > 0
end
-- music steps back for a moment while something big happens
function Sound.duck(seconds)
	local g = groups.Music
	if not g then
		return
	end
	ducked = math.max(ducked, os.clock() + seconds)
	TweenService:Create(g, TweenInfo.new(0.3), { Volume = 0.25 }):Play()
end

local function playNext(name, list)
	local index = (position[name] or 0) % #list + 1
	position[name] = index
	local old = track
	local sound = newSound(list[index], nil, 0, 1, "Music")
	sound.Name = "Music"
	sound.Parent = SoundService
	sound:Play()
	TweenService:Create(sound, FADE, { Volume = MUSIC_VOLUME }):Play()
	track = { sound = sound, name = name, started = os.clock() }
	if old then
		TweenService:Create(old.sound, FADE, { Volume = 0 }):Play()
		task.delay(2.5, old.sound.Destroy, old.sound)
	end
end
local function silence()
	if track then
		local old = track.sound
		track = nil
		TweenService:Create(old, FADE, { Volume = 0 }):Play()
		task.delay(2.5, old.Destroy, old)
	end
end
local function music()
	if not Sound.hasMusic() or State.profile.settings.music == false then
		silence()
		return
	end
	local fight = boss or world == 0 -- the Rift is world 0
	local name = if fight then "boss" else `world{world}`
	local list = if fight then Config.BossMusic else Config.Music[world]
	if #list == 0 then
		silence()
	elseif not track or track.name ~= name then
		playNext(name, list)
	else
		local sound = track.sound
		local age = os.clock() - track.started
		local over = sound.TimeLength > 0 and (sound.TimePosition > sound.TimeLength - 3 or not sound.IsPlaying)
		if age > 8 and (over or age > 20 and sound.TimeLength == 0) then -- finished, or it never loaded
			playNext(name, list)
		end
	end
end

local beds = {} -- [id] = { sound, volume }
local function ambience()
	local wanted = {}
	if State.profile.settings.sfx ~= false then
		for _, bed in BEDS[if world == 0 then "eerie" elseif zone > 0 then ZONE_BEDS[zone] elseif world == 1 then "town" elseif world == 2 then "east" else "space"] do
			wanted[bed[1]] = bed
		end
		local weather = State.weather()
		if weather and (weather.id == "Thunderstorm" or weather.id == "Rainbow Rain") then
			wanted[RAIN] = { RAIN, 0.3, 1 }
		end
	end
	for id, bed in wanted do
		if not beds[id] then
			local sound = newSound(id, nil, 0, bed[3], "Ambience")
			sound.Name, sound.Looped = "Ambience", true
			sound.Parent = SoundService
			sound:Play()
			beds[id] = { sound = sound, volume = -1 }
		end
		if beds[id].volume ~= bed[2] then
			beds[id].volume = bed[2]
			TweenService:Create(beds[id].sound, FADE, { Volume = bed[2], PlaybackSpeed = bed[3] }):Play()
		end
	end
	for id, entry in beds do
		if not wanted[id] and entry.volume ~= 0 then
			entry.volume = 0
			TweenService:Create(entry.sound, FADE, { Volume = 0 }):Play()
			task.delay(2.6, function()
				if entry.volume == 0 and beds[id] == entry then
					beds[id] = nil
					entry.sound:Destroy()
				end
			end)
		end
	end
end

-- called when the player reaches another place, or a giant is near
function Sound.place(newWorld, newZone)
	world, zone = newWorld, newZone
	if State.profile then
		ambience()
		music()
	end
end
function Sound.boss(fighting)
	if fighting ~= boss then
		boss = fighting
		music()
	end
end

group("Effects", 1)
group("Music", 1)
group("Ambience", 1)
do -- keep many sounds at once from getting harsh
	local limiter = Instance.new("CompressorSoundEffect")
	limiter.Threshold, limiter.Ratio, limiter.Attack, limiter.Release = -16, 6, 0.01, 0.15
	limiter.Parent = groups.Effects
end

function Sound.start()
	for name in LIST do -- ready before they are needed
		layersOf(name)
	end
	task.spawn(preload)
	State.watch({ "settings" }, function()
		ambience()
		music()
	end)
	local slow = 0
	RunService.Heartbeat:Connect(function(dt)
		slow += dt
		if slow < 0.5 then
			return
		end
		slow = 0
		music()
		if ducked > 0 and os.clock() > ducked then
			ducked = 0
			TweenService:Create(groups.Music, TweenInfo.new(1.2), { Volume = 1 }):Play()
		end
	end)
	workspace:GetAttributeChangedSignal("Weather"):Connect(ambience)
end

return Sound
