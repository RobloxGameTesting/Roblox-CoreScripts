local function isPointInsideBounds(vector: Vector2, vector_2: Vector2, vector_3: Vector2): boolean
	return vector.X >= vector_2.X
		and vector.X <= vector_2.X + vector_3.X
		and vector.Y >= vector_2.Y
		and vector.Y <= vector_2.Y + vector_3.Y
end

local function getInputPosition(input): Vector2
	return Vector2.new(input.Position.X, input.Position.Y)
end

local function isPressInput(input): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

return {
	isPointInsideBounds = isPointInsideBounds,
	getInputPosition = getInputPosition,
	isPressInput = isPressInput,
}