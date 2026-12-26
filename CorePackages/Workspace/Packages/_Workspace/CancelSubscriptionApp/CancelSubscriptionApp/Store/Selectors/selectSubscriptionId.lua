local CancelSubscriptionApp = script:FindFirstAncestor("CancelSubscriptionApp")

local Types = require(CancelSubscriptionApp.Store.Types)

local function selectSubscriptionId(p)
	return p.subscriptionId
end

return selectSubscriptionId