local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local fetchShareLinkMetadata = require(script.Parent.fetchShareLinkMetadata)
local ShareLinkMetadataStoreTypes = require(script.Parent.ShareLinkMetadataStoreTypes)

local function createShareLinkMetadataStore(options)
	local options2 = options or {}
	local linkTypes = {}

	local dataResolver = createDataResolver({
		cache = createDataCache(options2.ttlSeconds, options2.failedTtlSeconds),
		supportsMultiGet = false,
		replaceItems = true,

		logError = options2.logError,
		fetchFn = function(key: string, _)
			local linkType = linkTypes[key]
			if linkType == nil then
				error(`Missing link type for {key}`)
			end
			return fetchShareLinkMetadata(key, linkType, {
				network = options2.network,
				baseUrl = options2.baseUrl,
			})
		end,
	})

	local function setLinkType(key: string, linkType: string): string -- 2 equivalent calls inferred from this helper
		linkTypes[key] = linkType
		return key
	end

	local function clear()
		linkTypes = {}
		dataResolver.clear()
	end

	local function dispose()
		linkTypes = {}
		dataResolver.dispose()
	end

	return {
		getShareLinkMetadata = dataResolver.getCachedItem,
		fetchShareLinkMetadata = function(p, linkType)
			return dataResolver.fetchItem(setLinkType(p, linkType)) -- inferred equivalent call
		end,
		getAndFetchShareLinkMetadata = function(p, linkType)
			return dataResolver.getAndFetchItem(setLinkType(p, linkType)) -- inferred equivalent call
		end,
		clear = clear,
		dispose = dispose,
	}
end

return createShareLinkMetadataStore