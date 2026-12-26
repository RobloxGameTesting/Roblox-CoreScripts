local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local View = Foundation.View

local CreatorAnalytics = require(parent.DataHydration.CreatorAnalytics)
local AnalyticsWindow = require(BuildExperience.Analytics.AnalyticsWindow)
local FFlagBuildAnalyticsFunnelTrackingCTA = require(BuildExperience.Flags.FFlagBuildAnalyticsFunnelTrackingCTA)
local GoalCard = require(script.Parent.GoalCard)
local GoalTypes = require(BuildExperience.Analytics.Goals.GoalTypes)
local useGoalsSectionViewModel = require(script.Parent.useGoalsSectionViewModel)

local function GoalsSectionView(props)
	local testId = props.testId or "GoalsSection"

	local children = {}
	for _, entry in props.entries do
		local goal = entry.goal
		children[goal.id] = React.createElement(GoalCard, {
			onOpenChat = if FFlagBuildAnalyticsFunnelTrackingCTA then props.onOpenChat else nil,
			onActivated = entry.onActivated,
			goal = goal,
			universeId = props.universeId,
			window = props.window,
			latestByMetric = props.latestByMetric,
			metadataStatus = props.metadataStatus,
			isLocked = entry.isLocked,
			lockedActions = props.lockedActions,
			layoutOrder = entry.layoutOrder,
			testId = `{testId}.{goal.id}`,
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col gap-xxlarge size-full-0 auto-y",
		testId = testId,
	}, children)
end

return GoalsSectionView