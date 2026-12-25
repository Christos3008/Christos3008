-- Login streak, daily quests and playtime gifts.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Kit = require(script.Parent.Kit)
local State = require(script.Parent.State)

local RewardsPanel = {}
local C = Kit.Colors
local LEFT = Enum.TextXAlignment.Left

local FLASK = { coins = "potionCoins", luck = "potionLuck", power = "potionPower" }
-- A tile that shows a prize with its icons. Returns set(top, bottom, state): "ready", "done" or nil for later.
local function prizeTile(parent, reward, size, pos, onClick)
	local tile = Kit.button(parent, { name = "Prize", text = "", color = C.card, height = 17, size = size, pos = pos, radius = 18, onClick = onClick })
	local frame = tile.frame
	local top = Kit.label(frame, { name = "Top", height = 15, stroke = 2.4, size = UDim2.new(1, 0, 0, 20), pos = UDim2.fromOffset(0, 5), z = 4 })
	local shift = if reward.potion then -0.16 else 0
	Kit.icon(frame, "gem", { size = UDim2.fromOffset(60, 60), anchor = Vector2.new(0.5, 0.5), pos = UDim2.new(0.5 + shift, 0, 0.5, -6), z = 3 })
	if reward.potion then
		Kit.icon(frame, FLASK[reward.potion], { size = UDim2.fromOffset(52, 52), anchor = Vector2.new(0.5, 0.5), pos = UDim2.new(0.72, 0, 0.5, -4), z = 3 })
	end
	tile.label.Position = UDim2.new(0, 0, 1, -34)
	tile.label.Size = UDim2.new(1, 0, 0, 24)
	tile.label.ZIndex = 4
	local seal = Kit.make(
		"Frame",
		{ Name = "Seal", BackgroundColor3 = C.green, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -6), Size = UDim2.fromOffset(46, 46), Visible = false, ZIndex = 5 },
		frame
	)
	Kit.corner(seal, 23)
	Kit.stroke(seal, 3, Kit.deep(C.green, 0.8))
	Kit.shade(seal)
	Kit.label(seal, { text = "✓", height = 32 })
	return function(title, text, state)
		top.Text = title
		tile.set(text, true, if state == "ready" then C.green elseif state == "done" then C.cardDark else C.card)
		seal.Visible = state == "done"
	end
end

function RewardsPanel.start()
	local player = Players.LocalPlayer
	local panel = Kit.panel("Rewards", { title = "Rewards", icon = "gift", color = C.red, size = UDim2.fromOffset(1010, 580) })
	local updates = {}

	Kit.label(panel.body, { text = "Daily login", height = 20, size = UDim2.fromOffset(300, 24), pos = UDim2.fromOffset(4, 0), align = LEFT })
	for day, reward in Config.DailyRewards do
		local set = prizeTile(panel.body, reward, UDim2.fromOffset(130, 112), UDim2.fromOffset(4 + (day - 1) * 139, 27), function()
			State.fire("ClaimStreak")
		end)
		table.insert(updates, function()
			local streak = State.profile.streak
			local today = State.now() // 86400
			local alive = streak.day >= today - 1
			local ready = streak.day < today
			local done = if alive then (streak.count - 1) % 7 + 1 else 0
			if ready and done == 7 then
				done = 0
			end
			local isNext = ready and day == done + 1
			set(`Day {day}`, if isNext then "CLAIM" else `+{reward.gems}`, if isNext then "ready" elseif day <= done then "done" else nil)
		end)
	end

	Kit.label(panel.body, { text = "Daily quests", height = 20, size = UDim2.fromOffset(300, 24), pos = UDim2.fromOffset(4, 146), align = LEFT })
	for slot = 1, 3 do
		local row = Kit.card(panel.body, { size = UDim2.new(1, -4, 0, 50), pos = UDim2.fromOffset(4, 173 + (slot - 1) * 57) })
		local text = Kit.label(row, { height = 18, size = UDim2.fromOffset(410, 50), pos = UDim2.fromOffset(14, 0), align = LEFT })
		local bar = Kit.bar(row, { size = UDim2.fromOffset(320, 24), pos = UDim2.fromOffset(440, 13) })
		local button = Kit.button(row, {
			text = "",
			height = 17,
			icon = "gem",
			size = UDim2.fromOffset(150, 40),
			pos = UDim2.new(1, -158, 0, 5),
			onClick = function()
				State.fire("ClaimDaily", slot)
			end,
		})
		table.insert(updates, function()
			local entry = State.profile.daily.quests[slot]
			local def = entry and Config.DailyQuests[entry.id]
			if def then
				text.Text = string.format(def.text, def.goal)
				bar.set(entry.progress / def.goal, `{math.floor(entry.progress)} / {def.goal}`)
				button.set(if entry.claimed then "Claimed" else `+{def.gems}`, not entry.claimed and entry.progress >= def.goal)
			end
		end)
	end

	Kit.label(panel.body, { text = "Playtime gifts", height = 20, size = UDim2.fromOffset(300, 24), pos = UDim2.fromOffset(4, 348), align = LEFT })
	for slot, gift in Config.Gifts do
		local set = prizeTile(panel.body, gift, UDim2.fromOffset(101, 108), UDim2.fromOffset(4 + (slot - 1) * 109, 376), function()
			State.fire("ClaimGift", slot)
		end)
		table.insert(updates, function()
			local left = gift.minutes * 60 - (State.now() - (player:GetAttribute("JoinedAt") or State.now()))
			local open = player:GetAttribute(`Gift{slot}`)
			set(
				if open or left <= 0 then `Gift {slot}` else Format.time(left),
				if open then "" elseif left <= 0 then "OPEN" else `+{gift.gems}`,
				if open then "done" elseif left <= 0 then "ready" else nil
			)
		end)
	end

	local function refresh()
		for _, update in updates do
			update()
		end
	end
	panel.onOpen = refresh
	State.watch({ "daily", "streak" }, refresh)
	while true do
		task.wait(1)
		if panel.isOpen then
			refresh()
		end
	end
end

return RewardsPanel
