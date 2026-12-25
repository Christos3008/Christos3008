-- The only LocalScript. Waits for the player's data, then starts every controller.
local Controllers = script.Controllers
local State = require(Controllers.State)
State.connect()

local loaded = {}
for _, child in Controllers:GetChildren() do
	if child:IsA("ModuleScript") then
		table.insert(loaded, { name = child.Name, module = require(child) })
	end
end
require(Controllers.Art).load() -- the pictures of the interface, before anything is built with them
State.waitUntilReady()
for _, entry in loaded do
	if entry.module.start then
		task.spawn(entry.module.start)
	end
end
