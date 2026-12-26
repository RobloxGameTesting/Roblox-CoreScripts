local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local LocalizationService = game:GetService("LocalizationService")

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local NumberLocalization = Localization.NumberLocalization
local useLocalization = Localization.Hooks.useLocalization

local IconName = Foundation.Enums.IconName

local DataStatus = require(parent.DataHydration.CreatorAnalytics).DataStatus
local AnalyticsKeys = require(BuildExperience.Analytics.AnalyticsKeys)
local AnalyticsMetric = require(BuildExperience.Analytics.AnalyticsMetric)
local AnalyticsUnit = require(BuildExperience.Analytics.AnalyticsUnit)
local AnalyticsWindow = require(BuildExperience.Analytics.AnalyticsWindow)
local useMetricMetadata = require(BuildExperience.Analytics.useMetricMetadata)
local useOverviewStats = require(BuildExperience.Analytics.useOverviewStats)
local useInstantStats = require(BuildExperience.Analytics.useInstantStats)
local StatsCard = require(BuildExperience.Components.Analytics.StatsCard.StatsCard)
local InstantStatCard = require(script.Parent.InstantStatCard)
local AnalyticsOverviewView = require(script.Parent.AnalyticsOverviewView)
local metricValueRoundsToZero = require(BuildExperience.Analytics.metricValueRoundsToZero)
local scaleValueToUnit = require(BuildExperience.Analytics.scaleValueToUnit)

local list = {}
for _, overviewMetric in AnalyticsMetric.OverviewMetrics do
	table.insert(list, overviewMetric.id)
end

local noDataPlaceholder = require(BuildExperience.Components.Analytics.noDataPlaceholder)

local function useAnalyticsOverviewViewModel(universeId: number, window, id, metricId, callback)
	local robloxLocaleId = LocalizationService.RobloxLocaleId

	local metricMetadata = useMetricMetadata(list)
	local overviewStats = useOverviewStats(universeId, window, metricMetadata.latestByMetric)
	local instantStats = useInstantStats(universeId)

	local v = {
		overviewTitle = AnalyticsKeys.ANALYTICS_OVERVIEW_TITLE,
		keyStatsTitle = AnalyticsKeys.ANALYTICS_KEY_STATS_TITLE,
		visits = AnalyticsKeys.ANALYTICS_INSTANT_VISITS,
		players = AnalyticsKeys.ANALYTICS_INSTANT_PLAYERS,
		likes = AnalyticsKeys.ANALYTICS_INSTANT_LIKES,
		[AnalyticsWindow.LastWeek.id] = AnalyticsWindow.LastWeek.labelKey,
		[AnalyticsWindow.LastMonth.id] = AnalyticsWindow.LastMonth.labelKey,
	}

	local clone = table.clone(v)
	for _, overviewMetric in AnalyticsMetric.OverviewMetrics do
		clone[overviewMetric.id] = overviewMetric.titleKey
	end
	local localization = useLocalization(clone)
	local function copy(id: string) -- 6 equivalent calls inferred from this helper
		return localization[id]
	end
	local function titleFor(overviewMetric) -- 1 equivalent call inferred from this helper
		return localization[overviewMetric.id]
	end

	local statsCards = {}
	for layoutOrder, overviewMetric in AnalyticsMetric.OverviewMetrics do
		local overviewStat = overviewStats[overviewMetric.id]
		local statValue = scaleValueToUnit(overviewStat.latest or 0, overviewMetric.unit)

		local flag = metricMetadata.latestByMetric ~= nil and metricMetadata.latestByMetric[overviewMetric.id] ~= nil
		local isNotReady = metricMetadata.status == DataStatus.NotReady
			or metricMetadata.status == DataStatus.Ready and flag and overviewStat.status == DataStatus.NotReady

		local scaledValue
		if overviewStat.priorValue ~= nil then
			scaledValue = scaleValueToUnit(overviewStat.priorValue, overviewMetric.unit)
		end
		local flag2 = scaledValue == nil
			or not metricValueRoundsToZero(scaledValue, overviewMetric.unit, nil, robloxLocaleId)
		local deltaValue = if flag2 then overviewStat.trendPct else statValue
		local deltaUnit = if flag2 then AnalyticsUnit.Percent else overviewMetric.unit

		statsCards[layoutOrder] = {
			title = titleFor(overviewMetric), -- inferred equivalent call
			statValue = statValue,
			statUnit = overviewMetric.unit,
			statIcon = overviewMetric.icon,
			deltaValue = deltaValue,
			deltaUnit = deltaUnit,
			hasData = overviewStat.hasData,
			isLoading = isNotReady,
			isSelected = overviewMetric.id == id,
			onActivated = if overviewStat.hasData
				then function()
					callback(overviewMetric.id)
				end
				else nil,

			layoutOrder = layoutOrder,
			testId = "stat-" .. overviewMetric.id,
		}
	end

	local label = copy("visits") -- inferred equivalent call
	local label2 = copy("players") -- inferred equivalent call
	local label3 = copy("likes") -- inferred equivalent call
	local instantStats2 = React.useMemo(function()
		local list = {
			{
				key = "visits",
				label = label,
				icon = IconName.Eye,
				value = instantStats.visits,
				isLoading = instantStats.visitsLoading,
			},
			{
				key = "players",
				label = label2,
				icon = IconName.ThreePeople,
				value = instantStats.players,
				isLoading = instantStats.playersLoading,
			},
			{
				key = "likes",
				label = label3,
				icon = IconName.ThumbUp,
				value = instantStats.likes,
				isLoading = instantStats.likesLoading,
			},
		}
		local result = {}
		for k, item in list do
			result[k] = {
				label = item.label,
				valueText = if item.value ~= nil
					then NumberLocalization.localize(item.value, robloxLocaleId)
					else noDataPlaceholder,

				icon = item.icon,
				isLoading = item.isLoading,
				testId = "instant-" .. item.key,
			}
		end
		return result
	end, { instantStats, robloxLocaleId, label, label2, label3 })

	local windows = {}
	for k, window2 in AnalyticsWindow.Windows do
		windows[k] = {
			id = window2.id,
			label = copy(window2.id), -- inferred equivalent call
		}
	end

	local sheet
	if metricId ~= nil and AnalyticsMetric.MetricById[metricId] ~= nil then
		sheet = {
			metricId = metricId,
			universeId = universeId,
			window = window,
			latestAvailableTime =
				if metricMetadata.latestByMetric ~= nil then metricMetadata.latestByMetric[metricId] else nil,

			metadataStatus = metricMetadata.status,
		}
	end

	return {
		overviewTitle = copy("overviewTitle"), -- inferred equivalent call
		keyStatsTitle = copy("keyStatsTitle"), -- inferred equivalent call
		instantStats = instantStats2,
		statsCards = statsCards,
		windows = windows,
		sheet = sheet,
	}
end

return useAnalyticsOverviewViewModel