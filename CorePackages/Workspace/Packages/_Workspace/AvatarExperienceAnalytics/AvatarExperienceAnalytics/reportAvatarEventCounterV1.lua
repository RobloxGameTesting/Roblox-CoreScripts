local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local getAvatarEventCounterNameWithPlatform = require(script.Parent.getAvatarEventCounterNameWithPlatform)

local function reportAvatarEventCounterV1(p)
	p = getAvatarEventCounterNameWithPlatform(p)
	RbxAnalyticsService:ReportCounter(p, 1)
end

return reportAvatarEventCounterV1