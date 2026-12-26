local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Localization = require(parent.Localization)
local NumberLocalization = Localization.NumberLocalization

local AnalyticsUnit = require(BuildExperience.Analytics.AnalyticsUnit)
local roundToDecimals = require(BuildExperience.Analytics.roundToDecimals)
local FFlagBuildAnalyticsTwoDecimalPlaces = require(BuildExperience.Flags.FFlagBuildAnalyticsTwoDecimalPlaces)

local function formatNumber(p: number, kind: string?, p2: string)
	if kind == "Regular" then
		return NumberLocalization.localizeDecimal(p, p2, 2)
	end
	if FFlagBuildAnalyticsTwoDecimalPlaces then
		return NumberLocalization.abbreviateDecimal(p, p2, 2)
	end
	return NumberLocalization.abbreviate(p, p2)
end

local function formatStatNumber(p: number, p2, value: string?, p3: string)
	if p2 == AnalyticsUnit.Minutes then
		return NumberLocalization.localizeDecimal(p, p3, 2)
	elseif p2 == AnalyticsUnit.Percent then
		return formatNumber(p * 100, value, p3)
	elseif p2 == AnalyticsUnit.Temporal then
		local v = p / 60
		if math.abs(v) < 1 then
			local result = roundToDecimals(v, 2)
			return NumberLocalization.localizeDecimal(result, p3, 2)
		end

		local v2 = if FFlagBuildAnalyticsTwoDecimalPlaces then 2 else 1
		return formatNumber(roundToDecimals(v, v2), value, p3)
	end
	return formatNumber(p, value, p3)
end

return formatStatNumber