local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local SignalsReact = require(parent.SignalsReact)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local getInExperienceShopStore = require(InExperienceShop.Stores.getInExperienceShopStore)
local initiateShopItemPurchase = require(InExperienceShop.initiateShopItemPurchase)
local getTrialRedemptionErrorKeys = require(script.Parent.getTrialRedemptionErrorKeys)
local Types = require(InExperienceShop.Types)

local errorCodeSet = {
	FreeTrialAlreadyRedeemed = true,
	GamePassTrialNotEnabled = true,
}

local function useTrialRedemptionErrorDialogViewModel()
	local signalState = SignalsReact.useSignalState(getInExperienceShopStore)
	local signalState2 = SignalsReact.useSignalState(signalState.getTrialRedemptionError)

	local errorCode = if signalState2 ~= nil then signalState2.errorCode else nil
	local trialRedemptionErrorKeys = getTrialRedemptionErrorKeys(errorCode)
	local localization = useLocalization({
		title = trialRedemptionErrorKeys.title,
		body = trialRedemptionErrorKeys.body,
		okText = "CommonUI.Controls.Action.OK",
		buyText = "Feature.Catalog.Action.Buy",
	})

	if signalState2 == nil then
		return nil
	end

	local dismissTrialRedemptionError = signalState.dismissTrialRedemptionError
	if errorCode ~= nil and errorCodeSet[errorCode] then
		local gamePassId = signalState2.gamePassId
		local purchaseContext = signalState2.purchaseContext or {}
		return {
			title = localization.title,
			body = localization.body,
			actionText = localization.buyText,
			onAction = function()
				dismissTrialRedemptionError()
				initiateShopItemPurchase(
					gamePassId,
					"GamePass",
					purchaseContext.shopPageType,
					purchaseContext.categoryLocation
				)
			end,
			onClose = dismissTrialRedemptionError,
		}
	end

	return {
		title = localization.title,
		body = localization.body,
		actionText = localization.okText,
		onAction = dismissTrialRedemptionError,
		onClose = dismissTrialRedemptionError,
	}
end

return useTrialRedemptionErrorDialogViewModel