local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local AnalyticsConstants = require(script.Parent.AnalyticsConstants)

local Enums = SocialLuaAnalytics.Analytics.Enums
local Contexts = Enums.Contexts
local EventTypes = Enums.EventTypes
local EventNames = require(script.Parent.EventNames)

local FFlagProfilePlatformUseProfileTypeContext = require(ProfilePlatform.Flags.FFlagProfilePlatformUseProfileTypeContext)

local FFlagEnablePlatformProfileContextualMenuOption = require(parent.SharedFlags).FFlagEnablePlatformProfileContextualMenuOption

local FFlagProfilePlatformUseCatalogItemOpenedNewFields = require(ProfilePlatform.Flags.FFlagProfilePlatformUseCatalogItemOpenedNewFields)
local FFlagFriendsCallingClientGate_DEV = require(parent.SharedFlags).FFlagFriendsCallingClientGate_DEV

local FFlagProfilePlatformEnableCurrencyTransfer = require(parent.SharedFlags).FFlagProfilePlatformEnableCurrencyTransfer
local FFlagProfilePlatformEnableTradeItems = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableTradeItems)
local FFlagProfileTradeItemsImpressionLogging = require(ProfilePlatform.Flags.FFlagProfileTradeItemsImpressionLogging)

local FFlagProfilePlatformEnableEditAppearanceMenu = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableEditAppearanceMenu)

local FFlagProfilePlatformEditBackgroundMenuItem = require(ProfilePlatform.Flags.FFlagProfilePlatformEditBackgroundMenuItem)

local FFlagSocialEnableProfileInspectAndBuyAnalytics = require(parent.SharedFlags).FFlagSocialEnableProfileInspectAndBuyAnalytics
local FFlagProfileInspectAvatarSpin = require(parent.SharedFlags).FFlagProfileInspectAvatarSpin
local FFlagProfileInspectAvatarShopChip = require(parent.SharedFlags).FFlagProfileInspectAvatarShopChip

local function fn(p)
	return p
end

local EventStreamActionList = {}
EventStreamActionList[EventNames.ProfilePageLoadedWithData] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.PageLoad,
	formatRulesForAdditionalInfo = {
		friendStatus = fn,
		playerPresence = fn,
		absolutePosition = fn,
		isHomePageCarousel = fn,
		isRecommendation = fn,
		recommendationContextType = fn,
		recommendationRank = fn,
		recommendationSessionId = fn,
		source = fn,
		profileType = fn,
		shareLinkId = fn,
		primaryAction = fn,
	},
}
EventStreamActionList[EventNames.ProfilePresenceLoaded] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.PresenceLoaded,
	formatRulesForAdditionalInfo = {
		presenceType = fn,
		universeId = fn,
	},
}
EventStreamActionList[EventNames.ContextualMenuButtonCall] = if FFlagFriendsCallingClientGate_DEV
	then {
		context = Contexts.PlayerProfile,
		eventType = EventTypes.ButtonClick,
		additionalInfo = {
			btn = AnalyticsConstants.ContextualMenuButtons.Call,
			optionType = "CTAType",
		},
		formatRulesForAdditionalInfo = { buttonSurface = fn },
	}
	else nil

