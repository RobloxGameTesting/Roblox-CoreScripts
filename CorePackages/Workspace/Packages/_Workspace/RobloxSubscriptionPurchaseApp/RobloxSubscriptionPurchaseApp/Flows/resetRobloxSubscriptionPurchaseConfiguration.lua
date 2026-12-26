local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")

local RobloxSubscriptionStore = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionStore)

local function resetRobloxSubscriptionPurchaseConfiguration()
	local robloxSubscriptionStore = RobloxSubscriptionStore.get()
	robloxSubscriptionStore.setPurchaseUIOptions({})
	robloxSubscriptionStore.setPurchaseFlowOptions({})
	robloxSubscriptionStore.setOnFlowComplete(nil)
	robloxSubscriptionStore.setOnBackButtonActivated(nil)
	robloxSubscriptionStore.setOnCtaOverride(nil)
end

return resetRobloxSubscriptionPurchaseConfiguration