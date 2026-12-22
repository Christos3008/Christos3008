--!strict
-- Game pass ownership. Passes stay hidden until their ids are filled in in Config.Passes.
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Net = require(script.Parent.Net)

local Store = {}

local function grant(player: Player, key: string)
	Economy.passes[player] = Economy.passes[player] or {}
	Economy.passes[player][key] = true
	player:SetAttribute(`Pass_{key}`, true)
	Economy.refresh(player)
end

function Store.init()
	Data.onLoaded(function(player)
		for _, pass in Config.Passes do
			if pass.id > 0 then
				task.spawn(function()
					local ok, owns = pcall(function()
						return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.id)
					end)
					if ok and owns then
						grant(player, pass.key)
					end
				end)
			end
		end
	end)
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, bought)
		for _, pass in Config.Passes do
			if bought and pass.id == passId then
				grant(player, pass.key)
				Net.notify(player, `{pass.icon} {pass.name} unlocked. Thank you!`, "epic")
			end
		end
	end)
end

return Store
