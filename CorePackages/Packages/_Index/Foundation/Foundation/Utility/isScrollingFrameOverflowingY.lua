local function isScrollingFrameOverflowingY(scrollingFrame, p: number?): boolean
	local v = if p ~= nil then p else 1

	return scrollingFrame.AbsoluteCanvasSize.Y > scrollingFrame.AbsoluteWindowSize.Y + v
end

return isScrollingFrameOverflowingY