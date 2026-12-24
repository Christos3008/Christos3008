-- Bodies, heads and accessories shared by the pets of worlds 2 and 3.
-- Every function takes `k`, the drawing kit from PetModel. Bodies return the head: { x, y, z, w, h, d }.
local v, rgb = Vector3.new, Color3.fromRGB
local METAL, WOOD = Enum.Material.Metal, Enum.Material.Wood
local R = {}

-- faces ----------------------------------------------------------------------------------
-- snout: "cat", "dog", "pig", "croc", "beak", "bill", "none". ears: "cat", "round", "long", "flop", "leaf", "none"
function R.head(k, x, y, z, w, o)
	o = o or {}
	local h, d = w * (o.oval or 0.86), w * (o.deep or 0.84)
	local skin, pale = o.skin or k.a, o.pale or k.b
	k.o(x, y, z, w, h, d, skin)
	local snout = o.snout or "cat"
	local face = o.face or {}
	if snout ~= "cat" and snout ~= "none" and face.mouth == nil then
		face.mouth = "none"
	end
	k.face(x, y, z, w, h, d, face)
	local front = z - d / 2
	if snout == "cat" then
		k.o(x, y - h * 0.14, front + 0.06, w * 0.28, h * 0.2, 0.3, pale)
		k.o(x, y - h * 0.08, front - 0.09, w * 0.1, h * 0.08, 0.12, o.nose or k.pink)
	elseif snout == "dog" then
		k.o(x, y - h * 0.16, front - 0.05, w * 0.46, h * 0.36, w * 0.5, pale)
		k.o(x, y - h * 0.05, front - w * 0.27, w * 0.18, h * 0.13, 0.18, o.nose or k.black)
	elseif snout == "pig" then
		k.o(x, y - h * 0.1, front - 0.06, w * 0.38, h * 0.3, 0.42, pale)
		k.o(x - w * 0.08, y - h * 0.1, front - 0.25, w * 0.07, h * 0.12, 0.08, k.dark(pale, 0.4))
		k.o(x + w * 0.08, y - h * 0.1, front - 0.25, w * 0.07, h * 0.12, 0.08, k.dark(pale, 0.4))
	elseif snout == "croc" then
		k.o(x, y - h * 0.14, front - w * 0.24, w * 0.66, h * 0.34, w * 0.95, skin)
		k.o(x, y - h * 0.3, front - w * 0.2, w * 0.58, h * 0.22, w * 0.85, pale)
		for i = -1, 1, 2 do
			k.o(x + i * w * 0.14, y + h * 0.04, front - w * 0.62, 0.16, 0.14, 0.16, k.dark(skin))
			for t = 0, 2 do
				k.o(x + i * w * (0.27 - t * 0.03), y - h * 0.27, front - w * (0.14 + t * 0.2), 0.11, 0.24, 0.11, k.white)
			end
		end
	elseif snout == "beak" then
		k.o(x, y - h * 0.1, front - 0.14, w * 0.24, h * 0.24, w * 0.44, o.nose or k.c)
		k.o(x, y - h * 0.2, front - 0.28, w * 0.13, h * 0.2, w * 0.16, k.dark(o.nose or k.c, 0.15))
	elseif snout == "bill" then
		k.o(x, y - h * 0.12, front - 0.16, w * 0.5, h * 0.17, w * 0.5, o.nose or k.c)
		k.o(x, y - h * 0.22, front - 0.08, w * 0.4, h * 0.12, w * 0.36, k.dark(o.nose or k.c, 0.2))
	end
	local ears = o.ears or "none"
	local top = y + h * 0.42
	local coat, inner = o.ear or skin, o.inner or k.pink
	if ears == "cat" then
		k.ears(w * 0.31, top + w * 0.12, z + 0.05, w * 0.52, coat, inner)
	else
		for i = -1, 1, 2 do
			if ears == "round" then
				k.o(x + i * w * 0.4, top, z + 0.05, w * 0.36, w * 0.36, 0.22, coat)
				k.o(x + i * w * 0.4, top, z - 0.05, w * 0.22, w * 0.22, 0.14, inner)
			elseif ears == "long" then
				k.o(x + i * w * 0.2, top + w * 0.38, z + 0.05, w * 0.24, w * 0.95, 0.24, coat, 0, 0, -i * 9)
				k.o(x + i * w * 0.2, top + w * 0.36, z - 0.06, w * 0.13, w * 0.7, 0.16, inner, 0, 0, -i * 9)
			elseif ears == "flop" then
				k.o(x + i * w * 0.52, y + h * 0.05, z + 0.02, w * 0.2, w * 0.62, w * 0.34, coat, 0, 0, i * 12)
			elseif ears == "leaf" then
				k.o(x + i * w * 0.6, y + h * 0.2, z + 0.1, w * 0.46, w * 0.2, 0.16, coat, 0, 0, i * 18)
				k.o(x + i * w * 0.6, y + h * 0.2, z + 0.02, w * 0.3, w * 0.11, 0.12, inner, 0, 0, i * 18)
			end
		end
	end
	return { x = x, y = y, z = z, w = w, h = h, d = d, top = y + h / 2, front = front }
