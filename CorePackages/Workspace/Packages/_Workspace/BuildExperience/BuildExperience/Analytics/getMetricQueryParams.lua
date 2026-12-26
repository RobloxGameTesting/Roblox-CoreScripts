local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAnalytics = require(parent.DataHydration.CreatorAnalytics)
local AnalyticsMetric = require(BuildExperience.Analytics.AnalyticsMetric)
local AnalyticsWindow = require(BuildExperience.Analytics.AnalyticsWindow)
local FFlagBuildAnalyticsGoals = require(BuildExperience.Flags.FFlagBuildAnalyticsGoals)

local function getMetricQueryParams(universeId: number, p, p2, endTime: string)
	return {
		universeId = universeId,
		metric = p.id,
		granularity = p2.granularity,
		lookbackSeconds = p2.lookbackSeconds * 2,
		endTime = endTime,
		filters = if FFlagBuildAnalyticsGoals then p.filters else nil,
	}
end

return getMetricQueryParams