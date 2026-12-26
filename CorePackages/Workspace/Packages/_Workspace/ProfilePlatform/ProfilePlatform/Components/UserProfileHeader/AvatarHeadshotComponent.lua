local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local UserTile = require(parent.UserTile).UserTile
local LayoutMode = require(parent.UserTile).LayoutMode
local FoundationImages = require(parent.FoundationImages)
local Images = FoundationImages.Images
local iconsactionseditcopy = Images["icons/actions/edit/copy"]
local Constants = require(ProfilePlatform.Common.Constants)
local Enums = require(ProfilePlatform.Common.Enums)
local useCurrentProfileFriendStatus = require(ProfilePlatform.Hooks.useCurrentProfileFriendStatus)
local SocialCommon = require(parent.SocialCommon)
local convertToFoundationPresenceEnum = SocialCommon.Utils.convertToFoundationPresenceEnum
local useDynamicSizeMargin = require(ProfilePlatform.Hooks.useDynamicSizeMargin)
local useTokens = Foundation.Hooks.useTokens
local FFlagProfileInspectAvatarSlideIn = require(parent.SharedFlags).FFlagProfileInspectAvatarSlideIn
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId

local default = require(parent.ExternalContentSharingProtocol).ExternalContentSharingProtocol.default
local contexts = require(parent.SocialLuaAnalytics).Analytics.Enums.Contexts
local setCurrentToastMessage = require(parent.ToastRodux).Actions.SetCurrentToastMessage
local TextKeys = require(ProfilePlatform.Common.TextKeys)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)
local ProfileBottomSnackbar = require(ProfilePlatform.Components.ProfileBottomSnackbar.ProfileBottomSnackbar)

local FFlagEnableFontStylisticAlternativesOnSocialScreens = require(parent.SharedFlags).FFlagEnableFontStylisticAlternativesOnSocialScreens
local FFlagEnableBlackbirdCheck = require(parent.SharedFlags).FFlagEnableBlackbirdCheck
local FFlagDisableCopyUsernameOnConsole = require(parent.SharedFlags).FFlagDisableCopyUsernameOnConsole
local FFlagEnableUserRecentActivityEntryPoint = require(parent.SharedFlags).FFlagEnableUserRecentActivityEntryPoint
local Responsive = require(parent.Responsive)
local AppPage = require(parent.RobloxAppEnums).AppPage
local useNavigation = require(parent.Navigation).useNavigation

local FFlagProfilePlatformUniformIdentityBadgeSize = require(parent.SharedFlags).FFlagProfilePlatformUniformIdentityBadgeSize
local FFlagTrustedFriendStarEnabled = require(parent.SharedFlags).FFlagTrustedFriendStarEnabled

local UserProfiles = require(parent.UserProfiles)
local useIsRobloxSubscriber = UserProfiles.Hooks.useIsRobloxSubscriber

local getBuilderIconForCurrentPlatform = Foundation.Utility.getBuilderIconForCurrentPlatform

