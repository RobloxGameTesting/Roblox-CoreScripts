local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")

local getRobloxSubscriptionProducts = require(RobloxSubscriptionPurchaseApp.Network.getRobloxSubscriptionProducts)
local isRobloxSubscriptionProductFreeTrial = require(RobloxSubscriptionPurchaseApp.Utils.isRobloxSubscriptionProductFreeTrial)

local function isRobloxPlusFreeTrialEligible(list)
	if type(list) ~= "table" or list[1] == nil then
		return false
	end

	return isRobloxSubscriptionProductFreeTrial(list[1])
end

return isRobloxPlusFreeTrialEligible