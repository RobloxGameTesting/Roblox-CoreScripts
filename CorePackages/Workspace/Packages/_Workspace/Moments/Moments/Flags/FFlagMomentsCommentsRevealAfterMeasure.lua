local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

return game:DefineFastFlag("MomentsCommentsRevealAfterMeasure", false)
	and require(parent.SharedFlags).FFlagMomentsComments