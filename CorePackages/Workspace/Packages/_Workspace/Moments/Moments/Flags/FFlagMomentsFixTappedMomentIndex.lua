local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

return game:DefineFastFlag("MomentsFixTappedMomentIndex", false)
	and require(parent.SharedFlags).FFlagMomentsOptimisticProfilePending
	and require(script.Parent.FFlagMomentsModeratedMomentPage)