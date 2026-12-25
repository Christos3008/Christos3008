-- A miniature Roblox: runs the BUILT place file's real scripts with virtual time, several clients and mocked services.
-- Every Instance property write is checked against Roblox's own class database (through Lune), so typos and wrong types fail.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

local Harness = {}
Harness.errors = {}
Harness.warnings = {}
Harness.sent = {}
Harness.sources = {} -- [module name] = other code to run in its place

-- scheduler ---------------------------------------------------------------------------
local now = 1_800_000_000
local START = now
local queue = {}
local order = 0
local context = {} -- [thread] = client player node, or false for the server
setmetatable(context, { __mode = "k" })
local function ctx()
	return context[coroutine.running()]
end
local function report(thread, err)
	table.insert(Harness.errors, `{tostring(err)}\n{debug.traceback(thread)}`)
end
local waitingFor = {}
local function resume(thread, ...)
	if coroutine.status(thread) ~= "suspended" then
		return
	end
	local result = table.pack(coroutine.resume(thread, ...))
	if not result[1] then
		report(thread, result[2])
	end
end
local function schedule(at, thread, ...)
	order += 1
	local entry = { at = at, order = order, thread = thread, args = table.pack(...) }
	local lo, hi = 1, #queue + 1
	while lo < hi do
		local mid = (lo + hi) // 2
		if queue[mid].at > at then -- queue is sorted latest-first
			lo = mid + 1
		else
			hi = mid
		end
	end
	table.insert(queue, lo, entry)
end
local function newThread(fn, client)
	local thread = if type(fn) == "thread" then fn else coroutine.create(fn)
	context[thread] = client
	return thread
end
local task_ = {}
function task_.spawn(fn, ...)
	local thread = newThread(fn, ctx())
	resume(thread, ...)
	return thread
end
function task_.defer(fn, ...)
	local thread = newThread(fn, ctx())
	schedule(now, thread, ...)
	return thread
end
function task_.delay(seconds, fn, ...)
	local thread = newThread(fn, ctx())
	schedule(now + math.max(0, seconds), thread, ...)
	return thread
end
function task_.wait(seconds)
	assert(ctx() ~= nil and coroutine.running() ~= Harness.main, "the test's main thread must not wait")
	local from = now
	schedule(now + math.max(seconds or 0, 0.0166), coroutine.running())
	coroutine.yield()
	return now - from
end
function task_.cancel(thread)
	pcall(coroutine.close, thread)
end

-- signals -----------------------------------------------------------------------------
local Signal = {}
Signal.__index = Signal
local function signal()
	return setmetatable({ list = {}, waiting = {} }, Signal)
end
function Signal:Connect(fn)
	assert(type(fn) == "function", "Connect needs a function")
	local connection = { fn = fn, client = ctx(), Connected = true }
	table.insert(self.list, connection)
	function connection.Disconnect()
		connection.Connected = false
		local at = table.find(self.list, connection)
		if at then
			table.remove(self.list, at)
		end
	end
	return connection
end
function Signal:Wait()
	table.insert(self.waiting, coroutine.running())
	return coroutine.yield()
end
function Signal:fire(filter, ...)
	for _, connection in table.clone(self.list) do
		if connection.Connected and (filter == nil or connection.client == filter) then
			resume(newThread(connection.fn, connection.client), ...)
		end
	end
	local waiting = self.waiting
	self.waiting = {}
	for _, thread in waiting do
		resume(thread, ...)
	end
end

-- instances ---------------------------------------------------------------------------
local Node = {}
local methods = {}
local nodes = {}
local special = {} -- [class] = { [key] = value | function(node) }
local function isNode(value)
	return type(value) == "table" and nodes[value] ~= nil
end
local function raw(node)
	return nodes[node]
end
local function sig(node, name)
	local data = raw(node)
	data.signals[name] = data.signals[name] or signal()
	return data.signals[name]
end
local function create(class, real)
	local node = setmetatable({}, Node)
	nodes[node] = { class = class, real = real, props = {}, children = {}, parent = nil, attributes = {}, signals = {}, destroyed = false }
	return node
end
local SIGNALS = {
	ChildAdded = true,
	ChildRemoved = true,
	OnServerEvent = true,
	OnClientEvent = true,
	PlayerAdded = true,
	PlayerRemoving = true,
	CharacterAdded = true,
	Activated = true,
	MouseEnter = true,
	SelectionGained = true,
	TouchPinch = true,
	MouseLeave = true,
	MouseButton1Down = true,
	MouseButton1Up = true,
	FocusLost = true,
	Triggered = true,
	Heartbeat = true,
	Stepped = true,
	InputBegan = true,
	InputEnded = true,
	InputChanged = true,
	TouchTapInWorld = true,
	PromptGamePassPurchaseFinished = true,
	UserSubscriptionStatusChanged = true,
	Destroying = true,
}
local function setParent(node, parent)
	local data = raw(node)
	if data.destroyed and parent then
		error(`The Parent property of {data.props.Name or data.class} is locked`)
	end
	if data.parent == parent then
		return
	end
	if data.parent then
		local old = raw(data.parent)
		table.remove(old.children, table.find(old.children, node))
		local from = data.parent
		data.parent = nil
		sig(from, "ChildRemoved"):fire(nil, node)
	end
	if parent then
		assert(isNode(parent), "Parent must be an Instance")
		data.parent = parent
		table.insert(raw(parent).children, node)
		sig(parent, "ChildAdded"):fire(nil, node)
	end
