local CancelSubscriptionApp = script:FindFirstAncestor("CancelSubscriptionApp")
local parent = CancelSubscriptionApp.Parent
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local useLocalization = require(parent.Localization).Hooks.useLocalization
local iconsstatuserror_large = UIBlox.App.ImageSet.Images["icons/status/error_large"]
local useScreenSize = require(parent.EconomyCommonCoreScriptHooks).useScreenSize

local ErrorStateEnum = require(CancelSubscriptionApp.Enums.ErrorStateEnum)

local headings = {
	[ErrorStateEnum.Expiring] = "CoreScripts.CancelUserSubscriptionPrompt.ExpiringPrompt.Heading",
	[ErrorStateEnum.Unsubscribed] = "CoreScripts.CancelUserSubscriptionPrompt.UnsubscribedPrompt.Heading",
	[ErrorStateEnum.ErrorCancelling] = "CoreScripts.CancelUserSubscriptionPrompt.ErrorCancellingPrompt.Heading",
}

local bodyTexts = {
	[ErrorStateEnum.Expiring] = "CoreScripts.CancelUserSubscriptionPrompt.ExpiringPrompt.Body",
	[ErrorStateEnum.Unsubscribed] = "CoreScripts.CancelUserSubscriptionPrompt.UnsubscribedPrompt.Body",
	[ErrorStateEnum.ErrorCancelling] = "CoreScripts.CancelUserSubscriptionPrompt.ErrorCancellingPrompt.Body",
}

local function CancelUserSubscriptionErrorPrompt(props)
	local localization = useLocalization({
		heading = headings[props.errorState],
		bodyText = bodyTexts[props.errorState],
		buttonText = "CoreScripts.CancelUserSubscriptionPrompt.Error.ButtonText",
	})

	return React.createElement(InteractiveAlert, {
		title = localization.heading,
		titleIcon = iconsstatuserror_large,
		bodyText = localization.bodyText,
		buttonStackInfo = {
			buttons = {
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						onActivated = props.onDismiss or function() end,
						text = localization.buttonText,
						delayInputSeconds = 0.75,
						[React.Tag] = "data-testid=CancelSubscriptionApp_OkButton",
					},
					isDefaultChild = true,
				},
			},
		},
		position = UDim2.fromScale(0.5, 0.5),
		screenSize = useScreenSize(),
	})
end

return CancelUserSubscriptionErrorPrompt