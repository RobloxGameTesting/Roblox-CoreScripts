local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)

local fetchRatingDisplay = require(script.Parent.fetchRatingDisplay)
local ExperienceGuidelinesStoreTypes = require(script.Parent.ExperienceGuidelinesStoreTypes)

local function toIds(list) -- 1 equivalent call inferred from this helper
	local texts = table.create(#list)
	for k, item in list do
		texts[k] = tostring(item)
	end
	return texts
end

local function createRatingDisplayResolver(p)
	local dataResolver = createDataResolver({
		cache = createDataCache(),
		queueProcessDelaySec = 0,
		replaceItems = true,
		ignoreResponsesAfterTimeout = true,

		fetchFn = function(items)
			local list = {}
			for k in items do
				table.insert(list, tonumber(k))
			end
			return fetchRatingDisplay.fetchBatchRatingDisplay(list, p)
		end,
	})

	return {
		getRatingDisplay = function(p: number)
			return (dataResolver.getCachedItem(tostring(p)))
		end,
		getAndFetchRatingDisplay = function(p: number)
			return (dataResolver.getAndFetchItem(tostring(p)))
		end,
		getAndFetchRatingDisplays = function(list)
			return dataResolver.getAndFetchItems(toIds(list)) -- inferred equivalent call
		end,
		fetchRatingDisplay = function(p: number)
			return (dataResolver.fetchItem(tostring(p)))
		end,
		getAccountResetGeneration = dataResolver.getAccountResetGeneration,
		clear = dataResolver.clear,
		dispose = dataResolver.dispose,
	}
end

return createRatingDisplayResolver