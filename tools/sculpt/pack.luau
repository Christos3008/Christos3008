-- Packs sculpted models for the game: `lune run tools/sculpt/pack <recipes> <sculpt folder> <out.rbxm>`
-- One StringValue per model, named by its key: base64(zstd(length of header, header as JSON, pieces)). The game unpacks them
-- in src/client/Controllers/Meshes.luau. Header: { p = { { id, offset } }, g = { { piece, name, limb, r, g, b, material,
-- transparency, reflectance, x, y, z, size x, size y, size z } } }
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local Squeeze = require("../squeeze")

local recipes, folder, target = process.args[1], process.args[2], process.args[3]
local rows, current = {}, nil
for _, line in string.split(fs.readFile(recipes), "\n") do
	local kind = string.sub(line, 1, 2)
	if kind == "M " then
		current = {}
		rows[string.split(line, " ")[2]] = current
	elseif kind == "P " then
		table.insert(current, string.split(line, " "))
	end
end
local meshes = buffer.fromstring(fs.readFile(folder .. "/meshes.bin"))
local blobs, models, order = {}, {}, {}
for _, line in string.split(fs.readFile(folder .. "/index.txt"), "\n") do
	local f = string.split(line, " ")
	if f[1] == "B" then
		blobs[f[2]] = { tonumber(f[3]), tonumber(f[4]) }
	elseif f[1] == "M" then
		current = { key = f[2], groups = {} }
		table.insert(order, current)
		models[f[2]] = current
	elseif f[1] == "G" then
		table.insert(current.groups, f)
	end
end

local out = roblox.Instance.new("Folder")
out.Name = "Meshes"
local bytes = 0
for _, model in order do
	local pieces, list, groups, parts, size = {}, {}, {}, {}, 0
	for _, f in model.groups do
		local id = f[2]
		if not pieces[id] then
			table.insert(list, { string.sub(id, 1, 12), size })
			pieces[id] = #list
			table.insert(parts, buffer.readstring(meshes, blobs[id][1], blobs[id][2]))
			size += blobs[id][2]
		end
		local p = rows[model.key][tonumber(f[3]) + 1]
		local group = { pieces[id], f[4], if f[5] == "-" then "" else f[5], tonumber(p[18]), tonumber(p[19]), tonumber(p[20]), p[21], tonumber(p[22]), tonumber(p[23]) }
		for i = 8, 13 do
			table.insert(group, tonumber(f[i]))
		end
		table.insert(groups, group)
	end
	local header = serde.encode("json", { p = list, g = groups })
	local text = Squeeze.text(string.pack("<I4", #header) .. header .. table.concat(parts))
	bytes += #text
	local value = Squeeze.value((string.gsub(model.key, "_", " ")), text)
	value.Parent = out
end
fs.writeFile(target, roblox.serializeModel({ out }))
print(`{#order} models packed, {math.round(bytes / 1000)} KB of text, {math.round(#fs.readFile(target) / 1000)} KB on disk`)
