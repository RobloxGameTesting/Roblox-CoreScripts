local AnalyticsMetricChart = script:FindFirstAncestor("AnalyticsMetricChart")

local MetricChartTypes = require(AnalyticsMetricChart.Components.MetricChart.MetricChartTypes)

local v = {
	points = {},
	minX = 0,
	maxX = 1,
	minY = 0,
	maxY = 1,
	yTicks = {},
}

local function niceNum(p: number, flag: boolean): number -- 1 equivalent call inferred from this helper
	if p <= 0 then
		return 1
	end
	local rounded = math.floor(math.log(p, 10))
	local ratio = p / 10 ^ rounded

	local v
	if flag then
		v = if ratio < 1.5 then 1 elseif ratio < 3 then 2 elseif ratio < 7 then 5 else 10
	elseif ratio <= 1 then
		v = 1
	elseif ratio <= 2 then
		v = 2
	elseif ratio <= 5 then
		v = 5
	else
		v = 10
	end

	return v * 10 ^ rounded
end

local function computeYAxis(value: number, value2: number)
	if value2 == value then
		local v = if value == 0 then 1 else math.abs(value) * 0.5
		return value - v, value + v, { value }
	end

	local niceNum2 = niceNum((value2 - value) / 2, true) -- inferred equivalent call
	local product = math.floor(value / niceNum2) * niceNum2
	local v = math.ceil(value2 / niceNum2) * niceNum2

	if v - product < niceNum2 * 2 then
		v = product + niceNum2 * 2
	end

	local midpoint = (product + v) / 2
	return product, v, { product, midpoint, v }
end

local function deriveChartAxes(list)
	if list == nil or #list == 0 then
		return v
	end

	local points = {}
	local value = list[1].value
	local value2 = list[1].value
	for i, item in list do
		points[i] = Vector2.new(i - 1, item.value)
		value = math.min(value, item.value)
		value2 = math.max(value2, item.value)
	end

	local len = #list
	local yAxis, v2, yTicks = computeYAxis(value, value2)

	local v3 = (v2 - yAxis) * 0.1

	return {
		points = points,
		minX = 0,

		maxX = math.max(len - 1, 1),
		minY = yAxis - v3,
		maxY = v2 + v3,
		yTicks = yTicks,
	}
end

return deriveChartAxes