EventStreamActionList[EventNames.ContextualMenuButtonChat] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = {
		btn = AnalyticsConstants.ContextualMenuButtons.Chat,
		optionType = "CTAType",
	},
	formatRulesForAdditionalInfo = { buttonSurface = fn },
}
EventStreamActionList[EventNames.ContextualMenuButtonIgnoreFriendRequest] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = {
		btn = AnalyticsConstants.ContextualMenuButtons.IgnoreFriendRequest,
		optionType = "CTAType",
	},
	formatRulesForAdditionalInfo = { buttonSurface = fn },
}
EventStreamActionList[EventNames.ContextualMenuButtonReport] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = {
		btn = AnalyticsConstants.ContextualMenuButtons.Report,
		optionType = "CTAType",
	},
	formatRulesForAdditionalInfo = { buttonSurface = fn },
}
EventStreamActionList[EventNames.ContextualMenuButtonUnfriend] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = {
		btn = AnalyticsConstants.ContextualMenuButtons.Unfriend,
		optionType = "CTAType",
	},
	formatRulesForAdditionalInfo = { buttonSurface = fn },
}
EventStreamActionList[EventNames.ContextualMenuButtonBlock] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = {
		btn = AnalyticsConstants.ContextualMenuButtons.Block,
		optionType = "CTAType",
	},
	formatRulesForAdditionalInfo = { buttonSurface = fn },
}
EventStreamActionList[EventNames.ContextualMenuButtonSetAlias] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = {
		btn = AnalyticsConstants.ContextualMenuButtons.SetAlias,
		optionType = "CTAType",
	},
	formatRulesForAdditionalInfo = { buttonSurface = fn },
}
EventStreamActionList[EventNames.ContextualMenuButtonCopyLink] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = {
		btn = AnalyticsConstants.ContextualMenuButtons.CopyLink,
		optionType = "CTAType",
	},
	formatRulesForAdditionalInfo = { buttonSurface = fn },
}
EventStreamActionList[EventNames.ContextualMenuButtonLeaveCommunity] = {
	context = if FFlagProfilePlatformUseProfileTypeContext then Contexts.CommunityProfile else Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = {
		btn = AnalyticsConstants.ContextualMenuButtons.LeaveCommunity,
		optionType = "CTAType",
	},
	formatRulesForAdditionalInfo = {
		buttonSurface = fn,
		btnContext = fn,
	},
}
EventStreamActionList[EventNames.ContextualMenuButtonUnfollow] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = {
		btn = AnalyticsConstants.ContextualMenuButtons.Unfollow,
		optionType = "CTAType",
	},
	formatRulesForAdditionalInfo = { buttonSurface = fn },
}
EventStreamActionList[EventNames.ContextualMenuButtonRemoveTrustedConnection] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = {
		btn = AnalyticsConstants.ContextualMenuButtons.RemoveTrustedConnection,
		optionType = "CTAType",
	},
	formatRulesForAdditionalInfo = { buttonSurface = fn },
}
EventStreamActionList[EventNames.ContextualMenuButtonAddTrustedConnection] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = {
		btn = AnalyticsConstants.ContextualMenuButtons.AddTrustedConnection,
		optionType = "CTAType",
	},
	formatRulesForAdditionalInfo = {
		buttonSurface = fn,
		modalVariantOverride = fn,
	},
}
EventStreamActionList[EventNames.ContextualMenuButtonAddIncomingTrustedConnection] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = {
		btn = AnalyticsConstants.ContextualMenuButtons.AddIncomingTrustedConnection,
		optionType = "CTAType",
	},
	formatRulesForAdditionalInfo = { buttonSurface = fn },
}
EventStreamActionList[EventNames.ContextualMenuButtonMakePrimaryCommunity] = {
	context = if FFlagProfilePlatformUseProfileTypeContext then Contexts.CommunityProfile else Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = {
		btn = AnalyticsConstants.ContextualMenuButtons.MakePrimaryCommunity,
		optionType = "CTAType",
	},
	formatRulesForAdditionalInfo = {
		buttonSurface = fn,
		btnContext = fn,
	},
}
EventStreamActionList[EventNames.ContextualMenuButtonRemovePrimaryCommunity] = {
	context = if FFlagProfilePlatformUseProfileTypeContext then Contexts.CommunityProfile else Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = {
		btn = AnalyticsConstants.ContextualMenuButtons.RemovePrimaryCommunity,
		optionType = "CTAType",
	},
	formatRulesForAdditionalInfo = {
		buttonSurface = fn,
		btnContext = fn,
	},
}
EventStreamActionList[EventNames.ContextualMenuButtonCurrencyTransfer] = if FFlagProfilePlatformEnableCurrencyTransfer
	then {
		context = Contexts.PlayerProfile,
		eventType = EventTypes.ButtonClick,
		additionalInfo = {
			btn = AnalyticsConstants.ContextualMenuButtons.CurrencyTransfer,
			optionType = "CTAType",
		},
		formatRulesForAdditionalInfo = { buttonSurface = fn },
	}
	else nil

