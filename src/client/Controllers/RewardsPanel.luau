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

local function rewardText(reward)
	return `+{reward.gems} 💎` .. (if reward.potion then ` {Config.Potions[reward.potion].icon}` else "")
end

function RewardsPanel.start()
	local player = Players.LocalPlayer
	local panel = Kit.panel("Rewards", { title = "Rewards", icon = "gift", color = C.red, size = UDim2.fromOffset(1010, 580) })
	local updates = {}

	Kit.label(panel.body, { text = "Daily login", height = 20, size = UDim2.fromOffset(300, 24), pos = UDim2.fromOffset(4, 0), align = LEFT })
	for day, reward in Config.DailyRewards do
		local card = Kit.button(panel.body, {
			text = "",
			color = C.card,
			height = 16,
			size = UDim2.fromOffset(130, 92),
			pos = UDim2.fromOffset(4 + (day - 1) * 139, 30),
			onClick = function()
				State.fire("ClaimStreak")
			end,
		})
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
			card.set(`Day {day}\n{rewardText(reward)}{if day <= done then "\n✔" elseif isNext then "\nCLAIM" else ""}`, true, if isNext then C.green elseif day <= done then C.grey else C.card)
		end)
	end

	Kit.label(panel.body, { text = "Daily quests", height = 20, size = UDim2.fromOffset(300, 24), pos = UDim2.fromOffset(4, 136), align = LEFT })
	for slot = 1, 3 do
		local row = Kit.card(panel.body, { size = UDim2.new(1, -4, 0, 54), pos = UDim2.fromOffset(4, 166 + (slot - 1) * 62) })
		local text = Kit.label(row, { height = 18, size = UDim2.fromOffset(410, 54), pos = UDim2.fromOffset(14, 0), align = LEFT })
		local bar = Kit.bar(row, { size = UDim2.fromOffset(320, 24), pos = UDim2.fromOffset(440, 15) })
		local button = Kit.button(row, {
			text = "",
			height = 17,
			size = UDim2.fromOffset(170, 40),
			pos = UDim2.new(1, -180, 0, 7),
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
				button.set(if entry.claimed then "Claimed" else rewardText(def), not entry.claimed and entry.progress >= def.goal)
			end
		end)
	end

	Kit.label(panel.body, { text = "Playtime gifts", height = 20, size = UDim2.fromOffset(300, 24), pos = UDim2.fromOffset(4, 354), align = LEFT })
	for slot, gift in Config.Gifts do
		local card = Kit.button(panel.body, {
			text = "",
			color = C.card,
			height = 15,
			size = UDim2.fromOffset(100, 84),
			pos = UDim2.fromOffset(4 + (slot - 1) * 108, 384),
			onClick = function()
				State.fire("ClaimGift", slot)
			end,
		})
		table.insert(updates, function()
			local left = gift.minutes * 60 - (State.now() - (player:GetAttribute("JoinedAt") or State.now()))
			if player:GetAttribute(`Gift{slot}`) then
				card.set("Opened ✔", false)
			elseif left <= 0 then
				card.set(`🎁 OPEN\n{rewardText(gift)}`, true, C.green)
			else
				card.set(`🎁 {Format.time(left)}\n{rewardText(gift)}`, true, C.card)
			end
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
