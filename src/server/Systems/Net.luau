--!strict
-- Creates every remote and puts a per-player rate limit in front of every handler.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local Net = {}
local folder = Instance.new("Folder")
folder.Name = "Remotes"
local events: { [string]: RemoteEvent } = {}
local buckets: { [Player]: { [string]: { tokens: number, last: number } } } = {}

local function make(name: string)
	local remote = Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = folder
	events[name] = remote
end
for name in Remotes.ToServer :: any do
	make(name)
end
for _, name in Remotes.ToClient do
	make(name)
end
folder.Parent = ReplicatedStorage

local function allow(player: Player, name: string): boolean
	local limit = (Remotes.ToServer :: any)[name]
	local mine = buckets[player]
	if not mine then
		mine = {}
		buckets[player] = mine
	end
	local now = os.clock()
	local bucket = mine[name]
	if not bucket then
		bucket = { tokens = limit.burst, last = now }
		mine[name] = bucket
	end
	bucket.tokens = math.min(limit.burst, bucket.tokens + (now - bucket.last) * limit.rate)
	bucket.last = now
	if bucket.tokens < 1 then
		return false
	end
	bucket.tokens -= 1
	return true
end

function Net.on(name: string, handler: (Player, ...unknown) -> ())
	events[name].OnServerEvent:Connect(function(player: Player, ...: unknown)
		if player.Parent == Players and allow(player, name) then
			handler(player, ...)
		end
	end)
end
function Net.send(player: Player, name: string, ...: any)
	events[name]:FireClient(player, ...)
end
function Net.sendAll(name: string, ...: any)
	events[name]:FireAllClients(...)
end
-- style: "info" | "good" | "bad" | "epic"
function Net.notify(player: Player, text: string, style: string?)
	events.Notify:FireClient(player, text, style or "info")
end
function Net.notifyAll(text: string, style: string?)
	events.Notify:FireAllClients(text, style or "info")
end

-- Returns a safe integer in [min, max], or nil if the client sent anything else.
function Net.int(value: unknown, min: number, max: number): number?
	if typeof(value) ~= "number" or value ~= value or value ~= math.floor(value) or value < min or value > max then
		return nil
	end
	return value
end
function Net.str(value: unknown, maxLength: number): string?
	if typeof(value) ~= "string" or #value > maxLength then
		return nil
	end
	return value
end

function Net.init()
	Players.PlayerRemoving:Connect(function(player)
		task.defer(function()
			buckets[player] = nil
		end)
	end)
end

return Net
