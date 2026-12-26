local function isInputInsideObject(vector: Vector3, guiObject): boolean
	if not guiObject then
		return false
	end

	local absolutePosition = guiObject.AbsolutePosition
	local absoluteSize = guiObject.AbsoluteSize
	local rect = Rect.new(absolutePosition, absolutePosition + absoluteSize)

	return vector.X >= rect.Min.X and vector.Y >= rect.Min.Y and vector.X <= rect.Max.X and vector.Y <= rect.Max.Y
end

return isInputInsideObject