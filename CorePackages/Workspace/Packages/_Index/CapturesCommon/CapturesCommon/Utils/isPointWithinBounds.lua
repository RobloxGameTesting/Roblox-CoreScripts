local function isPointWithinBounds(vector: Vector2, vector_2: Vector2, vector_3: Vector2): boolean
	return math.clamp(vector.X, vector_2.X, vector_2.X + vector_3.X) == vector.X
		and math.clamp(vector.Y, vector_2.Y, vector_2.Y + vector_3.Y) == vector.Y
end

return isPointWithinBounds