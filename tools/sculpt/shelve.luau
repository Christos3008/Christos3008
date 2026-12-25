-- Packs the sculpted things of the map for the game: `lune run tools/sculpt/shelve <scenery folder> <out.rbxm> <info.luau>`
-- One StringValue per look, in the same form as tools/sculpt/pack.luau, with a palette (c) in the header: the fourth number of
-- every corner says which colour it has. The info file tells the game how large and how detailed each look is.
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local Squeeze = require("../squeeze")

local folder, target, info = process.args[1], process.args[2], process.args[3]
-- layers of tools/sculpt/scenery.cpp → material, reflectance
local LAYERS = { Solid = { "SmoothPlastic", 0 }, Gloss = { "SmoothPlastic", 0.06 }, Neon = { "Neon", 0 }, Glass = { "Glass", 0.04 } }
local meshes = buffer.fromstring(fs.readFile(folder .. "/meshes.bin"))
local blobs, order, current = {}, {}, nil
for _, line in string.split(fs.readFile(folder .. "/index.txt"), "\n") do
	local f = string.split(line, " ")
	if f[1] == "B" then
		blobs[f[2]] = { tonumber(f[3]), tonumber(f[4]) }
	elseif f[1] == "M" then
		current = { key = f[2], palette = "", groups = {} }
		table.insert(order, current)
	elseif f[1] == "K" then
		current.palette = f[2]
	elseif f[1] == "G" then
		table.insert(current.groups, f)
	end
end

local cache = folder .. "/shelf"
if not fs.isDir(cache) then
	fs.writeDir(cache)
end
local out = roblox.Instance.new("Folder")
out.Name = "Looks"
local bytes, facts, fresh = 0, {}, 0
for _, look in order do
	if #look.groups == 0 then
		continue
	end
	local pieces, list, groups, parts, size = {}, {}, {}, {}, 0
	local triangles, reach, ids = 0, 0, {}
	for _, f in look.groups do
		local id = f[2]
		if not pieces[id] then
			table.insert(list, { string.sub(id, 1, 14), size })
			pieces[id] = #list
			table.insert(parts, buffer.readstring(meshes, blobs[id][1], blobs[id][2]))
			size += blobs[id][2]
		end
		local layer = LAYERS[f[3]]
		local group = { pieces[id], f[3], "", tonumber(f[4]), tonumber(f[5]), tonumber(f[6]), layer[1], tonumber(f[7]), layer[2] }
		local far = 0
		for i = 10, 15 do
			table.insert(group, tonumber(f[i]))
		end
		for i = 10, 12 do
			far += (math.abs(tonumber(f[i])) + tonumber(f[i + 3]) / 2) ^ 2
		end
		table.insert(groups, group)
		table.insert(ids, table.concat(f, " "))
		triangles += tonumber(f[9])
		reach = math.max(reach, math.sqrt(far))
	end
	local place = `{cache}/{serde.hash("md5", "1" .. look.palette .. table.concat(ids, "\n"))}`
	local text
	if fs.isFile(place) then
		text = fs.readFile(place)
	else
		local header = serde.encode("json", { p = list, g = groups, c = look.palette })
		text = Squeeze.text(string.pack("<I4", #header) .. header .. table.concat(parts))
		fs.writeFile(place, text)
		fresh += 1
	end
	bytes += #text
	Squeeze.value(look.key, text).Parent = out
	table.insert(facts, `{look.key} {triangles} {math.ceil(reach * 10) / 10}`)
end
fs.writeFile(target, roblox.serializeModel({ out }))
fs.writeFile(
	info,
	table.concat({
		"-- Made by tools/sculpt/shelve.luau: how many triangles every sculpted look of the map has, and how far it reaches.",
		"local Looks = {}",
		`for key, triangles, reach in string.gmatch("{table.concat(facts, ";")};", "([^ ;]+) (%d+) ([%d.]+);") do`,
		"\tLooks[key] = { triangles = tonumber(triangles), reach = tonumber(reach) }",
		"end",
		"return Looks",
		"",
	}, "\n")
)
print(`{#order} looks packed ({fresh} new), {math.round(bytes / 1000)} KB of text, {math.round(#fs.readFile(target) / 1000)} KB on disk`)
