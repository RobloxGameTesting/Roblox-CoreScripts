local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecycler").Flags).FFlagViewRecyclerReact084
local FFlagViewRecyclerReact08 = require(script:FindFirstAncestor("ViewRecycler").Flags).FFlagViewRecyclerReact08
local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local Layout = require(ViewRecycler.Core.Layout)
local ReachedThreshold = require(ViewRecycler.Core.ViewportBehavior.ReachedThreshold)
local ScrollAlignment = require(ViewRecycler.Core.Enums.ScrollAlignment)
local Types = require(ViewRecycler.Core.Types)

local v = table.freeze({
	firstIndex = 1,
	lastIndex = 0,
})

local function resolveOverscan(value: number?): number -- 2 equivalent calls inferred from this helper
	local overscan = value or 1
	assert(overscan >= 0 and overscan % 1 == 0, "Virtualizer: overscan must be a non-negative integer")
	return overscan
end

local function validateAlignment(p) -- 2 equivalent calls inferred from this helper
	assert(
		p == ScrollAlignment.Start or p == ScrollAlignment.Center or p == ScrollAlignment.End,
		"Virtualizer: invalid content alignment"
	)
end

local function validateInset(p: number) -- 2 equivalent calls inferred from this helper
	assert(p >= 0 and p < math.huge, "Virtualizer: content insets must be finite non-negative numbers")
end

local function sameRange(range, p): boolean -- 2 equivalent calls inferred from this helper
	return range.firstIndex == p.firstIndex and range.lastIndex == p.lastIndex
end

