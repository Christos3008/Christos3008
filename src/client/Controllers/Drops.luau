-- Loot you can see: coins and gems burst out of beaten monsters, bounce, and rush to the player.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Meshes = require(script.Parent.Meshes)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)

local Drops = {}
local random = Random.new()
local player = Players.LocalPlayer
local folder
local pools = { coin = {}, gem = {}, star = {} }
local live = {}
local MOST = 80
local HIDE = CFrame.new(0, -500, 0)

local LOOKS = {
	coin = { shape = Enum.PartType.Cylinder, size = Vector3.new(0.32, 1.5, 1.5), color = Color3.fromRGB(255, 200, 44), material = Enum.Material.SmoothPlastic, shine = 0.15 },
	gem = { shape = Enum.PartType.Block, size = Vector3.new(0.95, 0.95, 0.95), color = Color3.fromRGB(86, 204, 255), material = Enum.Material.Glass, shine = 0.3 },
	star = { shape = Enum.PartType.Ball, size = Vector3.new(1.1, 1.1, 1.1), color = Color3.fromRGB(255, 240, 140), material = Enum.Material.Neon, shine = 0 },
}
local function take(kind)
	local part = table.remove(pools[kind])
	if part and not part:IsA("MeshPart") and Meshes.ready(`loot/{kind}`) then -- made before the real one was here
		part:Destroy()
		part = nil
	end
	if not part then
		local model = Meshes.make(`loot/{kind}`)
		part = model and model:FindFirstChildOfClass("MeshPart")
		if not part then
			local look = LOOKS[kind]
			part = Instance.new("Part")
			part.Shape, part.Size, part.Color, part.Material, part.Reflectance = look.shape, look.size, look.color, look.material, look.shine
		end
		part.Name = kind
		part.Anchored = true
		part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
		part.CFrame = HIDE
		part.Parent = folder
	end
	return part
end

-- kind: "coin" | "gem" | "star". The pieces only show what the server already paid.
function Drops.burst(position, kind, count)
	if not folder then
		return
	end
	if State.profile.settings.lowDetail then
		count = math.ceil(count / 3)
	end
	for _ = 1, math.min(count, MOST - #live) do
		local angle, out = random:NextNumber(0, math.pi * 2), random:NextNumber(5, 17)
		table.insert(live, {
			kind = kind,
			part = take(kind),
			at = position + Vector3.new(0, 2.2, 0),
			speed = Vector3.new(math.cos(angle) * out, random:NextNumber(26, 44), math.sin(angle) * out),
			floor = position.Y + 0.9,
			spin = random:NextNumber(0, 6.28),
			born = os.clock(),
			wait = random:NextNumber(0.5, 0.95),
		})
	end
end

function Drops.start()
	folder = Instance.new("Folder")
	folder.Name = "Drops"
	folder.Parent = workspace
	for kind in LOOKS do
		Meshes.want(`loot/{kind}`, nil, 2)
	end
	local parts, frames = {}, {}
	RunService.Heartbeat:Connect(function(dt)
		if #live == 0 then
			return
		end
		table.clear(parts)
		table.clear(frames)
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local clock = os.clock()
		for i = #live, 1, -1 do
			local drop = live[i]
			local age = clock - drop.born
			local done = age > 4
			if age < drop.wait or not root then
				drop.speed -= Vector3.new(0, 110 * dt, 0)
				drop.at += drop.speed * dt
				if drop.at.Y < drop.floor then
					drop.at = Vector3.new(drop.at.X, drop.floor, drop.at.Z)
					drop.speed = Vector3.new(drop.speed.X * 0.5, -drop.speed.Y * 0.42, drop.speed.Z * 0.5)
				end
			else -- faster and faster towards the player
				local goal = root.Position
				local gap = goal - drop.at
				local pull = 26 + (age - drop.wait) * 190
				if gap.Magnitude < math.max(2.5, pull * dt) then
					done = true
					if drop.kind == "coin" then
						Sound.coin()
					else
						Sound.play("gem")
					end
				else
					drop.at += gap.Unit * pull * dt
				end
			end
			table.insert(parts, drop.part)
			if done then
				table.insert(frames, HIDE)
				table.insert(pools[drop.kind], drop.part)
				live[i] = live[#live]
				live[#live] = nil
			else
				table.insert(frames, CFrame.new(drop.at) * CFrame.Angles(0, drop.spin + clock * 7, if drop.kind == "gem" then 0.2 else 0))
			end
		end
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end)
end

return Drops
