local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local getCreatorAnalyticsStore = require(parent.DataHydration.CreatorAnalytics).getCreatorAnalyticsStore

local CreatorAnalytics = require(parent.DataHydration.CreatorAnalytics)
local DataStatus = CreatorAnalytics.DataStatus
local AnalyticsMetric = require(BuildExperience.Analytics.AnalyticsMetric)
local AnalyticsWindow = require(BuildExperience.Analytics.AnalyticsWindow)
local getMetricQueryParams = require(BuildExperience.Analytics.getMetricQueryParams)
local deriveMetricSummary = require(BuildExperience.Analytics.deriveMetricSummary)

local FFlagBuildAnalyticsCreatorHubWindowFix = require(BuildExperience.Flags.FFlagBuildAnalyticsCreatorHubWindowFix)

local function useExperienceMetricSeries(p: number, p2, p3, p4: string?, value: number?)
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p5)
			if p4 == nil then
				return {
					series = nil,
					status = DataStatus.NotReady,
				}
			end
			local metricQueryParams = getMetricQueryParams(p, p2, p3, p4)
			local creatorAnalyticsStore = getCreatorAnalyticsStore(p5)
			local fetchMetric = creatorAnalyticsStore.getAndFetchMetric(metricQueryParams)
			return {
				series = fetchMetric.data(p5),
				status = fetchMetric.status(p5),
			}
		end)
	end, { p, p2, p3, p4 })
	local signalState = SignalsReact.useSignalState(computed)

	local duration = value or 600
	React.useEffect(function()
		if not FFlagBuildAnalyticsCreatorHubWindowFix then
			return
		end
		if p4 == nil then
			return
		end
		local metricQueryParams = getMetricQueryParams(p, p2, p3, p4)
		local thread
		local function scheduleRefresh() -- 1 equivalent call inferred from this helper
			thread = task.delay(duration, function()
				getCreatorAnalyticsStore(false).refetchMetric(metricQueryParams)
				scheduleRefresh()
			end)
		end
		scheduleRefresh() -- inferred equivalent call
		return function()
			if thread ~= nil then
				task.cancel(thread)
			end
		end
	end, { p, p2, p3, p4, duration })

	local metricSummary = React.useMemo(function()
		local v
		if p4 ~= nil then
			local dateTime = DateTime.fromIsoDate(p4)
			if dateTime ~= nil then
				v = { lookbackSeconds = p3.lookbackSeconds, endUnix = dateTime.UnixTimestamp }
			end
		end
		return deriveMetricSummary(signalState.series, v)
	end, { signalState.series, p3, p4 })

	return {
		series = signalState.series,
		status = signalState.status,
		hasData = metricSummary.hasData,
		latest = metricSummary.latest,
		trendPct = metricSummary.trendPct,
		priorValue = metricSummary.priorValue,
	}
end

return useExperienceMetricSeries