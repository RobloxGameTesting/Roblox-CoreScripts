local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent
local React = require(parent.React)
local useScreenSize = require(parent.RobloxAppHooks).useScreenSize
local useLocalization = require(parent.Localization).Hooks.useLocalization
local UIBlox = require(parent.UIBlox)
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local function CloseOnlyInteractiveAlert(props)
	local screenSize = useScreenSize()

	local localization = useLocalization({ closeButtonText = "Feature.ProfileBadges.action.close" })

	return React.createElement(InteractiveAlert, {
		screenSize = screenSize,
		title = props.title,
		bodyText = props.body,
		buttonStackInfo = {
			buttons = {
				{
					buttonType = ButtonType.Secondary,
					props = {
						onActivated = props.closeAlert,
						text = props.buttonText or localization.closeButtonText,
					},
				},
			},
		},
		onCloseClicked = if props.showCloseButton then props.closeAlert else nil,
	})
end

return CloseOnlyInteractiveAlert