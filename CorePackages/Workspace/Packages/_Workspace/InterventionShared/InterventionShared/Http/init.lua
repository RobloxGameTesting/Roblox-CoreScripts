local InterventionShared = script:FindFirstAncestor("InterventionShared")
local parent = InterventionShared.Parent

return {
	GetModerationDetail = require(parent.UniversalFeatureRestrictions.GetModerationDetail),
	PostDismissIntervention = require(script.PostDismissIntervention),
}