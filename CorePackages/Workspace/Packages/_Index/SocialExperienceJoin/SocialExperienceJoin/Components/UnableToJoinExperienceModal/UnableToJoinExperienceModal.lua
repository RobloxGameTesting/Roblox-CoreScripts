local SocialExperienceJoin = script:FindFirstAncestor("SocialExperienceJoin")
local parent = SocialExperienceJoin.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Localization = require(parent.Localization)
local TextKeys = require(SocialExperienceJoin.Common.TextKeys)

local useLocalization = Localization.Hooks.useLocalization
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local function UnableToJoinExperienceModal(props)
	local localization = useLocalization({
		titleText = TextKeys.UnableToJoin,
		bodyText = {
			TextKeys.NoExperienceAccess,
			name = props.userPrimaryName,
		},
		confirmButtonText = TextKeys.ViewDetails,
		cancelButtonText = TextKeys.Cancel,
	})

	return React.createElement(InteractiveAlert, {
		screenSize = props.screenSize,
		title = localization.titleText,
		bodyText = localization.bodyText,
		buttonStackInfo = {
			buttons = {
				{
					buttonType = nil,
					props = {
						text = localization.cancelButtonText,
						onActivated = props.cancel,
					},
				},
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						text = localization.confirmButtonText,
						onActivated = props.openGameDetailsPeekView,
					},
				},
			},
		},
	})
end

return UnableToJoinExperienceModal