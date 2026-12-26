local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local UrlBase = require(parent.UrlBuilder).UrlBase

local withCsrfRetry = require(DataHydration.withCsrfRetry)
local ServerManagementStoreTypes = require(script.Parent.ServerManagementStoreTypes)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local function resolveBase(options) -- 3 equivalent calls inferred from this helper
	local options2 = options or {}
	return options2.network, options2.baseUrl or UrlBase.APIS
end

local function resolveMutatingNetwork(options) -- 1 equivalent call inferred from this helper
	local options2 = options or {}
	return options2.network or withCsrfRetry(HttpClient.createRequestInternalNetwork())
end

local FetchServerManagement = {}

function FetchServerManagement.fetchListRestartStatuses(p: number, options)
	local base, v = resolveBase(options) -- inferred equivalent call
	local fetched = fetch({
		network = base,
		method = "GET",
		url = ("%s%s/universes/%d/restarts"):format(v, "/server-management/v1", p),
		analyticsKey = "server-management.list-restart-statuses",
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end

function FetchServerManagement.fetchForecastRestart(p: number, options)
	local base, v = resolveBase(options) -- inferred equivalent call
	local fetched = fetch({
		network = base,
		method = "GET",
		url = ("%s%s/universes/%d/restarts:forecast"):format(v, "/server-management/v1", p),
		analyticsKey = "server-management.forecast-restart",
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end

function FetchServerManagement.launchRestart(p: number, body, options)
	local _, v = resolveBase(options) -- inferred equivalent call
	local fetched = fetch({
		network = resolveMutatingNetwork(options), -- inferred equivalent call
		method = "POST",
		url = ("%s%s/universes/%d/restarts"):format(v, "/server-management/v1", p),
		body = body or {},
		analyticsKey = "server-management.launch-restart",
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end

return FetchServerManagement