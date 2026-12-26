local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local React = require(parent.React)

local useRobloxPlusUpsellBannerViewModel = require(RobloxSubscriptionPurchaseApp.Hooks.useRobloxPlusUpsellBannerViewModel)

local function RobloxPlusUpsellBanner(props)
	local robloxPlusUpsellBannerViewModel = useRobloxPlusUpsellBannerViewModel({
		subscribeText = props.subscribeText,
		freeTrialText = props.freeTrialText,
	})

	return props.renderBanner({
		message = props.message,
		actionText = robloxPlusUpsellBannerViewModel.actionText,
		onActivated = props.onActivated,
		showPlusIcon = props.showPlusIcon,
		LayoutOrder = props.LayoutOrder,
		testId = props.testId,
	})
end

return React.memo(RobloxPlusUpsellBanner)