end
local EMPTY = { Adornee = true, Attachment0 = true, Attachment1 = true, PrimaryPart = true } -- properties that may be nil
Node.__index = function(node, key)
	local data = nodes[node]
	if key == "Parent" then
		return data.parent
	elseif key == "ClassName" then
		return data.class
	elseif SIGNALS[key] then
		return sig(node, key)
	end
	local over = special[data.class]
	if over and over[key] ~= nil then
		local value = over[key]
		if type(value) == "function" and string.sub(key, 1, 1) ~= "_" and over._props and over._props[key] then
			return value(node)
		end
		return value
	end
	if data.props[key] ~= nil then
		return data.props[key]
	end
	if key == "Name" then
		return data.class
	elseif data.class == "Player" and key == "Character" then
		return nil
	end
	if methods[key] then
		return methods[key]
	end
	if key == "Position" and data.props.CFrame then
		return data.props.CFrame.Position
	elseif key == "AbsoluteSize" then
		return Harness.viewport
	elseif key == "AbsolutePosition" then
		return roblox.Vector2.new(0, 0)
	end
	local ok, value = pcall(function()
		return (data.real :: any)[key]
	end)
	if ok and type(value) ~= "function" and typeof(value) ~= "Instance" then
		return value
	end
	for _, child in data.children do
		if child.Name == key then
			return child
		end
	end
	if not ok and string.find(tostring(value), "missing default") then
		return nil
	end
	if EMPTY[key] then
		return nil
	end
	error(`{key} is not a valid member of {data.class} "{node:GetFullName()}"`, 2)
end
Node.__newindex = function(node, key, value)
	local data = nodes[node]
	if key == "Parent" then
		if data.placed and ctx() then -- a client that hides part of the map hides it only for itself
			data.hidden = data.hidden or {}
			data.hidden[ctx()] = value == nil
			return
		end
		setParent(node, value)
		return
	end
	if data.class == "Workspace" and key == "CurrentCamera" then
		data.props[key] = value
		return
	end
	if type(value) == "table" and Harness.imageOf and Harness.imageOf[value] then -- a picture made by a script
		assert(typeof((data.real :: any)[key]) == "Content", `{key} doesn't take pictures`)
		data.props[key] = value
		return
	end
	if key == "Text" and type(value) ~= "string" then
		error(`Text must be a string, got {type(value)}`, 2)
	end
	local toSet = value
	if isNode(value) then
		toSet = raw(value).real
	end
	if value ~= nil and data.real then
		local ok, err = pcall(function()
			(data.real :: any)[key] = toSet
		end)
		if not ok then
			error(`Setting {data.class}.{key} = {tostring(value)}: {string.split(tostring(err), "\n")[2] or err}`, 2)
		end
	end
	local before = data.props[key]
	if key == "Position" and data.real and data.real:IsA("BasePart") then
		local cf = data.props.CFrame or roblox.CFrame.identity
		data.props.CFrame = cf - cf.Position + value
	else
		data.props[key] = value
	end
	if key == "CFrame" then
		data.props.Position = nil
	end
	if before ~= value and data.signals[`Changed_{key}`] then
		data.signals[`Changed_{key}`]:fire(nil)
	end
end
Node.__tostring = function(node)
	return node.Name
end

function methods.GetFullName(node)
	local parent = raw(node).parent
	return if parent then `{parent:GetFullName()}.{node.Name}` else node.Name
end
function methods.GetChildren(node)
	return table.clone(raw(node).children)
end
function methods.GetDescendants(node)
	local list = {}
	local function walk(n)
		for _, child in raw(n).children do
			table.insert(list, child)
			walk(child)
		end
	end
	walk(node)
	return list
end
function methods.FindFirstChild(node, name)
	for _, child in raw(node).children do
		if child.Name == name then
			return child
		end
	end
	return nil
end
function methods.FindFirstChildOfClass(node, class)
	for _, child in raw(node).children do
		if child.ClassName == class then
			return child
		end
	end
	return nil
end
function methods.FindFirstAncestorOfClass(node, class)
	local at = raw(node).parent
	while at and at.ClassName ~= class do
		at = raw(at).parent
	end
	return at
end
function methods.WaitForChild(node, name, timeout)
	local found = methods.FindFirstChild(node, name)
	local waited = 0
	while not found do
		waited += task_.wait(0.1)
		if timeout and waited > timeout then
			return nil
		end
		if waited > 10 then
			table.insert(Harness.errors, `Infinite yield possible on {node:GetFullName()}:WaitForChild("{name}")`)
			coroutine.yield()
		end
		found = methods.FindFirstChild(node, name)
	end
	return found
end
function methods.IsA(node, class)
	return raw(node).class == class or (raw(node).real ~= nil and raw(node).real:IsA(class))
end
function methods.Destroy(node)
	if raw(node).signals.Destroying then
		raw(node).signals.Destroying:fire(nil)
	end
	for _, child in table.clone(raw(node).children) do
		child:Destroy()
	end
	setParent(node, nil)
	raw(node).destroyed = true
	raw(node).signals = {}
end
function methods.Clone(node)
	local from = raw(node)
	local copy = create(from.class, if from.real then roblox.Instance.new(from.class) else nil)
	for key, value in from.props do
		if not isNode(value) then
			copy[key] = value
		end
	end
	raw(copy).attributes = table.clone(from.attributes)
	raw(copy).mesh = from.mesh
	for _, child in from.children do
		local twin = child:Clone()
		setParent(twin, copy)
		if from.props.PrimaryPart == child then
			raw(copy).props.PrimaryPart = twin
		end
	end
	return copy
end
function methods.GetAttribute(node, name)
	return raw(node).attributes[name]
end
function methods.SetAttribute(node, name, value)
	assert(string.match(name, "^[%w_]+$"), `bad attribute name {name}`)
	assert(
		value == nil or type(value) == "number" or type(value) == "string" or type(value) == "boolean" or table.find({ "Color3", "Vector3", "Vector2", "UDim2" }, typeof(value)) ~= nil,
		"bad attribute value"
	)
	local before = raw(node).attributes[name]
	raw(node).attributes[name] = value
	if before ~= value then
		local s = raw(node).signals[`Attr_{name}`]
		if s then
			s:fire(nil)
		end
	end
end
function methods.GetAttributeChangedSignal(node, name)
	return sig(node, `Attr_{name}`)
end
function methods.GetPropertyChangedSignal(node, name)
	return sig(node, `Changed_{name}`)
end
function methods.GetPivot(node)
	local primary = raw(node).props.PrimaryPart
	if primary then
		return primary.CFrame
	elseif raw(node).pivot then
		return raw(node).pivot
	end
	local first = methods.FindFirstChildOfClass(node, "Part") -- close enough to the middle of a small model
	return if first then roblox.CFrame.new(first.CFrame.Position) else roblox.CFrame.identity
