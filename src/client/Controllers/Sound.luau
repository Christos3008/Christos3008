-- Interface and hit sounds. These use files that ship with Roblox; swap in your own ids for a unique feel.
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local State = require(script.Parent.State)

local Sound = {}
local LIST = {
	click = { "rbxasset://sounds/clickfast.wav", 0.4, 1.1 },
	open = { "rbxasset://sounds/pageturn.wav", 0.4, 1.2 },
	coin = { "rbxasset://sounds/electronicpingshort.wav", 0.12, 1.7 },
	hit = { "rbxasset://sounds/snap.mp3", 0.2, 1.3 },
	shatter = { "rbxasset://sounds/flashbulb.wav", 0.25, 1.4 },
	good = { "rbxasset://sounds/electronicpingshort.wav", 0.45, 1.2 },
	bad = { "rbxasset://sounds/bass.wav", 0.4, 0.8 },
	epic = { "rbxasset://sounds/victory.wav", 0.4, 1.15 },
	tick = { "rbxasset://sounds/clickfast.wav", 0.16, 1.9 },
	swoosh = { "rbxasset://sounds/swoosh.wav", 0.35, 1 },
	pop = { "rbxasset://sounds/electronicpingshort.wav", 0.2, 1.45 },
	rise = { "rbxasset://sounds/bass.wav", 0.35, 1.3 },
	boom = { "rbxasset://sounds/collide.wav", 0.9, 0.5 },
}
local sounds = {}
local last = {}

function Sound.play(name)
	local def = LIST[name]
	if not def or (State.profile and not State.profile.settings.sfx) or os.clock() - (last[name] or 0) < 0.05 then
		return
	end
	last[name] = os.clock()
	local sound = sounds[name]
	if not sound then
		sound = Instance.new("Sound")
		sound.Name = name
		sound.SoundId = def[1]
		sound.Volume = def[2]
		sound.Parent = SoundService
		sounds[name] = sound
	end
	sound.PlaybackSpeed = def[3] * (0.94 + math.random() * 0.12)
	sound:Play()
end

-- Background music: one track per world, from the ids in Config.Music. 0 means none.
function Sound.hasMusic()
	for _, id in Config.Music do
		if id ~= 0 then
			return true
		end
	end
	return false
end
local music, track = nil, 0
function Sound.music(world)
	track = world or track
	local id = Config.Music[track] or 0
	if not Sound.hasMusic() then
		return
	end
	if not music then
		music = Instance.new("Sound")
		music.Name, music.Looped, music.Volume = "Music", true, 0.25
		music.Parent = SoundService
	end
	local wanted = if id ~= 0 then `rbxassetid://{id}` else ""
	if music.SoundId ~= wanted then
		music.SoundId = wanted
	end
	music.Playing = wanted ~= "" and State.profile.settings.music
end
function Sound.start()
	State.watch({ "settings" }, function()
		Sound.music()
	end)
end

return Sound
