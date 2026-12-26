local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local CollectionViews = require(parent.CollectionViews)
local Display = require(parent.Display)
local SharedFlags = require(parent.SharedFlags)
local getPreferredTextSizeLineBudget = require(SduiSharedUtilities.getPreferredTextSizeLineBudget)

local FIntLuaAppSduiCarouselPlaceholderHeaderHeightPx = SharedFlags.FIntLuaAppSduiCarouselPlaceholderHeaderHeightPx
local FFlagSduiPreferredTextSizeLineBudgets = SharedFlags.FFlagSduiPreferredTextSizeLineBudgets

local function buildSduiCollectionInfo(key: string, udim: UDim, value: number?)
	local displayStore = Display.GetDisplayStore(false)
	local mainCollectionLayoutStore = CollectionViews.getMainCollectionLayoutStore(false)

	local viewportSize = displayStore.getViewportSize(false)
	local topBarHeight = displayStore.getTopBarHeight(false)
	local platformScale = displayStore.getPlatformScale(false)
	local platformScale2 = if platformScale and platformScale > 0 then platformScale else 1

	local designSpaceContainerWidth = mainCollectionLayoutStore.getDesignSpaceContainerWidth(false)
	local numItems = mainCollectionLayoutStore.getNumItemsForAllCategories(false)

	local ratio = (viewportSize.Y - topBarHeight) / platformScale2

	local numItem = numItems[key] or 1
	local ratio2 = designSpaceContainerWidth / math.max(1, numItem)

	local v = ratio2 * udim.Scale + udim.Offset
	if FFlagSduiPreferredTextSizeLineBudgets then
		local clamped = math.max(value or 0, 0)
		if clamped > 0 then
			local TextSize = require(parent.TextSize)
			local textSizeOffset = TextSize.getTextSizeStore(false).getTextSizeOffset(false) or 0
			v += getPreferredTextSizeLineBudget(textSizeOffset, clamped) / platformScale2
		end
	end

	local v2 = FIntLuaAppSduiCarouselPlaceholderHeaderHeightPx + 12 + v + 16

	local rows_above_fold = if v2 > 0 then math.max(1, math.floor(ratio / v2)) + 1 else 1

	return {
		items_per_row = numItems,
		rows_above_fold = rows_above_fold,
	}
end

return buildSduiCollectionInfo