end
function methods.GetScale(node)
	return raw(node).scale or 1
end
function methods.ScaleTo(node, scale)
	assert(type(scale) == "number" and scale > 0, "scale must be positive")
	local by, pivot = scale / (raw(node).scale or 1), methods.GetPivot(node)
	raw(node).scale = scale
	for _, part in node:GetDescendants() do
		if part:IsA("BasePart") then
			local offset = pivot:ToObjectSpace(part.CFrame)
			part.Size *= by
			part.CFrame = pivot * (offset - offset.Position + offset.Position * by)
		end
	end
end
-- A world-aligned box around every part, close enough for framing pictures.
function methods.GetBoundingBox(node)
	local low, high = roblox.Vector3.one * math.huge, roblox.Vector3.one * -math.huge
	for _, part in methods.GetDescendants(node) do
		if methods.IsA(part, "BasePart") then
			local cf, half = part.CFrame, part.Size / 2
			local x, y, z = cf.RightVector * half.X, cf.UpVector * half.Y, cf.LookVector * half.Z
			local reach = roblox.Vector3.new(math.abs(x.X) + math.abs(y.X) + math.abs(z.X), math.abs(x.Y) + math.abs(y.Y) + math.abs(z.Y), math.abs(x.Z) + math.abs(y.Z) + math.abs(z.Z))
			low, high = low:Min(cf.Position - reach), high:Max(cf.Position + reach)
		end
	end
	return roblox.CFrame.new((low + high) / 2), high - low
end
function methods.PivotTo(node, target)
	local pivot = methods.GetPivot(node)
	for _, part in node:GetDescendants() do
		if part:IsA("BasePart") then
			part.CFrame = target * pivot:ToObjectSpace(part.CFrame)
		end
	end
	if raw(node).pivot then
		raw(node).pivot = target
	end
