local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

return game:DefineFastFlag("MomentsCommentsTitleLoadedCountFloor", false)
	and require(parent.SharedFlags).FFlagMomentsComments