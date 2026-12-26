local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local React = require(parent.React)

local RobloxPlusUnifiedBuyModalBannerImpression = require(RobloxSubscriptionPurchaseApp.Storage.RobloxPlusUnifiedBuyModalBannerImpression)
local FIntNewBadgeMaximumImpressionCount = require(RobloxSubscriptionPurchaseApp.Flags.FIntNewBadgeMaximumImpressionCount)

local function useRobloxPlusUpsellBannerNewBadgeInteraction(callback)
	local result = React.useState(function()
		return RobloxPlusUnifiedBuyModalBannerImpression.getImpressionCount()
	end)

	local shouldShowNewBadge = result < FIntNewBadgeMaximumImpressionCount

	local onActivated = React.useCallback(function()
		if shouldShowNewBadge then
			RobloxPlusUnifiedBuyModalBannerImpression.incrementImpressionCount()
		end

		callback()
	end, { shouldShowNewBadge, callback })

	return {
		shouldShowNewBadge = shouldShowNewBadge,
		onActivated = onActivated,
	}
end

return useRobloxPlusUpsellBannerNewBadgeInteraction