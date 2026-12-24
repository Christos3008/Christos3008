-- The skill tree: three pages, one per world, each with six branches around a centre. Drag to move, scroll or use the
-- buttons to zoom.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Config = require(ReplicatedStorage.Shared.Config)
local Skills = require(ReplicatedStorage.Shared.Skills)
local Kit = require(script.Parent.Kit)
local State = require(script.Parent.State)

local SkillPanel = {}
local C = Kit.Colors
local LEFT = Enum.TextXAlignment.Left
local make = Kit.make
local STEP, SPREAD, FIRST = 88, 58, 34
local CANVAS = 2000
local HALF = CANVAS / 2

local function place(skill)
	local angle = math.rad(-90 + (skill.branch - 1) % Skills.PER_PAGE * 60)
	local out = Vector2.new(math.cos(angle), math.sin(angle))
	local side = Vector2.new(-out.Y, out.X)
	return Vector2.new(HALF, HALF) + out * (FIRST + skill.y * STEP) + side * skill.x * SPREAD
end

function SkillPanel.start()
	local panel = Kit.panel("Skills", { title = "Skill Tree", icon = "tree", color = C.purple, size = UDim2.fromOffset(1120, 610) })
	local view = make("Frame", { Name = "Tree", BackgroundColor3 = C.ink, ClipsDescendants = true, Active = true, Size = UDim2.new(1, -290, 1, 0) }, panel.body)
	Kit.corner(view, 18)
	Kit.stroke(view, 3)
	local canvas =
		make("Frame", { Name = "Canvas", BackgroundTransparency = 1, Size = UDim2.fromOffset(CANVAS, CANVAS), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) }, view)
	local zoom = make("UIScale", { Scale = 0.7 }, canvas)
	for i = 1, 90 do -- stars
		local r = Random.new(i)
		local s = r:NextNumber(2, 5)
		Kit.corner(
			make("Frame", {
				BackgroundColor3 = C.soft,
				BackgroundTransparency = r:NextNumber(0.3, 0.8),
				Size = UDim2.fromOffset(s, s),
				Position = UDim2.fromOffset(r:NextNumber(0, CANVAS), r:NextNumber(0, CANVAS)),
			}, canvas),
			3
		)
	end

	local selected = nil
	local page = 1
	-- each page is its own layer of the canvas
	local layers = {}
	for i in Skills.Pages do
		layers[i] = make("Frame", { Name = `Page{i}`, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = i == 1 }, canvas)
	end
	local dragged = false
	local refresh
	local lines, nodes = {}, {}
	for index, branch in Skills.Branches do
		local angle = math.rad(-90 + (index - 1) % Skills.PER_PAGE * 60)
		local at = Vector2.new(HALF, HALF) + Vector2.new(math.cos(angle), math.sin(angle)) * (FIRST + 10 * STEP - 12)
		Kit.label(
			layers[(index - 1) // Skills.PER_PAGE + 1],
			{ text = string.upper(branch.name), height = 34, stroke = 3, color = branch.color, size = UDim2.fromOffset(240, 44), anchor = Vector2.new(0.5, 0.5), pos = UDim2.fromOffset(at.X, at.Y) }
		)
	end
	for _, skill in Skills.List do
		local at = place(skill)
		local from = if skill.req then place(Skills.ById[skill.req]) else Vector2.new(HALF, HALF)
		local gap = at - from
		local line = make("Frame", {
			Name = "Line",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset((at.X + from.X) / 2, (at.Y + from.Y) / 2),
			Size = UDim2.fromOffset(gap.Magnitude, 8),
			Rotation = math.deg(math.atan2(gap.Y, gap.X)),
		}, layers[skill.page])
		Kit.corner(line, 4)
		lines[skill.id] = line
	end
	local heart =
		make("Frame", { Name = "Heart", BackgroundColor3 = C.gold, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(HALF, HALF), Size = UDim2.fromOffset(92, 92), ZIndex = 2 }, canvas)
	Kit.corner(heart, 46)
	Kit.stroke(heart, 5, C.white)
	Kit.shade(heart)
	Kit.icon(heart, "star", { size = UDim2.fromScale(0.9, 0.9), pos = UDim2.fromScale(0.05, 0.05) })
	for _, skill in Skills.List do
		local branch = Skills.Branches[skill.branch]
		local at = place(skill)
		local size = if skill.big then 78 else 56
		local node = make(
			"TextButton",
			{ Name = skill.id, Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(at.X, at.Y), Size = UDim2.fromOffset(size, size), ZIndex = 2 },
			layers[skill.page]
		)
		Kit.corner(node, if skill.big then 22 else size / 2)
		local ring = Kit.stroke(node, 4)
		Kit.shade(node)
		local icon = Kit.icon(node, branch.icon, { size = UDim2.fromScale(0.82, 0.82), pos = UDim2.fromScale(0.09, 0.05) })
		local tag = Kit.label(node, { height = if skill.big then 26 else 21, size = UDim2.new(1, 40, 0, 26), pos = UDim2.new(0, -20, 1, -14), z = 4 })
		node.Activated:Connect(function()
			if not dragged then
				selected = skill.id
				refresh()
			end
		end)
		nodes[skill.id] = { frame = node, ring = ring, icon = icon, tag = tag, branch = branch, skill = skill }
	end

	-- dragging and zooming
	local grab = nil
	local function setZoom(value)
		local old = zoom.Scale
		zoom.Scale = math.clamp(value, 0.32, 1.15)
		local p, k = canvas.Position, zoom.Scale / old
		canvas.Position = UDim2.new(0.5, p.X.Offset * k, 0.5, p.Y.Offset * k)
	end
	local function begin(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			grab = { at = input.Position, canvas = canvas.Position }
			dragged = false
		end
	end
	view.InputBegan:Connect(begin)
	for _, node in nodes do -- a drag may start on a node too
		node.frame.InputBegan:Connect(begin)
	end
	view.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			setZoom(zoom.Scale * (if input.Position.Z > 0 then 1.12 else 1 / 1.12))
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if grab and panel.isOpen and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local moved = input.Position - grab.at
			if moved.Magnitude > 8 then
				dragged = true
			end
			if dragged then
				local screen = panel.frame.Parent:FindFirstChildOfClass("UIScale").Scale
				local limit = HALF * zoom.Scale
				canvas.Position = UDim2.new(0.5, math.clamp(grab.canvas.X.Offset + moved.X / screen, -limit, limit), 0.5, math.clamp(grab.canvas.Y.Offset + moved.Y / screen, -limit, limit))
			end
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			grab = nil
		end
	end)
	for i, entry in { { "+", 1.25 }, { "–", 0.8 } } do
		Kit.button(view, {
			text = entry[1],
			height = 28,
			color = C.blue,
			size = UDim2.fromOffset(46, 46),
			pos = UDim2.new(1, -58, 1, -110 + (i - 1) * 54),
			z = 5,
			onClick = function()
				setZoom(zoom.Scale * entry[2])
			end,
		})
	end
	local tabs = {}
	for i, def in Skills.Pages do
		tabs[i] = Kit.button(view, {
			name = `Page{i}`,
			text = def.name,
			height = 17,
			size = UDim2.fromOffset(150, 42),
			pos = UDim2.fromOffset(12 + (i - 1) * 158, 12),
			z = 5,
			onClick = function()
				page = i
				for k, layer in layers do
					layer.Visible = k == i
				end
				refresh()
			end,
		})
	end
	Kit.label(view, { text = "Drag to explore", height = 15, color = C.soft, size = UDim2.fromOffset(160, 24), pos = UDim2.new(0, 14, 1, -32), align = LEFT, z = 5 })

	-- the side card
	local side = Kit.card(panel.body, { color = C.cardDark, size = UDim2.new(0, 276, 1, 0), pos = UDim2.new(1, -276, 0, 0) })
	local badge = make("Frame", { BackgroundColor3 = C.card, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 14), Size = UDim2.fromOffset(84, 84) }, side)
	Kit.corner(badge, 24)
	Kit.stroke(badge, 4)
	Kit.shade(badge)
	local name = Kit.label(side, { height = 23, wrap = true, size = UDim2.new(1, -20, 0, 32), pos = UDim2.fromOffset(10, 104) })
	local effect = Kit.label(side, { height = 19, color = C.gold, wrap = true, size = UDim2.new(1, -24, 0, 46), pos = UDim2.fromOffset(12, 136) })
	local note = Kit.label(side, { height = 14, font = Kit.Body, stroke = 0, color = C.soft, wrap = true, size = UDim2.new(1, -24, 0, 34), pos = UDim2.fromOffset(12, 182) })
	local learn = Kit.button(side, {
		icon = "star",
		text = "",
		color = C.green,
		size = UDim2.new(1, -28, 0, 54),
		pos = UDim2.fromOffset(14, 222),
		onClick = function()
			if selected then
				State.fire("BuySkill", selected)
			end
		end,
	})
	Kit.label(side, { text = "YOUR BONUSES", height = 16, color = C.gold, size = UDim2.new(1, 0, 0, 22), pos = UDim2.fromOffset(0, 288) })
	local bonuses = Kit.scroll(side, { gap = 2, size = UDim2.new(1, -8, 1, -318), pos = UDim2.fromOffset(4, 312) })
	local shownIcon, iconView = nil, nil

	function refresh()
		if not panel.isOpen then
			return
		end
		local owned, tokens, best = State.profile.skills, State.profile.tokens, State.profile.bestZone
		for i, tab in tabs do
			local open = best >= Skills.Pages[i].zone
			tab.set(if open then Skills.Pages[i].name else `Island {Skills.Pages[i].zone}`, true, if i == page then C.purple elseif open then C.blue else C.grey)
		end
		local count = 0
		for id, node in nodes do
			local has, open = owned[id] ~= nil, Skills.canBuy(owned, id, best)
			local tone = node.branch.color
			if has then
				count += 1
			end
			node.frame.BackgroundColor3 = if has then tone elseif open then tone:Lerp(C.ink, 0.45) else C.cardDark
			node.icon.ImageTransparency = if has or open then 0 else 0.62
			node.ring.Color = if id == selected then C.white elseif has then C.gold elseif open then tone else C.card
			node.ring.Thickness = if id == selected then 6 else 4
			node.tag.Text = if has then "" else `{node.skill.cost}★`
			node.tag.TextColor3 = if open and tokens >= node.skill.cost then C.green else C.soft
			lines[id].BackgroundColor3 = if has then tone elseif open then tone:Lerp(C.ink, 0.4) else C.cardDark
		end
		panel.info.Text = `{tokens} Star Tokens   {count}/{#Skills.List} learned`
		local skill = selected and Skills.ById[selected]
		local icon = if skill then Skills.Branches[skill.branch].icon else "tree"
		if icon ~= shownIcon then
			shownIcon = icon
			if iconView then
				iconView:Destroy()
			end
			iconView = Kit.icon(badge, icon, { size = UDim2.fromScale(0.9, 0.9), pos = UDim2.fromScale(0.05, 0.05) })
		end
		badge.BackgroundColor3 = if skill then Skills.Branches[skill.branch].color else C.purple
		learn.frame.Visible = skill ~= nil
		if skill then
			name.Text = skill.name
			effect.Text = Skills.describe(skill)
			if owned[skill.id] then
				note.Text = "Learned. This stays with you through every rebirth."
				learn.set("Learned", false)
			elseif not Skills.canBuy(owned, skill.id, best) then
				note.Text = if best < Skills.Pages[skill.page].zone then `Reach {Config.Zones[Skills.Pages[skill.page].zone].name} to open this page.` else `Learn {Skills.ById[skill.req].name} first.`
				learn.set(`{skill.cost} tokens`, false)
			else
				note.Text = if tokens >= skill.cost then "Ready to learn!" else "Get Star Tokens from rebirths, meteors and the Pet Index."
				learn.set(`Learn: {skill.cost}`, tokens >= skill.cost)
			end
		else
			name.Text = "Pick a skill"
			effect.Text = `{#Skills.List} skills, {#Skills.Branches} paths`
			note.Text = "Get Star Tokens from rebirths, meteors and the Pet Index."
		end
		Kit.clear(bonuses)
		local totals, order = Skills.totals(owned), 0
		for stat, text in Skills.Stats do
			if totals[stat] > 0 then
				order += 1
				local sale = stat == "machineSale"
				Kit.label(bonuses, {
					text = if sale then `{math.round(totals[stat] * 100)}% {text[1]}` elseif text[2] then `+{math.round(totals[stat] * 100)}% {text[1]}` else `+{totals[stat]} {text[1]}`,
					height = 15,
					order = order,
					align = LEFT,
					size = UDim2.new(1, 0, 0, 20),
				})
			end
		end
		if order == 0 then
			Kit.label(bonuses, { text = "None yet", height = 15, color = C.soft, size = UDim2.new(1, 0, 0, 24) })
		end
	end
	panel.onOpen = function()
		refresh()
	end
	State.watch({ "skills", "tokens", "bestZone" }, function()
		refresh()
	end)
end

return SkillPanel
