local parent = script:FindFirstAncestor("AvatarExperienceFlags").Parent
local GetFFlagProfileFrameThumbnailEnabled = require(parent.SharedFlags).GetFFlagProfileFrameThumbnailEnabled

local defineFastFlag = game:DefineFastFlag("ControlBarUseProfileFrameThumbnail", false)

return defineFastFlag and GetFFlagProfileFrameThumbnailEnabled()