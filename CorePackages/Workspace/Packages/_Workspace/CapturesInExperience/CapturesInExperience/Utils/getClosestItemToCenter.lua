local function getClosestItemToCenter(vector2: Vector2, scrollingFrame): (number, number)
	local absoluteSize = scrollingFrame.AbsoluteSize
	local canvasPosition = scrollingFrame.CanvasPosition

	local x = canvasPosition.X + absoluteSize.X / 2
	local v = math.floor(x / vector2.X) + 1
	local x2 = math.abs(canvasPosition.X - (v - 1) * vector2.X)

	return v, x2
end

return getClosestItemToCenter