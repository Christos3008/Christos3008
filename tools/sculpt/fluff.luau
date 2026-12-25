-- Tufts for the furry and feathered ones: cheeks, a shock of hair, a bib and the tip of the tail. They are found from
-- the drawing itself: the head is where the eyes are. Only the sculpted models get them.
local roblox = require("@lune/roblox")
local Vector3, CFrame, Enum = roblox.Vector3, roblox.CFrame, roblox.Enum
local V = Vector3.new

local FACE = { Eye = true, Iris = true, Glint = true, Cheek = true, Mouth = true, Lid = true, Fang = true, Tongue = true }

return function(model, what, colors)
	local rounds, all = {}, {}
	local eyes, eye = 0, Vector3.zero
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			if part.Name == "Eye" then
				eyes += 1
				eye += part.CFrame.Position
			end
			if not FACE[part.Name] and part.Transparency < 0.05 and part.Material ~= Enum.Material.Neon then
				table.insert(all, part)
				if part:FindFirstChildOfClass("SpecialMesh") then
					table.insert(rounds, part)
				end
			end
		end
	end
	if eyes == 0 then
		return 0
	end
	eye /= eyes
	-- 1 on the surface of an ellipsoid, less inside
	local function depth(part, p)
		return (part.CFrame:PointToObjectSpace(p) / (part.Size / 2)).Magnitude
	end
	local function volume(part)
		return part.Size.X * part.Size.Y * part.Size.Z
	end
	local head = nil
	for _, part in rounds do
		if depth(part, eye) < 1.45 and not part:GetAttribute("Limb") and (not head or volume(part) > volume(head)) then
			head = part
		end
	end
	if not head then
		return 0
	end
	local c, h = head.CFrame.Position, head.Size / 2
	local s = (h.X + h.Y) / 2 / 0.8
	local count = 0
	-- one curved lock, thick at the root
	local function lock(p, q, r, thick, color, limb)
		local points = {}
		for i = 0, 7 do
			local t = i / 7
			local spot = p:Lerp(q, t):Lerp(q:Lerp(r, t), t)
			local wide = thick * (1 - t ^ 1.7) + 0.022
			table.insert(points, string.format("%.3f,%.3f,%.3f,%.3f", spot.X, spot.Y, spot.Z, wide))
		end
		local part = roblox.Instance.new("Part")
		part.Name, part.Size, part.CFrame, part.Color = "Part", Vector3.one, CFrame.identity, color
		part.Material = Enum.Material.SmoothPlastic
		part:SetAttribute("Form", `T {table.concat(points, ";")} 1 - -`)
		if limb then
			part:SetAttribute("Limb", limb)
		end
		part.Parent = model
		count += 1
	end
	-- is something else already there?
	local function taken(p, but, room)
		for _, part in all do
			if part ~= head and part.Color ~= but and not part:GetAttribute("Form") and volume(part) > 0.01 then
				local q = part.CFrame:PointToObjectSpace(p)
				local half = part.Size / 2 + Vector3.one * room
				if math.abs(q.X) < half.X and math.abs(q.Y) < half.Y and math.abs(q.Z) < half.Z then
					return true
				end
			end
		end
		return false
	end
	-- what colour is the skin here?
	local function skin(p, base)
		local best, color = 1.12, base
		for _, part in rounds do
			local d = depth(part, p)
			if d < best and volume(part) > volume(head) * 0.06 and part ~= head then
				best, color = d, part.Color
			end
		end
		return color
	end

	if string.find(what, "cheek") then
		for i, spot in { { 0.02, 0.8 }, { -0.36, 1 }, { -0.7, 0.72 } } do
			local y, long = spot[1], spot[2]
			local d = V(math.sqrt(1 - y * y), y, 0.02 + i * 0.03).Unit
			local root = c + h * d * 0.8
			local out = (d / h).Unit
			local tip = c + h * d + (out * 0.36 + V(0, -0.17, 0.08)) * s * long
			local color = skin(c + h * d * 0.98, head.Color)
			if not taken(c + h * d + out * 0.14 * s, color, 0.02) then
				for _, side in { 1, -1 } do
					local function m(p)
						return V(c.X + (p.X - c.X) * side, p.Y, p.Z)
					end
					lock(m(root), m(c + h * d + out * 0.2 * s * long), m(tip), 0.2 * s, color)
				end
			end
		end
	end
	if string.find(what, "hair") then
		local top = c + V(0, h.Y, -h.Z * 0.15)
		if not taken(top + V(0, 0.16 * s, 0), nil, 0) then
			for _, spot in { { -0.2, 0.3, 0.02 }, { 0.2, 0.32, 0.04 }, { 0.02, 0.46, -0.06 } } do
				local root = c + V(spot[1] * h.X, h.Y * 0.8, -h.Z * 0.15)
				lock(root, root + V(spot[1] * 0.35, 0.42, -0.02) * s, root + V(spot[1] * 1.3, spot[2] + 0.2, -0.2 + spot[3]) * s, 0.16 * s, head.Color)
			end
		end
	end
	if string.find(what, "bib") then
		local body = nil
		for _, part in rounds do
			if part ~= head and part.CFrame.Position.Y < c.Y and not part:GetAttribute("Limb") and math.abs(part.CFrame.Position.X) < 0.05 and (not body or volume(part) > volume(body)) then
				body = part
			end
		end
		if body and volume(body) > volume(head) * 0.25 then
			local b, k = body.CFrame.Position, body.Size / 2
			local high = math.clamp((c.Y - h.Y * 0.75 - b.Y) / k.Y, -0.2, 0.75) -- just under the chin
			local color = colors[tonumber(string.match(what, "bib(%d)")) or 2]
			local seen = false
			for _, part in rounds do
				seen = seen or part.Color == color
			end
			color = if seen then color else body.Color
			local z = -math.sqrt(1 - high * high)
			for _, x in { 0, -0.34, 0.34, -0.62, 0.62 } do
				local far = 1 - math.abs(x) * 0.55
				local d = V(x, high, z * math.sqrt(math.max(0.1, 1 - x * x)))
				local root = b + k * d * 0.84
				local out = (d / k).Unit
				lock(root + V(0, 0.12, 0) * s, b + k * d + (out * 0.2 + V(x * 0.1, -0.06, 0)) * s, b + k * d + (out * 0.1 + V(x * 0.22, -0.42 * far, 0)) * s, 0.2 * s, color)
			end
		end
	end
	if string.find(what, "tail") then
		-- a curved tail ends in a brush, a round one gets rough
		for _, part in model:GetChildren() do
			local form, limb = part:GetAttribute("Form"), part:GetAttribute("Limb")
			if limb and string.sub(limb, 1, 4) == "Tail" and form and string.sub(form, 1, 1) == "T" and not part:GetAttribute("Done") then
				local words = string.split(form, " ")
				if words[5] ~= "-" then
					continue -- the stripe before the last
				end
				local points = string.split(words[2], ";")
				local function point(i)
					local n = string.split(points[i], ",")
					return V(tonumber(n[1]), tonumber(n[2]), tonumber(n[3])), tonumber(n[4])
				end
				local tip, thick = point(#points)
				local before = point(math.max(1, #points - 2))
				local way = (tip - before).Unit
				local side = way:Cross(V(1, 0, 0.01)).Unit
				local wide = math.max(thick, 0.1)
				lock(tip - way * wide * 0.6, tip + way * wide * 0.9 + V(0, 0.1, 0) * wide, tip + way * wide * 2 + V(0, 0.5, 0) * wide, wide * 0.92, part.Color, limb)
				for i = 0, 2 do
					local a = (i + 0.5) * math.pi * 2 / 3
					local o = (V(1, 0, 0) * math.cos(a) + side * math.sin(a)) * wide
					lock(tip - way * wide * 2.6 + o * 0.45, tip - way * wide * 0.8 + o * 1.1, tip + way * wide * 0.5 + o * 1.25, wide * 0.5, part.Color, limb)
				end
			end
		end
	end
	return count
end
