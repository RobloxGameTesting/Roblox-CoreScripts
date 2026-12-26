local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local UrlBase = require(parent.UrlBuilder).UrlBase

local FStringBuildAnalyticsGoalMilestonesFeatureName = require(script.Parent.FStringBuildAnalyticsGoalMilestonesFeatureName)
local GoalMilestonesTypes = require(script.Parent.GoalMilestonesTypes)

local function toMilestones(p, FStringBuildAnalyticsGoalMilestonesFeatureName: string)
	local milestones = {}

	for _, feature in p.features or {} do
		if feature.name == FStringBuildAnalyticsGoalMilestonesFeatureName then
			for k, text in feature.values or {} do
				milestones[k] = string.lower(text) == "true"
			end
		end
	end

	return milestones
end

local function fetchGoalMilestones(p: number, options)
	local options2 = options or {}
	local baseUrl = options2.baseUrl or UrlBase.APIS
	local FStringBuildAnalyticsGoalMilestonesFeatureName2 = FStringBuildAnalyticsGoalMilestonesFeatureName

	local fetched = HttpClient.fetch({
		method = "GET",
		url = `{baseUrl}/analytics-features/v1/universes/{p}/features?featureNames={FStringBuildAnalyticsGoalMilestonesFeatureName2}`,
		analyticsKey = "analytics-features.goal-milestones.get",
		network = options2.network,
		decode = function(text)
			return toMilestones(text, FStringBuildAnalyticsGoalMilestonesFeatureName2)
		end,
	})

	return HttpClient.asPromise(fetched)
end

return fetchGoalMilestones