-- Local copy of the player's profile. Read-only: the server decides everything.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)

local State = { profile = nil }
local player = Players.LocalPlayer
local remotes
local listeners = {}

function State.fire(name, ...)
	remotes[name]:FireServer(...)
end
function State.on(name, handler)
	return remotes:WaitForChild(name).OnClientEvent:Connect(handler)
end
-- Calls handler(changedKeys) now and whenever one of the listed keys changes. "*" listens to everything.
function State.watch(keys, handler)
	table.insert(listeners, { keys = keys, handler = handler })
	if State.profile then
		handler()
	end
end
local function notify(changed)
	for _, listener in listeners do
		for _, key in listener.keys do
			if key == "*" or changed == nil or changed[key] then
				task.spawn(listener.handler)
				break
			end
		end
	end
end

function State.connect()
	remotes = ReplicatedStorage:WaitForChild("Remotes")
	State.on("State", function(message)
		if message.full then
			State.profile = message.full
			notify(nil)
		elseif State.profile then
			local changed = {}
			for key, value in message.set do
				State.profile[key] = value
				changed[key] = true
			end
			for uid, pet in message.pets do
				State.profile.pets[uid] = pet or nil
				changed.pets = true
			end
			notify(changed)
		end
	end)
	State.fire("Ready")
end
function State.waitUntilReady()
	local waited = 0
	while not State.profile do
		waited += task.wait(0.1)
		if waited > 4 then
			waited = 0
			State.fire("Ready")
		end
	end
end

-- Server time, because a phone's own clock can be minutes off.
function State.now()
	return math.floor(workspace:GetServerTimeNow())
end
function State.weather()
	return Config.Weather[workspace:GetAttribute("Weather") or 0]
end
function State.stats()
	local passes = {}
	for _, pass in Catalog.Passes do
		passes[pass.key] = player:GetAttribute(`Pass_{pass.key}`) == true
	end
	return Formulas.stats(State.profile, {
		passes = passes,
		weather = State.weather(),
		now = State.now(),
		serverLuck = (workspace:GetAttribute("ServerLuckEnds") or 0) > State.now(),
		serverCoins = (workspace:GetAttribute("ServerCoinsEnds") or 0) > State.now(),
		premium = player:GetAttribute("Subscriber") == true,
		club = player:GetAttribute("Club") == true,
		friends = player:GetAttribute("Friends"),
	})
end
function State.petCount()
	local n = 0
	for _ in State.profile.pets do
		n += 1
	end
	return n
end

return State
