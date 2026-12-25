-- Packed data as text that Roblox can read: base64(zstd(data)), cut into StringValues.
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

local Squeeze = {}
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
function Squeeze.text(data: string): string
	local frame = serde.compress("zstd", data, 19)
	local flags = string.byte(frame, 5)
	assert(string.sub(frame, 1, 4) == "\x28\xb5\x2f\xfd" and bit32.band(flags, 0xFB) == 0, "unexpected zstd frame")
	return base64(string.sub(frame, 1, 4) .. string.char(bit32.bor(0xA0, flags)) .. string.pack("<I4", #data) .. string.sub(frame, 7))
end

-- A StringValue with the text; what doesn't fit goes into children named 1, 2, ...
function Squeeze.value(name: string, text: string)
	local value = roblox.Instance.new("StringValue")
	value.Name = name
	value.Value = string.sub(text, 1, CHUNK)
	for i = 1, (#text - 1) // CHUNK do
		local more = roblox.Instance.new("StringValue")
		more.Name = tostring(i)
		more.Value = string.sub(text, i * CHUNK + 1, (i + 1) * CHUNK)
		more.Parent = value
	end
	return value
end

return Squeeze
