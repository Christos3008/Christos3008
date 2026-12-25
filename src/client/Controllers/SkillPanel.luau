-- The skill tree. The first page is the big web of upgrades (Tree.luau): it starts as a star with four neighbours and grows
-- with everything that is bought. The other pages hold the star skills (Skills.luau), one page per world.
-- Drag to move, scroll or pinch to zoom. A node is picked first and bought with the second tap; a mouse picks by pointing.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Skills = require(ReplicatedStorage.Shared.Skills)
local Tree = require(ReplicatedStorage.Shared.Tree)
local Art = require(script.Parent.Art)
local Kit = require(script.Parent.Kit)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)

local SkillPanel = {}
local C = Kit.Colors
local LEFT = Enum.TextXAlignment.Left
local make = Kit.make
local rgb = Color3.fromRGB
local CELL = 104 -- from one place on the grid to the next
local STEP, SPREAD, FIRST = 88, 58, 34 -- the star skills stand on six rays
local MIN_ZOOM, MAX_ZOOM = 0.3, 1.25
local CURRENCY = { -- name, icon, colour
	coins = { "coins", "coin", C.gold },
	gems = { "gems", "gem", rgb(120, 210, 255) },
	dice = { "dice", "dice", rgb(226, 180, 255) },
	tokens = { "Star Tokens", "star", rgb(255, 226, 120) },
}
local NIGHT, DIM = rgb(40, 30, 96), rgb(84, 76, 140)

-- What stands where ----------------------------------------------------------------
-- spec: id, at (Vector2 from the middle), req, cost, cur, name, text, hint, color, icon, big
local pages = {}
do
	local web = { name = "Upgrades", specs = {}, byId = {}, reach = 0, web = true }
	for _, node in Tree.List do
		local def = Tree.Lines[node.line]
		if node.id == Tree.CORE then
			continue
		end
		table.insert(web.specs, {
			id = node.id,
			at = Vector2.new(node.x, node.y) * CELL,
			req = if node.req == Tree.CORE then nil else node.req,
			cost = Tree.cost(node),
			cur = node.cur,
			name = node.name,
			text = node.text,
			hint = if def.hint then string.format(def.hint, tostring(if node.line == "comet" then Config.Roll.BONUS[1].every[node.step] else node.amount)) else nil,
			color = def.color,
			icon = def.icon,
			big = node.big,
			order = node.order,
		})
	end
	pages[1] = web
	for i, def in Skills.Pages do
		pages[i + 1] = { name = def.name, specs = {}, byId = {}, reach = 0, zone = def.zone }
	end
	for order, skill in Skills.List do
		local angle = math.rad(-90 + (skill.branch - 1) % Skills.PER_PAGE * 60)
		local out = Vector2.new(math.cos(angle), math.sin(angle))
		local side = Vector2.new(-out.Y, out.X)
		local branch = Skills.Branches[skill.branch]
		table.insert(pages[skill.page + 1].specs, {
			id = skill.id,
			at = out * (FIRST + skill.y * STEP) + side * skill.x * SPREAD,
			req = skill.req,
			cost = skill.cost,
			cur = "tokens",
			name = skill.name,
			text = Skills.describe(skill),
			color = branch.color,
			icon = branch.icon,
			big = skill.big,
			order = order,
		})
	end
	for _, page in pages do
		for _, spec in page.specs do
			page.byId[spec.id] = spec
			page.reach = math.max(page.reach, math.abs(spec.at.X), math.abs(spec.at.Y))
		end
	end
end
local function ownedOn(page)
	return if page.web then State.profile.tree else State.profile.skills
end
-- "own", "open" (can be bought), "next" (the one before it can be bought) or "far"
local function stateOf(page, spec)
	local owned = ownedOn(page)
	if owned[spec.id] then
		return "own"
	elseif page.zone and State.profile.bestZone < page.zone then
		return "far"
	elseif not spec.req or owned[spec.req] then
		return "open"
	end
	local before = page.byId[spec.req]
	return if not before.req or owned[before.req] then "next" else "far"
end
-- How many nodes the player could buy right now, and the cheapest of them.
function SkillPanel.ready(first)
	local count, best = 0, nil
	for index, page in pages do
		if first and index ~= first then
			continue
		end
		for _, spec in page.specs do
			if stateOf(page, spec) == "open" and State.profile[spec.cur] >= spec.cost then
				count += 1
				if not best or spec.at.Magnitude < best.at.Magnitude then
					best = spec
				end
			end
		end
	end
	return count, best