end

-- bodies ----------------------------------------------------------------------------------
-- four legs. o: girth, len, leg, legw, neck, reach, head (width), legs, hoof, tail, plus everything head takes
function R.beast(k, o)
	o = o or {}
	local g, len, leg = o.girth or 1.3, o.len or 1.8, o.leg or 0.5
	local coat, pale = o.skin or k.a, o.pale or k.b
	local y = -1 + leg + g * 0.42
	k.o(0, y, 0.5, g, g * 0.94, len, coat)
	k.o(0, y - g * 0.12, 0.34, g * 0.82, g * 0.8, len * 0.86, pale)
	k.legs(g * 0.3, 0.5 - len * 0.3, 0.5 + len * 0.3, leg + 0.25, o.legw or g * 0.33, o.legs or k.dark(coat, 0.12), o.hoof)
	local w = o.head or 1.7
	local neck = o.neck or 0.75
	local hy, hz = y + neck + g * 0.2, 0.5 - len / 2 - (o.reach or 0.05)
	if neck > 1.1 then
		k.chain(5, v(0, y + g * 0.2, 0.5 - len * 0.32), v(0, y + neck * 0.6, hz + 0.35), v(0, hy - w * 0.2, hz + 0.1), g * 0.62, w * 0.5, coat)
	end
	R.tail(k, o.tail or "long", 0, y + g * 0.15, 0.5 + len * 0.46, g, coat, o.tip or k.c)
	local head = R.head(k, 0, hy, hz, w, o)
	head.body = { y = y, g = g, len = len, back = y + g * 0.47 }
	return head
end
-- two legs and arms. o: girth, tall, leg, arms ("down", "up", "out", "hold"), hand, suit (colour of the body)
function R.biped(k, o)
	o = o or {}
	local g, tall, leg = o.girth or 1.2, o.tall or 1.3, o.leg or 0.5
	local coat, suit = o.skin or k.a, o.suit or o.skin or k.a
	local y = -1 + leg + tall * 0.42
	k.o(0, y, 0.15, g, tall, g * 0.82, suit)
	if o.belly ~= false then
		k.o(0, y - tall * 0.06, 0.02, g * 0.76, tall * 0.78, g * 0.72, o.belly or k.b)
	end
	local lw = o.legw or g * 0.34
	k.oo(g * 0.25, -1 + leg / 2 + 0.1, 0.15, lw, leg + 0.35, lw, o.legs or suit)
	k.oo(g * 0.26, -0.87, 0, lw * 1.2, 0.28, lw * 1.7, o.feet or k.dark(coat, 0.25))
	local sy, aw = y + tall * 0.24, o.armw or 0.36
	local hand = o.hand or coat
	local arms = o.arms or "down"
	local spots = {
		down = { v(g * 0.85, sy - 0.2, 0), v(g * 0.78, sy - 0.75, -0.2) },
		up = { v(g * 0.95, sy + 0.1, 0), v(g * 0.95, sy + 0.75, -0.2) },
		out = { v(g * 0.8, sy, 0), v(g * 1.15, sy - 0.05, -0.25) },
		hold = { v(g * 0.9, sy - 0.3, 0), v(g * 0.72, sy - 0.25, -0.7) },
	}
	local bend, stop = spots[arms][1], spots[arms][2]
	k.chains(4, v(g * 0.42, sy, 0.12), bend, stop, aw, aw * 0.9, suit)
	k.oo(stop.X, stop.Y, stop.Z, aw * 1.25, aw * 1.25, aw * 1.25, hand)
	local w = o.head or 1.6
	local head = R.head(k, 0, y + tall * 0.5 + w * 0.34 + (o.neck or 0), o.headz or -0.02, w, o)
	if o.tail then
		R.tail(k, o.tail, 0, y - tall * 0.25, 0.15 + g * 0.35, g, coat, o.tip or k.c)
	end
	head.hand = stop
	head.body = { y = y, g = g, tall = tall, sy = sy }
	return head
