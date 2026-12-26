local AnalyticsMetricChart = script:FindFirstAncestor("AnalyticsMetricChart")
local parent = AnalyticsMetricChart.Parent

local React = require(parent.React)

local MetricChartTypes = require(script.Parent.MetricChartTypes)
local MetricChartView = require(script.Parent.MetricChartView)
local useMetricChartViewModel = require(script.Parent.useMetricChartViewModel)

local function MetricChart(p)
	local metricChartViewModel = useMetricChartViewModel(p)
	return React.createElement(MetricChartView, metricChartViewModel)
end

return MetricChart