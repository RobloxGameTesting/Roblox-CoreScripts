local EditProfile = script:FindFirstAncestor("EditProfile")

local parent = EditProfile.Parent
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)

return {
	defaults = {
		throttlingThousandths = game:DefineFastInt("EditProfileAnalyticsThrottlingThousandths", 1000),
		links = "",
	},
}