EventStreamActionList[EventNames.ContextualMenuButtonTradeItems] = if FFlagProfilePlatformEnableTradeItems
	then {
		context = Contexts.PlayerProfile,
		eventType = EventTypes.ButtonClick,
		additionalInfo = {
			btn = AnalyticsConstants.ContextualMenuButtons.TradeItems,
			optionType = "CTAType",
		},
		formatRulesForAdditionalInfo = { buttonSurface = fn },
	}
	else nil

EventStreamActionList[EventNames.ContextualMenuTradeItemsImpression] = if FFlagProfilePlatformEnableTradeItems and FFlagProfileTradeItemsImpressionLogging
	then {
		context = Contexts.PlayerProfile,
		eventType = EventTypes.UserSeen,
		additionalInfo = {
			btn = AnalyticsConstants.ContextualMenuButtons.TradeItems,
			optionType = "CTAType",
		},
		formatRulesForAdditionalInfo = { buttonSurface = fn },
	}
	else nil

EventStreamActionList[EventNames.CTAButtonOpenEditProfilePage] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.CTAButtons.OpenEditProfilePage },
	formatRulesForAdditionalInfo = { buttonSurface = fn },
}
EventStreamActionList[EventNames.CTAButtonCall] = if FFlagFriendsCallingClientGate_DEV
	then {
		context = Contexts.PlayerProfile,
		eventType = EventTypes.ButtonClick,
		additionalInfo = { btn = AnalyticsConstants.CTAButtons.Call },
		formatRulesForAdditionalInfo = { buttonSurface = fn },
	}
	else nil

EventStreamActionList[EventNames.CTAButtonChat] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.CTAButtons.Chat },
	formatRulesForAdditionalInfo = { buttonSurface = fn },
}
EventStreamActionList[EventNames.CTAButtonUnlockChat] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.CTAButtons.UnlockChat },
	formatRulesForAdditionalInfo = { buttonSurface = fn },
}
EventStreamActionList[EventNames.CTAButtonUnfriend] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.CTAButtons.Unfriend },
	formatRulesForAdditionalInfo = { buttonSurface = fn },
}
EventStreamActionList[EventNames.CTAButtonUnblock] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.CTAButtons.Unblock },
	formatRulesForAdditionalInfo = { buttonSurface = fn },
}
EventStreamActionList[EventNames.CTAButtonAddFriend] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.CTAButtons.AddFriend },
	formatRulesForAdditionalInfo = {
		absolutePosition = fn,
		isHomePageCarousel = fn,
		isRecommendation = fn,
		recommendationContextType = fn,
		recommendationRank = fn,
		recommendationSessionId = fn,
		source = fn,
		contextualInfoType = fn,
		shareLinkId = fn,
		profileType = fn,
	},
}
EventStreamActionList[EventNames.CTAButtonAddFriendFromContacts] = {
	context = Contexts.ContactImport,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.CTAButtons.AddFriendFromContacts },
	formatRulesForAdditionalInfo = { shareLinkId = fn },
}
EventStreamActionList[EventNames.CTAButtonAcceptFriendRequest] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.CTAButtons.AcceptFriendRequest },
	formatRulesForAdditionalInfo = {
		absolutePosition = fn,
		contextualInfoType = fn,
		isHomePageCarousel = fn,
		isRecommendation = fn,
		recommendationContextType = fn,
		recommendationRank = fn,
		recommendationSessionId = fn,
		source = fn,
		buttonSurface = fn,
		shareLinkId = fn,
		profileType = fn,
	},
}
EventStreamActionList[EventNames.CTAButtonEditAvatar] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.CTAButtons.EditAvatar },
	formatRulesForAdditionalInfo = { buttonSurface = fn },
}
EventStreamActionList[EventNames.CTAButtonEditLook] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.CTAButtons.EditLook },
	formatRulesForAdditionalInfo = { buttonSurface = fn },
}
EventStreamActionList[EventNames.CTAButtonShareProfile] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.CTAButtons.ShareProfile },
	formatRulesForAdditionalInfo = { buttonSurface = fn },
}
EventStreamActionList[EventNames.CTAButtonShareProfileQRCode] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.CTAButtons.ShareProfileQRCode },
	formatRulesForAdditionalInfo = { buttonSurface = fn },
}
EventStreamActionList[EventNames.CTAButtonJoinCommunity] = {
	context = if FFlagProfilePlatformUseProfileTypeContext then Contexts.CommunityProfile else Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = {
		btn = AnalyticsConstants.CTAButtons.JoinCommunity,
		optionType = "CTAType",
	},
	formatRulesForAdditionalInfo = {
		buttonSurface = fn,
		btnContext = fn,
	},
}
EventStreamActionList[EventNames.CTAButtonFollow] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = {
		btn = AnalyticsConstants.CTAButtons.Follow,
		optionType = "CTAType",
	},
	formatRulesForAdditionalInfo = { buttonSurface = fn },
}
EventStreamActionList[EventNames.CTAButtonViewCommunity] = {
	context = if FFlagProfilePlatformUseProfileTypeContext then Contexts.CommunityProfile else Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = {
		btn = AnalyticsConstants.CTAButtons.ViewCommunity,
		optionType = "CTAType",
	},
	formatRulesForAdditionalInfo = {
		buttonSurface = fn,
		btnContext = fn,
	},
}
EventStreamActionList[EventNames.CTAButtonViewFullProfile] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = {
		btn = AnalyticsConstants.CTAButtons.ViewFullProfile,
		optionType = "CTAType",
	},
	formatRulesForAdditionalInfo = {
		buttonSurface = fn,
		btnContext = fn,
	},
}
EventStreamActionList[EventNames.CTAButtonCurrencyTransfer] = if FFlagProfilePlatformEnableCurrencyTransfer
	then {
		context = Contexts.PlayerProfile,
		eventType = EventTypes.ButtonClick,
		additionalInfo = {
			btn = AnalyticsConstants.CTAButtons.CurrencyTransfer,
			optionType = "CTAType",
		},
		formatRulesForAdditionalInfo = { buttonSurface = fn },
	}
	else nil