end
-- o: size, wing (list of colours), spread ("fold", "open"), legs (colour), neck, tail (count of tail feathers)
function R.bird(k, o)
	o = o or {}
	local s = o.size or 1.6
	local coat, pale = o.skin or k.a, o.pale or k.b
	local lift = o.lift or 0.4
	local y = -1 + lift + s * 0.46
	k.o(0, y, 0.3, s, s * 0.96, s * 1.15, coat, -12)
	k.o(0, y - s * 0.05, 0.1, s * 0.8, s * 0.78, s * 0.98, pale, -12)
	k.oo(s * 0.2, -0.95 + lift / 2 + 0.05, 0.2, 0.14, lift + 0.35, 0.14, o.legs or k.c)
	k.oo(s * 0.2, -0.93, 0.05, 0.34, 0.14, 0.5, o.legs or k.c)
	local wing = o.wing or { coat, k.d }
	if o.spread == "open" then
		k.wings(s * 0.36, y + s * 0.2, 0.35, o.feathers or 5, o.span or s * 1.25, s * 0.26, 28, 118, wing, { sweep = 20, taper = 0.6 })
	else
		k.oo(s * 0.5, y, 0.4, s * 0.2, s * 0.7, s * 0.95, wing[1], -20, 0, 8)
		k.oo(s * 0.56, y - s * 0.16, 0.6, s * 0.12, s * 0.4, s * 0.72, wing[2] or wing[1], -20, 0, 8)
	end
	k.fan(0, y - s * 0.05, 0.3 + s * 0.5, o.tail or 3, o.tailLong or s * 0.7, s * 0.24, -28, 28, o.tailColor or wing, { sweep = 0 })
	local w = o.head or s * 0.86
	local neck = o.neck or 0
	local hy, hz = y + s * 0.55 + neck, 0.3 - s * 0.42
	if neck > 0.4 then
		k.chain(5, v(0, y + s * 0.25, 0), v(0, y + s * 0.4 + neck * 0.5, o.bend or 0.45), v(0, hy - w * 0.2, hz + 0.05), s * 0.42, w * 0.55, coat)
	end
	o.snout = o.snout or "beak"
	local head = R.head(k, 0, hy, hz, w, o)
	head.body = { y = y, s = s }
	return head
end
-- a swimmer hovering above the ground. o: size, len, fins (colours), fluke
function R.fish(k, o)
	o = o or {}
	local s, len = o.size or 1.8, o.len or 2.6
	local coat, pale = o.skin or k.a, o.pale or k.b
	local y = o.y or 0.6
	k.o(0, y, 0.2, s, s * (o.tall or 0.92), len, coat)
	k.o(0, y - s * 0.12, 0.08, s * 0.86, s * (o.tall or 0.92) * 0.8, len * 0.92, pale)
	k.face(0, y, 0.2, s, s * (o.tall or 0.92), len, o.face)
	local fins = o.fins or { k.c, k.d }
	k.chain(3, v(0, y, len * 0.45), v(0, y, len * 0.6), v(0, y + 0.1, len * 0.72), s * 0.5, s * 0.22, coat)
	if o.fluke == "flat" then
		k.oo(s * 0.32, y + 0.12, len * 0.82, s * 0.62, 0.16, s * 0.42, fins[1], 0, -28, 0)
	else
		k.fan(0, y + 0.1, len * 0.7, 5, s * 0.75, s * 0.24, 35, 145, fins, { sweep = 90 })
	end
	k.oo(s * 0.52, y - s * 0.12, 0.1, s * 0.55, 0.14, s * 0.36, fins[1], 0, 20, -24)
	return { y = y, s = s, len = len, top = y + s * 0.44, front = 0.2 - len / 2 }
