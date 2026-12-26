local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

return game:DefineFastFlag("MomentsCommentRowRedesign", false) and require(parent.SharedFlags).FFlagMomentsComments