EventStreamActionList[EventNames.CTAButtonTradeItems] = if FFlagProfilePlatformEnableTradeItems
	then {
		context = Contexts.PlayerProfile,
		eventType = EventTypes.ButtonClick,
		additionalInfo = {
			btn = AnalyticsConstants.CTAButtons.TradeItems,
			optionType = "CTAType",
		},
		formatRulesForAdditionalInfo = { buttonSurface = fn },
	}
	else nil

EventStreamActionList[EventNames.CTAButtonCancelJoinCommunityRequest] = {
	context = if FFlagProfilePlatformUseProfileTypeContext then Contexts.CommunityProfile else Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = {
		btn = AnalyticsConstants.CTAButtons.CancelJoinCommunityRequest,
		optionType = "CTAType",
	},
	formatRulesForAdditionalInfo = {
		buttonSurface = fn,
		btnContext = fn,
	},
}
EventStreamActionList[EventNames.SchoolButton] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.Btns.School },
}
EventStreamActionList[EventNames.FriendsButton] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.Btns.Friends },
}
EventStreamActionList[EventNames.FollowersButton] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.Btns.Followers },
}
EventStreamActionList[EventNames.FollowingsButton] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.Btns.Following },
}
EventStreamActionList[EventNames.MutualFriendsButton] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.Btns.MutualFriends },
}
EventStreamActionList[EventNames.ViewPlayerProfileButton] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.Btns.ViewPlayerProfile },
	formatRulesForAdditionalInfo = {
		absolutePosition = fn,
		friendStatus = fn,
		isHomePageCarousel = fn,
		isRecommendation = fn,
		recommendationContextType = fn,
		recommendationRank = fn,
		recommendationSessionId = fn,
		source = fn,
		buttonSurface = fn,
	},
}
EventStreamActionList[EventNames.ViewMoreButton] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.Btns.ViewMore },
}
EventStreamActionList[EventNames.ContextualMenuButton] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.Btns.ContextualMenu },
}
EventStreamActionList[EventNames.GameDetailsButton] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.Btns.GameDetails },
}
EventStreamActionList[EventNames.EditDisplayNameButton] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.Btns.EditDisplayName },
	formatRulesForAdditionalInfo = { canSetDisplayName = fn },
}
EventStreamActionList[EventNames.SetAliasButton] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.Btns.SetAlias },
}
EventStreamActionList[EventNames.ProfileClosed] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.Dismissed,
}
EventStreamActionList[EventNames.StoreHeaderButton] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.Btns.StoreHeader },
}
EventStreamActionList[EventNames.FavoriteExperienceOpened] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.Btns.FavoriteExperience },
	formatRulesForAdditionalInfo = {
		experienceId = fn,
		positionInComponent = fn,
	},
}
EventStreamActionList[EventNames.FavoriteExperienceSeeAll] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.Btns.FavoriteExperienceSeeAll },
}
EventStreamActionList[EventNames.ExperienceOpened] = {
	context = if FFlagProfilePlatformUseProfileTypeContext then Contexts.CommunityProfile else Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.Btns.Experience },
	formatRulesForAdditionalInfo = {
		experienceId = fn,
		positionInComponent = fn,
	},
}
EventStreamActionList[EventNames.EventOpened] = {
	context = Contexts.CommunityProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.Btns.Event },
	formatRulesForAdditionalInfo = { virtualEventId = fn },
}
EventStreamActionList[EventNames.EventRSVP] = {
	context = Contexts.CommunityProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.Btns.EventRSVP },
	formatRulesForAdditionalInfo = {
		virtualEventId = fn,
		status = fn,
	},
}
EventStreamActionList[EventNames.EventJoined] = {
	context = Contexts.CommunityProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.Btns.EventJoin },
	formatRulesForAdditionalInfo = { virtualEventId = fn },
}
EventStreamActionList[EventNames.CatalogItemOpened] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.Btns.ViewCatalogItem },
	formatRulesForAdditionalInfo = if FFlagProfilePlatformUseCatalogItemOpenedNewFields
		then {
			btnContext = fn,
			btnUnitId = fn,
			btnSortPosition = fn,
		}
		else {
			itemId = fn,
			positionInComponent = fn,
			component = fn,
		},
}
EventStreamActionList[EventNames.UsernameCopied] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.Btns.Username },
}
EventStreamActionList[EventNames.ContextualMenuButtonViewPlatformProfile] = if FFlagEnablePlatformProfileContextualMenuOption
	then {
		context = Contexts.PlayerProfile,
		eventType = EventTypes.ButtonClick,
		additionalInfo = {
			btn = AnalyticsConstants.ContextualMenuButtons.ViewPlatformProfile,
			optionType = "CTAType",
		},
		formatRulesForAdditionalInfo = { buttonSurface = fn },
	}
	else nil

