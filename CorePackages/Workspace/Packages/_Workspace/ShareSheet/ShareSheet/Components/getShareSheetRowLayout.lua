local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local AppComposition = require(parent.AppComposition)
local CollectionViews = require(parent.CollectionViews)

local function getShareSheetRowLayout(p: number, data, displaySize, p2: number)
	local margin = data.margin
	local gutter = data.gutter
	local carouselPeek = if displaySize == Enum.DisplaySize.Small then data.carouselPeek else 0
	local v = if carouselPeek > 0 then 1 else 0

	local numColumns = CollectionViews.calculateNumColumns(p2, gutter, 1, math.huge, p - 2 * margin - carouselPeek)
	local itemWidth = CollectionViews.calculateItemWidth(numColumns, gutter, margin, p, 0, carouselPeek)
	local roundedItemWidth = math.floor(itemWidth)
	local rounded = math.round((itemWidth - roundedItemWidth) * numColumns)

	return {
		margin = margin,
		gap = gutter,
		visibleTileCount = numColumns + v,
		maxTileCount = if carouselPeek > 0 then math.huge else numColumns,
		getTileWidth = function(x: number): number
			return if x <= rounded then roundedItemWidth + 1 else roundedItemWidth
		end,
		isScrollingEnabled = function(x: number): boolean
			return x > numColumns
		end,
	}
end

return getShareSheetRowLayout