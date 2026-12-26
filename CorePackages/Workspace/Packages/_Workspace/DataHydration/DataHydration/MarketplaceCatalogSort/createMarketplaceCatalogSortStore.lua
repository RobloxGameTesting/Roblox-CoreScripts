local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Promise = require(parent.Promise)
local Signals = require(parent.Signals)

local SharedFlags = require(parent.SharedFlags)

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local MarketplaceCatalogSortStoreTypes = require(script.Parent.MarketplaceCatalogSortStoreTypes)

local FFlagMarketplaceCatalogSortTrackLastReceived = SharedFlags.FFlagMarketplaceCatalogSortTrackLastReceived
local FFlagAXSduiNilEmptyTagId = require(DataHydration.Flags.FFlagAXSduiNilEmptyTagId)
local FFlagDataHydrationAccountReset = SharedFlags.FFlagDataHydrationAccountReset

local function normalizeCardFooters(cardFooters)
	if not cardFooters then
		return nil
	end
	local result = table.create(#cardFooters)
	for _, cardFooter in cardFooters do
		table.insert(result, { contentType = cardFooter.contentType or cardFooter.content_type })
	end
	return result
end

local function normalizeCardStyle(cardStyle) -- 1 equivalent call inferred from this helper
	return { thumbnailAspectRatio = cardStyle.thumbnailAspectRatio or cardStyle.thumbnail_aspect_ratio }
end

local function normalizeSort(data) -- 1 equivalent call inferred from this helper
	if not data.cardFooters and not data.cardStyle then
		return data
	end
	local clone = table.clone(data)
	if data.cardFooters then
		clone.cardFooters = normalizeCardFooters(data.cardFooters)
	end
	if data.cardStyle then
		clone.cardStyle = normalizeCardStyle(data.cardStyle) -- inferred equivalent call
	end
	return clone
end

local function clearEmptyTagId(p)
	if p.tagId ~= "" then
		return p
	end
	local clone = table.clone(p)
	clone.tagId = nil
	return clone
end

local function createMarketplaceCatalogSortStore()
	local dataCache = if FFlagAXSduiNilEmptyTagId
		then createDataCache(nil, nil, {
			sanitizeItem = clearEmptyTagId,
			observeLocalUser = if FFlagDataHydrationAccountReset then false else nil,
		})
		else createDataCache(
			nil,
			nil,
			if FFlagDataHydrationAccountReset then { observeLocalUser = false } else nil
		)
	local dataResolver = createDataResolver({
		cache = dataCache,
		fetchFn = function(_)
			return Promise.resolve({})
		end,
		keepCacheOnAccountReset = if FFlagDataHydrationAccountReset then true else nil,
	})

	local signal, fn
	if FFlagMarketplaceCatalogSortTrackLastReceived then
		signal, fn = Signals.createSignal({})
	end

	local function updateMarketplaceCatalogSorts(p)
		fn(p)
		dataCache.updateItems(p)
	end

	local function getNormalizedMarketplaceCatalogSort(p: string)
		local cachedItem = dataResolver.getCachedItem(p)
		return {
			data = function(p)
				local data = cachedItem.data(p)
				if data then
					return normalizeSort(data) -- inferred equivalent call
				end
				return nil
			end,
			status = cachedItem.status,
		}
	end

	local function clear()
		if fn then
			fn({})
		end
		dataResolver.clear()
	end

	return {
		getMarketplaceCatalogSort = dataResolver.getCachedItem,
		getMarketplaceCatalogSorts = dataResolver.getCachedItems,
		getNormalizedMarketplaceCatalogSort = getNormalizedMarketplaceCatalogSort,
		updateMarketplaceCatalogSorts = if FFlagMarketplaceCatalogSortTrackLastReceived
			then updateMarketplaceCatalogSorts
			else dataCache.updateItems,
		updateMarketplaceCatalogSort = dataCache.updateItem,
		getLastReceivedSorts = signal,
		clear = if FFlagMarketplaceCatalogSortTrackLastReceived then clear else dataResolver.clear,
		dispose = dataResolver.dispose,
	}
end

return createMarketplaceCatalogSortStore