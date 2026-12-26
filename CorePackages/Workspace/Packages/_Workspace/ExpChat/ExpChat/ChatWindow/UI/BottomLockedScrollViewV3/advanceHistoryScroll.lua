local function advanceHistoryScroll(state, canvasHeight: number, historicalCount: number)
	local canvasHeight2 = state.canvasHeight
	local v = if canvasHeight2 then canvasHeight - canvasHeight2 else 0
	local flag = state.historicalCount < historicalCount

	state.canvasHeight = canvasHeight
	state.historicalCount = historicalCount

	return if flag and v > 0 then v else 0
end

return advanceHistoryScroll