--!native
-- The painted pictures of the interface: icons, buttons, frames and cards. They are drawn by tools/art, travel inside the
-- place as text and are put together here while the loading screen is up. When Roblox doesn't allow pictures made by
-- scripts (Experience Settings > Security > Allow Mesh / Image APIs), Kit draws a plainer interface without them.
local AssetService = game:GetService("AssetService")
local EncodingService = game:GetService("EncodingService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Art = { works = false }
local index = {} -- [name] = { sheet, x, y, width, height, inner left, top, right, bottom }
local sheets = {} -- [number] = Content
local SMALL = 44 -- icons shown smaller than this use a picture drawn for it
local SLICE = 0.012 -- seconds of work between two frames

local function text(value)
	local whole = value.Value
	for i = 1, #value:GetChildren() do
		whole ..= value:WaitForChild(tostring(i)).Value
	end
	return whole
end

-- Sheet: width, height, count; per picture x, y, width, height, number of colours, the colours, one byte per dot.
local function draw(value)
	local data = EncodingService:DecompressBuffer(EncodingService:Base64Decode(buffer.fromstring(text(value))), Enum.CompressionAlgorithm.Zstd)
	local image = AssetService:CreateEditableImage({ Size = Vector2.new(buffer.readu16(data, 0), buffer.readu16(data, 2)) })
	if not image then
		error("no memory left for pictures")
	end
	local at = 6
	local pause = os.clock() + SLICE
	for _ = 1, buffer.readu16(data, 4) do
		local x, y, w, h, count = buffer.readu16(data, at), buffer.readu16(data, at + 2), buffer.readu16(data, at + 4), buffer.readu16(data, at + 6), buffer.readu16(data, at + 8)
		at += 10
		local palette = table.create(256, 0)
		for i = 1, count do
			palette[i] = buffer.readu32(data, at + (i - 1) * 4)
		end
		at += count * 4
		local dots = buffer.create(w * h * 4)
		for i = 0, w * h - 1 do
			buffer.writeu32(dots, i * 4, palette[buffer.readu8(data, at + i) + 1])
		end
		at += w * h
		image:WritePixelsBuffer(Vector2.new(x, y), Vector2.new(w, h), dots)
		if os.clock() > pause then
			task.wait()
			pause = os.clock() + SLICE
		end
	end
	-- pictures that won't change any more can leave the small memory for changing ones
	local ok, result, frozen = pcall(function()
		return AssetService:CreateDataModelContentAsync(Content.fromObject(image))
	end)
	if ok and result == Enum.CreateContentResult.Success and frozen then
		image:Destroy()
		return frozen
	end
	return Content.fromObject(image)
end

-- Waits until every picture is there or it is clear that there won't be any. Called once, before the interface is built.
function Art.load()
	local ok, problem = pcall(function()
		local folder = ReplicatedStorage:WaitForChild("Art", 10)
		local list = HttpService:JSONDecode(folder:WaitForChild("index", 10).Value)
		index = list.pictures
		for i = 1, list.sheets do
			sheets[i] = draw(folder:WaitForChild(tostring(i), 10))
		end
	end)
	if not ok then
		table.clear(sheets) -- all or nothing
	end
	Art.works = ok
	Art.problem = problem
	return ok
end

function Art.has(name)
	return Art.works and index[name] ~= nil
end

-- Points an ImageLabel at a picture. scale: how large the unstretched rim of a piece is drawn (pieces are painted at double size).
function Art.show(label, name, scale)
	local e = index[name]
	label.ImageContent = sheets[e[1]]
	label.ImageRectOffset = Vector2.new(e[2], e[3])
	label.ImageRectSize = Vector2.new(e[4], e[5])
	if e[6] then
		label.ScaleType = Enum.ScaleType.Slice
		label.SliceCenter = Rect.new(e[6], e[7], e[8], e[9])
		label.SliceScale = scale or 0.5
	end
end

-- props are those of an ImageLabel; scale as above
function Art.picture(parent, name, props, scale)
	local label = Instance.new("ImageLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	Art.show(label, name, scale)
	for key, value in props do
		label[key] = value
	end
	label.Parent = parent
	return label
end

-- The name of an icon's picture for the size it is shown at, or nil.
function Art.icon(name, side)
	local small = `i/{name}@small`
	if side <= SMALL and Art.has(small) then
		return small
	end
	name = "i/" .. name
	return if Art.has(name) then name else nil
end

return Art
