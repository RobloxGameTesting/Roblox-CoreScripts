local parent = script:FindFirstAncestor("UserSearch").Parent
local GetFFlagProfileFrameThumbnailEnabled = require(parent.SharedFlags).GetFFlagProfileFrameThumbnailEnabled

local defineFastFlag = game:DefineFastFlag("UserSearchUseProfileFrameThumbnail", false)

return defineFastFlag and GetFFlagProfileFrameThumbnailEnabled()