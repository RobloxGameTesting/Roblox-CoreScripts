local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

return game:DefineFastFlag("MomentsCommentActionsRealtime", false) and require(parent.SharedFlags).FFlagMomentsComments