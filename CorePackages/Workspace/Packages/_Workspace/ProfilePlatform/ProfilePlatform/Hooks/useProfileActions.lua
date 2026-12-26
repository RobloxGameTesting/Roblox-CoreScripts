local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local Navigation = require(parent.Navigation)
local SocialExperienceJoin = require(parent.SocialExperienceJoin)
local SharedFlags = require(parent.SharedFlags)
local FFlagEnableFriendsWidgetDeepLink = SharedFlags.FFlagEnableFriendsWidgetDeepLink

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useNavigation = Navigation.useNavigation

local useLocalization = require(parent.Localization).Hooks.useLocalization
local useJoinUserInExperience = SocialExperienceJoin.useJoinUserInExperience
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local ProfileShareLinks = require(parent.ProfileShareLinks)
local contexts = require(parent.SocialLuaAnalytics).Analytics.Enums.Contexts

local TextKeys = require(ProfilePlatform.Common.TextKeys)

local useAboutSections = require(ProfilePlatform.Hooks.useAboutSections)
local useActionsComponentRequest = require(ProfilePlatform.Hooks.useActionsComponentRequest)
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)
local useProfileJson = require(ProfilePlatform.Hooks.useProfileJson)
local viewerOwnsOpenCommunity = require(ProfilePlatform.Utils.viewerOwnsOpenCommunity)
local Enums = require(ProfilePlatform.Common.Enums)
local useProfileShareLink = ProfileShareLinks.Hooks.useProfileShareLink
local useShortUrl = ProfileShareLinks.Hooks.useShortUrl
local useGetOrGenerateLinkUrl = ProfileShareLinks.Hooks.useGetOrGenerateLinkUrl
local useEffectOnce = RoactUtils.Hooks.useEffectOnce

local FFlagFriendsCallingClientGate_DEV = SharedFlags.FFlagFriendsCallingClientGate_DEV

local useIsCallButtonDisabled =
	if FFlagFriendsCallingClientGate_DEV then require(parent.FriendsCalling.useIsCallButtonDisabled) else nil

local FFlagProfilePlatformAddTC = SharedFlags.FFlagProfilePlatformAddTC

local FFlagEnablePlatformProfileContextualMenuOption = require(parent.SharedFlags).FFlagEnablePlatformProfileContextualMenuOption
local FFlagProfilePlatformNewProfileHeader = SharedFlags.FFlagProfilePlatformNewProfileHeader
local FFlagProfileAboutDetailsUseSheet = SharedFlags.FFlagProfileAboutDetailsUseSheet
local useGetPresenceByUserId = require(parent.FriendsCommon).Hooks.useGetPresenceByUserId

local FFlagProfilePlatformRefreshActionsRespectPolicies = require(ProfilePlatform.Flags.FFlagProfilePlatformRefreshActionsRespectPolicies)

local FFlagProfilePlatformEnableCurrencyTransfer = SharedFlags.FFlagProfilePlatformEnableCurrencyTransfer
local FFlagProfilePlatformEnableTradeItems = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableTradeItems)

local FFlagProfilePlatformEnableEditAppearanceMenu = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableEditAppearanceMenu)

local FFlagProfilePlatformEditBackgroundMenuItem = require(ProfilePlatform.Flags.FFlagProfilePlatformEditBackgroundMenuItem)
local FFlagProfilePlatformEnableEditLook = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableEditLook)
local FFlagHideLeaveFromOpenCommunityOwner = require(ProfilePlatform.Flags.FFlagHideLeaveFromOpenCommunityOwner)
local FFlagJoinabilityCTARefactor = SharedFlags.FFlagJoinabilityCTARefactor
local FFlagJoinabilityCTAContextCopy = SharedFlags.FFlagJoinabilityCTAContextCopy

local ProfileActions = require(ProfilePlatform.Components.CTARow.ProfileActions)
local AbuseVector = require(parent.GenericAbuseReporting.AbuseVector)

local FFlagProfilePlatformEnableUserFollow = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableUserFollow)

local unixTimestampMillis = tostring(DateTime.now().UnixTimestampMillis)

local v = { skipFetch = true }

