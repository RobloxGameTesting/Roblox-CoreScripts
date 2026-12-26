local BuildExperience = script:FindFirstAncestor("BuildExperience")

local AnalyticsUnit = require(BuildExperience.Analytics.AnalyticsUnit)
local formatStatNumber = require(BuildExperience.Analytics.formatStatNumber)

local function metricValueRoundsToZero(value: number, p, p2, p3: string): boolean
	return formatStatNumber(math.abs(value), p, p2, p3) == formatStatNumber(0, p, p2, p3)
end

return metricValueRoundsToZero