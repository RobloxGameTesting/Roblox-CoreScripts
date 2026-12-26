local function clampAxis(value: number, p: number, p2: number, p3: number): number -- 2 equivalent calls inferred from this helper
	if p2 <= 0 or p3 <= 0 then
		return value
	end

	local min = p + p3 / 2
	local max = p + p2 - p3 / 2

	if min > max then
		return p + p2 / 2
	end

	return math.clamp(value, min, max)
end

local function clampOverlayPosition(
	vector: UDim2,
	vector_2: Vector2,
	vector_3: Vector2,
	vector2: Vector2?,
	vector2_2: Vector2?
): UDim2
	if vector_2.X <= 0 or vector_2.Y <= 0 then
		return vector
	end

	local vector_4 = vector2 or Vector2.zero
	local vector_5 = vector2_2 or vector_2
	local value = vector.X.Scale * vector_2.X + vector.X.Offset
	local value2 = vector.Y.Scale * vector_2.Y + vector.Y.Offset
	local clampedAxis = clampAxis(value, vector_4.X, vector_5.X, vector_3.X) -- inferred equivalent call
	local clampedAxis2 = clampAxis(value2, vector_4.Y, vector_5.Y, vector_3.Y) -- inferred equivalent call

	return UDim2.fromScale(clampedAxis / vector_2.X, clampedAxis2 / vector_2.Y)
end

return clampOverlayPosition