local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local LocalizationService = game:GetService("LocalizationService")

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local CreatorAnalytics = require(parent.DataHydration.CreatorAnalytics)
local DataStatus = CreatorAnalytics.DataStatus
local AnalyticsWindow = require(BuildExperience.Analytics.AnalyticsWindow)
local GoalTypes = require(BuildExperience.Analytics.Goals.GoalTypes)
local useGoalMetricSummary = require(BuildExperience.Analytics.Goals.useGoalMetricSummary)
local AnalyticsUnit = require(BuildExperience.Analytics.AnalyticsUnit)
local AnalyticsKeys = require(BuildExperience.Analytics.AnalyticsKeys)
local FFlagBuildAnalyticsFunnelTrackingCTA = require(BuildExperience.Flags.FFlagBuildAnalyticsFunnelTrackingCTA)
local formatStatNumber = require(BuildExperience.Analytics.formatStatNumber)
local FFlagBuildAnalyticsTwoDecimalPlaces = require(BuildExperience.Flags.FFlagBuildAnalyticsTwoDecimalPlaces)
local metricValueRoundsToZero = require(BuildExperience.Analytics.metricValueRoundsToZero)
local roundToDecimals = require(BuildExperience.Analytics.roundToDecimals)
local scaleValueToUnit = require(BuildExperience.Analytics.scaleValueToUnit)
local metricUnitTemplate = require(BuildExperience.Analytics.metricUnitTemplate)
local noDataPlaceholder = require(BuildExperience.Components.Analytics.noDataPlaceholder)

local GoalMetricRowView = require(script.Parent.GoalMetricRowView)

local function getNumberValueText(summary, value)
	local robloxLocaleId = LocalizationService.RobloxLocaleId
	local number = formatStatNumber(value.value, summary.format.unit, "Regular", robloxLocaleId)
	local template = metricUnitTemplate.templateFor(summary.format.unit)

	if template == nil then
		return { type = "raw", value = number }
	end

	return { type = "translationTemplate", template = template, values = { number = number } }
end

local function getBreakdownValueText(summary, value)
	local format = summary.format
	if format.type == "custom" then
		return { type = "raw", value = format.formatter(value.metric, value.breakdown) }
	end

	local key = format.translationKeyFor(value.metric, value.breakdown)
	if key == nil then
		return { type = "empty" }
	end
	return { type = "translationKey", key = key }
end

local function getNumberDelta(summary, value)
	local robloxLocaleId = LocalizationService.RobloxLocaleId
	local priorValue = value.priorValue
	local trendPct = value.trendPct

	if priorValue == nil or trendPct == nil then
		return nil
	end

	if
		metricValueRoundsToZero(
			scaleValueToUnit(priorValue, summary.format.unit),
			summary.format.unit,
			nil,
			robloxLocaleId
		)
		or metricValueRoundsToZero(trendPct, AnalyticsUnit.Percent, nil, robloxLocaleId)
	then
		return nil
	end

	local v = if FFlagBuildAnalyticsTwoDecimalPlaces then 2 else 1
	local magnitude = roundToDecimals(math.abs(trendPct) * 100, v) / 100
	if magnitude == 0 then
		return nil
	end

	return { magnitude = magnitude, isPositive = trendPct > 0 }
end

local function getDeltaValueText(numberDelta)
	local robloxLocaleId = LocalizationService.RobloxLocaleId
	local number = formatStatNumber(numberDelta.magnitude, AnalyticsUnit.Percent, "Regular", robloxLocaleId)
	local template = metricUnitTemplate.templateFor(AnalyticsUnit.Percent)

	if template == nil then
		return { type = "raw", value = number }
	end

	return { type = "translationTemplate", template = template, values = { number = number } }
end

local function buildLocalizationRequest(items)
	local localizationRequest = {}
	for k, item in items do
		if item.type == "translationTemplate" then
			local list = { item.template }
			for k2, value in item.values do
				list[k2] = value
			end
			localizationRequest[k] = list
		elseif item.type == "translationKey" then
			localizationRequest[k] = item.key
		end
	end

	return localizationRequest
end

local function useGoalMetricRowViewModel(data)
	local summary = data.summary
	local goalMetricSummary = useGoalMetricSummary(
		data.universeId,
		summary.source,
		data.window,
		data.latestAvailableTime
	)
	local value = goalMetricSummary.value

	local hasLatestAvailableTime = data.latestAvailableTime ~= nil
	local isNotReady = data.metadataStatus == DataStatus.NotReady
		or data.metadataStatus == DataStatus.Ready
			and hasLatestAvailableTime
			and goalMetricSummary.status == DataStatus.NotReady

	local valueText
	if value == nil then
		valueText = { type = "empty" }
	elseif summary.kind == "number" then
		valueText = getNumberValueText(summary, value)
	elseif summary.kind == "breakdown" then
		valueText = getBreakdownValueText(summary, value)
	end

	local numberDelta
	if value ~= nil and summary.kind == "number" then
		numberDelta = getNumberDelta(summary, value)
	end
	local deltaValueText = if numberDelta ~= nil then getDeltaValueText(numberDelta) else { type = "empty" }
	local localizationRequest = buildLocalizationRequest({ valueText = valueText, deltaText = deltaValueText })
	if FFlagBuildAnalyticsFunnelTrackingCTA then
		localizationRequest.addFunnelTracking = AnalyticsKeys.ANALYTICS_ADD_FUNNEL_TRACKING
		localizationRequest.funnelTrackingPrompt = AnalyticsKeys.ANALYTICS_FUNNEL_TRACKING_PROMPT
	end
	local localization = useLocalization(localizationRequest)

	local valueText2
	if valueText.type == "empty" then
		valueText2 = noDataPlaceholder
	elseif valueText.type == "raw" then
		valueText2 = valueText.value
	else
		valueText2 = localization.valueText
	end

	local deltaText
	if deltaValueText.type == "raw" then
		deltaText = deltaValueText.value
	elseif deltaValueText.type ~= "empty" then
		deltaText = localization.deltaText
	end

	local emptyStateAction
	if FFlagBuildAnalyticsFunnelTrackingCTA and summary.id == "TopDropOffStep" then
		local onOpenChat = data.onOpenChat
		local flag = data.metadataStatus == DataStatus.Ready
			and (not hasLatestAvailableTime or goalMetricSummary.status == DataStatus.Ready)
			and value == nil
		if flag and onOpenChat ~= nil then
			local funnelTrackingPrompt = localization.funnelTrackingPrompt
			emptyStateAction = {
				text = localization.addFunnelTracking,
				onActivated = function()
					onOpenChat(funnelTrackingPrompt)
				end,
			}
		end
	end

	return {
		emptyStateAction = emptyStateAction,
		title = data.title,
		valueText = valueText2,
		icon = if summary.kind == "number" then summary.icon else nil,
		deltaText = deltaText,
		isDeltaPositive = numberDelta ~= nil and numberDelta.isPositive,
		isLoading = isNotReady,
		layoutOrder = data.layoutOrder,
		testId = data.testId,
	}
end

return useGoalMetricRowViewModel