-- Shows new players where to press: a glove, a ring and a few words at the button their current quest needs.
-- It only helps with the first quests, waits a moment first, and never blocks a tap. Controllers name their buttons in Kit.spots.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Tree = require(ReplicatedStorage.Shared.Tree)
local Kit = require(script.Parent.Kit)
local SkillPanel = require(script.Parent.SkillPanel)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)

local Coach = {}
local C = Kit.Colors
local make = Kit.make
local LAST = 14 -- quests with help
local HURRY = 3 -- the first ones get it at once, later ones after a while
local STUCK = 7

-- The button to press now, and what to say. Nothing when the way is clear without words.
function Coach.step()
	local profile, spots, panels = State.profile, Kit.spots, Kit.panels
	local index = profile.main
	local def = Config.MainQuests[index]
	if not def or index > LAST then
		return nil
	end
	local open = nil
	for name, panel in panels do
		if panel.isOpen then
			open = name
		end
	end
	if profile.mainProgress >= def.goal then
		if open then
			return nil
		end
		return spots.quest, "Tap for your reward!", true
	end
	local kind = def.kind
	if kind == "throw" and not open then
		return spots.roll, if profile.mainProgress == 0 then "Tap to roll a pet!" else "Again!", true
	elseif kind == "hatch" and not open and not (profile.tree.auto1 and profile.settings.autoRoll) then
		if profile.tree.auto1 then
			return spots.auto, "Turn on Auto Roll!"
		end
		return spots.roll, "Keep rolling!"
	elseif kind == "upgrade" then
		local first = Tree.ById.auto1
		local want = if not profile.tree.auto1 then first else select(2, SkillPanel.ready(1))
		local short = if want == first then Tree.cost(first) - math.floor(profile.dice) else 0
		if open == "Skills" then
			if want and short <= 0 then
				local spot, picked = SkillPanel.spot(want.id)
				return spot, if picked then "Buy it!" else `Pick {want.name}!`, want == first
			end
		elseif not open and want then
			if short > 0 then
				return spots.roll, `{short} more {if short == 1 then "die" else "dice"} for Auto Roll!`
			end
			return spots.tree, "Open your Skill Tree!", true
		end
	elseif kind == "equipped" then
		if open == "Pets" then
			return spots.equipBest, "Your strongest team!", true
		elseif not open then
			return spots.Pets, "Open your pets!"
		end
	elseif kind == "ride" and not open then
		return spots.ride, "Hop on!"
	elseif kind == "machines" and profile.coins >= Formulas.machineCost(1, 0, State.stats().machinePrice) then
		if open == "Foundry" then
			return spots.machine, "Build it!", true
		elseif not open then
			return spots.Foundry, "Machines earn coins for you!"
		end
	elseif kind == "zone" then
		local zone = Config.Zones[profile.zone + 1]
		if zone and profile.coins >= zone.cost then
			if open == "Islands" then
				return spots.nextIsland, `Unlock {zone.name}!`, true
			elseif not open then
				return spots.Islands, "A new island is waiting!"
			end
		end
	end
	return nil
end

function Coach.start()
	local root = Kit.screen("Coach", 15, 580)
	local holder = make("Frame", { Name = "Pointer", BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 0), Visible = false }, root)
	local rings = {}
	for i = 1, 2 do
		local ring = make("Frame", { Name = `Ring{i}`, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5) }, holder)
		Kit.corner(ring, 26)
		rings[i] = { frame = ring, stroke = Kit.stroke(ring, 5, C.gold) }
	end
	local hand = Kit.icon(holder, "hand", { size = UDim2.fromOffset(104, 104), anchor = Vector2.new(0.42, 1), z = 3 })
	hand.Name = "Hand"
	local bubble = Kit.glass(holder, { name = "Bubble", edge = C.gold, size = UDim2.fromOffset(200, 46), anchor = Vector2.new(0.5, 1), z = 2 })
	local words = Kit.label(bubble, { name = "Words", height = 21, stroke = 0, color = C.white, z = 2 })
	local pop = make("UIScale", {}, bubble)

	local spot, text, since, sight = nil, "", os.clock(), 0
	RunService.Heartbeat:Connect(function(dt)
		sight += dt
		if sight > 0.15 then
			sight = 0
			local at, say, now = Coach.step()
			if at ~= spot then
				spot, since = at, os.clock()
			end
			local wait = if now or State.profile.main <= HURRY then 0.7 else STUCK
			local show = spot ~= nil and os.clock() - since > wait
			if show and (not holder.Visible or say ~= text) then
				text = say
				words.Text = say
				bubble.Size = UDim2.fromOffset(46 + #say * 11, 46)
				pop.Scale = 0.6
				Kit.tween(pop, { Scale = 1 }, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
				if not holder.Visible then
					Sound.play("tick")
				end
			end
			holder.Visible = show
		end
		if not holder.Visible or not spot then
			return
		end
		local scale = root:FindFirstChildOfClass("UIScale").Scale
		local size = spot.AbsoluteSize / scale
		local middle = (spot.AbsolutePosition - root.AbsolutePosition) / scale + size / 2
		local screen = root.AbsoluteSize / scale
		holder.Position = UDim2.fromOffset(middle.X, middle.Y)
		local clock = os.clock()
		for i, ring in rings do
			local t = (clock * 0.9 + i * 0.5) % 1
			ring.frame.Size = UDim2.fromOffset(size.X + t * 34, size.Y + t * 34)
			ring.stroke.Transparency = t
		end
		-- from above, unless there is no room; the words stay on the screen
		local over = middle.Y > 220
		local bob = math.abs(math.sin(clock * 4.5)) * 16
		local rim = math.min(size.Y / 2, 60) * 0.55
		hand.Rotation = if over then 0 else 180
		hand.AnchorPoint = if over then Vector2.new(0.42, 1) else Vector2.new(0.58, 0)
		hand.Position = UDim2.fromOffset(0, if over then -rim - bob else rim + bob)
		local half = bubble.Size.X.Offset / 2
		local shift = math.clamp(middle.X, half + 10, math.max(half + 10, screen.X - half - 10)) - middle.X
		bubble.AnchorPoint = Vector2.new(0.5, if over then 1 else 0)
		bubble.Position = UDim2.fromOffset(shift, if over then -rim - 122 else rim + 122)
	end)
end

return Coach
