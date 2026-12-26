local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local Enums = require(ProfilePlatform.Common.Enums)
local AppPage = require(parent.RobloxAppEnums).AppPage
local UIBlox = require(parent.UIBlox)
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local useStyle = UIBlox.Core.Style.useStyle
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local RobloxAppNavigation = require(parent.RobloxAppNavigation)
local useNavigationProps = RobloxAppNavigation.useNavigationProps
local useScreenSize = require(parent.RobloxAppHooks).useScreenSize
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local TextKeys = require(ProfilePlatform.Common.TextKeys)
local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local NavigationRodux = require(parent.NavigationRodux)
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch
local navigationCommands = if FFlagSignalsNavP3Dispatch then RobloxAppNavigation.NavigationCommands else nil
local Navigation = require(parent.Navigation)
local useNavigation = Navigation.useNavigation
local getProfilePlatform = require(ProfilePlatform.Networking.getProfilePlatform)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local getAvailableCommunityComponents = require(ProfilePlatform.Hooks.getAvailableCommunityComponents)
local FFlagEnableGroupHeader = require(parent.SharedFlags).FFlagEnableGroupHeader

return function(p)
	local style = useStyle()
	local dispatch = useDispatch()
	local navigation = useNavigation()
	local profileType
	local profileId
	if not FFlagEnableGroupHeader then
		local profileWrapperContext = useProfileWrapperContext()
		profileType = profileWrapperContext.profileType
		profileId = profileWrapperContext.profileId
	end
	local screenSize = useScreenSize()

	local onClose = if FFlagEnableGroupHeader then p.onClose else nil

	local localization = useLocalization({
		continue = TextKeys.Continue,
		cancel = TextKeys.Cancel,
		verificationRequired = TextKeys.VerificationRequired,
		contentTextHigh = TextKeys.ContentTextHigh,
		contentTextMedium = TextKeys.ContentTextMedium,
		contentTextLow = TextKeys.ContentTextLow,
	})

	local navigationProps = if FFlagEnableGroupHeader
		then { disabledReason = p.disabledReason }
		else useNavigationProps(function(_, p)
			return { disabledReason = p.disabledReason }
		end)

	local onActivated = React.useCallback(function()
		local v = {
			name = AppPage.GenericWebPage,
			detail = UrlBuilder.static.settings.account(),
			extraProps = {
				title = localization.verificationRequired,
				onClose = function()
					navigation.goBack()
					if FFlagEnableGroupHeader then
						if onClose then
							onClose()
						end
					else
						dispatch(getProfilePlatform.API({
							profileType = profileType,
							profileId = profileId,
							components = getAvailableCommunityComponents(),
							includeComponentOrdering = true,
						}))
					end
				end,
			},
		}
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			dispatch(NavigateDown(v))
		end
	end, { dispatch, localization, navigation, onClose })

	local onActivated2 = React.useCallback(function()
		navigation.goBack()
	end, { navigation })

	local texts = {
		[Enums.DisabledReasons.InsufficientVerificationLevelHigh] = localization.contentTextHigh,
		[Enums.DisabledReasons.InsufficientVerificationLevelMedium] = localization.contentTextMedium,
		[Enums.DisabledReasons.InsufficientVerificationLevelLow] = localization.contentTextLow,
	}

	return React.createElement(InteractiveAlert, {
		title = localization.verificationRequired,
		screenSize = screenSize,
		middleContent = function()
			return React.createElement("Frame", {
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.XY,
			}, {
				Content = React.createElement(StyledTextLabel, {
					layoutOrder = 1,
					text = texts[navigationProps.disabledReason],
					fontStyle = style.Font.Body,
					colorStyle = style.Theme.TextDefault,
					size = UDim2.fromScale(1, 0),
					automaticSize = Enum.AutomaticSize.Y,
					fluidSizing = false,
				}),
			})
		end,

		buttonStackInfo = {
			buttons = {
				{
					buttonType = ButtonType.Secondary,
					props = {
						onActivated = onActivated2,
						text = localization.cancel,
					},
				},
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						onActivated = onActivated,
						text = localization.continue,
					},
				},
			},
			forcedFillDirection = Enum.FillDirection.Horizontal,
		},
	})
end