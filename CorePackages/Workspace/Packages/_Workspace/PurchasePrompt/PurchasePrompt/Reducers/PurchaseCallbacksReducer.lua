local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local PurchasePromptDeps = require(parent.PurchasePromptDeps)
local Rodux = PurchasePromptDeps.Rodux

local SetPurchaseCallbacks = require(PurchasePrompt.Actions.SetPurchaseCallbacks)

local FFlagAddOnRobloxSubscriptionUpsellSuccessCallbackToUnifiedPurchaseModal = require(PurchasePrompt.Parent.SharedFlags).FFlagAddOnRobloxSubscriptionUpsellSuccessCallbackToUnifiedPurchaseModal

local reducer = Rodux.createReducer({}, {
	[SetPurchaseCallbacks.name] = function(_, p)
		return {
			onFlowComplete = p.purchaseCallbacks.onFlowComplete,
			onPurchaseSuccess = p.purchaseCallbacks.onPurchaseSuccess,
			onBuyItemButtonMounted = p.purchaseCallbacks.onBuyItemButtonMounted,
			onPurchaseAttempt = p.purchaseCallbacks.onPurchaseAttempt,
			onRobloxSubscriptionUpsellSuccess = if FFlagAddOnRobloxSubscriptionUpsellSuccessCallbackToUnifiedPurchaseModal
				then p.purchaseCallbacks.onRobloxSubscriptionUpsellSuccess
				else nil,

			fetchProductInfo = p.purchaseCallbacks.fetchProductInfo,
			onLaunchAfterPurchase = p.purchaseCallbacks.onLaunchAfterPurchase,
		}
	end,
})

return reducer