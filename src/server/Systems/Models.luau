--!strict
-- Hands out the packed 3D models one by one, so that nobody has to download all of them before playing.
-- They are made by tools/sculpt (tools/map for the scenery) and unpacked in src/client/Controllers/Meshes.luau.
local EncodingService = game:GetService("EncodingService")
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local Net = require(script.Parent.Net)

local Models = {}
local TRIES = 3 -- how often one player may ask for the same model
local holders: { [string]: StringValue } = {}
local packs: { [string]: buffer } = {}
local asked: { [Player]: { [string]: number } } = {}

local function unpackText(holder: StringValue): buffer
	local text = holder.Value
	for i = 1, #holder:GetChildren() do -- long ones continue in children
		text ..= (holder:FindFirstChild(tostring(i)) :: StringValue).Value
	end
	return EncodingService:Base64Decode(buffer.fromstring(text))
end

function Models.init()
	for _, name in { "Meshes", "Looks" } do -- pets and monsters; everything that stands on the map
		local folder = ServerStorage:FindFirstChild(name)
		for _, holder in if folder then folder:GetChildren() else {} do
			holders[holder.Name] = holder :: StringValue
		end
	end
	Players.PlayerRemoving:Connect(function(player)
		asked[player] = nil
	end)
	Net.on("Want", function(player, list)
		if typeof(list) ~= "table" then
			return
		end
		local mine = asked[player] or {}
		asked[player] = mine
		for i = 1, math.min(#list, 8) do
			local key = Net.str((list :: any)[i], 60)
			local holder = key and holders[key]
			if key and holder and (mine[key] or 0) < TRIES then
				mine[key] = (mine[key] or 0) + 1
				local data = packs[key]
				if not data then
					data = unpackText(holder)
					packs[key] = data
				end
				Net.send(player, "Model", key, data)
			end
		end
	end)
end

return Models
