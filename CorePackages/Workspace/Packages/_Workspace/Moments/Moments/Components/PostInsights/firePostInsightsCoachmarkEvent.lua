local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Players = game:GetService("Players")

local MomentsCommon = require(parent.MomentsCommon)

local function firePostInsightsCoachmarkEvent(p: string)
	MomentsCommon.Analytics.fireAnalyticsEvent(p, {
		userId = tostring(if Players.LocalPlayer then Players.LocalPlayer.UserId else 0),
		timestamp = tostring(os.time()),
		identifier = "moments_post_insights",
	})
end

return firePostInsightsCoachmarkEvent