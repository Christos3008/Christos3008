--!strict
-- Trails and auras: buying them with gems, wearing them, and drawing them on characters.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Styles = require(ReplicatedStorage.Shared.Styles)
local Data = require(script.Parent.Data)
local Economy = require(script.Parent.Economy)
local Net = require(script.Parent.Net)

local Wardrobe = {}

local function sequence(colors: { Color3 }): ColorSequence
	local keys = {}
	for i, color in colors do
		table.insert(keys, ColorSequenceKeypoint.new((i - 1) / (#colors - 1), color))
	end
	return ColorSequence.new(keys)
end

local function draw(player: Player)
	local profile = Data.get(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not profile or not root then
		return
	end
	for _, child in root:GetChildren() do
		if child.Name == "Style" then
			child:Destroy()
		end
	end
	local trail, aura = Styles.ById[profile.style.trail], Styles.ById[profile.style.aura]
	if trail then
		local ends = {}
		for i, y in { 0.9, -1.6 } do
			local attachment = Instance.new("Attachment")
			attachment.Name = "Style"
			attachment.Position = Vector3.new(0, y, 0.4)
			attachment.Parent = root
			ends[i] = attachment
		end
		local ribbon = Instance.new("Trail")
		ribbon.Name = "Style"
		ribbon.Attachment0, ribbon.Attachment1 = ends[1], ends[2]
		ribbon.Color = sequence(trail.colors)
		ribbon.Transparency = NumberSequence.new(0.1, 1)
		ribbon.LightEmission = 0.5
		ribbon.Lifetime = 0.9
		ribbon.FaceCamera = true
		ribbon.Parent = root
	end
	if aura then
		local sparks = Instance.new("ParticleEmitter")
		sparks.Name = "Style"
		sparks.Color = sequence(aura.colors)
		sparks.LightEmission = if aura.shape == "fall" then 0.2 else 0.8
		sparks.Size = NumberSequence.new(0.4, 0)
		sparks.Rate = 16
		sparks.Lifetime = NumberRange.new(1, 1.8)
		sparks.Speed = NumberRange.new(1, 2.5)
		sparks.SpreadAngle = if aura.shape == "orbit" then Vector2.new(180, 180) else Vector2.new(35, 35)
		sparks.EmissionDirection = if aura.shape == "fall" then Enum.NormalId.Bottom else Enum.NormalId.Top
		sparks.Parent = root
	end
end

function Wardrobe.wear(player: Player, profile: any, id: string)
	local style = Styles.ById[id]
	profile.style[style.kind] = if profile.style[style.kind] == id then "" else id
	Data.mark(player, "style")
	draw(player)
end
-- Adds a style and puts it on. Returns false if the player already has it.
function Wardrobe.give(player: Player, profile: any, id: string): boolean
	if profile.styles[id] then
		return false
	end
	profile.styles[id] = true
	Data.mark(player, "styles")
	Wardrobe.wear(player, profile, id)
	return true
end

function Wardrobe.init()
	Data.onLoaded(function(player)
		draw(player)
	end)
	local function added(player: Player)
		player.CharacterAdded:Connect(function(character)
			character:WaitForChild("HumanoidRootPart", 10)
			draw(player)
		end)
	end
	Players.PlayerAdded:Connect(added)
	for _, player in Players:GetPlayers() do
		added(player)
	end
	Net.on("BuyStyle", function(player, rawId)
		local id = Net.str(rawId, 16)
		local profile = Data.get(player)
		local style = id and Styles.ById[id]
		if not profile or not style or not style.gems or profile.styles[id] or not Economy.spend(player, "gems", style.gems) then
			return
		end
		Wardrobe.give(player, profile, style.id)
		Net.notify(player, `{style.name} is yours!`, "epic")
	end)
	Net.on("WearStyle", function(player, rawId)
		local id = Net.str(rawId, 16)
		local profile = Data.get(player)
		if profile and id and Styles.ById[id] and profile.styles[id] then
			Wardrobe.wear(player, profile, id)
		end
	end)
end

return Wardrobe
