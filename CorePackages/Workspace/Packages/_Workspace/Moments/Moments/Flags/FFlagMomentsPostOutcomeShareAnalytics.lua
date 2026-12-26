local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

return game:DefineFastFlag("MomentsPostOutcomeShareAnalytics", false)
	and require(parent.SharedFlags).FFlagMomentsPostFeedbackShare