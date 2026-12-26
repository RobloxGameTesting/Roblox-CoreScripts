local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local GoalMetricRowView = require(script.Parent.GoalMetricRowView)
local useGoalMetricRowViewModel = require(script.Parent.useGoalMetricRowViewModel)

local function GoalMetricRow(p)
	local goalMetricRowViewModel = useGoalMetricRowViewModel(p)
	return React.createElement(GoalMetricRowView, goalMetricRowViewModel)
end

return GoalMetricRow