local CommercePurchaseApp = script:FindFirstAncestor("CommercePurchaseApp")
local parent = CommercePurchaseApp.Parent
local React = require(parent.React)
local useScreenSize = require(parent.EconomyCommonCoreScriptHooks).useScreenSize
local useLocalization = require(parent.Localization).Hooks.useLocalization
local UIBlox = require(parent.UIBlox)
local Images = UIBlox.App.ImageSet.Images

local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ErrorCodeEnum = require(CommercePurchaseApp.Enums.ErrorCodeEnum)
local FFlagAddCommerceErrors = require(CommercePurchaseApp.Flags.FFlagAddCommerceErrors)

local byErrorCode = {
	[ErrorCodeEnum.NotPurchasable] = "CoreScripts.CommercePurchasePrompt.ErrorPrompt.NotPurchasable",
}

local byErrorCode2 = {
	[ErrorCodeEnum.NotPurchasable] = {
		title = "CoreScripts.CommercePurchasePrompt.ProductNotAvailable",
		reason = "CoreScripts.CommercePurchasePrompt.ErrorPrompt.NotPurchasable",
	},
	[ErrorCodeEnum.DeviceNotSupported] = {
		title = "CoreScripts.CommercePurchasePrompt.ErrorPrompt.Title.DeviceNotSupported",
		reason = "CoreScripts.CommercePurchasePrompt.ErrorPrompt.Body.DeviceNotSupported",
	},
	[ErrorCodeEnum.AccountNotSupported] = {
		title = "CoreScripts.CommercePurchasePrompt.ErrorPrompt.Title.AccountNotSupported",
		reason = "CoreScripts.CommercePurchasePrompt.ErrorPrompt.Body.AccountNotSupported",
	},
}

local function CommercePurchaseError(props)
	local screenSize = useScreenSize()
	local localization = useLocalization({
		title = if FFlagAddCommerceErrors
			then byErrorCode2[props.errorCode].title
			else "CoreScripts.CommercePurchasePrompt.ErrorPrompt.CantBuy",

		errorReason =
			if FFlagAddCommerceErrors then byErrorCode2[props.errorCode].reason else byErrorCode[props.errorCode],
		dismissCTA = "CoreScripts.CommercePurchasePrompt.ErrorPrompt.DismissCTA",
	})

	return React.createElement(InteractiveAlert, {
		title = localization.title,
		titleIcon = Images["icons/status/error_large"],
		bodyText = localization.errorReason,
		buttonStackInfo = {
			buttons = {
				{
					props = {
						onActivated = props.onDismiss,
						text = localization.dismissCTA,
					},
					isDefaultChild = true,
				},
			},
		},
		position = UDim2.fromScale(0.5, 0.5),
		screenSize = screenSize,
	})
end

return CommercePurchaseError