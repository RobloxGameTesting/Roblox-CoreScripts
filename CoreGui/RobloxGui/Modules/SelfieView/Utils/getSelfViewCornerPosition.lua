local function getSelfViewCornerPosition(selfViewPosition, data): UDim2?
	local screenSize = data.screenSize
	local windowSize = data.windowSize
	local screenSideOffset = data.screenSideOffset

	if selfViewPosition == Enum.SelfViewPosition.TopLeft then
		return UDim2.fromOffset(screenSideOffset, data.windowPadding)
	elseif selfViewPosition == Enum.SelfViewPosition.TopRight then
		return UDim2.fromOffset(screenSize.X - (windowSize.X.Offset + screenSideOffset), data.windowPadding)
	elseif selfViewPosition == Enum.SelfViewPosition.BottomLeft then
		return UDim2.fromOffset(
			screenSideOffset,
			screenSize.Y - (data.topBarHeight + windowSize.Y.Offset + data.windowPadding)
		)
	elseif selfViewPosition == Enum.SelfViewPosition.BottomRight then
		return UDim2.fromOffset(
			screenSize.X - (windowSize.X.Offset + screenSideOffset),
			screenSize.Y - (data.topBarHeight + windowSize.Y.Offset + data.windowPadding)
		)
	end
	return nil
end

return getSelfViewCornerPosition