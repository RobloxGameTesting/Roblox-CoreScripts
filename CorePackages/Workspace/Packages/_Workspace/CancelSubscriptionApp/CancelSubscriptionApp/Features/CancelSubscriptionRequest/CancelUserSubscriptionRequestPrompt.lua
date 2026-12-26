local CancelSubscriptionApp = script:FindFirstAncestor("CancelSubscriptionApp")
local parent = CancelSubscriptionApp.Parent
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useScreenSize = require(parent.EconomyCommonCoreScriptHooks).useScreenSize

local options = {
	heading = "CoreScripts.CancelUserSubscriptionPrompt.RequestPrompt.Heading",
	bodyText = "CoreScripts.CancelUserSubscriptionPrompt.RequestPrompt.Body",
	noButtonText = "CoreScripts.CancelUserSubscriptionPrompt.RequestPrompt.DontCancelButton",
	yesButtonText = "CoreScripts.CancelUserSubscriptionPrompt.RequestPrompt.YesCancelButton",
}

local function CancelUserSubscriptionRequestPrompt(props)
	local localization = useLocalization(options)
	local bodyText = localization.bodyText:gsub("{date}", props.expirationDate)
	return React.createElement(InteractiveAlert, {
		title = localization.heading,
		bodyText = bodyText,
		buttonStackInfo = {
			forcedFillDirection = Enum.FillDirection.Horizontal,
			buttons = {
				{
					props = {
						onActivated = props.onCancel or function() end,
						text = localization.noButtonText,
						delayInputSeconds = 0.75,
						[React.Tag] = "data-testid=CancelSubscriptionApp_DontCancelButton",
					},
					isDefaultChild = true,
				},
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						onActivated = props.onConfirm or function() end,
						text = localization.yesButtonText,
						delayInputSeconds = 0.75,
						[React.Tag] = "data-testid=CancelSubscriptionApp_YesCancelButton",
					},
					isDefaultChild = false,
				},
			},
		},
		position = UDim2.fromScale(0.5, 0.5),
		screenSize = useScreenSize(),
	})
end

return CancelUserSubscriptionRequestPrompt