local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local useScreenSize = require(parent.RobloxAppHooks).useScreenSize
local TextKeys = require(EditProfile.Common.TextKeys)
local Constants = require(EditProfile.Common.Constants)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local RobloxAppNavigation = require(parent.RobloxAppNavigation)
local useNavigationProps = RobloxAppNavigation.useNavigationProps
local useNavigation = require(parent.Navigation).useNavigation
local FocusNavigatorWrapper = require(EditProfile.Utils.FocusNavigatorWrapper)
local FFlagEditProfileFixFocusNavigation = require(EditProfile.Flags.FFlagEditProfileFixFocusNavigation)

local function EditSocialNetworksErrorModal()
	local navigationProps = useNavigationProps(function(_, p)
		return { errorCode = p.errorCode }
	end)

	local navigation = useNavigation()
	local screenSize = useScreenSize()
	local localization = useLocalization({
		title = TextKeys.SocialNetworksError,
		InvalidFacebook = TextKeys.InvalidFacebook,
		InvalidX = TextKeys.InvalidX,
		InvalidYouTube = TextKeys.InvalidYouTube,
		InvalidTwitch = TextKeys.InvalidTwitch,
		InvalidGuilded = TextKeys.InvalidGuilded,
		OK = TextKeys.OK,
	})
	local bodyTexts = {
		[Constants.SocialNetworksErrorCodes.Facebook] = localization.InvalidFacebook,
		[Constants.SocialNetworksErrorCodes.Twitter] = localization.InvalidX,
		[Constants.SocialNetworksErrorCodes.YouTube] = localization.InvalidYouTube,
		[Constants.SocialNetworksErrorCodes.Twitch] = localization.InvalidTwitch,
		[Constants.SocialNetworksErrorCodes.Guilded] = localization.InvalidGuilded,
	}
	local bodyText = bodyTexts[navigationProps.errorCode]

	local function onClose()
		navigation.goBack()
	end

	if FFlagEditProfileFixFocusNavigation then
		return FocusNavigatorWrapper({ onClose = onClose }, {
			React.createElement(InteractiveAlert, {
				screenSize = screenSize,
				title = localization.title,
				bodyText = bodyText,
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
		title = localization.title,
		bodyText = bodyText,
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

return EditSocialNetworksErrorModal