local SocialLuaAnalytics = script:FindFirstAncestor("SocialLuaAnalytics")
local parent = SocialLuaAnalytics.Parent

local Cryo = require(parent.Cryo)
local EventTypes = require(SocialLuaAnalytics.Analytics.Enums).EventTypes

local function createDiagMetricString(p: string?, options): string
	local v = p or EventTypes.LoadingTime
	local options2 = options or {}

	return table.concat(
		Cryo.Dictionary.values({
			v,
			options2.fetch,
			options2.nextPage and "nextPage" or nil,
			options2.status,
		}),
		"_"
	)
end

return createDiagMetricString