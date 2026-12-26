local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local FFlagMomentsCreatorFollow = require(parent.SharedFlags).FFlagMomentsCreatorFollow

return game:DefineFastFlag("MomentsHideFollowSuccessToast", false) and FFlagMomentsCreatorFollow