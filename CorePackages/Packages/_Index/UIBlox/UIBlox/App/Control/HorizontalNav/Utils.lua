local Utils = {}

function Utils.shouldShowGradientsForScrollingFrame(scrollingFrame): (boolean, boolean, boolean)
	local x = scrollingFrame.AbsoluteSize.X
	local offset = scrollingFrame.CanvasSize.X.Offset
	local x2 = scrollingFrame.CanvasPosition.X

	return x < offset, x2 > 20, x2 + x < offset - 20
end

return Utils