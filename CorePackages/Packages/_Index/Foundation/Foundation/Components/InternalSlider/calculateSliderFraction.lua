local function calculateSliderFraction(vector2: Vector2, data, flag: boolean): number
	local absolutePosition = data.AbsolutePosition
	local absoluteSize = data.AbsoluteSize
	local position = absolutePosition + absoluteSize * 0.5
	local absoluteRotation = math.rad(data.AbsoluteRotation)

	local vector2_2
	if flag then
		vector2_2 = Vector2.new(math.sin(absoluteRotation), -math.cos(absoluteRotation))
	else
		vector2_2 = Vector2.new(math.cos(absoluteRotation), math.sin(absoluteRotation))
	end
	local v = if flag then absoluteSize.Y else absoluteSize.X
	local value = (vector2 - position):Dot(vector2_2) / v + 0.5
	return math.clamp(value, 0, 1)
end

return calculateSliderFraction