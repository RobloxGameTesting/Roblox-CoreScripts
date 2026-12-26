local CancelSubscriptionApp = script:FindFirstAncestor("CancelSubscriptionApp")
local parent = CancelSubscriptionApp.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator("CancelSubscriptionSucceeded", function(subscriptionId: string)
	return { subscriptionId = subscriptionId }
end)