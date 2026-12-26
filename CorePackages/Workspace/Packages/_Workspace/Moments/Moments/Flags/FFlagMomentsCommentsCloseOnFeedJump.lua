local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

return game:DefineFastFlag("MomentsCommentsCloseOnFeedJump", false) and require(parent.SharedFlags).FFlagMomentsComments