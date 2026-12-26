local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local CreatorAnalytics = require(parent.DataHydration.CreatorAnalytics)
local AnalyticsWindow = require(BuildExperience.Analytics.AnalyticsWindow)
local useMetricMetadata = require(BuildExperience.Analytics.useMetricMetadata)
local Goals = require(BuildExperience.Analytics.Goals.Goals)
local useGoalMilestones = require(BuildExperience.Analytics.Goals.useGoalMilestones)
local GoalsSectionView = require(script.Parent.GoalsSectionView)
local useGoalLockedActions = require(script.Parent.useGoalLockedActions)
local useGoalClickTelemetry = require(script.Parent.useGoalClickTelemetry)
local useGoalsSectionTelemetry = require(script.Parent.useGoalsSectionTelemetry)
local useGoalsSectionViewModel = require(script.Parent.useGoalsSectionViewModel)
local GoalTypes = require(BuildExperience.Analytics.Goals.GoalTypes)
local FFlagBuildAnalyticsFunnelTrackingCTA = require(BuildExperience.Flags.FFlagBuildAnalyticsFunnelTrackingCTA)
local MetricDetailSheet = require(BuildExperience.Components.Analytics.MetricDetailSheet.MetricDetailSheet)

local set = {}
local list = {}
for _, goal in Goals.Goals do
	for _, metricSummary in goal.metricSummaries do
		if not set[metricSummary.source.query.metric] then
			set[metricSummary.source.query.metric] = true
			table.insert(list, metricSummary.source.query.metric)
		end
	end
	if goal.charts ~= nil then
		for _, chart in goal.charts do
			if not set[chart.id] then
				set[chart.id] = true
				table.insert(list, chart.id)
			end
		end
	end
end

local function GoalsSection(props)
	local testId = props.testId or "GoalsSection"
	local metricMetadata = useMetricMetadata(list)
	local milestones, v = useGoalMilestones(props.universeId)

	local state, setState = React.useState(nil)
	local onClose = React.useCallback(function()
		setState(nil)
	end, {})
	local universeId = props.universeId
	local id = props.window.id
	local goalClickTelemetry = useGoalClickTelemetry(universeId)
	local onGoalSelected = React.useCallback(function(p)
		goalClickTelemetry(p.id)
		setState(p)
	end, { goalClickTelemetry })

	local goalsSectionViewModel = useGoalsSectionViewModel({
		goals = Goals.Goals,
		milestones = milestones,
		onGoalSelected = onGoalSelected,
	})

	local goalLockedActions = useGoalLockedActions(props.universeId)
	local overlays = {}
	local v2 = false
	for k, action in goalLockedActions.actions do
		overlays[k] = action.overlay
		v2 = v2 or action.isLoading == true
	end
	local v3 = v and not v2
	useGoalsSectionTelemetry(universeId, id, v3, goalsSectionViewModel)

	local goals = React.createElement(GoalsSectionView, {
		onOpenChat = if FFlagBuildAnalyticsFunnelTrackingCTA then props.onOpenFunnelChat else nil,
		entries = if v3 then goalsSectionViewModel else {},
		universeId = props.universeId,
		window = props.window,
		latestByMetric = metricMetadata.latestByMetric,
		metadataStatus = metricMetadata.status,
		lockedActions = goalLockedActions.actions,
		layoutOrder = props.layoutOrder,
		testId = testId,
	})
	return React.createElement(React.Fragment, nil, {
		Goals = goals,
		ActionOverlays = React.createElement(React.Fragment, nil, overlays),
		Sheet = if state ~= nil
			then React.createElement(MetricDetailSheet, {
				metrics = state.charts,
				titleKey = state.titleKey,
				universeId = props.universeId,
				window = props.window,
				latestByMetric = metricMetadata.latestByMetric,
				metadataStatus = metricMetadata.status,
				onClose = onClose,
				onOpenChat = props.onOpenChat,
				testId = `{testId}.Sheet`,
			})
			else nil,
	})
end

return GoalsSection