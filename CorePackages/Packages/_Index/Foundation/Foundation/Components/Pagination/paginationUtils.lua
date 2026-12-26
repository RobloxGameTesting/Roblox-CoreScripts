local Foundation = script:FindFirstAncestor("Foundation")

local PaginationSize = require(Foundation.Enums.PaginationSize)

local Tokens = require(Foundation.Providers.Style.Tokens)

local dict = {
	[PaginationSize.Small] = "row align-x-center align-y-center radius-circle size-600-600",
	[PaginationSize.Medium] = "row align-x-center align-y-center radius-circle size-800-800",
}

local dict2 = {
	[PaginationSize.Small] = "text-label-small",
	[PaginationSize.Medium] = "text-label-medium",
}

local function getCircularSlotTag(key)
	return dict[key]
end

local function getPageLabelTag(key): string
	return `auto-xy {dict2[key]} content-default text-align-x-center text-align-y-center`
end

local function getPageLabelTextTag(key): string
	return `auto-xy {dict2[key]} text-align-x-center text-align-y-center`
end

local function needsWidePageSlot(x: number): boolean
	return x > 999
end

local function getSlotCursor(data)
	local thicker = math.floor(data.Stroke.Thicker)
	return {
		radius = UDim.new(0, data.Radius.Circle),
		offset = data.Size.Size_150,
		borderWidth = thicker,
	}
end

return {
	getCircularSlotTag = getCircularSlotTag,
	getPageLabelTag = getPageLabelTag,
	getPageLabelTextTag = getPageLabelTextTag,
	getSlotCursor = getSlotCursor,
	needsWidePageSlot = needsWidePageSlot,
}