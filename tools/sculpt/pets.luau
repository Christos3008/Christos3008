-- Writes the drawings of every pet and monster for the sculpting tool: `lune run tools/sculpt/pets <file>`
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Recipe = require("./recipe")
local load = require("../loader").shared()
local Pets, PetModel, MonsterModel = load("Pets"), load("PetModel"), load("MonsterModel")

local out = {}
local ids = {}
for id in Pets.Defs do
	table.insert(ids, id)
end
table.sort(ids)
for _, id in ids do
	table.insert(out, Recipe.model(`pet/{id}`, "pet", PetModel.draw(id, true)))
end
for zone = 1, MonsterModel.Count do
	for _, kind in { "Small", "Captain", "Brute", "Giant" } do
		table.insert(out, Recipe.model(`foe/{zone}/{kind}`, "pet", MonsterModel.build(zone, kind, true)))
	end
end
fs.writeFile(process.args[1], table.concat(out, "\n"))
print(#out, "drawings")
