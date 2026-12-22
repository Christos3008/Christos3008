--!strict
-- A mailbox for things players buy for each other. A gift is first written to the receiver's mailbox and only then
-- confirmed to Roblox, so it can't get lost if someone leaves. Every gift has an id and is opened at most once.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local Data = require(script.Parent.Data)

export type Gift = { id: string, key: string, from: string }
local Gifts = {}
local STORE_NAME = "Gifts_v1"
local REMEMBER = 100

-- Set by Store: gives the item to the player.
Gifts.open = function(_player: Player, _profile: any, _gift: Gift) end

local function accept(player: Player, profile: any, gift: Gift): boolean
	if table.find(profile.giftsOpened, gift.id) then
		return false
	end
	table.insert(profile.giftsOpened, gift.id)
	if #profile.giftsOpened > REMEMBER then
		table.remove(profile.giftsOpened, 1)
	end
	Gifts.open(player, profile, gift)
	return true
end

-- Opens everything in the player's mailbox, then clears what was opened once that is safely saved.
function Gifts.collect(player: Player)
	if not Data.isLive() then
		return
	end
	local store = DataStoreService:GetDataStore(STORE_NAME)
	local key = tostring(player.UserId)
	local ok, box = pcall(function()
		return store:GetAsync(key)
	end)
	local profile = Data.get(player)
	if not ok or not box or #box == 0 or not profile then
		return
	end
	local opened: { [string]: boolean } = {}
	for _, gift in box do
		accept(player, profile, gift)
		opened[gift.id] = true
	end
	if Data.saveAndWait(player) then
		pcall(function()
			store:UpdateAsync(key, function(old: any)
				local rest = {}
				for _, gift in old or {} do
					if not opened[gift.id] then
						table.insert(rest, gift)
					end
				end
				return rest
			end)
		end)
	end
end

-- Returns true once the gift is safe.
function Gifts.send(userId: number, gift: Gift): boolean
	local receiver = Players:GetPlayerByUserId(userId)
	if not Data.isLive() then -- Studio without saving
		local profile = receiver and Data.get(receiver)
		return profile ~= nil and (accept(receiver :: Player, profile, gift) or true)
	end
	local ok = pcall(function()
		DataStoreService:GetDataStore(STORE_NAME):UpdateAsync(tostring(userId), function(old: any)
			local box = old or {}
			for _, entry in box do
				if entry.id == gift.id then
					return nil -- already there from an earlier try
				end
			end
			table.insert(box, gift)
			return box
		end)
	end)
	if ok and receiver then
		task.spawn(Gifts.collect, receiver)
	end
	return ok
end

function Gifts.init()
	Data.onLoaded(function(player)
		task.spawn(Gifts.collect, player)
	end)
end

return Gifts
