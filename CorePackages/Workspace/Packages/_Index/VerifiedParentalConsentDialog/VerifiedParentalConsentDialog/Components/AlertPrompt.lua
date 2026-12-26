local VerifiedParentalConsentDialog = script:FindFirstAncestor("VerifiedParentalConsentDialog")
local parent = VerifiedParentalConsentDialog.Parent
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local useLocalization = require(parent.Localization).Hooks.useLocalization

local ButtonType = UIBlox.App.Button.Enum.ButtonType

local function AlertPrompt(props)
	local localization = useLocalization({
		GoToSettings = "Common.VerifiedParentalConsent.Action.GoToSettings",
		Cancel = "Common.VerifiedParentalConsent.Action.Cancel",
		Close = "Common.VerifiedParentalConsent.Action.Close",
	})

	local createElement = React.createElement
	local title = props.title
	local titleIcon = props.titleIcon
	local bodyText = props.bodyText

	local buttons

	if props.isActionable then
		buttons = {
			{
				buttonType = ButtonType.PrimarySystem,
				props = {
					onActivated = if props.onAction then props.onAction else props.onDismiss,
					text = localization.GoToSettings,
				},
			},
			{
				props = {
					onActivated = props.onDismiss,
					text = localization.Cancel,
				},
			},
		}
	else
		buttons = {
			{
				props = {
					onActivated = props.onDismiss,
					text = localization.Close,
				},
			},
		}
	end

	local buttonStackInfo = { buttons = buttons }
	local props2 = {
		title = title,
		titleIcon = titleIcon,
		bodyText = bodyText,
		buttonStackInfo = buttonStackInfo,
		position = UDim2.fromScale(0.5, 0.5),
		screenSize = props.screenSize,
		middleContent = props.middleContent,
	}

	return createElement(InteractiveAlert, props2)
end

return AlertPrompt