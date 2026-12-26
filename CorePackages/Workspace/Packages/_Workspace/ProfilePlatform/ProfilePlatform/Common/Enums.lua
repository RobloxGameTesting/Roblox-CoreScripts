local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local FFlagAddIEMProfilePage = require(parent.SharedFlags).FFlagAddIEMProfilePage

local FFlagProfilePlatformEnableCurrencyTransfer = require(parent.SharedFlags).FFlagProfilePlatformEnableCurrencyTransfer
local FFlagProfilePlatformEnableTradeItems = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableTradeItems)
local FFlagEnableProfileCompletion = require(parent.SharedFlags).FFlagEnableProfileCompletion

local FFlagProfilePlatformEnableEditAppearanceMenu = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableEditAppearanceMenu)

local FFlagProfilePlatformEditBackgroundMenuItem = require(ProfilePlatform.Flags.FFlagProfilePlatformEditBackgroundMenuItem)
local FFlagSocialEnableProfileInspectAndBuy = require(parent.SharedFlags).FFlagSocialEnableProfileInspectAndBuy
local FFlagProfilePlatformEnableMoments = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableMoments)
local FFlagFriendsCallingClientGate_DEV = require(parent.SharedFlags).FFlagFriendsCallingClientGate_DEV
local FFlagUseUserCtaCommonEnums = require(parent.SharedFlags).FFlagUseUserCtaCommonEnums
local FFlagJoinabilityCTARefactor = require(parent.SharedFlags).FFlagJoinabilityCTARefactor

local UserCtaCommon = require(parent.UserCtaCommon)
local userCtaAction = if FFlagUseUserCtaCommonEnums then UserCtaCommon.Enums.UserCtaAction else nil

local function buildSharedProfileActions()
	local clone = table.clone(userCtaAction)

	clone.Call = if FFlagFriendsCallingClientGate_DEV then userCtaAction.Call else ""
	clone.EditAppearance = if FFlagProfilePlatformEnableEditAppearanceMenu then userCtaAction.EditAppearance else ""

	clone.EditEmotes = if FFlagProfilePlatformEnableEditAppearanceMenu then userCtaAction.EditEmotes else ""
	clone.SwitchAvatar = if FFlagProfilePlatformEnableEditAppearanceMenu then userCtaAction.SwitchAvatar else ""

	if FFlagProfilePlatformEnableEditAppearanceMenu and FFlagProfilePlatformEditBackgroundMenuItem then
		clone.EditBackground = userCtaAction.EditBackground
	else
		clone.EditBackground = ""
	end

	clone.CurrencyTransfer = if FFlagProfilePlatformEnableCurrencyTransfer then userCtaAction.CurrencyTransfer else ""

	clone.TradeItems = if FFlagProfilePlatformEnableTradeItems then userCtaAction.TradeItems else ""
	clone.ContextualOverflow = userCtaAction.ContextualOverflow

	clone.PlayExperience = if FFlagJoinabilityCTARefactor then userCtaAction.PlayExperience else ""
	clone.ViewProfile = if FFlagJoinabilityCTARefactor then userCtaAction.ViewProfile else ""
	clone.UnlockExperience = if FFlagJoinabilityCTARefactor then userCtaAction.UnlockExperience else ""

	return clone
end
local sharedProfileActions

if FFlagUseUserCtaCommonEnums then
	sharedProfileActions = buildSharedProfileActions()