local function createViewport(data)
	local layout = data.layout
	local overscan = resolveOverscan(data.overscan) -- inferred equivalent call
	local contentAlignment = data.contentAlignment or ScrollAlignment.Start
	local endThreshold = data.endThreshold
	validateAlignment(contentAlignment) -- inferred equivalent call
	if endThreshold ~= nil then
		ReachedThreshold.validate(endThreshold, "Virtualizer: end threshold")
	end
	local lastA = 0
	local lastB = 0
	local scrollOffset = 0
	local viewportLength = 0
	local lastB2 = 0
	local contentLength = 0
	local contentStartOffset = 0
	local visibleRange = v
	local mountedRange = v

	local function metrics() -- 3 equivalent calls inferred from this helper
		local contentLength = layout.getContentLength()
		local clamped = math.max(0, viewportLength - lastA - lastB - contentLength)
		local v
		if contentAlignment == ScrollAlignment.End then
			v = clamped
		elseif contentAlignment == ScrollAlignment.Center then
			v = clamped / 2
		else
			v = 0
		end

		return lastA + contentLength + lastB, lastA + v
	end

	local function refresh() -- 5 equivalent calls inferred from this helper
		contentLength, contentStartOffset = metrics() -- inferred equivalent call
	end

	local function clamp(value: number): number -- 1 equivalent call inferred from this helper
		local metrics2 = metrics() -- inferred equivalent call
		return math.clamp(value, 0, math.max(0, metrics2 - viewportLength))
	end

	local function scrollTo(value: number) -- 1 equivalent call inferred from this helper
		assert(math.abs(value) < math.huge, "Virtualizer: scroll offset must be finite")
		scrollOffset = clamp(value) -- inferred equivalent call
		return scrollOffset
	end

	local function visibleRangeAt(scrollOffset: number, p: number) -- 1 equivalent call inferred from this helper
		local difference = scrollOffset + lastA - contentStartOffset
		local max = math.max(difference, p - lastB - contentStartOffset)
		return layout.getIntersectingIndexRange(difference, max)
	end

	refresh() -- inferred equivalent call

	return {
		setLayout = function(layout2)
			layout = layout2
			refresh() -- inferred equivalent call
		end,
		getLayout = function()
			return layout
		end,
		setScrollOffset = function(scrollOffset2): boolean
			if scrollOffset == scrollOffset2 then
				return false
			end
			scrollOffset = scrollOffset2
			return true
		end,
		scrollTo = scrollTo,
		clamp = clamp,
		setSize = function(a, b): boolean
			if viewportLength == a and lastB2 == b then
				return false
			end
			viewportLength = a
			lastB2 = b
			refresh() -- inferred equivalent call
			return true
		end,
		setOverscan = function(overscan2)
			overscan = resolveOverscan(overscan2) -- inferred equivalent call
		end,
		setContentAlignment = function(contentAlignment2): boolean
			local v = contentAlignment2 or ScrollAlignment.Start
			validateAlignment(v) -- inferred equivalent call
			if contentAlignment == v then
				return false
			end
			contentAlignment = v
			refresh() -- inferred equivalent call
			return true
		end,
		getContentAlignment = function()
			return contentAlignment
		end,
		setInsets = function(a, b): boolean
			validateInset(a) -- inferred equivalent call
			validateInset(b) -- inferred equivalent call
			if lastA == a and lastB == b then
				return false
			end
			lastA = a
			lastB = b
			refresh() -- inferred equivalent call
			return true
		end,
		setEndThreshold = function(endThreshold2)
			if endThreshold2 ~= nil then
				ReachedThreshold.validate(endThreshold2, "Virtualizer: end threshold")
			end
			endThreshold = endThreshold2
		end,
		refresh = refresh,
		updateRanges = function(): (boolean, boolean)
			local result = visibleRangeAt(scrollOffset, scrollOffset + viewportLength) -- inferred equivalent call
			local v2
			if Types.isIndexRangeEmpty(result) then
				v2 = v
			else
				v2 = layout.expandIndexRange(result, overscan, overscan)
			end
			local flag = not sameRange(visibleRange, result) -- inferred equivalent call
			local flag2 = not sameRange(mountedRange, v2) -- inferred equivalent call
			if flag then
				visibleRange = table.freeze({ firstIndex = result.firstIndex, lastIndex = result.lastIndex })
			end
			if flag2 then
				mountedRange = table.freeze({ firstIndex = v2.firstIndex, lastIndex = v2.lastIndex })
			end
			return flag, flag2
		end,
		getScrollOffset = function()
			return scrollOffset
		end,
		getLength = function()
			return viewportLength
		end,
		getCrossAxisLength = function()
			return lastB2
		end,
		getContentLength = function()
			return contentLength
		end,
		getContentStartOffset = function()
			return contentStartOffset
		end,
		getVisibleRange = function()
			return visibleRange
		end,
		getMountedRange = function()
			return mountedRange
		end,
		visibleRangeAt = visibleRangeAt,
		placedItemLayout = function(p)
			local itemLayout = layout.getItemLayout(p)
			return {
				startOffset = itemLayout.startOffset + contentStartOffset,
				length = itemLayout.length,
				crossAxisIndex = itemLayout.crossAxisIndex,
				crossAxisCount = itemLayout.crossAxisCount,
			}
		end,
		offsetForItem = function(value: number, p): number
			local itemCount = layout.getItemCount()
			if itemCount == 0 then
				return 0
			end
			local itemLayout = layout.getItemLayout(math.clamp(value, 1, itemCount))
			local v, v2 = metrics() -- inferred equivalent call
			local clamped = math.max(0, viewportLength - lastA - lastB)
			local value2
			if p == ScrollAlignment.Center then
				value2 = v2 + itemLayout.startOffset + itemLayout.length / 2 - lastA - clamped / 2
			elseif p == ScrollAlignment.End then
				value2 = v2 + itemLayout.startOffset + itemLayout.length - viewportLength + lastB
			else
				value2 = v2 + itemLayout.startOffset - lastA
			end
			return math.clamp(value2, 0, math.max(0, v - viewportLength))
		end,

		scrollState = function(data)
			local distanceFromEnd = math.max(0, contentLength - viewportLength - scrollOffset)
			local atStart = scrollOffset <= 0
			local atEnd = ReachedThreshold.resolve(endThreshold, viewportLength, 1) >= distanceFromEnd
			if
				data ~= nil
				and data.scrollOffset == scrollOffset
				and data.viewportLength == viewportLength
				and data.contentLength == contentLength
				and data.distanceFromEnd == distanceFromEnd
				and data.atStart == atStart
				and data.atEnd == atEnd
			then
				return data
			end
			return table.freeze({
				scrollOffset = scrollOffset,
				viewportLength = viewportLength,
				contentLength = contentLength,
				distanceFromEnd = distanceFromEnd,
				atStart = atStart,
				atEnd = atEnd,
			})
		end,

		scrollBy = if FFlagViewRecyclerReact084 then nil
			elseif FFlagViewRecyclerReact08 then nil
			else function(value)
				assert(math.abs(value) < math.huge, "Virtualizer: scroll delta must be finite")
				return scrollTo(scrollOffset + value) -- inferred equivalent call
			end,
	}
end

return createViewport