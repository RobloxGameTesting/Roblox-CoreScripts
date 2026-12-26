local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local AnalyticsEventContext = require(BuildExperience.Analytics.AnalyticsEventContext)
local AnalyticsMetric = require(BuildExperience.Analytics.AnalyticsMetric)
local AnalyticsPageEvents = require(BuildExperience.Analytics.AnalyticsPageEvents)
local AnalyticsWindow = require(BuildExperience.Analytics.AnalyticsWindow)
local FFlagBuildCheckGamePermissions = require(BuildExperience.Flags.FFlagBuildCheckGamePermissions)
local FFlagBuildExperienceEventContextTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceEventContextTelemetry)
local FFlagBuildAnalyticsFunnelTrackingCTA = require(BuildExperience.Flags.FFlagBuildAnalyticsFunnelTrackingCTA)
local AnalyticsOverviewView = require(script.Parent.AnalyticsOverviewView)
local useAnalyticsOverviewViewModel = require(script.Parent.useAnalyticsOverviewViewModel)
local useGamePermissions = require(BuildExperience.useGamePermissions)

local function AnalyticsOverview(props)
	local selectedWindowId, setSelectedWindowId = React.useState(
		props.initialWindowId or AnalyticsWindow.DEFAULT_WINDOW_ID
	)
	local state, setState = React.useState(nil)

	local initialMetricId = props.initialMetricId or "UniqueUsersWithPlaySessions"
	local lastWeek = AnalyticsWindow.WindowById[selectedWindowId] or AnalyticsWindow.LastWeek

	local analyticsOverviewViewModel = useAnalyticsOverviewViewModel(
		props.universeId,
		lastWeek,
		initialMetricId,
		state,
		setState
	)

	local onSheetClose = React.useCallback(function()
		setState(nil)
	end, {})

	local value = if FFlagBuildExperienceEventContextTelemetry
		then React.useMemo(function()
			return { placeId = props.placeId, conversationId = props.conversationId }
		end, { props.placeId, props.conversationId })
		else nil

	local onOpenChat = props.onOpenChat
	if FFlagBuildCheckGamePermissions and not useGamePermissions({ universeId = props.universeId }).canEditOnBuild then
		onOpenChat = nil
	end

	local children = React.createElement(AnalyticsOverviewView, {
		overviewTitle = analyticsOverviewViewModel.overviewTitle,
		keyStatsTitle = analyticsOverviewViewModel.keyStatsTitle,
		instantStats = analyticsOverviewViewModel.instantStats,
		statsCards = analyticsOverviewViewModel.statsCards,
		windows = analyticsOverviewViewModel.windows,
		selectedWindowId = selectedWindowId,
		onWindowSelected = setSelectedWindowId,
		universeId = props.universeId,
		window = lastWeek,
		sheet = analyticsOverviewViewModel.sheet,
		onSheetClose = onSheetClose,
		onOpenChat = onOpenChat,
		onOpenFunnelChat = if FFlagBuildAnalyticsFunnelTrackingCTA then onOpenChat else nil,
		layoutOrder = props.layoutOrder,
		testId = props.testId,
	})
	if value ~= nil then
		return (React.createElement(AnalyticsEventContext.Provider, { value = value }, children))
	end
	return children
end

return AnalyticsOverview