local function AvatarHeadshotComponent(props)
	local tokens = useTokens()
	local showInsignia = FFlagTrustedFriendStarEnabled and props.showInsignia == true
	local dynamicSizeMargin, v = useDynamicSizeMargin()
	local localUserId = useLocalUserId()

	local userId = props.userId
	local flag = userId == tostring(localUserId)

	local userPresenceType
	if flag or not props.userPresenceType then
		userPresenceType = nil
	else
		userPresenceType = convertToFoundationPresenceEnum(props.userPresenceType)
	end

	local subtitle
	if props.username and props.username ~= "" then
		subtitle = if FFlagEnableFontStylisticAlternativesOnSocialScreens
			then `<font features="zero, ss03">@{props.username}</font>`
			else "@" .. props.username
	else
		subtitle = ""
	end

	local dispatch = useDispatch()
	local profileAnalyticsContext = if FFlagTrustedFriendStarEnabled then useProfileAnalyticsContext() else nil
	local state, setState
	if FFlagTrustedFriendStarEnabled then
		state, setState = React.useState(nil)
	end
	local localization = useLocalization({
		usernameCopied = TextKeys.UsernameCopied,
		viewRecentActivity = TextKeys.ViewRecentActivity,
	})

	local builderIcon = React.useMemo(function()
		return getBuilderIconForCurrentPlatform()
	end, {})

	local isRobloxSubscriber
	if FFlagEnableBlackbirdCheck then
		isRobloxSubscriber = useIsRobloxSubscriber(userId)
	end

	local isDirectional = if FFlagDisableCopyUsernameOnConsole
		then Responsive.usePreferredInput() == Responsive.Input.Directional
		else false

	local currentProfileFriendStatus
	if FFlagEnableUserRecentActivityEntryPoint then
		currentProfileFriendStatus = useCurrentProfileFriendStatus()
	end

	local v2
	if FFlagEnableUserRecentActivityEntryPoint then
		v2 = flag or currentProfileFriendStatus == Enums.FriendStatus.Friends
	else
		v2 = false
	end

	local navigation = if FFlagEnableUserRecentActivityEntryPoint then useNavigation() else nil

	local v3 = if FFlagEnableUserRecentActivityEntryPoint
		then React.useCallback(function()
			navigation.navigate(AppPage.UserRecentActivity, {
				userId = props.userId,
				primaryName = props.primaryName,
			})
		end, { navigation, props.userId, props.primaryName })
		else nil

	local callback = React.useCallback(function()
		default:setClipboardText({
			context = contexts.ProfileCard,
			text = props.username,
		})
		if FFlagTrustedFriendStarEnabled and showInsignia then
			profileAnalyticsContext.fireAnalyticsEvent(EventNames.UsernameCopied)
			setState(os.clock())
			return
		end
		dispatch(setCurrentToastMessage({
			toastMessage = localization.usernameCopied,
			isLocalized = true,
			toastIcon = iconsactionseditcopy,
		}))
	end)

	local onClose = if FFlagTrustedFriendStarEnabled
		then React.useCallback(function()
			setState(nil)
		end, {})
		else nil

	local openAboutDetailsSheet = props.openAboutDetailsSheet

	local onTitleStackActivated = if showInsignia and openAboutDetailsSheet
		then function()
			if not isDirectional and props.username and props.username ~= "" then
				callback()
			end
			openAboutDetailsSheet()
		end
		else nil

	local hasGroupTransparency = FFlagProfileInspectAvatarSlideIn and props.groupTransparency ~= nil
	return React.createElement(hasGroupTransparency and "CanvasGroup" or "Frame", {
		Size = UDim2.new(1, 0, 0, Constants.AVATAR_HEADSHOT_HEIGHT),
		Position = UDim2.new(0, 0, 0, -(Constants.AVATAR_HEADSHOT_HEIGHT / 2) - tokens.Gap.Large),
		LayoutOrder = props.layoutOrder,
		BackgroundTransparency = 1,
		GroupTransparency = if hasGroupTransparency then props.groupTransparency else nil,
		[React.Change.AbsoluteSize] = v,
	}, {
		UIPadding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, dynamicSizeMargin),
			PaddingRight = UDim.new(0, dynamicSizeMargin),
		}),
		UserTile = React.createElement(UserTile, {
			layoutOrder = 1,
			userId = props.userId,
			title = props.primaryName,
			isVerified = props.isVerified,
			isPremium = props.isPremium,
			isRobloxAdmin = props.isRobloxAdmin,
			badgeSize = if FFlagProfilePlatformUniformIdentityBadgeSize or showInsignia
				then Foundation.Enums.IconSize.Medium
				else nil,

			subtitle = subtitle,
			contextualInfo = props.platformName,
			contextualInfoIcon = builderIcon,
			layoutMode = LayoutMode.wide,
			userPresenceType = userPresenceType,
			titleStyle = tokens.Typography.HeadingSmall,
			subtitleStyle = tokens.Typography.BodyMedium,
			onSubtitleClicked = if isDirectional then nil else callback,
			trustedConnectionIndicatorEnabled = true,
			isRobloxSubscriber = if FFlagEnableBlackbirdCheck then isRobloxSubscriber else nil,
			extraInfo = if v2 then localization.viewRecentActivity else nil,
			onExtraInfoClicked = if v2 then v3 else nil,
			showInsignia = if showInsignia then true else nil,
			showTrustedLabel = if showInsignia then false else nil,
			onTitleStackActivated = onTitleStackActivated,
		}),
		UsernameCopiedSnackbar = if FFlagTrustedFriendStarEnabled and state ~= nil
			then React.createElement(ProfileBottomSnackbar, {
				titleText = localization.usernameCopied,
				shownAt = state,
				onClose = onClose,
			})
			else nil,
	})
end

return AvatarHeadshotComponent