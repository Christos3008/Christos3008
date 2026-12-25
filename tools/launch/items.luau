-- lune run tools/launch/items : writes tools/launch/items.json, the list of everything upload.py makes on Roblox.
-- It comes straight from Catalog.luau and Badges.luau, and tests/launch fails when it is out of date.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local serde = require("@lune/serde")

local loaded = {}
local shared
local function load(name)
	if not loaded[name] then
		local source = fs.readFile(`src/shared/{name}.luau`)
		local env = setmetatable({
			script = { Parent = shared },
			require = function(wanted)
				return load(wanted)
			end,
		}, { __index = getfenv(0) })
		loaded[name] = luau.load(source, { debugName = name, environment = env })()
	end
	return loaded[name]
end
shared = setmetatable({}, {
	__index = function(_, name)
		return name
	end,
})
loaded.LostStars = { found = function() end, COUNT = 0 } -- only needed inside the game
loaded.Ids = { passes = {}, products = {}, gifts = {}, badges = {}, club = "" }

local Catalog, Badges = load("Catalog"), load("Badges")
local items = { passes = {}, products = {}, gifts = {}, badges = {} }
local function picture(kind, name)
	local clean = string.gsub(name, ":", "")
	return string.format("assets/store/%s/%02d %s.%s", kind, #items[kind] + 1, clean, if kind == "passes" then "png" else "jpg")
end
for _, kind in { "passes", "products" } do
	for _, item in if kind == "passes" then Catalog.Passes else Catalog.Products do
		table.insert(items[kind], { key = item.key, name = item.name, text = item.text, price = item.price, picture = picture(kind, item.name) })
	end
end
for _, list in { Catalog.Passes, Catalog.Products } do
	for _, item in list do
		if item.giftId then
			local name = `Gift {item.name}`
			table.insert(items.gifts, { key = item.key, name = name, text = `A present for another player: {item.text}`, price = item.price, picture = picture("gifts", name) })
		end
	end
end
for _, badge in Badges.List do
	table.insert(items.badges, { key = badge.key, name = badge.name, text = badge.text, picture = picture("badges", badge.name) })
end
fs.writeFile("tools/launch/items.json", serde.encode("json", items, true) .. "\n")
print(`{#items.passes} passes, {#items.products} products, {#items.gifts} gifts, {#items.badges} badges`)
