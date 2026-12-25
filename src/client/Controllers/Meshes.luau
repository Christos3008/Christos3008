--!native
-- Builds real 3D models on this device from the packed ones that the server hands out (made by tools/sculpt).
-- Until a model is ready, or when Roblox doesn't allow meshes made by scripts in this game, everything shows the simpler
-- drawing made of parts instead. Roblox has a switch for it: Experience Settings > Security > Allow Mesh / Image APIs.
local AssetService = game:GetService("AssetService")
local EncodingService = game:GetService("EncodingService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local MonsterModel = require(ReplicatedStorage.Shared.MonsterModel)
local PetModel = require(ReplicatedStorage.Shared.PetModel)
local State = require(script.Parent.State)

local Meshes = { works = nil } -- nil until tried
local FACE = { Eye = true, Glint = true, Mouth = true, Cheek = true, Lid = true, Fang = true, Iris = true, Tongue = true } -- no outline
local PLAIN = { Eye = true, Glint = true, Mouth = true, Iris = true, Tongue = true } -- never painted over
local LINE, LINE_WIDTH = Color3.fromRGB(35, 26, 51), 0.045
local BUSY = 6 -- models on their way at the same time, few enough that important ones come soon
local OPEN = 10 -- unfinished meshes at the same time: Roblox gives them little memory
local PATIENCE, TRIES = 12, 3
local FULL = "no memory left for meshes"

-- soft shadows are baked into the corners of every model, slightly purple
local TINTS = {}
for i = 0, 255 do
	local dark = 1 - math.min(1, i / 63) ^ 0.9
	TINTS[i] = Color3.new(1 - 0.5 * dark, 1 - 0.58 * dark, 1 - 0.4 * dark)
end
local HUES = {}
for i = 0, 255 do
	HUES[i] = Color3.fromHSV(i / 256, 0.55, 1)
end

-- the worker does a little every frame ------------------------------------------------
local deadline = 0
local jobs = {}
local function breathe()
	if os.clock() > deadline then
		coroutine.yield()
	end
end

-- Unpacks one piece: small steps from point to point, see pack() in tools/sculpt/sculpt.cpp.
local function decode(data, at, sx, sy, sz)
	local count, triangles = buffer.readu16(data, at), buffer.readu16(data, at + 2)
	local low, high = at + 8, at + 8 + 3 * count
	local skin = low + 6 * count
	local points, normals, light, rims = table.create(count), table.create(count), table.create(count), table.create(count)
	local x, y, z, u, v, l = 0, 0, 0, 0, 0, 0
	local read = buffer.readu8
	for i = 0, count - 1 do
		local a = read(data, low + i) + 256 * read(data, high + i)
		local b = read(data, low + count + i) + 256 * read(data, high + count + i)
		local c = read(data, low + 2 * count + i) + 256 * read(data, high + 2 * count + i)
		x += if a % 2 == 0 then a / 2 else -(a + 1) / 2
		y += if b % 2 == 0 then b / 2 else -(b + 1) / 2
		z += if c % 2 == 0 then c / 2 else -(c + 1) / 2
		points[i + 1] = Vector3.new((x / 1023 - 0.5) * sx, (y / 1023 - 0.5) * sy, (z / 1023 - 0.5) * sz)
		u = (u + read(data, skin + i)) % 256
		v = (v + read(data, skin + count + i)) % 256
		l = (l + read(data, skin + 2 * count + i)) % 256
		local nx, nz = u / 63 - 1, v / 63 - 1
		local ny = 1 - math.abs(nx) - math.abs(nz)
		if ny < 0 then
			local fold = (1 - math.abs(nz)) * (if nx >= 0 then 1 else -1)
			nz = (1 - math.abs(nx)) * (if nz >= 0 then 1 else -1)
			nx = fold
		end
		normals[i + 1] = Vector3.new(nx, ny, nz).Unit
		light[i + 1] = l
		rims[i + 1] = read(data, skin + 3 * count + i)
		if i % 128 == 127 then
			breathe()
		end
	end
	local corners = table.create(triangles * 3)
	local p, newest = skin + 4 * count, 0
	for i = 1, triangles * 3 do
		local step = read(data, p)
		p += 1
		if step == 255 then
			step = buffer.readu16(data, p)
			p += 2
		end
		corners[i] = newest - step + 1
		if step == 0 then
			newest += 1
		end
		if i % 512 == 511 then
			breathe()
		end
	end
	return { points = points, normals = normals, light = light, rims = rims, corners = corners }
end

local ATTRIBUTE = Enum.MeshAttribute
local filling = nil -- the mesh being filled, in case something goes wrong halfway
-- points, corners (three per triangle) and optionally normals and colours → EditableMesh, or nil when there's no memory left
local function fill(points, corners, normals, colors)
	local mesh = AssetService:CreateEditableMesh()
	if not mesh then
		return nil
	end
	filling = mesh
	local ids = mesh:BatchAdd(ATTRIBUTE.Vertex, points)
	breathe()
	local faces = table.create(#corners // 3)
	for i = 1, #corners, 3 do
		faces[(i + 2) // 3] = { ids[corners[i]], ids[corners[i + 1]], ids[corners[i + 2]] }
	end
	breathe()
	local faceIds = mesh:BatchAdd(ATTRIBUTE.Face, faces)
	if normals then
		for _, set in { mesh:BatchAdd(ATTRIBUTE.Normal, normals), mesh:BatchAdd(ATTRIBUTE.Color, colors, table.create(#colors, 1)) } do
			breathe()
			local list = table.create(#faces)
			for i = 1, #corners, 3 do
				list[(i + 2) // 3] = { set[corners[i]], set[corners[i + 1]], set[corners[i + 2]] }
			end
			mesh:BatchSetFaceAttributes(faceIds, list)
		end
		breathe()
		mesh:RemoveUnused()
	end
	filling = nil
	return mesh
end

-- Freezes a mesh, which hands its memory back, and wraps it into a part.
local open = 0
local OPTIONS = { CollisionFidelity = Enum.CollisionFidelity.Box }
local function finish(mesh, done)
	open += 1
	task.spawn(function()
		local ok, result = pcall(function()
			local content = Content.fromObject(mesh)
			local fine, answer, frozen = pcall(function()
				return AssetService:CreateDataModelContentAsync(content)
			end)
			local solid = fine and answer == Enum.CreateContentResult.Success
			local part = AssetService:CreateMeshPartAsync(if solid then frozen else content, OPTIONS)
			if solid then
				mesh:Destroy()
			end
			part.Anchored = true
			part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
			return part
		end)
		open -= 1
		done(if ok then result else nil, if ok then nil else result)
	end)
end

-- Pieces are shared: the same eyes look out of many faces.
local pieces = {} -- [id] = { part, size, waiting }
local function piece(id, size, make, done)
	local known = pieces[id]
	if known then
		if known.part then
			done(known)
		else
			table.insert(known.waiting, done)
		end
		return
	end
	known = { part = nil, size = size, waiting = { done } }
	pieces[id] = known
	while open >= OPEN do
		coroutine.yield()
	end
	local ok, mesh = pcall(make)
	for _ = 1, 30 do -- no memory: some may come back when others are finished
		if mesh or not ok then
			break
		end
		coroutine.yield()
		if open == 0 then
			ok, mesh = pcall(make)
		end
	end
	local function tell(part, why)
		local waiting = known.waiting
		known.part, known.waiting = part, {}
		if not part then
			pieces[id] = nil
		end
		for _, fn in waiting do
			fn(if part then known else nil, why)
		end
	end
	if ok and mesh then
		finish(mesh, tell)
	else
		if filling then
			pcall(filling.Destroy, filling)
			filling = nil
		end
		tell(nil, if ok then FULL else mesh)
	end
end

-- models ----------------------------------------------------------------------------
local entries = {} -- [name] = entry; painted ones are called "<key>|<paint>"
local wanted = { {}, {}, {} } -- waiting to be asked for, by importance; the last in the list goes first
local packs = {} -- [key] = packed model
local busy, built, strikes = 0, 0, 0

local function settle(entry, model, why)
	busy -= 1
	if model then
		built += 1
		strikes = 0
		entry.state, entry.model = "ready", model
	else
		strikes += 1
		entry.state = "failed"
		warn(`{entry.name} stays simple: {why}`)
		if strikes >= 4 or why == FULL then
			Meshes.works = false -- keep what is there, stop asking for more
		end
	end
	local waiting = entry.waiting
	entry.waiting = {}
	for _, fn in if model then waiting else {} do
		task.spawn(fn)
	end
end

-- how a piece of a rainbow pet is coloured: from the ground up, all in one flow
local function rainbow(shape, y, z)
	local colors = table.create(#shape.points)
	for i, point in shape.points do
		local hue, tint = HUES[math.floor(((point.Y + y) * 0.16 + (point.Z + z) * 0.12 + 0.6) * 256) % 256], TINTS[shape.light[i]]
		colors[i] = Color3.new(hue.R * tint.R, hue.G * tint.G, hue.B * tint.B)
	end
	return colors
end

-- The dark line around a model: everything that moves together, a little larger and inside out.
local function outline(shapes)
	local points, corners = {}, {}
	local low, high = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, entry in shapes do
		local shape, at = entry.unfold(), entry.at
		local new = {}
		local rims, from = shape.rims, shape.corners
		for i = 1, #from, 3 do
			local a, b, c = from[i], from[i + 2], from[i + 1]
			if rims[a] + rims[b] + rims[c] > 0 then
				for _, corner in { a, b, c } do
					local index = new[corner]
					if not index then
						local point = shape.points[corner] + at + shape.normals[corner] * (LINE_WIDTH * rims[corner] / 7)
						index = #points + 1
						points[index], new[corner] = point, index
						low, high = low:Min(point), high:Max(point)
					end
					table.insert(corners, index)
				end
			end
			if i % 384 == 1 then
				breathe()
			end
		end
	end
	if #corners == 0 then
		return nil
	end
	local middle = (low + high) / 2
	for i, point in points do
		points[i] = point - middle
	end
	return points, corners, middle, high - low
end

local function assemble(entry)
	local data = EncodingService:DecompressBuffer(packs[entry.key], Enum.CompressionAlgorithm.Zstd)
	breathe()
	local length = buffer.readu32(data, 0)
	local header = HttpService:JSONDecode(buffer.readstring(data, 4, length))
	local model = Instance.new("Model")
	model.Name = entry.key
	local left, failed = 1, nil
	local function arrived(why)
		left -= 1
		failed = failed or why
		if left == 0 then
			settle(entry, if failed then nil else model, failed)
		end
	end
	local function put(group, known, size)
		local part = known.part:Clone()
		local grow = size.Magnitude / known.size.Magnitude
		if math.abs(grow - 1) > 0.004 then
			part.Size *= grow
		end
		for key, value in group do
			part[key] = value
		end
		return part
	end
	local lines = {} -- [limb] = shapes
	local body, most = nil, 0
	local palette = nil -- things of the map: many colours in one piece, and no outline
	if header.c then
		palette = {}
		for i = 1, #header.c, 6 do
			table.insert(palette, Color3.fromHex(string.sub(header.c, i, i + 5)))
		end
	end
	for index, g in header.g do
		local name, limb, at, size = g[2], g[3], Vector3.new(g[10], g[11], g[12]), Vector3.new(g[13], g[14], g[15])
		local source = header.p[g[1]]
		local glows = g[7] == "Neon"
		local own = entry.paint ~= nil and not PLAIN[name] and not glows
		local id = if own then `{entry.name}/{index}` else source[1]
		local shape = nil
		local function unfold()
			shape = shape or decode(data, 4 + length + source[2], size.X, size.Y, size.Z)
			return shape
		end
		left += 1
		piece(id, size, function()
			unfold()
			local colors
			if own then
				colors = rainbow(shape, at.Y, at.Z)
			elseif palette then
				colors = table.create(#shape.light)
				for i, light in shape.light do
					local color, tint = palette[shape.rims[i] + 1], TINTS[light]
					colors[i] = Color3.new(color.R * tint.R, color.G * tint.G, color.B * tint.B)
				end
			else
				colors = table.create(#shape.light)
				for i, light in shape.light do
					colors[i] = TINTS[light]
				end
			end
			return fill(shape.points, shape.corners, shape.normals, colors)
		end, function(known, why)
			if known then
				local volume = size.X * size.Y * size.Z
				local part = put({
					Name = name,
					CFrame = CFrame.new(at),
					Color = if own then Color3.new(1, 1, 1) elseif glows and entry.paint then HUES[math.floor((at.Y * 0.16 + at.Z * 0.12 + 0.6) * 256) % 256] else Color3.fromRGB(g[4], g[5], g[6]),
					Material = (Enum.Material :: any)[g[7]],
					Transparency = g[8],
					Reflectance = g[9],
					CastShadow = volume > 0.6 and g[8] < 0.3 and not FACE[name],
				}, known, size)
				if limb ~= "" then
					part:SetAttribute("Limb", limb)
				elseif volume > most and not FACE[name] then
					body, most = part, volume
					model.PrimaryPart = nil
				end
				part.Parent = model
				if body == part then
					model.PrimaryPart = part
				end
			end
			arrived(why)
		end)
		if not palette and not FACE[name] and not glows and g[8] <= 0.05 then
			lines[limb] = lines[limb] or {}
			table.insert(lines[limb], { unfold = unfold, at = at })
		end
	end
	for limb, shapes in lines do
		local middle, size
		left += 1
		local function done(known, why)
			if known then
				local part = put({ Name = "Outline", CFrame = CFrame.new(known.middle), Color = LINE, Material = Enum.Material.SmoothPlastic, CastShadow = false }, known, known.size)
				if limb ~= "" then
					part:SetAttribute("Limb", limb)
				end
				part.Parent = model
			end
			arrived(why)
		end
		local id = `{entry.key}/{limb}`
		if pieces[id] then
			piece(id, nil, nil, done)
		else
			local points, corners
			points, corners, middle, size = outline(shapes)
			if points then
				piece(id, size, function()
					pieces[id].middle = middle
					return fill(points, corners)
				end, done)
			else
				arrived()
			end
		end
	end
	arrived()
end

local function worker()
	while true do
		local entry = table.remove(jobs, 1)
		if entry then
			local ok, why = pcall(assemble, entry)
			if not ok then
				settle(entry, nil, why)
			end
		else
			coroutine.yield()
		end
	end
end

local function begin(entry)
	entry.state = "building"
	table.insert(jobs, entry)
end
-- asks the server for the most important models that nobody has asked for yet
local function pump()
	local list = {}
	for _, waiting in wanted do
		while busy < BUSY and #waiting > 0 and #list < 8 do
			local entry = table.remove(waiting)
			if entry.state == "wanted" then
				busy += 1
				if packs[entry.key] then
					begin(entry)
				else
					entry.state, entry.askedAt = "asked", os.clock()
					entry.tries += 1
					table.insert(list, entry.key)
				end
			end
		end
	end
	if #list > 0 then
		State.fire("Want", list)
	end
end

local function nameOf(key, paint)
	return if paint then `{key}|{paint}` else key
end
-- Gets a model ready in the background. importance: 1 = mine or right here, 2 = on screen, 3 = maybe soon.
function Meshes.want(key, paint, importance)
	if Meshes.works == false then
		return
	end
	local name = nameOf(key, paint)
	importance = importance or 2
	local entry = entries[name]
	if not entry then
		entry = { name = name, key = key, paint = paint, state = "wanted", importance = importance, tries = 0, waiting = {} }
		entries[name] = entry
		table.insert(wanted[importance], entry)
	elseif entry.state == "wanted" then -- wanted again: to the front
		local list = wanted[entry.importance]
		local at = table.find(list, entry)
		if at then
			table.remove(list, at)
		end
		entry.importance = math.min(entry.importance, importance)
		table.insert(wanted[entry.importance], entry)
	end
end
-- A fresh copy, or nil if it isn't ready yet.
function Meshes.make(key, paint)
	local entry = entries[nameOf(key, paint)]
	return if entry and entry.model then entry.model:Clone() else nil
end
function Meshes.ready(key, paint)
	local entry = entries[nameOf(key, paint)]
	return entry ~= nil and entry.state == "ready"
end
function Meshes.failed(key, paint)
	local entry = entries[nameOf(key, paint)]
	return Meshes.works == false or (entry ~= nil and entry.state == "failed")
end
-- Calls fn once when the model gets ready. Never calls if it's ready already.
function Meshes.when(key, paint, importance, fn)
	Meshes.want(key, paint, importance)
	local entry = entries[nameOf(key, paint)]
	if entry and entry.state ~= "ready" and entry.state ~= "failed" then
		table.insert(entry.waiting, fn)
	end
end

-- Does Roblox let this game make meshes? A tiny pyramid tells.
local function try()
	local ok, mesh = pcall(function()
		local s = 0.5
		local points = { Vector3.new(-s, -s, s), Vector3.new(s, -s, s), Vector3.new(0, -s, -s), Vector3.new(0, s, 0) }
		local corners = { 1, 2, 4, 2, 3, 4, 3, 1, 4, 1, 3, 2 }
		local normals, colors = {}, {}
		for i, point in points do
			normals[i], colors[i] = point.Unit, TINTS[63]
		end
		deadline = math.huge
		return assert(fill(points, corners, normals, colors), FULL)
	end)
	if not ok then
		return false, mesh
	end
	local thread, part, why = coroutine.running(), nil, nil
	local answered, waits = false, false
	finish(mesh, function(result, problem)
		part, why, answered = result, problem, true
		if waits then
			task.spawn(thread)
		end
	end)
	if not answered then
		waits = true
		coroutine.yield()
	end
	return part ~= nil, why
end

-- Everything that builds a pet or a monster gets the sculpted one as soon as it's there.
function Meshes.pet(id)
	return `pet/{id}`
end
function Meshes.foe(zone, kind)
	return `foe/{zone}/{if kind == "Golden" then "Small" else kind}` -- golden ones are repainted
end
function PetModel.sculpted(id, variant)
	local model = if variant == "Rainbow" then Meshes.make(Meshes.pet(id), variant) else nil
	if model then
		return model, true
	end
	return Meshes.make(Meshes.pet(id)), false
end
function MonsterModel.sculpted(zone, kind)
	return Meshes.make(Meshes.foe(zone, kind))
end
-- the paint that is part of the model itself for a pet's finish
function Meshes.paint(variant)
	return if variant == "Rainbow" then variant else nil
end

function Meshes.start()
	State.on("Model", function(key, data)
		packs[key] = data
		for _, entry in entries do
			if entry.key == key and entry.state == "asked" then
				begin(entry)
			end
		end
	end)
	local works, why = try()
	if Meshes.works == nil then
		Meshes.works = works
	end
	if not works then
		warn(`The sculpted models can't be shown: {why}`)
		return
	end
	local thread = task.spawn(worker)
	local checked = 0
	RunService.Heartbeat:Connect(function(dt)
		if Meshes.works then
			pump()
		end
		checked += dt
		if checked > 1 then -- answers can get lost
			checked = 0
			for _, entry in entries do
				if entry.state == "asked" and os.clock() - entry.askedAt > PATIENCE then
					busy -= 1
					entry.state = if entry.tries < TRIES then "wanted" else "failed"
					if entry.state == "wanted" then
						table.insert(wanted[entry.importance], entry)
					end
				end
			end
		end
		if busy > 0 then
			deadline = os.clock() + (if State.profile.settings.lowDetail then 0.002 elseif built < 12 then 0.007 else 0.004)
			task.spawn(thread)
		end
	end)
end

return Meshes
