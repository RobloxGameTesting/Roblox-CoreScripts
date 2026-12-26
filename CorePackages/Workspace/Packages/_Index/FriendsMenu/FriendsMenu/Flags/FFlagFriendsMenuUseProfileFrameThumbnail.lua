local parent = script:FindFirstAncestor("FriendsMenu").Parent
local GetFFlagProfileFrameThumbnailEnabled = require(parent.SharedFlags).GetFFlagProfileFrameThumbnailEnabled

local defineFastFlag = game:DefineFastFlag("FriendsMenuUseProfileFrameThumbnail", false)

return defineFastFlag and GetFFlagProfileFrameThumbnailEnabled()