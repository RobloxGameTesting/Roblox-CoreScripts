local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local useScreenSize = require(parent.RobloxAppHooks).useScreenSize
local TextKeys = require(EditProfile.Common.TextKeys)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local FFlagEditProfileFixFocusNavigation = require(EditProfile.Flags.FFlagEditProfileFixFocusNavigation)
local useDisplayNameText = require(EditProfile.Hooks.useDisplayNameText)
local FocusNavigatorWrapper = require(EditProfile.Utils.FocusNavigatorWrapper)

local function EditDisplayNameErrorModal(props)
	local screenSize = useScreenSize()
	local displayNameText = useDisplayNameText()
	local localization = useLocalization({ OK = TextKeys.OK })

	local function onClose()
		props.navigation.goBack()
	end

	if FFlagEditProfileFixFocusNavigation then
		return FocusNavigatorWrapper({ onClose = onClose }, {
			React.createElement(InteractiveAlert, {
				screenSize = screenSize,
				title = displayNameText.displayNameEditMessage,
				bodyText = displayNameText.displayNameCoolDownMessage,
				buttonStackInfo = {
					buttons = {
						{
							buttonType = ButtonType.PrimarySystem,
							props = {
								onActivated = onClose,
								text = localization.OK,
							},
						},
					},
				},
			}),
		})
	end
	return React.createElement(InteractiveAlert, {
		screenSize = screenSize,
		title = displayNameText.displayNameEditMessage,
		bodyText = displayNameText.displayNameCoolDownMessage,
		buttonStackInfo = {
			buttons = {
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						onActivated = onClose,
						text = localization.OK,
					},
				},
			},
		},
	})
end

return EditDisplayNameErrorModal