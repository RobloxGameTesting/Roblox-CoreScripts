local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local React = require(parent.React)

local getRobloxSubscriptionProducts = require(RobloxSubscriptionPurchaseApp.Network.getRobloxSubscriptionProducts)
local isRobloxPlusFreeTrialEligible = require(RobloxSubscriptionPurchaseApp.Utils.isRobloxPlusFreeTrialEligible)

local function useRobloxPlusUpsellBannerViewModel(p)
	local state, setState = React.useState(false)

	React.useEffect(function()
		local flag = false
		getRobloxSubscriptionProducts()
			:andThen(function(p)
				if not flag then
					setState(isRobloxPlusFreeTrialEligible(p))
				end
			end)
			:catch(function()
				if not flag then
					setState(false)
				end
			end)

		return function()
			flag = true
		end
	end, {})

	return {
		actionText = if state then p.freeTrialText else p.subscribeText,
	}
end

return useRobloxPlusUpsellBannerViewModel