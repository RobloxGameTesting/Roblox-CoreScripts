local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)

local function isPlayableVideoMoment(p): boolean
	if p.metadata.isMomentScene == true then
		return false
	end
	return p.metadata.captureType == Enum.CaptureType.Video
end

return isPlayableVideoMoment