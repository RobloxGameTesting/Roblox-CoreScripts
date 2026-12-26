local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local MomentsStoreTypes = require(script.Parent.MomentsStoreTypes)
local requestsFetchShareLink = require(script.Parent.Requests.fetchShareLink)

local function shouldRefreshCachedShareLink(p: string?): boolean
	return p == nil
end

local function createMomentsShareLinkStore(options)
	local options2 = options or {}

	local descriptions = {}
	local titles = {}
	local feedItemIds = {}
	local dataResolver = createDataResolver({
		cache = createDataCache(),
		supportsMultiGet = false,
		replaceItems = true,

		fetchFn = function(momentId: string, _)
			return HttpClient.asPromise(requestsFetchShareLink({
				momentId = momentId,
				feedItemId = feedItemIds[momentId],
				description = descriptions[momentId],
				title = titles[momentId],
			}, options2.network))
		end,
	})

	local function setRequestParams(key: string, description: string?, title: string?, feedItemId: string?): string -- 2 equivalent calls inferred from this helper
		descriptions[key] = description
		titles[key] = title
		feedItemIds[key] = feedItemId
		return key
	end

	local function getCachedShareLink(p: string)
		return dataResolver.getCachedItem(p)
	end

	local function fetchShareLink(p: string, description: string?, title: string?, feedItemId: string?)
		return dataResolver.fetchItem(setRequestParams(p, description, title, feedItemId)) -- inferred equivalent call
	end

	local function getAndFetchShareLink(p: string, description: string?, title: string?, feedItemId: string?)
		return dataResolver.getAndFetchItem(
			setRequestParams(p, description, title, feedItemId), -- inferred equivalent call
			shouldRefreshCachedShareLink
		)
	end

	local function clear()
		descriptions = {}
		titles = {}
		feedItemIds = {}
		dataResolver.clear()
	end

	local function dispose()
		descriptions = {}
		titles = {}
		feedItemIds = {}
		dataResolver.dispose()
	end

	return {
		getCachedShareLink = getCachedShareLink,
		fetchShareLink = fetchShareLink,
		getAndFetchShareLink = getAndFetchShareLink,
		clear = clear,
		dispose = dispose,
	}
end

return createMomentsShareLinkStore