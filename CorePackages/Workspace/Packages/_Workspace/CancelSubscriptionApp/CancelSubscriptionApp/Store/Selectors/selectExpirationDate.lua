local CancelSubscriptionApp = script:FindFirstAncestor("CancelSubscriptionApp")

local Types = require(CancelSubscriptionApp.Store.Types)

local function selectExpirationDate(value)
	return value.expirationDate
end

return selectExpirationDate