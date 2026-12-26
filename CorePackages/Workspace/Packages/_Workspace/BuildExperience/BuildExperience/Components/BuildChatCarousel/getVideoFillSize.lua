local function getVideoFillSize(a: Vector2, b: Vector2): UDim2
	if a.X == 0 or a.Y == 0 or b.X == 0 or b.Y == 0 then
		return UDim2.fromScale(1, 1)
	end
	local ratio = a.X / a.Y
	local ratio2 = b.X / b.Y
	local yScale = ratio / ratio2
	if yScale >= 1 then
		return UDim2.fromScale(1, yScale)
	end
	return UDim2.fromScale(ratio2 / ratio, 1)
end

return getVideoFillSize