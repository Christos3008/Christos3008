--!strict
-- Sculpts the islands as smooth terrain when the server starts. Edit src/shared/Landscape to change their shape.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shape = require(ReplicatedStorage.Shared.Landscape)
local M = Enum.Material
local CELL = 4 -- Roblox terrain voxels are 4 studs
local Landscape = {}

local function sculpt(terrain: Terrain, island: Shape.Island)
	local reach = math.ceil((island.radius + 12) / CELL) * CELL
	local cx, cz = math.round(island.center.X / CELL) * CELL, math.round(island.center.Z / CELL) * CELL
	local minY, maxY = -math.ceil((island.radius * 0.62 + 28) / CELL) * CELL, 16
	local materials, occupancies = {}, {}
	local nx, ny = reach * 2 / CELL, (maxY - minY) / CELL
	for ix = 1, nx do
		local planeM, planeO = {}, {}
		for iy = 1, ny do
			planeM[iy], planeO[iy] = table.create(nx, M.Air), table.create(nx, 0)
		end
		local x = cx - reach + (ix - 0.5) * CELL
		for iz = 1, nx do
			local z = cz - reach + (iz - 0.5) * CELL
			local height, solid, wet = Shape.surface(island, x, z)
			if solid > 0 then
				local bottom = Shape.bottom(island, x, z)
				local patch = math.noise(x * 0.05, z * 0.05, 9.1)
				-- lava runs in thin cracks; other islands get soft patches
				local top = if island.alt and (if island.alt == M.CrackedLava then math.abs(patch) < 0.05 else patch > 0.28) then island.alt else island.top
				if wet and island.liquid == M.Water then
					top = M.Sand
				end
				for iy = 1, ny do
					local low = minY + (iy - 1) * CELL
					local fill = math.min(math.clamp((height - low) / CELL, 0, 1), math.clamp((low + CELL - bottom) / CELL, 0, 1)) * solid
					local liquid = if wet then math.clamp((Shape.WATER_LEVEL - low) / CELL, 0, 1) * solid else 0
					if liquid > fill and low >= height - CELL then
						planeM[iy][iz], planeO[iy][iz] = island.liquid, liquid
					elseif fill > 0 then
						planeM[iy][iz] = if low > height - 7 then top elseif low > -14 then M.Ground else M.Rock
						planeO[iy][iz] = fill
					end
				end
			end
		end
		materials[ix], occupancies[ix] = planeM, planeO
	end
	terrain:WriteVoxels(Region3.new(Vector3.new(cx - reach, minY, cz - reach), Vector3.new(cx + reach, maxY, cz + reach)), CELL, materials :: any, occupancies :: any)
end

function Landscape.init()
	local terrain = workspace.Terrain
	for material, color in Shape.Colors[1] :: any do -- each player's screen switches these when they enter another world
		terrain:SetMaterialColor(material, color)
	end
	for _, island in Shape.Islands do
		if island.world == 1 then
			sculpt(terrain, island)
		end
	end
	task.spawn(function() -- nobody can reach the other worlds in the first seconds
		for _, island in Shape.Islands do
			if island.world > 1 then
				task.wait()
				sculpt(terrain, island)
			end
		end
	end)
	-- Flat discs show where the islands are while editing in Studio; the terrain replaces them.
	local preview = workspace:FindFirstChild("Map") and (workspace :: any).Map:FindFirstChild("GroundPreview")
	if preview then
		preview:Destroy()
	end
end
return Landscape