return function(buttonSurface)
	local localUserId = useLocalUserId()
	local dispatch = useDispatch()
	local navigation = useNavigation()
	local profileWrapperContext = useProfileWrapperContext()
	local navigateToTransfer = profileWrapperContext.navigateTo and profileWrapperContext.navigateTo.navigateToTransfer
		or nil

	local analytics = useProfileAnalyticsContext()
	local shortUrl = useShortUrl()
	local getOrGenerateLinkUrl = useGetOrGenerateLinkUrl()
	useEffectOnce(getOrGenerateLinkUrl, shortUrl == nil)

	local text = React.useMemo(function()
		return string.format("%s&source=ProfileShare&stamp=%s", shortUrl or "", unixTimestampMillis)
	end, { shortUrl })

	local acceptFriend = TextKeys.AcceptFriend
	local addFriend = TextKeys.AddFriend

	local localized = useLocalization({
		[Enums.ProfileActions.AcceptFriendRequest] = acceptFriend,
		[Enums.ProfileActions.AcceptOffNetworkFriendRequest] = acceptFriend,
		[Enums.ProfileActions.AddFriend] = addFriend,
		[Enums.ProfileActions.AddFriendFromContacts] = addFriend,
		[Enums.ProfileActions.AddFriendFromContactsSent] = TextKeys.PendingRequest,
		[Enums.ProfileActions.AddTrustedConnection] =
			if FFlagProfilePlatformAddTC then TextKeys.AddTrustedConnection else nil,

		[Enums.ProfileActions.AddIncomingTrustedConnection] =
			if FFlagProfilePlatformAddTC then TextKeys.AcceptTrustedConnection else nil,

		[Enums.ProfileActions.Block] = TextKeys.Block,
		[Enums.ProfileActions.CannotAddFriend] = addFriend,
		[Enums.ProfileActions.Chat] = TextKeys.Chat,
		[Enums.ProfileActions.UnlockChat] = TextKeys.UnlockChat,
		[Enums.ProfileActions.EditAlias] = TextKeys.CustomizeName,
		[Enums.ProfileActions.EditAppearance] =
			if FFlagProfilePlatformEnableEditAppearanceMenu then TextKeys.EditAppearance else nil,

		[Enums.ProfileActions.EditEmotes] =
			if FFlagProfilePlatformEnableEditAppearanceMenu then TextKeys.EditEmotes else nil,

		[Enums.ProfileActions.SwitchAvatar] =
			if FFlagProfilePlatformEnableEditAppearanceMenu then TextKeys.SwitchAvatar else nil,

		[Enums.ProfileActions.EditBackground] = if FFlagProfilePlatformEnableEditAppearanceMenu and FFlagProfilePlatformEditBackgroundMenuItem
			then TextKeys.EditBackground
			else nil,

		[Enums.ProfileActions.EditAvatar] = TextKeys.EditAvatar,
		[Enums.ProfileActions.EditLook] = if FFlagProfilePlatformEnableEditLook then TextKeys.EditLook else nil,

		[Enums.ProfileActions.EditProfile] = TextKeys.EditProfile,
		[Enums.ProfileActions.IgnoreFriendRequest] = TextKeys.IgnoreFriendRequest,
		[Enums.ProfileActions.JoinExperience] = TextKeys.Join,
		[Enums.ProfileActions.PlayExperience] = if FFlagJoinabilityCTAContextCopy then TextKeys.Play
			elseif FFlagJoinabilityCTARefactor then TextKeys.Join
			else nil,

		[Enums.ProfileActions.PendingFriendRequest] = TextKeys.PendingRequest,
		[Enums.ProfileActions.QrCode] = TextKeys.ToQRCode,
		[Enums.ProfileActions.Report] = TextKeys.Report,
		[Enums.ProfileActions.ShareProfile] = TextKeys.ShareProfile,
		[Enums.ProfileActions.Unblock] = TextKeys.Unblock,
		[Enums.ProfileActions.Unfriend] = TextKeys.Unfriend,
		[Enums.ProfileActions.CopyLink] = TextKeys.CopyLink,
		[Enums.ProfileActions.JoinCommunity] = TextKeys.JoinCommunity,
		[Enums.ProfileActions.CancelJoinCommunityRequest] = TextKeys.CancelJoinCommunityRequest,
		[Enums.ProfileActions.ViewCommunity] = TextKeys.ViewCommunity,
		[Enums.ProfileActions.ViewFullProfile] = TextKeys.ViewFullProfile,
		[Enums.ProfileActions.LeaveCommunity] = TextKeys.LeaveCommunity,
		[Enums.ProfileActions.MakePrimaryCommunity] = TextKeys.MakePrimaryCommunity,
		[Enums.ProfileActions.RemovePrimaryCommunity] = TextKeys.RemovePrimaryCommunity,
		[Enums.ProfileActions.Follow] = TextKeys.Follow,
		[Enums.ProfileActions.Unfollow] = TextKeys.Unfollow,
		[Enums.ProfileActions.RemoveTrustedConnection] = TextKeys.RemoveTrustedConnection,
		[Enums.ProfileActions.ViewAbout] =
			if FFlagProfilePlatformNewProfileHeader then TextKeys.AboutThisProfile else nil,

		[Enums.ProfileActions.ViewPlatformProfile] =
			if FFlagEnablePlatformProfileContextualMenuOption then TextKeys.ViewPlatformProfile else nil,

		[Enums.ProfileActions.CurrencyTransfer] =
			if FFlagProfilePlatformEnableCurrencyTransfer then TextKeys.CurrencyTransfer else nil,

		[Enums.ProfileActions.TradeItems] = if FFlagProfilePlatformEnableTradeItems then TextKeys.TradeItems else nil,
		friendAcceptedToast = TextKeys.FriendAdded,
		friendRemovedToast = TextKeys.FriendRemoved,
		trustedConnectionRemovedToast = TextKeys.TrustedConnectionRemoved,
		friendRequestSentToast = TextKeys.FriendRequestSent,
		friendRequestIgnoredToast = TextKeys.RequestIgnored,
		followedToast = if FFlagProfilePlatformEnableUserFollow then TextKeys.Followed else nil,
		unfollowedToast = if FFlagProfilePlatformEnableUserFollow then TextKeys.Unfollowed else nil,
		userBlockedToast = TextKeys.UserBlocked,
		blockLimitReachedToast = TextKeys.BlockLimitReached,
		blocktargetAlreadyBlockedToast = TextKeys.BlockTargetAlreadyBlocked,
		blockedOnPlatformToast = TextKeys.UnblockTargetBlockedOnPlatform,
		unblockTargetNotBlockedToast = TextKeys.UnblockTargetNotBlocked,
		unblockTargetParentManagedToast = TextKeys.UnblockTargetParentManaged,
		somethingIsWrongToast = TextKeys.SomethingIsWrong,

		alreadyFriendError = TextKeys.AlreadyFriendError,
		defaultFriendingError = TextKeys.DefaultFriendingError,
		invalidNicknameError = TextKeys.InvalidNicknameError,
		invalidTargetUserError = TextKeys.InvalidTargetUserError,
		maxFriendsError = TextKeys.MaxFriendsError,
		unauthorizedError = TextKeys.UnauthorizedError,
		userBannedError = TextKeys.UserBannedError,
		userBlockedError = TextKeys.UserBlockedError,
		userNotPassedCaptchaError = TextKeys.UserNotPassedCaptchaError,
		tooManyRequestsError = TextKeys.TooManyRequestsError,
	})
	local openGameDetailsPeekViewClosed = React.useCallback(function()
		profileWrapperContext.navigateTo.previousView(true)
	end, { profileWrapperContext.navigateTo.previousView })
	local profileId = profileWrapperContext.profileId
	local profileType = profileWrapperContext.profileType

	local presence = useGetPresenceByUserId(profileId, v)

	local aboutSections
	local profileName
	if FFlagProfilePlatformNewProfileHeader then
		local aboutSections2 = useAboutSections()
		aboutSections = aboutSections2.aboutSections
		profileName = if FFlagProfileAboutDetailsUseSheet then aboutSections2.profileName else nil
	end

	local actionsComponentRequest
	if FFlagProfilePlatformRefreshActionsRespectPolicies then
		actionsComponentRequest = useActionsComponentRequest()
	end

	local profileJson = if FFlagHideLeaveFromOpenCommunityOwner then useProfileJson() else nil

	local viewerOwnsOpenCommunity2
	if FFlagHideLeaveFromOpenCommunityOwner and profileType == Enums.ProfileTypes.Community then
		viewerOwnsOpenCommunity2 = viewerOwnsOpenCommunity(profileJson, localUserId)
	else
		viewerOwnsOpenCommunity2 = false
	end

	local isFriendsWidget = FFlagEnableFriendsWidgetDeepLink
		and profileWrapperContext.sourceInfo.source == Enums.Sources.FriendsWidget
	local isCallButtonDisabled = if FFlagFriendsCallingClientGate_DEV then useIsCallButtonDisabled() else false

	local experienceUtilities = useJoinUserInExperience(profileId, {
		isHomePageCarousel = profileWrapperContext.sourceInfo.source == Enums.Sources.HomepageFriendsCarousel,
		homepageCarouselAbsolutePosition = profileWrapperContext.sourceInfo.homepageCarouselAbsolutePosition,
		analyticProps = if isFriendsWidget then { context = Enums.Sources.FriendsWidget } else nil,
		joinAttemptOrigin = if isFriendsWidget then Enums.Sources.FriendsWidget else nil,
		openGameDetailsPeekViewClosed = openGameDetailsPeekViewClosed,
		presence = presence,
	})

	local qRCodePage = profileWrapperContext.navigateTo.qRCodePage
	local editUsername = profileWrapperContext.navigateTo.editUsername

	local editEmotes
	if FFlagProfilePlatformEnableEditAppearanceMenu then
		editEmotes = profileWrapperContext.navigateTo.editEmotes
	end

	local switchAvatar
	if FFlagProfilePlatformEnableEditAppearanceMenu then
		switchAvatar = profileWrapperContext.navigateTo.switchAvatar
	end

	local editAvatar = profileWrapperContext.navigateTo.editAvatar

	local profileShareLink = useProfileShareLink({ context = contexts.ProfileCard })

	local v2 = {
		localized = localized,
		analytics = analytics,
		buttonSurface = buttonSurface,
		profileWrapperContext = profileWrapperContext,
		navigateTo = profileWrapperContext.navigateTo,
		dispatch = dispatch,
		profileId = profileId,
		localUserId = localUserId,
		navigation = navigation,
		profileType = profileType,
		experienceUtilities = experienceUtilities,
		profileShareLink = profileShareLink,
		PROFILE_SHARE_LINK_URL = text,
		aboutSections = if FFlagProfilePlatformNewProfileHeader then aboutSections else nil,
		aboutProfileName = if FFlagProfileAboutDetailsUseSheet then profileName else nil,
		actionsComponentRequest =
			if FFlagProfilePlatformRefreshActionsRespectPolicies then actionsComponentRequest else nil,

		viewerOwnsOpenCommunity = viewerOwnsOpenCommunity2,
		isCallButtonDisabled = if FFlagFriendsCallingClientGate_DEV then isCallButtonDisabled else nil,
	}

	local result = React.useMemo(function()
		local result = {}
		for k, profileAction in ProfileActions do
			local result2 = profileAction(v2)
			if result2 ~= nil then
				result[k] = result2
			end
		end
		return result
	end, {
		dispatch,
		profileId,
		profileWrapperContext,
		if FFlagProfilePlatformEnableCurrencyTransfer then navigateToTransfer else nil,
		qRCodePage,
		localized,
		localUserId,
		navigation,
		editUsername,
		experienceUtilities.joinExperience,
		if FFlagJoinabilityCTARefactor then experienceUtilities.playExperience else nil,
		experienceUtilities.isLoading,
		analytics,
		buttonSurface,
		if FFlagProfilePlatformNewProfileHeader then aboutSections else nil,
		if FFlagProfileAboutDetailsUseSheet then profileName else nil,
		profileType,
		editAvatar,
		if FFlagProfilePlatformEnableEditAppearanceMenu then editEmotes else nil,
		if FFlagProfilePlatformEnableEditAppearanceMenu then switchAvatar else nil,
		text,
		experienceUtilities.isInExperience,
		v2,
		if FFlagProfilePlatformRefreshActionsRespectPolicies then actionsComponentRequest else nil,
		viewerOwnsOpenCommunity2,
	})

	return result
end