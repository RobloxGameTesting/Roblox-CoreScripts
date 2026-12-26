local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAnalytics = require(parent.DataHydration.CreatorAnalytics)

local function formatMetricTimestamp(text: string, kind, dict): string
	local _, match, match2, match3, match4 = string.match(text, "(%d+)%-(%d+)%-(%d+)T(%d+):(%d+):%d+")
	if match == nil then
		return text
	end

	if kind == "OneMinute" or kind == "HalfHour" or kind == "OneHour" then
		return `{match3}:{match4}`
	end

	local v = dict[tonumber(match)] or match
	return `{v} {tonumber(match2)}`
end

return formatMetricTimestamp