end
-- a coiled snake that rears up. o: w (thickness), high, stripes (colours), head
function R.serpent(k, o)
	o = o or {}
	local w, high = o.w or 0.75, o.high or 1.9
	local tone = o.stripes or { k.a, k.dark(k.a, 0.12) }
	k.ring(0, -0.68, 0.55, 0.95, 11, "flat", function(x, y, z, a, i)
		k.o(x, y, z, w * 0.85, w * 0.85, 0.85, tone[i % #tone + 1], 0, a)
	end)
	k.chain(9, v(0.4, -0.4, 1.1), v(0, high * 0.5, 1.5), v(0, high - 0.2, 0), w * 1.05, w * 0.92, tone)
	k.chain(5, v(0, 0.2, 0.75), v(0, high * 0.55, 0.85), v(0, high - 0.35, -0.12), w * 0.6, w * 0.65, k.b)
	k.chain(4, v(0.9, -0.6, 0.9), v(1.6, -0.8, 0.7), v(1.75, -0.2, 0.5), w * 0.5, w * 0.18, tone)
	return R.head(k, 0, high + 0.15, -0.35, o.head or 1.3, o)
end
-- a sitting dragon. o: g, neck, horns, wings ("bat", "feather", "none"), spikes (colour)
function R.dragon(k, o)
	o = o or {}
	local g = o.girth or 1.4
	local coat = o.skin or k.a
	k.o(0, 0.1, 0.5, g, g * 1.1, g * 1.15, coat, -18)
	k.o(0, 0.05, 0.28, g * 0.8, g * 0.95, g * 0.95, o.pale or k.b, -18)
	k.oo(g * 0.42, -0.4, 0.75, g * 0.42, g * 0.62, g * 0.7, coat)
	k.oo(g * 0.44, -0.86, 0.4, g * 0.34, 0.28, g * 0.6, k.dark(coat, 0.15))
	k.chains(3, v(g * 0.34, 0.35, 0), v(g * 0.5, -0.1, -0.2), v(g * 0.36, -0.75, -0.3), 0.38, 0.32, coat)
	local hy = 1.3 + (o.neck or 0.4)
	k.chain(5, v(0, 0.55, 0.2), v(0, hy * 0.7, 0.35), v(0, hy - 0.2, -0.15), g * 0.62, g * 0.45, coat)
	k.chain(8, v(0, -0.45, 1), v(0.3, -0.9, 2.4), v(1.7, -0.7, 2.1), g * 0.5, 0.18, { coat, k.dark(coat, 0.1) })
	if (o.wings or "bat") == "bat" then
		k.batwings(0.42, 0.8, 0.6, o.span or 1.8, o.bone or k.c, o.skin2 or k.d, 22)
	elseif o.wings == "feather" then
		k.wings(0.4, 0.75, 0.6, 7, o.span or 2.3, 0.42, 22, 122, o.feather or { k.c, k.d }, { sweep = 24, taper = 0.55 })
	end
	for i = 0, 3 do
		k.o(0, hy - 0.05 - i * 0.42, 0.32 + i * 0.3, 0.16, 0.5 - i * 0.04, 0.4, o.spikes or k.d, 30)
	end
	o.snout = o.snout or "dog"
	return R.head(k, 0, hy + 0.15, -0.35, o.head or 1.3, o)
end
-- a stack of blocks. o: material, glow (colour of the joints), stone (second colour)
function R.golem(k, o)
	o = o or {}
	local m, a, b, glow = o.material or Enum.Material.Slate, o.skin or k.a, o.stone or k.c, o.glow or k.d
	k.box(0, 0.75, 0.1, 1.7, 1.4, 1.15, a, 0, 0, 0, m)
	k.box(0, 0.75, -0.32, 0.8, 0.8, 0.5, glow, 0, 0, 45, k.neon)
	k.boxes(0.48, 1.02, -0.36, 0.6, 0.7, 0.5, b, 0, 0, 10, m)
	k.box(0, 0.1, 0.1, 1.2, 0.35, 0.9, glow, 0, 0, 0, k.neon)
	k.boxes(1.3, 1.25, 0.1, 0.85, 0.85, 0.9, b, 0, 12, 10, m)
	k.boxes(1.42, 0.55, 0, 0.36, 0.7, 0.36, glow, 0, 0, 0, k.neon)
	k.boxes(1.48, -0.1, -0.12, 0.85, 0.9, 0.9, a, 0, 8, 0, m)
	k.boxes(0.48, -0.55, 0.05, 0.7, 0.85, 0.85, b, 0, 0, 0, m)
	local w = o.head or 1.15
	k.box(0, 1.45 + w * 0.42, -0.1, w, w * 0.86, w * 0.88, a, 0, 0, 0, m)
	k.boxes(w * 0.24, 1.5 + w * 0.42, -0.1 - w * 0.45, w * 0.26, w * 0.2, 0.1, o.eye or glow, 0, 0, o.angry and -12 or 0, k.neon)
	k.box(0, 1.28 + w * 0.42, -0.1 - w * 0.45, w * 0.5, w * 0.08, 0.1, o.eye or glow, 0, 0, 0, k.neon)
	return { x = 0, y = 1.45 + w * 0.42, z = -0.1, w = w, h = w * 0.86, d = w * 0.88, top = 1.45 + w * 0.85, front = -0.1 - w * 0.44 }
end
-- a floating robe or spirit with no legs. o: w (width), hem (count of tatters), arms
function R.spirit(k, o)
	o = o or {}
	local w, coat = o.w or 1.5, o.skin or k.a
	k.o(0, 0.7, 0.2, w, 1.7, w * 0.8, coat)
	k.ring(0, 0.05, 0.2, w * 0.34, o.hem or 7, "flat", function(x, y, z, _, i)
		k.chain(
			3,
			v(x, y + 0.2, z),
			v(x * 1.35, y - 0.4, (z - 0.2) * 1.3 + 0.2),
			v(x * 1.25, y - 0.7 - i % 2 * 0.35, (z - 0.2) * 1.2 + 0.4),
			w * 0.36,
			0.14,
			if i % 2 == 0 then coat else k.dark(coat, 0.15)
		)
	end)
	if o.arms ~= false then
		k.chains(4, v(w * 0.36, 1.1, 0.1), v(w * 0.85, 0.9, -0.1), v(w * 0.82, 0.75, -0.65), 0.42, 0.36, o.sleeve or coat)
		k.oo(w * 0.82, 0.72, -0.82, 0.34, 0.34, 0.34, o.hand or k.b)
	end
	return R.head(k, 0, 1.95 + (o.neck or 0), -0.08, o.head or 1.4, o)
end

-- parts ------------------------------------------------------------------------------------
function R.tail(k, kind, x, y, z, g, coat, tip)
	if kind == "stub" then
		k.o(x, y, z + 0.05, g * 0.3, g * 0.3, g * 0.3, tip)
	elseif kind == "long" then
		k.chain(6, v(x, y - 0.1, z), v(x, y + 0.1, z + 0.8), v(x + 0.2, y + 0.95, z + 0.6), g * 0.22, g * 0.18, { coat, coat, coat, coat, coat, tip })
	elseif kind == "bushy" then
		k.chain(4, v(x, y - 0.1, z), v(x, y, z + 0.9), v(x, y + 1.1, z + 0.75), g * 0.38, g * 0.6, coat)
		k.o(x, y + 1.35, z + 0.65, g * 0.44, g * 0.5, g * 0.44, tip)
	elseif kind == "curl" then
		k.chain(7, v(x, y + 0.1, z), v(x, y + 0.9, z + 0.8), v(x, y + 0.55, z - 0.05), g * 0.34, g * 0.26, coat)
	elseif kind == "thick" then
		k.chain(7, v(x, y - 0.15, z - 0.2), v(x, y - 0.7, z + 1.1), v(x + 0.7, y - 0.2, z + 1.5), g * 0.62, g * 0.16, { coat, k.dark(coat, 0.1) })
	elseif kind == "tuft" then
		k.chain(6, v(x, y - 0.1, z), v(x, y + 0.2, z + 0.9), v(x + 0.3, y + 0.7, z + 0.9), g * 0.14, g * 0.12, coat)
		k.o(x + 0.32, y + 0.85, z + 0.88, g * 0.32, g * 0.42, g * 0.32, tip)
	end
end
-- a rod between two points
function R.rod(k, a, b, w, color, material)
	local mid, d = (a + b) / 2, b - a
	local pitch, yaw = math.deg(math.asin(math.clamp(d.Unit.Y, -1, 1))), math.deg(math.atan2(-d.X, -d.Z))
	local cf = CFrame.Angles(0, math.rad(yaw), 0) * CFrame.Angles(math.rad(pitch), 0, 0)
	local rx, ry, rz = cf:ToEulerAnglesXYZ()
	k.box(mid.X, mid.Y, mid.Z, w, w, d.Magnitude, color, math.deg(rx), math.deg(ry), math.deg(rz), material)
end
function R.sword(k, x, y, z, size, blade, hilt)
	local s = size or 1
	k.box(x, y + 1.05 * s, z, 0.24 * s, 1.7 * s, 0.1 * s, blade or rgb(226, 234, 246), 0, 0, 0, METAL)
	k.box(x, y + 1.9 * s, z, 0.17 * s, 0.17 * s, 0.1 * s, blade or rgb(226, 234, 246), 0, 0, 45, METAL)
	k.box(x, y + 0.22 * s, z, 0.62 * s, 0.14 * s, 0.2 * s, hilt or k.gold, 0, 0, 0, METAL)
	k.box(x, y - 0.05 * s, z, 0.14 * s, 0.5 * s, 0.14 * s, k.dark(hilt or k.gold, 0.4))
end
function R.axe(k, x, y, z, size, blade)
	local s = size or 1
	k.box(x, y + 0.5 * s, z, 0.14 * s, 2.3 * s, 0.14 * s, rgb(120, 84, 56), 0, 0, 0, WOOD)
	k.o(x + 0.34 * s, y + 1.35 * s, z, 0.55 * s, 0.95 * s, 0.13 * s, blade or rgb(214, 222, 236), 0, 0, 0, METAL)
	k.o(x - 0.34 * s, y + 1.35 * s, z, 0.55 * s, 0.95 * s, 0.13 * s, blade or rgb(214, 222, 236), 0, 0, 0, METAL)
end
function R.staff(k, x, y, z, height, wood, gem)
	k.box(x, y + height * 0.3, z, 0.13, height, 0.13, wood or rgb(120, 84, 56), 0, 0, 0, WOOD)
	k.o(x, y + height * 0.86, z, 0.46, 0.46, 0.46, gem or k.d, 0, 0, 0, k.neon)
	k.hoop(x, y + height * 0.86, z, 0.36, 0.09, "front", k.gold, METAL, nil, 9)
end
function R.shield(k, x, y, z, size, face, rim)
	local s = size or 1
	k.o(x, y, z, 1.15 * s, 1.15 * s, 0.22, face or k.c)
	k.hoop(x, y, z - 0.02, 0.55 * s, 0.14 * s, "front", rim or k.gold, METAL, nil, 12)
	k.o(x, y, z - 0.1, 0.34 * s, 0.34 * s, 0.24, rim or k.gold, 0, 0, 0, METAL)
end
-- hats sit on the head table a body returns
function R.brim(k, head, color, wide, y) -- a flat round brim
	k.o(head.x, y or head.top - head.h * 0.1, head.z, head.w * (wide or 1.3), 0.16, head.d * (wide or 1.3) * 1.05, color)
end
function R.tophat(k, head, color, band, size)
	local w = head.w * 0.62 * (size or 1)
	R.brim(k, head, color, 1.05 * (size or 1))
	k.box(head.x, head.top + w * 0.36, head.z, w, w * 0.95, w, color)
	k.box(head.x, head.top + w * 0.02, head.z, w * 1.06, w * 0.24, w * 1.06, band)
end
function R.wizardhat(k, head, color, trim)
	local w = head.w
	R.brim(k, head, color, 1.35)
	for i = 0, 4 do
		local s = w * (0.78 - i * 0.15)
		k.o(head.x + i * i * 0.025, head.top + w * (0.08 + i * 0.2), head.z + i * 0.03, s, w * 0.36, s, color, 0, 0, -i * 5)
	end
	k.o(head.x, head.top + 0.02, head.z, w * 0.84, 0.18, w * 0.84, trim)
	k.o(head.x + 0.42, head.top + w * 0.98, head.z + 0.12, 0.3, 0.3, 0.3, trim, 0, 0, 0, k.neon)
end
function R.helmet(k, head, color, trim, visor)
	k.o(head.x, head.y + head.h * 0.16, head.z + 0.05, head.w * 1.1, head.h * 0.92, head.d * 1.06, color, 0, 0, 0, METAL)
	k.o(head.x, head.y + head.h * 0.12, head.z - 0.02, head.w * 1.13, head.h * 0.14, head.d * 1.12, trim, 0, 0, 0, METAL)
	if visor then
		k.box(head.x, head.y + head.h * 0.02, head.front - 0.12, head.w * 0.72, head.h * 0.13, 0.2, visor, 0, 0, 0, k.neon)
	end
end
function R.plume(k, head, colors, size)
	local s = size or 1
	k.fan(0, head.top - 0.05, head.z - 0.1, 5, 0.75 * s, 0.24 * s, -8, 8, colors, { sweep = 90 })
	k.chain(5, v(0, head.top, head.z - 0.2), v(0, head.top + 0.9 * s, head.z + 0.2), v(0, head.top + 0.2, head.z + 1.1 * s), 0.3 * s, 0.4 * s, colors)
end
function R.halo(k, head, color, lift, size)
	k.hoop(head.x, head.top + (lift or 0.45), head.z, head.w * 0.34 * (size or 1), 0.13, "flat", color or k.gold, k.neon, CFrame.Angles(0.18, 0, 0), 14)
end
-- curved: "ram", "bull", "goat", "devil"
function R.horns(k, head, kind, color, size)
	local s, x, y, z = (size or 1) * head.w / 1.6, head.w * 0.34, head.top - head.h * 0.12, head.z
	if kind == "ram" then
		k.chains(8, v(x, y, z), v(x + 1.05 * s, y + 0.45 * s, z + 0.55), v(x + 0.6 * s, y - 0.75 * s, z - 0.2), 0.42 * s, 0.16 * s, color)
	elseif kind == "bull" then
		k.chains(5, v(x, y, z), v(x + 0.85 * s, y, z - 0.1), v(x + 0.75 * s, y + 0.85 * s, z - 0.25), 0.34 * s, 0.13 * s, color)
	elseif kind == "goat" then
		k.chains(5, v(x * 0.7, y, z), v(x * 0.9, y + 0.9 * s, z), v(x * 1.4, y + 1.05 * s, z + 0.75), 0.28 * s, 0.12 * s, color)
	else
		k.chains(4, v(x, y, z), v(x + 0.4 * s, y + 0.35 * s, z), v(x + 0.15 * s, y + 0.85 * s, z - 0.1), 0.32 * s, 0.1 * s, color)
	end
end
function R.antlers(k, head, color, tips, size)
	local s, x, y, z = size or 1, head.w * 0.24, head.top - 0.08, head.z + 0.1
	k.chains(5, v(x, y, z), v(x + 0.8 * s, y + 0.3 * s, z), v(x + 0.7 * s, y + 1.4 * s, z + 0.1), 0.18 * s, 0.12 * s, color)
	k.chains(3, v(x + 0.5 * s, y + 0.45 * s, z), v(x + 1.1 * s, y + 0.55 * s, z), v(x + 1.3 * s, y + 1 * s, z), 0.14 * s, 0.1 * s, color)
	k.oo(x + 0.7 * s, y + 1.5 * s, z + 0.1, 0.26 * s, 0.26 * s, 0.26 * s, tips, 0, 0, 0, k.neon)
	k.oo(x + 1.3 * s, y + 1.1 * s, z, 0.22 * s, 0.22 * s, 0.22 * s, tips, 0, 0, 0, k.neon)
end
function R.mane(k, head, colors, size, count)
	local n = count or 13
	k.ring(head.x, head.y, head.z + head.d * 0.22, head.w * 0.52 * (size or 1), n, "front", function(x, y, z, a, i)
		k.o(x, y, z, 0.62 * (size or 1), 0.44, 0.42, colors[i % #colors + 1], 0, 0, a)
	end)
end
function R.beard(k, head, color, long)
	local n = long or 3
	for i = 0, n - 1 do
		local w = head.w * (0.62 - i * 0.13 * 3 / n)
		k.o(head.x, head.y - head.h * 0.34 - i * 0.3, head.front + 0.06 + i * 0.04, w, 0.52, 0.36, if i % 2 == 0 then color else k.dark(color, 0.05))
	end
	k.oo(head.w * 0.17, head.y - head.h * 0.17, head.front - 0.08, head.w * 0.34, 0.2, 0.2, color, 0, 0, -14)
end
function R.eyepatch(k, head, color)
	k.o(head.x + head.w * 0.24, head.y + head.h * 0.05, head.front + 0.03, head.w * 0.34, head.h * 0.36, 0.26, color)
	k.o(head.x, head.y + head.h * 0.2, head.z, head.w * 1.03, 0.1, head.d * 1.03, color, 0, 0, 14)
end
function R.goggles(k, head, lens, rim, up)
	local y = head.y + head.h * (up or 0.05)
	k.oo(head.w * 0.23, y, head.front + 0.02, head.w * 0.4, head.w * 0.4, 0.2, rim, 0, -14, 0, METAL)
	k.oo(head.w * 0.235, y, head.front - 0.08, head.w * 0.29, head.w * 0.29, 0.14, lens, 0, -14, 0, k.neon)
	k.o(head.x, y, head.z, head.w * 1.03, 0.14, head.d * 1.02, rim)
end
function R.scarf(k, head, color, tailEnd)
	k.o(head.x, head.y - head.h * 0.46, head.z + 0.1, head.w * 0.84, 0.36, head.d * 0.9, color)
	if tailEnd ~= false then
		k.o(head.x + 0.32, head.y - head.h * 0.46 - 0.4, head.front + 0.12, 0.3, 0.8, 0.16, color, 0, 0, 10)
	end
end
function R.cape(k, y, w, long, color, lining)
	for i = -2, 2 do
		k.o(i * w * 0.2, y - long / 2, 0.75 + (2 - math.abs(i)) * 0.06, w * 0.3, long, 0.2, if i % 2 == 0 then color else lining or color, 10, 0, i * 5)
	end
	k.o(0, y + 0.02, 0.4, w * 0.9, 0.3, 0.8, color)
end
function R.flame(k, x, y, z, size, colors)
	for i, tone in colors do
		local s = size * (1 - (i - 1) * 0.27)
		k.o(x, y + size * 0.05 * i, z - i * 0.03, 0.62 * s, 1.1 * s, 0.6 * s, tone, 0, 0, 0, k.neon)
		k.o(x + 0.1 * s, y + s * 0.55, z - i * 0.03, 0.3 * s, 0.6 * s, 0.3 * s, tone, 0, 0, -12, k.neon)
	end
end
function R.star(k, x, y, z, size, color)
	for i = 0, 4 do
		local t = math.rad(i * 72)
		k.o(x + math.sin(t) * 0.3 * size, y + math.cos(t) * 0.3 * size, z, 0.3 * size, 0.72 * size, 0.2 * size, color, 0, 0, -i * 72, k.neon)
	end
end
-- a toothed wheel facing the viewer (plane "front") or lying down ("flat")
function R.gear(k, x, y, z, radius, color, hub, plane)
	local thick = radius * 0.34
	k.hoop(x, y, z, radius * 0.72, thick, plane or "front", color, METAL, nil, 10)
	k.ring(x, y, z, radius, 8, plane or "front", function(px, py, pz, a)
		if plane == "flat" then
			k.box(px, py, pz, radius * 0.34, thick * 0.6, radius * 0.3, color, 0, a, 0, METAL)
		else
			k.box(px, py, pz, radius * 0.34, radius * 0.3, thick * 0.8, color, 0, 0, a, METAL)
		end
	end)
	if hub then
		k.o(x, y, z, radius * 0.7, if plane == "flat" then 0.16 else radius * 0.7, if plane == "flat" then radius * 0.7 else 0.24, hub, 0, 0, 0, METAL)
	end
end
function R.note(k, x, y, z, size, color)
	k.o(x, y, z, 0.42 * size, 0.32 * size, 0.2 * size, color, 0, 0, 20, k.neon)
	k.box(x + 0.17 * size, y + 0.45 * size, z, 0.09 * size, 0.9 * size, 0.09 * size, color, 0, 0, 0, k.neon)
	k.o(x + 0.32 * size, y + 0.78 * size, z, 0.36 * size, 0.16 * size, 0.1 * size, color, 0, 0, -35, k.neon)
end
-- small things circling a pet
function R.orbit(k, y, radius, count, size, colors, tilt)
	k.ring(0, y, 0.2, radius, count, "flat", function(x, py, z, a, i)
		local s = size * (0.75 + i % 3 * 0.2)
		k.o(x, py + (tilt or 0) * x / radius, z, s, s, s, colors[i % #colors + 1], 0, a, 0, k.neon)
	end)
end
function R.shell(k, y, z, w, h, d, color, plate) -- a domed shell with plates
	k.o(0, y, z, w, h, d, color)
	k.o(0, y - h * 0.1, z, w * 1.08, h * 0.24, d * 1.08, plate)
	k.o(0, y + h * 0.4, z, w * 0.36, h * 0.24, d * 0.36, plate)
	for i = 0, 5 do
		local t = i / 6 * math.pi * 2
		k.o(math.cos(t) * w * 0.33, y + h * 0.27, z + math.sin(t) * d * 0.33, w * 0.26, h * 0.26, d * 0.26, plate)
	end
end
return R
