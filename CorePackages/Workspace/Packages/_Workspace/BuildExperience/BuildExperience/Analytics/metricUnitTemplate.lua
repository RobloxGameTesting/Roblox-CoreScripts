local BuildExperience = script:FindFirstAncestor("BuildExperience")

local AnalyticsKeys = require(BuildExperience.Analytics.AnalyticsKeys)
local AnalyticsUnit = require(BuildExperience.Analytics.AnalyticsUnit)

local function templateFor(p)
	if p == AnalyticsUnit.Percent then
		return AnalyticsKeys.ANALYTICS_PERCENT_TEMPLATE
	elseif p == AnalyticsUnit.Minutes then
		return AnalyticsKeys.ANALYTICS_DURATION_MINUTES_TEMPLATE
	elseif p == AnalyticsUnit.Temporal then
		return AnalyticsKeys.ANALYTICS_DURATION_TEMPLATE
	end
	return nil
end

local function fillTemplate(text: string, p: string)
	return (string.gsub(text, "{number}", function()
		return p
	end))
end

return {
	templateFor = templateFor,
	fillTemplate = fillTemplate,
}