--!strict
-- Trails and auras: only looks, they never change how strong a player is.
-- Each one comes from one place: gems, the Robux store (product) or a Star Pass volume (volume).
export type Style = { id: string, kind: string, name: string, colors: { Color3 }, gems: number?, product: string?, volume: number?, shape: string? }

local function colors(hexes: string): { Color3 }
	local list = {}
	for _, hex in string.split(hexes, " ") do
		table.insert(list, Color3.fromHex(hex))
	end
	return list
end
-- shape: how an aura moves. "rise" floats up, "fall" drifts down, "orbit" bursts outwards.
local List: { Style } = {
	{ id = "mint", kind = "trail", name = "Mint Breeze", colors = colors("b8ffd9 5fe0b0"), gems = 150 },
	{ id = "sunset", kind = "trail", name = "Sunset", colors = colors("ffd36b ff7a59 c94f9b"), gems = 400 },
	{ id = "ocean", kind = "trail", name = "Deep Ocean", colors = colors("9ff3ff 2f9bff 2743c9"), gems = 400 },
	{ id = "candy", kind = "trail", name = "Candy Stripe", colors = colors("ffffff ff6fb5 ffffff ff6fb5"), gems = 900 },
	{ id = "ember", kind = "trail", name = "Ember Path", colors = colors("fff1a8 ff9a2b e0301e"), gems = 1500 },
	{ id = "void", kind = "trail", name = "Void Walker", colors = colors("9b5cff 2a1458 000000"), gems = 3000 },
	{ id = "fireflies", kind = "aura", name = "Fireflies", colors = colors("eaff7a 9dff57"), gems = 600, shape = "rise" },
	{ id = "bubbles", kind = "aura", name = "Bubbles", colors = colors("dff8ff 8fdcff"), gems = 900, shape = "rise" },
	{ id = "snow", kind = "aura", name = "Snowfall", colors = colors("ffffff cfeaff"), gems = 1400, shape = "fall" },
	{ id = "petals", kind = "aura", name = "Petals", colors = colors("ffd0e2 ff8fb8"), gems = 2200, shape = "fall" },
	{ id = "inferno", kind = "aura", name = "Inferno", colors = colors("ffd23f ff5a1f"), gems = 4000, shape = "rise" },
	{ id = "rainbow", kind = "trail", name = "Rainbow Road", colors = colors("ff5f6d ffb52e fff06a 5fe07a 4aa8ff b06bff"), product = "style1" },
	{ id = "royal", kind = "aura", name = "Royal Glow", colors = colors("fff3b0 ffc22e"), product = "style2", shape = "orbit" },
	{ id = "lightning", kind = "aura", name = "Lightning", colors = colors("ffffff 6ff0ff"), product = "style3", shape = "orbit" },
	{ id = "comet", kind = "trail", name = "Comet Tail", colors = colors("ffffff 9ddcff 4a5fd0"), volume = 1 },
	{ id = "stardust", kind = "aura", name = "Stardust", colors = colors("fff0aa 9f8cff"), volume = 1, shape = "orbit" },
	{ id = "steam", kind = "aura", name = "Steam", colors = colors("ffffff d9c7b0"), volume = 2, shape = "rise" },
	{ id = "brass", kind = "trail", name = "Brassworks", colors = colors("ffe9a8 d08a3c 6b4423"), volume = 2 },
	{ id = "nebula", kind = "trail", name = "Nebula", colors = colors("ff7ae0 7a4dff 2ad4ff"), volume = 3 },
	{ id = "eclipse", kind = "aura", name = "Eclipse", colors = colors("ffb347 5b2bd9"), volume = 3, shape = "orbit" },
}
local ById: { [string]: Style } = {}
for _, style in List do
	ById[style.id] = style
end
return { List = List, ById = ById }
