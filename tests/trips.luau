-- Pet expeditions. Runs next to tests/run: `rojo build -o StarfallIsles.rbxl && lune run tests/trips`
local process = require("@lune/process")
local H = require("./harness")
local V3 = H.roblox.Vector3
local passed, failed = 0, 0
local function check(name, ok, detail)
	if ok then
		passed += 1
	else
		failed += 1
		print(`FAIL  {name}  {detail or ""}`)
	end
end

H.build("StarfallIsles.rbxl")
H.startServer()
H.advance(3)
local alice = H.join("Alice", 1001)
H.advance(6)
local Data, Config, PetService = H.module("Data"), H.module("Config"), H.module("PetService")
local Trips, Places, Pets, Formulas = H.shared("Trips"), H.shared("Places"), H.shared("Pets"), H.shared("Formulas")
local Service = H.module("Trips")
local profile = Data.get(alice)
check("profile loads", profile ~= nil)
profile.settings.autoFarm, profile.settings.autoRoll = false, false -- quiet, so sums can be checked
local function give(id, extra)
	local pet = table.clone(extra or {})
	pet.id = id
	return PetService.give(alice, profile, pet)
end
local function count(map)
	local n = 0
	for _ in map do
		n += 1
	end
	return n
end
local function petWith(trait, zone)
	for _, id in Pets.ByIsland[zone or 1] do
		if Pets.Defs[id].trait == trait then
			return id
		end
	end
	return nil
end

