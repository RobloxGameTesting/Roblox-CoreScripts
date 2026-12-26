local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAnalytics = require(parent.DataHydration.CreatorAnalytics)
local MetricGranularity = CreatorAnalytics.MetricGranularity

local function toIsoDay(p: number) -- 1 equivalent call inferred from this helper
	return DateTime.fromUnixTimestamp(p):ToIsoDate()
end

local function fillMetricSeriesGaps(p, p2)
	if p == nil or p2 == nil or p.granularity ~= MetricGranularity.OneDay then
		return p
	end

	local difference = p2.endUnix - p2.endUnix % 86400
	local v = difference - p2.lookbackSeconds + 86400
	if difference < v or (difference - v) / 86400 + 1 > 2000 then
		return p
	end

	local dataPoints = {}
	for _, dataPoint in p.dataPoints do
		local dateTime = DateTime.fromIsoDate(dataPoint.time)
		if dateTime ~= nil then
			local index = dateTime.UnixTimestamp - dateTime.UnixTimestamp % 86400
			dataPoints[index] = dataPoint
		end
	end

	local dataPoints2 = {}
	local v2 = v
	while v2 <= difference do
		local dataPoint = dataPoints[v2]
		table.insert(dataPoints2, if dataPoint ~= nil then dataPoint else { time = toIsoDay(v2), value = 0 }) -- inferred equivalent call
		v2 += 86400
	end

	return {
		dataPoints = dataPoints2,
		granularity = p.granularity,
	}
end

return fillMetricSeriesGaps