--!strict
-- Charms: small jewels that are forged from what the side activities give, never from luck. Worn ones work.
export type Def = { id: string, name: string, stat: string, step: number, text: string, color: Color3, a: string, b: string }
local rgb = Color3.fromRGB
local Charms = {
	MAX = 10,
	SLOTS = 3,
	MORE = { 25, 60 }, -- this many levels in all open another slot each
}
-- what charms are made of, where it comes from, and what the first level needs as main and as second part
Charms.Materials = {
	{ id = "glass", name = "Sea Glass", from = "Fishing", color = rgb(120, 236, 214), main = 12, side = 6 },
	{ id = "dust", name = "Rift Dust", from = "Rift Raids", color = rgb(196, 110, 255), main = 9, side = 4 },
	{ id = "bits", name = "Star Bits", from = "Meteors and lost stars", color = rgb(255, 214, 90), main = 4, side = 2 },
	{ id = "teeth", name = "Giant Teeth", from = "Giants", color = rgb(255, 244, 224), main = 2, side = 1 },
}
Charms.Material = {} :: { [string]: any }
for _, material in Charms.Materials do
	Charms.Material[material.id] = material
end
local function charm(id: string, name: string, stat: string, step: number, text: string, color: Color3, a: string, b: string): Def
	return { id = id, name = name, stat = stat, step = step, text = text, color = color, a = a, b = b }
end
Charms.List = {
	charm("clover", "Clover Locket", "luck", 0.03, "+%s%% luck", rgb(92, 214, 96), "glass", "bits"),
	charm("fang", "Ember Fang", "power", 0.05, "+%s%% power", rgb(255, 92, 70), "teeth", "dust"),
	charm("whistle", "Coin Whistle", "coins", 0.05, "+%s%% coins", rgb(255, 200, 60), "glass", "teeth"),
	charm("prism", "Prism Bead", "gems", 0.03, "+%s%% gems", rgb(90, 200, 255), "dust", "glass"),
	charm("feather", "Swift Feather", "rollSpeed", 0.02, "+%s%% roll speed", rgb(150, 240, 255), "bits", "glass"),
	charm("scarab", "Golden Scarab", "special", 0.04, "+%s%% shiny and big pets", rgb(255, 170, 50), "dust", "bits"),
	charm("knuckle", "Giant Knuckle", "boss", 0.1, "+%s%% damage to giants", rgb(214, 160, 120), "teeth", "glass"),
	charm("echo", "Rift Echo", "raid", 0.06, "+%s%% damage in raids", rgb(190, 90, 255), "dust", "teeth"),
	charm("hook", "Old Hook", "pearls", 0.08, "+%s%% pearls from fish", rgb(120, 236, 214), "glass", "dust"),
	charm("comet", "Comet Chip", "meteor", 0.1, "+%s%% meteor rewards", rgb(255, 130, 60), "bits", "teeth"),
	charm("bell", "Keeper's Bell", "xp", 0.08, "+%s%% pet experience", rgb(255, 150, 200), "teeth", "bits"),
	charm("anklet", "Gale Anklet", "speed", 0.02, "+%s%% walking speed", rgb(130, 255, 190), "bits", "dust"),
} :: { Def }
Charms.ById = {} :: { [string]: Def }
for _, def in Charms.List do
	Charms.ById[def.id] = def
end

-- What the next level needs: { [material] = amount }
function Charms.cost(def: Def, level: number): { [string]: number }
	local n = level + 1
	return {
		[def.a] = math.floor(Charms.Material[def.a].main * n ^ 1.15 + 0.5),
		[def.b] = math.floor(Charms.Material[def.b].side * n ^ 1.15 + 0.5),
	}
end
function Charms.canForge(profile: any, def: Def): boolean
	local level = profile.charms[def.id] or 0
	if level >= Charms.MAX then
		return false
	end
	for id, amount in Charms.cost(def, level) do
		if (profile.mats[id] or 0) < amount then
			return false
		end
	end
	return true
end
function Charms.levels(profile: any): number
	local n = 0
	for id, level in profile.charms do
		n += if Charms.ById[id] then level else 0
	end
	return n
end
function Charms.slots(profile: any): number
	local n, levels = Charms.SLOTS, Charms.levels(profile)
	for _, goal in Charms.MORE do
		n += if levels >= goal then 1 else 0
	end
	return n
end
function Charms.effect(def: Def, level: number): string
	return string.format(def.text, tostring(math.floor(def.step * level * 100 + 0.5)))
end
-- What the worn charms add, by stat.
function Charms.totals(profile: any): { [string]: number }
	local totals = {}
	for _, def in Charms.List do
		totals[def.stat] = 0
	end
	for _, id in profile.worn do
		local def = Charms.ById[id]
		if def then
			totals[def.stat] += def.step * (profile.charms[id] or 0)
		end
	end
	return totals
end

return Charms
