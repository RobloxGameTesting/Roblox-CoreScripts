local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local Promise = require(parent.Promise)
local UrlBase = require(parent.UrlBuilder).UrlBase

local pollAnalyticsOperation = require(DataHydration.pollAnalyticsOperation)
local CampaignStatsTypes = require(script.Parent.CampaignStatsTypes)
local CampaignStatsConstants = require(script.Parent.CampaignStatsConstants)

local WINDOW_DAYS = CampaignStatsConstants.WINDOW_DAYS

local FetchCampaignStats = {}

local function sumByCampaign(queryResult)
	local result = {}
	if queryResult == nil or queryResult.values == nil then
		return result
	end
	for _, value in queryResult.values do
		local value2
		if value.breakdownValue ~= nil then
			for _, v in value.breakdownValue do
				if v.dimension == "CampaignId" then
					value2 = v.value
					break
				end
			end
		end
		if value2 == nil or value2 == "RAQI_RESERVED_DIMENSION_VALUES_NO_VALUE" then
			continue
		end
		local sum = 0
		if value.dataPoints ~= nil then
			for _, dataPoint in value.dataPoints do
				sum += dataPoint.value or 0
			end
		end
		result[value2] = (result[value2] or 0) + sum
	end
	return result
end

local function queryMetricByCampaign(metric: string, resourceId: number, data, options)
	local baseUrl = options.baseUrl or UrlBase.APIS
	local url = ("%s/analytics-query-gateway/v1/metrics/resource/%s/id/%d"):format(
		baseUrl,
		"RESOURCE_TYPE_UNIVERSE",
		resourceId
	)
	local body = {
		resourceType = "RESOURCE_TYPE_UNIVERSE",
		resourceId = tostring(resourceId),
		query = {
			metric = metric,
			granularity = "METRIC_GRANULARITY_NONE",
			startTime = data.startIso,

			endTime = data.queryEndIso,
			breakdown = { { dimensions = { "CampaignId" } } },
			filter = {
				{
					dimension = "AttributionDateHour",
					operation = "FILTER_OPERATION_GTE",
					values = { tostring(data.startMs) },
				},
				{
					dimension = "AttributionDateHour",
					operation = "FILTER_OPERATION_LT",
					values = { tostring(data.endMs) },
				},
			},
		},
	}

	return pollAnalyticsOperation({
		network = options.network,
		url = url,
		body = body,
		analyticsKey = "ads-campaign-stats.query",
		mapResult = function(p)
			return sumByCampaign(p.queryResult)
		end,
		timeoutMessage = "analytics-query-gateway: campaign stats query did not complete",
	})
end

local function captureMetricOutcome(metricByCampaign) -- 3 equivalent calls inferred from this helper
	return metricByCampaign:andThen(function(value)
		return {
			succeeded = true,
			value = value,
		}
	end, function(_)
		return {
			succeeded = false,
			value = {},
		}
	end)
end

function FetchCampaignStats.fetchCampaignStats(resourceId: number, options)
	local options2 = options or {}
	local v = if options2.nowMs ~= nil then options2.nowMs else DateTime.now().UnixTimestampMillis

	local endMs = v - v % 3_600_000
	local startMs = endMs - WINDOW_DAYS * 86_400_000
	local data = {
		startMs = startMs,
		endMs = endMs,
		startIso = DateTime.fromUnixTimestampMillis(startMs):ToIsoDate(),
		queryEndIso = DateTime.fromUnixTimestampMillis(endMs + 2_592_000_000):ToIsoDate(),
	}

	return Promise.all({
		captureMetricOutcome(queryMetricByCampaign("AdsUANumPlaysDefaultViewByUniverse", resourceId, data, options2)), -- inferred equivalent call
		captureMetricOutcome(queryMetricByCampaign("AdsUANumClicksDefaultViewByUniverse", resourceId, data, options2)), -- inferred equivalent call
		captureMetricOutcome(queryMetricByCampaign( -- inferred equivalent call
			"AdsUANumImpressionsDefaultViewByUniverse",
			resourceId,
			data,
			options2
		)),
		captureMetricOutcome(queryMetricByCampaign("AdsUAPlaytimeDefaultViewByUniverse", resourceId, data, options2)),
	}):andThen(function(list)
		local item = list[1]
		local item2 = list[2]
		local item3 = list[3]
		local item4 = list[4]

		local byCampaign = {}
		local function entryFor(key: string) -- 4 equivalent calls inferred from this helper
			local v = byCampaign[key]
			if v == nil then
				v = { plays = 0, adClicks = 0, adViews = 0, playtimeSeconds = 0 }
				byCampaign[key] = v
			end
			return v
		end
		for k, plays in item.value do
			entryFor(k).plays = plays -- inferred equivalent call
		end
		for k, adClicks in item2.value do
			entryFor(k).adClicks = adClicks -- inferred equivalent call
		end
		for k, adViews in item3.value do
			entryFor(k).adViews = adViews -- inferred equivalent call
		end
		for k, playtimeSeconds in item4.value do
			entryFor(k).playtimeSeconds = playtimeSeconds -- inferred equivalent call
		end
		return {
			byCampaign = byCampaign,
			failedMetrics = {
				plays = not item.succeeded,
				adClicks = not item2.succeeded,
				adViews = not item3.succeeded,
				playtimeSeconds = not item4.succeeded,
			},
		}
	end)
end

return FetchCampaignStats