local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local LocalizationService = game:GetService("LocalizationService")

local AnalyticsMetricChart = require(parent.AnalyticsMetricChart)
local React = require(parent.React)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local AnalyticsKeys = require(BuildExperience.Analytics.AnalyticsKeys)
local CreatorAnalytics = require(parent.DataHydration.CreatorAnalytics)
local AnalyticsMetric = require(BuildExperience.Analytics.AnalyticsMetric)
local AnalyticsUnit = require(BuildExperience.Analytics.AnalyticsUnit)
local AnalyticsWindow = require(BuildExperience.Analytics.AnalyticsWindow)
local fillMetricSeriesGaps = require(BuildExperience.Analytics.fillMetricSeriesGaps)
local formatMetricValue = require(BuildExperience.Analytics.formatMetricValue)
local formatMetricTimestamp = require(BuildExperience.Analytics.formatMetricTimestamp)
local metricValueRoundsToZero = require(BuildExperience.Analytics.metricValueRoundsToZero)
local metricUnitTemplate = require(BuildExperience.Analytics.metricUnitTemplate)
local scaleValueToUnit = require(BuildExperience.Analytics.scaleValueToUnit)
local FFlagBuildAnalyticsGoals = require(BuildExperience.Flags.FFlagBuildAnalyticsGoals)

local noDataPlaceholder = require(BuildExperience.Components.Analytics.noDataPlaceholder)

local list = {
	AnalyticsKeys.ANALYTICS_MONTH_JAN,
	AnalyticsKeys.ANALYTICS_MONTH_FEB,
	AnalyticsKeys.ANALYTICS_MONTH_MAR,
	AnalyticsKeys.ANALYTICS_MONTH_APR,
	AnalyticsKeys.ANALYTICS_MONTH_MAY,
	AnalyticsKeys.ANALYTICS_MONTH_JUN,
	AnalyticsKeys.ANALYTICS_MONTH_JUL,
	AnalyticsKeys.ANALYTICS_MONTH_AUG,
	AnalyticsKeys.ANALYTICS_MONTH_SEP,
	AnalyticsKeys.ANALYTICS_MONTH_OCT,
	AnalyticsKeys.ANALYTICS_MONTH_NOV,
	AnalyticsKeys.ANALYTICS_MONTH_DEC,
}

local function useMetricChartContent(data)
	local robloxLocaleId = LocalizationService.RobloxLocaleId
	local metric = data.metric

	local unit = metric.unit

	local dict = {
		title = metric.titleKey,
		percent = AnalyticsKeys.ANALYTICS_PERCENT_TEMPLATE,
		duration = if FFlagBuildAnalyticsGoals and unit == AnalyticsUnit.Minutes
			then AnalyticsKeys.ANALYTICS_DURATION_MINUTES_TEMPLATE
			else AnalyticsKeys.ANALYTICS_DURATION_TEMPLATE,
	}
	for k, item in list do
		dict["month" .. k] = item
	end
	local localization = useLocalization(dict)
	local title = localization.title
	local dict2 = {}
	for k, _ in list do
		dict2[k] = localization["month" .. k]
	end
	local v = { percent = localization.percent, duration = localization.duration }

	local result = React.useMemo(function()
		local v
		if data.window ~= nil and data.latestAvailableTime ~= nil then
			local dateTime = DateTime.fromIsoDate(data.latestAvailableTime)
			if dateTime ~= nil then
				v = { lookbackSeconds = data.window.lookbackSeconds, endUnix = dateTime.UnixTimestamp }
			end
		end
		return fillMetricSeriesGaps(data.series, v)
	end, { data.series, data.window, data.latestAvailableTime })

	local dataPoints = if result ~= nil then result.dataPoints else nil
	local granularity = if result ~= nil then result.granularity else "None"

	local scaledValue = scaleValueToUnit(data.latest or 0, unit)
	local valueText
	if data.hasData and data.latest ~= nil then
		valueText = formatMetricValue(scaledValue, unit, robloxLocaleId, v)
	else
		valueText = noDataPlaceholder
	end

	local scaledValue2 = if data.priorValue ~= nil then scaleValueToUnit(data.priorValue, unit) else nil
	local flag = scaledValue2 == nil or not metricValueRoundsToZero(scaledValue2, unit, nil, robloxLocaleId)

	local deltaText
	local isDeltaPositive = false
	if data.hasData then
		if flag then
			if not metricValueRoundsToZero(data.trendPct, AnalyticsUnit.Percent, nil, robloxLocaleId) then
				deltaText = formatMetricValue(math.abs(data.trendPct), AnalyticsUnit.Percent, robloxLocaleId, v)
				isDeltaPositive = data.trendPct > 0
			end
		elseif not metricValueRoundsToZero(scaledValue, unit, nil, robloxLocaleId) then
			deltaText = formatMetricValue(scaledValue, unit, robloxLocaleId, v)
			isDeltaPositive = scaledValue > 0
		end
	end

	return {
		layoutOrder = data.layoutOrder,
		plotId = metric.id,
		series = if dataPoints ~= nil then { { id = metric.id, name = title, points = dataPoints } } else nil,
		hasData = data.hasData,
		title = title,
		summary = data.summary,
		valueText = valueText,
		icon = if data.hideIcon then nil else metric.chartIcon or metric.icon,
		deltaText = deltaText,
		isDeltaPositive = isDeltaPositive,
		yAxisFormatter = function(p)
			return formatMetricValue(scaleValueToUnit(p.value, unit), unit, robloxLocaleId, v)
		end,
		xAxisFormatter = function(p)
			return formatMetricTimestamp(p.value, granularity, dict2)
		end,
		tooltipFormatters = {
			formatXForPoint = function(p: string)
				return formatMetricTimestamp(p, granularity, dict2)
			end,

			formatSeriesValueForPoint = function(p)
				return formatMetricValue(scaleValueToUnit(p.y, unit), unit, robloxLocaleId, v, "Full")
			end,
		},
	}
end
return useMetricChartContent