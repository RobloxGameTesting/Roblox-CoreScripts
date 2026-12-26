local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local Http = require(parent.Http)

local ProfileInsightsStoreTypes = require(script.Parent.Parent.ProfileInsightsStoreTypes)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

return function(params, network)
	local fetched = fetch({
		method = "POST",
		url = `{Http.Url.APIS_URL}profile-insights-api/v1/multiProfileInsights`,
		body = {
			userIds = params.userIds,
			count = params.count,
			rankingStrategy = params.rankingStrategy,
		},
		network = network,
		analyticsKey = "profile-insights.multi-profile-insights",
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end