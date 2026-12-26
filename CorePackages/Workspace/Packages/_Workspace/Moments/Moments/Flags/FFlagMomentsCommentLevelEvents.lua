local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

return game:DefineFastFlag("MomentsCommentLevelEvents", false) and require(parent.SharedFlags).FFlagMomentsComments