local CollectionViews = script:FindFirstAncestor("CollectionViews")
local parent = CollectionViews.Parent
local Signals = require(parent.Signals)
local Display = require(parent.Display)

local CollectionViewTypes = require(CollectionViews.CollectionViewTypes)
local CollectionItemSize = CollectionViewTypes.CollectionItemSize

local function createColumnSpanCollectionLayoutStore(p, callback, callback2)
	local getPlatformScale = Display.GetDisplayStore(false).getPlatformScale

	local computed = Signals.createComputed(function(p)
		return callback2(p) > 0
	end)

	local computed2 = Signals.createComputed(function(p2)
		local result = callback2(p2)
		if result > 0 then
			return result
		end
		return p.getContainerWidth(p2) * callback(p2)
	end)

	local computed3 = Signals.createComputed(function(p)
		return computed2(p) / getPlatformScale(p)
	end)

	local keys = {
		CollectionItemSize.XSmall,
		CollectionItemSize.Small,
		CollectionItemSize.Medium,
		CollectionItemSize.Large,
		CollectionItemSize.XLarge,
	}

	local getItemsPerRow = {}
	for _, key in keys do
		local fn = p.getItemsPerRow[key]
		getItemsPerRow[key] = Signals.createComputed(function(p)
			return math.max(1, math.floor(fn(p) * callback(p) + 1e-6))
		end)
	end

	local computed4 = Signals.createComputed(
		function(p)
			local result = {}
			for k, fn in getItemsPerRow do
				result[k] = fn(p)
			end
			return result
		end
	)

	return {
		getContainerWidth = computed2,
		getDesignSpaceContainerWidth = computed3,
		getItemsPerRow = getItemsPerRow,
		getNumItemsForAllCategories = computed4,
		getIsContainerMeasured = computed,
	}
end

return createColumnSpanCollectionLayoutStore