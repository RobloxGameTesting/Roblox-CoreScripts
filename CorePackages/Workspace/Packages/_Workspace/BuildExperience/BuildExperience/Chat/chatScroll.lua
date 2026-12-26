local chatConstants = require(script.Parent.chatConstants)

local defineFastInt = game:DefineFastInt("BuildHistoryLoadTriggerViewportHeightPercent", 100)

local function getBottomCanvasPosition(scrollingFrame): number -- 3 equivalent calls inferred from this helper
	return math.max(0, scrollingFrame.AbsoluteCanvasSize.Y - scrollingFrame.AbsoluteWindowSize.Y)
end

local function getDistanceFromBottom(scrollingFrame): number -- 1 equivalent call inferred from this helper
	return math.max(0, getBottomCanvasPosition(scrollingFrame) - scrollingFrame.CanvasPosition.Y) -- inferred equivalent call
end

local function isScrolledToBottom(scrollingFrame): boolean
	return getDistanceFromBottom(scrollingFrame) <= chatConstants.BOTTOM_SCROLL_THRESHOLD -- inferred equivalent call
end

local function isScrolledToTop(scrollingFrame): boolean
	return scrollingFrame.CanvasPosition.Y <= 0
end

local function isScrolledNearTop(scrollingFrame): boolean
	return scrollingFrame.CanvasPosition.Y / scrollingFrame.AbsoluteWindowSize.Y <= defineFastInt / 100
end

local function getOffsetInViewport(a, b)
	return b.AbsolutePosition.Y - a.AbsolutePosition.Y
end

local function scrollToBottom(scrollingFrame)
	scrollingFrame.CanvasPosition = Vector2.new(0, getBottomCanvasPosition(scrollingFrame)) -- inferred equivalent call
end

local function syncScrollFromBottom(scrollingFrame, p: number)
	local bottomCanvasPosition = getBottomCanvasPosition(scrollingFrame) -- inferred equivalent call
	if p <= chatConstants.BOTTOM_SCROLL_THRESHOLD then
		scrollingFrame.CanvasPosition = Vector2.new(0, bottomCanvasPosition)
		return
	end

	scrollingFrame.CanvasPosition = Vector2.new(0, math.max(0, bottomCanvasPosition - p))
end

return {
	getBottomCanvasPosition = getBottomCanvasPosition,
	getDistanceFromBottom = getDistanceFromBottom,
	getOffsetInViewport = getOffsetInViewport,
	isScrolledToBottom = isScrolledToBottom,
	isScrolledToTop = isScrolledToTop,
	isScrolledNearTop = isScrolledNearTop,
	scrollToBottom = scrollToBottom,
	syncScrollFromBottom = syncScrollFromBottom,
}