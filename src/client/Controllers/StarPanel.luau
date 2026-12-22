-- The Star Pass: three volumes of 30 levels, free rewards on top and gold rewards below.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local StarPass = require(ReplicatedStorage.Shared.StarPass)
local Styles = require(ReplicatedStorage.Shared.Styles)
local Kit = require(script.Parent.Kit)
local State = require(script.Parent.State)
local StorePanel = require(script.Parent.StorePanel)
local StylePanel = require(script.Parent.StylePanel)

local StarPanel = {}
local C = Kit.Colors
local LEFT = Enum.TextXAlignment.Left
local CELL, GAP = 126, 8
local POTION_ICONS = { coins = "potionCoins", luck = "potionLuck", power = "potionPower" }

local function rewardCard(parent, reward, x, y, gold, state)
	local card = Kit.card(parent, {
		color = if state == "claimed" then C.cardDark elseif gold then C.gold:Lerp(C.ink, 0.12) else C.card,
		size = UDim2.fromOffset(CELL, 142),
		pos = UDim2.fromOffset(x, y),
	})
	local text
	if reward.pet then
		Kit.petView(card, { id = reward.pet }, { size = UDim2.new(1, 0, 0, 108), pos = UDim2.fromOffset(0, 2) })
		text = reward.pet
	elseif reward.style then
		local style = Styles.ById[reward.style]
		StylePanel.swatch(card, style, UDim2.new(1, -20, 0, 84), UDim2.fromOffset(10, 14))
		text = style.name
	else
		local icon = if reward.tokens then "star" elseif reward.gems then "gem" else POTION_ICONS[reward.potion]
		Kit.icon(card, icon, { size = UDim2.fromOffset(86, 86), anchor = Vector2.new(0.5, 0), pos = UDim2.new(0.5, 0, 0, 10) })
		text = if reward.tokens and reward.gems
			then `{reward.gems} + {reward.tokens} tokens`
			elseif reward.tokens then `{reward.tokens} token{if reward.tokens == 1 then "" else "s"}`
			elseif reward.gems then `{reward.gems} gems`
			else Config.Potions[reward.potion].name
	end
	Kit.label(card, { text = text, height = if #text > 13 then 13 else 16, wrap = true, size = UDim2.new(1, -6, 0, 32), pos = UDim2.new(0, 3, 1, -36), z = 3 })
	if state == "claimed" or state == "locked" then
		local badge = Kit.make("Frame", { BackgroundColor3 = if state == "claimed" then C.green else C.ink, Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -33, 0, 5), ZIndex = 4 }, card)
		Kit.corner(badge, 14)
		Kit.stroke(badge, 2)
		if state == "claimed" then
			Kit.label(badge, { text = "✓", height = 18, z = 5 })
		else
			Kit.icon(badge, "lock", { size = UDim2.fromScale(1, 1), z = 5 })
		end
	elseif state == "ready" then
		Kit.stroke(card, 4, C.green)
	end
end

function StarPanel.start()
	local panel = Kit.panel("Star", { title = "Star Pass", icon = "star", color = C.gold, size = UDim2.fromOffset(1040, 620) })
	local volume = 1
	local draw
	local tabs = {}
	for i, def in StarPass.Volumes do
		tabs[i] = Kit.button(panel.body, {
			name = def.key,
			text = "",
			height = 17,
			size = UDim2.fromOffset(176, 50),
			pos = UDim2.fromOffset(4 + (i - 1) * 184, 0),
			onClick = function()
				volume = i
				draw(true)
			end,
		})
	end
	local bar = Kit.bar(panel.body, { size = UDim2.new(1, -572, 0, 34), pos = UDim2.fromOffset(566, 8), color = C.gold, height = 17 })
	Kit.label(panel.body, { text = "FREE", height = 20, size = UDim2.fromOffset(70, 142), pos = UDim2.fromOffset(0, 66) })
	Kit.label(panel.body, { text = "GOLD", height = 20, color = C.gold, size = UDim2.fromOffset(70, 142), pos = UDim2.fromOffset(0, 250) })
	local track = Kit.make("ScrollingFrame", {
		Name = "Track",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(74, 60),
		Size = UDim2.new(1, -78, 0, 350),
		CanvasSize = UDim2.fromOffset(StarPass.PER_VOLUME * (CELL + GAP) + 10, 0),
		ScrollBarThickness = 10,
		ScrollBarImageColor3 = C.soft,
		ScrollingDirection = Enum.ScrollingDirection.X,
	}, panel.body)
	local claim = Kit.button(panel.body, {
		name = "Claim",
		text = "",
		height = 22,
		size = UDim2.fromOffset(230, 62),
		pos = UDim2.new(0, 4, 1, -66),
		onClick = function()
			State.fire("ClaimStars")
		end,
	})
	Kit.label(panel.body, {
		text = "Everything you do earns stars. The pass never ends, and you can claim old rewards any time.",
		height = 14,
		font = Kit.Body,
		stroke = 0,
		color = C.soft,
		wrap = true,
		align = LEFT,
		size = UDim2.new(0, 250, 0, 62),
		pos = UDim2.new(0, 246, 1, -66),
	})
	local shop = Kit.make("Frame", { Name = "Shop", BackgroundTransparency = 1, Size = UDim2.new(1, -506, 0, 66), Position = UDim2.new(0, 506, 1, -66) }, panel.body)

	function draw(jump)
		local star = State.profile.star
		for i, tab in tabs do
			tab.set(`{StarPass.Volumes[i].name}\nLevels {(i - 1) * StarPass.PER_VOLUME + 1}-{i * StarPass.PER_VOLUME}`, true, if i == volume then C.gold else C.card)
		end
		if star.level >= StarPass.MAX then
			bar.set(1, "Every level reached!")
		else
			local need = StarPass.needed(star.level)
			bar.set(star.stars / need, `Level {star.level}:  {Format.number(star.stars)} / {Format.number(need)} stars`)
		end
		local waiting = StarPass.waiting(State.profile)
		claim.set(if waiting > 0 then `Claim {waiting}!` else "Nothing to claim", waiting > 0, C.green)

		local def = StarPass.Volumes[volume]
		local hasGold = State.profile.bought[def.key] == true
		local first = (volume - 1) * StarPass.PER_VOLUME
		Kit.clear(track)
		for step = 1, StarPass.PER_VOLUME do
			local level = first + step
			local x = (step - 1) * (CELL + GAP) + 4
			local reached = star.level >= level
			rewardCard(track, StarPass.Free[level], x, 6, false, if star.free >= level then "claimed" elseif reached then "ready" else nil)
			rewardCard(track, StarPass.Gold[level], x, 190, true, if star.gold[volume] >= step then "claimed" elseif not hasGold then "locked" elseif reached then "ready" else nil)
			local marker =
				Kit.make("Frame", { BackgroundColor3 = if reached then C.green else C.cardDark, Position = UDim2.fromOffset(x + CELL / 2 - 26, 153), Size = UDim2.fromOffset(52, 30) }, track)
			Kit.corner(marker, 15)
			Kit.stroke(marker, 2.5)
			Kit.label(marker, { text = tostring(level), height = 18 })
		end
		if jump then
			local step = math.clamp(star.level - first, 1, StarPass.PER_VOLUME)
			track.CanvasPosition = Vector2.new(math.max(0, (step - 3) * (CELL + GAP)), 0)
		end

		Kit.clear(shop)
		local pass, levels = Catalog.find(def.key), Catalog.find("starlevels")
		if hasGold then
			Kit.label(shop, { text = `{def.name} gold unlocked!`, height = 19, color = C.gold, size = UDim2.fromOffset(280, 62) })
		elseif StorePanel.visible(pass) then
			if star.level >= first then
				Kit.label(shop, { text = `Unlock gold rewards`, height = 15, color = C.gold, size = UDim2.fromOffset(200, 18) })
				StorePanel.buyButton(shop, "product", pass, UDim2.fromOffset(200, 46), UDim2.fromOffset(0, 20))
				StorePanel.giftButton(shop, pass, UDim2.fromOffset(206, 20))
			else
				Kit.label(shop, { text = `Gold opens at level {first}`, height = 18, color = C.soft, size = UDim2.fromOffset(280, 62) })
			end
		end
		if star.level + levels.starLevels <= StarPass.MAX and StorePanel.visible(levels) then
			Kit.label(shop, { text = "+5 levels", height = 15, color = C.white, size = UDim2.fromOffset(180, 18), pos = UDim2.new(1, -184, 0, 0) })
			StorePanel.buyButton(shop, "product", levels, UDim2.fromOffset(180, 46), UDim2.new(1, -184, 0, 20))
		end
	end
	panel.onOpen = function()
		volume = StarPass.volumeOf(math.max(1, State.profile.star.level))
		draw(true)
	end
	-- Stars arrive all the time: only rebuild the track when a level or a reward changed.
	local last = ""
	State.watch({ "star", "bought" }, function()
		local star = State.profile.star
		local now = `{star.level} {star.free} {star.gold[1]} {star.gold[2]} {star.gold[3]} {StarPass.waiting(State.profile)}`
		if panel.isOpen then
			if now ~= last then
				draw(false)
			elseif star.level < StarPass.MAX then
				local need = StarPass.needed(star.level)
				bar.set(star.stars / need, `Level {star.level}:  {Format.number(star.stars)} / {Format.number(need)} stars`)
			end
		end
		last = now
	end)
end

return StarPanel
