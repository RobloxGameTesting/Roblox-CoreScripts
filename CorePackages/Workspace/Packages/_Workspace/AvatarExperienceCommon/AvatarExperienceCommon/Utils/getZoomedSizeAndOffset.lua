local function getZoomedSizeAndOffset(vector: Vector2, p: number, vector_2: Vector2?)
	local x = if vector_2 then vector_2.X else 0.5
	local y = if vector_2 then vector_2.Y else 0.5
	local x2 = if p == 0 then vector.X else vector.X / p
	local y2 = if p == 0 then vector.Y else vector.Y / p

	return {
		offset = Vector2.new((vector.X - x2) * x, (vector.Y - y2) * y),
		size = Vector2.new(x2, y2),
	}
end

return getZoomedSizeAndOffset