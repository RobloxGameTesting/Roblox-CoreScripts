local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local AnalyticsMetricChart = require(parent.AnalyticsMetricChart)
local CreatorAnalytics = require(parent.DataHydration.CreatorAnalytics)

local function toRfc3339(time: number) -- 1 equivalent call inferred from this helper
	return os.date("!%Y-%m-%dT%H:%M:%SZ", time)
end

local function metricSeriesToChartPoints(p, data)
	local list = {}
	if p ~= nil then
		for _, dataPoint in p.dataPoints do
			local dateTime = DateTime.fromIsoDate(dataPoint.time)
			if dateTime ~= nil and type(dataPoint.value) == "number" then
				local index = math.floor(dateTime.UnixTimestamp / data.bucketSeconds) * data.bucketSeconds
				list[index] = (list[index] or 0) + dataPoint.value
			end
		end
	end

	local points = {}
	local total = 0
	local hasData = false

	local v = math.floor(data.startUnix / data.bucketSeconds) * data.bucketSeconds
	while v < data.endUnix do
		local value = list[v]
		if value ~= nil then
			hasData = true
		else
			value = 0
		end
		total += value
		table.insert(points, { time = toRfc3339(v), value = value }) -- inferred equivalent call
		v += data.bucketSeconds
	end
	return { points = points, total = total, hasData = hasData }
end

return metricSeriesToChartPoints