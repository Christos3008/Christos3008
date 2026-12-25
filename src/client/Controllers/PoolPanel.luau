-- Which island to roll from, with the live odds of everything a roll can give.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Pets = require(ReplicatedStorage.Shared.Pets)
local Kit = require(script.Parent.Kit)
local Meshes = require(script.Parent.Meshes)
local State = require(script.Parent.State)
local StorePanel = require(script.Parent.StorePanel)

local PoolPanel = {}
local C = Kit.Colors
local panel
local shown = 1 -- the island on screen

-- The island the next roll comes from.
function PoolPanel.current()
	local profile = State.profile
	return if profile.pool > 0 then math.min(profile.pool, profile.zone) else profile.zone
end
function PoolPanel.show(zone)
	shown = zone or PoolPanel.current()
	panel.open()
end

local function list(entries, special)
	local parts = {}
	for _, entry in Formulas.finishOdds(entries, special) do
		table.insert(parts, `{entry.id} {Format.percent(entry.chance)}`)
	end
	return table.concat(parts, "   ")
end

-- Gets the pets of the next rolls ready before they show up.
local function prepare()
	for _, id in Pets.ByIsland[PoolPanel.current()] do
		Meshes.want(Meshes.pet(id), nil, 3)
	end
end

function PoolPanel.start()
	panel = Kit.panel("Rolls", { title = "Roll Odds", icon = "dice", color = C.purple, size = UDim2.fromOffset(1060, 640) })
	local refresh
	local draw = Kit.islandPicker(panel.body, {
		size = UDim2.new(0, 190, 1, 0),
		onPick = function(zone)
			shown = zone
			refresh(true)
		end,
		text = function(zone)
			return if zone <= State.profile.zone then `{zone}. {Config.Zones[zone].name}` else `{zone}. Locked`
		end,
		enabled = function(zone)
			return zone <= State.profile.zone
		end,
	})
	local grid = Kit.make("Frame", { Name = "Grid", BackgroundTransparency = 1, Size = UDim2.new(1, -200, 0, 412), Position = UDim2.fromOffset(200, 0) }, panel.body)
	Kit.make("UIGridLayout", {
		CellSize = UDim2.fromOffset(196, 200),
		CellPadding = UDim2.fromOffset(10, 10),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, grid)
	local small = Kit.label(panel.body, {
		name = "Extras",
		height = 13,
		font = Kit.Body,
		stroke = 0,
		wrap = true,
		color = C.soft,
		size = UDim2.new(1, -212, 0, 34),
		pos = UDim2.new(0, 206, 1, -136),
	})
	local pity = Kit.bar(panel.body, { size = UDim2.new(1, -220, 0, 24), pos = UDim2.new(0, 210, 1, -98), color = C.gold })
	local function button(at, opts)
		opts.size, opts.pos = UDim2.fromOffset(262, 58), UDim2.new(0, 206 + at * 274, 1, -62)
		return Kit.button(panel.body, opts)
	end
	local pick = button(0, {
		icon = "dice",
		text = "",
		color = C.green,
		onClick = function()
			State.fire("SetPool", shown)
		end,
	})
	local newest = button(1, {
		icon = "island",
		text = "",
		color = C.blue,
		onClick = function()
			State.fire("SetPool", if State.profile.pool == 0 then PoolPanel.current() else 0)
		end,
	})
	-- hidden where Roblox restricts selling luck
	local boost = button(2, {
		icon = "clover",
		text = "Boost my luck",
		color = C.gold,
		onClick = function()
			StorePanel.open("Luck")
		end,
	})

	function refresh(full)
		if not panel.isOpen then
			return
		end
		local profile, stats = State.profile, State.stats()
		shown = math.clamp(shown, 1, profile.zone)
		draw(shown, full)
		panel.title.Text = Config.Zones[shown].name
		panel.info.Text = `Luck x{Format.number(stats.luck)}`
		local using = PoolPanel.current() == shown
		pick.set(if using then "Rolling here" else "Roll here", not using)
		newest.set(if profile.pool == 0 then "Newest island: ON" else "Newest island: OFF", true, if profile.pool == 0 then C.blue else C.grey)
		boost.frame.Visible = StorePanel.sellsLuck()
		local left = math.max(1, Config.PITY - profile.pity)
		pity.set(profile.pity / Config.PITY, `Guaranteed Legendary in {left} pet{if left == 1 then "" else "s"}`)
		local weather = State.weather()
		local extra = if weather and weather.mutation then `   {weather.mutation} {Format.percent(math.min(1, weather.hatchChance * stats.mutate))}` else ""
		small.Text = `{list(Config.Variants, stats.special)}{extra}   |   {list(Config.Sizes, stats.special)}\nLive odds with all your luck, rounded. Every 10th roll has {Format.number(
			2 * stats.bonus
		)}x luck and every 100th has {Format.number(5 * stats.bonus)}x.`
		if full then
			Kit.clear(grid)
			for order, entry in Formulas.poolOdds(shown, stats.luck) do
				local known = profile.index[entry.id]
				Kit.petCard(grid, { id = entry.id }, {
					order = order,
					hidden = not known,
					name = if known then entry.id else "???",
					text = Format.oneIn(1 / entry.chance),
					sub = Format.percent(entry.chance),
					tag = entry.rarity,
				})
			end
		end
	end
	panel.onOpen = function()
		panel.isOpen = true
		refresh(true)
	end
	local function light()
		refresh(false)
	end
	State.watch({ "pity", "pool" }, light)
	State.watch({ "pool", "zone" }, prepare)
	State.watch({ "index", "boosts", "upgrades", "skills", "zone", "mastery" }, function()
		refresh(true)
	end)
	workspace:GetAttributeChangedSignal("Weather"):Connect(function()
		refresh(true)
	end)
end

-- The rarest pet of an island: what its stage shows off.
function PoolPanel.star(zone)
	return Pets.ByIsland[zone][#Pets.Tiers]
end

return PoolPanel
