-- A group of anchored parts that moves as one, with a single call to the engine.
local Piece = {}

-- list: { { part, offset }, … }
function Piece.new(list)
	local parts, offsets = {}, {}
	for i, entry in list do
		parts[i], offsets[i] = entry[1], entry[2]
	end
	return {
		parts = parts,
		move = function(cf)
			local frames = {}
			for i, offset in offsets do
				frames[i] = cf * offset
			end
			workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
		end,
		paint = function(color, transparency)
			for _, part in parts do
				part.Color, part.Transparency = color, transparency
			end
		end,
	}
end
return Piece
