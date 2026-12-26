local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAnalytics = require(parent.DataHydration.CreatorAnalytics)
local MetricGranularity = CreatorAnalytics.MetricGranularity
local fillMetricSeriesGaps = require(BuildExperience.Analytics.fillMetricSeriesGaps)

local v = {
	hasData = false,
	latest = nil,
	trendPct = 0,
	priorValue = nil,
}

local function deriveSimpleSummary(dataPoints)
	local clone = table.clone(dataPoints)
	table.sort(clone, function(a, b)
		return a.time < b.time
	end)

	local value = clone[1].value
	local latest = clone[#clone].value

	local trendPct = 0
	if value ~= nil and value ~= 0 then
		trendPct = (latest - value) / value
	end

	return {
		hasData = true,
		latest = latest,
		trendPct = trendPct,
		priorValue = nil,
	}
end

local function averageRange(dataPoints, start: number, limit: number) -- 2 equivalent calls inferred from this helper
	local v = limit - start + 1
	if v < 1 then
		return 0
	end
	local sum = 0
	for i = start, limit do
		sum += dataPoints[i].value
	end
	return sum / v
end

local function deriveMetricSummary(p, p2)
	local dataPoints = if p ~= nil then p.dataPoints else nil
	if dataPoints == nil or #dataPoints == 0 then
		return v
	end

	if p2 == nil or p ~= nil and p.granularity ~= MetricGranularity.OneDay then
		return deriveSimpleSummary(dataPoints)
	end

	local result = fillMetricSeriesGaps(p, {
		lookbackSeconds = p2.lookbackSeconds * 2,
		endUnix = p2.endUnix,
	})
	local dataPoints2 = if result ~= nil then result.dataPoints else dataPoints
	local len = #dataPoints2
	local halfLen = math.floor(len / 2)
	if halfLen < 1 then
		return deriveSimpleSummary(dataPoints)
	end
	local priorValue = averageRange(dataPoints2, 1, halfLen) -- inferred equivalent call
	local latest = averageRange(dataPoints2, len - halfLen + 1, len) -- inferred equivalent call

	local trendPct = 0
	if priorValue ~= 0 then
		trendPct = (latest - priorValue) / priorValue
	end

	return {
		hasData = true,
		latest = latest,
		trendPct = trendPct,
		priorValue = priorValue,
	}
end

return deriveMetricSummary