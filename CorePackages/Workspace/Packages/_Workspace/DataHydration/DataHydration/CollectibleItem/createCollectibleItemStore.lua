local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent
local Promise = require(parent.Promise)

local createDataCache = require(DataHydration.createDataCache)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local CollectibleItemStoreTypes = require(script.Parent.CollectibleItemStoreTypes)
local createDataResolver = require(DataHydration.createDataResolver)

local function normalizeCreator(creator)
	return {
		id = creator.id,
		name = creator.name,
		type = creator.type,
		targetId = if creator.targetId ~= nil then creator.targetId else creator.target_id,
		hasVerifiedBadge =
			if creator.hasVerifiedBadge ~= nil then creator.hasVerifiedBadge else creator.has_verified_badge,
	}
end

local function normalizeExperiences(experiences)
	if not experiences then
		return nil
	end
	local result = table.create(#experiences)
	for _, experience in experiences do
		table.insert(result, {
			id = experience.id,
			name = experience.name,
			detailPageLink =
				if experience.detailPageLink ~= nil then experience.detailPageLink else experience.detail_page_link,
		})
	end
	return result
end

local function normalizeCollectibleItem(data) -- 1 equivalent call inferred from this helper
	if not data.creator and not data.experiences then
		return data
	end
	local clone = table.clone(data)
	if data.creator then
		clone.creator = normalizeCreator(data.creator)
	end
	if data.experiences then
		clone.experiences = normalizeExperiences(data.experiences)
	end
	return clone
end

local function createCollectibleItemStore()
	local dataCache = createDataCache()
	local dataResolver = createDataResolver({
		cache = dataCache,
		fetchFn = function(_)
			return Promise.resolve({})
		end,
	})

	local function getNormalizedCollectibleItemInfo(p: string)
		local cachedItem = dataResolver.getCachedItem(p)
		return {
			data = function(p)
				local data = cachedItem.data(p)
				if data then
					return normalizeCollectibleItem(data) -- inferred equivalent call
				end
				return nil
			end,
			status = cachedItem.status,
		}
	end

	return {
		getCollectibleItemInfo = dataResolver.getCachedItem,
		getCollectibleItemInfos = dataResolver.getCachedItems,
		getNormalizedCollectibleItemInfo = getNormalizedCollectibleItemInfo,
		updateCollectibleItemInfo = dataCache.updateItem,
		updateCollectibleItemInfos = dataCache.updateItems,

		clear = dataCache.clear,
		dispose = dataCache.dispose,
	}
end

return createCollectibleItemStore