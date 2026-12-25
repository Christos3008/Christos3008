-- Splits a pet or monster into the limbs that move on their own, and poses all of it every frame:
-- wings flap, legs trot, ears and tails wag, and sculpted bodies squash and stretch.
local Rig = {}
local GROUND = Vector3.new(0, -1, 0) -- models are drawn standing here
local PHASE = { FR = 0, BL = 0, FL = math.pi, BR = math.pi } -- legs move in pairs, corner to corner
local random = Random.new()

-- scale: how much bigger than drawn. Everything is measured from the point on the ground below the creature.
function Rig.new(model, scale)
	local pivot = model:GetPivot().Position
	if scale ~= 1 then
		model:ScaleTo(scale)
	end
	local ground = CFrame.new(pivot + (GROUND - pivot) * scale)
	local rig = {
		model = model,
		parts = {},
		offsets = {}, -- from the ground, or from the joint of its limb
		of = {}, -- [part] = its limb
		limbs = {},
		wings = false,
		legs = false,
		flap = random:NextNumber(0, 6.28),
		step = random:NextNumber(0, 6.28),
		wag = random:NextNumber(0, 6.28),
		gait = 0,
		flat = 0, -- how squashed it is right now
		sizes = nil, -- only sculpted ones can squash
	}
	local byName = {}
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
			local index = #rig.parts + 1
			local offset = ground:ToObjectSpace(part.CFrame)
			local text = part:GetAttribute("Limb")
			if text then
				local limb = byName[text]
				if not limb then
					local name, place = table.unpack(string.split(text, "@"))
					local x, y, z = table.unpack(string.split(place, ","))
					local kind = string.match(name, "^[A-Z][a-z]+")
					limb = {
						kind = kind,
						side = if string.sub(name, -1) == "L" then -1 else 1,
						phase = PHASE[string.sub(name, -2)] or 0,
						joint = CFrame.new((Vector3.new(tonumber(x), tonumber(y), tonumber(z)) - GROUND) * scale),
						now = CFrame.identity,
					}
					byName[text] = limb
					table.insert(rig.limbs, limb)
					rig.wings = rig.wings or kind == "Wing"
					rig.legs = rig.legs or kind == "Leg"
				end
				offset = limb.joint:ToObjectSpace(offset)
				rig.of[index] = limb
			end
			rig.parts[index], rig.offsets[index] = part, offset
		end
	end
	if model.PrimaryPart and model.PrimaryPart:IsA("MeshPart") then
		rig.sizes, rig.rest = {}, table.clone(rig.offsets)
		for i, part in rig.parts do
			rig.sizes[i] = part.Size
		end
		for _, limb in rig.limbs do
			limb.rest = limb.joint
		end
	end
	return rig
end

-- 0.2 = a fifth lower and a little wider; below zero stretches
function Rig.squash(rig, amount)
	if not rig.sizes or math.abs(amount - rig.flat) < 0.012 and (amount ~= 0 or rig.flat == 0) then
		return
	end
	rig.flat = amount
	local by = Vector3.new(1 + amount * 0.55, 1 - amount, 1 + amount * 0.55)
	for i, part in rig.parts do
		part.Size = rig.sizes[i] * by
		local rest = rig.rest[i]
		rig.offsets[i] = rest - rest.Position + rest.Position * by
	end
	for _, limb in rig.limbs do
		limb.joint = CFrame.new(limb.rest.Position * by)
	end
end

-- Adds every part and its place to the two lists. gait: 0 standing, 1 on the move. frame: the ground under it, facing -Z.
function Rig.pose(rig, frame, dt, gait, parts, frames)
	rig.gait += (gait - rig.gait) * math.min(1, dt * 8)
	local go = rig.gait
	rig.flap += dt * (5 + 13 * go)
	rig.step += dt * 11
	rig.wag += dt * (4 + 7 * go)
	for _, limb in rig.limbs do
		local kind, side, swing = limb.kind, limb.side, nil
		if kind == "Wing" then
			local a = math.sin(rig.flap) * (0.2 + 0.38 * go) + 0.06
			swing = CFrame.Angles(0, side * a * 0.3, side * a)
		elseif kind == "Leg" then
			swing = CFrame.Angles(math.sin(rig.step + limb.phase) * 0.62 * go, 0, 0)
		elseif kind == "Ear" then
			swing = CFrame.Angles(go * (0.22 + math.sin(rig.step) * 0.14), 0, side * math.sin(rig.wag * 0.5) * 0.07)
		else
			swing = CFrame.Angles(math.sin(rig.wag * 0.5) * 0.07, math.sin(rig.wag) * (0.26 + 0.14 * go), 0)
		end
		limb.now = frame * limb.joint * swing
	end
	local n = #parts
	for i, part in rig.parts do
		local limb = rig.of[i]
		parts[n + i] = part
		frames[n + i] = (if limb then limb.now else frame) * rig.offsets[i]
	end
end

return Rig
