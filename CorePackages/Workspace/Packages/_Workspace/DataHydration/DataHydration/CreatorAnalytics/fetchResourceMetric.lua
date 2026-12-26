local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Promise = require(parent.Promise)
local HttpClient = require(parent.HttpClient)
local UrlBuilder = require(parent.UrlBuilder)
local UrlBase = UrlBuilder.UrlBase

local FFlagBuildExperienceAnalyticsBreakdowns = require(DataHydration.CreatorAnalytics.FFlagBuildExperienceAnalyticsBreakdowns)

local pollAnalyticsOperation = require(script.Parent.pollAnalyticsOperation)
local CreatorAnalyticsStoreTypes = require(script.Parent.CreatorAnalyticsStoreTypes)

local MetricGranularity = CreatorAnalyticsStoreTypes.MetricGranularity
local FilterOperation = CreatorAnalyticsStoreTypes.FilterOperation

local granularities = {
	[MetricGranularity.OneMinute] = "METRIC_GRANULARITY_ONE_MINUTE",
	[MetricGranularity.HalfHour] = "METRIC_GRANULARITY_HALF_HOUR",
	[MetricGranularity.OneHour] = "METRIC_GRANULARITY_ONE_HOUR",
	[MetricGranularity.OneDay] = "METRIC_GRANULARITY_ONE_DAY",
	[MetricGranularity.OneWeek] = "METRIC_GRANULARITY_ONE_WEEK",
	[MetricGranularity.OneMonth] = "METRIC_GRANULARITY_ONE_MONTH",
	[MetricGranularity.None] = "METRIC_GRANULARITY_NONE",
}

local operations = {
	[FilterOperation.Contains] = "FILTER_OPERATION_CONTAINS",
	[FilterOperation.NotContains] = "FILTER_OPERATION_NOT_CONTAINS",
	[FilterOperation.GreaterThan] = "FILTER_OPERATION_GT",
	[FilterOperation.GreaterThanOrEqual] = "FILTER_OPERATION_GTE",
	[FilterOperation.LessThan] = "FILTER_OPERATION_LT",
	[FilterOperation.LessThanOrEqual] = "FILTER_OPERATION_LTE",
	[FilterOperation.Match] = "FILTER_OPERATION_MATCH",
	[FilterOperation.Equals] = "FILTER_OPERATION_EQUALS",
	[FilterOperation.NotEqual] = "FILTER_OPERATION_NOT_EQUAL",
}

local function toRfc3339(time: number) -- 2 equivalent calls inferred from this helper
	return os.date("!%Y-%m-%dT%H:%M:%SZ", time)
end

local function toSeries(p, granularity, flag: boolean)
	if p.queryResult == nil then
		error({ errorMessage = "analytics metric response missing queryResult" })
	end
	local values = p.queryResult.values
	local value = if values ~= nil then values[1] else nil
	local dataPoints = if value ~= nil then value.dataPoints else nil

	local values2
	if flag then
		local list = {}
		if values ~= nil then
			for _, value2 in values do
				table.insert(list, {
					breakdownValues = value2.breakdownValue or {},
					dataPoints = value2.dataPoints or {},
				})
			end
		end
		values2 = list
	end

	return {
		dataPoints = dataPoints or {},
		granularity = granularity,
		values = values2,
	}
end

local function fetchResourceMetric(data, options)
	local options2 = options or {}
	local baseUrl = options2.baseUrl or UrlBase.APIS

	local hasResourceType = data.resourceType ~= nil
	local resourceType = if hasResourceType then data.resourceType else "RESOURCE_TYPE_UNIVERSE"
	local id = if hasResourceType then data.resourceId else tostring(data.universeId)
	local filters = data.filters
	local breakdowns = data.breakdowns
	local v = if options2.includeAdvancedFields ~= nil
		then options2.includeAdvancedFields
		else hasResourceType or FFlagBuildExperienceAnalyticsBreakdowns

	local dateTime = DateTime.fromIsoDate(data.endTime)
	if dateTime == nil then
		return Promise.reject({
			errorMessage = "invalid endTime for analytics metric query: " .. tostring(data.endTime),
		})
	end
	local unixTimestamp = dateTime.UnixTimestamp

	local query = {
		resourceType = resourceType,
		resourceId = id,
		metric = data.metric,
		granularity = granularities[data.granularity] or data.granularity,
		startTime = toRfc3339(unixTimestamp - data.lookbackSeconds), -- inferred equivalent call
		endTime = toRfc3339(unixTimestamp + 86400), -- inferred equivalent call
	}

	if v then
		if filters ~= nil and #filters > 0 then
			local filter = {}
			for _, filter2 in filters do
				table.insert(filter, {
					dimension = filter2.dimension,
					values = filter2.values,
					operation = operations[filter2.operation] or filter2.operation,
				})
			end
			query.filter = filter
		end

		if breakdowns ~= nil and #breakdowns > 0 then
			local breakdown = {}
			for _, breakdown2 in breakdowns do
				table.insert(breakdown, { dimensions = breakdown2.dimensions })
			end
			query.breakdown = breakdown
		end
	end

	local url = baseUrl .. "/analytics-query-gateway/v1/metrics/resource/" .. resourceType .. "/id/" .. id
	return pollAnalyticsOperation({
		network = options2.network,
		url = url,
		body = { query = query },

		analyticsKey = options2.analyticsKey
			or hasResourceType and "data-hydration.resource-analytics-metric"
			or "build-experience.experience-analytics-metric",

		mapResult = function(p)
			return toSeries(p, data.granularity, v)
		end,
		timeoutMessage = "analytics metric query did not complete after polling",
		delay = options2.delay,
	})
end

return fetchResourceMetric