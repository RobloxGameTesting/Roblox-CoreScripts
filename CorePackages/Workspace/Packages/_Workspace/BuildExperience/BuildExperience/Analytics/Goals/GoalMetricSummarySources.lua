local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAnalytics = require(parent.DataHydration.CreatorAnalytics)
local deriveMetricSummary = require(BuildExperience.Analytics.deriveMetricSummary)
local GoalTypes = require(BuildExperience.Analytics.Goals.GoalTypes)

local MetricGranularity = CreatorAnalytics.MetricGranularity

local function summary(data)
	return {
		query = {
			metric = data.metric,
			lookbackWindows = 2,
			endOffsetDays = data.endOffsetDays,
			filters = data.filters,
		},
		derive = function(a, b)
			local metricSummary = deriveMetricSummary(a, b)

			if not metricSummary.hasData or metricSummary.latest == nil then
				return nil
			end

			return {
				kind = "number",
				value = metricSummary.latest,
				trendPct = metricSummary.trendPct,
				priorValue = metricSummary.priorValue,
			}
		end,
	}
end

local function topBreakdown(data)
	local dimension = data.dimension

	return {
		query = {
			metric = data.metric,
			granularity = MetricGranularity.None,
			lookbackWindows = 1,
			filters = data.filters,
			breakdowns = { { dimensions = { dimension } } },
		},
		derive = function(p, _)
			local values = p.values or {}

			local breakdown
			local maxSum = -math.huge
			for _, value in values do
				for _, breakdownValue in value.breakdownValues do
					if breakdownValue.dimension == dimension then
						local sum = 0
						for _, dataPoint in value.dataPoints do
							sum += dataPoint.value
						end

						if not (sum >= maxSum) then
							break
						end
						maxSum = sum
						breakdown = breakdownValue
						break
					end
				end
			end

			if breakdown == nil then
				return nil
			end

			return { kind = "breakdown", metric = data.metric, breakdown = breakdown }
		end,
	}
end

local function retentionRatio(p, durationSeconds: number, p2: number, p3: number)
	local sum
	local sum2
	local values = p.values or {}
	for _, value in values do
		local breakdownValue = value.breakdownValues[1]
		if breakdownValue == nil or breakdownValue.dimension ~= "SessionTimeBucket" then
			continue
		end
		local value2 = tonumber(breakdownValue.value)
		if value2 ~= 0 and value2 ~= durationSeconds then
			continue
		end
		for _, dataPoint in value.dataPoints do
			local dateTime = DateTime.fromIsoDate(dataPoint.time)
			if dateTime == nil or dateTime.UnixTimestamp <= p2 or p3 < dateTime.UnixTimestamp then
				continue
			end

			if value2 == 0 then
				sum = (sum or 0) + dataPoint.value
			end
			if value2 == durationSeconds then
				sum2 = (sum2 or 0) + dataPoint.value
			end
		end
	end
	if sum == nil or sum <= 0 or sum2 == nil then
		return nil
	end
	return sum2 / sum
end

local function firstSessionRetention(p)
	local durationSeconds = p.durationSeconds

	return {
		query = {
			metric = CreatorAnalytics.MetricId.TotalSessionsEndedInBucket,
			granularity = MetricGranularity.OneDay,
			lookbackWindows = 2,
			breakdowns = { { dimensions = { "SessionTimeBucket" } } },
			filters = {
				{
					dimension = "SessionTimeBucket",
					operation = "Equals",
					values = { "0", tostring(durationSeconds) },
				},
			},
		},
		derive = function(p, p2)
			local difference = p2.endUnix - p2.lookbackSeconds
			local value = retentionRatio(p, durationSeconds, difference, p2.endUnix)
			if value == nil then
				return nil
			end

			local priorValue = retentionRatio(p, durationSeconds, difference - p2.lookbackSeconds, difference)
			return {
				kind = "number",
				value = value,
				priorValue = priorValue,
				trendPct = if priorValue ~= nil and priorValue > 0 then (value - priorValue) / priorValue else nil,
			}
		end,
	}
end

return {
	summary = summary,
	topBreakdown = topBreakdown,
	firstSessionRetention = firstSessionRetention,
}