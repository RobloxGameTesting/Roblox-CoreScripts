local CollectionViews = script:FindFirstAncestor("CollectionViews")
local parent = CollectionViews.Parent
local Signals = require(parent.Signals)
local Display = require(parent.Display)

local CollectionViewTypes = require(CollectionViews.CollectionViewTypes)
local CollectionItemSize = CollectionViewTypes.CollectionItemSize
local CollectionBreakpointConfig = require(script.Parent.CollectionBreakpointConfig)
local resolveBreakpoint = CollectionBreakpointConfig.resolveBreakpoint
local getItemsPerRow = CollectionBreakpointConfig.getItemsPerRow

local function createCollectionLayoutStore(callback, p)
	local getPlatformScale = Display.GetDisplayStore(false).getPlatformScale

	local computed = Signals.createComputed(function(p)
		return callback(p) > 0
	end)

	local getContainerWidth = if p
		then Signals.createComputed(function(p2)
			local result = callback(p2)
			if result > 0 then
				return result
			end
			return p.getContainerWidth(p2)
		end)
		else callback

	local computed2 = Signals.createComputed(function(p)
		return getContainerWidth(p) / getPlatformScale(p)
	end)

	local computed3 = Signals.createComputed(function(p)
		return resolveBreakpoint(computed2(p))
	end)

	local list = {
		CollectionItemSize.XSmall,
		CollectionItemSize.Small,
		CollectionItemSize.Medium,
		CollectionItemSize.Large,
		CollectionItemSize.XLarge,
	}

	local getItemsPerRow2 = {}
	for _, item in list do
		getItemsPerRow2[item] = Signals.createComputed(function(p)
			return getItemsPerRow(computed3(p), item)
		end)
	end

	local computed4 = Signals.createComputed(
		function(p)
			local result = {}
			for k, fn in getItemsPerRow2 do
				result[k] = fn(p)
			end
			return result
		end
	)

	return {
		getContainerWidth = getContainerWidth,
		getDesignSpaceContainerWidth = computed2,
		getItemsPerRow = getItemsPerRow2,
		getNumItemsForAllCategories = computed4,
		getIsContainerMeasured = computed,
	}
end

return createCollectionLayoutStore