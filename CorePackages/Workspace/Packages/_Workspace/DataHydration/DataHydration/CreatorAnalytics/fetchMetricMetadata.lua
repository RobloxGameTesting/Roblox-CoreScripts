local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local UrlBuilder = require(parent.UrlBuilder)
local UrlBase = UrlBuilder.UrlBase

local pollAnalyticsOperation = require(script.Parent.pollAnalyticsOperation)
local CreatorAnalyticsStoreTypes = require(script.Parent.CreatorAnalyticsStoreTypes)

local function toMap(p)
	if p.metricMetadataResult == nil then
		error({ errorMessage = "analytics metadata response missing metricMetadataResult" })
	end
	local metadata = p.metricMetadataResult.metadata
	local latestAvailableTimesByMetric = {}
	if metadata ~= nil then
		for _, value in metadata do
			if value.metric ~= nil and value.latestAvailableTime ~= nil then
				latestAvailableTimesByMetric[value.metric] = value.latestAvailableTime
			end
		end
	end
	return latestAvailableTimesByMetric
end

local function fetchMetricMetadata(metrics, options)
	local options2 = options or {}
	local url = (options2.baseUrl or UrlBase.APIS) .. "/analytics-query-gateway/v1/metrics/metadata"
	return pollAnalyticsOperation({
		network = options2.network,
		url = url,
		body = {
			query = { metrics = metrics },
		},
		analyticsKey = "build-experience.experience-analytics-metadata",

		mapResult = toMap,
		timeoutMessage = "analytics metadata query did not complete after polling",
		delay = options2.delay,
	})
end

return fetchMetricMetadata