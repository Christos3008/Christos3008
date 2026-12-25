-- One model as text for the sculpting tool: see tools/sculpt/sculpt.cpp
local Recipe = {}

local function digits(value)
	return (string.gsub(string.gsub(string.format("%.4f", value), "0+$", ""), "%.$", ""))
end
function Recipe.shape(part)
	if part.ClassName == "WedgePart" then
		return "W"
	end
	local mesh = part:FindFirstChildOfClass("SpecialMesh")
	if mesh and mesh.MeshType.Name == "Sphere" then
		return "E"
	end
	local shape = part.Shape.Name
	return if shape == "Ball" then "S" elseif shape == "Cylinder" then "C" elseif shape == "Wedge" then "W" else "B"
end
-- `pivot` (a CFrame) becomes the middle of the model; `scale` is divided out
function Recipe.model(key, kind, model, pivot, scale)
	local rows = { `M {string.gsub(key, " ", "_")} {kind}` }
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			local cf = if pivot then pivot:ToObjectSpace(part.CFrame) else part.CFrame
			local s = 1 / (scale or 1)
			local n = { cf:GetComponents() }
			for i = 1, 3 do
				n[i] *= s
			end
			for i, value in n do
				n[i] = digits(value)
			end
			local size, color = part.Size * s, part.Color
			table.insert(
				rows,
				`P {Recipe.shape(part)} {digits(size.X)} {digits(size.Y)} {digits(size.Z)} {table.concat(n, " ")} {math.round(color.R * 255)} {math.round(color.G * 255)} {math.round(color.B * 255)} {part.Material.Name} {digits(
					part.Transparency
				)} {digits(part.Reflectance)} {part.Name} {part:GetAttribute("Limb") or "-"} {part:GetAttribute("Form") or "-"}`
			)
		end
	end
	return table.concat(rows, "\n")
end
return Recipe