EventStreamActionList[EventNames.CTAButtonEditAppearance] = if FFlagProfilePlatformEnableEditAppearanceMenu
	then {
		context = Contexts.PlayerProfile,
		eventType = EventTypes.ButtonClick,
		additionalInfo = { btn = AnalyticsConstants.CTAButtons.EditAppearance },
		formatRulesForAdditionalInfo = { buttonSurface = fn },
	}
	else nil

EventStreamActionList[EventNames.EditAppearanceMenuEditAvatar] = if FFlagProfilePlatformEnableEditAppearanceMenu
	then {
		context = Contexts.PlayerProfile,
		eventType = EventTypes.ButtonClick,
		additionalInfo = { btn = AnalyticsConstants.Btns.EditAppearanceEditAvatar },
		formatRulesForAdditionalInfo = { buttonSurface = fn },
	}
	else nil

EventStreamActionList[EventNames.EditAppearanceMenuEditEmote] = if FFlagProfilePlatformEnableEditAppearanceMenu
	then {
		context = Contexts.PlayerProfile,
		eventType = EventTypes.ButtonClick,
		additionalInfo = { btn = AnalyticsConstants.Btns.EditAppearanceEditEmote },
		formatRulesForAdditionalInfo = { buttonSurface = fn },
	}
	else nil

EventStreamActionList[EventNames.EditAppearanceMenuSwitchAvatar] = if FFlagProfilePlatformEnableEditAppearanceMenu
	then {
		context = Contexts.PlayerProfile,
		eventType = EventTypes.ButtonClick,
		additionalInfo = { btn = AnalyticsConstants.Btns.EditAppearanceSwitchAvatar },
		formatRulesForAdditionalInfo = { buttonSurface = fn },
	}
	else nil

