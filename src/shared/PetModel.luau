--!strict
-- Builds any pet from its drawing in the PetLooks modules.
local Config = require(script.Parent.Config)
local Sculpt = require(script.Parent.Sculpt)
local PetLooks = table.clone(require(script.Parent.PetLooks))
for _, more in { require(script.Parent.PetLooksDream), require(script.Parent.PetLooksBeyond) } do
	for name, draw in more do
		PetLooks[name] = draw
	end
end
local Pets = require(script.Parent.Pets)
local PetModel = {}

local GOLD = Color3.fromRGB(255, 200, 60)
local KEEP = { Eye = true, Glint = true, Mouth = true, Iris = true, Tongue = true } -- never recoloured, except by Inverted
-- The client's Meshes module puts in its own function: a sculpted model (and whether it's painted already), or nil.
PetModel.sculpted = nil :: ((string, string?) -> (Model?, boolean?))?

-- How each finish repaints a part.
local PAINT: { [string]: (BasePart) -> () } = {
	Shiny = function(part)
		local h, s, v = part.Color:ToHSV()
		part.Color = Color3.fromHSV(h, math.min(1, s * 1.15), math.min(1, v * 1.08)):Lerp(Color3.new(1, 1, 1), 0.12)
		part.Reflectance = if part.Material == Enum.Material.Neon then 0 else 0.32
	end,
	Golden = function(part)
		local shade = part.Color.R * 0.3 + part.Color.G * 0.55 + part.Color.B * 0.15
		part.Color = Color3.fromRGB(190, 112, 14):Lerp(Color3.fromRGB(255, 232, 130), shade)
		part.Reflectance = if part.Material == Enum.Material.Neon then 0 else 0.25
	end,
	Rainbow = function(part)
		local spot = part.CFrame.Position
		part.Color = Color3.fromHSV((spot.Y * 0.16 + spot.Z * 0.12 + 0.6) % 1, 0.55, 1)
	end,
	Inverted = function(part)
		part.Color = Color3.new(1 - part.Color.R, 1 - part.Color.G, 1 - part.Color.B)
	end,
}

-- Just the drawing. `recipe` marks the limbs for the sculpting tool.
function PetModel.draw(petId: string, recipe: boolean?): Model
	local model = Instance.new("Model")
	model.Name = petId
	if recipe then
		model:SetAttribute("Recipe", true)
	end
	PetLooks[petId](Sculpt(model, Pets.Defs[petId].colors))
	return model
end

-- The pet faces -Z and stands on y = -1. Its PrimaryPart is the first part that was drawn.
-- All parts are anchored; move the model with PivotTo or per-part offsets. Sizes are up to the caller: see PetModel.scale.
function PetModel.build(petId: string, variant: string?, mutation: string?): Model
	local def = Pets.Defs[petId]
	local sculpted: Model?, painted: boolean? = nil, false
	if PetModel.sculpted then
		sculpted, painted = PetModel.sculpted(petId, variant)
	end
	local model = sculpted or PetModel.draw(petId)

	local paint = variant and PAINT[variant]
	if paint and not painted then
		for _, part in model:GetChildren() do
			if part:IsA("BasePart") and part.Name ~= "Outline" and (variant == "Inverted" or not KEEP[part.Name]) then
				paint(part)
			end
		end
	end
	local order = (Config.Rarities :: any)[def.rarity].order
	if variant or mutation or order >= 5 then
		local sparkle = Instance.new("ParticleEmitter")
		sparkle.Color = ColorSequence.new(
			if mutation
				then Config.Mutations[mutation].color
				elseif variant == "Golden" then GOLD
				elseif variant then (Config.Variants :: any)[variant].color
				else (Config.Rarities :: any)[def.rarity].color
		)
		sparkle.LightEmission = 0.8
		sparkle.Size = NumberSequence.new(0.35, 0)
		sparkle.Lifetime = NumberRange.new(0.6, 1)
		sparkle.Speed = NumberRange.new(0.5, 1.5)
		sparkle.SpreadAngle = Vector2.new(180, 180)
		sparkle.Rate = if mutation then 9 else 3 + math.max(0, order - 4) * 2
		sparkle.Parent = model.PrimaryPart
	end
	return model
end

function PetModel.scale(size: string?): number
	return if size then (Config.Sizes :: any)[size].scale else 1
end

-- Middle and radius of a model, so any shape of pet fits its picture.
function PetModel.bounds(model: Model): (Vector3, number)
	local low, high = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			local cf, half = part.CFrame, part.Size / 2
			local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
			local reach = Vector3.new(
				math.sqrt((r.X * half.X) ^ 2 + (u.X * half.Y) ^ 2 + (l.X * half.Z) ^ 2),
				math.sqrt((r.Y * half.X) ^ 2 + (u.Y * half.Y) ^ 2 + (l.Y * half.Z) ^ 2),
				math.sqrt((r.Z * half.X) ^ 2 + (u.Z * half.Y) ^ 2 + (l.Z * half.Z) ^ 2)
			)
			low, high = low:Min(cf.Position - reach), high:Max(cf.Position + reach)
		end
	end
	local size = high - low
	return (low + high) / 2, math.max(size.Y * 1.04 + size.Z * 0.14, size.X * 0.92 + size.Z * 0.42) / 2
end

return PetModel
