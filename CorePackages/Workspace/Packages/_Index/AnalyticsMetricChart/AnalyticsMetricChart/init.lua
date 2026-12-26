local MetricChart = require(script.Components.MetricChart.MetricChart)
local MetricChartTypes = require(script.Components.MetricChart.MetricChartTypes)
local MetricChartView = require(script.Components.MetricChart.MetricChartView)
local chartLayout = require(script.Components.MetricChart.chartLayout)
local deriveChartAxes = require(script.Utils.deriveChartAxes)

return {
	MetricChart = MetricChart,
	MetricChartView = MetricChartView,
	deriveChartAxes = deriveChartAxes,
	chartLayout = chartLayout,
	["jest.config"] = script["jest.config"],
}