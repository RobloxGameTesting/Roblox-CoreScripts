local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Localization = require(parent.Localization)
local NumberLocalization = Localization.NumberLocalization

local AnalyticsUnit = require(BuildExperience.Analytics.AnalyticsUnit)
local formatStatNumber = require(BuildExperience.Analytics.formatStatNumber)
local metricUnitTemplate = require(BuildExperience.Analytics.metricUnitTemplate)

local fillTemplate = metricUnitTemplate.fillTemplate

local function formatNumber(value: number, p, p2: string, kind: string?)
	if kind ~= "Full" then
		return formatStatNumber(value, p, "Abbreviated", p2)
	end

	if p == AnalyticsUnit.Percent then
		return NumberLocalization.localizeDecimal(value * 100, p2, 2)
	elseif p == AnalyticsUnit.Temporal then
		return NumberLocalization.localizeDecimal(value / 60, p2, 2)
	end

	local v = if value == math.floor(value) then 0 else 2
	return NumberLocalization.localizeDecimal(value, p2, v)
end

local function formatMetricValue(p: number, p2, p3: string, p4, p5: string?)
	local formattedNumber = formatNumber(p, p2, p3, p5)
	if p2 == AnalyticsUnit.Percent then
		return fillTemplate(p4.percent, formattedNumber)
	elseif p2 == AnalyticsUnit.Temporal or p2 == AnalyticsUnit.Minutes then
		return fillTemplate(p4.duration, formattedNumber)
	end
	return formattedNumber
end

return formatMetricValue