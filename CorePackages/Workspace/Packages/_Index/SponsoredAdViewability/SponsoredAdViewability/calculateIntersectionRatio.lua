local function calculateIntersectionRatio(vector: Vector2, vector_2: Vector2, p): number
	local product = vector_2.X * vector_2.Y
	if product <= 0 then
		return 0
	end

	local vector_3 = vector + vector_2

	local sum = math.max(0, p.min.X - vector.X) + math.max(0, vector_3.X - p.max.X)
	local sum2 = math.max(0, p.min.Y - vector.Y) + math.max(0, vector_3.Y - p.max.Y)

	local x = vector_2.X - sum
	local y = vector_2.Y - sum2
	if x <= 0 or y <= 0 then
		return 0
	end

	return x * y / product
end

return calculateIntersectionRatio