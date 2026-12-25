-- Achievements with five tiers each, and the titles they give.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Awards = require(ReplicatedStorage.Shared.Awards)
local Format = require(ReplicatedStorage.Shared.Format)
local Kit = require(script.Parent.Kit)
local State = require(script.Parent.State)

local AwardsPanel = {}
local C = Kit.Colors
local LEFT = Enum.TextXAlignment.Left
local MEDALS = { Color3.fromRGB(214, 138, 84), Color3.fromRGB(206, 214, 232), Color3.fromRGB(255, 200, 60), Color3.fromRGB(110, 230, 255), Color3.fromRGB(255, 120, 230) }

-- Something waits to be claimed.
function AwardsPanel.ready()
	for _, award in Awards.List do
		if Awards.ready(State.profile, award) then
			return true
		end
	end
	return false
end

function AwardsPanel.start()
	local panel = Kit.panel("Awards", { title = "Awards", icon = "trophy", color = C.gold, size = UDim2.fromOffset(980, 620) })
	local list = Kit.scroll(panel.body, { gap = 10 })
	local rows = {}
	for order, award in Awards.List do
		local row = Kit.card(list, { name = award.id, order = order, size = UDim2.new(1, 0, 0, 96) })
		local badge = Kit.make("Frame", { Name = "Badge", BackgroundColor3 = award.color:Lerp(C.ink, 0.35), Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(72, 72) }, row)
		Kit.corner(badge, 20)
		Kit.stroke(badge, 3, Kit.deep(award.color, 0.8))
		Kit.shade(badge)
		Kit.icon(badge, award.icon, { size = UDim2.fromOffset(74, 74), anchor = Vector2.new(0.5, 0.5), pos = UDim2.fromScale(0.5, 0.5) })
		Kit.label(row, { text = award.name, height = 22, align = LEFT, size = UDim2.fromOffset(260, 26), pos = UDim2.fromOffset(100, 8) })
		local text = Kit.label(row, { name = "Text", height = 15, font = Kit.Body, stroke = 0, color = C.soft, align = LEFT, size = UDim2.fromOffset(420, 20), pos = UDim2.fromOffset(100, 36) })
		local bar = Kit.bar(row, { size = UDim2.fromOffset(400, 22), pos = UDim2.fromOffset(100, 62), color = award.color, height = 13 })
		local medals = {}
		for tier = 1, 5 do
			local medal = Kit.make("Frame", { Name = `Medal{tier}`, Position = UDim2.fromOffset(516 + (tier - 1) * 38, 32), Size = UDim2.fromOffset(32, 32) }, row)
			Kit.corner(medal, 16)
			Kit.stroke(medal, 2.6, C.ink)
			Kit.label(medal, { text = tostring(tier), height = 17 })
			medals[tier] = medal
		end
		local button = Kit.button(row, {
			name = "Claim",
			icon = "gem",
			text = "",
			height = 18,
			color = C.green,
			size = UDim2.fromOffset(186, 56),
			anchor = Vector2.new(1, 0.5),
			pos = UDim2.new(1, -14, 0.5, 0),
			onClick = function()
				if (State.profile.awards[award.id] or 0) >= #award.goals then
					State.fire("WearTitle", award.id)
				else
					State.fire("ClaimAward", award.id)
				end
			end,
		})
		rows[award.id] = function(profile)
			local done = profile.awards[award.id] or 0
			local value = Awards.value(profile, award)
			local goal = award.goals[done + 1]
			text.Text = string.format(award.text, Format.number(goal or award.goals[#award.goals]))
			bar.set(value / (goal or 1), if goal then `{Format.number(value)} / {Format.number(goal)}` else "Complete!")
			for tier, medal in medals do
				medal.BackgroundColor3 = if tier <= done then MEDALS[tier] else C.cardDark
			end
			if goal then
				local ready = value >= goal
				button.set(Format.number(Awards.GEMS[done + 1]), true, if ready then C.green else C.grey)
				row.LayoutOrder = (if ready then -1000 else 0) + order
			else
				button.icon.Visible = false
				button.label.Position = UDim2.new()
				button.label.Size = UDim2.fromScale(1, 1)
				button.set(if profile.title == award.id then `"{award.title}" on` else `Wear "{award.title}"`, true, if profile.title == award.id then C.teal else C.purple)
				button.label.TextSize = 14
				row.LayoutOrder = order + 1000
			end
		end
	end
	local queued = false
	local function refresh()
		if not panel.isOpen or queued then
			return
		end
		queued = true
		task.defer(function()
			queued = false
			local tiers = 0
			for _, count in State.profile.awards do
				tiers += count
			end
			panel.info.Text = `{tiers} / {#Awards.List * 5} medals`
			for _, update in rows do
				update(State.profile)
			end
		end)
	end
	panel.onOpen = refresh
	State.watch({ "tally", "broken", "rolls", "awards", "title", "index", "fish", "lost", "chests", "bestZone", "rebirths", "charms" }, refresh)
end

return AwardsPanel
