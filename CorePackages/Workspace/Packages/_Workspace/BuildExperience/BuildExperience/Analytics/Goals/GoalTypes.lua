local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local CreatorAnalytics = require(parent.DataHydration.CreatorAnalytics)
local AnalyticsUnit = require(BuildExperience.Analytics.AnalyticsUnit)
local AnalyticsMetric = require(BuildExperience.Analytics.AnalyticsMetric)
local deriveMetricSummary = require(BuildExperience.Analytics.deriveMetricSummary)
local GoalLockedActionId = require(BuildExperience.Analytics.Goals.GoalLockedActionId)

return {}