end
-- remotes: arguments are copied the way Roblox would serialize them
local function wire(value, depth)
	depth = depth or 0
	assert(depth < 20, "cyclic remote argument")
	if type(value) == "table" and not isNode(value) then
		local copy, strings, numbers = {}, false, false
		for k, v in value do
			if type(k) == "string" then
				strings = true
			elseif type(k) == "number" then
				numbers = true
			else
				error(`remote table key of type {type(k)}`)
			end
			copy[k] = wire(v, depth + 1)
		end
		assert(not (strings and numbers), "mixed table sent through a remote")
		assert(not numbers or #value > 0, "sparse array sent through a remote")
		return copy
	end
	assert(type(value) ~= "function" and type(value) ~= "thread", "function sent through a remote")
	return value
end
local function wireAll(...)
	local args = table.pack(...)
	for i = 1, args.n do
		args[i] = wire(args[i])
	end
	return args
end
function methods.FireServer(node, ...)
	local player = ctx()
	assert(player, "FireServer called on the server")
	local args = wireAll(...)
	sig(node, "OnServerEvent"):fire(nil, player, table.unpack(args, 1, args.n))
end
function methods.FireClient(node, player, ...)
	assert(isNode(player) and ctx() == false, "FireClient needs a player and must run on the server")
	local args = wireAll(...)
	Harness.sent[node.Name] = (Harness.sent[node.Name] or 0) + 1
	sig(node, "OnClientEvent"):fire(player, table.unpack(args, 1, args.n))
end
function methods.FireAllClients(node, ...)
	for _, player in Harness.service("Players"):GetPlayers() do
		node:FireClient(player, ...)
	end
end
function methods.Emit() end
Harness.friends = {} -- [name] = { [userId] = true }
function methods.IsFriendsWithAsync(player, userId)
	return Harness.friends[player.Name] ~= nil and Harness.friends[player.Name][userId] == true
end
function methods.Play() end
function methods.Kick(player, reason)
	Harness.kicked = Harness.kicked or {}
	Harness.kicked[player.Name] = reason
	Harness.leave(player)
end

-- services ------------------------------------------------------------------------------
local services = {}
Harness.store = {} -- [storeName][key] = value
Harness.storeFails = false
Harness.studio = false
local function plain(object)
	return setmetatable(object, {
		__index = function(_, key)
			error(`mock service has no member "{key}"`, 2)
		end,
	})
end
local function jsonCopy(value)
	return if value == nil then nil else serde.decode("json", serde.encode("json", value))
end
-- JSON turns empty tables into arrays; that is fine for Luau, but mixed keys are not.
local function checkStorable(value)
	if type(value) == "table" then
		local strings, numbers = false, false
		for k, v in value do
			strings = strings or type(k) == "string"
			numbers = numbers or type(k) == "number"
			checkStorable(v)
		end
		assert(not (strings and numbers), "mixed table saved to DataStore")
	else
		assert(value == nil or type(value) == "number" or type(value) == "string" or type(value) == "boolean", `can't store {typeof(value)}`)
		assert(type(value) ~= "number" or (value == value and math.abs(value) < math.huge), "NaN or infinity saved")
	end
end
local function dataStore(name)
	Harness.store[name] = Harness.store[name] or {}
	local content = Harness.store[name]
	local function gate()
		task_.wait(0.2)
		if Harness.storeFails then
			error("502: API Services rejected request")
		end
	end
	return plain({
		GetAsync = function(_, key)
			gate()
			return jsonCopy(content[key])
		end,
		SetAsync = function(_, key, value)
			gate()
			checkStorable(value)
			assert(type(value) ~= "number" or value == math.floor(value), "ordered stores need integers")
			content[key] = jsonCopy(value)
		end,
		UpdateAsync = function(_, key, transform)
			gate()
			local result = transform(jsonCopy(content[key]))
			if result == nil then
				return nil
			end
			checkStorable(result)
			content[key] = jsonCopy(result)
			return jsonCopy(result)
		end,
		GetSortedAsync = function(_, _ascending, size)
			gate()
			local rows = {}
			for key, value in content do
				table.insert(rows, { key = key, value = value })
			end
			table.sort(rows, function(a, b)
				return a.value > b.value
			end)
			return {
				GetCurrentPage = function()
					return table.move(rows, 1, math.min(size, #rows), 1, {})
				end,
			}
		end,
	})
end
function Harness.service(name)
	return services[name]
end

local closing = {}
local steps = {}
local camera
function Harness.build(path)
	Harness.main = coroutine.running()
	local place = roblox.deserializePlace(fs.readFile(path))
	local function convert(real)
		local node = create(real.ClassName, real)
		raw(node).props.Name = real.Name
		local ok, isPart = pcall(function()
			return real:IsA("BasePart")
		end)
		if ok and isPart then
			raw(node).props.CFrame = real.CFrame
		elseif real.ClassName == "Model" then
			raw(node).pivot = real.WorldPivotData
		end
		for name, value in real:GetAttributes() do
			raw(node).attributes[name] = value
		end
		return node
	end
	local function walk(real, node)
		local byReal = {}
		for _, child in real:GetChildren() do
			local childNode = convert(child)
			raw(childNode).parent = node
			raw(childNode).placed = true
			table.insert(raw(node).children, childNode)
			walk(child, childNode)
			table.insert(byReal, { child, childNode })
		end
		if real.ClassName == "Model" then
			local primary = real.PrimaryPart
			if primary then
				for _, pair in byReal do
					if pair[1] == primary then
						raw(node).props.PrimaryPart = pair[2]
					end
				end
			end
		end
	end
	local game_ = create("DataModel", place)
	raw(game_).props.Name = "Game"
	walk(place, game_)
	for _, child in raw(game_).children do
		services[child.ClassName] = child
	end
	for _, name in { "ReplicatedStorage", "ServerScriptService", "Players", "Lighting", "SoundService", "Workspace" } do
		if not services[name] then
			local node = create(name, roblox.Instance.new(name))
			raw(node).parent = game_
			table.insert(raw(game_).children, node)
			services[name] = node
		end
	end

	local players = {}
	special.Players = {
		_props = { LocalPlayer = true },
		LocalPlayer = function()
			return ctx() or nil
		end,
		GetPlayers = function()
			return table.clone(players)
		end,
		GetPlayerByUserId = function(_, id)
			for _, p in players do
				if p.UserId == id then
					return p
				end
			end
			return nil
		end,
		GetNameFromUserIdAsync = function(_, id)
			return `User{id}`
		end,
	}
	Harness.players = players
	services.RunService = plain({
		IsStudio = function()
			return Harness.studio
		end,
		Heartbeat = signal(),
		Stepped = signal(),
		UnbindFromRenderStep = function(_, name)
			steps[name .. tostring(ctx())] = nil
		end,
		BindToRenderStep = function(_, name, _priority, fn)
			steps[name .. tostring(ctx())] = { fn = fn, client = ctx() }
		end,
	})
	services.DataStoreService = plain({
		GetDataStore = function(_, name)
			if Harness.studio then
				error("You must publish this place to the web to access DataStore.")
			end
			return dataStore(name)
		end,
		GetOrderedDataStore = function(_, name)
			return dataStore(name)
		end,
	})
	services.StarterGui = plain({ SetCoreGuiEnabled = function() end })
	services.HttpService = plain({
		JSONEncode = function(_, value)
			return serde.encode("json", value)
		end,
		JSONDecode = function(_, value)
			return serde.decode("json", value)
		end,
	})
	Harness.badSounds = {} -- content ids that fail to download
	services.ContentProvider = plain({
		PreloadAsync = function(_, list, callback)
			for _, item in list do
				assert(typeof(item.SoundId) == "string", "only sounds are preloaded")
				callback(item.SoundId, if Harness.badSounds[item.SoundId] then roblox.Enum.AssetFetchStatus.Failure else roblox.Enum.AssetFetchStatus.Success)
			end
		end,
	})
	-- Meshes made by scripts. Off unless a test asks for them, like in a game whose owner hasn't allowed them yet.
	services.EncodingService = plain({
		Base64Decode = function(_, input)
			assert(type(input) == "buffer", "Base64Decode needs a buffer")
			local text = buffer.tostring(input)
			assert(#text % 4 == 0 and not string.find(text, "[^%w+/=]"), "not base64")
			local value = {}
			for i = 0, 63 do
				value[string.byte("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/", i + 1)] = i
			end
			local pad = if string.sub(text, -2) == "==" then 2 elseif string.sub(text, -1) == "=" then 1 else 0
			local out = buffer.create(#text // 4 * 3)
			for i = 0, #text - 4, 4 do
				local n = 0
				for k = 0, 3 do
					n = n * 64 + (value[buffer.readu8(input, i + k)] or 0)
				end
				buffer.writeu8(out, i // 4 * 3, n // 65536)
				buffer.writeu8(out, i // 4 * 3 + 1, n // 256 % 256)
				buffer.writeu8(out, i // 4 * 3 + 2, n % 256)
			end
			return buffer.fromstring(string.sub(buffer.tostring(out), 1, buffer.len(out) - pad))
		end,
		DecompressBuffer = function(_, input, algorithm)
			assert(type(input) == "buffer" and algorithm == roblox.Enum.CompressionAlgorithm.Zstd, "DecompressBuffer needs a buffer and Zstd")
			assert(bit32.btest(buffer.readu8(input, 4), 0xE0), "the packed data doesn't say how big it is")
			local out = serde.decompress("zstd", buffer.tostring(input))
			assert(#out == buffer.readu32(input, 5), "wrong size in the packed data")
			return buffer.fromstring(out)
		end,
	})
	Harness.meshes, Harness.images = false, false
	Harness.meshCount, Harness.meshRoom, Harness.bakes = 0, math.huge, true
	local MESH = roblox.Enum.MeshAttribute
	local function editableMesh()
		local mesh = { kinds = {}, values = {}, faces = {}, open = true }
		local nextId = 0
		local function add(kind, value)
			nextId += 1
			mesh.kinds[nextId], mesh.values[nextId] = kind, value
			return nextId
		end
		local methods_ = {}
		function methods_.BatchAdd(_, kind, list, alphas)
			assert(mesh.open, "this mesh was destroyed")
			local ids = table.create(#list)
			if kind == MESH.Color then
				assert(#alphas == #list, "colours and alphas differ in number")
			end
			for i, value in list do
				if kind == MESH.Face then
					assert(#value == 3, "a triangle has three corners")
					local a, b, c = value[1], value[2], value[3]
					assert(a ~= b and b ~= c and a ~= c, "a triangle needs three different points")
					assert(mesh.kinds[a] == MESH.Vertex and mesh.kinds[b] == MESH.Vertex and mesh.kinds[c] == MESH.Vertex, "faces are made of vertices")
					ids[i] = add(kind, { points = value })
				elseif kind == MESH.Color then
					assert(typeof(value) == "Color3" and alphas[i] == 1, "bad vertex colour")
					ids[i] = add(kind, value)
				else
					assert(typeof(value) == "Vector3" and value.X == value.X and value.Y == value.Y and value.Z == value.Z, "bad vertex or normal")
					if kind == MESH.Normal then
						assert(math.abs(value.Magnitude - 1) < 0.01, "normals are one long")
					end
					ids[i] = add(kind, value)
				end
			end
			mesh[kind.Name] = (mesh[kind.Name] or 0) + #list
			assert((mesh.Vertex or 0) <= 60000 and (mesh.Face or 0) <= 20000, "too big for a mesh")
			return ids
		end
		function methods_.BatchSetFaceAttributes(_, faces, list)
			assert(#faces == #list, "faces and attributes differ in number")
			local kind = mesh.kinds[list[1][1]]
			for i, face in faces do
				local three = list[i]
				assert(mesh.kinds[face] == MESH.Face and mesh.kinds[three[1]] == kind and mesh.kinds[three[2]] == kind and mesh.kinds[three[3]] == kind, "mixed attributes")
				mesh.values[face][kind.Name] = three
			end
		end
		function methods_.RemoveUnused() end
		function methods_.Destroy()
			if mesh.open then
				mesh.open = false
				Harness.meshCount -= 1
			end
		end
		mesh.object = plain(methods_)
		return mesh
	end
	local meshOf = setmetatable({}, { __mode = "k" }) -- [EditableMesh or content] = mesh
	local function sizeOf(mesh)
		local low, high = roblox.Vector3.one * math.huge, roblox.Vector3.one * -math.huge
		for id, kind in mesh.kinds do
			if kind == MESH.Vertex then
				low, high = low:Min(mesh.values[id]), high:Max(mesh.values[id])
			end
		end
		return high - low, (low + high) / 2
	end
	local imageOf = setmetatable({}, { __mode = "k" }) -- [EditableImage or content] = image
	Harness.imageOf = imageOf
	Harness.imageCount, Harness.imageRoom = 0, math.huge
	Harness.content = { -- what the global `Content` is inside the game
		fromObject = function(object)
			assert(meshOf[object] or imageOf[object], "Content.fromObject needs a mesh or an image")
			return object
		end,
	}
	services.AssetService = plain({
		CreateEditableMesh = function()
			assert(Harness.meshes, "EditableMesh is not allowed in this experience")
			if Harness.meshCount >= Harness.meshRoom then
				return nil
			end
			Harness.meshCount += 1
			Harness.meshMost = math.max(Harness.meshMost or 0, Harness.meshCount)
			local mesh = editableMesh()
			meshOf[mesh.object] = mesh
			return mesh.object
		end,
		CreateEditableImage = function(_, options)
			assert(Harness.images, "EditableImage is not allowed in this experience")
			if Harness.imageCount >= Harness.imageRoom then
				return nil
			end
			local size = options.Size
			assert(size.X >= 1 and size.Y >= 1 and size.X <= 1024 and size.Y <= 1024, "bad size for an image")
			Harness.imageCount += 1
			Harness.imageMade = (Harness.imageMade or 0) + 1
			local image = { size = size, open = true, dots = 0, n = Harness.imageMade }
			image.object = plain({
				WritePixelsBuffer = function(_, at, area, dots)
					assert(image.open, "this image was destroyed")
					assert(at.X >= 0 and at.Y >= 0 and at.X + area.X <= size.X and at.Y + area.Y <= size.Y, "outside of the image")
					assert(buffer.len(dots) == area.X * area.Y * 4, "wrong number of dots")
					image.dots += area.X * area.Y
				end,
				Destroy = function()
					if image.open then
						image.open = false
						Harness.imageCount -= 1
					end
				end,
			})
			imageOf[image.object] = image
			return image.object
		end,
		CreateDataModelContentAsync = function(_, content)
			if imageOf[content] then
				assert(imageOf[content].open, "this image was destroyed")
				if not Harness.bakes then
					return roblox.Enum.CreateContentResult.PermissionDenied, nil
				end
				local frozen = {}
				imageOf[frozen] = imageOf[content]
				return roblox.Enum.CreateContentResult.Success, frozen
			end
			local mesh = assert(meshOf[content], "no mesh in this content")
			assert(mesh.open, "this mesh was destroyed")
			task_.wait(0.05)
			if not Harness.bakes then
				return roblox.Enum.CreateContentResult.PermissionDenied, nil
			end
			local frozen = {}
			meshOf[frozen] = mesh
			mesh.frozen = true
			return roblox.Enum.CreateContentResult.Success, frozen
		end,
		CreateMeshPartAsync = function(_, content, options)
			local mesh = assert(meshOf[content], "no mesh in this content")
			assert(mesh.open or mesh.frozen, "this mesh was destroyed")
			assert(options == nil or typeof(options.CollisionFidelity) == "EnumItem", "bad options")
			task_.wait(0.05)
			local part = create("MeshPart", roblox.Instance.new("MeshPart"))
			local size, middle = sizeOf(mesh)
			assert(middle.Magnitude < 0.02 + size.Magnitude * 0.01, `the mesh isn't centred: {middle}`)
			part.Size = size
			raw(part).mesh = mesh
			return part
		end,
	})
	services.Debris = plain({
		AddItem = function(_, item, life)
			task_.delay(life, function()
				item:Destroy()
			end)
		end,
	})
	services.UserInputService = plain({
		TouchEnabled = false,
		KeyboardEnabled = true,
		InputBegan = signal(),
		InputEnded = signal(),
		InputChanged = signal(),
		TouchTapInWorld = signal(),
		GetMouseLocation = function()
			return roblox.Vector2.new(100, 100)
		end,
		GetLastInputType = function()
			return if Harness.gamepad then roblox.Enum.UserInputType.Gamepad1 else roblox.Enum.UserInputType.MouseMovement
		end,
	})
	local actions = {} -- [client] = { [name] = handler }
	services.ContextActionService = plain({
		BindActionAtPriority = function(self, name, handler, touch, _priority, ...)
			self:BindAction(name, handler, touch, ...)
		end,
		BindAction = function(_, name, handler, _touch, ...)
			assert(select("#", ...) > 0, "BindAction needs an input")
			actions[ctx()] = actions[ctx()] or {}
			actions[ctx()][name] = handler
		end,
		UnbindAction = function(_, name)
			if actions[ctx()] then
				actions[ctx()][name] = nil
			end
		end,
	})
	-- Presses or lets go of a key or gamepad button that was bound with BindAction.
	function Harness.action(player, name, state)
		local handler = actions[player] and actions[player][name]
		if handler then
			resume(newThread(handler, player), name, state, nil)
		end
		return handler ~= nil
	end
	services.GuiService = setmetatable({
		SelectedObject = nil,
		Select = function(_, object)
			assert(isNode(object), "Select needs a GuiObject")
		end,
	}, nil)
	services.TextChatService = create("TextChatService", roblox.Instance.new("TextChatService"))
	services.PolicyService = plain({
		GetPolicyInfoForPlayerAsync = function(_, player)
			local restricted = Harness.restricted ~= nil and Harness.restricted[player.Name] == true
			return { ArePaidRandomItemsRestricted = restricted, IsPaidItemTradingAllowed = not restricted }
		end,
	})
	services.MarketplaceService = plain({
		PromptGamePassPurchaseFinished = signal(),
		UserOwnsGamePassAsync = function(_, userId, id)
			if (Harness.passErrors or 0) > 0 then
				Harness.passErrors -= 1
				error("Roblox is busy")
			end
			return Harness.ownsPass ~= nil and Harness.ownsPass(userId, id) == true
		end,
		PromptGamePassPurchase = function() end,
		PromptProductPurchase = function(_, player, id)
			Harness.prompted = { player, id }
		end,
		PromptSubscriptionPurchase = function(_, player, id)
			Harness.prompted = { player, id }
		end,
		GetUserSubscriptionStatusAsync = function(_, player)
			return { IsSubscribed = Harness.club == player.Name, IsRenewing = true }
		end,
		GetSubscriptionProductInfoAsync = function()
			return { DisplayPrice = "$4.99" }
		end,
		PromptVIPServerPurchase = function() end,
		GetProductInfo = function()
			return { PriceInRobux = 123 }
		end,
		ProcessReceipt = false,
	})
	Harness.badges, Harness.logged = {}, {}
	services.BadgeService = plain({
		AwardBadgeAsync = function(_, userId, id)
			assert(type(userId) == "number" and type(id) == "number", "AwardBadgeAsync needs two numbers")
			if Harness.badgeFails then
				error("badges are down")
			end
			table.insert(Harness.badges, { userId, id })
			return true
		end,
	})
	local function log(kind)
		return function(_, player, ...)
			assert(isNode(player), "analytics needs a player")
			table.insert(Harness.logged, { kind, player, ... })
		end
	end
	services.AnalyticsService = plain({
		LogOnboardingFunnelStepEvent = log("first"),
		LogFunnelStepEvent = log("funnel"),
		LogCustomEvent = log("custom"),
		LogEconomyEvent = log("gems"),
	})
	services.AdService = plain({
		GetAdAvailabilityNowAsync = function()
			return { AdAvailabilityResult = roblox.Enum.AdAvailabilityResult.IsAvailable }
		end,
		CreateAdRewardFromDevProductId = function(_, id)
			return { id = id }
		end,
		ShowRewardedVideoAdAsync = function(_, player, reward)
			Harness.adShown = { player, reward.id }
		end,
	})
	services.SocialService = plain({
		CanSendGameInviteAsync = function()
			return true
		end,
		PromptGameInvite = function() end,
	})
	services.TweenService = plain({
		Create = function(_, object, info, goals)
			assert(isNode(object) and type(info) == "table" and info.time, "bad tween")
			local completed = signal()
			return {
				Completed = completed,
				Play = function()
					for key in goals do
						local _ = object[key]
					end
					task_.delay(info.time + info.delay, function()
						if not raw(object).destroyed then
							for key, value in goals do
								object[key] = value
							end
						end
						completed:fire(nil)
					end)
				end,
				Cancel = function() end,
			}
		end,
	})
	special.DataModel = {
		JobId = "job-1",
		CreatorId = 1,
		GetService = function(_, name)
			return services[name] or error(`no mock for service {name}`)
		end,
		BindToClose = function(_, fn)
			table.insert(closing, fn)
		end,
	}
	Harness.raycastHit = nil
	special.Workspace = {
		GetServerTimeNow = function()
			return now
		end,
		Raycast = function()
			return if Harness.raycastHit then { Instance = Harness.raycastHit } else nil
		end,
		BulkMoveTo = function(_, parts, frames)
			assert(#parts == #frames, "BulkMoveTo length mismatch")
			for i, part in parts do
				assert(not raw(part).destroyed, "moving a destroyed part")
				assert(typeof(frames[i]) == "CFrame", "BulkMoveTo needs CFrames")
				local x = frames[i].Position.X
				assert(x == x, "NaN CFrame")
				raw(part).props.CFrame = frames[i]
			end
		end,
	}
	special.Sound = {
		_props = { TimeLength = true, IsPlaying = true },
		TimeLength = function(node)
			return if raw(node).playedAt then 90 else 0
		end,
		IsPlaying = function(node)
			local at = raw(node).playedAt
			return at ~= nil and now - at < 90
		end,
		Play = function(node)
			raw(node).playedAt = now
		end,
		Stop = function(node)
			raw(node).playedAt = nil
		end,
	}
	Harness.voxels, Harness.tiles = 0, 0
	Harness.maxTiles = Harness.maxTiles or 40
	local slots = {}
	for index, name in
		{
			"Grass",
			"Slate",
			"Concrete",
			"Brick",
			"Sand",
			"WoodPlanks",
			"Rock",
			"Glacier",
			"Snow",
			"Sandstone",
			"Mud",
			"Basalt",
			"Ground",
			"CrackedLava",
			"Asphalt",
			"Cobblestone",
			"Ice",
			"LeafyGrass",
			"Salt",
			"Limestone",
			"Pavement",
		}
	do
		slots[index + 1] = roblox.Enum.Material[name]
	end
	special.Terrain = {
		GetMaterialSlot = function(_, index)
			assert(index >= 0 and index <= 63, "no such slot")
			return slots[index]
		end,
		SetMaterialSlot = function(_, index, material, variant, tint)
			assert(typeof(material) == "EnumItem" and variant == "" and typeof(tint) == "Color3", "bad material slot")
			slots[index] = material
		end,
		FillBlock = function(_, cf, size, material)
			assert(typeof(cf) == "CFrame" and size.X * size.Y * size.Z / 64 <= 4194304 and typeof(material) == "EnumItem", "bad FillBlock")
			Harness.sea = (Harness.sea or 0) + (if material == roblox.Enum.Material.Water then size.X * size.Z else 0)
		end,
		WriteVoxelChannels = function(_, region, resolution, channels)
			local size = region.Size / resolution
			local materials, solids, liquids = channels.SolidMaterialIndex, channels.SolidOccupancy, channels.LiquidOccupancy
			assert(#materials == size.X and #materials[1] == size.Y and #materials[1][1] == size.Z, `voxel grid does not match its region: {size}`)
			assert(#solids == size.X and #liquids == size.X and #solids[1] == size.Y and #liquids[1][1] == size.Z, "channels differ in size")
			Harness.tiles += 1
			if Harness.tiles > Harness.maxTiles then
				coroutine.yield() -- the main tests don't wait for all the land; tests/land.luau does
			end
			for x = 1, size.X, 3 do -- a sample is enough to catch bad values
				for y = 1, size.Y do
					for z = 1, size.Z, 3 do
						local fill, water, material = solids[x][y][z], liquids[x][y][z], materials[x][y][z]
						assert(fill >= 0 and fill <= 1 and water >= 0 and water <= 1 and not (fill == 1 and water > 0), "bad voxel")
						assert((material == 0) == (fill == 0) and (material == 0 or slots[material]), "bad voxel material")
						Harness.voxels += if fill > 0 then 1 else 0
					end
				end
			end
		end,
		SetMaterialColor = function(_, material, color)
			assert(typeof(material) == "EnumItem" and typeof(color) == "Color3", "bad terrain colour")
		end,
		WriteVoxels = function(_, region, resolution, materials, occupancies)
			local size = region.Size / resolution
			assert(#materials == size.X and #materials[1] == size.Y and #materials[1][1] == size.Z, `voxel grid does not match its region: {size}`)
			for x, plane in materials do
				for y, row in plane do
					for z, material in row do
						local fill = occupancies[x][y][z]
						assert(fill >= 0 and fill <= 1 and typeof(material) == "EnumItem", "bad voxel")
						Harness.voxels += if fill > 0 then 1 else 0
					end
				end
			end
		end,
	}
	special.Camera = {
		ViewportPointToRay = function()
			return { Origin = roblox.Vector3.zero, Direction = roblox.Vector3.new(0, -1, 0) }
		end,
		ScreenPointToRay = function()
			return { Origin = roblox.Vector3.zero, Direction = roblox.Vector3.new(0, -1, 0) }
		end,
		WorldToScreenPoint = function()
			return roblox.Vector3.new(400, 300, 10), true
		end,
	}
	camera = create("Camera", roblox.Instance.new("Camera"))
	setParent(camera, services.Workspace)
	services.Workspace.CurrentCamera = camera
	camera.CFrame = roblox.CFrame.new(0, 20, 60)
	Harness.camera = camera
	Harness.game = game_
	Harness.viewport = roblox.Vector2.new(1280, 700)
	return game_
end

-- script environments ---------------------------------------------------------------------
local moduleCaches = {}
local function environment(script_, client)
	local env = {}
	for _, name in
		{
			"CFrame",
			"Vector3",
			"Vector2",
			"UDim2",
			"UDim",
			"Color3",
			"ColorSequence",
			"NumberSequence",
			"NumberSequenceKeypoint",
			"ColorSequenceKeypoint",
			"NumberRange",
			"Rect",
			"Region3",
			"BrickColor",
			"Enum",
			"Font",
		}
	do
		env[name] = (roblox :: any)[name]
	end
	env.Instance = {
		new = function(class, parent)
			assert(parent == nil, "set Parent last")
			return create(class, roblox.Instance.new(class))
		end,
	}
	env.typeof = function(value)
		return if isNode(value) then "Instance" else typeof(value)
	end
	env.game, env.workspace, env.script, env.task = Harness.game, services.Workspace, script_, task_
	env.Content = Harness.content
	env.os = setmetatable({
		time = function()
			return math.floor(now)
		end,
		clock = function()
			return now - START
		end,
	}, { __index = os })
	env.wait = nil
	env.warn = function(...)
		table.insert(Harness.warnings, table.concat({ ... }, " "))
	end
	env.Random = {
		new = function(seed)
			local state = ((seed or math.random(1, 2 ^ 30)) // 1) % 2147483646 + 1
			local function nextNumber()
				state = (state * 16807) % 2147483647
				return state / 2147483647
			end
			return plain({
				NextNumber = function(_, a, b)
					return if a then a + (b - a) * nextNumber() else nextNumber()
				end,
				NextInteger = function(_, a, b)
					assert(b >= a, "empty range")
					return a + math.floor(nextNumber() * (b - a + 1))
				end,
			})
		end,
	}
	env.TweenInfo = {
		new = function(time, style, direction, count, reverses, delay)
			assert(delay == nil or delay >= 0, "a tween can't start in the past")
			return { time = time or 1, style = style, direction = direction, count = count or 0, reverses = reverses, delay = delay or 0 }
		end,
	}
	env.RaycastParams = {
		new = function()
			return {}
		end,
	}
	env.require = function(module)
		assert(isNode(module) and module.ClassName == "ModuleScript", "require needs a ModuleScript")
		local key = client or "server"
		moduleCaches[key] = moduleCaches[key] or {}
		local cached = moduleCaches[key][module]
		if cached == "loading" then
			error(`cyclic require of {module.Name}`)
		elseif cached then
			return cached
		end
		moduleCaches[key][module] = "loading"
		local fn = luau.load(Harness.sources[module.Name] or raw(module).real.Source, { debugName = module.Name, environment = environment(module, client) })
		local result = fn()
		moduleCaches[key][module] = result
		return result
	end
	-- unknown globals are bugs
	return setmetatable(env, {
		__index = function(_, key)
			local value = getfenv(0)[key]
			if value == nil then
				error(`unknown global {key} in {script_.Name}`, 2)
			end
			return value
		end,
	})
end
-- a system or controller; a shared module only when nothing else has that name
function Harness.module(name, client)
	local found = nil
	for module, result in moduleCaches[client or "server"] do
		if module.Name == name then
			found = result
			if module.Parent.Name ~= "Shared" then
				break
			end
		end
	end
	return found or error(`module {name} not loaded`)
end
-- the shared module of that name, when the server has a system with the same name
function Harness.shared(name)
	for module, result in moduleCaches.server do
		if module.Name == name and module.Parent.Name == "Shared" then
			return result
		end
	end
	error(`shared module {name} not loaded`)
end
function Harness.run(script_, client)
	local fn = luau.load(raw(script_).real.Source, { debugName = script_.Name, environment = environment(script_, client) })
	resume(newThread(fn, client or false))
end
function Harness.startServer()
	Harness.run(services.ServerScriptService.Server, nil)
end
function Harness.spawnCharacter(player, position)
	local character = create("Model", roblox.Instance.new("Model"))
	character.Name = player.Name
	local root = create("Part", roblox.Instance.new("Part"))
	root.Name = "HumanoidRootPart"
	root.CFrame = roblox.CFrame.new(position)
	root.AssemblyLinearVelocity = roblox.Vector3.zero
	setParent(root, character)
	local humanoid = create("Humanoid", roblox.Instance.new("Humanoid"))
	setParent(humanoid, character)
	character.PrimaryPart = root
	setParent(character, services.Workspace)
	raw(player).props.Character = character
	sig(player, "CharacterAdded"):fire(nil, character)
end
function Harness.join(name, userId)
	local player = create("Player", nil)
	local data = raw(player)
	data.props = { Name = name, DisplayName = name, UserId = userId, MembershipType = roblox.Enum.MembershipType.None }
	context[coroutine.running()] = false
	local gui = create("PlayerGui", roblox.Instance.new("PlayerGui"))
	gui.Name = "PlayerGui"
	setParent(gui, player)
	setParent(player, services.Players)
	table.insert(Harness.players, player)
	sig(services.Players, "PlayerAdded"):fire(nil, player)
	Harness.spawnCharacter(player, roblox.Vector3.new(0, 4, 40))
	Harness.run(services.StarterPlayer.StarterPlayerScripts.Client, player)
	return player
end
function Harness.leave(player)
	local at = table.find(Harness.players, player)
	if not at then
		return
	end
	table.remove(Harness.players, at)
	sig(services.Players, "PlayerRemoving"):fire(nil, player)
	if player.Character then
		player.Character:Destroy()
	end
	raw(player).parent = nil
	-- the client's code stops with it
	moduleCaches[player] = nil
	for node in nodes do
		for _, s in raw(node).signals do
			for i = #s.list, 1, -1 do
				if s.list[i].client == player then
					table.remove(s.list, i)
				end
			end
		end
	end
	for i = #queue, 1, -1 do
		if context[queue[i].thread] == player then
			table.remove(queue, i)
		end
	end
	for _, event in { services.RunService.Heartbeat, services.RunService.Stepped } do
		for i = #event.list, 1, -1 do
			if event.list[i].client == player then
				table.remove(event.list, i)
			end
		end
	end
	for key, step in steps do
		if step.client == player then
			steps[key] = nil
		end
	end
end
-- Moves virtual time forward. Frames run at `fps` (low by default: only logic matters).
function Harness.advance(seconds, fps)
	local frame = 1 / (fps or 5)
	local goal = now + seconds
	while now < goal do
		local target = math.min(goal, now + frame)
		while #queue > 0 and queue[#queue].at <= target do
			local entry = table.remove(queue)
			now = math.max(now, entry.at)
			resume(entry.thread, table.unpack(entry.args, 1, entry.args.n))
		end
		local dt = target - now
		now = target
		services.RunService.Stepped:fire(nil, now, math.max(dt, frame))
		services.RunService.Heartbeat:fire(nil, math.max(dt, frame))
		for _, step in steps do
			resume(newThread(step.fn, step.client), frame)
		end
	end
end
function Harness.close()
	for _, fn in closing do
		resume(newThread(fn, false))
	end
	Harness.advance(30)
end
-- Fires a remote as a client would (an exploiter can pass anything).
function Harness.fire(player, name, ...)
	local args = table.pack(...)
	resume(newThread(function()
		services.ReplicatedStorage.Remotes[name]:FireServer(table.unpack(args, 1, args.n))
	end, player))
end
-- Runs server code in its own thread. Never yield in the test's main thread.
function Harness.call(fn, ...)
	resume(newThread(fn, false), ...)
end
-- Runs code on a player's side.
function Harness.callAs(player, fn, ...)
	resume(newThread(fn, player), ...)
end
-- Presses a button the way a user would.
function Harness.press(button)
	sig(button, "Activated"):fire(nil)
end
function Harness.trigger(promptNode)
	sig(promptNode, "Triggered"):fire(nil)
end
function Harness.jump(seconds)
	now += seconds
end
Harness.raw = raw
Harness.isNode = isNode
Harness.roblox = roblox
return Harness
