--!strict
-- The only server Script. init() runs for every system before any start() begins.
local Systems = script.Systems
local loaded: { any } = {}
for _, child in Systems:GetChildren() do
	if child:IsA("ModuleScript") then
		table.insert(loaded, require(child) :: any)
	end
end
for _, system in loaded do
	if system.init then
		system.init()
	end
end
for _, system in loaded do
	if system.start then
		task.spawn(system.start)
	end
end
workspace:SetAttribute("ServerReady", true)
