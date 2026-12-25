-- Packs sculpted models for the game: `lune run tools/sculpt/pack <recipes> <sculpt folder> <out.rbxm>`
-- One StringValue per model, named by its key: base64(zstd(length of header, header as JSON, pieces)). The game unpacks them
-- in src/client/Controllers/Meshes.luau. Header: { p = { { id, offset } }, g = { { piece, name, limb, r, g, b, material,
-- transparency, reflectance, x, y, z, size x, size y, size z } } }
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

local recipes, folder, target = process.args[1], process.args[2], process.args[3]
local CHUNK = 190000 -- a StringValue holds 200,000 characters

local LETTERS = buffer.fromstring("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/")
local function base64(data: string): string
	local input = buffer.fromstring(data .. "\0\0")
	local length = #data
	local out = buffer.create((length + 2) // 3 * 4)
	local at = 0
	for i = 0, length - 1, 3 do
		local n = buffer.readu8(input, i) * 65536 + buffer.readu8(input, i + 1) * 256 + buffer.readu8(input, i + 2)
		buffer.writeu8(out, at, buffer.readu8(LETTERS, n // 262144))
		buffer.writeu8(out, at + 1, buffer.readu8(LETTERS, n // 4096 % 64))
		buffer.writeu8(out, at + 2, if i + 1 < length then buffer.readu8(LETTERS, n // 64 % 64) else 61)
		buffer.writeu8(out, at + 3, if i + 2 < length then buffer.readu8(LETTERS, n % 64) else 61)
		at += 4
	end
	return buffer.tostring(out)
end
-- Roblox wants to know the unpacked size beforehand, so it goes into the frame's own header.
local function squeeze(data: string): string
	local frame = serde.compress("zstd", data, 19)
	local flags = string.byte(frame, 5)
	assert(string.sub(frame, 1, 4) == "\x28\xb5\x2f\xfd" and bit32.band(flags, 0xFB) == 0, "unexpected zstd frame")
	return string.sub(frame, 1, 4) .. string.char(bit32.bor(0xA0, flags)) .. string.pack("<I4", #data) .. string.sub(frame, 7)
end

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
	local text = base64(squeeze(string.pack("<I4", #header) .. header .. table.concat(parts)))
	bytes += #text
	local value = roblox.Instance.new("StringValue")
	value.Name = string.gsub(model.key, "_", " ")
	value.Value = string.sub(text, 1, CHUNK)
	for i = 1, (#text - 1) // CHUNK do -- the rest goes into children
		local more = roblox.Instance.new("StringValue")
		more.Name = tostring(i)
		more.Value = string.sub(text, i * CHUNK + 1, (i + 1) * CHUNK)
		more.Parent = value
	end
	value.Parent = out
end
fs.writeFile(target, roblox.serializeModel({ out }))
print(`{#order} models packed, {math.round(bytes / 1000)} KB of text, {math.round(#fs.readFile(target) / 1000)} KB on disk`)
