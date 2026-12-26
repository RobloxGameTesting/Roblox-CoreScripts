local function getCropSize(a: Vector2, b: Vector2): UDim2
	if a.X == 0 or a.Y == 0 or b.X == 0 or b.Y == 0 then
		return UDim2.fromScale(1, 1)
	end

	local ratio = a.X / a.Y
	local ratio2 = b.X / b.Y

	if ratio > ratio2 then
		return UDim2.fromScale(1, ratio / ratio2)
	end
	return UDim2.fromScale(ratio2 / ratio, 1)
end

return getCropSize