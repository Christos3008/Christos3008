--!strict
-- The tycoon half: every player owns a plot of machines that earn coins, including offline.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Format = require(ReplicatedStorage.Shared.Format)
local MachineModel = require(ReplicatedStorage.Shared.MachineModel)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Net = require(script.Parent.Net)
local PetService = require(script.Parent.PetService)
local Quests = require(script.Parent.Quests)
local World = require(script.Parent.World)

local Foundry = {}
local owners: { [number]: Player } = {}
local plots: { [Player]: number } = {}
local folders: { [Player]: Folder } = {}

function Foundry.incomeOf(player: Player, profile: any): number
	return Formulas.foundryIncome(profile, Economy.stats(player))
end

local function draw(player: Player, profile: any)
	local plot, folder = plots[player], folders[player]
	if not plot or not folder then
		return
	end
	for index in Config.Machines do
		local level = profile.machines[tostring(index)] or 0
		local existing = folder:FindFirstChild(tostring(index))
		if level > 0 and not existing then
			local deck = MachineModel.deckOf(index)
			if deck > 1 and not folder:FindFirstChild(`Deck{deck}`) then
				MachineModel.deck(deck, Config.plotCFrame(plot)).Parent = folder
			end
			local model = MachineModel.build(index, Config.plotCFrame(plot) * MachineModel.slot(index))
			model.Name = tostring(index)
			model:SetAttribute("Level", level)
			model.Parent = folder
		elseif existing and level == 0 then
			existing:Destroy()
			local deck = folder:FindFirstChild(`Deck{MachineModel.deckOf(index)}`)
			if deck then
				deck:Destroy()
			end
		elseif existing then
			existing:SetAttribute("Level", level)
		end
	end
end
Foundry.redraw = draw

local function collect(player: Player)
	local profile = Data.get(player)
	local plot = plots[player]
	if not profile or not plot or profile.foundryStored < 1 then
		return
	end
	local amount = profile.foundryStored
	profile.foundryStored = 0
	Data.mark(player, "foundryStored")
	Economy.addCoins(player, amount)
	Quests.track(player, "collect")
	Net.send(player, "Loot", { { p = (Config.plotCFrame(plot) * CFrame.new(0, 3, -16)).Position, c = amount, g = 0 } })
end

local function claimPlot(player: Player, profile: any)
	if not plots[player] then
		for index = 1, Config.MAX_PLAYERS do
			if not owners[index] then
				owners[index] = player
				plots[player] = index
				break
			end
		end
		local index = plots[player]
		if not index then
			warn("[Foundry] No free plot. Set the server size to 12 or fewer.")
			return
		end
		player:SetAttribute("Plot", index)
		local folder = Instance.new("Folder")
		folder.Name = `Foundry_{player.UserId}`
		folder.Parent = workspace
		folders[player] = folder
		local plotModel = (workspace :: any).Map.Plots:FindFirstChild(`Plot{index}`)
		if plotModel then
			plotModel.Sign.Gui.Label.Text = `{player.DisplayName}'s Foundry`
		end
	end
	draw(player, profile)
end

function Foundry.init()
	World.plotOf = function(player)
		return plots[player]
	end
	Data.onLoaded(function(player, profile)
		claimPlot(player, profile)
		if profile.savedAt > 0 then
			local seconds = os.time() - profile.savedAt
			local stats = Economy.stats(player)
			local earned = Formulas.offlineEarnings(Foundry.incomeOf(player, profile), seconds, stats.offlineHours)
			if earned >= 1 and seconds > 60 then
				profile.foundryStored += earned
				task.delay(4, function()
					if player.Parent == Players then
						Net.send(player, "Offline", { earned = earned, seconds = math.min(seconds, stats.offlineHours * 3600), cap = stats.offlineHours })
					end
				end)
			end
		end
	end)
	Net.on("BuyMachine", function(player, rawIndex)
		local index = Net.int(rawIndex, 1, #Config.Machines)
		local profile = Data.get(player)
		if not index or not profile then
			return
		end
		local key = tostring(index)
		local level = profile.machines[key] or 0
		if index > 1 and not profile.machines[tostring(index - 1)] then
			Net.notify(player, "Build the previous machine first.", "bad")
			return
		end
		if level >= Config.Foundry.MAX_LEVEL or not Economy.spend(player, "coins", Formulas.machineCost(index, level, Economy.stats(player).machinePrice)) then
			return
		end
		profile.machines[key] = level + 1
		Data.mark(player, "machines")
		draw(player, profile)
		if level == 0 then
			Quests.track(player, "machines", 0)
			Net.notify(player, `🏭 {Config.Machines[index].name} built!`, "good")
		else
			Quests.track(player, "machineLevel")
			if (level + 1) % Config.Foundry.MILESTONE == 0 then
				Net.notify(player, `{Config.Machines[index].name} reached level {level + 1}: income doubled!`, "epic")
			end
		end
	end)
	Net.on("CollectFoundry", function(player)
		local plot = plots[player]
		if plot and PetService.near(player, Config.plotCFrame(plot).Position, 60) then
			collect(player)
		else
			Net.notify(player, "Visit your foundry to collect.", "bad")
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		local index = plots[player]
		if index then
			owners[index] = nil
			local plotModel = (workspace :: any).Map.Plots:FindFirstChild(`Plot{index}`)
			if plotModel then
				plotModel.Sign.Gui.Label.Text = "Empty Foundry"
				plotModel.Collector.Gui.Label.Text = ""
			end
		end
		if folders[player] then
			folders[player]:Destroy()
		end
		plots[player] = nil
		folders[player] = nil
	end)
end

function Foundry.start()
	while true do
		task.wait(1)
		for player, index in plots do
			local profile = Data.get(player)
			if profile then
				local income = Foundry.incomeOf(player, profile)
				if income > 0 then
					profile.foundryStored += income
					Data.mark(player, "foundryStored")
				end
				local plotModel = (workspace :: any).Map.Plots:FindFirstChild(`Plot{index}`)
				if plotModel then
					plotModel.Collector.Gui.Label.Text = `🪙 {Format.number(profile.foundryStored)}\n+{Format.number(income)}/s`
					-- Standing on the pad collects automatically; the courier does it from anywhere.
					if (Economy.passes[player] and Economy.passes[player].courier) or PetService.near(player, plotModel.Collector.Position, 7) then
						collect(player)
					end
				end
			end
		end
	end
end

return Foundry
