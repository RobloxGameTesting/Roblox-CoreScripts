local function getMoveVector(vector2: Vector2, vector2_2: Vector2, p: number, value: number): Vector2
	if p <= 0 then
		return Vector2.zero
	end
	local difference = vector2_2 - vector2
	local magnitude = difference.Magnitude
	local product = p * math.clamp(value, 0, 0.99)
	if magnitude <= product then
		return Vector2.zero
	end
	local clamped = math.min(1, (magnitude - product) / (p - product))
	local vector = difference / magnitude
	return Vector2.new(vector.X, -vector.Y) * clamped
end

local function getKnobOffset(vector2: Vector2, vector2_2: Vector2, p: number): Vector2
	local difference = vector2_2 - vector2
	local magnitude = difference.Magnitude
	if magnitude <= p or magnitude == 0 then
		return difference
	end
	return difference * (p / magnitude)
end

local function combineMove(a: Vector2, b: Vector2): Vector2
	local sum = a + b
	if sum.Magnitude > 1 then
		return sum.Unit
	end
	return sum
end

return {
	getMoveVector = getMoveVector,
	getKnobOffset = getKnobOffset,
	combineMove = combineMove,
}