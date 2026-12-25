-- The names over players' heads: title, name, and a star for VIPs and club members.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Awards = require(ReplicatedStorage.Shared.Awards)
local Kit = require(script.Parent.Kit)

local Tags = {}
local C = Kit.Colors
local tags = {} -- [player] = BillboardGui

local function draw(player)
	if tags[player] then
		tags[player]:Destroy()
		tags[player] = nil
	end
	local character = player.Character
	local head = character and (character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart"))
	if not head then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None -- ours replaces Roblox's
	end
	local gui =
		Kit.make("BillboardGui", { Name = "Tag", Size = UDim2.fromScale(9, 2.5), StudsOffsetWorldSpace = Vector3.new(0, 2.6, 0), MaxDistance = 90, LightInfluence = 0, Adornee = head }, workspace)
	local vip, club = player:GetAttribute("Pass_vip"), player:GetAttribute("Club")
	local name = Kit.label(gui, {
		name = "Who",
		text = `{if vip then "★ " else ""}{player.DisplayName}{if club then " ★" else ""}`,
		color = if vip or club then Color3.fromRGB(255, 222, 110) else C.white,
		size = UDim2.fromScale(1, 0.46),
		pos = UDim2.fromScale(0, 0.54),
	})
	name.TextScaled = true
	local award = Awards.ById[player:GetAttribute("Title")]
	if award then
		local title = Kit.label(gui, { name = "Title", text = award.title, color = award.color, size = UDim2.fromScale(1, 0.5) })
		title.TextScaled = true
	end
	tags[player] = gui
end

local function watch(player)
	for _, name in { "Title", "Club", "Pass_vip" } do
		player:GetAttributeChangedSignal(name):Connect(function()
			draw(player)
		end)
	end
	player.CharacterAdded:Connect(function(character)
		character:WaitForChild("Head", 5)
		draw(player)
	end)
	draw(player)
end

function Tags.start()
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(function(player)
		if tags[player] then
			tags[player]:Destroy()
			tags[player] = nil
		end
	end)
end

return Tags
