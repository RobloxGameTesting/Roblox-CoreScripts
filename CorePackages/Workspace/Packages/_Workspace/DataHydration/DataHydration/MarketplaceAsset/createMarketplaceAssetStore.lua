local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent
local Promise = require(parent.Promise)
local Signals = require(parent.Signals)

local createDataCache = require(DataHydration.createDataCache)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local MarketplaceAssetStoreTypes = require(script.Parent.MarketplaceAssetStoreTypes)
local createDataResolver = require(DataHydration.createDataResolver)

local FFlagMarketplaceAssetStoreKeepOnAccountReset = require(DataHydration.Flags.FFlagMarketplaceAssetStoreKeepOnAccountReset)

local function normalizeTaxonomy(taxonomy)
	if not taxonomy then
		return nil
	end
	local result = table.create(#taxonomy)
	for _, item in taxonomy do
		table.insert(result, {
			taxonomyId = if item.taxonomyId ~= nil then item.taxonomyId else item.taxonomy_id,
			taxonomyName = if item.taxonomyName ~= nil then item.taxonomyName else item.taxonomy_name,
		})
	end
	return result
end

local function normalizeAsset(data) -- 1 equivalent call inferred from this helper
	if not data.taxonomy then
		return data
	end
	local clone = table.clone(data)
	clone.taxonomy = normalizeTaxonomy(data.taxonomy)
	return clone
end

local function createMarketplaceAssetStore()
	local dataCache = createDataCache(
		nil,
		nil,
		if FFlagMarketplaceAssetStoreKeepOnAccountReset then { observeLocalUser = false } else nil
	)
	local dataResolver = createDataResolver({
		cache = dataCache,
		fetchFn = function(_)
			return Promise.resolve({})
		end,
		keepCacheOnAccountReset = if FFlagMarketplaceAssetStoreKeepOnAccountReset then true else nil,
	})

	local function getNormalizedMarketplaceAssetInfo(p: string)
		local cachedItem = dataResolver.getCachedItem(p)
		return {
			data = function(p)
				local data = cachedItem.data(p)
				if data then
					return normalizeAsset(data) -- inferred equivalent call
				end
				return nil
			end,
			status = cachedItem.status,
		}
	end

	local function getCreatingUniverseId(p: string)
		local data = dataResolver.getCachedItem(p).data
		return function(p)
			local data2 = data(p)

			local creatingUniverseId = if data2 then data2.creatingUniverseId else nil
			if typeof(creatingUniverseId) == "number" then
				return tostring(creatingUniverseId)
			end
			if typeof(creatingUniverseId) == "string" and creatingUniverseId ~= "" then
				return creatingUniverseId
			end
			return nil
		end
	end

	return {
		getMarketplaceAssetInfo = dataResolver.getCachedItem,
		getMarketplaceAssetInfos = dataResolver.getCachedItems,
		getNormalizedMarketplaceAssetInfo = getNormalizedMarketplaceAssetInfo,
		getCreatingUniverseId = getCreatingUniverseId,
		updateMarketplaceAssetInfo = dataCache.updateItem,
		updateMarketplaceAssetInfos = dataCache.updateItems,

		clear = dataCache.clear,
		dispose = dataCache.dispose,
	}
end

return createMarketplaceAssetStore