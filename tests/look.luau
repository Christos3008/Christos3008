-- The painted interface: the pictures load, every window can be built from them, nothing breaks when there is no memory
-- left or when the pictures aren't allowed. Run with: lune run tests/look
local H = require("./harness")
local passed, failed = 0, 0
local function check(name, ok, detail)
	if ok then
		passed += 1
	else
		failed += 1
		print(`FAIL {name}{if detail ~= nil then `  ({detail})` else ""}`)
	end
end

H.maxTiles = 4
H.studio = true
H.build("StarfallIsles.rbxl")
H.images = true
H.startServer()
H.advance(2)
local WINDOWS = {
	"Pets",
	"Skills",
	"Islands",
	"Rebirth",
	"Foundry",
	"Rewards",
	"Index",
	"Trade",
	"Settings",
	"Rolls",
	"Style",
	"Star",
	"Menu",
	"Awards",
	"Charms",
	"Races",
	"Trips",
	"Fishing",
	"Store",
}
local function visit(player) -- opens every window once
	local Kit = H.module("Kit", player)
	local missing = {}
	for _, name in WINDOWS do
		local panel = Kit.panels[name]
		if panel then
			H.callAs(player, panel.open)
			H.advance(0.6)
			if not panel.frame.Visible then
				table.insert(missing, name)
			end
			H.callAs(player, panel.close)
			H.advance(0.3)
		else
			table.insert(missing, name)
		end
	end
	return table.concat(missing, " ")
end
local function count(player)
	local painted, blank, views = 0, 0, 0
	for _, object in player.PlayerGui:GetDescendants() do
		if object.ClassName == "ImageLabel" then
			if H.imageOf[object.ImageContent] then
				painted += 1
			else
				blank += 1
			end
		elseif object.ClassName == "ViewportFrame" and object.Name == "Icon" then
			views += 1
		end
	end
	return painted, blank, views
end

local anna = H.join("Anna", 501)
H.advance(6)
local Art = H.module("Art", anna)
check("the pictures load", Art.works == true, Art.problem)
check("they don't stay in the small memory", H.imageCount == 0, H.imageCount)
check("every window opens", visit(anna) == "", visit(anna))
local painted, blank, views = count(anna)
check("the interface is painted", painted > 300, painted)
check("no picture is empty", blank == 0, blank)
check("no icon is left as a 3D model", views == 0, views)
local Icons = H.module("Icons", anna)
local without = {}
for name in Icons.Names do
	if not Art.has("i/" .. name) then
		table.insert(without, name)
	end
end
check("every icon has a picture", #without == 0, table.concat(without, " "))
do -- and every pass has its own
	local missing = {}
	for _, pass in H.module("Catalog").Passes do
		if not Art.has(`i/p_{pass.key}`) or not Art.has(`i/p_{pass.key}@small`) then
			table.insert(missing, pass.key)
		end
	end
	check("every pass has its own picture", #missing == 0, table.concat(missing, " "))
end
local Config = H.module("Config")
for name in Config.Rarities do
	check(`a frame for {name}`, Art.has("tier_" .. string.lower(name)))
end
for _, piece in { "btn", "tile", "win", "block" } do
	check(`{piece} has its gloss`, Art.has(piece .. "_shine"))
end

-- no memory for more than three sheets
H.bakes = false
H.imageRoom = H.imageCount + 3
local bob = H.join("Bob", 502)
H.advance(6)
check("too little memory: the plain look", H.module("Art", bob).works == false)
check("too little memory: every window opens", visit(bob) == "")
local some = count(bob)
check("too little memory: no pictures at all", some == 0, some)

-- the owner has not allowed them
H.images = false
local cleo = H.join("Cleo", 503)
H.advance(6)
check("not allowed: the plain look", H.module("Art", cleo).works == false)
check("not allowed: every window opens", visit(cleo) == "")
check("no errors", #H.errors == 0, H.errors[1])

print(`{passed} passed, {failed} failed (look)`)
H.close()
if failed > 0 then
	error("tests failed", 0)
end
