-- `lune run tools/art/pack <folder with sheets> <out.rbxm>`: the pictures of the interface as text, see src/client/Controllers/Art.luau
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Squeeze = require("../squeeze")

local folder, target = process.args[1], process.args[2]
local out = roblox.Instance.new("Folder")
out.Name = "Art"
local index = roblox.Instance.new("StringValue")
index.Name = "index"
index.Value = fs.readFile(folder .. "/index.json")
index.Parent = out
local count, bytes = 0, #index.Value
while fs.isFile(`{folder}/sheet{count + 1}.bin`) do
	count += 1
	local text = Squeeze.text(fs.readFile(`{folder}/sheet{count}.bin`))
	bytes += #text
	Squeeze.value(tostring(count), text).Parent = out
end
fs.writeFile(target, roblox.serializeModel({ out }))
print(`{count} sheets, {bytes // 1000} KB of text`)
