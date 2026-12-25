--!strict
--!native
--!optimize 2
-- Turns the shape in src/shared/Landscape into terrain when the server starts: land, beaches, mountains and the sea.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Shape = require(ReplicatedStorage.Shared.Landscape)
local M = Enum.Material
local CELL = 4 -- Roblox terrain voxels are 4 studs
local Landscape = {}

-- Every zone's cliffs have their own colour. That needs terrain material slots; without them cliffs are plain rock.
local slotOf: { [Enum.Material]: number } = {}
local cliffSlot: { number } = {}
local mode = "slots" -- "slots": own cliff colours, "channels": plain rock, "classic": the oldest way of writing terrain
local function prepareSlots(terrain: any)
	local ok, why = pcall(function()
		for index = 2, 22 do
			local material = terrain:GetMaterialSlot(index)
			if material then
				slotOf[material] = index
			end
		end
		assert(slotOf[M.Rock] and slotOf[M.Grass], "the usual materials are not where they should be")
		local index = 23
		for zone, color in Shape.Cliffs do
			while terrain:GetMaterialSlot(index) ~= nil do
				index += 1
			end
			terrain:SetMaterialSlot(index, M.Rock, "", color)
			cliffSlot[zone] = index
			index += 1
		end
	end)
	if not ok then
		warn("Coloured cliffs are off:", why)
		mode = "channels"
	end
end

-- One tile of land. The edges are on whole cells.
local function sculpt(terrain: any, world: number, fromX: number, toX: number, fromZ: number, toZ: number)
	local nx, nz = (toX - fromX) / CELL, (toZ - fromZ) / CELL
	local isles = {}
	for _, isle in Shape.Isles do
		local reach = isle.radius * 1.7 + 50
		if isle.world == world and isle.center.X + reach > fromX and isle.center.X - reach < toX and isle.center.Z + reach > fromZ and isle.center.Z - reach < toZ then
			table.insert(isles, isle)
		end
	end
	-- heights first, with a border, so slopes are known
	local land, paint, FLOOR, WATER = Shape.land, Shape.paint, Shape.FLOOR, Shape.WATER_LEVEL
	local columns, highest = {}, -math.huge
	for ix = 0, nx + 1 do
		local column = table.create(nz + 2)
		for iz = 0, nz + 1 do
			local height, s, wet, island, isle = land(world, fromX + (ix - 0.5) * CELL, fromZ + (iz - 0.5) * CELL, isles)
			column[iz + 1] = { height, s, wet, island, isle }
			highest = math.max(highest, height)
		end
		columns[ix + 1] = column
	end
	if highest < FLOOR + 1.5 then
		return -- open sea, already there
	end
	local minY = FLOOR - CELL
	local ny = math.ceil((math.max(highest, WATER) - minY) / CELL) + 1
	local function write(how: string)
		local slots, classic = how == "slots", how == "classic"
		local air: any = if slots then 0 else M.Air
		local sand: any = if slots then slotOf[M.Sand] else M.Sand
		local materials, solids, liquids = table.create(nx), table.create(nx), table.create(nx)
		for ix = 1, nx do
			local m, o, w = table.create(ny), table.create(ny), table.create(ny)
			for iy = 1, ny do
				m[iy], o[iy], w[iy] = table.create(nz, air), table.create(nz, 0), table.create(nz, 0)
			end
			for iz = 1, nz do
				local cell = columns[ix + 1][iz + 1]
				local height: number = cell[1]
				local lowest = math.min(columns[ix][iz + 1][1], columns[ix + 2][iz + 1][1], columns[ix + 1][iz][1], columns[ix + 1][iz + 2][1])
				local x, z = fromX + (ix - 0.5) * CELL, fromZ + (iz - 0.5) * CELL
				local skin, cliff = paint(x, z, height, cell[2], cell[3], (height - lowest) / CELL, cell[4], cell[5])
				local theme = if cell[5] then cell[5].theme else cell[4].theme
				local top: any = if not slots then skin elseif cliff then cliffSlot[cliff] else slotOf[skin]
				local under: any = if height < 4 then (if slots then slotOf[M.Ground] else M.Ground) elseif slots then cliffSlot[theme] else M.Rock
				for iy = 1, math.min(ny, math.ceil((math.max(height, WATER) - minY) / CELL)) do
					local low = minY + (iy - 1) * CELL
					local fill = math.clamp((height - low) / CELL, 0, 1)
					if fill > 0 then
						m[iy][iz] = if low > height - 6 then top elseif height < -12 then sand else under
						o[iy][iz] = fill
					end
					if fill < 1 and low < WATER then
						w[iy][iz] = 1
						if classic and fill < 0.5 then
							m[iy][iz], o[iy][iz] = M.Water, 1
						end
					end
				end
			end
			materials[ix], solids[ix], liquids[ix] = m, o, w
		end
		local region = Region3.new(Vector3.new(fromX, minY, fromZ), Vector3.new(toX, minY + ny * CELL, toZ))
		if classic then
			terrain:WriteVoxels(region, CELL, materials, solids)
		elseif slots then
			terrain:WriteVoxelChannels(region, CELL, { SolidMaterialIndex = materials, SolidOccupancy = solids, LiquidOccupancy = liquids })
		else
			terrain:WriteVoxelChannels(region, CELL, { SolidMaterial = materials, SolidOccupancy = solids, LiquidOccupancy = liquids })
		end
	end
	-- there must always be ground to stand on, so fall back to simpler ways of writing it
	local ok, why = pcall(write, mode)
	while not ok do
		warn(`Terrain mode {mode} failed:`, why)
		assert(mode ~= "classic", "no way to write terrain")
		mode = if mode == "slots" then "channels" else "classic"
		ok, why = pcall(write, mode)
	end
