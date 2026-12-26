local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)

local fetchCreatorGroups = require(script.Parent.fetchCreatorGroups)
local CreatorGroupsStoreTypes = require(script.Parent.CreatorGroupsStoreTypes)

local function createCreatorGroupsStore(options)
	local options2 = options or {}

	local dataResolver = createDataResolver({
		cache = createDataCache(),
		supportsMultiGet = false,
		replaceItems = true,

		fetchFn = function(p: string, _)
			return fetchCreatorGroups(p, { network = options2.network, baseUrl = options2.baseUrl })
		end,
	})

	return {
		getGroups = function(p)
			return dataResolver.getCachedItem(p)
		end,
		fetchGroups = function(p)
			return dataResolver.fetchItem(p)
		end,
		getAndFetchGroups = function(p)
			return dataResolver.getAndFetchItem(p)
		end,
		clear = dataResolver.clear,
		dispose = dataResolver.dispose,
	}
end

return createCreatorGroupsStore