EventStreamActionList[EventNames.EditAppearanceMenuEditBackground] = if FFlagProfilePlatformEnableEditAppearanceMenu and FFlagProfilePlatformEditBackgroundMenuItem
	then {
		context = Contexts.PlayerProfile,
		eventType = EventTypes.ButtonClick,
		additionalInfo = { btn = AnalyticsConstants.Btns.EditAppearanceEditBackground },
		formatRulesForAdditionalInfo = { buttonSurface = fn },
	}
	else nil

local InspectAvatarOpened = EventNames.InspectAvatarOpened
local v

if FFlagSocialEnableProfileInspectAndBuyAnalytics then
	v = {
		context = Contexts.PlayerProfile,
		eventType = EventTypes.ButtonClick,
		additionalInfo = { btn = AnalyticsConstants.Btns.InspectAvatar },
		formatRulesForAdditionalInfo = {
			profileSessionId = fn,
			source = if FFlagProfileInspectAvatarShopChip then fn else nil,
		},
	}
else
	v = nil
end

EventStreamActionList[InspectAvatarOpened] = v

local InspectAvatarBuyClicked = EventNames.InspectAvatarBuyClicked
local v2

if FFlagSocialEnableProfileInspectAndBuyAnalytics then
	v2 = {
		context = Contexts.PlayerProfile,
		eventType = EventTypes.ButtonClick,
		additionalInfo = { btn = AnalyticsConstants.Btns.InspectAvatarBuyItems },
		formatRulesForAdditionalInfo = {
			profileSessionId = fn,
			itemIds = fn,
			totalPrice = fn,
			source = if FFlagProfileInspectAvatarSpin then fn else nil,
		},
	}
else
	v2 = nil
end

EventStreamActionList[InspectAvatarBuyClicked] = v2

local InspectAvatarPurchaseConfirmed = EventNames.InspectAvatarPurchaseConfirmed
local v3

if FFlagSocialEnableProfileInspectAndBuyAnalytics then
	v3 = {
		context = Contexts.PlayerProfile,
		eventType = EventTypes.ButtonClick,
		additionalInfo = { btn = AnalyticsConstants.Btns.InspectAvatarConfirmBuy },
		formatRulesForAdditionalInfo = {
			profileSessionId = fn,
			source = if FFlagProfileInspectAvatarSpin then fn else nil,
		},
	}
else
	v3 = nil
end

EventStreamActionList[InspectAvatarPurchaseConfirmed] = v3

EventStreamActionList[EventNames.InspectAvatarSpinStarted] = if FFlagSocialEnableProfileInspectAndBuyAnalytics and FFlagProfileInspectAvatarSpin
	then {
		context = Contexts.PlayerProfile,
		eventType = EventTypes.ButtonClick,
		additionalInfo = { btn = AnalyticsConstants.Btns.InspectAvatarSpin },
		formatRulesForAdditionalInfo = { profileSessionId = fn },
	}
	else nil

EventStreamActionList[EventNames.InspectAvatarCalloutsShown] = if FFlagSocialEnableProfileInspectAndBuyAnalytics and FFlagProfileInspectAvatarSpin
	then {
		context = Contexts.PlayerProfile,
		eventType = EventTypes.UserSeen,
		additionalInfo = { btn = AnalyticsConstants.Btns.InspectAvatarCallouts },
		formatRulesForAdditionalInfo = {
			profileSessionId = fn,
			itemIds = fn,
			prices = fn,
			count = fn,
		},
	}
	else nil

EventStreamActionList[EventNames.InspectAvatarShopChipShown] = if FFlagSocialEnableProfileInspectAndBuyAnalytics and FFlagProfileInspectAvatarShopChip
	then {
		context = Contexts.PlayerProfile,
		eventType = EventTypes.UserSeen,
		additionalInfo = { btn = AnalyticsConstants.Btns.InspectAvatarShopChip },
		formatRulesForAdditionalInfo = { profileSessionId = fn },
	}
	else nil

EventStreamActionList[EventNames.MomentsSeeAll] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.Btns.MomentsSeeAll },
}
EventStreamActionList[EventNames.MomentOpened] = {
	context = Contexts.PlayerProfile,
	eventType = EventTypes.ButtonClick,
	additionalInfo = { btn = AnalyticsConstants.Btns.Moment },
}

return EventStreamActionList