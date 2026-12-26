local zeros = table.freeze({ min = Vector2.zero, max = Vector2.zero })

local function intersectBounds(a, b)
	local vectors = {
		min = Vector2.new(
			math.max(a.min.X, b.min.X),
			math.max(a.min.Y, b.min.Y)
		),
		max = Vector2.new(
			math.min(a.max.X, b.max.X),
			math.min(a.max.Y, b.max.Y)
		),
	}
	if vectors.min.X >= vectors.max.X then
		return zeros
	end
	if vectors.min.Y >= vectors.max.Y then
		return zeros
	end
	return vectors
end

return intersectBounds