return function(vector2: Vector2, y: number, data): boolean
	local halfAbsoluteSize = 0.5 * data.AbsoluteSize
	local position = data.AbsolutePosition + halfAbsoluteSize

	local difference = vector2 - position

	local magnitude = difference.Magnitude
	local angle = math.atan2(difference.Y, difference.X)

	angle -= math.rad(data.AbsoluteRotation)
	local vector = magnitude * Vector2.new(math.cos(angle), math.sin(angle))

	return -halfAbsoluteSize.X <= vector.X - y
		and halfAbsoluteSize.X >= vector.X + y
		and -halfAbsoluteSize.Y <= vector.Y - y
		and halfAbsoluteSize.Y >= vector.Y + y
end