else
	sharedProfileActions = {
		AcceptFriendRequest = "AcceptFriendRequest",
		AcceptOffNetworkFriendRequest = "AcceptOffNetworkFriendRequest",
		AddFriend = "AddFriend",
		AddFriendFromContacts = "AddFriendFromContacts",
		AddFriendFromContactsSent = "AddFriendFromContactsSent",
		AddTrustedConnection = "AddTrustedConnection",
		AddTrustedConnectionViaLink = "AddTrustedConnectionViaLink",
		AddIncomingTrustedConnection = "AddIncomingTrustedConnection",
		PendingTrustedConnection = "PendingTrustedConnection",
		PendingIncomingTrustedConnection = "PendingIncomingTrustedConnection",
		Block = "Block",
		CannotAddFriend = "CannotAddFriend",
		Call = FFlagFriendsCallingClientGate_DEV and "Call" or "",
		Chat = "Chat",
		EditAlias = "EditAlias",
		EditAppearance = FFlagProfilePlatformEnableEditAppearanceMenu and "EditAppearance" or "",

		EditAvatar = "EditAvatar",
		EditLook = "EditLook",
		EditEmotes = FFlagProfilePlatformEnableEditAppearanceMenu and "EditEmotes" or "",
		SwitchAvatar = FFlagProfilePlatformEnableEditAppearanceMenu and "SwitchAvatar" or "",

		EditBackground = FFlagProfilePlatformEnableEditAppearanceMenu
			and FFlagProfilePlatformEditBackgroundMenuItem
			and "EditBackground"
			or "",

		EditProfile = "EditProfile",
		IgnoreFriendRequest = "IgnoreFriendRequest",
		JoinExperience = "JoinExperience",
		PendingFriendRequest = "PendingFriendRequest",
		QrCode = "QrCode",
		Report = "Report",
		ShareProfile = "ShareProfile",
		Unblock = "Unblock",
		Unfriend = "Unfriend",
		CopyLink = "CopyLink",
		JoinCommunity = "JoinCommunity",
		CancelJoinCommunityRequest = "CancelJoinCommunityRequest",
		ViewCommunity = "ViewCommunity",
		ViewFullProfile = "ViewFullProfile",
		LeaveCommunity = "LeaveCommunity",
		MakePrimaryCommunity = "MakePrimaryCommunity",
		RemovePrimaryCommunity = "RemovePrimaryCommunity",
		Follow = "Follow",
		Unfollow = "Unfollow",
		RemoveTrustedConnection = "RemoveTrustedConnection",
		ViewPlatformProfile = "ViewPlatformProfile",
		ViewAbout = "ViewAbout",
		CurrencyTransfer = FFlagProfilePlatformEnableCurrencyTransfer and "CurrencyTransfer" or "",

		TradeItems = FFlagProfilePlatformEnableTradeItems and "TradeItems" or "",
		ContextualOverflow = "ContextualOverflow",
		UnlockChat = "UnlockChat",
		PlayExperience = FFlagJoinabilityCTARefactor and "PlayExperience" or "",
		ViewProfile = "",
		UnlockExperience = "",
	}
