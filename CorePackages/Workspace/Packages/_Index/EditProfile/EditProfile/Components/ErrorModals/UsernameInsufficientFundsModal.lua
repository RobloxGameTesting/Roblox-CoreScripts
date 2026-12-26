local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local AppPage = require(parent.RobloxAppEnums).AppPage
local useScreenSize = require(parent.RobloxAppHooks).useScreenSize
local Localization = require(parent.Localization)
local TextKeys = require(EditProfile.Common.TextKeys)
local FFlagEditProfileFixFocusNavigation = require(EditProfile.Flags.FFlagEditProfileFixFocusNavigation)
local FocusNavigatorWrapper = require(EditProfile.Utils.FocusNavigatorWrapper)

local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local useLocalization = Localization.Hooks.useLocalization
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local icon = utf8.char(57346)

local function EditDisplayNameErrorModal(props)
	local screenSize = useScreenSize()
	local param = props.navigation.getParam("robux")
	local localization = useLocalization({
		cancelButtonText = TextKeys.CancelButtonText,
		buy = TextKeys.Buy,
		insufficientFunds = TextKeys.InsufficientFunds,
		message = { TextKeys.InsufficientFundsMessage, icon = icon, rbx = param },
	})

	local function onClose()
		props.navigation.goBack()
	end

	local function onActivated()
		props.navigation.navigate(AppPage.PurchaseRobux)
	end

	if FFlagEditProfileFixFocusNavigation then
		return FocusNavigatorWrapper({ onClose = onClose }, {
			React.createElement(InteractiveAlert, {
				screenSize = screenSize,
				title = localization.insufficientFunds,
				bodyText = localization.message,
				buttonStackInfo = {
					buttons = {
						{
							buttonType = ButtonType.Secondary,
							props = {
								onActivated = onClose,
								text = localization.cancelButtonText,
							},
						},
						{
							buttonType = ButtonType.PrimarySystem,
							props = {
								onActivated = onActivated,
								text = localization.buy,
							},
						},
					},
				},
			}),
		})
	end
	return React.createElement(InteractiveAlert, {
		screenSize = screenSize,
		title = localization.insufficientFunds,
		bodyText = localization.message,
		buttonStackInfo = {
			buttons = {
				{
					buttonType = ButtonType.Secondary,
					props = {
						onActivated = onClose,
						text = localization.cancelButtonText,
					},
				},
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						onActivated = onActivated,
						text = localization.buy,
					},
				},
			},
		},
	})
end

return EditDisplayNameErrorModal