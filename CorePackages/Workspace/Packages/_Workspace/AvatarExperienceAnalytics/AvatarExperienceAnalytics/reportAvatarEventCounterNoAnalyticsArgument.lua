local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local getAvatarEventCounterNameWithPlatform = require(script.Parent.getAvatarEventCounterNameWithPlatform)

local function reportAvatarEventCounterNoAnalyticsArgument(p: string)
	if not p then
		RbxAnalyticsService:ReportCounter("AvatarExperienceCounterMiss", 1)
		return
	end
	local avatarEventCounterName = getAvatarEventCounterNameWithPlatform(p)
	RbxAnalyticsService:ReportCounter(avatarEventCounterName, 1)
end

return reportAvatarEventCounterNoAnalyticsArgument