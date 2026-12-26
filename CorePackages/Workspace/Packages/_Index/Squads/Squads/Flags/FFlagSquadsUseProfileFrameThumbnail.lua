local parent = script:FindFirstAncestor("Squads").Parent
local GetFFlagProfileFrameThumbnailEnabled = require(parent.SharedFlags).GetFFlagProfileFrameThumbnailEnabled

return game:DefineFastFlag("SquadsUseProfileFrameThumbnail", false) and GetFFlagProfileFrameThumbnailEnabled()