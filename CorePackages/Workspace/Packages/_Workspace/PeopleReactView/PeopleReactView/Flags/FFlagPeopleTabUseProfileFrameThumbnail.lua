local parent = script:FindFirstAncestor("PeopleReactView").Parent
local GetFFlagProfileFrameThumbnailEnabled = require(parent.SharedFlags).GetFFlagProfileFrameThumbnailEnabled

return game:DefineFastFlag("PeopleTabUseProfileFrameThumbnail", false) and GetFFlagProfileFrameThumbnailEnabled()