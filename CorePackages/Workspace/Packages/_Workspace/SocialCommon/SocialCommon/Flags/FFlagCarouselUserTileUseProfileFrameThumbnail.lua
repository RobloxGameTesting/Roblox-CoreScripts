local parent = script:FindFirstAncestor("SocialCommon").Parent
local GetFFlagProfileFrameThumbnailEnabled = require(parent.SharedFlags).GetFFlagProfileFrameThumbnailEnabled

local defineFastFlag = game:DefineFastFlag("CarouselUserTileUseProfileFrameThumbnail", false)

return defineFastFlag and GetFFlagProfileFrameThumbnailEnabled()