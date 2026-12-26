local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Responsive = require(parent.Responsive)
local WebViewUtils = require(parent.WebViewUtils)
local useOpenWebView = WebViewUtils.useOpenWebView
local openWebViewSession = WebViewUtils.openWebViewSession
local useLocalization = require(parent.Localization).Hooks.useLocalization

local FFlagBuildAnalyticsCreatorHubWindowFix = require(BuildExperience.Flags.FFlagBuildAnalyticsCreatorHubWindowFix)
local FFlagBuildAnalyticsGoals = require(BuildExperience.Flags.FFlagBuildAnalyticsGoals)
local FFlagBuildCheckGamePermissions = require(BuildExperience.Flags.FFlagBuildCheckGamePermissions)

local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local AnalyticsKeys = require(BuildExperience.Analytics.AnalyticsKeys)
local AnalyticsMetric = require(BuildExperience.Analytics.AnalyticsMetric)
local AnalyticsWindow = require(BuildExperience.Analytics.AnalyticsWindow)
local CreatorAnalytics = require(parent.DataHydration.CreatorAnalytics)
local GameConfigurationActions = require(BuildExperience.utils.GameConfigurationActions)
local MetricDetailSheetView = require(script.Parent.MetricDetailSheetView)
local useClosableFocusRoot = require(BuildExperience.utils.useClosableFocusRoot)

local function useMetricDetailSheetViewModel(data)
	local focusRootRef
	local showCloseButton = true
	if FFlagBuildAnalyticsGoals then
		focusRootRef = useClosableFocusRoot({
			surfaceIdentifier = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum.PopUp,
			isOpen = true,
			onClose = data.onClose,
		})
		showCloseButton = Responsive.usePreferredInput() ~= Responsive.Input.Directional
	end
	local metric
	if data.metricId ~= nil then
		metric = AnalyticsMetric.MetricById[data.metricId] or AnalyticsMetric.DailyActiveUsers
	else
		metric = AnalyticsMetric.DailyActiveUsers
	end
	local latestAvailableTime = data.latestAvailableTime
	local navigation
	if FFlagBuildAnalyticsGoals then
		local state, setState = React.useState(1)
		local metrics = data.metrics
		local count = if metrics ~= nil then #metrics else 0
		local clampedState = math.clamp(state, 1, math.max(1, count))
		React.useEffect(function()
			setState(1)
		end, { metrics })
		if metrics ~= nil and count > 0 then
			metric = metrics[clampedState]
			latestAvailableTime = if data.latestByMetric ~= nil then data.latestByMetric[metric.id] else nil
		end
		if count > 1 then
			navigation = {
				index = clampedState,
				count = count,
				onPrevious = function()
					setState(math.max(1, clampedState - 1))
				end,
				onNext = function()
					setState(math.min(count, clampedState + 1))
				end,
			}
		end
	end
	local openWebView = useOpenWebView()

	local state = {
		analyze = if FFlagBuildAnalyticsGoals
			then AnalyticsKeys.ANALYTICS_SHEET_ASK_ABOUT_THIS
			else AnalyticsKeys.ANALYTICS_SHEET_ANALYZE,
		viewInOverview = if FFlagBuildAnalyticsGoals
			then AnalyticsKeys.ANALYTICS_SHEET_VIEW_MORE_STATS
			else AnalyticsKeys.ANALYTICS_SHEET_VIEW_IN_OVERVIEW,
		title = if FFlagBuildAnalyticsGoals then data.titleKey or metric.titleKey else metric.titleKey,
		summary = metric.summaryKey,
		description = metric.descriptionKey,
		analyzeName = metric.analyzeNameKey,
	}
	local improvementKey = if FFlagBuildAnalyticsGoals then metric.improvementKey else nil
	if improvementKey ~= nil then
		state.howToImprove = AnalyticsKeys.ANALYTICS_HOW_TO_IMPROVE
		state.improvement = improvementKey
	end
	local localization = useLocalization(state)
	local function copy(key: string) -- 8 equivalent calls inferred from this helper
		if state[key] == nil then
			return ""
		end
		return localization[key]
	end

	local onClose = data.onClose
	local analyzeName = copy("analyzeName") -- inferred equivalent call
	local localization2 = useLocalization({
		analyzePrompt = {
			AnalyticsKeys.ANALYTICS_ANALYZE_CHAT_PROMPT,
			analyzeName = analyzeName,
			days = tostring(data.window.days),
		},
	})
	local analyzePrompt = localization2.analyzePrompt
	local onOpenChat = data.onOpenChat
	local onAnalyze = React.useCallback(function()
		if onOpenChat ~= nil and analyzeName ~= "" then
			onOpenChat(analyzePrompt)
		end
		onClose()
	end, { onOpenChat, analyzePrompt, analyzeName, onClose })

	local creatorHub = useLocalization({ creatorHub = LocalizationStrings.GAME_CONFIGURATION_CREATOR_HUB }).creatorHub
	local overviewPath = metric.overviewPath
	local universeId = data.universeId

	local creatorHubRangeType = if FFlagBuildAnalyticsCreatorHubWindowFix then data.window.creatorHubRangeType else nil
	local onViewInOverview = React.useCallback(function()
		if overviewPath ~= nil then
			local creatorHubAnalyticsUrl = GameConfigurationActions.getCreatorHubAnalyticsUrl(
				universeId,
				overviewPath,
				creatorHubRangeType
			)
			if FFlagBuildAnalyticsGoals then
				openWebViewSession(creatorHubAnalyticsUrl, creatorHub)
			else
				openWebView(creatorHubAnalyticsUrl, creatorHub)
			end
		end
		onClose()
	end, { openWebView, overviewPath, universeId, creatorHubRangeType, creatorHub, onClose })

	return {
		focusRootRef = focusRootRef,
		showCloseButton = showCloseButton,
		metric = metric,
		universeId = data.universeId,
		window = data.window,
		latestAvailableTime = latestAvailableTime,
		navigation = navigation,
		metadataStatus = data.metadataStatus,
		titleText = copy("title"), -- inferred equivalent call
		summaryText = copy("summary"), -- inferred equivalent call
		descriptionText = copy("description"), -- inferred equivalent call
		improvementTitleText = copy("howToImprove"), -- inferred equivalent call
		improvementText = copy("improvement"), -- inferred equivalent call
		analyzeText = copy("analyze"), -- inferred equivalent call
		viewInOverviewText = copy("viewInOverview"), -- inferred equivalent call
		onAnalyze = onAnalyze,
		isAnalyzeDisabled = FFlagBuildCheckGamePermissions and onOpenChat == nil,
		onViewInOverview = onViewInOverview,
		onClose = data.onClose,
		testId = data.testId,
	}
end

return useMetricDetailSheetViewModel