local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Promise = require(parent.Promise)
local Signals = require(parent.Signals)

local SharedFlags = require(parent.SharedFlags)

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local MarketplaceCatalogCategoryStoreTypes = require(script.Parent.MarketplaceCatalogCategoryStoreTypes)

local FFlagMarketplaceCatalogCategoryTrackLastReceived = SharedFlags.FFlagMarketplaceCatalogCategoryTrackLastReceived
local FFlagSduiSkipEmptyCatalogCategoryHydration = SharedFlags.FFlagSduiSkipEmptyCatalogCategoryHydration

local function createMarketplaceCatalogCategoryStore()
	local signal, fn
	if FFlagMarketplaceCatalogCategoryTrackLastReceived then
		signal, fn = Signals.createSignal({})
	end

	local dataCache = createDataCache()
	local dataResolver = createDataResolver({
		cache = dataCache,
		fetchFn = function(_)
			return Promise.resolve({})
		end,

		onClear = if FFlagSduiSkipEmptyCatalogCategoryHydration
			then function()
				if fn then
					fn({})
				end
			end
			else nil,
	})

	local function updateMarketplaceCatalogCategories(items)
		if FFlagSduiSkipEmptyCatalogCategoryHydration and next(items) == nil then
			return
		end
		fn(items)
		dataCache.updateItems(items)
	end

	local function clear()
		if fn then
			fn({})
		end
		dataResolver.clear()
	end

	return {
		getMarketplaceCatalogCategory = dataResolver.getCachedItem,
		getMarketplaceCatalogCategories = dataResolver.getCachedItems,
		updateMarketplaceCatalogCategories = if FFlagMarketplaceCatalogCategoryTrackLastReceived
			then updateMarketplaceCatalogCategories
			else dataCache.updateItems,
		updateMarketplaceCatalogCategory = dataCache.updateItem,
		getLastReceivedCategories = signal,
		clear = if FFlagMarketplaceCatalogCategoryTrackLastReceived then clear else dataResolver.clear,
		dispose = dataResolver.dispose,
	}
end

return createMarketplaceCatalogCategoryStore