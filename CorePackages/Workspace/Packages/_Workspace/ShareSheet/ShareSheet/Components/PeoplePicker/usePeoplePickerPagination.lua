local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local React = require(parent.React)

local Types = require(ShareSheet.Types)
local ShareSheetConstants = require(ShareSheet.ShareSheetConstants)

local FIntShareSheetPeoplePickerLoadMoreThresholdWindowHundredthsPercent = ShareSheetConstants.FIntShareSheetPeoplePickerLoadMoreThresholdWindowHundredthsPercent
local v = FIntShareSheetPeoplePickerLoadMoreThresholdWindowHundredthsPercent / 10000

local function isViewportNearEnd(p: number, p2: number, p3: number): boolean -- 2 equivalent calls inferred from this helper
	if p2 <= 0 then
		return false
	end

	local sum = p + p2
	local difference = p3 - p2 * v
	return difference <= sum
end

local function isViewportUnderfilled(viewportLength: number, contentLength: number): boolean -- 1 equivalent call inferred from this helper
	return viewportLength > 0 and viewportLength >= contentLength
end

local function usePeoplePickerPagination(data)
	local isPeoplePickerDisplayed = data.isPeoplePickerDisplayed
	local listResult = data.listResult
	local isFetchingNextPage = listResult.isFetchingNextPage
	local hasNextPageToken = listResult.nextPageToken ~= nil
	local isEligibilityLoading = data.isEligibilityLoading or isFetchingNextPage
	local v2 = not isEligibilityLoading
		and hasNextPageToken
		and data.conversationCount < ShareSheetConstants.FIntShareSheetPeoplePickerMaxConversations
	local nextPageToken = v2 and listResult.nextPageToken or ""

	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local callback = React.useCallback(function()
		if nextPageToken == "" or ref.current == nextPageToken then
			return
		end
		ref.current = nextPageToken
		data.loadMore(nextPageToken)
	end, { nextPageToken, data.loadMore })

	local ref3 = React.useRef({
		contentLength = nil,
		scrollOffset = 0,
		viewportLength = nil,
	})
	local endReachedThreshold, setEndReachedThreshold = React.useState(nil)
	local callback2 = React.useCallback(function()
		local current = ref2.current

		if current then
			return isViewportNearEnd( -- inferred equivalent call
				current.CanvasPosition.Y,
				current.AbsoluteWindowSize.Y,
				current.AbsoluteCanvasSize.Y
			)
		end

		local refCurrent = ref3.current
		if refCurrent.viewportLength == nil or refCurrent.contentLength == nil then
			return false
		end
		return isViewportNearEnd(refCurrent.scrollOffset, refCurrent.viewportLength, refCurrent.contentLength) -- inferred equivalent call
	end, {})
	local callback3 = React.useCallback(function()
		local current = ref3.current

		if
			isPeoplePickerDisplayed
			and current.viewportLength ~= nil
			and current.contentLength ~= nil
			and isViewportUnderfilled(current.viewportLength, current.contentLength) -- inferred equivalent call
		then
			callback()
		end
	end, { isPeoplePickerDisplayed, callback })
	local onContentLengthChanged = React.useCallback(function(contentLength: number)
		ref3.current.contentLength = contentLength
		callback3()
	end, { callback3 })
	local onScrollOffsetChanged = React.useCallback(function(scrollOffset: number)
		ref3.current.scrollOffset = scrollOffset
		if not isPeoplePickerDisplayed then
			return
		end
		if not callback2() then
			ref.current = nil
		end
	end, { isPeoplePickerDisplayed, callback2 })
	local onViewportChanged = React.useCallback(function(vector2: Vector2)
		ref3.current.viewportLength = vector2.Y
		setEndReachedThreshold(vector2.Y * v)
		callback3()
	end, { callback3 })
	local scrollingFrameRef = React.useCallback(function(current)
		ref2.current = current
	end, {})

	React.useEffect(
		function()
			if not isPeoplePickerDisplayed then
				ref.current = nil
				return
			end
			local flag = false
			task.defer(function()
				if not flag then
					callback3()
				end
			end)
			return function()
				flag = true
			end
		end,
		{
			isPeoplePickerDisplayed,
			callback3,
		}
	)

	return {
		isLoading = isEligibilityLoading,
		paginationProps = {
			endReachedThreshold = endReachedThreshold,
			scrollingFrameRef = scrollingFrameRef,
			onContentLengthChanged = onContentLengthChanged,
			onEndReached = if isPeoplePickerDisplayed and nextPageToken ~= "" then callback else nil,
			onScrollOffsetChanged = onScrollOffsetChanged,
			onViewportChanged = onViewportChanged,
		},
	}
end

return usePeoplePickerPagination