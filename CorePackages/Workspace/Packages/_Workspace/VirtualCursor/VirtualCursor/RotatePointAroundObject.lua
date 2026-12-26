local function RotatePointAroundObject(vector2: Vector2, data): Vector2
	local position = data.AbsolutePosition + data.AbsoluteSize / 2
	return Vector2.new(
		math.cos(math.rad(data.AbsoluteRotation)) * (vector2 - position).Magnitude + position.X,
		math.sin(math.rad(data.AbsoluteRotation)) * (vector2 - position).Magnitude + position.Y
	)
end

return RotatePointAroundObject