-- Loads the game's shared modules outside Roblox (used by the map baker, balance sim and tests).
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local Loader = {}
function Loader.globals(): { [string]: any }
	local env = {}
	for _, name in
		{
			"Instance",
			"CFrame",
			"Vector3",
			"Vector2",
			"UDim2",
			"UDim",
			"Color3",
			"ColorSequence",
			"ColorSequenceKeypoint",
			"NumberSequence",
			"NumberSequenceKeypoint",
			"NumberRange",
			"BrickColor",
			"Enum",
			"Font",
			"Rect",
			"PhysicalProperties",
			"Region3",
			"Ray",
		}
	do
		env[name] = (roblox :: any)[name]
	end
	return env
end
function Loader.shared()
	local cache = {}
	local env = Loader.globals()
	local function load(name: string)
		if cache[name] then
			return cache[name]
		end
		local parent = setmetatable({}, {
			__index = function(_, key)
				return { __module = key }
			end,
		})
		env.script = { Parent = parent }
		env.require = function(ref)
			return load(ref.__module)
		end
		local fn = luau.load(fs.readFile(`src/shared/{name}.luau`), { debugName = name, environment = env })
		cache[name] = fn()
		return cache[name]
	end
	return load
end
return Loader
