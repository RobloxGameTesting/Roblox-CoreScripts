local parent = script.Parent.Parent
local parent2 = parent.Parent

local getMomentsCapabilities = require(parent2.MomentsCommon).Stores.GetMomentsCapabilities

local captureServiceEnableXExperiencePostingApis = game:GetEngineFeature("CaptureServiceEnableXExperiencePostingApis")

local function canCreateMoments()
	return captureServiceEnableXExperiencePostingApis and getMomentsCapabilities(false).getCanCreateMoments(false)
end

return canCreateMoments