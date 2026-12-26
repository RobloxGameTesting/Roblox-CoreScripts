local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

return game:DefineFastFlag("MomentsCommentsScrollToPostedComment", false)
	and require(parent.SharedFlags).FFlagMomentsComments