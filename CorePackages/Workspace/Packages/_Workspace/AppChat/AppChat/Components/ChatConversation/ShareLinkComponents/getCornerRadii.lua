local function getCornerRadii(data, p: number)
	return {
		topLeft = if data.topLeft then p else 0,
		topRight = if data.topRight then p else 0,
		bottomLeft = if data.bottomLeft then p else 0,
		bottomRight = if data.bottomRight then p else 0,
	}
end

return getCornerRadii