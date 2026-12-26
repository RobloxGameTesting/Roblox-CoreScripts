local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local View = Foundation.View
local Text = Foundation.Text
local Skeleton = Foundation.Skeleton
local Radius = Foundation.Enums.Radius

local AnalyticsKeys = require(BuildExperience.Analytics.AnalyticsKeys)
local CreatorAnalytics = require(parent.DataHydration.CreatorAnalytics)
local DataStatus = CreatorAnalytics.DataStatus
local AnalyticsMetric = require(BuildExperience.Analytics.AnalyticsMetric)
local AnalyticsWindow = require(BuildExperience.Analytics.AnalyticsWindow)
local useExperienceMetricSeries = require(BuildExperience.Analytics.useExperienceMetricSeries)
local FFlagBuildAnalyticsCreatorHubWindowFix = require(BuildExperience.Flags.FFlagBuildAnalyticsCreatorHubWindowFix)
local MetricChart = require(script.Parent.MetricChart)
local chartLayout = require(parent.AnalyticsMetricChart).chartLayout

local PLOT_HEIGHT = chartLayout.PLOT_HEIGHT

local function MetricChartSkeleton(props)
	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col gap-xsmall size-full-0 auto-y",
		testId = "MetricChart.Skeleton",
	}, {
		Title = React.createElement(Skeleton, {
			LayoutOrder = 1,
			radius = Radius.Small,
			Size = UDim2.new(0.4, 0, 0, 22),
		}),
		Summary = React.createElement(Skeleton, {
			LayoutOrder = 2,
			radius = Radius.Small,
			Size = UDim2.new(0.6, 0, 0, 16),
		}),
		Value = React.createElement(Skeleton, {
			LayoutOrder = 3,
			radius = Radius.Small,
			Size = UDim2.new(0.25, 0, 0, 32),
		}),
		Plot = React.createElement(Skeleton, {
			LayoutOrder = 4,
			radius = Radius.Medium,
			Size = UDim2.new(1, 0, 0, PLOT_HEIGHT),
		}),
	})
end

local function MetricChartEmpty(props)
	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col gap-xsmall size-full-0 auto-y",
		testId = "MetricChart.Empty",
	}, {
		Message = React.createElement(Text, {
			Text = props.message,
			tag = "size-full-0 auto-y text-body-medium text-align-x-left content-muted",
		}),
	})
end

local function MetricChartContainer(props)
	local latestAvailableTime = if props.metadataStatus ~= DataStatus.Failed then props.latestAvailableTime else nil
	local experienceMetricSeries = useExperienceMetricSeries(
		props.universeId,
		props.metric,
		props.window,
		latestAvailableTime
	)

	local localization = useLocalization({ noData = AnalyticsKeys.ANALYTICS_NO_DATA })
	local noData = localization.noData

	local isFailed = props.metadataStatus == DataStatus.Failed
		or props.metadataStatus == DataStatus.Ready and props.latestAvailableTime == nil
	if isFailed then
		return React.createElement(MetricChartEmpty, {
			layoutOrder = props.layoutOrder,
			message = noData,
		})
	end

	if experienceMetricSeries.status == DataStatus.NotReady then
		return React.createElement(MetricChartSkeleton, { layoutOrder = props.layoutOrder })
	end

	local v
	if FFlagBuildAnalyticsCreatorHubWindowFix then
		v = not experienceMetricSeries.hasData
	else
		v = experienceMetricSeries.status == DataStatus.Failed or not experienceMetricSeries.hasData
	end
	if v then
		return React.createElement(MetricChartEmpty, {
			layoutOrder = props.layoutOrder,
			message = noData,
		})
	end

	return React.createElement(MetricChart, {
		series = experienceMetricSeries.series,
		hasData = experienceMetricSeries.hasData,
		latest = experienceMetricSeries.latest,
		trendPct = experienceMetricSeries.trendPct,
		priorValue = experienceMetricSeries.priorValue,
		metric = props.metric,
		window = props.window,
		latestAvailableTime = latestAvailableTime,
		hideIcon = props.hideIcon,
		summary = props.summary,
		layoutOrder = props.layoutOrder,
	})
end

return MetricChartContainer