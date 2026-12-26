local HttpService = game:GetService("HttpService")

local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Cryo = require(parent.Cryo)
local HttpClient = require(parent.HttpClient)

local FFlagBuildExperienceAnalyticsBreakdowns = require(DataHydration.CreatorAnalytics.FFlagBuildExperienceAnalyticsBreakdowns)

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)

local fetchResourceMetric = require(script.Parent.fetchResourceMetric)
local fetchMetricMetadata = require(script.Parent.fetchMetricMetadata)
local CreatorAnalyticsStoreTypes = require(script.Parent.CreatorAnalyticsStoreTypes)

local function encodeFilters(filters)
	local sorted = Cryo.List.sort(filters, function(a, b): boolean
		if a.dimension ~= b.dimension then
			return a.dimension < b.dimension
		end

		return a.operation < b.operation
	end)

	local filters2 = {}

	for _, v in sorted do
		table.insert(filters2, { v.dimension, Cryo.List.sort(v.values), v.operation })
	end

	return filters2
end

local function decodeFilters(items)
	local filters = {}
	for _, item in items do
		table.insert(filters, { dimension = item[1], values = item[2], operation = item[3] })
	end

	return filters
end

local function encodeBreakdowns(breakdowns)
	local breakdowns2 = {}
	for _, breakdown in breakdowns do
		table.insert(breakdowns2, { breakdown.dimensions })
	end

	return breakdowns2
end

local function decodeBreakdowns(items)
	local breakdowns = {}
	for _, dimensions in items do
		table.insert(breakdowns, { dimensions = dimensions[1] })
	end

	return breakdowns
end

local function paramsKey(metricParams): string
	local value = {
		metricParams.resourceType,
		metricParams.resourceId,
		metricParams.metric,
		metricParams.granularity,
		metricParams.lookbackSeconds,
		metricParams.endTime,
		encodeFilters(metricParams.filters or {}),
		encodeBreakdowns(metricParams.breakdowns or {}),
		metricParams.includeAdvancedFields,
		metricParams.analyticsKey,
	}
	return HttpService:JSONEncode(value)
end

local function paramsFromKey(json: string)
	local decoded = HttpService:JSONDecode(json)
	return {
		resourceType = decoded[1],
		resourceId = decoded[2],
		metric = decoded[3],
		granularity = decoded[4],
		lookbackSeconds = decoded[5],
		endTime = decoded[6],
		filters = if decoded[7] then decodeFilters(decoded[7]) else nil,
		breakdowns = if decoded[8] then decodeBreakdowns(decoded[8]) else nil,
		includeAdvancedFields = decoded[9],
		analyticsKey = decoded[10],
	}
end

local function toCachedUniverseMetricParams(data)
	return {
		resourceType = CreatorAnalyticsStoreTypes.ResourceType.Universe,
		resourceId = tostring(data.universeId),
		metric = data.metric,
		granularity = data.granularity,
		lookbackSeconds = data.lookbackSeconds,
		endTime = data.endTime,
		filters = if FFlagBuildExperienceAnalyticsBreakdowns then data.filters else nil,
		breakdowns = if FFlagBuildExperienceAnalyticsBreakdowns then data.breakdowns else nil,
		includeAdvancedFields = FFlagBuildExperienceAnalyticsBreakdowns,
		analyticsKey = "build-experience.experience-analytics-metric",
	}
end

local function toCachedResourceMetricParams(data)
	return {
		resourceType = data.resourceType,
		resourceId = data.resourceId,
		metric = data.metric,
		granularity = data.granularity,
		lookbackSeconds = data.lookbackSeconds,
		endTime = data.endTime,
		filters = data.filters,
		breakdowns = data.breakdowns,
		includeAdvancedFields = true,
		analyticsKey = "data-hydration.resource-analytics-metric",
	}
end

local function metricsKey(p): string
	local clone = table.clone(p)
	table.sort(clone)
	return HttpService:JSONEncode(clone)
end

local function createCreatorAnalyticsStore(options)
	local options2 = options or {}

	local set = {}
	local function trackPoll(object) -- 2 equivalent calls inferred from this helper
		set[object] = true
		object:finally(function()
			set[object] = nil
		end)
		return object
	end

	local dataResolver = createDataResolver({
		cache = createDataCache(options2.seriesTtlSeconds or 86400, options2.failedTtlSeconds),
		supportsMultiGet = false,

		fetchFn = function(json: string, _)
			local result = paramsFromKey(json)
			local resourceMetric = fetchResourceMetric(result, {
				network = options2.network,
				baseUrl = options2.baseUrl,
				delay = options2.delay,
				includeAdvancedFields = result.includeAdvancedFields,
				analyticsKey = result.analyticsKey,
			})

			trackPoll(resourceMetric) -- inferred equivalent call
			return resourceMetric
		end,
	})

	local function getAndFetchResourceMetric(data)
		local fetchItem = dataResolver.getAndFetchItem(paramsKey(toCachedResourceMetricParams(data)))
		return fetchItem
	end

	local function getAndFetchMetric(data)
		local fetchItem = dataResolver.getAndFetchItem(paramsKey(toCachedUniverseMetricParams(data)))
		return fetchItem
	end

	local function refetchResourceMetric(data)
		dataResolver.fetchItem(paramsKey(toCachedResourceMetricParams(data)))
	end

	local function refetchMetric(data)
		dataResolver.fetchItem(paramsKey(toCachedUniverseMetricParams(data)))
	end

	local dataResolver2 = createDataResolver({
		cache = createDataCache(options2.metadataTtlSeconds or 600, options2.failedTtlSeconds),
		supportsMultiGet = false,

		fetchFn = function(json: string, _)
			local metricMetadata = fetchMetricMetadata(HttpService:JSONDecode(json), {
				network = options2.network,
				baseUrl = options2.baseUrl,
				delay = options2.delay,
			})
			trackPoll(metricMetadata) -- inferred equivalent call
			return metricMetadata
		end,
	})

	local function getAndFetchMetricMetadata(path)
		local fetchItem = dataResolver2.getAndFetchItem(metricsKey(path))
		return fetchItem
	end

	local function dispose()
		local keys = {}
		for key in set do
			table.insert(keys, key)
		end
		set = {}
		for _, key in keys do
			key:cancel()
		end
		dataResolver.dispose()
		dataResolver2.dispose()
	end

	return {
		getAndFetchResourceMetric = getAndFetchResourceMetric,
		refetchResourceMetric = refetchResourceMetric,
		getAndFetchMetric = getAndFetchMetric,
		refetchMetric = refetchMetric,
		getAndFetchMetricMetadata = getAndFetchMetricMetadata,
		dispose = dispose,
	}
end

return createCreatorAnalyticsStore