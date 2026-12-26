local DiscoveryTypes = script:FindFirstAncestor("DiscoveryTypes")
local parent = DiscoveryTypes.Parent

local FFlagLuaAppHeaderButtonText = require(parent.SharedFlags).FFlagLuaAppHeaderButtonText
local FFlagLuaAppRfySignalApportioningIxp = require(parent.SharedFlags).FFlagLuaAppRfySignalApportioningIxp
local FFlagLuaAppEnableReportExperience = require(parent.SharedFlags).FFlagLuaAppEnableReportExperience

local FFlagLuaAppUsePrevalidatedVideoGamePlayability = require(parent.SharedFlags).FFlagLuaAppUsePrevalidatedVideoGamePlayability
local FFlagLuaAppRfyRevealRows = require(parent.SharedFlags).FFlagLuaAppRfyRevealRows
local FFlagLuaAppSortHeaderAnchorTag = require(parent.SharedFlags).FFlagLuaAppSortHeaderAnchorTag
local FFlagLuaAppContinueSortInstantPlay = require(parent.SharedFlags).FFlagLuaAppContinueSortInstantPlay
local FFlagLuaAppSupportHomeBackToTop = require(parent.SharedFlags).FFlagLuaAppSupportHomeBackToTop

local FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint = require(parent.SharedFlags).FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint

local RoduxTypes = require(script.Parent.RoduxTypes)

return {
	EventContext = "HomeOmniFeed",

	OmniSortRetrievalStatus = {
		Exception = "Exception",
		Success = "Success",
	},

	GlobalLayoutDataKeys = {
		JYFRefresh = "JYFRefresh",
		ShowBackToTop = FFlagLuaAppSupportHomeBackToTop and "showBackToTop" or nil,
	},

	TopicLayoutDataKeys = {
		PersonalizedRecommendationsSurfaceKey = FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint
			and "personalizedRecommendationsSurfaceKey"
			or nil,

		PYMKFindFriendsEnabled = "PYMKFindFriendsEnabled",
		PYMKSeeAllEnabled = "PYMKSeeAllEnabled",
		JYFFindFriendsEnabled = "JYFFindFriendsEnabled",
		ComponentType = "componentType",
		PlayerCountStyle = "playerCountStyle",
		IsSponsoredFooterAllowed = "isSponsoredFooterAllowed",
		LinkPath = "linkPath",
		SubtitleLinkPath = "subtitleLinkPath",
		HideSeeAll = "hideSeeAll",
		InfoText = "infoText",
		EndTimestamp = "endTimestamp",
		CountdownString = "countdownString",
		PlayButtonStyle = "playButtonStyle",
		BackgroundImageAssetId = "backgroundImageAssetId",
		HeaderButtonText = FFlagLuaAppHeaderButtonText and "headerButtonText" or nil,
		HideTileMetadata = "hideTileMetadata",
		HideTileTitle = "hideTileTitle",
		ContainedTile = "containedTile",
		HasPrevalidatedVideoGamePlayability = FFlagLuaAppUsePrevalidatedVideoGamePlayability
			and "hasPrevalidatedVideoGamePlayability"
			or nil,

		EnableExplicitFeedback = "enableExplicitFeedback",
		EnableSignalApportioning = FFlagLuaAppRfySignalApportioningIxp and "enableSignalApportioning" or nil,
		SponsoredUserCohort = "sponsoredUserCohort",
		EnableSponsoredFeedback = "enableSponsoredFeedback",
		EnableCollectionGrid = "enableCollectionGrid",
		SortHeaderAnchorTag = FFlagLuaAppSortHeaderAnchorTag and "sortHeaderAnchorTag" or nil,
		InitialFeedVisibleRows = FFlagLuaAppRfyRevealRows and "initialFeedVisibleRows" or nil,
		VisibleRowsPerReveal = FFlagLuaAppRfyRevealRows and "visibleRowsPerReveal" or nil,
		EnableReportAd = "enableReportAd",
		EnableReportExperience = FFlagLuaAppEnableReportExperience and "enableReportExperience" or nil,
		IsSponsoredRatingFooterAllowed = "isSponsoredRatingFooterAllowed",
		AmpUpsellFeatureName = "ampUpsellFeatureName",
		AmpUpsellNamespace = "ampUpsellNamespace",
		EnableInstantPlay = FFlagLuaAppContinueSortInstantPlay and "enableInstantPlay" or nil,
		InstantPlayTreatment = FFlagLuaAppContinueSortInstantPlay and "instantPlayTreatment" or nil,
	},

	ComponentTypeDataKeys = {
		EventTile = "EventTile",
		GridTile = "GridTile",
		AppGameTileNoMetadata = "AppGameTileNoMetadata",
	},

	ItemLayoutDataKeys = { Footer = "Footer" },

	OmniRecommendationsRequestIntent = {
		ManualRefresh = "manualRefresh",
		AutoRefresh = "autoRefresh",
		FriendPresenceChange = "friendPresenceChange",
		LogIn = "logIn",
		LoadMore = "loadMore",
		GameExit = "gameExit",
		AmpUpsellFeatureGranted = "ampUpsellFeatureGranted",
		OptionSelector = "optionSelector",
	},
	ContentGroupType = {
		Game = "Game",
		Text = "Text",
		User = "User",
	},
	OmniFeedPageSection = { Header = "Header" },
}