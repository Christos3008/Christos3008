--!strict
-- Robux purchases. Roblox may call ProcessReceipt more than once for the same purchase, so every receipt is
-- remembered in the profile, and a purchase is only confirmed after the profile has really been saved.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Config = require(ReplicatedStorage.Shared.Config)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Net = require(script.Parent.Net)
local PetService = require(script.Parent.PetService)

local Store = {}
local MAX_RECEIPTS = 60

-- The golden tag VIPs wear above their heads.
local function vipTag(player: Player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or root:FindFirstChild("VipTag") or not (Economy.passes[player] and Economy.passes[player].vip) then
		return
	end
	local gui = Instance.new("BillboardGui")
	gui.Name = "VipTag"
	gui.Size = UDim2.fromScale(4, 1.3)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 4.6, 0)
	gui.MaxDistance = 90
	gui.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = "★ VIP ★"
	label.TextScaled = true
	label.FontFace = Font.fromEnum(Enum.Font.FredokaOne)
	label.TextColor3 = Color3.fromRGB(255, 206, 70)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Color = Color3.fromRGB(80, 44, 10)
	stroke.Parent = label
	label.Parent = gui
	gui.Parent = root
end

local function grantPass(player: Player, pass: any)
	Economy.passes[player] = Economy.passes[player] or {}
	Economy.passes[player][pass.key] = true
	player:SetAttribute(`Pass_{pass.key}`, true)
	Economy.refresh(player)
	vipTag(player)
end

local function grantProduct(player: Player, profile: any, product: any)
	if product.gems then
		Economy.addGems(player, product.gems)
	end
	if product.tokens then
		Economy.addTokens(player, product.tokens)
	end
	if product.potions then
		for id in Config.Potions :: any do
			Economy.addPotion(player, id, product.potions)
		end
	end
	if product.luckPotions then
		Economy.addPotion(player, "luck", product.luckPotions)
	end
	if product.pet then
		-- Paid pets arrive even if the backpack is full.
		PetService.give(player, profile, { id = product.pet })
	end
	if product.serverLuck then
		Economy.serverLuckUntil = math.max(Economy.serverLuckUntil, os.time()) + product.serverLuck
		workspace:SetAttribute("ServerLuckEnds", Economy.serverLuckUntil)
		for _, other in Players:GetPlayers() do
			if Data.get(other) then
				Economy.refresh(other)
			end
		end
		Net.notifyAll(`{player.DisplayName} gave EVERYONE 2x egg luck for 15 minutes!`, "epic")
	end
	if product.once then
		profile.bought[product.key] = true
		Data.mark(player, "bought")
	end
	Net.notify(player, `{product.name} received. Thank you!`, "epic")
end

local function processReceipt(receipt: any): Enum.ProductPurchaseDecision
	local later = Enum.ProductPurchaseDecision.NotProcessedYet
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	local profile = player and Data.get(player)
	if not player or not profile then
		return later
	end
	local product = nil
	for _, entry in Catalog.Products do
		if entry.id == receipt.ProductId and entry.id > 0 then
			product = entry
		end
	end
	if not product then
		warn(`[Store] Unknown product {receipt.ProductId}. Add its id to Catalog.`)
		return later
	end
	if not table.find(profile.receipts, receipt.PurchaseId) then
		table.insert(profile.receipts, receipt.PurchaseId)
		if #profile.receipts > MAX_RECEIPTS then
			table.remove(profile.receipts, 1)
		end
		grantProduct(player, profile, product)
	end
	return if Data.saveAndWait(player) then Enum.ProductPurchaseDecision.PurchaseGranted else later
end

function Store.init()
	MarketplaceService.ProcessReceipt = processReceipt
	Data.onLoaded(function(player)
		player.CharacterAdded:Connect(function(character)
			character:WaitForChild("HumanoidRootPart", 10)
			vipTag(player)
		end)
		-- Some countries restrict paid random items. Luck is only sold once Roblox says it is fine for this player.
		task.spawn(function()
			local ok, policy = pcall(function()
				return PolicyService:GetPolicyInfoForPlayerAsync(player)
			end)
			player:SetAttribute("CanBuyLuck", if ok then not policy.ArePaidRandomItemsRestricted else RunService:IsStudio())
		end)
		for _, pass in Catalog.Passes do
			if pass.id > 0 then
				task.spawn(function()
					local ok, owns = pcall(function()
						return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.id)
					end)
					if ok and owns then
						grantPass(player, pass)
					end
				end)
			end
		end
	end)
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, bought)
		for _, pass in Catalog.Passes do
			if bought and pass.id == passId and pass.id > 0 then
				grantPass(player, pass)
				Net.notify(player, `{pass.name} unlocked. Thank you!`, "epic")
			end
		end
	end)
	Net.on("Buy", function(player, kind, rawKey)
		local key = Net.str(rawKey, 24)
		local profile = Data.get(player)
		if not key or not profile then
			return
		end
		for _, item in (if kind == "pass" then Catalog.Passes elseif kind == "product" then Catalog.Products else {}) :: { any } do
			if item.key == key then
				if (item.once and profile.bought[key]) or player:GetAttribute(`Pass_{key}`) then
					Net.notify(player, "You already own this.", "bad")
				elseif Catalog.sellsLuck(item) and not player:GetAttribute("CanBuyLuck") then
					Net.notify(player, "This isn't available in your region.", "bad")
				elseif item.id > 0 and kind == "pass" then
					MarketplaceService:PromptGamePassPurchase(player, item.id)
				elseif item.id > 0 then
					MarketplaceService:PromptProductPurchase(player, item.id)
				elseif RunService:IsStudio() then -- not set up yet: free test in Studio only
					if kind == "pass" then
						grantPass(player, item)
					else
						grantProduct(player, profile, item)
					end
				end
				return
			end
		end
	end)
end

function Store.start()
	-- When a server-wide boost ends, everyone's luck is recalculated by Economy's regular refresh.
	workspace:SetAttribute("ServerLuckEnds", 0)
end

return Store
