local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")

local RobloxSubscriptionStore = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionStore)

local function resetPerFlowState()
	local robloxSubscriptionStore = RobloxSubscriptionStore.get()
	robloxSubscriptionStore.setMembershipConfigSnapshot(nil)
end

return resetPerFlowState