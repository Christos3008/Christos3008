-- The land: every island can be walked from bridge to bridge, nothing important floats or sinks, and the whole
-- terrain builds without errors. Run next to tests/run: `lune run tests/land`
local process = require("@lune/process")
local H = require("./harness")
local V3 = H.roblox.Vector3
local passed, failed = 0, 0
local function check(name, ok, detail)
	if ok then
		passed += 1
	else
		failed += 1
		print(`FAIL  {name}  {detail or ""}`)
	end
end
H.maxTiles = math.huge
H.build("StarfallIsles.rbxl")
H.startServer()
local workspace = H.service("Workspace")
for _ = 1, 4000 do
	if workspace:GetAttribute("LandReady") then
		break
	end
	H.advance(0.5)
end
check("all the land is built", workspace:GetAttribute("LandReady") == true, `{H.tiles} tiles`)
check("it fills with land", H.voxels > 300000, tostring(H.voxels))
check("there is sea everywhere, in all three worlds", H.sea >= 3 * 1536 * 4096, tostring(H.sea))
check("no errors while building", #H.errors == 0, H.errors[1])
check("coloured cliffs work", #H.warnings == 0, H.warnings[1])

local Config, Land = H.module("Config"), H.shared("Landscape")
local function height(at)
	return Land.height(at.X, at.Z) or -99
end
local bad = {}
local function expect(ok, what)
	if not ok then
		table.insert(bad, what)
	end
end
for i in Config.Zones do
	local c = Config.zoneCenter(i)
	for z = -76, 76, 4 do -- the way through the middle is flat
		for _, x in { -6, 0, 6 } do
			local h = height(c + V3.new(x, 0, z))
			expect(math.abs(h) < 0.6, `island {i} path {x},{z}: {h}`)
		end
	end
	local stage = height(Config.stagePosition(i))
	expect(math.abs(stage) < 1, `island {i} stage: {stage}`)
	expect(height(Config.chestPosition(i)) > -0.6, `island {i} chest: {height(Config.chestPosition(i))}`)
	expect(height(Config.pondPosition(i)) < -4, `island {i} pond is dry`)
end
for plot = 1, Config.MAX_PLAYERS do
	local cf = Config.plotCFrame(plot)
	for _, d in { { 0, 0 }, { 26, -26 }, { -26, -26 }, { 0, -26 }, { 20, 10 }, { -20, 10 } } do
		local h = height((cf * H.roblox.CFrame.new(d[1], 0, d[2])).Position)
		expect(math.abs(h) < 0.8, `plot {plot} {d[1]},{d[2]}: {h}`)
	end
end
for r = 0, 128, 8 do
	expect(math.abs(height(V3.new(0, 0, r))) < 0.6 or r > 118, `hub path {r}: {height(V3.new(0, 0, r))}`)
end
check("islands, plots and paths are where the game expects them", #bad == 0, `{#bad} problems: {table.concat(bad, "; ", 1, math.min(6, #bad))}`)
-- Grass would grow through any floor that lies flat on it.
local grassy, floors = {}, 0
for _, part in workspace.Map:GetDescendants() do
	if part:IsA("BasePart") and part.Transparency < 1 and not part:FindFirstChildOfClass("SpecialMesh") and part.ClassName == "Part" and part.Shape.Name ~= "Ball" then
		local cf, size = part.CFrame, part.Size
		local lying = math.abs(cf.RightVector.Y) > 0.97
		local tall, wide, deep = if lying then size.X else size.Y, if lying then size.Y else size.X, size.Z
		local top = cf.Position.Y + tall / 2
		if (lying or math.abs(cf.UpVector.Y) > 0.97) and wide * deep > 20 and top < 1.05 and top > -1 and cf.Position.X > -3000 then
			local across = if lying then cf.UpVector else cf.RightVector
			local bad, all = 0, 0
			for a = -wide / 2 + 1, wide / 2 - 1, 2.5 do
				for b = -deep / 2 + 0.7, deep / 2 - 0.7, 2.5 do
					local at = cf.Position + across * a + cf.LookVector * b
					local world = math.clamp(math.floor(at.X / Config.WORLD_GAP + 0.5) + 1, 1, #Config.Worlds)
					local ground, shore, wet, island, isle = Land.land(world, at.X, at.Z)
					all += 1
					if (part.Shape.Name ~= "Cylinder" or a * a + b * b < (wide / 2 - 1) ^ 2) and top - ground < 1.05 and top - ground > -0.8 then
						bad += if Land.paint(at.X, at.Z, ground, shore, wet, 0, island, isle) == H.roblox.Enum.Material.Grass then 1 else 0
					end
				end
			end
			floors += 1
			if all > 0 and bad / all > 0.3 then
				table.insert(grassy, `{part:GetFullName()} at {cf.Position}`)
			end
		end
	end
end
check("no grass grows through floors", floors > 500 and #grassy == 0, `{#grassy} of {floors}: {table.concat(grassy, "; ", 1, math.min(4, #grassy))}`)
print(`{passed} passed, {failed} failed. {H.tiles} tiles, {H.voxels} voxels sampled`)
process.exit(if failed > 0 then 1 else 0)