end

function SkillPanel.start()
	local panel = Kit.panel("Skills", { title = "Skill Tree", icon = "tree", color = C.purple, size = UDim2.fromOffset(1180, 640) })
	-- a window on the night sky
	local view = make("Frame", { Name = "Tree", BackgroundColor3 = C.white, ClipsDescendants = true, Active = true, Size = UDim2.fromScale(1, 1) }, panel.body)
	view:SetAttribute("Ground", "dark")
	Kit.corner(view, 20)
	Kit.stroke(view, 4, Kit.deep(C.purple, 0.75))
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(30, 18, 84), rgb(58, 44, 150)) }, view)
	-- three depths: far stars, near stars and the tree; the sky moves less than the tree
	local center = { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1 }
	local function layer(name, z)
		local frame = make("Frame", center, view)
		frame.Name, frame.ZIndex = name, z
		return frame
	end
	local sky, near, canvas = layer("Sky", 1), layer("Near", 1), layer("Canvas", 2)
	local zoom = make("UIScale", { Scale = 0.85 }, canvas)
	local r = Random.new(5)
	for i = 1, 110 do
		local s = r:NextNumber(2, 5)
		local far = i <= 70
		local spot = UDim2.fromOffset(r:NextNumber(-1, 1) * (if far then 900 else 1500), r:NextNumber(-1, 1) * (if far then 560 else 1000))
		if i % 3 == 0 and Art.has("spark") then
			Art.picture(if far then sky else near, "spark", { ImageTransparency = r:NextNumber(0.2, 0.65), Size = UDim2.fromOffset(s * 7, s * 7), Position = spot })
		else
			Kit.corner(make("Frame", { BackgroundColor3 = C.soft, BackgroundTransparency = r:NextNumber(0.3, 0.8), Size = UDim2.fromOffset(s, s), Position = spot }, if far then sky else near), 3)
		end
	end

	local current = pages[1]
	local selected, pan = nil, Vector2.zero
	local byMouse, dragged = false, false
	local refresh, pick, buy
	local pending = {} -- [id] = when it was asked for

	-- everything of one page --------------------------------------------------------
	local GLOWS = { { 0, -1, rgb(255, 80, 200) }, { 1, 0, rgb(255, 180, 50) }, { -1, 0, rgb(255, 70, 90) }, { 0, 1, rgb(50, 220, 210) } }
	local NAMES = { { 3.2, -8.5, "ROLLING" }, { 14, -2.6, "LOOT" }, { -11.5, -3.2, "HERO" }, { 4.6, 7.5, "WORLD" } }
	for index, page in pages do
		page.views = {}
		page.layer = make("Frame", { Name = `Page{index}`, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = index == 1 }, canvas)
		page.pan, page.zoom = Vector2.zero, if index == 1 then 0.95 else 0.66
		if Art.has("glow") then
			for _, glow in GLOWS do
				local side = if page.web then 2600 else 1300
				Art.picture(page.layer, "glow", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromOffset(glow[1] * side * 0.36, glow[2] * side * 0.32),
					Size = UDim2.fromOffset(side, side * 0.8),
					ImageColor3 = if page.web then glow[3] else glow[3]:Lerp(C.purple, 0.5),
					ImageTransparency = 0.74,
					ZIndex = 0,
				})
			end
			Art.picture(page.layer, "glow", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(360, 360), ImageColor3 = C.gold, ImageTransparency = 0.35, ZIndex = 1 })
		end
		for _, name in if page.web then NAMES else {} do
			local label = Kit.label(page.layer, {
				text = name[3],
				height = 120,
				stroke = 0,
				size = UDim2.fromOffset(900, 140),
				anchor = Vector2.new(0.5, 0.5),
				pos = UDim2.fromOffset(name[1] * CELL, name[2] * CELL),
				z = 1,
			})
			label.TextTransparency = 0.9
		end
		Kit.coin(page.layer, { name = "Heart", color = C.gold, icon = "star", fill = 0.92, size = if page.web then 104 else 96, anchor = Vector2.new(0.5, 0.5), z = 4 })
	end
	for index, branch in Skills.Branches do
		local angle = math.rad(-90 + (index - 1) % Skills.PER_PAGE * 60)
		local at = Vector2.new(math.cos(angle), math.sin(angle)) * (FIRST + 10 * STEP - 12)
		Kit.label(pages[(index - 1) // Skills.PER_PAGE + 2].layer, {
			text = string.upper(branch.name),
			height = 34,
			stroke = 3,
			color = branch.color,
			size = UDim2.fromOffset(240, 44),
			anchor = Vector2.new(0.5, 0.5),
			pos = UDim2.fromOffset(at.X, at.Y),
			z = 2,
		})
	end

	-- the link from the node before; it grows from there
	local function link(page, spec)
		local from = if spec.req then page.byId[spec.req].at else Vector2.zero
		local gap = spec.at - from
		local straight = math.abs(gap.X) < 1 or math.abs(gap.Y) < 1
		local along = math.abs(gap.X) > math.abs(gap.Y)
		local full, start, anchor
		local wide = if page.web then 16 else 10
		if straight then
			full = if along then UDim2.fromOffset(math.abs(gap.X), wide) else UDim2.fromOffset(wide, math.abs(gap.Y))
			start = if along then UDim2.fromOffset(0, wide) else UDim2.fromOffset(wide, 0)
			anchor = if along then Vector2.new(if gap.X > 0 then 0 else 1, 0.5) else Vector2.new(0.5, if gap.Y > 0 then 0 else 1)
		else
			full, anchor = UDim2.fromOffset(gap.Magnitude, wide), Vector2.new(0.5, 0.5)
			start = full
		end
		local pos = if straight then from else from + gap / 2
		local bar = make("Frame", {
			Name = "Link",
			AnchorPoint = anchor,
			Position = UDim2.fromOffset(pos.X, pos.Y),
			Size = full,
			Rotation = if straight then 0 else math.deg(math.atan2(gap.Y, gap.X)),
			BackgroundColor3 = NIGHT,
			ZIndex = 2,
		}, page.layer)
		local core = make("Frame", {
			Name = "Core",
			AnchorPoint = anchor,
			Position = UDim2.fromScale(anchor.X, anchor.Y),
			Size = UDim2.new(1, if along or not straight then 0 else -8, 1, if along or not straight then -8 else 0),
		}, bar)
		local fill = make("Frame", { Name = "Fill", AnchorPoint = anchor, Position = UDim2.fromScale(anchor.X, anchor.Y), Size = UDim2.fromScale(1, 1), Visible = false }, core)
		return {
			bar = bar,
			core = core,
			fill = fill,
			grow = function()
				bar.Size = start
				Kit.tween(bar, { Size = full }, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
			end,
			run = function() -- light runs through it
				fill.Size = if along then UDim2.fromScale(0, 1) else UDim2.fromScale(1, 0)
				Kit.tween(fill, { Size = UDim2.fromScale(1, 1) }, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
			end,
		}
	end

	local function build(page, spec)
		local size = if spec.big then 92 else 66
		if not page.web then
			size = if spec.big then 80 else 58
		end
		local node = make("TextButton", {
			Name = spec.id,
			Text = "",
			AutoButtonColor = false,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(spec.at.X, spec.at.Y),
			Size = UDim2.fromOffset(size, size),
			ZIndex = 4,
		}, page.layer)
		node:SetAttribute("Ground", "color")
		local glow = if Art.has("glow")
			then Art.picture(node, "glow", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(2.2, 2.2), ZIndex = -1 })
			else make("UIStroke", { Thickness = 6, Color = C.white }, node)
		local piece = if spec.big then "badge" else "tile"
		local recolor, base, shine = Kit.skin(node, piece, { scale = size / (if spec.big then 188 else 146), shine = true, plain = if spec.big then size // 2 else size // 3 })
		local inner = if spec.big then 0.72 else 0.9
		local icon = Kit.icon(node, spec.icon, { size = UDim2.fromOffset(size * inner, size * inner), anchor = Vector2.new(0.5, 0.5), pos = UDim2.fromScale(0.5, if spec.big then 0.48 else 0.46) })
		local mark = Kit.label(node, { name = "Unknown", text = "?", height = size * 0.55, stroke = 3, z = 3 })
		local scale = make("UIScale", {}, node)
		local self = { spec = spec, frame = node, recolor = recolor, base = base, shine = shine, glow = glow, icon = icon, mark = mark, scale = scale, link = link(page, spec), state = nil }
		local function choose()
			if not dragged then
				pick(spec)
			end
		end
		node.MouseEnter:Connect(function()
			if UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch then
				byMouse = true
				choose()
				Sound.play("hover")
			end
		end)
		node.SelectionGained:Connect(function()
			byMouse = true
			choose()
		end)
		node.Activated:Connect(function()
			if dragged then
				return
			end
			if selected == spec then
				buy(spec)
			else
				pick(spec)
				Sound.play("tab")
			end
		end)
		page.views[spec.id] = self
		return self
	end

	-- the price under a node that can be bought
	local function price(self)
		if self.price then
			return
		end
		local money = CURRENCY[self.spec.cur]
		local pill, label, set =
			Kit.chip(self.frame, { name = "Price", icon = money[2], tall = 26, height = 16, anchor = Vector2.new(0.5, 0.5), pos = UDim2.new(0.5, 4, 1, if self.spec.big then 8 else 10), z = 5 })
		set(Format.number(self.spec.cost))
		self.price, self.label = pill, label
	end

	local function paint(self, state, fresh)
		local spec = self.spec
		local tone = spec.color
		local web = current.web
		self.state = state
		local known = state == "own" or state == "open" or not web
		self.recolor(if state == "own" then tone elseif state == "open" then tone:Lerp(rgb(70, 58, 130), 0.5) elseif web then NIGHT:Lerp(DIM, 0.35) else DIM)
		if self.shine then
			self.shine.Visible = state == "own" or state == "open"
			self.shine.ImageTransparency = if state == "own" then 0 else 0.45
		end
		self.icon.Visible = known
		self.icon.ImageTransparency = if state == "own" then 0 elseif state == "open" then 0.08 else 0.6
		self.mark.Visible = not known
		self.mark.TextTransparency = 0.35
		self.link.core.BackgroundColor3 = if state == "own" or state == "open" then tone:Lerp(NIGHT, 0.62) else NIGHT:Lerp(DIM, 0.5)
		self.link.fill.BackgroundColor3 = tone:Lerp(C.white, 0.25)
		self.link.fill.Visible = state == "own"
		if state == "open" then
			price(self)
		elseif self.price then
			self.price:Destroy()
			self.price, self.label = nil, nil
		end
		if fresh and state == "open" then
			self.scale.Scale = 0.2
			Kit.tween(self.scale, { Scale = 1 }, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
		end
	end
	local function shine(self) -- what changes with the purse and the pointer
		local spec = self.spec
		local rich = self.state == "open" and State.profile[spec.cur] >= spec.cost
		local light = if spec == selected then C.white elseif rich then rgb(150, 255, 130) elseif self.state == "own" and spec.big then spec.color else nil
		if self.glow:IsA("UIStroke") then
			self.glow.Enabled, self.glow.Color = light ~= nil, light or C.white
		else
			self.glow.Visible, self.glow.ImageColor3 = light ~= nil, light or C.white
			self.glow.ImageTransparency = if spec == selected then 0 elseif rich then 0.1 else 0.45
		end
		if self.label then
			self.label.TextColor3 = if rich then rgb(170, 255, 150) else C.soft
		end
		self.rich = rich
	end

	-- moving around -----------------------------------------------------------------
	local tip
	local function settle()
		canvas.Position = UDim2.new(0.5, pan.X, 0.5, pan.Y)
		sky.Position = UDim2.new(0.5, pan.X * 0.12, 0.5, pan.Y * 0.12)
		near.Position = UDim2.new(0.5, pan.X * 0.3, 0.5, pan.Y * 0.3)
		tip.place()
	end
	local function setPan(to)
		local limit = current.reach * zoom.Scale + 120
		pan = Vector2.new(math.clamp(to.X, -limit, limit), math.clamp(to.Y, -limit, limit))
		settle()
	end
	local function setZoom(value)
		local old = zoom.Scale
		zoom.Scale = math.clamp(value, MIN_ZOOM, MAX_ZOOM)
		setPan(pan * (zoom.Scale / old))
	end
	local gliding = nil
	local function glide(to, scale) -- fly to a place of the page
		scale = scale or zoom.Scale
		gliding = { from = pan / zoom.Scale, to = -to, zoom = zoom.Scale, scale = scale, t = 0 }
	end

	-- the card next to the picked node ----------------------------------------------
	do
		local card, edge = Kit.glass(view, { name = "Tip", edge = C.gold, size = UDim2.fromOffset(286, 132), z = 8, visible = false })
		local name = Kit.label(card, { name = "Name", height = 21, align = LEFT, size = UDim2.new(1, -28, 0, 26), pos = UDim2.fromOffset(16, 10), z = 2 })
		local effect = Kit.label(card, { name = "Effect", height = 18, color = C.gold, align = LEFT, size = UDim2.new(1, -28, 0, 22), pos = UDim2.fromOffset(16, 36), z = 2 })
		local hint = Kit.label(card, {
			name = "Hint",
			height = 13,
			font = Kit.Body,
			stroke = 0,
			color = C.soft,
			wrap = true,
			align = LEFT,
			valign = Enum.TextYAlignment.Top,
			size = UDim2.new(1, -30, 0, 32),
			pos = UDim2.fromOffset(16, 59),
			z = 2,
		})
		local press = Kit.button(card, {
			name = "Buy",
			text = "",
			height = 18,
			size = UDim2.new(1, -28, 0, 38),
			pos = UDim2.new(0, 14, 1, -48),
			z = 3,
			sound = "none",
			onClick = function()
				if selected then
					buy(selected)
				end
			end,
		})
		local coin = nil
		local grow = make("UIScale", {}, card)
		tip = { card = card }
		function tip.place()
			if not selected or not card.Visible then
				return
			end
			local size = view.AbsoluteSize / panel.frame.Parent:FindFirstChildOfClass("UIScale").Scale
			local at = Vector2.new(size.X / 2, size.Y / 2) + pan + selected.at * zoom.Scale
			local gap = (if selected.big then 62 else 48) * zoom.Scale + 10
			local tall = card.Size.Y.Offset
			local left = at.X + gap + 286 > size.X - 8
			card.Position = UDim2.fromOffset(math.clamp(if left then at.X - gap - 286 else at.X + gap, 8, math.max(8, size.X - 294)), math.clamp(at.Y - tall / 2, 62, math.max(62, size.Y - tall - 8)))
		end
		function tip.show(spec, state)
			if not spec then
				card.Visible = false
				return
			end
			local known = state ~= "next" or not current.web
			edge(if known then spec.color else C.soft)
			name.Text = if known then spec.name else "???"
			effect.Text = if known then spec.text else "Not discovered yet"
			local money = CURRENCY[spec.cur]
			local short = spec.cost - State.profile[spec.cur]
			local words
			if state == "own" then
				words = if current.web then spec.hint or "Yours forever, even after a rebirth." else "Learned. It stays through every rebirth."
			elseif state == "open" then
				words = spec.hint
					or (
						if short <= 0
							then "Ready to buy!"
							elseif spec.cur == "dice" then "Every pet you roll gives a die."
							elseif spec.cur == "tokens" then "From rebirths, meteors, lost stars and the Pet Index."
							else ""
					)
			elseif current.zone and State.profile.bestZone < current.zone then
				words = `Reach {Config.Zones[current.zone].name} to open this page.`
			else
				local before = current.byId[spec.req]
				words = `Buy {before.name} first.`
			end
			hint.Text = words
			hint.Visible = words ~= ""
			local tall = 62 + (if words == "" then 4 elseif #words > 44 then 38 else 22) + (if state == "open" then 48 else 4)
			if card.Size.Y.Offset ~= tall then
				card.Size = UDim2.fromOffset(286, tall)
			end
			press.frame.Visible = state == "open"
			if state == "open" then
				press.set(if short <= 0 then `Buy   {Format.number(spec.cost)}` else `{Format.number(math.ceil(short))} more {money[1]}`, short <= 0, C.green)
				if coin ~= money[2] then
					coin = money[2]
					if tip.icon then
						tip.icon:Destroy()
					end
					tip.icon = Kit.icon(press.frame, coin, { size = UDim2.fromOffset(40, 40), anchor = Vector2.new(0, 0.5), pos = UDim2.new(0, 6, 0.5, -4), z = 4 })
				end
			end
			if not card.Visible or tip.spec ~= spec then
				grow.Scale = 0.85
				Kit.tween(grow, { Scale = 1 }, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
			end
			tip.spec = spec
			card.Visible = true
			tip.place()
		end
	end

	-- the frame around it: pages, purse, zoom, sums ----------------------------------
	for i, edge in { 0, 1 } do -- the tree fades out behind them
		local shade = make("Frame", {
			Name = "Shade",
			BackgroundColor3 = rgb(26, 16, 74),
			AnchorPoint = Vector2.new(0, edge),
			Position = UDim2.fromScale(0, edge),
			Size = UDim2.new(1, 0, 0, if i == 1 then 92 else 84),
			ZIndex = 6,
		}, view)
		Kit.corner(shade, 20)
		make("UIGradient", {
			Rotation = if i == 1 then 90 else -90,
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.04), NumberSequenceKeypoint.new(0.62, 0.2), NumberSequenceKeypoint.new(1, 1) }),
		}, shade)
	end
	local tabs = {}
	local turn
	for i, page in pages do
		tabs[i] = Kit.button(view, {
			name = `Page{i}`,
			text = page.name,
			height = 17,
			size = UDim2.fromOffset(if i == 1 then 140 else 122, 42),
			pos = UDim2.fromOffset(if i == 1 then 12 else 160 + (i - 2) * 130, 12),
			z = 7,
			onClick = function()
				turn(i)
			end,
		})
	end
	local purse =
		make("Frame", { Name = "Purse", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 16), Size = UDim2.fromOffset(460, 34), ZIndex = 7 }, view)
	make(
		"UIListLayout",
		{ FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 16), SortOrder = Enum.SortOrder.LayoutOrder },
		purse
	)
	local money = {}
	for order, cur in { "coins", "gems", "dice", "tokens" } do
		local pill, _, set = Kit.chip(purse, { name = cur, icon = CURRENCY[cur][2], order = order, ink = CURRENCY[cur][3], tall = 32, height = 17, z = 7 })
		money[cur] = function(shown)
			pill.Visible = shown
			set(Format.number(math.floor(State.profile[cur])))
		end
	end
	for i, entry in { { "+", 1.25 }, { "–", 0.8 } } do
		Kit.button(view, {
			name = if i == 1 then "Closer" else "Farther",
			text = entry[1],
			height = 28,
			color = C.blue,
			size = UDim2.fromOffset(46, 46),
			pos = UDim2.new(1, -58, 1, -110 + (i - 1) * 54),
			z = 7,
			onClick = function()
				setZoom(zoom.Scale * entry[2])
			end,
		})
	end
	Kit.button(view, {
		name = "Next",
		text = "Find next",
		icon = "compass",
		height = 18,
		color = C.green,
		size = UDim2.fromOffset(156, 46),
		pos = UDim2.new(1, -224, 1, -56),
		z = 7,
		onClick = function()
			local _, best = SkillPanel.ready(table.find(pages, current))
			if not best then -- nothing to buy yet: what comes next
				for _, spec in current.specs do
					if stateOf(current, spec) == "open" and (not best or spec.cost / math.max(1, State.profile[spec.cur]) < best.cost / math.max(1, State.profile[best.cur])) then
						best = spec
					end
				end
			end
			if best then
				glide(best.at, math.max(zoom.Scale, 0.8))
				pick(best)
			end
		end,
	})
	local sums = Kit.glass(view, { name = "Bonuses", edge = C.gold, size = UDim2.fromOffset(270, 400), pos = UDim2.new(0, 12, 1, -64), anchor = Vector2.new(0, 1), z = 8, visible = false })
	Kit.label(sums, { text = "YOUR BONUSES", height = 17, color = C.gold, size = UDim2.new(1, 0, 0, 24), pos = UDim2.fromOffset(0, 10), z = 2 })
	local list = Kit.scroll(sums, { gap = 2, size = UDim2.new(1, -28, 1, -50), pos = UDim2.fromOffset(14, 38) })
	local function drawSums()
		Kit.clear(list)
		local order = 0
		local tree, stars = Tree.totals(State.profile.tree), Skills.totals(State.profile.skills)
		local function row(text, tone)
			order += 1
			Kit.label(list, { text = text, height = 15, order = order, color = tone, align = LEFT, size = UDim2.new(1, 0, 0, 20) })
		end
		local seen = {}
		for _, node in Tree.List do
			local def = Tree.Lines[node.line]
			if seen[def.stat] or (tree[def.stat] or 0) == 0 or def.stat == "comet" or def.stat == "lucky" or def.stat == "rainbow" or def.stat == "autoRoll" then
				continue
			end
			seen[def.stat] = true
			row(string.format(def.text, tostring(if def.flat then math.round(tree[def.stat] * 10) / 10 else math.floor(tree[def.stat] * 1000 + 0.5) / 10)), def.color)
		end
		if order == 0 then
			row("Buy your first upgrade!", C.soft)
		end
		local first = true
		for stat, text in Skills.Stats do
			if stars[stat] > 0 then
				if first then
					row("", C.soft)
					row("From star skills", C.gold)
					first = false
				end
				row(
					if stat == "machineSale" then `{math.round(stars[stat] * 100)}% {text[1]}` elseif text[2] then `+{math.round(stars[stat] * 100)}% {text[1]}` else `+{stars[stat]} {text[1]}`,
					C.soft
				)
			end
		end
	end
	Kit.button(view, {
		name = "Sums",
		text = "Bonuses",
		icon = "book",
		height = 18,
		color = C.purple,
		size = UDim2.fromOffset(150, 46),
		pos = UDim2.new(0, 12, 1, -56),
		z = 7,
		onClick = function()
			sums.Visible = not sums.Visible
			if sums.Visible then
				drawSums()
			end
		end,
	})

	-- picking and buying ---------------------------------------------------------------
	function pick(spec)
		if selected == spec then
			return
		end
		local old = selected and current.views[selected.id]
		selected = spec
		if old then
			shine(old)
		end
		local now = spec and current.views[spec.id]
		if now then
			shine(now)
			tip.show(spec, now.state)
		else
			tip.show(nil)
		end
	end
	local function shake(self)
		Sound.play("bad")
		local rest = UDim2.fromOffset(self.spec.at.X, self.spec.at.Y)
		task.spawn(function()
			for _, x in { 7, -6, 5, -3, 0 } do
				self.frame.Position = rest + UDim2.fromOffset(x, 0)
				task.wait(0.035)
			end
			self.frame.Position = rest
		end)
	end
	function buy(spec)
		local self = current.views[spec.id]
		if not self or self.state == "own" then
			return
		end
		if self.state ~= "open" or State.profile[spec.cur] < spec.cost then
			shake(self)
			return
		end
		if os.clock() - (pending[spec.id] or -9) < 1 then
			return
		end
		pending[spec.id] = os.clock()
		State.fire(if current.web then "BuyNode" else "BuySkill", spec.id)
	end

	-- a node was bought: light runs through its link, it pops, and what hangs on it comes out of the dark
	local streak, streakAt = 0, 0
	local function celebrate(self)
		local spec = self.spec
		streak = if os.clock() - streakAt < 4 then math.min(streak + 1, 12) else 0
		streakAt = os.clock()
		self.link.run()
		self.scale.Scale = 0.75
		Kit.tween(self.scale, { Scale = 1 }, TweenInfo.new(0.5, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out))
		Kit.burst(current.layer, spec.color, if spec.big then 26 else 14, if spec.big then 190 else 120, UDim2.fromOffset(spec.at.X, spec.at.Y))
		if Art.has("halo") then
			local ring = Art.picture(
				current.layer,
				"halo",
				{ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(spec.at.X, spec.at.Y), Size = UDim2.fromOffset(60, 60), ImageColor3 = spec.color:Lerp(C.white, 0.4), ZIndex = 5 }
			)
			local far = if spec.big then 420 else 240
			Kit.tween(ring, { Size = UDim2.fromOffset(far, far), ImageTransparency = 1 }, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
			task.delay(0.6, ring.Destroy, ring)
		end
		local words = Kit.label(current.layer, {
			name = "Gain",
			text = spec.text,
			height = 26,
			stroke = 3.4,
			color = spec.color:Lerp(C.white, 0.45),
			size = UDim2.fromOffset(420, 34),
			anchor = Vector2.new(0.5, 0.5),
			pos = UDim2.fromOffset(spec.at.X, spec.at.Y - 56),
			z = 7,
		})
		Kit.tween(words, { Position = UDim2.fromOffset(spec.at.X, spec.at.Y - 116) }, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
		task.delay(0.95, words.Destroy, words)
		Sound.play("purchase", 2 ^ (streak / 24))
		if spec.big then
			Sound.play("unlock")
			local Hud = require(script.Parent.Hud)
			Hud.notify(`{spec.name}: {spec.text}`, "epic")
		end
	end

	-- drawing ----------------------------------------------------------------------------
	local lastDraw = 0
	local function purseChanged()
		for cur, show in money do
			show((cur == "tokens") ~= (current.web == true))
		end
		for _, self in current.views do
			if self.state == "open" then
				shine(self)
			end
		end
		if selected and current.views[selected.id] then
			tip.show(selected, current.views[selected.id].state)
		end
	end
	function refresh(lively)
		if not panel.isOpen then
			return
		end
		local page, count = current, 0
		local fresh = 0
		for _, spec in page.specs do
			local state = stateOf(page, spec)
			if state == "own" then
				count += 1
			end
			local self = page.views[spec.id]
			if not self then
				if state == "far" and page.web then
					continue
				end
				self = build(page, spec)
				if lively then
					self.link.grow()
				end
			end
			local seen = state ~= "far" or not page.web -- only the test buttons can make a node unknown again
			self.frame.Visible, self.link.bar.Visible = seen, seen
			if self.state ~= state then
				local bought = lively and state == "own" and self.state == "open"
				local new = lively and state == "open"
				paint(self, state, false)
				if bought then
					celebrate(self)
				elseif new then -- one after the other
					fresh += 1
					self.scale.Scale = 0
					task.delay(0.12 + fresh * 0.09, function()
						Kit.tween(self.scale, { Scale = 1 }, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
						Sound.play("pop", 1 + fresh * 0.08)
					end)
				end
				shine(self)
			end
		end
		panel.info.Text = `{count}/{#page.specs}`
		for i, tab in tabs do
			local open = not pages[i].zone or State.profile.bestZone >= pages[i].zone
			tab.set(if open then pages[i].name else `Island {pages[i].zone}`, true, if pages[i] == page then C.pink elseif open then C.blue else C.grey)
		end
		if sums.Visible then
			drawSums()
		end
		purseChanged()
	end
	function turn(index)
		if pages[index] == current then
			return
		end
		pick(nil)
		current.pan, current.zoom = pan / zoom.Scale, zoom.Scale
		current.layer.Visible = false
		current = pages[index]
		current.layer.Visible = true
		zoom.Scale = current.zoom
		setPan(current.pan * current.zoom)
		refresh(false)
	end
	panel.turn = turn
	-- what to press for a node of the tree: the node, or the button beside it once it is picked
	function SkillPanel.spot(id)
		if current ~= pages[1] then
			return nil, false -- looking at the star skills
		elseif selected and selected.id == id and tip.card.Visible then
			return tip.card.Buy, true
		end
		local self = pages[1].views[id]
		return self and self.frame, false
	end
	-- opens the tree at one node
	function SkillPanel.show(id)
		panel.open()
		turn(1)
		local spec = pages[1].byId[id]
		glide(spec.at * 0.6, 1)
		pick(spec)
	end

	-- hands -------------------------------------------------------------------------------
	local grab = nil
	view.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch and byMouse then
			byMouse = false
		end
	end)
	-- a drag may start anywhere, on a node too
	UserInputService.InputBegan:Connect(function(input)
		if not panel.isOpen or (input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch) then
			return
		end
		local corner, size = view.AbsolutePosition, view.AbsoluteSize
		local at = input.Position
		if at.X >= corner.X and at.Y >= corner.Y and at.X <= corner.X + size.X and at.Y <= corner.Y + size.Y then
			grab = { at = Vector2.new(at.X, at.Y), pan = pan }
			dragged = false
			gliding = nil
		end
	end)
	view.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			gliding = nil
			setZoom(zoom.Scale * (if input.Position.Z > 0 then 1.14 else 1 / 1.14))
		end
	end)
	local pinch = nil
	view.TouchPinch:Connect(function(_, scale, _, state)
		if state == Enum.UserInputState.Begin then
			pinch = zoom.Scale
		elseif pinch then
			dragged = true
			setZoom(pinch * scale)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if grab and panel.isOpen and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local moved = Vector2.new(input.Position.X, input.Position.Y) - grab.at
			if moved.Magnitude > 9 then
				dragged = true
			end
			if dragged then
				setPan(grab.pan + moved / panel.frame.Parent:FindFirstChildOfClass("UIScale").Scale)
			end
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			grab = nil
			if dragged then -- a click may still follow the release
				task.delay(0.06, function()
					dragged = false
				end)
			end
		end
	end)

	-- what can be bought breathes, and the view flies where it was sent
	RunService.Heartbeat:Connect(function(dt)
		if not panel.isOpen then
			return
		end
		if gliding then
			gliding.t = math.min(1, gliding.t + dt / 0.45)
			local k = 1 - (1 - gliding.t) ^ 3
			zoom.Scale = gliding.zoom + (gliding.scale - gliding.zoom) * k
			setPan((gliding.from:Lerp(gliding.to, k)) * zoom.Scale)
			if gliding.t >= 1 then
				gliding = nil
			end
		end
		local beat = 1 + math.sin(os.clock() * 5) * 0.035
		for _, self in current.views do
			if self.rich and self.scale.Scale > 0.95 and self.scale.Scale < 1.05 then
				self.scale.Scale = beat
			end
		end
	end)

	panel.onOpen = function()
		selected = nil
		tip.show(nil)
		refresh(false)
		settle()
	end
	State.watch({ "tree", "skills", "bestZone" }, function()
		refresh(true)
	end)
	State.watch({ "coins", "gems", "dice", "tokens" }, function() -- coins change all the time
		if panel.isOpen and os.clock() - lastDraw > 0.15 then
			lastDraw = os.clock()
			purseChanged()
		end
	end)
end

return SkillPanel
