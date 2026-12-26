local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local AnalyticsMetricChart = require(parent.AnalyticsMetricChart)
local React = require(parent.React)

local useMetricChartContent = require(script.Parent.useMetricChartContent)
local useMetricChartViewModel = require(script.Parent.useMetricChartViewModel)
local FFlagBuildAnalyticsSharedMetricChart = require(BuildExperience.Flags.FFlagBuildAnalyticsSharedMetricChart)

local function MetricChart(p)
	if FFlagBuildAnalyticsSharedMetricChart then
		local metricChartContent = useMetricChartContent(p)
		return React.createElement(AnalyticsMetricChart.MetricChart, metricChartContent)
	end

	local metricChartViewModel = useMetricChartViewModel(p)
	return React.createElement(AnalyticsMetricChart.MetricChartView, metricChartViewModel)
end

return MetricChart