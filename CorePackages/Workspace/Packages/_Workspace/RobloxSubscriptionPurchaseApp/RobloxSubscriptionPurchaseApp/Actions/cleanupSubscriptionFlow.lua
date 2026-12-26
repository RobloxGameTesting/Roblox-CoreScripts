local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")

local RobloxSubscriptionStore = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionStore)

local function cleanupSubscriptionFlow()
	local robloxSubscriptionStore = RobloxSubscriptionStore.get()

	robloxSubscriptionStore.triggerUnmountUI()
	RobloxSubscriptionStore.cleanup()
end

return cleanupSubscriptionFlow