end
local TILE = 32 * CELL
local function sculptArea(terrain: any, world: number, fromX: number, toX: number, fromZ: number, toZ: number, pause: () -> ())
	fromX, toX = math.floor(fromX / CELL) * CELL, math.ceil(toX / CELL) * CELL
	fromZ, toZ = math.floor(fromZ / CELL) * CELL, math.ceil(toZ / CELL) * CELL
	for z = fromZ, toZ - CELL, TILE do
		for x = fromX, toX - CELL, TILE do
			sculpt(terrain, world, x, math.min(toX, x + TILE), z, math.min(toZ, z + TILE))
			pause()
		end
	end
end

Landscape.SEA_X, Landscape.SEA_FROM, Landscape.SEA_TO = 768, -1024, 3584 -- the part of the sea that is real water
local function sea(terrain: Terrain, world: number)
	local x, size = (world - 1) * Config.WORLD_GAP, 512
	for fromX = -Landscape.SEA_X, Landscape.SEA_X - size, size do
		for fromZ = Landscape.SEA_FROM, Landscape.SEA_TO - size, size do
			local center = Vector3.new(x + fromX + size / 2, 0, fromZ + size / 2)
			terrain:FillBlock(CFrame.new(center + Vector3.new(0, Shape.FLOOR - CELL / 2, 0)), Vector3.new(size, CELL, size), M.Sand)
			local depth = Shape.WATER_LEVEL - Shape.FLOOR
			terrain:FillBlock(CFrame.new(center + Vector3.new(0, Shape.FLOOR + depth / 2, 0)), Vector3.new(size, depth, size), M.Water)
		end
	end
end

local function build(terrain: Terrain, world: number, pause: () -> ())
	local x = (world - 1) * Config.WORLD_GAP
	local wide = if world == 1 then 300 else Shape.WIDTH
	sculptArea(terrain, world, x - wide, x + wide, if world == 1 then -320 else 0, 170, pause)
	for row = 1, Config.PER_WORLD do
		local from = 170 + (row - 1) * Shape.ROW
		sculptArea(terrain, world, x - Shape.WIDTH, x + Shape.WIDTH, from, from + Shape.ROW, pause)
	end
	for _, isle in Shape.Isles do
		if isle.world == world then
			local r = isle.radius * 1.7 + 40
			local left, right = isle.center.X - r, isle.center.X + r
			-- never over the islands people play on
			if isle.center.Z > -300 and isle.center.Z < 3100 then
				if isle.center.X > x then
					left = math.max(left, x + wide)
				else
					right = math.min(right, x - wide)
				end
			end
			sculptArea(terrain, world, left, right, isle.center.Z - r, isle.center.Z + r, pause)
		end
	end
end

function Landscape.init()
	local terrain = workspace.Terrain
	for material, color in Shape.Colors[1] :: any do -- each player's screen switches these when they enter another world
		terrain:SetMaterialColor(material, color)
	end
	prepareSlots(terrain)
	-- the hub is ready before anyone can stand on it; the rest follows within a few seconds
	task.spawn(function()
		local started = os.clock()
		local function pause()
			if os.clock() - started > 0.02 then
				task.wait()
				started = os.clock()
			end
		end
		started += 1 -- no pause during the first second
		for world = 1, #Config.Worlds do
			sea(terrain, world)
		end
		for world = 1, #Config.Worlds do
			build(terrain, world, pause)
		end
		workspace:SetAttribute("LandReady", true)
	end)
	-- Flat shapes show where everything is while editing in Studio; the terrain replaces them.
	local preview = workspace:FindFirstChild("Map") and (workspace :: any).Map:FindFirstChild("GroundPreview")
	if preview then
		preview:Destroy()
	end
end
return Landscape
