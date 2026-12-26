local parent = script:FindFirstAncestor("AppChat").Parent
local GetFFlagProfileFrameThumbnailEnabled = require(parent.SharedFlags).GetFFlagProfileFrameThumbnailEnabled

return game:DefineFastFlag("AppChatUseProfileFrameThumbnail", false) and GetFFlagProfileFrameThumbnailEnabled()