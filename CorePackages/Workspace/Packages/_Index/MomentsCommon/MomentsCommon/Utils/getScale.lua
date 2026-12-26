local function getScale(vector: Vector2, vector_2: Vector2, scaleType): number
	if vector.X == 0 or vector.Y == 0 or vector_2.X == 0 or vector_2.Y == 0 then
		return 1
	end

	local ratio = vector.X / vector.Y
	local ratio2 = vector_2.X / vector_2.Y

	local v
	if (scaleType == Enum.ScaleType.Fit) == (ratio2 > ratio) then
		v = vector.X
	else
		v = vector.Y * ratio2
	end

	return v / 1280
end

return getScale