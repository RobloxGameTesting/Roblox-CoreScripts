local BuildExperience = script:FindFirstAncestor("BuildExperience")

local parent = BuildExperience.Parent

local Cryo = require(parent.Cryo)

local CreatorAnalytics = require(parent.DataHydration.CreatorAnalytics)
local GoalTypes = require(BuildExperience.Analytics.Goals.GoalTypes)

local function isReached(p, milestones) -- 2 equivalent calls inferred from this helper
	return p.requiredMilestone == nil or milestones[p.requiredMilestone]
end

local function withReachedMilestoneItems(goal, milestones)
	local filtered = Cryo.List.filter(goal.metricSummaries, function(metricSummary)
		return isReached(metricSummary, milestones) -- inferred equivalent call
	end)
	local charts = goal.charts
	local filtered2 = if charts ~= nil
		then Cryo.List.filter(charts, function(chart)
			return isReached(chart, milestones) -- inferred equivalent call
		end)
		else nil

	if #filtered == #goal.metricSummaries and (filtered2 == nil or charts == nil or #filtered2 == #charts) then
		return goal
	end
	return Cryo.Dictionary.join(goal, { metricSummaries = filtered, charts = filtered2 })
end

local function useGoalsSectionViewModel(data)
	local result = {}

	local foundIsLocked = false
	for layoutOrder, goal in data.goals do
		local goal2 = withReachedMilestoneItems(goal, data.milestones)
		local isLocked = foundIsLocked or not data.milestones[goal2.unlockMilestone]
		local onActivated
		local onGoalSelected = data.onGoalSelected
		if onGoalSelected ~= nil and goal2.charts ~= nil and #goal2.charts > 0 then
			onActivated = function()
				onGoalSelected(goal2)
			end
		end
		table.insert(result, {
			goal = goal2,
			isLocked = isLocked,
			layoutOrder = layoutOrder,
			onActivated = onActivated,
		})
		foundIsLocked = isLocked
	end

	return result
end

return useGoalsSectionViewModel