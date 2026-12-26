local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local getFreeTrialOffer = require(RobloxSubscriptionPurchaseApp.Utils.getFreeTrialOffer)

local function isRobloxSubscriptionProductFreeTrial(player): boolean
	return getFreeTrialOffer(player) ~= nil
end

return isRobloxSubscriptionProductFreeTrial