local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local SignalsReact = require(parent.SignalsReact)

local CreatorAnalytics = require(parent.DataHydration.CreatorAnalytics)

local v = {}

local function useGoalMilestones(p: number)
	local fetchGoalMilestones = CreatorAnalytics.getGoalMilestonesStore(false).getAndFetchGoalMilestones(p)
	local signalState = SignalsReact.useSignalState(fetchGoalMilestones.data)
	local signalState2 = SignalsReact.useSignalState(fetchGoalMilestones.status)
	return signalState or v, signalState ~= nil or signalState2 == "Failed"
end

return useGoalMilestones