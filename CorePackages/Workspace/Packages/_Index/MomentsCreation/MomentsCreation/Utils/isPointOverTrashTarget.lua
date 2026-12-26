local function isPointOverTrashTarget(
	vector2: Vector2,
	vector2_2: Vector2,
	vector: Vector2,
	vector_2: Vector2,
	y: number
): boolean
	local vector_3 = vector2 - vector2_2
	return vector_3.X >= vector.X - y
		and vector_3.X <= vector.X + vector_2.X + y
		and vector_3.Y >= vector.Y - y
		and vector_3.Y <= vector.Y + vector_2.Y + y
end

return isPointOverTrashTarget