end
return {
	Components = {
		About = "About",
		Actions = "Actions",
		CoverPhoto = "CoverPhoto",
		CurrentlyWearing = "CurrentlyWearing",
		FavoriteExperiences = "FavoriteExperiences",
		Store = "Store",
		SocialLinks = "SocialLinks",
		UserProfileHeader = "UserProfileHeader",
		ViewFullProfile = "ViewFullProfile",
		Inventory = "Inventory",
		CommunityProfileHeader = "CommunityProfileHeader",
		Experiences = "Experiences",
		ContactProfileHeader = "ContactProfileHeader",
		ContactDescription = "ContactDescription",
		CommunityLocked = "CommunityLocked",
		CommunityDeactivated = "CommunityDeactivated",
		ProfileBackground = "ProfileBackground",
		ProfileCompletion = FFlagEnableProfileCompletion and "ProfileCompletion" or "",
		Events = "Events",
		CurrentlyPlaying = "CurrentlyPlaying",
		Friends = "Friends",

		Moments = FFlagProfilePlatformEnableMoments and "UserMoments" or "",
		Announcements = "Announcements",
		GroupForumsDiscovery = "ForumsDiscovery",
		SeededPymk = "DynamicPymk",
		ViewMore = "ViewMore",
		PlayerBadges = "PlayerBadges",
	},

	ProfileActions = sharedProfileActions,
	DisabledReasons = {
		BannedFromCommunity = "BannedFromCommunity",
		CommunityIsClosed = "CommunityIsClosed",
		MaxCommunitiesJoined = "MaxCommunitiesJoined",
		InsufficientVerificationLevelLow = "InsufficientVerificationLevelLow",
		InsufficientVerificationLevelMedium = "InsufficientVerificationLevelMedium",
		InsufficientVerificationLevelHigh = "InsufficientVerificationLevelHigh",
		AccountCreatedLessThanOneDay = "AccountCreatedLessThanOneDay",
		AccountCreatedLessThanThreeDays = "AccountCreatedLessThanThreeDays",
		AccountCreatedLessThanOneWeek = "AccountCreatedLessThanOneWeek",
		AccountCreatedLessThanOneMonth = "AccountCreatedLessThanOneMonth",
		AccountCreatedLessThanThreeMonths = "AccountCreatedLessThanThreeMonths",
	},

	ProfileTypes = {
		User = "User",
		Community = "Community",
		Contact = "Contact",
	},
	Sources = {
		HomepageFriendsCarousel = "HomepageFriendsCarousel",
		OffNetworkFriendRequest = "OffNetworkFriendRequest",
		PlayerSearch = "PlayerSearch",
		ProfileDeepLink = "ProfileDeepLink",
		FriendsWidget = "FriendsWidget",
		ProfileShare = "ProfileShare",
		QrCode = "QrCode",
		HomepageAd = "HomepageAd",
		ItemDetailsPage = "ItemDetailsPage",
		MutualConnectionsList = "MutualConnectionsList",
		InExperienceProfile = FFlagAddIEMProfilePage and "InExperienceProfile" or "",
		JoinGameCard = "JoinGameCard",
		MomentsFeed = FFlagProfilePlatformEnableMoments and "MomentsFeed" or "",
		SchoolMemberList = "SchoolMemberList",
	},
	ContextualTypes = {
		AccountDeleted = "AccountDeleted",
		Presence = "Presence",
		IsYourself = "IsYourself",
		PreviousUsername = "PreviousUsername",
		YouAreFollowing = "YouAreFollowing",
		FollowsYou = "FollowsYou",
		MutualFriends = "MutualFriends",
		PlayedTogether = "PlayedTogether",
		OffNetworkFriendRequest = "OffNetworkFriendRequest",
		SentFromQrCode = "SentFromQrCode",
		SentFromExperience = "SentFromExperience",
	},

	PresenceTypes = {
		Online = "Online",
		Offline = "Offline",
		InGame = "InGame",
		InStudio = "InStudio",
	},

	Screens = {
		ProfileMain = "ProfileMain",
		ItemDetails = "ItemDetails",
		ItemOrBundleDetails = "ItemOrBundleDetails",
		EditProfilePage = "EditProfilePage",
		EditDisplayNameErrorModal = "EditDisplayNameErrorModal",
		UsernameInsufficientFundsModal = "UsernameInsufficientFundsModal",
		SetAliasModal = "SetAliasModal",
		SetNicknameModal = "SetNicknameModal",
		ContextualMenu = "ContextualMenu",
		EditProfileBackground = "EditProfileBackground",
		CommunityVerificationModal = "CommunityVerificationModal",
		TransferRobuxFlow = FFlagProfilePlatformEnableCurrencyTransfer and "TransferRobuxFlow" or "",
		PurchaseConfirmationModal = "PurchaseConfirmationModal",

		InsufficientRobuxDialog = FFlagSocialEnableProfileInspectAndBuy and "InsufficientRobuxDialog" or "",

		InspectAvatarSheet = FFlagSocialEnableProfileInspectAndBuy and "InspectAvatarSheet" or "",

		MomentsAll = FFlagProfilePlatformEnableMoments and "MomentsAll" or "",
		MomentsFeed = FFlagProfilePlatformEnableMoments and "MomentsFeed" or "",
	},

	NameTypes = {
		Alias = "Alias",
		DisplayName = "DisplayName",
		Username = "Username",
	},

	ButtonSurface = {
		Actions = "Actions",
		ContextualMenu = "ContextualMenu",
	},

	ItemTypes = {
		Asset = "Asset",
		Bundle = "Bundle",
	},

	FriendStatus = {
		Self = "self",
		NotFriends = "nonfriend",
		Friends = "friend",
		RequestSent = "requestSent",
		RequestReceived = "requestReceived",
		Ineligible = "ineligible",
		Unknown = "unknown",
	},

	PriceLineContentType = {
		Price = "price",
		Text = "text",
	},

	SocialMediaTypes = {
		Twitter = "twitter",
		Facebook = "facebook",
		Discord = "discord",
		YouTube = "youtube",
		Twitch = "twitch",
		Guilded = "guilded",
		X = "x",
	},

	ViewFullProfileTypes = {
		Profile = "Profile",
		Community = "Community",
	},

	ProfileFormFactor = {
		Wide = "Wide",
		PeekView = "PeekView",
	},

	ProfileTabVariants = {
		Default = "Default",
		MeTab = "MeTab",
	},

	ProfileAvatarLayoutVariant = {
		Default = "Default",
		MeTabMobile = "MeTabMobile",
	},

	LoadingState = {
		Failed = "Failed",
		Finished = "Finished",
		Loading = "Loading",
	},

	SocialCountEnableKeys = {
		IsFriendsCountEnabled = "isFriendsCountEnabled",
		IsFollowersCountEnabled = "isFollowersCountEnabled",
		IsFollowingsCountEnabled = "isFollowingsCountEnabled",
		IsMutualFriendsCountEnabled = "isMutualFriendsCountEnabled",
	},
}