-- The expedition boats at the western pier. They rock at their berths, sail out with the crew on deck and come home with
-- a chest. Only this player sees them, so everybody has a pier of their own.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local BoatModel = require(ReplicatedStorage.Shared.BoatModel)
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Landscape = require(ReplicatedStorage.Shared.Landscape)
local PetModel = require(ReplicatedStorage.Shared.PetModel)
local Trips = require(ReplicatedStorage.Shared.Trips)
local Kit = require(script.Parent.Kit)
local Meshes = require(script.Parent.Meshes)
local Piece = require(script.Parent.Piece)
local Sound = require(script.Parent.Sound)
local State = require(script.Parent.State)

local Docks = {}
local player = Players.LocalPlayer
local C, make, rgb = Kit.Colors, Kit.make, Color3.fromRGB
local SPEED, NEAR, PET = 15, 420, 2.5 -- studs per second; how close the camera has to be; how tall a pet on deck is
local folder
local berths = {} -- [dock] = { state = "none" | "home" | "away" | "back", boat, way, … }

-- the way of a boat as evenly spaced points, rounded at the corners -----------------------------
local function wayOf(dock)
	local path = BoatModel.path(dock)
	local list = {}
	for i = 1, #path - 1 do
		local a, b, c, d = path[math.max(1, i - 1)], path[i], path[i + 1], path[math.min(#path, i + 2)]
		local steps = math.max(2, math.floor((c - b).Magnitude / 2))
		for s = 0, steps - 1 do
			local t = s / steps
			table.insert(list, 0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t * t * t))
		end
	end
	table.insert(list, path[#path])
	return list
end
local LEVEL = Vector3.new(0, Landscape.WATER_LEVEL, 0)
-- Where the boat is after `far` points, and where it looks.
local function onWay(way, far)
	local index = math.clamp(math.floor(far), 1, #way - 1)
	local at = way[index]:Lerp(way[index + 1], math.clamp(far - index, 0, 1))
	local ahead = way[math.min(#way, index + 4)] - way[math.max(1, index - 2)]
	return at + LEVEL, ahead.Unit
end
Docks.wayOf, Docks.onWay, Docks.berths = wayOf, onWay, berths

-- the boat with everybody on it ---------------------------------------------------------------------
local newBoat
function newBoat(dock, crew, cargo)
	local list, late = {}, {}
	local function load(model, scale, at)
		for _, part in model:GetChildren() do
			if part:IsA("BasePart") then
				part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
				part.CastShadow = scale == nil
				local cf = part.CFrame
				if scale then
					part.Size *= scale
					local mesh = part:FindFirstChildOfClass("SpecialMesh")
					if mesh and mesh.MeshType == Enum.MeshType.FileMesh then
						mesh.Scale *= scale
					end
					cf = at * (cf + cf.Position * (scale - 1))
				end
				table.insert(list, { part, cf })
				part.Parent = folder
			end
		end
		model:Destroy()
	end
	-- the real ship, or the simple one until that is here
	local names = { `ship/{dock}` }
	if cargo then
		table.insert(names, `ship/{dock}/chest`)
	end
	local pieces = {}
	for _, name in names do
		table.insert(pieces, Meshes.make(name) or nil)
	end
	if #pieces == #names then
		for _, model in pieces do
			load(model)
		end
	else
		load(BoatModel.build(dock, cargo))
	end
	for i, uid in crew or {} do
		local pet = State.profile.pets[uid]
		local spot = BoatModel.CREW[i]
		if pet and spot then
			local model = PetModel.build(pet.id, pet.v)
			table.insert(late, pet.id)
			local middle, radius = PetModel.bounds(model)
			local scale = PET / (radius * 1.25)
			-- a chest stands where the first pet stood, so on the way home they sit around it
			local at = spot * BoatModel.SCALE + (if cargo then Vector3.new((i - 2) * 0.7, 0, if i == 3 then 0.8 else -1.6) else Vector3.zero)
			load(model, scale, CFrame.new(at.X, at.Y + scale, at.Z) * CFrame.Angles(0, (i - 2) * 0.35, 0) * CFrame.new(-middle.X * scale, 0, 0))
		end
	end
	local wake = make("Part", { Name = "Wake", Size = Vector3.new(4, 0.2, 2), Transparency = 1, Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false }, folder)
	local foam = make("ParticleEmitter", {
		Color = ColorSequence.new(rgb(235, 250, 255)),
		LightInfluence = 0.6,
		Transparency = NumberSequence.new(0.35, 1),
		Size = NumberSequence.new(1.2, 3.6),
		Lifetime = NumberRange.new(1.2, 2),
		Speed = NumberRange.new(0.5, 1.6),
		SpreadAngle = Vector2.new(80, 80),
		Rate = 22,
		Enabled = false,
	}, wake)
	table.insert(list, { wake, CFrame.new(0, 0.2, 8.4) })
	local boat = Piece.new(list)
	boat.foam = foam
	for _, name in if #pieces == #names then {} else names do
		Meshes.when(name, nil, 2, function()
			boat.stale = true
		end)
	end
	for _, id in late do
		Meshes.when(Meshes.pet(id), nil, 2, function()
			boat.stale = true -- there is a better model of somebody on board
		end)
	end
	function boat.again()
		return newBoat(dock, crew, cargo)
	end
	function boat.destroy()
		for _, part in boat.parts do
			part:Destroy()
		end
	end
	return boat
end

local function berth(dock)
	local cf = Config.dockCFrame(dock)
	-- on the pier's side of the boat, so that people can reach it
	local side = if dock % 2 == 1 then 1 else -1
	local spot = make(
		"Part",
		{ Name = `Dock{dock}`, Size = Vector3.one, Transparency = 1, Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false, CFrame = cf * CFrame.new(side * 3, 2.5, 0) },
		folder
	)
	local prompt = make("ProximityPrompt", { ActionText = "Plan a trip", ObjectText = `Boat {dock}`, HoldDuration = 0, MaxActivationDistance = 15, RequiresLineOfSight = false, Enabled = false }, spot)
	local tag =
		make("BillboardGui", { Name = "Tag", Size = UDim2.fromScale(15, 5), StudsOffsetWorldSpace = Vector3.new(-side * 3, 2, 0), LightInfluence = 0, MaxDistance = 190, Enabled = false }, spot)
	local label = Kit.label(tag, { stroke = 3 })
	label.TextScaled = true
	local entry = { dock = dock, rest = cf.Rotation + (cf.Position * Vector3.new(1, 0, 1) + LEVEL), way = wayOf(dock), state = "none", prompt = prompt, tag = tag, label = label, spot = spot }
	prompt.Triggered:Connect(function()
		if entry.state == "back" then
			State.fire("OpenTrip", dock)
		else
			Kit.panels.Trips.open()
		end
	end)
	berths[dock] = entry
end

local function swap(entry, boat)
	if entry.boat then
		entry.boat.destroy()
	end
	entry.boat = boat
end
local function near(): boolean
	local eye = workspace.CurrentCamera.CFrame.Position
	return (eye - Config.TRIP_POS).Magnitude < NEAR
end

-- What a berth should show, compared with what it shows.
local function update(entry)
	local dock = entry.dock
	local trip = State.profile.trips[tostring(dock)]
	local have = dock <= Trips.boats(State.profile.sailed, player:GetAttribute("Pass_fleet") == true)
	local wanted = if trip then (if trip.t <= State.now() then "back" else "away") elseif have then "home" else "none"
	if wanted ~= entry.state then
		local before = entry.state
		entry.state = wanted
		entry.trip = trip
		local seen = near()
		if wanted == "none" then
			swap(entry, nil)
			entry.sail = nil
		elseif wanted == "home" then
			swap(entry, newBoat(dock))
			entry.sail = nil
			if before == "back" and seen then
				Sound.play("splash", 1.3)
			end
		elseif wanted == "away" then
			if before == "home" and seen then -- everybody waves goodbye
				swap(entry, newBoat(dock, trip.c))
				entry.sail = { far = 1, way = 1, time = 0 }
				entry.boat.foam.Enabled = true
				Sound.play("splash")
			else
				swap(entry, nil)
				entry.sail = nil
			end
		else
			swap(entry, newBoat(dock, trip.c, true))
			entry.sail = if before == "away" and seen then { far = #entry.way * 0.62, way = -1, time = 0 } else nil
			entry.boat.foam.Enabled = entry.sail ~= nil
		end
		if entry.boat then
			entry.boat.move(entry.rest)
		end
	end
	entry.prompt.Enabled = (wanted == "home" or wanted == "back") and not entry.sail
	entry.prompt.ActionText = if wanted == "back" then "Unload" else "Plan a trip"
	entry.prompt.ObjectText = if wanted == "back" then "Your pets are back!" else `Boat {dock}`
	entry.tag.Enabled = wanted == "back" or wanted == "away"
	if wanted == "back" then
		entry.label.Text = if entry.sail then "They are coming home!" else "BACK!"
		entry.label.TextColor3 = rgb(150, 255, 140)
		entry.tag.StudsOffsetWorldSpace = Vector3.new(0, 15, 0)
	elseif wanted == "away" then
		entry.label.Text = `{Trips.place(trip.p).name}\n{Format.time(trip.t - State.now())}`
		entry.label.TextColor3 = C.white
		entry.tag.StudsOffsetWorldSpace = Vector3.new(0, 1, 0)
	end
end

local function animate(dt)
	if not near() then
		for _, entry in berths do -- nobody is looking: whoever is on the way has arrived
			if entry.sail then
				entry.sail = nil
				if entry.state == "away" then
					swap(entry, nil)
				elseif entry.boat then
					entry.boat.foam.Enabled = false
					entry.boat.move(entry.rest)
				end
			end
		end
		return
	end
	local time = os.clock()
	for dock, entry in berths do
		local boat = entry.boat
		if not boat then
			continue
		elseif boat.stale then
			local fresh = boat.again()
			fresh.foam.Enabled = boat.foam.Enabled
			swap(entry, fresh)
			boat = fresh
			boat.move(entry.rest)
		end
		local rock = CFrame.new(0, math.sin(time * 1.3 + dock) * 0.2, 0) * CFrame.Angles(math.sin(time * 1.1 + dock * 2) * 0.025, 0, math.cos(time * 0.9 + dock) * 0.04)
		local sail = entry.sail
		if sail then
			sail.time += dt
			local pace = math.min(SPEED, 2 + sail.time * 3)
			if sail.way < 0 then -- slow down for the pier
				pace = math.clamp((sail.far - 1) * 1.1, 2, SPEED)
			end
			sail.far += sail.way * pace * dt / 2 -- two studs from point to point
			if sail.far >= #entry.way or sail.far <= 1 then
				entry.sail = nil
				if sail.way > 0 then
					swap(entry, nil)
				else
					boat.foam.Enabled = false
					boat.move(entry.rest)
					Sound.play("good")
					update(entry)
				end
				continue
			end
			local at, ahead = onWay(entry.way, sail.far)
			-- out at the berth and home again it lies straight; in between it follows its bow
			local blend = math.clamp((sail.far - 1) / (if sail.way > 0 then 6 else 16), 0, 1)
			local course = CFrame.lookAt(at, at + ahead * sail.way)
			local straight = entry.rest.Rotation + at
			boat.move(straight:Lerp(course, blend * blend * (3 - 2 * blend)) * rock)
		else
			boat.move(entry.rest * rock)
		end
	end
end

function Docks.start()
	folder = make("Folder", { Name = "Docks" }, workspace)
	for dock = 1, #Trips.BOATS + 1 do
		berth(dock)
	end
	local function all()
		for _, entry in berths do
			update(entry)
		end
	end
	State.watch({ "trips", "sailed" }, all)
	player:GetAttributeChangedSignal("Pass_fleet"):Connect(all)
	local skip, pile = false, 0
	RunService.Heartbeat:Connect(function(dt)
		pile += dt
		skip = not skip
		if not skip then -- boats are slow: every other frame is plenty
			animate(math.min(0.2, pile))
			pile = 0
		end
	end)
	while true do
		task.wait(1)
		all()
	end
end

return Docks