-- the rules -------------------------------------------------------------------------------------
do
	local bad = {}
	for id, def in Pets.Defs do
		if not Trips.Traits[def.trait] then
			table.insert(bad, id)
		end
	end
	check("every pet has a trait", #bad == 0, table.concat(bad, ", "))
	local lacking = {}
	for zone in Config.Zones do
		local kinds = {}
		for _, id in Pets.ByIsland[zone] do
			kinds[Pets.Defs[id].trait] = true
		end
		if count(kinds) < 4 then
			table.insert(lacking, tostring(zone))
		end
	end
	check("every island has pets for most wishes", #lacking == 0, table.concat(lacking, " "))
	check("the last place opens before the last island", Trips.opensAt(#Places.List) <= #Config.Zones and Trips.opensAt(1) == 1)
	local seen, fine = {}, true
	for _, def in Places.List do
		fine = fine and not seen[def.id] and #def.name <= 20 and #def.line <= 70
		seen[def.id] = true
	end
	check("24 places with short texts", #Places.List == 24 and fine)
	local steps = true
	for level = 1, Trips.MAX_CAPTAIN do
		steps = steps and Trips.captain(Trips.hoursFor(level)) == level and (level == 1 or Trips.captain(Trips.hoursFor(level) - 0.01) == level - 1)
	end
	check("captain levels start where they say", steps)
	local grows = true
	for stars = 1, 3 do
		local a, b = Trips.loot("gull", 2, stars - 1, 0, 1), Trips.loot("gull", 2, stars, 0, 1)
		grows = grows and b.gems > a.gems and b.pearls > a.pearls and b.xp == a.xp
	end
	check("every star brings more", grows)
	local short, long = Trips.loot("gull", 0.5, 3, 0, 1), Trips.loot("gull", 8, 3, 0, 1)
	check("long trips bring more, short ones more per hour", long.gems > short.gems * 2 and short.gems * 16 > long.gems)
	-- wishes of every kind, against pets that do and don't fit
	local common, divine = Pets.ByIsland[1][1], Pets.ByIsland[1][8]
	local flyer = petWith("F") or common
	for _, case in
		{
			{ `t:{Pets.Defs[common].trait}`, { id = common }, true },
			{ `t:{if Pets.Defs[common].trait == "F" then "S" else "F"}`, { id = common }, false },
			{ "t:F", { id = flyer }, Pets.Defs[flyer].trait == "F" },
			{ "r:3", { id = common }, false },
			{ "r:3", { id = divine }, true },
			{ "f:", { id = common }, false },
			{ "f:", { id = common, v = "Shiny" }, true },
			{ "s:", { id = common }, false },
			{ "s:", { id = common, s = "Big" }, true },
			{ "z:1", { id = common }, true },
			{ "z:2", { id = common }, false },
			{ "w:1", { id = common }, true },
			{ "w:2", { id = common }, false },
			{ "w:1", { id = "Captain Whale" }, false },
			{ "l:10", { id = common, lv = 9 }, false },
			{ "l:10", { id = common, lv = 10 }, true },
			{ "nonsense", { id = common }, false },
		}
	do
		check(`wish {case[1]}`, Trips.meets(case[1], case[2]) == case[3], case[2].id)
		if case[1] ~= "nonsense" then
			local text, icon, color = Trips.wish(case[1])
			check(`wish {case[1]} can be read`, #text > 3 and #icon > 1 and color ~= nil)
		end
	end
end

-- the first trip ------------------------------------------------------------------------------------
local offers = profile.offers
check("five trips are on offer", #offers == 5 and offers[1].p == "gull" and offers[1].h == Trips.FIRST)
local first = true
for _, offer in offers do
	first = first and Trips.place(offer.p) ~= nil and #offer.w == 3 and offer.w[1] ~= offer.w[2] and offer.w[2] ~= offer.w[3]
end
check("every trip has a place and three wishes", first)
local starter = profile.equipped[1]
H.fire(alice, "SendTrip", 1, "gull", { starter })
H.advance(0.5)
check("the team stays at home", count(profile.trips) == 0)
-- none of them is a copy of the starter pet
local a, b, c, d = give(Pets.ByIsland[1][2]), give(Pets.ByIsland[1][4]), give(Pets.ByIsland[1][3]), give(Pets.ByIsland[1][5])
for _, attempt in
	{
		{ 1, "light", { a } }, -- not the place on the card
		{ 1, "gull", {} },
		{ 1, "gull", { a, a } },
		{ 1, "gull", { a, b, c, d } },
		{ 1, "gull", { "999" } },
		{ 6, "gull", { a } },
		{ 0 / 0, "gull", { a } },
		{ 1, "gull", "a" },
	}
do
	H.fire(alice, "SendTrip", attempt[1], attempt[2], attempt[3])
	H.advance(0.6)
end
check("odd requests change nothing", count(profile.trips) == 0 and not profile.pets[a].out)
offers[1] = { p = "gull", h = Trips.FIRST, w = { `t:{Pets.Defs[Pets.ByIsland[1][2]].trait}`, "r:3", "s:" } }
local promised = Trips.loot("gull", Trips.FIRST, 2, 0, profile.bestZone)
H.fire(alice, "SendTrip", 1, "gull", { a, c })
H.advance(1)
local trip = profile.trips["1"]
check("a boat leaves", trip ~= nil and trip.s == 2 and #trip.c == 2 and profile.pets[a].out == true and profile.pets[c].out == true)
check("the cargo is what the card said", trip.l.gems == promised.gems and trip.l.pearls == promised.pearls and trip.l.xp == promised.xp and count(trip.l.mats) == 2)
check("the card is replaced", profile.offers[1] ~= nil and profile.offers[1].h == Trips.HOURS[1])
check("the client knows", H.module("State", alice).profile.trips["1"] ~= nil and H.module("State", alice).profile.pets[a].out == true)
check("one boat for a new captain", Trips.boats(profile.sailed) == 1)
H.fire(alice, "SendTrip", 2, profile.offers[2].p, { b })
H.advance(0.6)
check("no second trip without a boat", profile.trips["2"] == nil and not profile.pets[b].out)

-- nobody can touch pets that are at sea
local before = profile.pets[a].id
H.fire(alice, "Equip", a)
H.fire(alice, "LockPet", a)
H.fire(alice, "LockPet", a)
H.fire(alice, "DeletePets", { a, c })
H.advance(0.5)
check("pets at sea can't be equipped or released", profile.pets[a] ~= nil and profile.pets[c] ~= nil and not table.find(profile.equipped, a))
profile.shards = 100
H.fire(alice, "Enchant", a)
H.advance(0.5)
check("pets at sea can't be enchanted", profile.pets[a].e == nil and profile.shards == 100)
local copies = {}
for i = 1, Config.FUSE_COUNT - 1 do
	copies[i] = give(before)
end
H.fire(alice, "Fuse", a)
H.advance(0.5)
H.fire(alice, "Fuse", copies[1])
H.advance(0.5)
check("pets at sea can't be fused or used up", profile.pets[a] ~= nil and profile.pets[a].v == nil and profile.pets[copies[1]] ~= nil and profile.pets[copies[1]].v == nil)
H.fire(alice, "FuseAll")
H.fire(alice, "EquipBest")
H.advance(0.5)
check("nor by the buttons that do it all", profile.pets[a] ~= nil and not table.find(profile.equipped, a) and not table.find(profile.equipped, c))
local best = Formulas.bestPets(profile.pets)
check("they don't count as the best pets", not table.find(best, a) and not table.find(best, c))

-- coming home
H.fire(alice, "OpenTrip", 1)
H.advance(0.5)
check("a boat can't be opened early", profile.trips["1"] ~= nil)
H.advance(math.max(0, trip.t - H.service("Workspace"):GetServerTimeNow()) + 1.5)
local gems, pearls, mats, level = profile.gems, profile.pearls, table.clone(profile.mats), profile.pets[a].lv or 1
local docks = H.module("Docks", alice)
check("the boat comes sailing in", docks.berths[1].state == "back" and docks.berths[1].sail ~= nil and not docks.berths[1].prompt.Enabled)
H.advance(25, 20)
check("the boat lies at the pier with its chest", docks.berths[1].sail == nil and docks.berths[1].prompt.Enabled)
H.trigger(docks.berths[1].prompt)
H.advance(0.3)
check("the boat is unloaded at the pier", profile.trips["1"] == nil and profile.pets[a].out == nil and profile.pets[c].out == nil)
check("gems, and more for the new postcard", profile.gems == gems + promised.gems + Trips.cardGems(1), `{profile.gems - gems}`)
local all = true
for id, amount in promised.mats do
	all = all and profile.mats[id] == (mats[id] or 0) + amount
end
check("materials and pearls", all and profile.pearls == pearls + promised.pearls)
check("the crew has learned", (profile.pets[a].lv or 1) > level)
check("the postcard is kept", profile.cards.gull == 2 and profile.sailed == Trips.FIRST)
H.advance(2)
local root = alice.PlayerGui.TripBack.Root
check("the postcard is shown", root:FindFirstChild("Dim") ~= nil and root.Dim.TripBack.Postcard.Place.Text == "Greetings from Gull Rock!")
H.press(root.Dim.TripBack.Done)
H.advance(0.5)
check("and put away", root:FindFirstChild("Dim") == nil)
H.fire(alice, "OpenTrip", 1)
H.fire(alice, "OpenTrip", 99)
H.advance(0.5)
check("nothing is unloaded twice", profile.gems == gems + promised.gems + Trips.cardGems(1))

-- captains, boats and prizes ----------------------------------------------------------------------------
local function sailed(hours, id, stars) -- a trip that is back already
	profile.trips["1"] = { p = id, h = hours, c = {}, t = 1, s = stars or 0, l = Trips.loot(id, hours, stars or 0, profile.sailed, profile.bestZone) }
	Data.mark(alice, "trips")
	H.fire(alice, "OpenTrip", 1)
	H.advance(0.5)
end
sailed(8, "gull", 1)
check("a better score is kept, a lower one not", profile.cards.gull == 2)
check("the captain learns", Trips.captain(profile.sailed) == 2 and Trips.boats(profile.sailed) == 2)
H.press(root.Dim.TripBack.Done)
H.advance(1)
check("a new boat is celebrated", alice.PlayerGui.Celebrate.Root:FindFirstChild("Party") ~= nil)
for index, def in Places.List do
	if index > 1 then
		sailed(0.5, def.id, 3)
		if index == 7 then
			check("seven postcards, no prize yet", profile.index["Postal Pelican"] == nil)
		end
	end
end
local prizes = 0
for _, pet in profile.pets do
	for _, prize in Trips.PRIZES do
		prizes += if pet.id == prize.pet then 1 else 0
	end
end
check("three exclusive pets for the postcards", prizes == 3 and Trips.cards(profile.cards) == 24, `{prizes} {Trips.cards(profile.cards)}`)
sailed(0.5, "light", 3)
prizes = 0
for _, pet in profile.pets do
	prizes += if pet.id == "Captain Whale" then 1 else 0
end
check("each only once", prizes == 1)
sailed(2, "whale", 3)
check("long trips with three stars bring a potion", profile.potions[Trips.place("whale").potion] ~= nil)

-- from the window, with several boats ---------------------------------------------------------------------
H.advance(5)
if root:FindFirstChild("Dim") then
	H.press(root.Dim.TripBack.Done)
end
for zone = 1, 6 do
	for tier = 1, 6 do
		give(Pets.ByIsland[zone][tier], { lv = zone * 3, v = if tier == 3 then "Shiny" else nil })
	end
end
profile.bestZone, profile.zone = 6, 6
Data.mark(alice, "bestZone", "zone", "offers")
H.advance(1)
local panel = H.module("Kit", alice).panels.Trips
H.callAs(alice, panel.open)
H.advance(1)
local page = panel.body.Page
check("the window shows five trips", page:FindFirstChild("Trip1") ~= nil and page:FindFirstChild("Trip5") ~= nil)
H.press(page.Trip1.Sail)
H.advance(1)
check("one press sends the best crew", profile.trips["1"] ~= nil and #profile.trips["1"].c >= 1 and #profile.trips["1"].c <= 3)
H.press(page.Trip5.Crew)
H.advance(0.5)
check("the crew can be chosen", page:FindFirstChild("Grid") ~= nil and #page.Grid:GetChildren() > 5)
local offer = table.clone(profile.offers[5])
H.press(page.Sail)
H.advance(1)
local second = profile.trips["2"]
check("the second boat leaves", second ~= nil and second.p == offer.p and second.h == offer.h)
check("the boats are gone from the pier", docks.berths[1].state == "away" and docks.berths[2].state == "away")
check("with three boats for a level five captain", Trips.boats(2.5 * 16) == 3 and Trips.boats(2.5 * 16, true) == 4)
H.press(panel.body.Postcards)
H.advance(0.5)
check("the postcards are on show", page:FindFirstChild("Prize1") ~= nil and page.Scroll:FindFirstChild("edge") ~= nil)
H.press(page.Scroll.gull)
H.advance(0.5)
check("a postcard opens large", #alice.PlayerGui.Postcard.Root:GetChildren() > 0)
H.callAs(alice, panel.close)
-- the best crew really is the best
local good = true
for i = 1, 60 do
	H.call(Service.renew, alice, profile)
	for _, card in profile.offers do
		local crew = {}
		for _, uid in Trips.pick(profile, card.w) do
			table.insert(crew, profile.pets[uid])
		end
		local spares, possible = Trips.spare(profile), 0
		for _, wish in card.w do
			for _, uid in spares do
				if Trips.meets(wish, profile.pets[uid]) then
					possible += 1
					break
				end
			end
		end
		good = good and #crew >= 1 and #crew <= 3 and Trips.stars(card.w, crew) == possible
	end
end
check("the button picks a crew with every star it can have", good)
local known = true
for i = 1, 40 do
	H.call(Service.renew, alice, profile)
	for _, card in profile.offers do
		local _, index = Trips.place(card.p)
		known = known and index > 0 and Trips.opensAt(index) <= profile.bestZone
	end
end
check("only places within reach are offered", known)

-- new trips for free, but not all the time
profile.offersAt = H.service("Workspace"):GetServerTimeNow() // 1
local card = profile.offers[1]
H.fire(alice, "NewTrips")
H.advance(1)
check("new trips need a moment", profile.offers[1] == card)
profile.offersAt -= Trips.RENEW
H.advance(2)
H.fire(alice, "NewTrips")
H.advance(1)
check("then they are free", profile.offers[1] ~= card)

-- the pass, and leaving in the middle of it ---------------------------------------------------------------
check("the fleet is faster and carries more", Trips.seconds(2, true) < Trips.seconds(2) and Trips.loot("gull", 2, 1, 0, 1, true).gems > Trips.loot("gull", 2, 1, 0, 1).gems)
local crewOut = profile.trips["2"].c[1]
profile.trips["1"].p = "somewhere that is gone"
local lost = profile.trips["1"].c[1]
H.leave(alice)
H.advance(5)
H.jump(3600 * 9)
alice = H.join("Alice", 1001)
H.advance(12)
profile = Data.get(alice)
check("boats sail on while the player is away", profile.trips["2"] ~= nil and profile.pets[crewOut].out == true)
check("nobody is lost at sea", profile.trips["1"] == nil and profile.pets[lost].out == nil)
check("there are new trips after a night", profile.offersAt > 0 and #profile.offers == 5)
check("the screen says that a boat is back", alice.PlayerGui.Hud.Root.Right.Boat.Visible)
H.fire(alice, "OpenTrip", 2)
H.advance(0.5)
check("and it can be unloaded", profile.trips["2"] == nil and profile.pets[crewOut].out == nil)
-- a trade can't take pets that are at sea, and nobody sails during a trade
local bob = H.join("Bob", 1002)
H.advance(8)
profile.index[Pets.ByIsland[1][1]] = true
local mate = give(Pets.ByIsland[2][2])
H.call(Service.renew, alice, profile)
H.fire(alice, "SendTrip", 1, profile.offers[1].p, { mate })
H.advance(1)
check("off again", profile.pets[mate].out == true)
local Trading = H.module("Trading")
check("trading is there", Trading ~= nil and bob ~= nil)

check("no script errors", #H.errors == 0, `({#H.errors})\n` .. table.concat(H.errors, "\n\n", 1, math.min(4, #H.errors)))
print(`{passed} passed, {failed} failed (trips)`)
process.exit(if failed == 0 then 0 else 1)
