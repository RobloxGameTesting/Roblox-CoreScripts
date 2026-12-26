local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

return game:DefineFastFlag("MomentsCommentTranslation", false) and require(parent.SharedFlags).FFlagMomentsComments