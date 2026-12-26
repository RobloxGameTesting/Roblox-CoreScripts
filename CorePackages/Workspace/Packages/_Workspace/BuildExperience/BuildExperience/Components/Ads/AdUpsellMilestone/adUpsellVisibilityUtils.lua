local function isCardVisibleInScrollViewport(data, guiObject): boolean
	local absoluteWindowSize = data.AbsoluteWindowSize
	local absoluteSize = guiObject.AbsoluteSize
	if not data.Visible or not guiObject.Visible or absoluteWindowSize.X <= 0 or absoluteWindowSize.Y <= 0 then
		return false
	end
	if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
		return false
	end

	local absolutePosition = data.AbsolutePosition
	local position = absolutePosition + absoluteWindowSize
	local absolutePosition2 = guiObject.AbsolutePosition
	local position2 = absolutePosition2 + absoluteSize
	return position2.X > absolutePosition.X
		and absolutePosition2.X < position.X
		and position2.Y > absolutePosition.Y
		and absolutePosition2.Y < position.Y
end

return { isCardVisibleInScrollViewport = isCardVisibleInScrollViewport }