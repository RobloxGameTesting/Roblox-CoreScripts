local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent
local Promise = require(parent.Promise)
local Signals = require(parent.Signals)

local createDataCache = require(DataHydration.createDataCache)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local MarketplaceBundleStoreTypes = require(script.Parent.MarketplaceBundleStoreTypes)
local createDataResolver = require(DataHydration.createDataResolver)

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

local function normalizeBundledItems(bundledItems)
	if not bundledItems then
		return nil
	end
	local result = table.create(#bundledItems)
	for _, bundledItem in bundledItems do
		table.insert(result, {
			id = bundledItem.id,
			assetType = if bundledItem.assetType ~= nil then bundledItem.assetType else bundledItem.asset_type,
			type = bundledItem.type,
		})
	end
	return result
end

local function normalizeBundle(data) -- 1 equivalent call inferred from this helper
	if not data.taxonomy and not data.bundledItems then
		return data
	end
	local clone = table.clone(data)
	if data.taxonomy then
		clone.taxonomy = normalizeTaxonomy(data.taxonomy)
	end
	if data.bundledItems then
		clone.bundledItems = normalizeBundledItems(data.bundledItems)
	end
	return clone
end

local function createMarketplaceBundleStore()
	local dataCache = createDataCache()
	local dataResolver = createDataResolver({
		cache = dataCache,
		fetchFn = function(_)
			return Promise.resolve({})
		end,
	})

	local function getNormalizedMarketplaceBundleInfo(p: string)
		local cachedItem = dataResolver.getCachedItem(p)
		return {
			data = function(p)
				local data = cachedItem.data(p)
				if data then
					return normalizeBundle(data) -- inferred equivalent call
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
		getMarketplaceBundleInfo = dataResolver.getCachedItem,
		getMarketplaceBundleInfos = dataResolver.getCachedItems,
		getNormalizedMarketplaceBundleInfo = getNormalizedMarketplaceBundleInfo,
		getCreatingUniverseId = getCreatingUniverseId,
		updateMarketplaceBundleInfo = dataCache.updateItem,
		updateMarketplaceBundleInfos = dataCache.updateItems,

		clear = dataCache.clear,
		dispose = dataCache.dispose,
	}
end

return createMarketplaceBundleStore