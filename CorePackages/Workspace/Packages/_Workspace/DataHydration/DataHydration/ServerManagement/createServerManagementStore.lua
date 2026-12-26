local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)

local createSingleEntityResolver = require(DataHydration.createSingleEntityResolver)

local fetchServerManagement = require(script.Parent.fetchServerManagement)
local ServerManagementStoreTypes = require(script.Parent.ServerManagementStoreTypes)

local function createServerManagementStore(options)
	local options2 = options or {}
	local v = { network = options2.network, baseUrl = options2.baseUrl }

	local singleEntityResolver = createSingleEntityResolver(function(p: number)
		return fetchServerManagement.fetchListRestartStatuses(p, v)
	end)
	local singleEntityResolver2 = createSingleEntityResolver(function(p: number)
		return fetchServerManagement.fetchForecastRestart(p, v)
	end)

	local function launchRestart(p: number, p2)
		return fetchServerManagement.launchRestart(p, p2, v):andThen(function(p3)
			singleEntityResolver.fetch(p)
			return p3
		end)
	end

	local function clear()
		singleEntityResolver.clear()
		singleEntityResolver2.clear()
	end

	local function dispose()
		singleEntityResolver.dispose()
		singleEntityResolver2.dispose()
	end

	return {
		getRestartStatuses = singleEntityResolver.get,
		fetchRestartStatuses = singleEntityResolver.fetch,
		getAndFetchRestartStatuses = singleEntityResolver.getAndFetch,

		getForecast = singleEntityResolver2.get,
		fetchForecast = singleEntityResolver2.fetch,
		getAndFetchForecast = singleEntityResolver2.getAndFetch,

		launchRestart = launchRestart,
		clear = clear,
		dispose = dispose,
	}
end

return createServerManagementStore