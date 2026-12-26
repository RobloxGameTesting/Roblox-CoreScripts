local parent = script:FindFirstAncestor("SocialCarousel").Parent
local GetFFlagProfileFrameThumbnailEnabled = require(parent.SharedFlags).GetFFlagProfileFrameThumbnailEnabled

local defineFastFlag = game:DefineFastFlag("FriendsCarouselProfileFrameEnabled", false)

return defineFastFlag and GetFFlagProfileFrameThumbnailEnabled()