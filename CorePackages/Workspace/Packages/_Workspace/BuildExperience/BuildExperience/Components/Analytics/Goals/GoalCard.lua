local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local View = Foundation.View
local Text = Foundation.Text

local CreatorAnalytics = require(parent.DataHydration.CreatorAnalytics)
local AnalyticsWindow = require(BuildExperience.Analytics.AnalyticsWindow)
local FFlagBuildAnalyticsFunnelTrackingCTA = require(BuildExperience.Flags.FFlagBuildAnalyticsFunnelTrackingCTA)
local GoalTypes = require(BuildExperience.Analytics.Goals.GoalTypes)
local GoalLockedContent = require(script.Parent.GoalLockedContent)
local GoalMetricRow = require(script.Parent.GoalMetricRow)

local function GoalCard(props)
	local testId = props.testId or "GoalCard"
	local goal = props.goal

	local titleKeysById = { title = goal.titleKey }
	for _, metricSummary in goal.metricSummaries do
		titleKeysById[metricSummary.id] = metricSummary.titleKey
	end
	local localization = useLocalization(titleKeysById)

	local children = {}
	for layoutOrder, summary in goal.metricSummaries do
		local latestAvailableTime
		if props.latestByMetric ~= nil then
			latestAvailableTime = props.latestByMetric[summary.source.query.metric]
		end

		children[summary.id] = React.createElement(GoalMetricRow, {
			onOpenChat = if FFlagBuildAnalyticsFunnelTrackingCTA then props.onOpenChat else nil,
			title = localization[summary.id],
			universeId = props.universeId,
			summary = summary,
			window = props.window,
			latestAvailableTime = latestAvailableTime,
			metadataStatus = props.metadataStatus,
			layoutOrder = layoutOrder,
			testId = `{testId}.{summary.id}`,
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col gap-large size-full-0 auto-y",
		testId = testId,
	}, {
		Heading = React.createElement(Text, {
			LayoutOrder = 1,
			Text = localization.title,
			tag = "size-full-0 auto-y text-heading-small text-align-x-left content-emphasis",
			testId = `{testId}.Heading`,
		}),
		Card = React.createElement(
			View,
			{
				LayoutOrder = 2,
				onActivated = if not props.isLocked then props.onActivated else nil,
				tag = "col gap-large size-full-0 auto-y padding-large stroke-standard stroke-default radius-large",
				testId = `{testId}.Card`,
			},
			if props.isLocked then {
				Locked = React.createElement(GoalLockedContent, {
					locked = goal.locked,
					actionHandlers = props.lockedActions,
					goalId = goal.id,
					universeId = props.universeId,
					testId = `{testId}.Locked`,
				}),
			} else children
		),
	})
end

return GoalCard