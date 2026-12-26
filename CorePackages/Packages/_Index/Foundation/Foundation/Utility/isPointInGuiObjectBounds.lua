local function isPointInGuiObjectBounds(guiObject, vector: Vector2): boolean
	if not guiObject then
		return false
	end
	local absolutePosition = guiObject.AbsolutePosition
	local absoluteSize = guiObject.AbsoluteSize
	local x, y = absolutePosition.X, absolutePosition.Y
	local x2, y2 = absolutePosition.X + absoluteSize.X, absolutePosition.Y + absoluteSize.Y

	return x <= vector.X and x2 >= vector.X and y <= vector.Y and y2 >= vector.Y
end

return isPointInGuiObjectBounds