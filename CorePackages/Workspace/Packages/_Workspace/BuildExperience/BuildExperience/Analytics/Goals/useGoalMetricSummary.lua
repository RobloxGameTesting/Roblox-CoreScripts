local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local CreatorAnalytics = require(parent.DataHydration.CreatorAnalytics)
local getCreatorAnalyticsStore = CreatorAnalytics.getCreatorAnalyticsStore
local DataStatus = CreatorAnalytics.DataStatus
local AnalyticsWindow = require(BuildExperience.Analytics.AnalyticsWindow)
local GoalTypes = require(BuildExperience.Analytics.Goals.GoalTypes)
local FFlagBuildAnalyticsGoals = require(BuildExperience.Flags.FFlagBuildAnalyticsGoals)

local function toParams(universeId: number, query, p, p2: string)
	local endTime = p2
	local endOffsetDays = query.endOffsetDays
	if endOffsetDays ~= nil then
		local dateTime = DateTime.fromIsoDate(p2)
		if dateTime ~= nil then
			endTime = os.date("!%Y-%m-%dT%H:%M:%SZ", dateTime.UnixTimestamp - endOffsetDays * 86400)
		end
	end

	local lookbackSeconds = p.lookbackSeconds * (query.lookbackWindows or 1)
	if FFlagBuildAnalyticsGoals and query.metric == CreatorAnalytics.MetricId.TotalSessionsEndedInBucket then
		lookbackSeconds -= 86400
	end
	return {
		universeId = universeId,
		metric = query.metric,
		granularity = query.granularity or p.granularity,
		lookbackSeconds = lookbackSeconds,
		endTime = endTime,
		filters = query.filters,
		breakdowns = query.breakdowns,
	}
end

local function useGoalMetricSummary(universeId: number, p, p2, p3: string?)
	local query = p.query

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if p3 == nil then
				return {
					series = nil,
					status = DataStatus.NotReady,
				}
			end
			local creatorAnalyticsStore = getCreatorAnalyticsStore(p)
			local fetchMetric = creatorAnalyticsStore.getAndFetchMetric(toParams(universeId, query, p2, p3))
			return {
				series = fetchMetric.data(p),
				status = fetchMetric.status(p),
			}
		end)
	end, { universeId, query, p2, p3 })

	local signalState = SignalsReact.useSignalState(computed)

	local value = React.useMemo(function()
		if signalState.series == nil or p3 == nil then
			return nil
		end

		local dateTime = DateTime.fromIsoDate(p3)
		if not dateTime then
			return nil
		end

		return p.derive(signalState.series, {
			lookbackSeconds = p2.lookbackSeconds,
			endUnix = dateTime.UnixTimestamp - (query.endOffsetDays or 0) * 86400,
		})
	end, { signalState.series, p, query, p2, p3 })

	return {
		status = signalState.status,
		value = value,
	}
end

return useGoalMetricSummary