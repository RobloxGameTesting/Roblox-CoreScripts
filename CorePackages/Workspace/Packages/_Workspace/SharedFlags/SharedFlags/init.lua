local fFlagEnableBuildAdPromotion = game:DefineFastFlag("EnableBuildAdPromotion6", false)

local buildAppStorageKey = game:DefineFastFlag("BuildAdUpsell4", false)
	and fFlagEnableBuildAdPromotion
	and game:GetEngineFeature("BuildAppStorageKey")

local fFlagBuildExperienceInGameShell = game:DefineFastFlag("BuildExperienceInGameShell", false)

local fFlagSduiHostedDependencies = game:DefineFastFlag("SduiHostedDependencies", false)
local fFlagInitializeSduiForInExperience = game:DefineFastFlag("InitializeSduiForInExperience", false)
	and fFlagSduiHostedDependencies

local fFlagSduiDefineUnreadRuntimeFlags = game:DefineFastFlag("SduiDefineUnreadRuntimeFlags", false)
	and fFlagInitializeSduiForInExperience

local fFlagUseSignalsForAccountSecurityPrompt = game:DefineFastFlag("UseSignalsForAccountSecurityPrompt", false)

local fFlagExpChatDictationStateStore = game:DefineFastFlag("ExpChatDictationStateStore", false)

local fFlagUseSignalsForSearchBar = game:DefineFastFlag("UseSignalsForSearchBar", false)

local fFlagUseSignalsForAuthenticationStatus = game:DefineFastFlag("UseSignalsForAuthenticationStatus7", false)

local fFlagUseSignalsForGlobalContextMenuInset = game:DefineFastFlag("UseSignalsForGlobalContextMenuInset1", false)

local fFlagUseSignalsForCountryCode = game:DefineFastFlag("UseSignalsForCountryCode", false)

local fFlagUseSignalsForSiteMessage = game:DefineFastFlag("UseSignalsForSiteMessage", false)

local fFlagUseSignalsForScreenGuiBlur = game:DefineFastFlag("UseSignalsForScreenGuiBlur", false)

local fFlagUseSignalsForGameInvitesStatus = game:DefineFastFlag("UseSignalsForGameInvitesStatus", false)

local fFlagUseSignalsForIsLocalUserUnder13 = game:DefineFastFlag("UseSignalsForIsLocalUserUnder13", false)

local fFlagUseSignalsForPlatform = game:DefineFastFlag("UseSignalsForPlatform", false)

local fFlagUseSignalsForStartup = game:DefineFastFlag("UseSignalsForStartup2", false)

local fFlagUseSignalsForAppTopBanner = game:DefineFastFlag("UseSignalsForAppTopBanner", false)

local fFlagUseSignalsForDeviceOrientation = game:DefineFastFlag("UseSignalsForDeviceOrientation1", false)

local fFlagUseSignalsForRobuxVirtualItem = game:DefineFastFlag("UseSignalsForRobuxVirtualItem", false)

local fFlagUseSignalsForSquadExperienceInviteStatus = game:DefineFastFlag(
	"UseSignalsForSquadExperienceInviteStatus",
	false
)
local fFlagUseSignalsForSquadExperienceInvite = game:DefineFastFlag("UseSignalsForSquadExperienceInvite", false)
	and fFlagUseSignalsForSquadExperienceInviteStatus

local fFlagLuaAppLayoutParamsInContext = game:DefineFastFlag("LuaAppLayoutParamsInContext2", false)

local fFlagLuaAppRfySignalApportioningIxp = fFlagLuaAppLayoutParamsInContext
	and game:DefineFastFlag("LuaAppRfySignalApportioningIxp4", false)
local fFlagConnectionParentalApprovalLeaveOnly = game:DefineFastFlag("ConnectionParentalApprovalLeaveOnly", false)
local fFlagConnectionUpsellAnalytics = game:DefineFastFlag("ConnectionUpsellAnalytics", false)
local fFlagLuaAppHomePageLoadTracker = game:DefineFastFlag("LuaAppHomePageLoadTracker", false)
local fFlagLuaAppHomePagePLTDualLog = game:DefineFastFlag("LuaAppHomePagePLTDualLog", false)
	and fFlagLuaAppHomePageLoadTracker

local fIntHomePagePLTSampleRate = game:DefineFastInt("HomePagePLTSampleRate", 1000)
local fFlagLuaAppHomePageReadyToRender = game:DefineFastFlag("LuaAppHomePageReadyToRender", false)
local fFlagAppContainerReadyToRender = game:DefineFastFlag("AppContainerReadyToRender", false)
local fFlagLuaAppHomePageFirstImageLoadObserver = game:DefineFastFlag("LuaAppHomePageFirstImageLoadObserver2", false)
	and fFlagLuaAppHomePageLoadTracker

local fFlagLuaAppCompositionAlways = game:DefineFastFlag("LuaAppCompositionAlways4", false)
local fFlagLuaAppSduiPageEntryPointSnackbar = game:DefineFastFlag("LuaAppSduiPageEntryPointSnackbar2", false)
local fFlagEnableExperienceDetailsBottomSheet = game:DefineFastFlag("EnableExperienceDetailsBottomSheet2", false)
local fFlagEnableMeTabProfile = game:DefineFastFlag("EnableMeTabProfile", false)
local fFlagEnableMeTabMarketplaceNav = game:DefineFastFlag("EnableMeTabMarketplaceNav", false)

local fFlagLuaAppSduiSearchAutocompleteSuggestionComponent = game:DefineFastFlag(
	"LuaAppSduiSearchAutocompleteSuggestionComponent",
	false
)
local fFlagSduiSearchResultsPageEnabled = game:DefineFastFlag("SduiSearchResultsPageEnabled", false)

local fFlagSduiChartsPlaceholderMergeStrategySupport = game:DefineFastFlag(
	"SduiChartsPlaceholderMergeStrategySupport",
	false
)
local fFlagSduiDismissPromptAction = game:DefineFastFlag("SduiDismissPromptAction", false)
local fFlagSduiMilestoneCountActions = game:DefineFastFlag("SduiMilestoneCountActions", false)
local fFlagLuaAppSduiMovePromptsActions = game:DefineFastFlag("LuaAppSduiMovePromptsActions", false)
local fFlagSduiDismissPromptPageScope = game:DefineFastFlag("SduiDismissPromptPageScope", false)
	and fFlagSduiDismissPromptAction
	and fFlagLuaAppSduiMovePromptsActions

local FFlagLuaAppEnableNxMRoduxApportioning = require(script.FFlagLuaAppEnableNxMRoduxApportioning)
local fFlagSduiPageEntryUseSharedHooks = game:DefineFastFlag("SduiPageEntryUseSharedHooks", false)

local fFlagSduiGroupTelemetryHandlers = game:DefineFastFlag("SduiGroupTelemetryHandlers2", false)
	and fFlagSduiPageEntryUseSharedHooks

local fFlagSduiSkipFeedAnalyticsPosition = game:DefineFastFlag("SduiSkipFeedAnalyticsPosition", false)
local fFlagSduiPerSectionPoolSizing = game:DefineFastFlag("SduiPerSectionPoolSizing2", false)
local fFlagSduiIndividualFeedItemSpacing = game:DefineFastFlag("SduiIndividualFeedItemSpacing", false)
local fFlagSduiSamePoolFeedItemSpacing = game:DefineFastFlag("SduiSamePoolFeedItemSpacing", false)
	and fFlagSduiIndividualFeedItemSpacing

local enableSummarySystemMessage = game:DefineFastFlag("EnableSummarySystemMessageOnLua", false)
	and game:GetEngineFeature("EnableSummarySystemMessage")
local textChatServiceSettingsSaved = game:DefineFastFlag("ChatTranslationReadsUserGameSettings", false)
	and game:GetEngineFeature("TextChatServiceSettingsSaved")

local fFlagSignalsNavExperiment = game:DefineFastFlag("SignalsNavExperiment6", false)
local fFlagUseSignalsNavigation = game:DefineFastFlag("UseSignalsNavigation3", false) or fFlagSignalsNavExperiment

local fFlagRoduxSignalsNavigationMigration = (
	game:DefineFastFlag("RoduxSignalsNavigationMigration2", false)
	or fFlagSignalsNavExperiment
)
	and fFlagUseSignalsNavigation

local fFlagSignalsNavP2NavigationPrimitives = (
	game:DefineFastFlag("SignalsNavP2NavigationPrimitives5", false)
	or fFlagSignalsNavExperiment
)
	and fFlagRoduxSignalsNavigationMigration

local fFlagSignalsNavP3aWrapAppPage = (
	game:DefineFastFlag("SignalsNavP3aWrapAppPage3", false)
	or fFlagSignalsNavExperiment
)
	and fFlagSignalsNavP2NavigationPrimitives

local fFlagSignalsNavP3bTopBar = (game:DefineFastFlag("SignalsNavP3bTopBar4", false) or fFlagSignalsNavExperiment)
	and fFlagSignalsNavP2NavigationPrimitives

local fFlagSignalsNavP3dRouteGated = (
	game:DefineFastFlag("SignalsNavP3dRouteGated3", false)
	or fFlagSignalsNavExperiment
)
	and fFlagSignalsNavP2NavigationPrimitives

local fFlagSignalsNavP3cEvents = (game:DefineFastFlag("SignalsNavP3cEvents5", false) or fFlagSignalsNavExperiment)
	and fFlagSignalsNavP2NavigationPrimitives

local fFlagSignalsNavP3eAuth = (game:DefineFastFlag("SignalsNavP3eAuth3", false) or fFlagSignalsNavExperiment)
	and fFlagSignalsNavP2NavigationPrimitives

local fFlagSignalsNavP3fGameDetails = (
	game:DefineFastFlag("SignalsNavP3fGameDetails3", false)
	or fFlagSignalsNavExperiment
)
	and fFlagSignalsNavP2NavigationPrimitives

local fFlagSignalsNavP3gAvatarExperience = (
	game:DefineFastFlag("SignalsNavP3gAvatarExperience4", false)
	or fFlagSignalsNavExperiment
)
	and fFlagSignalsNavP2NavigationPrimitives

local fFlagSignalsNavP3hMisc = (game:DefineFastFlag("SignalsNavP3hMisc4", false) or fFlagSignalsNavExperiment)
	and fFlagSignalsNavP2NavigationPrimitives

local fFlagUseSignalsForCountryCodeList = game:DefineFastFlag("UseSignalsForCountryCodeList", false)
local fFlagUseSignalsForIsLocalUserSoothsayer = game:DefineFastFlag("UseSignalsForIsLocalUserSoothsayer", false)
local fFlagUseSignalsForModeration = game:DefineFastFlag("UseSignalsForModeration", false)
local fFlagUseSignalsForUserAccess = game:DefineFastFlag("UseSignalsForUserAccess", false)
local fFlagSignalsRegistryOwnedFanout = game:DefineFastFlag("SignalsRegistryOwnedFanout", false)
local fFlagSignalsNavP3Dispatch = (game:DefineFastFlag("SignalsNavP3Dispatch6", false) or fFlagSignalsNavExperiment)
	and fFlagSignalsNavP2NavigationPrimitives

local fFlagNavigationCommandHandle = game:DefineFastFlag("NavigationCommandHandle", false)
local fFlagSignalsNavP3Final = (game:DefineFastFlag("SignalsNavP3Final", false) or fFlagSignalsNavExperiment)
	and fFlagSignalsNavP3aWrapAppPage
	and fFlagSignalsNavP3bTopBar
	and fFlagSignalsNavP3cEvents
	and fFlagSignalsNavP3dRouteGated
	and fFlagSignalsNavP3eAuth
	and fFlagSignalsNavP3fGameDetails
	and fFlagSignalsNavP3gAvatarExperience
	and fFlagSignalsNavP3hMisc
	and fFlagSignalsNavP3Dispatch

local fFlagSignalsNavProjected = (game:DefineFastFlag("SignalsNavProjected2", false) or fFlagSignalsNavExperiment)
	and fFlagSignalsNavP3Final

local fFlagSignalsNavDeferProjection = (
	game:DefineFastFlag("SignalsNavDeferProjection", false)
	or fFlagSignalsNavExperiment
)
	and fFlagSignalsNavProjected

local fFlagSignalsNavPendingLock = (game:DefineFastFlag("SignalsNavPendingLock", false) or fFlagSignalsNavExperiment)
	and fFlagSignalsNavProjected

local fFlagSignalsNavHomeFlowBegin = (
	game:DefineFastFlag("SignalsNavHomeFlowBegin", false)
	or fFlagSignalsNavExperiment
)
	and fFlagSignalsNavPendingLock
	and fFlagLuaAppHomePageLoadTracker

local fFlagUseSignalsRoduxStore = game:DefineFastFlag("UseSignalsRoduxStore3", false)
	and (
		fFlagUseSignalsNavigation
		or fFlagRoduxSignalsNavigationMigration
		or fFlagSignalsNavP2NavigationPrimitives
		or fFlagSignalsNavP3aWrapAppPage
		or fFlagSignalsNavP3bTopBar
		or fFlagSignalsNavP3cEvents
		or fFlagSignalsNavP3dRouteGated
		or fFlagSignalsNavP3eAuth
		or fFlagSignalsNavP3fGameDetails
		or fFlagSignalsNavP3gAvatarExperience
		or fFlagSignalsNavP3hMisc
		or fFlagSignalsNavP3Dispatch
	)
	and not fFlagSignalsNavP3Final

local fFlagLuaAppSupportDisablePlayableWhenLoading = game:DefineFastFlag(
	"LuaAppSupportDisablePlayableWhenLoading",
	false
)
local fStringMomentsFeedWatchPageRouteName = game:DefineFastString("MomentsFeedWatchPageRouteName", "MomentsFeed")
local fIntMomentsSurfaceLoadTTISamplingRate = game:DefineFastInt("MomentsSurfaceLoadTTISamplingRate", 1000)
local fIntMomentsSurfaceLoadTTIMaxMs = game:DefineFastInt("MomentsSurfaceLoadTTIMaxMs", 0)
local fFlagMomentsRemoveDeletedFromProfile = game:DefineFastFlag("MomentsRemoveDeletedFromProfile", false)
local fFlagMomentsOptimisticProfilePending = game:DefineFastFlag("MomentsOptimisticProfilePending", false)
local fFlagMomentsRefreshProfileOnPostStatus = game:DefineFastFlag("MomentsRefreshProfileOnPostStatus", false)
local fFlagMomentsRefreshOwnMomentsAfterPublish = game:DefineFastFlag("MomentsRefreshOwnMomentsAfterPublish", false)
local fFlagMomentsResolvePublishedPostFeedItem = game:DefineFastFlag("MomentsResolvePublishedPostFeedItem", false)

local fFlagMomentsHideNavBarOnScroll = game:DefineFastFlag("MomentsHideNavBarOnScroll", false)
local fFlagMomentsPostFeedback = game:DefineFastFlag("MomentsPostFeedback2", false)
local fFlagMomentsPostFeedbackFeedStatus = game:DefineFastFlag("MomentsPostFeedbackFeedStatus", false)
	and fFlagMomentsPostFeedback

local fFlagMomentsPostFeedbackProfilePill = game:DefineFastFlag("MomentsPostFeedbackProfilePill", false)
	and fFlagMomentsPostFeedback

local fFlagMomentsPostFeedbackResultCards = game:DefineFastFlag("MomentsPostFeedbackResultCards", false)
	and fFlagMomentsPostFeedback

local fFlagMomentsPostFeedbackPostingSnackbar = game:DefineFastFlag("MomentsPostFeedbackPostingSnackbar", false)
	and fFlagMomentsPostFeedback

local fFlagMomentsPostFeedbackShare = game:DefineFastFlag("MomentsPostFeedbackShare", false)
	and fFlagMomentsPostFeedback

local fFlagMomentsPostFeedbackListener = game:DefineFastFlag("MomentsPostFeedbackListener", false)
	and fFlagMomentsPostFeedback

local fFlagMomentsHidePostStatusToast = game:DefineFastFlag("MomentsHidePostStatusToast", false)
	and fFlagMomentsPostFeedback

local fFlagMomentsHidePostStatusToastEverywhere = game:DefineFastFlag("MomentsHidePostStatusToastEverywhere", false)

local fFlagMomentsHidePostOutcomeToast = game:DefineFastFlag("MomentsHidePostOutcomeToast", false)
	and fFlagMomentsPostFeedbackListener
	and fFlagMomentsPostFeedbackResultCards

local fFlagMomentsInExperienceShareBroadcast = game:DefineFastFlag("MomentsInExperienceShareBroadcast", false)
	and fFlagMomentsPostFeedbackShare

local fFlagMomentsCreatorFollow = game:DefineFastFlag("MomentsCreatorFollow", false)
local fFlagSocialFollowAttribution = game:DefineFastFlag("SocialFollowAttribution", false)
local fFlagMomentsServeEDPVideos = game:DefineFastFlag("MomentsServeEDPVideos4", false)
local fFlagMomentsComments = game:DefineFastFlag("MomentsComments2", false)

local fFlagMomentsCommentsIxpEnabled = game:DefineFastFlag("MomentsCommentsIxpEnabled", false)
local fFlagMomentsCommentsUseMockNetwork = game:DefineFastFlag("MomentsCommentsUseMockNetwork", false)

local fFlagMomentsCommentDeepLinks = game:DefineFastFlag("MomentsCommentDeepLinks", false) and fFlagMomentsComments

local fFlagMomentsStatsDeepLink = game:DefineFastFlag("MomentsStatsDeepLink", false)
local fFlagMomentsCreateAvatarPosts = game:DefineFastFlag("MomentsCreateAvatarPosts", false)
local fFlagMomentsRenderAvatarPostsInFeed = game:DefineFastFlag("MomentsRenderAvatarPostsInFeed2", false)
local fFlagProfileRenderAvatarMoments = game:DefineFastFlag("ProfileRenderAvatarMoments2", false)
	and fFlagMomentsRenderAvatarPostsInFeed

local fFlagProfileMomentsFeedRootRoute = game:DefineFastFlag("ProfileMomentsFeedRootRoute", false)
local defineFastFlag = game:DefineFastFlag("MomentsRenderCreatePostStatus", false)

local fFlagAXAvatarMomentsCreation = game:DefineFastFlag("AXAvatarMomentsCreation6", false)
	and fFlagMomentsCreateAvatarPosts
	and defineFastFlag

local fFlagMomentsAvatarLookPublishErrors = game:DefineFastFlag("MomentsAvatarLookPublishErrors", false)
	and fFlagMomentsCreateAvatarPosts
	and defineFastFlag

local fFlagAppNavBarPerItemThemeOverride = game:DefineFastFlag("AppNavBarPerItemThemeOverride2", false)
local fFlagAmpV2WizardParentModeNavTheme = game:DefineFastFlag("AmpV2WizardParentModeNavTheme", false)
	and fFlagAppNavBarPerItemThemeOverride

local fFlagEnableSplitPane = game:DefineFastFlag("EnableSplitPaneV1", false)
local fFlagEnableSplitPaneTelemetry = game:DefineFastFlag("EnableSplitPaneTelemetry", false) and fFlagEnableSplitPane
local fFlagEnableSplitPaneEDPFix = fFlagEnableSplitPane and game:DefineFastFlag("EnableSplitPaneEDPFix", false)
local fFlagEnableSplitPaneStackFallbackFix = game:DefineFastFlag("EnableSplitPaneStackFallbackFix", false)
local fFlagSplitPaneIneligibleStackFallback = game:DefineFastFlag("SplitPaneIneligibleStackFallback", false)
	and fFlagEnableSplitPane

local fFlagEnableSplitPaneSessionL3 = game:DefineFastFlag("EnableSplitPaneSessionL3", false) and fFlagEnableSplitPane
local fFlagSplitPaneKeepRootStackMounted = game:DefineFastFlag("SplitPaneKeepRootStackMounted2", false)
	and fFlagEnableSplitPane

local fFlagEnableOnScreenAPIIntegration = game:DefineFastFlag("EnableOnScreenAPIIntegration", false)
	and fFlagEnableSplitPane

local fFlagEnableSplitPaneAvatarOverlay = game:DefineFastFlag("EnableSplitPaneAvatarOverlayV1", false)
	and fFlagEnableSplitPane

local fFlagSplitPaneAvatarInitialSnapshot = game:DefineFastFlag("SplitPaneAvatarInitialSnapshot", false)
	and fFlagEnableSplitPaneAvatarOverlay

local fFlagSplitPaneFixClassicThemeHeader = game:DefineFastFlag("SplitPaneFixClassicThemeHeader", false)
	and fFlagEnableSplitPane

local fFlagSplitPaneEducationalTour = game:DefineFastFlag("SplitPaneEducationalTour", false) and fFlagEnableSplitPane
local customAppIconStorageKey = game:DefineFastFlag("AppIconSelectionPage2", false)
	and game:GetEngineFeature("SetAppIconAvailable")
	and game:GetEngineFeature("CustomAppIconStorageKey")
local fFlagSplitPaneProfileMaxWidth = game:DefineFastFlag("SplitPaneProfileMaxWidth", false) and fFlagEnableSplitPane
local fFlagSplitPaneUnsavedDialogAlertStyle = game:DefineFastFlag("SplitPaneUnsavedDialogAlertStyle", false)
	and fFlagEnableSplitPane

local fFlagFixSplitPaneGamepadLayoutJitter = game:DefineFastFlag("FixSplitPaneGamepadLayoutJitter", false)
	and fFlagEnableSplitPane

local fFlagFixDeviceInsetBackgroundSplitPaneWidth = game:DefineFastFlag("FixDeviceInsetBackgroundSplitPaneWidth", false)
	and fFlagEnableSplitPane

local fFlagSplitPaneAvatarOnlyAlwaysExpanded = game:DefineFastFlag("SplitPaneAvatarOnlyAlwaysExpanded", false)
	and fFlagEnableSplitPane

local fFlagSplitPaneProfileEditFillPane = game:DefineFastFlag("SplitPaneProfileEditFillPane", false)
	and fFlagEnableSplitPane

local fFlagSplitPaneFullBleedEditProfile = game:DefineFastFlag("SplitPaneFullBleedEditProfile", false)
	and fFlagEnableSplitPaneEDPFix

local fFlagSocialTabsPageSplitPaneLayout = game:DefineFastFlag("SocialTabsPageSplitPaneLayout", false)
	and fFlagEnableSplitPane

local fFlagSplitPaneMicroGamepadPointerControls = game:DefineFastFlag("SplitPaneMicroGamepadPointerControls", false)
	and fFlagEnableSplitPane

local fFlagSplitPaneExperimentVariants = game:DefineFastFlag("SplitPaneExperimentVariants1", false)
local fFlagSplitPaneVariantDefaultCollapsed = game:DefineFastFlag("SplitPaneVariantDefaultCollapsed", false)
local fFlagSplitPaneVariantAvatarOnHomeOnly = game:DefineFastFlag("SplitPaneVariantAvatarOnHomeOnly", false)
local fFlagSplitPaneVariantCollapsedAutoOpen = game:DefineFastFlag("SplitPaneVariantCollapsedAutoOpen", false)
local fFlagSplitPaneDevStoreSeeAllSupportRegion = game:DefineFastFlag("SplitPaneDevStoreSeeAllSupportRegion", false)
	and fFlagEnableSplitPane

local fFlagSplitPaneBadgesSeeAllSupportRegion = game:DefineFastFlag("SplitPaneBadgesSeeAllSupportRegion", false)
	and fFlagEnableSplitPane

local fFlagSplitPaneLeaderboardSeeAllSupportRegion = game:DefineFastFlag(
	"SplitPaneLeaderboardSeeAllSupportRegion",
	false
) and fFlagEnableSplitPaneEDPFix
local fFlagSplitPaneHostChromeYieldsInExpanded = game:DefineFastFlag("SplitPaneHostChromeYieldsInExpanded", false)
	and fFlagEnableSplitPane

local fFlagSplitPaneOpaqueExpandedPages = game:DefineFastFlag("SplitPaneOpaqueExpandedPages", false)
	and fFlagEnableSplitPane

local fFlagSplitPaneEnableStackVisibilityRules = game:DefineFastFlag("SplitPaneEnableStackVisibilityRules", false)
	and fFlagEnableSplitPane
	and fFlagSplitPaneIneligibleStackFallback

local homePageSduiPrefetch = game:DefineFastFlag("EnableHomePageSduiPrefetch", false)
	and game:GetEngineFeature("HomePageSduiPrefetch")

local homePageSduiPrefetchExtendedClientCapabilities = game:GetEngineFeature("HomePageSduiPrefetchExtendedClientCapabilities")
local fFlagLuaAppSduiHomePageSupport = game:DefineFastFlag("LuaAppSduiHomePageSupport3", false)
local fFlagSduiEdpClientTemplateCache = game:DefineFastFlag("SduiEdpClientTemplateCache", false)

local fFlagSduiEdpTemplatePrewarm = game:DefineFastFlag("SduiEdpTemplatePrewarm", false)
	and fFlagSduiEdpClientTemplateCache

local fFlagSduiLaunchTemplatePrewarm = game:DefineFastFlag("SduiLaunchTemplatePrewarm2", false)
local fFlagSduiExtendedCapabilitiesPrompts = game:DefineFastFlag("SduiExtendedCapabilitiesPrompts", false)
local FFlagSduiReleaseSearchResultsPageState = require(script.FFlagSduiReleaseSearchResultsPageState)

local fFlagSduiSearchClientTemplateCache = game:DefineFastFlag("SduiSearchClientTemplateCache", false)
	and fFlagSduiSearchResultsPageEnabled

local FFlagUserSearchPresenceStoreMigration = game:DefineFastFlag("SduiUserSearchTile", false)
	and require(script.FFlagUserSearchPresenceStoreMigration)
local FFlagSduiEdpPersistentActionBarPlayButton = require(script.FFlagSduiEdpPersistentActionBarPlayButton)
local fFlagAppChatDiscloseUpdateSecondVersion = game:DefineFastFlag("AppChatDiscloseUpdateSecondVersion", false)
local fFlagSduiPageCanvasCollectionLayout = game:DefineFastFlag("SduiPageCanvasCollectionLayout", false)
local fFlagSduiContainerQueries = game:DefineFastFlag("SduiContainerQueries2", false)
local fFlagInfoTableStableItemKeys = game:DefineFastFlag("InfoTableStableItemKeys", false)
local fFlagAppPageShellScrollToTopFocus = game:DefineFastFlag("AppPageShellScrollToTopFocus", false)
local fFlagFixSduiEdpTtiColdStart = game:DefineFastFlag("FixSduiEdpTtiColdStart", false)
local fFlagEDPTTIParityDefinitions = game:DefineFastFlag("EDPTTIParityDefinitions", false)
	and fFlagFixSduiEdpTtiColdStart

local fFlagLuaAppPlayButtonPrivatePT = game:DefineFastFlag("LuaAppPlayButtonPrivatePTSupport", false)
local fFlagLuaAppPlayButtonPrivatePTEnableDualButton = game:DefineFastFlag(
	"LuaAppPlayButtonPrivatePTEnableDualButton",
	false
) and fFlagLuaAppPlayButtonPrivatePT
local fFlagLuaAppPlayButtonPrivatePTEnableSingleButton = game:DefineFastFlag(
	"LuaAppPlayButtonPrivatePTEnableSingleButton",
	false
) and fFlagLuaAppPlayButtonPrivatePT and not fFlagLuaAppPlayButtonPrivatePTEnableDualButton
local fFlagAppPageShellScrollTelemetry = game:DefineFastFlag("AppPageShellScrollTelemetry", false)
local FFlagDataHydrationAccountReset = require(script.FFlagDataHydrationAccountReset)
local fFlagBuildComingSoon = game:DefineFastFlag("BuildComingSoon", false)
local fFlagBuildExperienceUnreadService = game:DefineFastFlag("BuildExperienceUnreadService", false)
	and FFlagDataHydrationAccountReset

local fFlagHomePageRefetchOnDataHydrationAccountReset = game:DefineFastFlag(
	"HomePageRefetchOnDataHydrationAccountReset2",
	false
) and FFlagDataHydrationAccountReset
local fFlagEnableGroupsSdui = game:DefineFastFlag("EnableGroupsSdui", false)
local fFlagEnableGroupSidebarSdui = game:DefineFastFlag("EnableGroupSidebarSdui12", false)
local fFlagEnableGroupOverviewPane = game:DefineFastFlag("EnableGroupOverviewPane2", false)
local fFlagEnableGroupHeader = game:DefineFastFlag("EnableGroupHeader2", false)
	and fFlagEnableGroupOverviewPane
	and fFlagEnableGroupsSdui
	and fFlagEnableGroupSidebarSdui

local FFlagUserListCtaAnalyticsEnabled = game:DefineFastFlag("EnableGroupMembersSduiPage", false)
	and fFlagEnableGroupHeader
	and require(script.FFlagUserListCtaAnalyticsEnabled)
local FFlagLuaAppOneByTwoHoverIdleAutoplay = require(script.FFlagLuaAppOneByTwoHoverIdleAutoplay)
local FFlagLuaAppVideoAutoplayPause = require(script.FFlagLuaAppVideoAutoplayPause)
local FFlagLuaAppVideoLoadFailureFallback = require(script.FFlagLuaAppVideoLoadFailureFallback)

return {
	FIntUserProfileStoreBatchSize = require(script.FIntUserProfileStoreBatchSize),
	FFlagUserProfilePlatformProfile = require(script.FFlagUserProfilePlatformProfile),
	FFlagUserProfileMergeCachedNames = require(script.FFlagUserProfileMergeCachedNames),

	Debug = require(script.Debug),
	UIBlox = require(script.UIBlox),
	FStringApisCdnUrl = require(script.FStringApisCdnUrl),
	FFlagAppPageShellScrollToTopFocus = fFlagAppPageShellScrollToTopFocus,
	FFlagAppPageShellScrollTelemetry = fFlagAppPageShellScrollTelemetry,
	isSubjectToDesktopPolicies = require(script.isSubjectToDesktopPolicies),
	FFlagExtendScrollingFramesBySafeInsets = game:DefineFastFlag("ExtendScrollingFramesBySafeInsets2", false),
	FFlagCentralOverlayExcludeDeviceSafePadding = game:DefineFastFlag("CentralOverlayExcludeDeviceSafePadding2", false),
	FFlagFixBulkPurchaseTopBarObfuscation = game:DefineFastFlag("FixBulkPurchaseTopBarObfuscation", false),
	GetFFlagAuthFlowProviderEnabled = require(script.GetFFlagAuthFlowProviderEnabled),
	FFlagAuthFlowStandaloneEnabled = require(script.FFlagAuthFlowStandaloneEnabled),
	FFlagLuaAppUseAppHttpStore = require(script.FFlagLuaAppUseAppHttpStore),
	FFlagLuaAppHeadShapeInventory = require(script.FFlagLuaAppHeadShapeInventory),
	FFlagEnableFlyoutNavRailBumperNavigation = game:DefineFastFlag("EnableFlyoutNavRailBumperNavigation", false),
	FFlagEnableNavRailTooltipAndTruncation = require(script.FFlagEnableNavRailTooltipAndTruncation),
	FFlagEnableOffersPrefetch = require(script.FFlagEnableOffersPrefetch),
	FFlagEnableLuaCommunityList = game:DefineFastFlag("EnableLuaCommunityList", false),
	FFlagEnableGroupOverviewPane = fFlagEnableGroupOverviewPane,
	FFlagEnableGroupSidebarSdui = fFlagEnableGroupSidebarSdui,
	FFlagEnableGroupHeader = fFlagEnableGroupHeader,
	FFlagGroupCommunitySessionTelemetry = game:DefineFastFlag("GroupCommunitySessionTelemetry", false),
	FFlagEnableGroupMembersSduiPage = FFlagUserListCtaAnalyticsEnabled,
	FFlagManuallyMigrateDeprecatedIconUsage = game:DefineFastFlag("ManuallyMigrateDeprecatedIconUsage", false),

	FFlagEnablePopLatencyOverlay = game:DefineFastFlag("EnablePopLatencyOverlay", false),

	FFlagEnableGameplayPopLatencyOverlay = game:DefineFastFlag("EnableGameplayPopLatencyOverlay", false),
	FFlagEnableGameplayPopLatencyOverlayForAdmins = game:DefineFastFlag(
		"EnableGameplayPopLatencyOverlayForAdmins",
		false
	),

	FFlagDebugEnablePopForcePicker = game:DefineFastFlag("DebugEnablePopForcePicker", false),

	getFFlagRemoveVirtualEventsExperiment = require(script.getFFlagRemoveVirtualEventsExperiment),
	getFStringWhitelistVerifiedUserId = require(script.getFStringWhitelistVerifiedUserId),
	getFFlagOverridePlayerVerifiedBadge = require(script.getFFlagOverridePlayerVerifiedBadge),
	FIntLuaAppBatchFetchingStatusDelayMs = require(script.FIntLuaAppBatchFetchingStatusDelayMs),

	FIntMomentsLinkCopiedReplaceGapMs = game:DefineFastInt("MomentsLinkCopiedReplaceGapMs", 150),
	ConvertUniverseIdToString = require(script.ConvertUniverseIdToString),
	GetFFlagEnableUseShowTopBar = require(script.GetFFlagEnableUseShowTopBar),
	GetFFlagEnableNavBarLabels = require(script.GetFFlagEnableNavBarLabels),
	FStringLuaAppEphemeralCounterPrefix = require(script.FStringLuaAppEphemeralCounterPrefix),
	GetFFlagEnablePeekViewStateOnMountParam = require(script.GetFFlagEnablePeekViewStateOnMountParam),
	FFlagLuaAppGamePassesDataHydrationMigrationEnabled = game:DefineFastFlag(
		"LuaAppGamePassesDataHydrationMigrationEnabled",
		false
	),
	FFlagLuaAppDataHydrationUpdateItem = game:DefineFastFlag("LuaAppDataHydrationUpdateItem", false),
	FFlagLuaAppDataHydrationConnectionsPlayedStore = require(script.FFlagLuaAppDataHydrationConnectionsPlayedStore),
	FFlagSduiExperienceDetailsSocialProof = require(script.FFlagSduiExperienceDetailsSocialProof),
	GetFFlagConsoleApplyTokenizationEdp = require(script.GetFFlagConsoleApplyTokenizationEdp),
	GetFFlagApplyResolutionScale = require(script.GetFFlagApplyResolutionScale),
	FFlagUIScaleEngineOptions = require(script.FFlagUIScaleEngineOptions),
	FFlagUIScaleDiscoveryEducation = require(script.FFlagUIScaleDiscoveryEducation),
	GetFFlagLuaAppEnableVirtualEventPlaceId = require(script.GetFFlagLuaAppEnableVirtualEventPlaceId),
	FFlagInGameRsvpPushUpsellEnabled = require(script.FFlagInGameRsvpPushUpsellEnabled),
	FFlagEnableRetryForLinkingProtocolFetch = require(script.FFlagEnableRetryForLinkingProtocolFetch),
	FIntLinkingProtocolFetchRetries = require(script.FIntLinkingProtocolFetchRetries),
	FIntLinkingProtocolFetchTimeoutMS = require(script.FIntLinkingProtocolFetchTimeoutMS),
	FFlagEnableMicrosoftStorePaymentsPlatform = require(script.FFlagEnableMicrosoftStorePaymentsPlatform),
	FFlagEnableMilkyWayPaymentsPlatformV2 = require(script.FFlagEnableMilkyWayPaymentsPlatformV2),
	FFlagFixOffSaleCurrentlyWearingItemNavigation = require(script.FFlagFixOffSaleCurrentlyWearingItemNavigation),
	FFlagAXMigrateEquipSlotsInputBindingsToRoactGamepad = require(
		script.FFlagAXMigrateEquipSlotsInputBindingsToRoactGamepad
	),
	FFlagAXLegacyIXPExposureLogging = require(script.FFlagAXLegacyIXPExposureLogging),
	FFlagAXCloseFilterOnBackgroundTap = require(script.FFlagAXCloseFilterOnBackgroundTap),
	FFlagAXPersonalizedRecommendationsMenu = require(script.FFlagAXPersonalizedRecommendationsMenu),
	FFlagFontFaceAX = game:DefineFastFlag("FontFaceAX", false),
	FFlagAXIntervalPerformanceTrackerScrollLengthVelocityLabels = require(
		script.FFlagAXIntervalPerformanceTrackerScrollLengthVelocityLabels
	),
	FFlagAXMigrateManageOutfitPageInputBindingsToFocusNavigation = require(
		script.FFlagAXMigrateManageOutfitPageInputBindingsToFocusNavigation
	),
	FFlagAXFixOrientationInputBlocking = require(script.FFlagAXFixOrientationInputBlocking),
	FFlagLuaAppDerivedStackAndSwitchState = game:DefineFastFlag("LuaAppDerivedStackAndSwitchState", false),
	FFlagUseSignalsRoduxStore = fFlagUseSignalsRoduxStore,
	FFlagUseSignalsNavigation = fFlagUseSignalsNavigation,
	FFlagRoduxSignalsNavigationMigration = fFlagRoduxSignalsNavigationMigration,
	FFlagSignalsNavP2NavigationPrimitives = fFlagSignalsNavP2NavigationPrimitives,
	FFlagSignalsNavP3aWrapAppPage = fFlagSignalsNavP3aWrapAppPage,
	FFlagSignalsNavP3bTopBar = fFlagSignalsNavP3bTopBar,
	FFlagSignalsNavP3dRouteGated = fFlagSignalsNavP3dRouteGated,
	FFlagSignalsNavP3fGameDetails = fFlagSignalsNavP3fGameDetails,
	FFlagSignalsNavP3cEvents = fFlagSignalsNavP3cEvents,
	FFlagSignalsNavP3eAuth = fFlagSignalsNavP3eAuth,
	FFlagSignalsNavP3gAvatarExperience = fFlagSignalsNavP3gAvatarExperience,
	FFlagUseSignalsForCountryCodeList = fFlagUseSignalsForCountryCodeList,
	FFlagUseSignalsForIsLocalUserSoothsayer = fFlagUseSignalsForIsLocalUserSoothsayer,
	FFlagUseSignalsForModeration = fFlagUseSignalsForModeration,
	FFlagUseSignalsForUserAccess = fFlagUseSignalsForUserAccess,
	FFlagSignalsNavP3hMisc = fFlagSignalsNavP3hMisc,
	FFlagSignalsNavP3Dispatch = fFlagSignalsNavP3Dispatch,
	FFlagNavigationCommandHandle = fFlagNavigationCommandHandle,
	FFlagSignalsNavP3Final = fFlagSignalsNavP3Final,
	FFlagSignalsNavProjected = fFlagSignalsNavProjected,
	FFlagSignalsNavDeferProjection = fFlagSignalsNavDeferProjection,
	FFlagSignalsNavPendingLock = fFlagSignalsNavPendingLock,
	FFlagSignalsNavHomeFlowBegin = fFlagSignalsNavHomeFlowBegin,
	FIntSignalsNavPendingLockFailsafeMs = game:DefineFastInt("SignalsNavPendingLockFailsafeMs", 5000),
	FFlagSignalsNavExperiment = fFlagSignalsNavExperiment,
	FStringMomentsFeedWatchPageRouteName = fStringMomentsFeedWatchPageRouteName,
	FIntMomentsSurfaceLoadTTISamplingRate = fIntMomentsSurfaceLoadTTISamplingRate,
	FIntMomentsSurfaceLoadTTIMaxMs = fIntMomentsSurfaceLoadTTIMaxMs,
	FFlagMomentsRemoveDeletedFromProfile = fFlagMomentsRemoveDeletedFromProfile,
	FFlagMomentsOptimisticProfilePending = fFlagMomentsOptimisticProfilePending,
	FFlagMomentsRefreshProfileOnPostStatus = fFlagMomentsRefreshProfileOnPostStatus,
	FFlagMomentsRefreshOwnMomentsAfterPublish = fFlagMomentsRefreshOwnMomentsAfterPublish,
	FFlagMomentsResolvePublishedPostFeedItem = fFlagMomentsResolvePublishedPostFeedItem,
	FFlagMomentsHideNavBarOnScroll = fFlagMomentsHideNavBarOnScroll,
	FFlagMomentsPostFeedback = fFlagMomentsPostFeedback,
	FFlagMomentsPostFeedbackFeedStatus = fFlagMomentsPostFeedbackFeedStatus,
	FFlagMomentsPostFeedbackProfilePill = fFlagMomentsPostFeedbackProfilePill,
	FFlagMomentsPostFeedbackResultCards = fFlagMomentsPostFeedbackResultCards,
	FFlagMomentsPostFeedbackPostingSnackbar = fFlagMomentsPostFeedbackPostingSnackbar,
	FFlagMomentsPostFeedbackShare = fFlagMomentsPostFeedbackShare,
	FFlagMomentsPostFeedbackListener = fFlagMomentsPostFeedbackListener,
	FFlagMomentsHidePostStatusToast = fFlagMomentsHidePostStatusToast,
	FFlagMomentsHidePostStatusToastEverywhere = fFlagMomentsHidePostStatusToastEverywhere,
	FFlagMomentsHidePostOutcomeToast = fFlagMomentsHidePostOutcomeToast,
	FFlagMomentsInExperienceShareBroadcast = fFlagMomentsInExperienceShareBroadcast,
	FFlagMomentsCreatorFollow = fFlagMomentsCreatorFollow,
	FFlagSocialFollowAttribution = fFlagSocialFollowAttribution,
	FFlagMomentsServeEDPVideos = fFlagMomentsServeEDPVideos,
	FFlagMomentsComments = fFlagMomentsComments,
	FFlagMomentsCommentsIxpEnabled = fFlagMomentsCommentsIxpEnabled,
	FFlagMomentsCommentsUseMockNetwork = fFlagMomentsCommentsUseMockNetwork,
	FFlagMomentsCommentDeepLinks = fFlagMomentsCommentDeepLinks,
	FFlagMomentsStatsDeepLink = fFlagMomentsStatsDeepLink,
	FFlagMomentsCreateAvatarPosts = fFlagMomentsCreateAvatarPosts,
	FFlagMomentsRenderAvatarPostsInFeed = fFlagMomentsRenderAvatarPostsInFeed,
	FFlagMomentsDeferAvatarPostsHydration = game:DefineFastFlag("MomentsDeferAvatarPostsHydration", false),
	FFlagProfileRenderAvatarMoments = fFlagProfileRenderAvatarMoments,
	FFlagMomentsRenderCreatePostStatus = defineFastFlag and fFlagMomentsCreateAvatarPosts,
	FFlagMomentsAvatarLookPublishErrors = fFlagMomentsAvatarLookPublishErrors,
	FFlagAXAvatarMomentsCreation = fFlagAXAvatarMomentsCreation,
	FFlagAddUILessMode = require(script.FFlagAddUILessMode),
	FIntAddUILessModeVariant = require(script.FIntAddUILessModeVariant),
	FFlagLuaAppDefaultHttpRetry = game:DefineFastFlag("LuaAppDefaultHttpRetry", false),
	FFlagAXMigrateEmoteMenuFromRoactGamepad = require(script.FFlagAXMigrateEmoteMenuFromRoactGamepad),
	FFlagDebugEnablePageLoadTrackerVisualizer = require(script.FFlagDebugEnablePageLoadTrackerVisualizer),
	FFlagLuaAppEnablePageLoadTracker = require(script.FFlagLuaAppEnablePageLoadTracker),
	FFlagPageLoadAllowImprovedDisconnectTiming = require(script.FFlagPageLoadAllowImprovedDisconnectTiming),
	FFlagLuaAppImproveComponentTrackingTiming = require(script.FFlagLuaAppImproveComponentTrackingTiming),
	FFlagLuaAppEnableMilestoneDeduplication = require(script.FFlagLuaAppEnableMilestoneDeduplication),
	FFlagLuaAppHomeThumbnailPrefetch = game:DefineFastFlag("LuaAppHomeThumbnailPrefetch", false),
	FFlagSduiPreloadImageClientHint = game:DefineFastFlag("SduiPreloadImageClientHint", false),
	FIntHomeThumbnailPrefetchMaxEntries = game:DefineFastInt("HomeThumbnailPrefetchMaxEntries", 4),
	FFlagLuaAppHomePageLoadTracker = fFlagLuaAppHomePageLoadTracker,
	FFlagLuaAppHomePagePLTDualLog = fFlagLuaAppHomePagePLTDualLog,
	FIntHomePagePLTSampleRate = fIntHomePagePLTSampleRate,
	FFlagLuaAppHomePageReadyToRender = fFlagLuaAppHomePageReadyToRender,
	FFlagAppContainerReadyToRender = fFlagAppContainerReadyToRender,
	FFlagLuaAppHomePageFirstImageLoadObserver = fFlagLuaAppHomePageFirstImageLoadObserver,
	FFlagLuaAppDesignFoundationsBridge = game:DefineFastFlag("LuaAppDesignFoundationsBridge", false),
	FFlagLuaAppEnableChatMilestones = require(script.FFlagLuaAppEnableChatMilestones),
	FFlagEnableTTIRecordWebViewMilestones = game:DefineFastFlag("EnableTTIRecordWebViewMilestones", false),
	FFlagLuaAppEnableContentfulPaintTracking = require(script.FFlagLuaAppEnableContentfulPaintTracking),
	GetFFlagEnableReadAloudInUA = require(script.GetFFlagEnableReadAloudInUA),
	FFlagLuaAppPageLoadTrackerJoinExperienceFix = require(script.FFlagLuaAppPageLoadTrackerJoinExperienceFix),
	FFlagEnableScreentimeMoreTimeOption = require(script.FFlagEnableScreentimeMoreTimeOption),
	FFlagLuaAppLCPTimingFix = require(script.FFlagLuaAppLCPTimingFix),
	FFlagLuaAppSortDeeplinkFix = require(script.FFlagLuaAppSortDeeplinkFix),
	FFlagImportVirtualCursorToUA = game:DefineFastFlag("ImportVirtualCursorToUA", false),
	FFlagVirtualCursorAutoFocusSuppression = game:DefineFastFlag("VirtualCursorAutoFocusSuppression", false),
	FFlagFocusNavigationRefocusSuppression = game:DefineFastFlag("FocusNavigationRefocusSuppression", false),
	FFlagVirtualCursorModularization = game:DefineFastFlag("VirtualCursorModularization6", false),
	FFlagLuaAppGamepadSelectionRespectsInteractable = game:DefineFastFlag(
		"LuaAppGamepadSelectionRespectsInteractable",
		false
	),
	FFlagEnableVirtualCursorMoveAssist = game:DefineFastFlag("EnableVirtualCursorMoveAssist2", false),
	FIntVirtualCursorMoveAssistLevel = game:DefineFastInt("VirtualCursorMoveAssistLevel", 0),
	FIntVirtualCursorMoveAssistHoverSpeed = game:DefineFastInt("VirtualCursorMoveAssistHoverSpeed", 0),

	FIntVirtualCursorMoveAssistSpeedSizeMinScale = game:DefineFastInt("VirtualCursorMoveAssistSpeedSizeMinScale", 0),
	FIntVirtualCursorMoveAssistSpeedSizeMaxScale = game:DefineFastInt("VirtualCursorMoveAssistSpeedSizeMaxScale", 0),
	FIntVirtualCursorMoveAssistSpeedSmoothingTimeMs = game:DefineFastInt(
		"VirtualCursorMoveAssistSpeedSmoothingTimeMs",
		0
	),
	FFlagVirtualCursorMoveAssistIntentRamp = game:DefineFastFlag("VirtualCursorMoveAssistIntentRamp", false),
	FFlagEnableVirtualCursorDebugging = game:DefineFastFlag("EnableVirtualCursorDebugging", false),
	FFlagErrorPromptUseLeaveGameHelper = require(script.FFlagErrorPromptUseLeaveGameHelper),
	FFlagVirtualCursorForTVRemoteKeycodes = game:DefineFastFlag("VirtualCursorForTVRemoteKeycodes", false),
	FFlagEnableGameLeftMessage = require(script.FFlagEnableGameLeftMessage),
	FFlagEnableAppRatingPromptLua = require(script.FFlagEnableAppRatingPromptLua),
	FFlagEnableAndroidAppRatingPromptLua = require(script.FFlagEnableAndroidAppRatingPromptLua),
	FFlagAXMISWithBlackbird = require(script.FFlagAXMISWithBlackbird),
	GetFFlagSystemTrayEnabled = require(script.GetFFlagSystemTrayEnabled),
	GetFFlagHideLaunchAtStartupMac = require(script.GetFFlagHideLaunchAtStartupMac),
	GetFFlagMacMenuBarContentUpdates = require(script.GetFFlagMacMenuBarContentUpdates),
	GetFFlagPlatformEventEnabled = require(script.GetFFlagPlatformEventEnabled),
	GetFStringPlatformEventUrl = require(script.GetFStringPlatformEventUrl),
	FFlagPlatformLeaderboardRccEnabled = require(script.FFlagPlatformLeaderboardRccEnabled),
	FFlagPlatformLeaderboardDebugLogging = require(script.FFlagPlatformLeaderboardDebugLogging),
	FFlagPlatformLeaderboardPersistStoreOnRemount = require(script.FFlagPlatformLeaderboardPersistStoreOnRemount),
	FFlagLuaAppForumsDeeplinkFix = require(script.FFlagLuaAppForumsDeeplinkFix),
	FStringLuaAppAdPreferencesUrl = require(script.FStringLuaAppAdPreferencesUrl),
	FFlagLuaAppEnableReportBadge = game:DefineFastFlag("LuaAppEnableReportBadge", false),
	FFlagEnableGroupAnnouncementReporting = require(script.FFlagEnableGroupAnnouncementReporting),
	FFlagExpChatWindowSyncUnibar = game:DefineFastFlag("ExpChatWindowSyncUnibar", false),
	FFlagExpChatInitializeWindowFromGameSettings = game:DefineFastFlag(
		"ExpChatInitializeWindowFromGameSettings",
		false
	),
	FFlagExpChatComposerFigmaParity = game:DefineFastFlag("ExpChatComposerFigmaParity", false),
	FFlagExpChatComposerTextWrap = game:DefineFastFlag("ExpChatComposerTextWrap", false),
	FFlagExpChatPresetChatBadgeExperimentCleanup = game:DefineFastFlag(
		"ExpChatPresetChatBadgeExperimentCleanup",
		false
	),
	FFlagChatInputBarGuardInvalidUtf8 = game:DefineFastFlag("ChatInputBarGuardInvalidUtf8", false),
	FFlagExpChatAutocompleteOptimization = game:DefineFastFlag("ExpChatAutocompleteOptimization", false),
	FFlagExpChatWhisperSetDirectChatRequester = game:DefineFastFlag("ExpChatWhisperSetDirectChatRequester", false),
	FFlagExpChatIgnoreWhisperNameForDirectChat = game:DefineFastFlag("ExpChatIgnoreWhisperNameForDirectChat", false),
	FFlagExpChatTypingIndicators = game:DefineFastFlag("ExpChatTypingIndicators", false),
	FFlagExpChatDictation = require(script.FFlagExpChatDictation),
	FFlagExpChatContinuousDictation = require(script.FFlagExpChatContinuousDictation),
	FFlagExpChatLongPressContinuousDictation = require(script.FFlagExpChatLongPressContinuousDictation),
	FFlagExpChatDictationVoiceTypingModeSetting = require(script.FFlagExpChatDictationVoiceTypingModeSetting),
	FFlagExpChatDictationContinuousSafetyReminder = require(script.FFlagExpChatDictationContinuousSafetyReminder),
	FFlagExpChatDictationStateStore = fFlagExpChatDictationStateStore,
	FFlagDictationAudioDeviceInputEnabled = game:DefineFastFlag("DictationAudioDeviceInputEnabled", false),
	FFlagMessageComposerDictationNotices = game:DefineFastFlag("MessageComposerDictationNotices", false),
	FFlagExpChatDictationMicToastFix = game:DefineFastFlag("ExpChatDictationMicToastFix", false),

	FIntDictationTranscriptionTimeoutMs = game:DefineFastInt("DictationTranscriptionTimeoutMs", 5000),

	FFlagDictationTranscriptionFinished = game:DefineFastFlag("DictationTranscriptionFinished", false),
	FFlagExpChatContinuousListeningChatIconDot = game:DefineFastFlag("ExpChatContinuousListeningChatIconDot", false)
		and fFlagExpChatDictationStateStore,

	FFlagExpChatDictationStopOnSafetyIntervention = require(script.FFlagExpChatDictationStopOnSafetyIntervention),
	FFlagExpChatIgnoreHistoricalMessages = require(script.FFlagExpChatIgnoreHistoricalMessages),
	FFlagExpChatRenderHistoricalMessages = require(script.FFlagExpChatRenderHistoricalMessages),
	FFlagExpChatReportHistoricalRenders = require(script.FFlagExpChatReportHistoricalRenders),
	FFlagExpChatMessageHistoryExperiment = require(script.FFlagExpChatMessageHistoryExperiment),
	FFlagExpChatHistoricalMessagesUnibarUnread = require(script.FFlagExpChatHistoricalMessagesUnibarUnread),
	FFlagExpChatHistoricalUnreadExcludeLocalUser = require(script.FFlagExpChatHistoricalUnreadExcludeLocalUser),
	FFlagExpChatReportHistoryReplayed = require(script.FFlagExpChatReportHistoryReplayed),
	EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint = game:GetEngineFeature(
		"PresetChatUseExpressionTrayOptionsEndpoint"
	),

	FFlagFontFaceSocialFriends = game:DefineFastFlag("FontFaceSocialFriends", false),
	FFlagAddFriendsSessionId = game:DefineFastFlag("AddFriendsSessionId", false),
	FFlagFriendsPageViewBtnEnabled = require(script.FFlagFriendsPageViewBtnEnabled),
	FFlagFriendsPageUserListEnabled = require(script.FFlagFriendsPageUserListEnabled),
	FFlagFriendsPageAlwaysOpenPPV = require(script.FFlagFriendsPageAlwaysOpenPPV),
	FFlagUserSearchEmptyPageNewIcons = game:DefineFastFlag("UserSearchEmptyPageNewIcons", false),
	FFlagExperiencesOnProfile = require(script.FFlagExperiencesOnProfile),
	FFlagCiDeprecateFindFriendsModal = game:DefineFastFlag("CiDeprecateFindFriendsModal", false),
	FFlagUserSearchGoBackOnCancel = game:DefineFastFlag("UserSearchGoBackOnCancel", false),
	FFlagPPVEnable3DBackground = require(script.FFlagPPVEnable3DBackground),
	FFlagProfilePlatformEnableAvatarBackground = require(script.FFlagProfilePlatformEnableAvatarBackground),
	FFlagEnableVerifiedBadgeStore = require(script.FFlagEnableVerifiedBadgeStore),
	FFlagEnablePlatformProfileContextualMenuOption = require(script.FFlagEnablePlatformProfileContextualMenuOption),
	FFlagPlayerSearchEnableOnlineFrequents = game:DefineFastFlag("PlayerSearchEnableOnlineFrequents", false),
	FFlagTCUpdateProfileCTAButton = game:DefineFastFlag("TCUpdateProfileCTAButton", false),
	FFlagTCShareLinkErrorModal = game:DefineFastFlag("TCShareLinkErrorModal", false),
	FFlagTCShareLinkErrorModalTextRename = game:DefineFastFlag("TCShareLinkErrorModalTextRename", false),
	FFlagTCShareLinkWrongRecipient = game:DefineFastFlag("TCShareLinkWrongRecipient", false),
	FFlagTCParentChildAutoUpgrade = require(script.FFlagTCParentChildAutoUpgrade),
	FFlagUserSearchClassmatesInsight = require(script.FFlagUserSearchClassmatesInsight),
	FFlagProfileInsightsParseClassmates = require(script.FFlagProfileInsightsParseClassmates),
	FFlagProfileInsightsKeyByRankingStrategy = require(script.FFlagProfileInsightsKeyByRankingStrategy),
	FFlagTFClassmatesProfileInsight = require(script.FFlagTFClassmatesProfileInsight),
	FStringConnectionGraphCoreAmpNameSpace = require(script.FStringConnectionGraphCoreAmpNameSpace),
	FStringParentLinkAmpNameSpace = require(script.FStringParentLinkAmpNameSpace),
	FFlagPlayerSearchEnableOnlineFrequentsForAll = game:DefineFastFlag(
		"PlayerSearchEnableOnlineFrequentsForAll",
		false
	),
	FFlagFriendsStoreSortOnlineFriendsByRank = require(script.FFlagFriendsStoreSortOnlineFriendsByRank),
	FFlagFriendsActivityFeedEnabled = require(script.FFlagFriendsActivityFeedEnabled),
	FFlagBadgeVisibilitySettingEnabled = require(script.FFlagBadgeVisibilitySettingEnabled),
	FStringIsVerified18PlusAmpFeature = require(script.FStringIsVerified18PlusAmpFeature),
	FStringEligibleForFacialAgeEstimationAmpFeature = require(script.FStringEligibleForFacialAgeEstimationAmpFeature),
	FStringEligibleToAgeVerifyAmpFeature = require(script.FStringEligibleToAgeVerifyAmpFeature),
	FFlagAmpWizardEntryPointEventCtxFallback = game:DefineFastFlag("AmpWizardEntryPointEventCtxFallback", false),
	FStringShowAddTrustedFriendsHeaderTextAmpFeature = require(script.FStringShowAddTrustedFriendsHeaderTextAmpFeature),
	FStringTriggerAgeCheckUpsellIncludingVPCAmpFeature = require(
		script.FStringTriggerAgeCheckUpsellIncludingVPCAmpFeature
	),
	FStringAgeCheckAmpNameSpace = require(script.FStringAgeCheckAmpNameSpace),
	FStringCoreContentAmpNameSpace = require(script.FStringCoreContentAmpNameSpace),
	FFlagQRInSearchProfileQR = require(script.FFlagQRInSearchProfileQR),
	FFlagQRInSearchScanner = require(script.FFlagQRInSearchScanner),
	FFlagUserSearchAddFocusActionsSupport = require(script.FFlagUserSearchAddFocusActionsSupport),
	FFlagUserSearchUsePreviousUsernameMatch = game:DefineFastFlag("UserSearchUsePreviousUsernameMatch", false),
	FFlagUserSearchUseThisIsYou = game:DefineFastFlag("UserSearchUseThisIsYou", false),
	FFlagDisableCopyUsernameOnConsole = require(script.FFlagDisableCopyUsernameOnConsole),
	FFlagAddFriendsUserListEnabled = require(script.FFlagAddFriendsUserListEnabled),
	FFlagAddFriendsPageTrustedFriendRequestSection = require(script.FFlagAddFriendsPageTrustedFriendRequestSection),
	FFlagAddFriendsIgnoreAllMenuFocusNavigation = game:DefineFastFlag("AddFriendsIgnoreAllMenuFocusNavigation", false),
	FFlagUserSearchResultsHeaderEnabled = require(script.FFlagUserSearchResultsHeaderEnabled),
	FIntTrustedFriendRequestsPageSize = require(script.FIntTrustedFriendRequestsPageSize),
	FIntInitialTrustedFriendRequestsPageSize = require(script.FIntInitialTrustedFriendRequestsPageSize),
	FFlagTrustedFriendCandidatesSection = require(script.FFlagTrustedFriendCandidatesSection),
	FFlagTrustedFriendStarEnabled = require(script.FFlagTrustedFriendStarEnabled),
	FFlagAddFriendsPageKeepAcceptedRequest = require(script.FFlagAddFriendsPageKeepAcceptedRequest),
	FFlagAddFriendsAcceptedRequestUx = require(script.FFlagAddFriendsAcceptedRequestUx),
	FFlagAddFriendsClassmateFriendRequestSource = require(script.FFlagAddFriendsClassmateFriendRequestSource),
	FFlagAddFriendsPageUpdateOnNewFriendshipRequest = require(script.FFlagAddFriendsPageUpdateOnNewFriendshipRequest),
	FFlagFriendsStoresRealtimeListener = require(script.FFlagFriendsStoresRealtimeListener),
	FFlagPPVBackgroundUse2DAsLoadingState = require(script.FFlagPPVBackgroundUse2DAsLoadingState),
	FFlagProfileAvatarSeamlessLoad = game:DefineFastFlag("ProfileAvatarSeamlessLoad", false),
	FFlagProfileAvatarLoadTelemetry = game:DefineFastFlag("ProfileAvatarLoadTelemetry", false),
	FFlagProfileAvatarStandInBodyShape = game:DefineFastFlag("ProfileAvatarStandInBodyShape", false),
	FFlagEnableRecommendationsForPCGDK = require(script.FFlagEnableRecommendationsForPCGDK),
	FFlagFixCarouselScrollButtonPosition = require(script.FFlagFixCarouselScrollButtonPosition),
	FFlagFixSpatialUICaptures = require(script.FFlagFixSpatialUICaptures),
	FFlagSkipBlockModal = require(script.FFlagSkipBlockModal),
	FFlagDisableBlockAndReport = require(script.FFlagDisableBlockAndReport),
	FFlagDebugAppChatEnableDomLocators = require(script.FFlagDebugAppChatEnableDomLocators),
	FFlagAppChatDomLocatorFoundationMigration = require(script.FFlagAppChatDomLocatorFoundationMigration),
	FFlagAppChatRemoveNotifications = require(script.FFlagAppChatRemoveNotifications),
	FFlagAppChatMigrateChatEventReceiver = require(script.FFlagAppChatMigrateChatEventReceiver),
	FFlagAppChatRefreshHistoryOnPush = game:DefineFastFlag("AppChatRefreshHistoryOnPush", false),
	FFlagAppChatReactivePaneLayoutOnRotation = require(script.FFlagAppChatReactivePaneLayoutOnRotation),
	FFlagAppChatEarlyTestingLinks = require(script.FFlagAppChatEarlyTestingLinks),
	FFlagAppChatNavigateBackIfOSAUnacknowledged = require(script.FFlagAppChatNavigateBackIfOSAUnacknowledged),
	FFlagAppChatEnableU13ChatOptIn = require(script.FFlagAppChatEnableU13ChatOptIn),
	FFlagAppChatShowOSAOnPageEntry = require(script.FFlagAppChatShowOSAOnPageEntry),
	FFlagPartyDevAPIToRespectThirdPartySettingsEnabled = require(
		script.FFlagPartyDevAPIToRespectThirdPartySettingsEnabled
	),
	FFlagAppChatToastChatTerminologyFixEnabled = game:DefineFastFlag("AppChatToastChatTerminologyFixEnabled", false),
	FFlagRemoveFriendsChatUnibarEntrypoints = game:DefineFastFlag("RemoveFriendsChatUnibarEntrypoints", false),
	FFlagEnablePartyNudgeAfterJoin = require(script.FFlagEnablePartyNudgeAfterJoin),
	FFlagShowFriendJoinedYouToastForNonReferredJoins = require(script.FFlagShowFriendJoinedYouToastForNonReferredJoins),
	FFlagGuacCanRenderTransferOnProfile = game:DefineFastFlag("GuacCanRenderTransferOnProfile", false),
	GetFFlagFixSeamlessVoiceIntegrationWithPrivateVoice = require(
		script.GetFFlagFixSeamlessVoiceIntegrationWithPrivateVoice
	),
	FFlagAppChatUseActivationOnFocus = game:DefineFastFlag("AppChatUseActivationOnFocus", false),
	FFlagEnableFriendsRenamingForAll = game:DefineFastFlag("EnableFriendsRenamingForAll", false),
	FFlagTCUpsellModalEnabled_DEV = require(script.FFlagTCUpsellModalEnabled_DEV),
	FFlagDebugEnableTCDoubleOptIn_DEV = require(script.FFlagDebugEnableTCDoubleOptIn_DEV),
	GetFFlagFixPartyVoiceGetPermissions = require(script.GetFFlagFixPartyVoiceGetPermissions),
	FIntPartyVoiceJoinRequestPulseCheckTimeout = game:DefineFastInt("PartyVoiceJoinRequestPulseCheckTimeout", 0),
	GetFFlagSeamlessVoiceConsentToastPolicy = require(script.GetFFlagSeamlessVoiceConsentToastPolicy),
	FFlagMoveInExperienceModeToEditProfile = require(script.FFlagMoveInExperienceModeToEditProfile),
	FFlagEnableSquadDeeplinkWithChatId = game:DefineFastFlag("EnableSquadDeeplinkWithChatId", false),
	FFlagForceEnableLuckyRecommendation = require(script.FFlagForceEnableLuckyRecommendation),
	FFlagEnableLuckyRecommendationExperimentation = require(script.FFlagEnableLuckyRecommendationExperimentation),
	FFlagEnableSquadTopBannerWideMode = require(script.FFlagEnableSquadTopBannerWideMode),
	GetFFlagIsSquadEnabled = require(script.GetFFlagIsSquadEnabled),
	GetFFlagEnableSocialCards = require(script.GetFFlagEnableSocialCards),
	FFlagLuaAppSupportNonSduiTypeForServerTriggeredModals = require(
		script.FFlagLuaAppSupportNonSduiTypeForServerTriggeredModals
	),
	FFlagUseSignalsForSquadExperienceInviteStatus = fFlagUseSignalsForSquadExperienceInviteStatus,
	FFlagUseSignalsForSquadExperienceInvite = fFlagUseSignalsForSquadExperienceInvite,
	FFlagEnablePrivatePartyStartJoin = require(script.FFlagEnablePrivatePartyStartJoin),
	FFlagEnablePrivatePartyAcceptInvite = require(script.FFlagEnablePrivatePartyAcceptInvite),
	FFlagEnableDeepLinkHistoryWithModalAPI = require(script.FFlagEnableDeepLinkHistoryWithModalAPI),
	FFlagDebugSquadLogsEnabled = require(script.FFlagDebugSquadLogsEnabled),
	FFlagSquadAppChatRTNFix = require(script.FFlagSquadAppChatRTNFix),
	FFlagEnableAmpWizardDeepLink = require(script.FFlagEnableAmpWizardDeepLink),
	FFlagEnableAmpWizardDeepLinkValidateUserId = require(script.FFlagEnableAmpWizardDeepLinkValidateUserId),
	FFlagEnableAEGIS2CommsFAEUpsell = require(script.FFlagEnableAEGIS2CommsFAEUpsell),
	FFlagAFPConnectionsChannelsHeader = require(script.FFlagAFPConnectionsChannelsHeader),
	FFlagEnableSchoolEntry = require(script.FFlagEnableSchoolEntry),
	FFlagEnableRadar = require(script.FFlagEnableRadar),
	FFlagSchoolsEntryRequiresOpenSchool = require(script.FFlagSchoolsEntryRequiresOpenSchool),
	FFlagAddFriendsPageFAEUpsell = require(script.FFlagAddFriendsPageFAEUpsell),
	FFlagExpChatUseGuacForFOMOUpsell = require(script.FFlagExpChatUseGuacForFOMOUpsell),
	FFlagExpChatUseGuacForCrossAgeChat = require(script.FFlagExpChatUseGuacForCrossAgeChat),
	FFlagEnableAppStoreAgeSignalsOnHomePage = require(script.FFlagEnableAppStoreAgeSignalsOnHomePage),
	FFlagAgeBasedUXHomepageVerificationBannerLockIcon = game:DefineFastFlag(
		"AgeBasedUXHomepageVerificationBannerLockIcon",
		false
	),
	FFlagAgeBasedUXHomepageVerificationBannerGreyButton = game:DefineFastFlag(
		"AgeBasedUXHomepageVerificationBannerGreyButton",
		false
	),
	FFlagEnableAEGIS2AppChatConversationBanner = require(script.FFlagEnableAEGIS2AppChatConversationBanner),
	FStringAEGIS2AppChatAgeVerifiedRealtimeNamespace = game:DefineFastString(
		"AEGIS2AppChatAgeVerifiedRealtimeNamespace",
		"AgeVerificationStatusChange"
	),
	GetFFlagLuaAppEnableTopBanner = require(script.GetFFlagLuaAppEnableTopBanner),
	getFFlagPYMKAddFriendsEntry = require(script.getFFlagPYMKAddFriendsEntry),
	getFFlagSocialTabReplaceRefreshConversations = require(script.getFFlagSocialTabReplaceRefreshConversations),
	isCharacterNameHandlerEnabled = require(script.isCharacterNameHandlerEnabled),
	getFFlagRemoveDataLoaderTimer = require(script.getFFlagRemoveDataLoaderTimer),
	getFStringSelfProfileView = require(script.getFStringSelfProfileView),
	FIntFriendsCarouselFetchPageDistance = require(script.FIntFriendsCarouselFetchPageDistance),
	FFlagDisableAutocorrectSocialUserSearch = require(script.FFlagDisableAutocorrectSocialUserSearch),
	FFlagLuaAppLogSocialUserSearchUXExposure = require(script.FFlagLuaAppLogSocialUserSearchUXExposure),
	FStringCapturesIXPLayer = require(script.FStringCapturesIXPLayer),
	FStringSocialCaptureIXPLayer = require(script.FStringSocialCaptureIXPLayer),
	FStringSocialCaptureTakenIXPLayer = require(script.FStringSocialCaptureTakenIXPLayer),
	GetFFlagEnableCommonFriendsMenu = require(script.GetFFlagEnableCommonFriendsMenu),
	GetFFlagEnableAppChatInExperience = require(script.GetFFlagEnableAppChatInExperience),
	getFStringAppChatInExperienceIXPLayer = require(script.getFStringAppChatInExperienceIXPLayer),
	FIntFriendsCarouselSocialBtnFriendsLimit = require(script.FIntFriendsCarouselSocialBtnFriendsLimit),
	FStringSocialOnboardingExperimentLayer = require(script.FStringSocialOnboardingExperimentLayer),
	FStringPaginatedCarouselExperimentLayer = require(script.FStringPaginatedCarouselExperimentLayer),
	FIntFriendsCarouselInitialFetchSize = require(script.FIntFriendsCarouselInitialFetchSize),
	FStringNewFriendRequestsBadgeLayer = require(script.FStringNewFriendRequestsBadgeLayer),
	FFlagProfilePlatformEnableInventory = require(script.FFlagProfilePlatformEnableInventory),
	FFlagProfilePlatformEnableStore = require(script.FFlagProfilePlatformEnableStore),
	FFlagProfilePlatformEnableImpressions = require(script.FFlagProfilePlatformEnableImpressions),
	FFlagProfilePlatformEnableSchoolChip = require(script.FFlagProfilePlatformEnableSchoolChip),
	GetFFlagEnableCurrencyTransferFlow = require(script.GetFFlagEnableCurrencyTransferFlow),
	FFlagProfilePlatformEnableCurrencyTransfer = require(script.FFlagProfilePlatformEnableCurrencyTransfer),
	FFlagEnableCurrencyTransferDeepLink = require(script.FFlagEnableCurrencyTransferDeepLink),
	FFlagEnableAmpV2Wizard = require(script.FFlagEnableAmpV2Wizard),
	FFlagAmpV2WizardInheritNavigationVisibility = game:DefineFastFlag("AmpV2WizardInheritNavigationVisibility", false),
	FFlagLuaAppPlatformRestrictionsVpcUseUfo = game:DefineFastFlag("LuaAppPlatformRestrictionsVpcUseUfo", false),
	FFlagRouteStandaloneAmpThroughUniversalApp = game:DefineFastFlag("RouteStandaloneAmpThroughUniversalApp", false),
	FFlagCurrencyTransferDeepLinkValidateSender = require(script.FFlagCurrencyTransferDeepLinkValidateSender),
	FFlagEnablePlusUpsellDeepLink = require(script.FFlagEnablePlusUpsellDeepLink),
	FFlagEnableRobuxTransferFlowEventIngest = require(script.FFlagEnableRobuxTransferFlowEventIngest),
	GetEngineFeatureEnablePromptRobuxTransfer = require(script.GetEngineFeatureEnablePromptRobuxTransfer),
	GetEngineFeatureEnablePromptRobuxTransferDedicatedUpsellEvent = require(
		script.GetEngineFeatureEnablePromptRobuxTransferDedicatedUpsellEvent
	),
	FFlagProfilePlatformTrustedConnectionsMVP = game:DefineFastFlag("ProfilePlatformTrustedConnectionsMVP", false),
	FFlagProfilePlatformNewProfileHeader = require(script.FFlagProfilePlatformNewProfileHeader),
	FFlagProfilePlatformExitStandaloneEditor = require(script.FFlagProfilePlatformExitStandaloneEditor),
	FFlagProfilePlatformPeekDraggerContrast = require(script.FFlagProfilePlatformPeekDraggerContrast),
	FFlagProfilePlatformUniformIdentityBadgeSize = require(script.FFlagProfilePlatformUniformIdentityBadgeSize),
	FFlagProfilePlatformMeTabMobileProfileHero = require(script.FFlagProfilePlatformMeTabMobileProfileHero),
	FFlagProfileAboutDetailsUseSheet = require(script.FFlagProfileAboutDetailsUseSheet),
	FFlagProfileMomentSceneOutfitPoster = require(script.FFlagProfileMomentSceneOutfitPoster),
	FFlagProfilePlatformAddTC = require(script.FFlagProfilePlatformAddTC),
	FFlagProfileTFCardUseQrScanContext = require(script.FFlagProfileTFCardUseQrScanContext),
	FFlagSocialEnableProfileInspectAndBuy = require(script.FFlagSocialEnableProfileInspectAndBuy),
	FFlagSocialEnableProfileInspectAndBuyAnalytics = require(script.FFlagSocialEnableProfileInspectAndBuyAnalytics),
	FFlagSocialEnableProfileInspectAndBuyConsoleFocusNav = require(
		script.FFlagSocialEnableProfileInspectAndBuyConsoleFocusNav
	),
	FFlagProfileInspectAvatarSpin = require(script.FFlagProfileInspectAvatarSpin),
	FFlagProfileInspectAvatarSlideIn = require(script.FFlagProfileInspectAvatarSlideIn),
	FFlagProfileInspectAvatarShopChip = require(script.FFlagProfileInspectAvatarShopChip),
	FFlagProfileContextualMenuDisableFix = require(script.FFlagProfileContextualMenuDisableFix),
	FFlagProfileFixMenuNavigation = require(script.FFlagProfileFixMenuNavigation),
	FFlagEnableProfileCompletion = require(script.FFlagEnableProfileCompletion),
	FStringPreviousFriendRequestsCountEngineFeature = require(script.FStringPreviousFriendRequestsCountEngineFeature),
	getFFlagDebugUnfilteredThreads = require(script.getFFlagDebugUnfilteredThreads),
	FFlagProfileEnableSocialNetworksUsernames = require(script.FFlagProfileEnableSocialNetworksUsernames),
	GetFFlagFixConnectTabSearchBarHeight = require(script.GetFFlagFixConnectTabSearchBarHeight),
	FFlagSearchTopResultsTabEnabledForAll = require(script.FFlagSearchTopResultsTabEnabledForAll),
	FFlagCapturesPostEnabledForAll = require(script.FFlagCapturesPostEnabledForAll),
	FFlagCapturesGalleryAboveSideSheet = require(script.FFlagCapturesGalleryAboveSideSheet),
	FFlagEnableOnPlatformSharingExperiment = require(script.FFlagEnableOnPlatformSharingExperiment),
	FFlagFriendsCarouselUseFindFriendsOnDesktop = require(script.FFlagFriendsCarouselUseFindFriendsOnDesktop),
	FFlagShowRequestsInCarouselForAllUsers = require(script.FFlagShowRequestsInCarouselForAllUsers),
	FFlagSocialCarouselInGameTitleMarquee = game:DefineFastFlag("SocialCarouselInGameTitleMarquee4", false),
	FFlagSocialCarouselInGamePlayIcon = require(script.FFlagSocialCarouselInGamePlayIcon),
	getFFlagSettingsHubIndependentBackgroundVisibility = require(
		script.getFFlagSettingsHubIndependentBackgroundVisibility
	),
	getFFlagAppChatPCMFixBlocking = require(script.getFFlagAppChatPCMFixBlocking),
	GetFFlagLocalMutedNilFix = require(script.GetFFlagLocalMutedNilFix),
	GetFFlagAvatarChatServiceEnabled = require(script.GetFFlagAvatarChatServiceEnabled),
	GetFFlagJoinWithoutMicPermissions = require(script.GetFFlagJoinWithoutMicPermissions),
	GetFFlagAppChatInExpToastSnoozeMenuDismissFix = require(script.GetFFlagAppChatInExpToastSnoozeMenuDismissFix),
	FFlagBlendedSerpUserPresenceInLineEnabled = require(script.FFlagBlendedSerpUserPresenceInLineEnabled),
	FFlagRefactorButtonTileCircular = require(script.FFlagRefactorButtonTileCircular),
	FFlagEnableNewAddFriendsTileForAll = require(script.FFlagEnableNewAddFriendsTileForAll),
	GetFFlagSeamlessVoiceFTUX = require(script.GetFFlagSeamlessVoiceFTUX),
	GetFFlagNonVoiceFTUX = require(script.GetFFlagNonVoiceFTUX),
	getFFlagExpChatAlwaysRunTCS = require(script.getFFlagExpChatAlwaysRunTCS),
	getFFlagExpChatProtectedChatInternalAPIs = require(script.getFFlagExpChatProtectedChatInternalAPIs),
	GetFFlagMemoizeChatReportingMenu = require(script.GetFFlagMemoizeChatReportingMenu),
	GetFFlagCheckUniversePlaceBeforeSuspending = require(script.GetFFlagCheckUniversePlaceBeforeSuspending),
	FFlagContentFeedEnableReactions = require(script.FFlagContentFeedEnableReactions),
	FFlagQRCodeScannerDeeplinkEnabledForAll = require(script.FFlagQRCodeScannerDeeplinkEnabledForAll),
	FFlagProfilePlatformFavoritesEnableGameDetailAnalytics = require(
		script.FFlagProfilePlatformFavoritesEnableGameDetailAnalytics
	),
	GetFFlagEnableInAppBugReporting = require(script.GetFFlagEnableInAppBugReporting),
	FFlagInAppBugReporterReportMenuEntry = game:DefineFastFlag("InAppBugReporterReportMenuEntry", false),
	FFlagRegisterQRCodeKeyInEngine = require(script.FFlagRegisterQRCodeKeyInEngine),
	FFlagEnablePartyQuickStartButton = require(script.FFlagEnablePartyQuickStartButton),
	FFlagProfilePlatformImproveGameDetailsAnalytics = game:DefineFastFlag(
		"ProfilePlatformImproveGameDetailsAnalytics",
		false
	),
	FFlagExpChatUseAdorneeStore = require(script.FFlagExpChatUseAdorneeStore),
	FFlagExpChatUseProximityStore = require(script.FFlagExpChatUseProximityStore),
	FFlagExpChatUseChatMuteStore = require(script.FFlagExpChatUseChatMuteStore),
	FFlagExpChatUseChannelTabsStore = require(script.FFlagExpChatUseChannelTabsStore),
	FFlagExpChatUseSharedChannelTabDisplayLabel = game:DefineFastFlag("ExpChatUseSharedChannelTabDisplayLabel2", false),
	FFlagExpChatUseChatConfigStore = require(script.FFlagExpChatUseChatConfigStore),
	FFlagExpChatTabShortcutNav = require(script.FFlagExpChatTabShortcutNav),
	FFlagAppChatDistinctUnibarEntryPoint = game:DefineFastFlag("AppChatDistinctUnibarEntryPoint", false),
	FFlagExpChatFriendsTabRequireDefaultChannels = require(script.FFlagExpChatFriendsTabRequireDefaultChannels),
	FFlagExpChatCanShowFriendsTab = require(script.FFlagExpChatCanShowFriendsTab),
	FFlagSideSheetHeaderChatIcon = game:DefineFastFlag("SideSheetHeaderChatIcon", false),
	FFlagFriendsChatHasFriendsGate = require(script.FFlagFriendsChatHasFriendsGate),
	FFlagFriendsChatSuggestedUsers = require(script.FFlagFriendsChatSuggestedUsers),
	FFlagFriendsChatSuggestedUsersXSmallRows = require(script.FFlagFriendsChatSuggestedUsersXSmallRows),
	FFlagExpChatFriendsTabFewFriendsUserExposure = require(script.FFlagExpChatFriendsTabFewFriendsUserExposure),
	FFlagExpChatSelectTextChatTabByName = require(script.FFlagExpChatSelectTextChatTabByName),
	FFlagExpChatStickyTabs = require(script.FFlagExpChatStickyTabs),
	FFlagExpChatTextChannelWindowPlayerRoles = game:DefineFastFlag("ExpChatTextChannelWindowPlayerRoles2", false),
	FFlagChatTranslationReadsUserGameSettings = textChatServiceSettingsSaved,
	FFlagDebugFriendsChat = require(script.FFlagDebugFriendsChat),
	FFlagFriendsChatConversationListFocusNav = game:DefineFastFlag("FriendsChatConversationListFocusNavRC1", false),
	FFlagFriendsChatDiscloseUpdateSecondVersion = game:DefineFastFlag("FriendsChatDiscloseUpdateSecondVersion", false),
	FFlagFriendsChatEnableConversationConsent = game:DefineFastFlag("FriendsChatEnableConversationConsent2", false),
	FFlagCIDeeplinkEnabledForAll = require(script.FFlagCIDeeplinkEnabledForAll),
	FFlagAddCommunityLockedToCommunityProfile = require(script.FFlagAddCommunityLockedToCommunityProfile),
	FFlagAddCommunityDeactivatedToJoinPrompt = game:DefineFastFlag("AddCommunityDeactivatedToJoinPrompt", false),
	FFlagUseMediaPlayerInCarousel = require(script.FFlagUseMediaPlayerInCarousel),
	FStringSocialCarouselTreatment = require(script.FStringSocialCarouselTreatment),
	FFlagEnableSocialProofUserList = require(script.FFlagEnableSocialProofUserList),
	FFlagEnableSocialTabsPage = require(script.FFlagEnableSocialTabsPage),
	FFlagSocialTabsPageDockedPanelSafeArea = require(script.FFlagSocialTabsPageDockedPanelSafeArea),
	FFlagEnableSocialProofVerticalUserListSheet = require(script.FFlagEnableSocialProofVerticalUserListSheet),
	FFlagEnableSocialProofOnItemDetails = require(script.FFlagEnableSocialProofOnItemDetails),
	FFlagUserListUseSheet = require(script.FFlagUserListUseSheet),
	FFlagUserListCtaIntegrationEnabled = require(script.FFlagUserListCtaIntegrationEnabled),
	FFlagUserListActionsV2 = game:DefineFastFlag("UserListActionsV2", false),

	FFlagUserListHideNotJoinableJoin = game:DefineFastFlag("UserListHideNotJoinableJoin", false)
		and game:GetFastFlag("UserListActionsV2"),
	FFlagJoinabilityCTARefactor = require(script.FFlagJoinabilityCTARefactor),
	FFlagJoinabilityCTAContextCopy = require(script.FFlagJoinabilityCTAContextCopy),
	FFlagGameJoinCardSupportedActions = require(script.FFlagGameJoinCardSupportedActions),
	FFlagJoinUserCTAsIxpEnabled = require(script.FFlagJoinUserCTAsIxpEnabled),
	FStringJoinUserCTAsIxpLayer = require(script.FStringJoinUserCTAsIxpLayer),
	FFlagUseUserCtaCommonEnums = require(script.FFlagUseUserCtaCommonEnums),
	FFlagUserRowCtaAnalytics = require(script.FFlagUserRowCtaAnalytics),
	FFlagUserListCtaAnalyticsEnabled = require(script.FFlagUserListCtaAnalyticsEnabled),
	FFlagUserListSurfacePresenceWins = require(script.FFlagUserListSurfacePresenceWins),
	FFlagUserListDefaultCtaWidths = require(script.FFlagUserListDefaultCtaWidths),
	FFlagUserListSurfaceExtensions = require(script.FFlagUserListSurfaceExtensions),
	FFlagUserListClientRowProps = require(script.FFlagUserListClientRowProps),
	FFlagUserListXSmallRow = require(script.FFlagUserListXSmallRow),
	FFlagUserListFixedRowHeightConfig = require(script.FFlagUserListFixedRowHeightConfig),
	FFlagMutualConnectionsListPagination = require(script.FFlagMutualConnectionsListPagination),
	FFlagEnableSocialProofOnItemDetailsRoactGamepadNavigation = require(
		script.FFlagEnableSocialProofOnItemDetailsRoactGamepadNavigation
	),
	FFlagEnableUserListModule = require(script.FFlagEnableUserListModule),
	FFlagEnableFontStylisticAlternativesOnSocialScreens = require(
		script.FFlagEnableFontStylisticAlternativesOnSocialScreens
	),
	FFlagEnableVoiceEuConsentPrompt = require(script.FFlagEnableVoiceEuConsentPrompt),
	GetFFlagEnableVoiceChatMuteForVideoCaptures = require(script.GetFFlagEnableVoiceChatMuteForVideoCaptures),
	FFlagPeopleListContextualMenuFixFocusNavigation = require(script.FFlagPeopleListContextualMenuFixFocusNavigation),
	FStringCanAccessTrustedContactsAmpNameSpace = require(script.FStringCanAccessTrustedContactsAmpNameSpace),
	FStringCanAccessTrustedContactsAmpFeature = require(script.FStringCanAccessTrustedContactsAmpFeature),
	FStringIsUserInTcEligibleCountryAmpFeature = require(script.FStringIsUserInTcEligibleCountryAmpFeature),
	GetFFlagExpChatUseVoiceParticipantsStore = require(script.GetFFlagExpChatUseVoiceParticipantsStore),
	GetFFlagDebugShowAudioDeviceInputDebugger = require(script.GetFFlagDebugShowAudioDeviceInputDebugger),
	FFlagEditProfileBackgroundEnabled = require(script.FFlagEditProfileBackgroundEnabled),
	FFlagAppBloxConfirmationDialogBackCloses = require(script.FFlagAppBloxConfirmationDialogBackCloses),
	FFlagAppBloxConfirmationDialogConfirmVariant = require(script.FFlagAppBloxConfirmationDialogConfirmVariant),
	FFlagEditProfileImageV2ConsoleEnabled = require(script.FFlagEditProfileImageV2ConsoleEnabled),
	FFlagEditProfileImageV2Enabled = require(script.FFlagEditProfileImageV2Enabled),
	FFlagEditProfileImageRigTypeOverride = require(script.FFlagEditProfileImageRigTypeOverride),
	FFlagEditProfileImageR15UpgradePrompt = require(script.FFlagEditProfileImageR15UpgradePrompt),
	FFlagEditProfileFramesEnabled = require(script.FFlagEditProfileFramesEnabled),
	FFlagReadAppChatFetchingVariable = require(script.FFlagReadAppChatFetchingVariable),
	FFlagEnableChatIconUnibarDropdownFixEnabled = game:DefineFastFlag("EnableChatIconUnibarDropdownFixEnabled", false),
	FFlagMakeCreateOrJoinSquadAThunks = require(script.FFlagMakeCreateOrJoinSquadAThunks),
	FFlagEnablePartyVoiceChangersInLua = require(script.FFlagEnablePartyVoiceChangersInLua),
	FFlagFriendsCallingClientGate_DEV = require(script.FFlagFriendsCallingClientGate_DEV),
	FFlagFriendsCallingAlwaysShowCallButton = require(script.FFlagFriendsCallingAlwaysShowCallButton),
	FFlagJoinGameCardPassThroughUniversePlaceInfoFromFriendsCarousel = game:DefineFastFlag(
		"JoinGameCardPassThroughUniversePlaceInfoFromFriendsCarousel",
		false
	),
	FFlagEnableProfilePlatformDisabledActions = require(script.FFlagEnableProfilePlatformDisabledActions),
	FStringTimeoutLoadingLocalPlayerInBackgroundDM = require(script.FStringTimeoutLoadingLocalPlayerInBackgroundDM),
	FFlagAXEnableEditorCategoryDeepLink = require(script.FFlagAXEnableEditorCategoryDeepLink),
	FFlagAXFixEditorCategoryRenavigation = require(script.FFlagAXFixEditorCategoryRenavigation),
	FFlagAddIEMProfilePage = require(script.FFlagAddIEMProfilePage),
	FFlagEnablePartyNudgeV1_DEV = require(script.FFlagEnablePartyNudgeV1_DEV),
	FFlagFriendsSignalMigrationTelemetry = require(script.FFlagFriendsSignalMigrationTelemetry),
	FFlagSocialCarouselUseProfileStore = game:DefineFastFlag("SocialCarouselUseProfileStore_v2", false),
	FFlagAEGIS2UseGuacToShowEnabledMessage = require(script.FFlagAEGIS2UseGuacToShowEnabledMessage),
	FFlagAEGIS2UseGuacToShowFAEUpsell = require(script.FFlagAEGIS2UseGuacToShowFAEUpsell),
	FFlagSwitchProfileWidthHookToSocialCommon = require(script.FFlagSwitchProfileWidthHookToSocialCommon),
	GetFFlagHomePYMKUseProfileFrameThumbnail = require(script.GetFFlagHomePYMKUseProfileFrameThumbnail),
	FFlagEnableSquadRegroupExperimentation = require(script.FFlagEnableSquadRegroupExperimentation),
	FFlagEnableSquadRegroupExperimentationSmallScreenFix = require(
		script.FFlagEnableSquadRegroupExperimentationSmallScreenFix
	),
	FFlagForceEnableSquadRegroup = require(script.FFlagForceEnableSquadRegroup),
	FFlagEnableSquadRegroupServerCapacityCheck = require(script.FFlagEnableSquadRegroupServerCapacityCheck),
	FFlagUserTileShowBadges = require(script.FFlagUserTileShowBadges),
	FFlagUserTileTitleStackAddExtraInfo = require(script.FFlagUserTileTitleStackAddExtraInfo),
	FFlagEnableModerateChatRemoteEvent = game:GetEngineFeature("EnableChatModerationMode"),
	FFlagEnableSummarySystemMessageOnLua = enableSummarySystemMessage,
	FFlagEnableClientSummarySystemMessageOnLua = enableSummarySystemMessage
		or game:DefineFastFlag("EnableClientSummarySystemMessageOnLua", false),
	FFlagAIRephraseSettingEnabled = game:DefineFastFlag("AIRephraseSettingEnabled3", false)
		and game:GetEngineFeature("EnableExpChatRephraseMessageSettingOnLua2"),
	FFlagChatSummariesSettingEnabled = game:DefineFastFlag("ChatSummariesSettingEnabled3", false)
		and game:GetEngineFeature("EnableExpChatSummarySettingOnLua"),
	FFlagQRCodeCopyUpdates = require(script.FFlagQRCodeCopyUpdates),
	FFlagQRCodePageVisualRefresh = require(script.FFlagQRCodePageVisualRefresh),
	FFlagDeprecatePeopleListContextualMenu = require(script.FFlagDeprecatePeopleListContextualMenu),
	FFlagConsoleOpenMobileGameJoinCard = require(script.FFlagConsoleOpenMobileGameJoinCard),
	FFlagConsoleOpenGameJoinCard = require(script.FFlagConsoleOpenGameJoinCard),
	FFlagSocialCarouselUseConsolePolicyForCta = require(script.FFlagSocialCarouselUseConsolePolicyForCta),
	FFlagGameJoinCardSourceAttribution = game:DefineFastFlag("GameJoinCardSourceAttribution", false),
	FFlagEnableFriendsWidgetDeepLink = game:DefineFastFlag("EnableFriendsWidgetDeepLink", false),
	FFlagGameJoinCardOptionalActions = require(script.FFlagGameJoinCardOptionalActions),
	FFlagGameJoinCardContent = require(script.FFlagGameJoinCardContent),
	FFlagSocialPlayIarcRatingLogo = game:DefineFastFlag("SocialPlayIarcRatingLogo", false),
	FFlagBlockEDPClickthrough = game:DefineFastFlag("BlockEDPClickthrough", false),
	FFlagMobileGameJoinCardGamepadSupport = require(script.FFlagMobileGameJoinCardGamepadSupport),
	FFlagMobileGameJoinCardVideo = require(script.FFlagMobileGameJoinCardVideo),
	FFlagDesktopGameJoinCardGamepadSupport = require(script.FFlagDesktopGameJoinCardGamepadSupport),
	FFlagConnectionManagementChips = require(script.FFlagConnectionManagementChips),
	FFlagConnectionChannelsTileSize = require(script.FFlagConnectionChannelsTileSize),
	FFlagTCPolicyCheckRedirect = require(script.FFlagTCPolicyCheckRedirect),
	FFlagEnableUserRecentActivityEntryPoint = require(script.FFlagEnableUserRecentActivityEntryPoint),
	FFlagEnableRecentActivityInspectAndBuy = require(script.FFlagEnableRecentActivityInspectAndBuy),
	FFlagEnableRecentActivitySingleItemDetails = require(script.FFlagEnableRecentActivitySingleItemDetails),
	FFlagFriendsActivityFeedFetchItemNames = require(script.FFlagFriendsActivityFeedFetchItemNames),

	GetFFlagEnableChatNewMessage = require(script.GetFFlagEnableChatNewMessage),
	GetFStringPCGDKFilteredNotificationTypes = require(script.GetFStringPCGDKFilteredNotificationTypes),
	GetFStringNotificationsStreamNotificationUXLayer = require(script.GetFStringNotificationsStreamNotificationUXLayer),
	getFStringDesktopToastNotificationLayer = require(script.getFStringDesktopToastNotificationLayer),
	GetFStringUniversalAppGameInviteMenuLayer = require(script.GetFStringUniversalAppGameInviteMenuLayer),
	GetNotificationsExperienceDetailsVariant = require(script.GetNotificationsExperienceDetailsVariant),
	GetFFlagEnableGateNotificationPreferencesTab = require(script.GetFFlagEnableGateNotificationPreferencesTab),
	GetFFlagEnableGameInviteModalVRSupport = require(script.GetFFlagEnableGameInviteModalVRSupport),
	FFlagFixPromptGameInviteUIMissingDisplayName = require(script.FFlagFixPromptGameInviteUIMissingDisplayName),
	FFlagGameInviteModalUnlockMouse = game:DefineFastFlag("GameInviteModalUnlockMouse", false),
	GetFFlagEnableFriendsListSearchNormalizationErrorFix = require(
		script.GetFFlagEnableFriendsListSearchNormalizationErrorFix
	),
	GetFFlagEnablePushNotificationsUpsellModal = require(script.GetFFlagEnablePushNotificationsUpsellModal),
	GetFFlagLuaAppPushUpsellDeprecateOldEvents = require(script.GetFFlagLuaAppPushUpsellDeprecateOldEvents),
	FFlagSduiRequestPushNotificationPermissionActionHandler = game:DefineFastFlag(
		"SduiRequestPushNotificationPermissionActionHandler",
		false
	),
	FFlagNotificationsUpsellUseRequestPushPermissionHelper = game:DefineFastFlag(
		"NotificationsUpsellUseRequestPushPermissionHelper",
		false
	),
	FFlagPushPermissionRequestOpensAndroidSettings = game:DefineFastFlag(
		"PushPermissionRequestOpensAndroidSettings",
		false
	),
	GetFFlagNotificationsComplianceShouldRestrictStream = require(
		script.GetFFlagNotificationsComplianceShouldRestrictStream
	),
	GetFStringPushUpsellVariantName = require(script.GetFStringPushUpsellVariantName),
	GetFStringPushUpsellOnFirstTimeVariantName = require(script.GetFStringPushUpsellOnFirstTimeVariantName),
	GetFStringPushUpsellChatVariantName = require(script.GetFStringPushUpsellChatVariantName),
	GetFFlagLuaAppPushSystemUpsellDevOverride = require(script.GetFFlagLuaAppPushSystemUpsellDevOverride),
	GetFFlagLuaAppEnablePushUpsellOnFirstTime = require(script.GetFFlagLuaAppEnablePushUpsellOnFirstTime),
	GetFFlagNotificationsForceEnableEDPDiscoverability = require(
		script.GetFFlagNotificationsForceEnableEDPDiscoverability
	),
	GetFFlagEnableGameInviteRewardsBanner = require(script.GetFFlagEnableGameInviteRewardsBanner),
	GetFStringReferralRewardsTermsURL = require(script.GetFStringReferralRewardsTermsURL),
	GetFFlagEnablePushNotificationsUpsellModalChat = require(script.GetFFlagEnablePushNotificationsUpsellModalChat),
	GetFFlagDisablePVUpsellDataConsent = require(script.GetFFlagDisablePVUpsellDataConsent),
	FFlagVoiceRewarmTelemetry = require(script.FFlagVoiceRewarmTelemetry),
	FIntFriendsChatModeratedMaskMinLength = game:DefineFastInt("FriendsChatModeratedMaskMinLength", 3),
	FIntFriendsChatModeratedMaskMaxLength = game:DefineFastInt("FriendsChatModeratedMaskMaxLength", 8),
	FFlagEnableAppChatSnoozeMenuFocus = require(script.FFlagEnableAppChatSnoozeMenuFocus),
	FFlagAppChatFixRootChatBackNavigation = require(script.FFlagAppChatFixRootChatBackNavigation),
	FFlagAppChatDiscloseUpdateSecondVersion = fFlagAppChatDiscloseUpdateSecondVersion,
	FFlagStreamNotificationBellEntryPoint = require(script.FFlagStreamNotificationBellEntryPoint),
	FFlagStreamNotificationsStandardizeClickEvents = require(script.FFlagStreamNotificationsStandardizeClickEvents),
	FFlagStreamNotificationUXDropdown = require(script.FFlagStreamNotificationUXDropdown),
	FFlagStreamNotificationUXSettingsHeader = require(script.FFlagStreamNotificationUXSettingsHeader),
	FFlagStreamNotificationDropdownSingleOwner = require(script.FFlagStreamNotificationDropdownSingleOwner),
	FFlagStreamNotificationDropdownFocusedOwner = require(script.FFlagStreamNotificationDropdownFocusedOwner),
	FFlagStreamNotificationImpressionLogging = require(script.FFlagStreamNotificationImpressionLogging),
	FFlagPauseScrollAwayForNotificationsDropdown = require(script.FFlagPauseScrollAwayForNotificationsDropdown),

	GetFFlagLuafiedReportEntryPoints = require(script.GetFFlagLuafiedReportEntryPoints),
	GetFFlagLuafiedReportFullFlow = require(script.GetFFlagLuafiedReportFullFlow),
	GetFFlagLuafiedReportThumbnail = require(script.GetFFlagLuafiedReportThumbnail),
	GetFFlagLuafiedReportErrorStates = require(script.GetFFlagLuafiedReportErrorStates),
	GetFIntMaquettesAppPanelDistanceMultiplierPercentage = require(
		script.GetFIntMaquettesAppPanelDistanceMultiplierPercentage
	),
	GetFFlagFriendsMenuDummyLoadingFriendsFix = require(script.GetFFlagFriendsMenuDummyLoadingFriendsFix),
	FFlagEnableUIManagerPackgify = require(script.FFlagEnableUIManagerPackgify),
	GetFFlagEnableVolumeSliderQOLFix = require(script.GetFFlagEnableVolumeSliderQOLFix),
	FFlagEnableSettingsHubUIDelegateRollout = require(script.FFlagEnableSettingsHubUIDelegateRollout),
	FFlagEnableInExperienceUIPCVRFix = game:DefineFastFlag("EnableInExperienceUIPCVRFix_dev", false),
	FFlagSpatialUIRobloxGuiPanelTransparent = game:DefineFastFlag("SpatialUIRobloxGuiPanelTransparent", false),
	GetFFlagEnableVREnvironmentSetting = require(script.GetFFlagEnableVREnvironmentSetting),
	GetFStringDefaultVREnvironmentSetting = require(script.GetFStringDefaultVREnvironmentSetting),
	GetFIntVREnvironmentSettingLightClockTime = require(script.GetFIntVREnvironmentSettingLightClockTime),
	GetFIntVREnvironmentSettingDarkClockTime = require(script.GetFIntVREnvironmentSettingDarkClockTime),
	GetFFlagEnableSkyStyle = require(script.GetFFlagEnableSkyStyle),
	GetFStringDefaultSkyStyle = require(script.GetFStringDefaultSkyStyle),
	GetFIntSkyStyleDayClockTime = require(script.GetFIntSkyStyleDayClockTime),

	GetFFlagLuaAppCustomizableEntryPoint = require(script.GetFFlagLuaAppCustomizableEntryPoint),

	GetFIntIntervalPerformanceTrackerEventStream = require(script.GetFIntIntervalPerformanceTrackerEventStream),
	GetFFlagEnableNavigationPerformanceIntervals = require(script.GetFFlagEnableNavigationPerformanceIntervals),
	FFlagLuaAppScrollTelemetryIntegration = game:DefineFastFlag("LuaAppScrollTelemetryIntegration", false),
	FFlagAXScrollTelemetryIntegration2 = game:DefineFastFlag("AXScrollTelemetryIntegration2", false),
	FFlagLuaAppSkipStartupRouteHop = game:DefineFastFlag("LuaAppSkipStartupRouteHop", false),

	GetFFlagEnableTenftUiDetailsMoreDropupMenu = require(script.GetFFlagEnableTenftUiDetailsMoreDropupMenu),
	GetFFlagEnableAbuseReport10ft = require(script.GetFFlagEnableAbuseReport10ft),
	GetFFlagUseExternalBrowserForAgeGuidelines10ft = require(script.GetFFlagUseExternalBrowserForAgeGuidelines10ft),
	GetFFlagLuaAppRefactorSelectRoute = require(script.GetFFlagLuaAppRefactorSelectRoute),
	FFlagDebugForceConsoleSafeInsets = game:DefineFastFlag("DebugForceConsoleSafeInsets", false),
	FFlagAddGamepadBumperNavigation = game:DefineFastFlag("AddGamepadBumperNavigation3", false),
	FFlagAppChatOnConsoles = game:DefineFastFlag("AppChatOnConsoles", false),
	FFlagSearchAllRegistryEntriesForAutoFocus = game:DefineFastFlag("SearchAllRegistryEntriesForAutoFocus", false),
	FFlagFixStaleGlobalFocus = game:DefineFastFlag("FixStaleGlobalFocus", false),

	getFStringSocialUserSearchResultsPageLayer = require(script.getFStringSocialUserSearchResultsPageLayer),
	getFStringSocialAddFriendsPageLayer = require(script.getFStringSocialAddFriendsPageLayer),
	getFStringSocialFriendsLandingLayer = require(script.getFStringSocialFriendsLandingLayer),
	getFStringSocialFriendsLayer = require(script.getFStringSocialFriendsLayer),
	getFStringSocialProfileLayer = require(script.getFStringSocialProfileLayer),
	getFStringSocialConnectTabLayer = require(script.getFStringSocialConnectTabLayer),
	GetFStringLargerRobuxUpsellIxpLayer = require(script.GetFStringLargerRobuxUpsellIxpLayer),
	GetFStringAndroidPhoneVerificationLayer = require(script.GetFStringAndroidPhoneVerificationLayer),
	GetFStringIOSPhoneVerificationLayer = require(script.GetFStringIOSPhoneVerificationLayer),
	FStringCapturesTabIXPLayer = require(script.FStringCapturesTabIXPLayer),
	FStringReportMenuIXPLayer = require(script.FStringReportMenuIXPLayer),
	FStringSelectInSceneIXPField = require(script.FStringSelectInSceneIXPField),
	FStringReportingIXPLayer = require(script.FStringReportingIXPLayer),
	GetFStringLuaAppExperienceMenuLayer = require(script.GetFStringLuaAppExperienceMenuLayer),

	FStringRMLayer = require(script.FStringRMLayer),
	FStringRMDefinition = require(script.FStringRMDefinition),
	FFlagEnableRMOnMorePageGUAC = require(script.FFlagEnableRMOnMorePageGUAC),
	FFlagEnableRMOnMorePageForAll = require(script.FFlagEnableRMOnMorePageForAll),

	FFlagEnableBlackbird = require(script.FFlagEnableBlackbird),
	FFlagEnableBlackbirdOnMorePage = require(script.FFlagEnableBlackbirdOnMorePage),
	FFlagEnableBlackbirdOnFlyoutMenu = require(script.FFlagEnableBlackbirdOnFlyoutMenu),
	FFlagEnableFlyoutMenuRobuxCardRefactor = game:DefineFastFlag("EnableFlyoutMenuRobuxCardRefactor", false),
	FFlagEnableSharedFlyoutRobuxPill = game:DefineFastFlag("EnableSharedFlyoutRobuxPill", false),
	FFlagEnableBlackbirdCheck = require(script.FFlagEnableBlackbirdCheck),
	FFlagEnableTradesEntryForNonPremium = require(script.FFlagEnableTradesEntryForNonPremium),
	FFlagEnableBlackbirdPageCloseCallback = require(script.FFlagEnableBlackbirdPageCloseCallback),
	FFlagHidePremiumIconography = require(script.FFlagHidePremiumIconography),
	GetFFlagFixUserInfoWidgetPlusBadge = require(script.GetFFlagFixUserInfoWidgetPlusBadge),
	FFlagBlackbirdRequiresIAP = require(script.FFlagBlackbirdRequiresIAP),
	FFlagBlackbirdUpdateStringFlyoutMenu = require(script.FFlagBlackbirdUpdateStringFlyoutMenu),
	GetFStringBlackbirdUrl = require(script.GetFStringBlackbirdUrl),

	GetFFlagReportAnythingEnableAdReport = require(script.GetFFlagReportAnythingEnableAdReport),
	GetFFlagGetHumanoidDescription = require(script.GetFFlagGetHumanoidDescription),
	GetFFlagRAEnableCircleRegion = require(script.GetFFlagRAEnableCircleRegion),
	FFlagEnableModularizedUserAgreementsList = require(script.FFlagEnableModularizedUserAgreementsList),
	GetFFlagEnableAbuseReportMutedError = require(script.GetFFlagEnableAbuseReportMutedError),
	GetFFlagEnableChatLineReporting = require(script.GetFFlagEnableChatLineReporting),
	GetFFlagAddMorePhoneUpsellEvents = require(script.GetFFlagAddMorePhoneUpsellEvents),
	GetFFlagIntegratePhoneUpsellJoinVoice = require(script.GetFFlagIntegratePhoneUpsellJoinVoice),
	GetFFlagInExperiencePhoneUpsellNewCopy = require(script.GetFFlagInExperiencePhoneUpsellNewCopy),
	FFlagPhoneUpsellLegalLinkPolicy = game:DefineFastFlag("PhoneUpsellLegalLinkPolicy", false),
	FFlagHomePhoneVerificationUpsellNewCopy = require(script.FFlagHomePhoneVerificationUpsellNewCopy),
	FFlagLogoutPhoneVerificationUpsellCopy = require(script.FFlagLogoutPhoneVerificationUpsellCopy),
	FFlagScrollVerificationUpsellModalContent = require(script.FFlagScrollVerificationUpsellModalContent),
	FFlagInExperienceAddPhoneViewNewCopy = require(script.FFlagInExperienceAddPhoneViewNewCopy),
	FFlagEnableUserAccessServiceIntegration = require(script.FFlagEnableUserAccessServiceIntegration),
	GetFFlagReportAnythingAnnotationIXP = require(script.GetFFlagReportAnythingAnnotationIXP),
	GetFStringReportAnythingAnnotationIXPLayerName = require(script.GetFStringReportAnythingAnnotationIXPLayerName),
	GetFFlagEnableSecurityAlertDeeplink = require(script.GetFFlagEnableSecurityAlertDeeplink),
	FFlagRenameParentEmailForVerificationUpsell = require(script.FFlagRenameParentEmailForVerificationUpsell),
	FFlagEnableAbuseReportRevampFlow = require(script.FFlagEnableAbuseReportRevampFlow),
	GetFFlagGameJoinTimeoutChatAttemptEnabled = require(script.GetFFlagGameJoinTimeoutChatAttemptEnabled),
	GetFFlagGetHumanoidDescriptionUpdatesV2E = require(script.GetFFlagGetHumanoidDescriptionUpdatesV2E),
	GetFFlagEnableSecurityAlertToastCallback = require(script.GetFFlagEnableSecurityAlertToastCallback),
	GetFFlagGenerateLinkWithChannel = require(script.GetFFlagGenerateLinkWithChannel),
	FFlagEnableNapIxpLayerExposure = require(script.FFlagEnableNapIxpLayerExposure),
	FFlagKidsNotApprovedPageTreatment = require(script.FFlagKidsNotApprovedPageTreatment),
	FFlagNotApprovedPageIXPExposure = require(script.FFlagNotApprovedPageIXPExposure),
	FFlagNapAppealsProcessLink = game:DefineFastFlag("NapAppealsProcessLink", false),
	FFlagCheckUserModerationAfterLogin = require(script.FFlagCheckUserModerationAfterLogin),
	GetFFlagEnableToastIconSupport = require(script.GetFFlagEnableToastIconSupport),
	GetFFlagFilterSecurityAlertsVRToastEnabled = require(script.GetFFlagFilterSecurityAlertsVRToastEnabled),
	FFlagFriendshipNotifsUseSendrExperiment = require(script.FFlagFriendshipNotifsUseSendrExperiment),
	FFlagEnableInlineSurveyOnUserReport = require(script.FFlagEnableInlineSurveyOnUserReport),
	FFlagInlineSurveyEnhancements = require(script.FFlagInlineSurveyEnhancements),
	FFlagInlineSurveyPartialResponse = require(script.FFlagInlineSurveyPartialResponse),
	FFlagInlineSurveyBranching = require(script.FFlagInlineSurveyBranching),
	FFlagInlineSurveyChoiceTextEntry = require(script.FFlagInlineSurveyChoiceTextEntry),
	FFlagEnableGlobalChatAbuseReporting = require(script.FFlagEnableGlobalChatAbuseReporting),
	FFlagAbuseReportAttributedRBXSystemMessages = game:DefineFastFlag("AbuseReportAttributedRBXSystemMessages", false),
	FFlagGenericAbuseReportingGranularExports = require(script.FFlagGenericAbuseReportingGranularExports),
	FFlagAddThumbnailSelectorReport = require(script.FFlagAddThumbnailSelectorReport),
	FFlagDropUnroutableMultiReportOptions = game:DefineFastFlag("DropUnroutableMultiReportOptions", false),
	GetFFlagMoveAmpUpsellOffNavigateDown = require(script.GetFFlagMoveAmpUpsellOffNavigateDown),
	GetFFlagInExperienceContainerScreenSizeReducer = require(script.GetFFlagInExperienceContainerScreenSizeReducer),
	GetFFlagInExperienceContainerAppLinking = require(script.GetFFlagInExperienceContainerAppLinking),
	GetFFlagInExperienceContainerRespectUserTheme = require(script.GetFFlagInExperienceContainerRespectUserTheme),
	FFlagHighlightModePreciseSelectionEnabled = game:GetEngineFeature("ExperienceStateCaptureSelectionMode")
		and game:DefineFastFlag("HighlightModePreciseSelectionEnabled3", false),
	FStringHighlightModePreciseSelectionIXPField = game:DefineFastString(
		"HighlightModePreciseSelectionIXPField",
		"HighlightModePreciseSelectionVariant"
	),
	FStringHighlightModePreciseSelectionForceVariant = game:DefineFastString(
		"HighlightModePreciseSelectionForceVariant",
		""
	),
	GetFFlagPasswordErrorLength = require(script.GetFFlagPasswordErrorLength),
	FFlagMigrateAllOsaMessagingToCentralService = require(script.FFlagMigrateAllOsaMessagingToCentralService),
	FFlagPrefillPreciseSelectionChoices = require(script.FFlagPrefillPreciseSelectionChoices),
	FFlagSupportSubmissionOnAllReportNodes = require(script.FFlagSupportSubmissionOnAllReportNodes),
	FFlagUpdateTranslateInReportRevamp = require(script.FFlagUpdateTranslateInReportRevamp),
	FFlagAppChatReactiveFeatureRestrictions = game:DefineFastFlag("AppChatReactiveFeatureRestrictions", false),
	FFlagProactiveVoiceRestrictionsUFR = require(script.FFlagProactiveVoiceRestrictionsUFR),
	FFlagReactiveVoiceRestrictionsUFR = require(script.FFlagReactiveVoiceRestrictionsUFR),
	FFlagAddTakeItDownReportLinkToSurfaces = require(script.FFlagAddTakeItDownReportLinkToSurfaces),
	GetFFlagEnableSupportCenter = require(script.GetFFlagEnableSupportCenter),
	GetFFlagAccountSettingsEntryPointsXRLeaveConfirmation = require(
		script.GetFFlagAccountSettingsEntryPointsXRLeaveConfirmation
	),
	FFlagEnableAccountUnlockDeepLink = require(script.FFlagEnableAccountUnlockDeepLink),
	FFlagAccountLockReceiverClosesModal = require(script.FFlagAccountLockReceiverClosesModal),
	FFlagShowAccountUnlockMismatchDialog = require(script.FFlagShowAccountUnlockMismatchDialog),
	FFlagShowSavedCredentialsPromptOnCrossDeviceLoginClose = require(
		script.FFlagShowSavedCredentialsPromptOnCrossDeviceLoginClose
	),
	FFlagEnablePersonaLivenessQR = require(script.FFlagEnablePersonaLivenessQR),
	FFlagSurvBloxEventTypeEnabled = require(script.FFlagSurvBloxEventTypeEnabled),
	FFlagAccountUnlockAllowMissingUserId = require(script.FFlagAccountUnlockAllowMissingUserId),
	GetFFlagEnhancedPersonaLivenessEvents = require(script.GetFFlagEnhancedPersonaLivenessEvents),
	FFlagAbuseReportInExpPlayerListV3 = require(script.FFlagAbuseReportInExpPlayerListV3),
	FFlagAbuseReportSubmissionTargetV4 = require(script.FFlagAbuseReportSubmissionTargetV4),
	FFlagAbuseReportVoiceMute = require(script.FFlagAbuseReportVoiceMute),
	FFlagEnableChatReportingTextChannelTag = require(script.FFlagEnableChatReportingTextChannelTag),
	FFlagNAPUseRootLabelTranslationKey = require(script.FFlagNAPUseRootLabelTranslationKey),

	FFlagLuaAppEdpShowBuildTag = game:DefineFastFlag("LuaAppEdpShowBuildTag", false),
	FFlagSduiFeedDebugNameWithImpressionsTag = game:DefineFastFlag("SduiFeedDebugNameWithImpressionsTag", false),
	FFlagSduiPreferredTextSizeLineBudgets = game:DefineFastFlag("SduiPreferredTextSizeLineBudgets", false),
	FFlagSduiCollectionGridRevealRows = require(script.FFlagSduiCollectionGridRevealRows),
	FFlagLuaAppCollectionGridRemeasureOnMove = game:DefineFastFlag("LuaAppCollectionGridRemeasureOnMove", false),
	FFlagSduiMuralSection = require(script.FFlagSduiMuralSection),
	FFlagSduiCapabilityBindings = game:DefineFastFlag("SduiCapabilityBindings2", false),
	FFlagSduiEventRsvpFacePile = game:DefineFastFlag("SduiEventRsvpFacePile", false),
	FFlagSduiLeaderboardCapability = game:DefineFastFlag("SduiLeaderboardCapability", false),
	FFlagSduiContentRatingLabelIarcSupport = game:DefineFastFlag("SduiContentRatingLabelIarcSupport", false),
	FFlagSduiScalePlayButtonAndImageSizes = game:DefineFastFlag("SduiScalePlayButtonAndImageSizes", false),
	FFlagSduiLinkActionSharedWebLink = game:DefineFastFlag("SduiLinkActionSharedWebLink", false),
	FFlagSduiOverflowMenuHideWhenEmpty = game:DefineFastFlag("SduiOverflowMenuHideWhenEmpty", false),
	FFlagSduiTextEmptyFallback = game:DefineFastFlag("SduiTextEmptyFallback", false),
	FFlagSduiImageShare = game:DefineFastFlag("SduiImageShare4", false),
	FFlagSduiImageShareLinkFallback = game:DefineFastFlag("SduiImageShareLinkFallback", false),
	FFlagSduiImageShareFunnelTelemetry = game:DefineFastFlag("SduiImageShareFunnelTelemetry", false),
	FFlagSduiAlwaysCacheWithIdentifier = require(script.FFlagSduiAlwaysCacheWithIdentifier),
	FFlagDataHydrationAccountReset = FFlagDataHydrationAccountReset,
	FFlagBuildExperienceChatOpenId = game:DefineFastFlag("BuildExperienceChatOpenId", false),
	FFlagDataHydrationStaleTime = game:DefineFastFlag("DataHydrationStaleTime", false),
	FFlagHomePageRefetchOnDataHydrationAccountReset = fFlagHomePageRefetchOnDataHydrationAccountReset,
	FFlagSduiHomeStartupSnapshot = game:DefineFastFlag("SduiHomeStartupSnapshot", false),
	FFlagSduiHydrationDataCamelCasePropertyKeys = game:DefineFastFlag("SduiHydrationDataCamelCasePropertyKeys", false),
	FFlagSduiBuyRobuxHydration = game:DefineFastFlag("SduiBuyRobuxHydration", false),
	FFlagSduiSearchClientTemplateCache = fFlagSduiSearchClientTemplateCache,
	FFlagEnableHomePageSduiPrefetch = homePageSduiPrefetch,
	FFlagHomePageSduiPrefetchExtendedClientCapabilities = homePageSduiPrefetchExtendedClientCapabilities,
	FFlagSduiEdpClientTemplateCache = fFlagSduiEdpClientTemplateCache,
	FFlagGroupAnnouncementsSdui = game:DefineFastFlag("GroupAnnouncementsSdui", false),
	FFlagGroupForumsDiscoverySdui = game:DefineFastFlag("GroupForumsDiscoverySdui", false),

	FFlagGroupForumPostTemplate = game:DefineFastFlag("GroupForumPostTemplate", false),
	FFlagGroupPeekEngagementTelemetry = game:DefineFastFlag("GroupPeekEngagementTelemetry", false),
	FFlagGroupSduiPublishContainerWidth = game:DefineFastFlag("GroupSduiPublishContainerWidth", false),
	FFlagSduiGroupTelemetryHandlers = fFlagSduiGroupTelemetryHandlers,
	FFlagSduiFeatureEntryPointTakesAbsoluteSizeHandler = game:DefineFastFlag(
		"SduiFeatureEntryPointTakesAbsoluteSizeHandler",
		false
	),
	FFlagLuaAppAddHomeExtraTopPadding = game:DefineFastFlag("LuaAppAddHomeExtraTopPadding", false),
	FFlagSduiPageEntryUseSharedHooks = fFlagSduiPageEntryUseSharedHooks,
	FFlagLuaAppSduiHomeFriendCarousel = game:DefineFastFlag("LuaAppSduiHomeFriendCarousel", false),
	FFlagSduiPropParsersShouldHandleTokens = game:DefineFastFlag("SduiPropParsersShouldHandleTokens", false),
	FFlagSduiUnwrapStructPropEnvelope = game:DefineFastFlag("SduiUnwrapStructPropEnvelope", false),
	FFlagSduiMarketplaceCatalogCategorySupport = game:DefineFastFlag("SduiMarketplaceCatalogCategorySupport2", false),

	FFlagSduiSkipEmptyCatalogCategoryHydration = game:DefineFastFlag("SduiSkipEmptyCatalogCategoryHydration", false),

	FFlagSduiMarketplaceCatalogSortSupport = game:DefineFastFlag("SduiMarketplaceCatalogSortSupport6", false),
	FFlagSduiArrayMapEmptyWhileHydrationNotReady = game:DefineFastFlag(
		"SduiArrayMapEmptyWhileHydrationNotReady",
		false
	),
	FFlagSduiCatalogItemGrid = game:DefineFastFlag("SduiCatalogItemGrid", false),
	FFlagSduiItemMediaHeader = game:DefineFastFlag("SduiItemMediaHeader", false),
	FFlagSduiCatalogItemCard = game:DefineFastFlag("SduiCatalogItemCard", false),
	FFlagSduiCardBackgroundClickable = game:DefineFastFlag("SduiCardBackgroundClickable", false),
	FFlagAXFavoritesManagerSdui = game:DefineFastFlag("AXFavoritesManagerSdui", false),
	FFlagSduiMarketplaceCatalogActions = game:DefineFastFlag("SduiMarketplaceCatalogActions4", false),
	FFlagSduiAddMarketplaceEntityDataHydration = game:DefineFastFlag("SduiAddMarketplaceEntityDataHydration", false),
	FFlagSduiAddCollectibleItemDataHydration = game:DefineFastFlag("SduiAddCollectibleItemDataHydration", false),

	FFlagSduiLeaderboardComponent = game:DefineFastFlag("SduiLeaderboardComponent", false),

	FFlagLuaAppExperienceLeaderboardSeeAllEnabled = game:DefineFastFlag(
		"LuaAppExperienceLeaderboardSeeAllEnabled2",
		false
	),
	FFlagMarketplaceCatalogSortTrackLastReceived = game:DefineFastFlag(
		"MarketplaceCatalogSortTrackLastReceived",
		false
	),

	FFlagAXSduiSeeAllResponsiveColumns = game:DefineFastFlag("AXSduiSeeAllResponsiveColumns", false),
	FFlagMarketplaceCatalogCategoryTrackLastReceived = game:DefineFastFlag(
		"MarketplaceCatalogCategoryTrackLastReceived",
		false
	),
	FFlagSduiPlayWithReward = game:DefineFastFlag("SduiPlayWithReward", false),
	FFlagSduiPlayWithRewardRefactor = game:DefineFastFlag("SduiPlayWithRewardRefactor2", false),
	FStringLuaAppPlayWithRewardBetaIxpVariantKey = game:DefineFastString(
		"LuaAppPlayWithRewardBetaIxpVariantKey",
		"Variant"
	),
	FStringLuaAppPlayWithRewardBetaIxpTreatmentValue = game:DefineFastString(
		"LuaAppPlayWithRewardBetaIxpTreatmentValue",
		"Treatment"
	),
	FIntPlayWithRewardFallbackBannerProductImageAssetId = game:DefineFastInt(
		"PlayWithRewardFallbackBannerProductImageAssetId",
		0
	),

	FFlagSduiActionSequence = game:DefineFastFlag("SduiActionSequence", false),

	FFlagConnectionParentalApprovalLeaveOnly = fFlagConnectionParentalApprovalLeaveOnly,
	FFlagConnectionUpsellAnalytics = fFlagConnectionUpsellAnalytics,
	FFlagLuaAppAddIgrsImages = game:DefineFastFlag("LuaAppAddIgrsImages", false),
	FFlagLuaAppLogOmniRecommendationsMetadata = game:DefineFastFlag("LuaAppLogOmniRecommendationsMetadata2", false),
	FFlagLuaAppUseEffectInSignalPreprocessing = game:DefineFastFlag("LuaAppUseEffectInSignalPreprocessing", false),
	FFlagSduiErrorPaths = game:DefineFastFlag("SduiErrorPaths", false),
	FFlagSduiSignalStateNoStaleRead = game:DefineFastFlag("SduiSignalStateNoStaleRead", false),
	FFlagSduiExperimentalComponent = game:DefineFastFlag("SduiExperimentalComponent", false),
	FFlagSduiSandboxContentInputData = game:DefineFastFlag("SduiSandboxContentInputData", false),
	FFlagLuaAppSortHeaderAnchorTag = game:DefineFastFlag("LuaAppSortHeaderAnchorTag", false),
	FFlagLuaAppRfyRevealRows = game:DefineFastFlag("LuaAppRfyRevealRows2", false),
	FFlagLuaAppBadgesSeeAllEnabled = game:DefineFastFlag("LuaAppBadgesSeeAllEnabled4", false),
	FFlagLuaAppBadgesSeeAllLogExposure = game:DefineFastFlag("LuaAppBadgesSeeAllLogExposure", false),
	FStringLuaAppBadgesSeeAllIxpLayer = game:DefineFastString(
		"LuaAppBadgesSeeAllIxpLayer",
		"PlayerApp.Badges.Exposure"
	),
	FFlagLuaAppBadgeDetailsEnabled = game:DefineFastFlag("LuaAppBadgeDetailsEnabled6", false),
	FFlagLuaAppBadgeDetailsLogExposure = game:DefineFastFlag("LuaAppBadgeDetailsLogExposure", false),
	FStringLuaAppBadgeDetailsIxpLayer = game:DefineFastString(
		"LuaAppBadgeDetailsIxpLayer",
		"PlayerApp.BadgeDetails.Exposure"
	),
	FFlagLuaAppEdpPrefetch = game:DefineFastFlag("LuaAppEdpPrefetch", false),
	FFlagFixSduiEdpTtiColdStart = fFlagFixSduiEdpTtiColdStart,
	FFlagEDPTTIParityDefinitions = fFlagEDPTTIParityDefinitions,
	FFlagLuaAppFixNotificationBadgeCountsSync = game:DefineFastFlag("LuaAppFixNotificationBadgeCountsSync", false),
	FFlagLuaAppFriendRequestBadgeUseFriendsRequestsStore = game:DefineFastFlag(
		"LuaAppFriendRequestBadgeUseFriendsRequestsStore",
		false
	),
	FFlagLuaAppSduiEdpLogExposure = game:DefineFastFlag("LuaAppSduiEdpLogExposure", false),
	FFlagLuaAppSduiEdpLogExposureLayoutEffect = game:DefineFastFlag("LuaAppSduiEdpLogExposureLayoutEffect", false),
	FFlagLuaAppSduiEdpFallbackAttributionFromCache = game:DefineFastFlag(
		"LuaAppSduiEdpFallbackAttributionFromCache2",
		false
	),
	FStringLuaAppSduiEdpIxpLayer = game:DefineFastString(
		"LuaAppSduiEdpIxpLayer",
		"PlayerApp.ExperienceDetails.Exposure"
	),
	FFlagLuaAppSduiEventDetailsEnabled = game:DefineFastFlag("LuaAppSduiEventDetailsEnabled", false),
	FFlagSduiActionsInheritPageSource = game:DefineFastFlag("SduiActionsInheritPageSource", false),
	FFlagLuaAppSduiLandingPageEnabled = game:DefineFastFlag("LuaAppSduiLandingPageEnabled", false),
	FFlagLuaAppSduiFullTakeoverEnabled = game:DefineFastFlag("LuaAppSduiFullTakeoverEnabled", false),
	FFlagLuaAppSduiFullTakeoverSnackbarOnTop = game:DefineFastFlag("LuaAppSduiFullTakeoverSnackbarOnTop", false),
	FFlagSduiPageEntrySnackbarStyleLink = game:DefineFastFlag("SduiPageEntrySnackbarStyleLink", false),
	FFlagLuaEnableGenreLandingDeeplink = game:DefineFastFlag("LuaEnableGenreLandingDeeplink", false),
	FFlagLuaAppSduiEventDetailsLogExposure = game:DefineFastFlag("LuaAppSduiEventDetailsLogExposure", false),
	FFlagLuaAppSduiEventDetailsCenterSheet = game:DefineFastFlag("LuaAppSduiEventDetailsCenterSheet2", false),
	FFlagLuaAppSduiEventDetailsActionBarInFeed = game:DefineFastFlag("LuaAppSduiEventDetailsActionBarInFeed", false),
	FFlagLuaAppSduiEventDetailsSheetFocusNavigation = game:DefineFastFlag(
		"LuaAppSduiEventDetailsSheetFocusNavigation",
		false
	),
	FStringLuaAppSduiEventDetailsIxpLayer = game:DefineFastString(
		"LuaAppSduiEventDetailsIxpLayer",
		"PlayerApp.EventDetails.Exposure"
	),
	FFlagLuaAppLogChartsAppPageExposure = game:DefineFastFlag("LuaAppLogChartsAppPageExposure", false),
	FFlagLuaAppLogSearchTopPageExposure = game:DefineFastFlag("LuaAppLogSearchTopPageExposure", false),
	FStringLuaAppSearchTopPageIxpLayer = game:DefineFastString(
		"LuaAppSearchTopPageIxpLayer",
		"PlayerApp.SearchResultsPage.PowerSearch"
	),
	FFlagSduiSearchResultsPageEnabled = fFlagSduiSearchResultsPageEnabled,
	FFlagSduiReleaseSearchResultsPageState = FFlagSduiReleaseSearchResultsPageState,
	FFlagSduiUserSearchTile = FFlagUserSearchPresenceStoreMigration,
	FFlagSduiAiOverviewEnabled = game:DefineFastFlag("SduiAiOverviewEnabled", false),
	FFlagLuaAppRespectClipAncestorImpressions = game:DefineFastFlag("LuaAppRespectClipAncestorImpressions", false),
	FFlagSduiVerticalListWithImpressionsEnabled = game:DefineFastFlag("SduiVerticalListWithImpressionsEnabled", false),
	FFlagSduiViewContainerRefEnabled = game:DefineFastFlag("SduiViewContainerRefEnabled", false),
	FFlagSduiViewStateLayerAffordance = game:DefineFastFlag("SduiViewStateLayerAffordance", false),
	FFlagSduiCarouselUseNestedImpressionsFeedContext = game:DefineFastFlag(
		"SduiCarouselUseNestedImpressionsFeedContext",
		false
	),
	FIntLuaAppUpdateImpressionsViewportBoundsPositionThreshold = game:DefineFastInt(
		"LuaAppUpdateImpressionsViewportBoundsPositionThreshold",
		50
	),
	FIntLuaAppViewportBoundsScreenSizeThreshold = game:DefineFastInt("LuaAppViewportBoundsScreenSizeThreshold", 50),
	FFlagSduiOpenSearchResultsTabAction = game:DefineFastFlag("SduiOpenSearchResultsTabAction", false),
	FFlagLuaAppSduiOpenExternalLinkAction = game:DefineFastFlag("LuaAppSduiOpenExternalLinkAction", false),
	FFlagSafetyResourceBannerTelemetry = game:DefineFastFlag("SafetyResourceBannerTelemetry", false),
	FFlagLuaAppSduiOpenExternalLinkSkipLeaveConfirmation = game:DefineFastFlag(
		"LuaAppSduiOpenExternalLinkSkipLeaveConfirmation",
		false
	),
	FFlagSduiSocialDataMigrateOffLegacyPresence = require(script.FFlagSduiSocialDataMigrateOffLegacyPresence),
	FFlagSduiRequestFriendshipAction = game:DefineFastFlag("SduiRequestFriendshipAction4", false),
	FFlagUserSearchPresenceStoreMigration = require(script.FFlagUserSearchPresenceStoreMigration),
	FFlagLuaAppAddTestIdsForArrow = game:DefineFastFlag("LuaAppAddTestIdsForArrow", false),
	FFlagLuaAppMigrateGameEventsTelemetryService = game:DefineFastFlag(
		"LuaAppMigrateGameEventsTelemetryService",
		false
	),
	FFlagLuaAppMigrateItemEventsTelemetryService = game:DefineFastFlag(
		"LuaAppMigrateItemEventsTelemetryService",
		false
	),
	FFlagLuaAppGameEventsTelemetryServiceShadowTraffic = game:DefineFastFlag(
		"LuaAppGameEventsTelemetryServiceShadowTraffic",
		false
	),
	FFlagLuaAppItemEventsTelemetryServiceShadowTraffic = game:DefineFastFlag(
		"LuaAppItemEventsTelemetryServiceShadowTraffic",
		false
	),
	FFlagLuaAppEdpKeepCachedDetailsOnRefetch = game:DefineFastFlag("LuaAppEdpKeepCachedDetailsOnRefetch", false),
	FFlagLuaAppEdpKeepFullPageOnPortraitRotation = game:DefineFastFlag(
		"LuaAppEdpKeepFullPageOnPortraitRotation",
		false
	),
	FFlagLuaAppEdpMediaGalleryHeightJitterFix = game:DefineFastFlag("LuaAppEdpMediaGalleryHeightJitterFix", false),
	FFlagLuaAppEdpDirectionalGradientMidTransparency = game:DefineFastFlag(
		"LuaAppEdpDirectionalGradientMidTransparency",
		false
	),
	FFlagLuaAppMediaGalleryGamepadSupport = require(script.FFlagLuaAppMediaGalleryGamepadSupport),
	FFlagLuaAppMediaGalleryPageIndicatorOpacity = game:DefineFastFlag("LuaAppMediaGalleryPageIndicatorOpacity", false),
	FFlagLuaAppMediaGalleryHideScrollArrowsOnTouch = game:DefineFastFlag(
		"LuaAppMediaGalleryHideScrollArrowsOnTouch",
		false
	),
	FFlagLuaAppUpdateFailedStateEdpIcon = game:DefineFastFlag("LuaAppUpdateFailedStateEdpIcon", false),
	FFlagGetGameIconsFromThumbnailsDeliveryApiIxp = require(script.FFlagGetGameIconsFromThumbnailsDeliveryApiIxp),
	FFlagForceGetGameIconsFromThumbnailsDeliveryApi = require(script.FFlagForceGetGameIconsFromThumbnailsDeliveryApi),
	FFlagLuaAppFeatureTileHapticsFix = game:DefineFastFlag("LuaAppFeatureTileHapticsFix", false),
	FFlagLuaAppToastV2PerMessageDuration = game:DefineFastFlag("LuaAppToastV2PerMessageDuration", false),
	FFlagLuaAppMakeDisclaimerOptInForFeedbackForm = game:DefineFastFlag(
		"LuaAppMakeDisclaimerOptInForFeedbackForm",
		false
	),
	FFlagLuaAppTextFeedbackFormModal = game:DefineFastFlag("LuaAppTextFeedbackFormModal", false),
	FFlagLuaAppNotInterestedTileFeedbackButton = require(script.FFlagLuaAppNotInterestedTileFeedbackButton),
	FFlagLuaAppNotInterestedFeedbackShuffleOptions = require(script.FFlagLuaAppNotInterestedFeedbackShuffleOptions),
	FFlagLuaAppNotInterestedMobileSnackbar = require(script.FFlagLuaAppNotInterestedMobileSnackbar),
	FFlagLuaAppNotInterestedFeedbackFormTelemetry = game:DefineFastFlag(
		"LuaAppNotInterestedFeedbackFormTelemetry",
		false
	),
	FFlagLuaAppFixExplicitFeedbackConsoleTelemetry = game:DefineFastFlag(
		"LuaAppFixExplicitFeedbackConsoleTelemetry",
		false
	),
	FFlagLuaAppGameTileOverflowMenuFocusTransferFix = game:DefineFastFlag(
		"LuaAppGameTileOverflowMenuFocusTransferFix",
		false
	),
	FFlagLuaAppAddSessionIdToUserSignals = game:DefineFastFlag("LuaAppAddSessionIdToUserSignals", false),
	FFlagLuaAppAddSocialLinkClickTelemetryToEdp = game:DefineFastFlag("LuaAppAddSocialLinkClickTelemetryToEdp", false),
	FFlagSduiCardComponent = require(script.FFlagSduiCardComponent),
	FFlagLuaAppConfigureSduiCardImageScaleType = game:DefineFastFlag("LuaAppConfigureSduiCardImageScaleType", false),
	FFlagAXVirtualizedFeedVerticalPadding = require(script.FFlagAXVirtualizedFeedVerticalPadding),
	FFlagSduiCatalogVirtualizedFeed = require(script.FFlagSduiCatalogVirtualizedFeed),
	FFlagSduiCatalogCategoryMenu = game:DefineFastFlag("SduiCatalogCategoryMenu", false),
	FFlagFixSduiCardFocusNavScroll = game:DefineFastFlag("FixSduiCardFocusNavScroll", false),
	FFlagSduiChipAccessoryProps = require(script.FFlagSduiChipAccessoryProps),
	FFlagSduiChipSizeAndVariant = require(script.FFlagSduiChipSizeAndVariant),
	FFlagSduiDividerThemeAwareStroke = game:DefineFastFlag("SduiDividerThemeAwareStroke", false),
	FFlagLuaAppSduiRemoveAbuseReportActionFromLegacyRegistry = game:DefineFastFlag(
		"LuaAppSduiRemoveAbuseReportActionFromLegacyRegistry",
		false
	),
	FFlagLuaAppUseOverlayInAppContainer = game:DefineFastFlag("LuaAppUseOverlayInAppContainer", false),
	FFlagLuaAppSduiPageEntryPointSnackbar = fFlagLuaAppSduiPageEntryPointSnackbar,
	FFlagLuaAppSduiFullBleedHero = game:DefineFastFlag("LuaAppSduiFullBleedHero", false),
	FFlagLuaAppSduiFullBleedHeroThemeBackground = game:DefineFastFlag("LuaAppSduiFullBleedHeroThemeBackground", false),
	FFlagLuaAppSduiSuppressVideoDetectorDuringScroll = require(script.FFlagLuaAppSduiSuppressVideoDetectorDuringScroll),
	FFlagLuaAppResponsiveEnginePreferredInput = require(script.FFlagLuaAppResponsiveEnginePreferredInput),
	FFlagLuaAppPlayButtonLoadingPrimary = require(script.FFlagLuaAppPlayButtonLoadingPrimary),
	FFlagLuaAppEnableRelativeGuiHomeWithIxp = require(script.FFlagLuaAppEnableRelativeGuiHomeWithIxp),
	FFlagLuaAppEnableRelativeGuiHomeForAll = require(script.FFlagLuaAppEnableRelativeGuiHomeForAll),
	FFlagLuaAppHeaderButtonText = require(script.FFlagLuaAppHeaderButtonText),
	FFlagLuaAppFriendCarouselImpressionsTimestamp = require(script.FFlagLuaAppFriendCarouselImpressionsTimestamp),
	FFlagLuaAppPropagateFriendsCarouselHeader = require(script.FFlagLuaAppPropagateFriendsCarouselHeader),
	FIntLuaAppFriendsSortHeaderMaxHiddenPosition = game:DefineFastInt("LuaAppFriendsSortHeaderMaxHiddenPosition", 1),
	FFlagLuaAppFriendsSortHeaderByPosition = game:DefineFastFlag("LuaAppFriendsSortHeaderByPosition", false),
	FFlagFixMediaGalleryOversized = require(script.FFlagFixMediaGalleryOversized),
	FFlagMediaAccordionAndFullTelemetry = require(script.FFlagMediaAccordionAndFullTelemetry),
	FFlagSduiSkipFeedAnalyticsPosition = fFlagSduiSkipFeedAnalyticsPosition,
	FFlagSduiPerSectionPoolSizing = fFlagSduiPerSectionPoolSizing,
	FFlagSduiIndividualFeedItemSpacing = fFlagSduiIndividualFeedItemSpacing,
	FFlagSduiSamePoolFeedItemSpacing = fFlagSduiSamePoolFeedItemSpacing,
	FFlagSduiPageCanvasCollectionLayout = fFlagSduiPageCanvasCollectionLayout,
	FFlagSduiPageListContent = game:DefineFastFlag("SduiPageListContentDev", false),
	FFlagSduiVerticalFeedScrollTelemetry = game:DefineFastFlag("SduiVerticalFeedScrollTelemetry", false),
	FFlagSduiOptionSelectorCollection = require(script.FFlagSduiOptionSelectorCollection),
	FFlagSduiOptionSelectorFeed = game:DefineFastFlag("SduiOptionSelectorFeed", false),
	FFlagSduiOptionSelectorRowSkipLoadingImpressions = game:DefineFastFlag(
		"SduiOptionSelectorRowSkipLoadingImpressions",
		false
	),
	FFlagSduiCollectionGridPlaceholder = game:DefineFastFlag("SduiCollectionGridPlaceholder", false),
	FFlagSduiOptionImpressionsEventName = game:DefineFastFlag("SduiOptionImpressionsEventName", false),
	FFlagSduiOptionSelectorHeaderComponent = game:DefineFastFlag("SduiOptionSelectorHeaderComponent", false),
	FFlagSduiOptionSelectorAnchorTag = game:DefineFastFlag("SduiOptionSelectorAnchorTag", false),
	FFlagSduiOptionSelectorSkipSelectedRefresh = game:DefineFastFlag("SduiOptionSelectorSkipSelectedRefresh", false),
	FFlagLuaAppMoveProfileIntoTopBarIXP = require(script.FFlagLuaAppMoveProfileIntoTopBarIXP),
	FFlagLuaAppMoveProfileIntoTopBar = require(script.FFlagLuaAppMoveProfileIntoTopBar),
	FFlagLuaAppEnableSduiApiStoreInFlightFix = game:DefineFastFlag("LuaAppEnableSduiApiStoreInFlightFix", false),
	FFlagLuaAppEnableSduiHomePage = game:DefineFastFlag("LuaAppEnableSduiHomePage3", false)
		and fFlagLuaAppSduiHomePageSupport
		and homePageSduiPrefetch,

	FFlagLuaAppSduiHomeTtiMilestones = game:DefineFastFlag("LuaAppSduiHomeTtiMilestones", false),
	FFlagLuaAppSduiHomePageSupport = fFlagLuaAppSduiHomePageSupport,
	FFlagLuaAppSduiHomeSortDetailPageContext = game:DefineFastFlag("LuaAppSduiHomeSortDetailPageContext", false),
	FFlagSduiChartsSortDetailGenreFilter = game:DefineFastFlag("SduiChartsSortDetailGenreFilter", false)
		and require(script.FFlagSduiOptionSelectorCollection),
	FFlagSduiChartsPlaceholderMergeStrategySupport = fFlagSduiChartsPlaceholderMergeStrategySupport,
	FFlagSduiChartsRequestPlaceholders = game:DefineFastFlag("SduiChartsRequestPlaceholders", false)
		and fFlagSduiChartsPlaceholderMergeStrategySupport,

	FFlagSduiStreamingRefreshReplacesInputData = require(script.FFlagSduiStreamingRefreshReplacesInputData),
	FFlagSduiSearchGuidedPills = require(script.FFlagSduiSearchGuidedPills),
	FFlagSduiRefreshFeedItemIsOmissionExpected = game:DefineFastFlag("SduiRefreshFeedItemIsOmissionExpected", false),
	FFlagSduiFreshInputDataSignalOnRebuild = game:DefineFastFlag("SduiFreshInputDataSignalOnRebuild", false),
	FFlagSduiSharedLocalizedLiterals = game:DefineFastFlag("SduiSharedLocalizedLiterals", false),
	FFlagChartsHydrationStreaming = game:DefineFastFlag("ChartsHydrationStreaming2", false),
	FIntLuaAppSduiCarouselPlaceholderHeaderHeightPx = game:DefineFastInt(
		"LuaAppSduiCarouselPlaceholderHeaderHeightPx",
		30
	),
	FFlagSduiCollectionCarouselPlaceholderItem = game:DefineFastFlag("SduiCollectionCarouselPlaceholderItem", false),
	FFlagLuaAppEnableChartsPageProfileLink = require(script.FFlagLuaAppEnableChartsPageProfileLink),
	FFlagSduiActionsUpdateFiresOwnTelemetry = game:DefineFastFlag("SduiActionsUpdateFiresOwnTelemetry", false),
	FFlagSduiEdpPersistentActionBarPlayButton = FFlagSduiEdpPersistentActionBarPlayButton,
	FFlagSduiContainerQueries = fFlagSduiContainerQueries,
	FFlagInfoTableStableItemKeys = fFlagInfoTableStableItemKeys,
	FFlagSduiDevStoreSeeAllImpressionsLogging = game:DefineFastFlag("SduiDevStoreSeeAllImpressionsLogging", false),
	FFlagSduiQueryImpressionsLogging = game:DefineFastFlag("SduiQueryImpressionsLogging", false),
	FFlagSduiSearchPeoplePlayerTileTelemetry = game:DefineFastFlag("SduiSearchPeoplePlayerTileTelemetry", false),
	FFlagSduiSocialUpsellButtonClickTelemetry = game:DefineFastFlag("SduiSocialUpsellButtonClickTelemetry", false),
	FFlagLuaAppParentUpsellPolicy = require(script.FFlagLuaAppParentUpsellPolicy),
	FFlagLuaAppPlayButtonAmpAgeCheckFlow = game:DefineFastFlag("LuaAppPlayButtonAmpAgeCheckFlow", false),
	FStringLuaAppPlayButtonAgeCheckAmpFeatureName = game:DefineFastString(
		"LuaAppPlayButtonAgeCheckAmpFeatureName",
		"TriggerAgeCheckUpsellIncludingVPC"
	),
	FStringLuaAppPlayButtonAgeCheckAmpNameSpace = game:DefineFastString(
		"LuaAppPlayButtonAgeCheckAmpNameSpace",
		"core_content/CoreContent"
	),
	FFlagLuaAppVpcUpsellNamespace = game:DefineFastFlag("LuaAppVpcUpsellNamespace", false),
	FStringLuaAppVpcSettingsChangeAmpNameSpace = game:DefineFastString(
		"LuaAppVpcSettingsChangeAmpNameSpace",
		"account_management/SettingsChange"
	),
	FStringLuaAppVpcAccountManagementAmpNameSpace = game:DefineFastString(
		"LuaAppVpcAccountManagementAmpNameSpace",
		"account_management/AccountManagement"
	),
	FFlagLuaAppOdpPrologueAnalytics = require(script.FFlagLuaAppOdpPrologueAnalytics),
	FFlagLuaAppOdpRequestSentToast = require(script.FFlagLuaAppOdpRequestSentToast),
	FFlagLuaAppParentApprovedExperiences = require(script.FFlagLuaAppParentApprovedExperiences),
	FFlagLuaAppDesktopFriendCarouselClicks = require(script.FFlagLuaAppDesktopFriendCarouselClicks),
	FFlagLuaAppDisableChevronSeeAll = game:DefineFastFlag("LuaAppDisableChevronSeeAll", false),
	FFlagLuaAppLoosenCollectionIdTypeInterface = require(script.FFlagLuaAppLoosenCollectionIdTypeInterface),
	FFlagLuaAppEnablePlayableStateWhenLoading = require(script.FFlagLuaAppEnablePlayableStateWhenLoading),
	FFlagLuaAppLaunchWhenLoadingEdp = require(script.FFlagLuaAppLaunchWhenLoadingEdp),
	FFlagLuaAppLaunchWhenLoadingForce = require(script.FFlagLuaAppLaunchWhenLoadingForce),
	FFlagLuaAppPlayButtonLaunchOnReleaseAfterUnmountForce = require(
		script.FFlagLuaAppPlayButtonLaunchOnReleaseAfterUnmountForce
	),
	FFlagLuaAppPlayButtonCoalescePlayabilityFetch = require(script.FFlagLuaAppPlayButtonCoalescePlayabilityFetch),
	FFlagLuaAppEdpFallbackPrimaryActivation = require(script.FFlagLuaAppEdpFallbackPrimaryActivation),
	FFlagLuaAppSupportDisablePlayableWhenLoading = fFlagLuaAppSupportDisablePlayableWhenLoading,
	FFlagEnableSplitPane = fFlagEnableSplitPane,
	FFlagFixSplitPaneGamepadLayoutJitter = fFlagFixSplitPaneGamepadLayoutJitter,
	FFlagFixDeviceInsetBackgroundSplitPaneWidth = fFlagFixDeviceInsetBackgroundSplitPaneWidth,
	FFlagSplitPaneAvatarMetrics = game:DefineFastFlag("SplitPaneAvatarMetrics", false),
	FFlagEnableSplitPaneTelemetry = fFlagEnableSplitPaneTelemetry,
	FFlagLuaAppEnableDeviceInsetBackground = game:DefineFastFlag("LuaAppEnableDeviceInsetBackground1", false),
	FFlagEnableSplitPaneEDPFix = fFlagEnableSplitPaneEDPFix,
	FFlagEnableSplitPaneStackFallbackFix = fFlagEnableSplitPaneStackFallbackFix,
	FFlagSplitPaneIneligibleStackFallback = fFlagSplitPaneIneligibleStackFallback,
	FFlagEnableSplitPaneSessionL3 = fFlagEnableSplitPaneSessionL3,
	FFlagSplitPaneKeepRootStackMounted = fFlagSplitPaneKeepRootStackMounted,
	FFlagEnableOnScreenAPIIntegration = fFlagEnableOnScreenAPIIntegration,
	FFlagAXPauseSceneWhenSplitPaneCollapsed = game:DefineFastFlag("AXPauseSceneWhenSplitPaneCollapsed1", false),
	FFlagSplitPaneAvatarInitialSnapshot = fFlagSplitPaneAvatarInitialSnapshot,
	FFlagEnableSplitPaneAvatarOverlay = fFlagEnableSplitPaneAvatarOverlay,
	FFlagSplitPaneEducationalTour = fFlagSplitPaneEducationalTour,
	FFlagSplitPaneProfileMaxWidth = fFlagSplitPaneProfileMaxWidth,
	FFlagSplitPaneUnsavedDialogAlertStyle = fFlagSplitPaneUnsavedDialogAlertStyle,
	FFlagSocialTabsPageSplitPaneLayout = fFlagSocialTabsPageSplitPaneLayout,
	FFlagSplitPaneMicroGamepadPointerControls = fFlagSplitPaneMicroGamepadPointerControls,
	FFlagSplitPaneExperimentVariants = fFlagSplitPaneExperimentVariants,
	FFlagSplitPaneVariantDefaultCollapsed = fFlagSplitPaneVariantDefaultCollapsed,
	FFlagSplitPaneVariantAvatarOnHomeOnly = fFlagSplitPaneVariantAvatarOnHomeOnly,
	FFlagSplitPaneVariantCollapsedAutoOpen = fFlagSplitPaneVariantCollapsedAutoOpen,
	FFlagSplitPaneDevStoreSeeAllSupportRegion = fFlagSplitPaneDevStoreSeeAllSupportRegion,
	FFlagSplitPaneBadgesSeeAllSupportRegion = fFlagSplitPaneBadgesSeeAllSupportRegion,
	FFlagSplitPaneLeaderboardSeeAllSupportRegion = fFlagSplitPaneLeaderboardSeeAllSupportRegion,
	FFlagSplitPaneHostChromeYieldsInExpanded = fFlagSplitPaneHostChromeYieldsInExpanded,
	FFlagSplitPaneOpaqueExpandedPages = fFlagSplitPaneOpaqueExpandedPages,
	FFlagSplitPaneEnableStackVisibilityRules = fFlagSplitPaneEnableStackVisibilityRules,
	FFlagSplitPaneFixClassicThemeHeader = fFlagSplitPaneFixClassicThemeHeader,
	FFlagSplitPaneAvatarOnlyAlwaysExpanded = fFlagSplitPaneAvatarOnlyAlwaysExpanded,
	FFlagSplitPaneProfileEditFillPane = fFlagSplitPaneProfileEditFillPane,
	FFlagSplitPaneFullBleedEditProfile = fFlagSplitPaneFullBleedEditProfile,
	FFlagLuaAppDisablePlayableWhenLoadingForce = fFlagLuaAppSupportDisablePlayableWhenLoading
		and game:DefineFastFlag("LuaAppDisablePlayableWhenLoadingForce", false),
	FFlagLuaAppFixDetailsPageThumbnailRenderInPhone = require(script.FFlagLuaAppFixDetailsPageThumbnailRenderInPhone),
	FFlagLuaAppDesktopMediaGalleryTelemetry = require(script.FFlagLuaAppDesktopMediaGalleryTelemetry),
	FFlagLuaAppBlockedUnplayableError = game:DefineFastFlag("LuaAppBlockedUnplayableError", false),
	FFlagLuaAppEdpFixDefaultBanner = game:DefineFastFlag("LuaAppEdpFixDefaultBanner", false),
	FFlagLuaAppEdpMediaGalleryRedesign = require(script.FFlagLuaAppEdpMediaGalleryRedesign),
	FFlagLuaAppEdpMediaGalleryRedesignIxp = require(script.FFlagLuaAppEdpMediaGalleryRedesignIxp),
	FFlagLuaAppPYMKSendUserSeenCollection = game:DefineFastFlag("LuaAppPYMKSendUserSeenCollection", false),
	FFlagPymkCarouselExtendProps = require(script.FFlagPymkCarouselExtendProps),
	FFlagProfilePlatformSeededPymk = require(script.FFlagProfilePlatformSeededPymk),
	FFlagLuaAppUserSeenCollectionUnifiedFields = game:DefineFastFlag("LuaAppUserSeenCollectionUnifiedFields", false),
	FFlagLuaAppHomeFriendsRemoveItemImpressions = game:DefineFastFlag("LuaAppHomeFriendsRemoveItemImpressions", false),
	FIntUserSeenCollectionBatchTimeMs = game:DefineFastInt("UserSeenCollectionBatchTimeMs", 200),
	FFlagLuaAppSearchPeopleUnifiedSchemaFields = game:DefineFastFlag("LuaAppSearchPeopleUnifiedSchemaFields", false),
	FFlagLuaAppSearchPersonalizedRecommendationsEntryPoint = require(
		script.FFlagLuaAppSearchPersonalizedRecommendationsEntryPoint
	),
	FFlagLuaAppSearchPillPersonalizedRecommendationsEntryPoint = require(
		script.FFlagLuaAppSearchPillPersonalizedRecommendationsEntryPoint
	),
	FFlagLuaAppEdpMediaGalleryVideoPreview = require(script.FFlagLuaAppEdpMediaGalleryVideoPreview),
	FFlagLuaAppEdpMediaGalleryVideoPreviewIxp = require(script.FFlagLuaAppEdpMediaGalleryVideoPreviewIxp),
	FFlagLuaAppEdpConsoleMediaGalleryVideo = require(script.FFlagLuaAppEdpConsoleMediaGalleryVideo),
	FFlagLuaAppEdpConsoleMediaGalleryVideoMute = require(script.FFlagLuaAppEdpConsoleMediaGalleryVideoMute),
	FFlagLuaAppEdpConsoleMediaGalleryVideoPlayIcon = require(script.FFlagLuaAppEdpConsoleMediaGalleryVideoPlayIcon),
	FIntLuaAppEdpMediaGalleryItemVisiblePercent = require(script.FIntLuaAppEdpMediaGalleryItemVisiblePercent),
	FIntVideoPlaybackDetectorScanDebounceInMilliseconds = game:DefineFastInt(
		"VideoPlaybackDetectorScanDebounceInMilliseconds",
		1000
	),
	FIntLuaAppGameTileVideoDwellTimeInSec = game:DefineFastInt("LuaAppGameTileVideoDwellTimeInSec", 3),
	FIntLuaAppGameTileVideoVisiblePercent = game:DefineFastInt("LuaAppGameTileVideoVisiblePercent", 80),
	FIntLuaAppOneByTwoTileVideoVisiblePercent = game:DefineFastInt("LuaAppOneByTwoTileVideoVisiblePercent", 50),
	FFlagLuaAppGameTileNotInterestedDirectAction = game:DefineFastFlag(
		"LuaAppGameTileNotInterestedDirectAction",
		false
	),
	FFlagLuaAppGameTileDirectActionTelemetry = game:DefineFastFlag("LuaAppGameTileDirectActionTelemetry2", false),
	FFlagLuaAppSduiGameTileFeedback = require(script.FFlagLuaAppSduiGameTileFeedback),
	FFlagLuaAppSupportInterestTagCatcher = game:DefineFastFlag("LuaAppSupportInterestTagCatcherDev", false)
		and fFlagSduiDismissPromptPageScope,

	FFlagLuaAppSduiGameTileInteractionFeedback = require(script.FFlagLuaAppSduiGameTileInteractionFeedback),
	FFlagSduiGameTileDirectAction = require(script.FFlagSduiGameTileDirectAction),
	FFlagLuaAppSduiGameTileLaunchData = require(script.FFlagLuaAppSduiGameTileLaunchData),
	FFlagSduiGameTileEnableHoverInVR = game:DefineFastFlag("SduiGameTileEnableHoverInVR", false),
	FFlagLuaAppGameTileSelectionVideoPlayback = game:DefineFastFlag("LuaAppGameTileSelectionVideoPlayback", false),
	FFlagTraversalHistoryDiscoveryTelemetry = game:DefineFastFlag("TraversalHistoryDiscoveryTelemetry", false),
	FFlagLuaAppTileVideoCandidateOnly = require(script.FFlagLuaAppTileVideoCandidateOnly),
	FFlagLuaAppTileVideoKeepPlayingOnScroll = require(script.FFlagLuaAppTileVideoKeepPlayingOnScroll),
	FFlagLuaAppSduiSearchResultsVideoPreview = require(script.FFlagLuaAppSduiSearchResultsVideoPreview),
	FFlagLuaAppVideoAutoplayFeedElection = require(script.FFlagLuaAppVideoAutoplayFeedElection),
	FFlagLuaAppVideoAutoplayPause = FFlagLuaAppVideoAutoplayPause,
	FIntLuaAppVideoAutoplayWinnerLineOffsetFromTopBarPx = require(
		script.FIntLuaAppVideoAutoplayWinnerLineOffsetFromTopBarPx
	),
	FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback = require(
		script.FFlagLuaAppVideoAutoplayOneByTwoConcurrentPlayback
	),
	FFlagLuaAppSduiSponsoredOneByTwoTile = require(script.FFlagLuaAppSduiSponsoredOneByTwoTile),
	FFlagLuaAppSduiSponsoredTwoByOneTile = require(script.FFlagLuaAppSduiSponsoredTwoByOneTile),
	FFlagLuaAppEnableFlexibleFeatureTileVariants = require(script.FFlagLuaAppEnableFlexibleFeatureTileVariants),
	FFlagLuaAppDropUnsupportedTwoByOneAdLinks = require(script.FFlagLuaAppDropUnsupportedTwoByOneAdLinks),
	FFlagLuaAppAllowNoCtaGameOneByTwoTiles = require(script.FFlagLuaAppAllowNoCtaGameOneByTwoTiles),
	FFlagLuaAppVideoTileDisableActivation = game:DefineFastFlag("LuaAppVideoTileDisableActivation", false),
	FFlagLuaAppVideoTileHideCenterPlayButton = game:DefineFastFlag("LuaAppVideoTileHideCenterPlayButton", false),
	FFlagLuaAppFixHiddenTileVideoCleanup = game:DefineFastFlag("LuaAppFixHiddenTileVideoCleanup", false),
	FFlagLuaAppHomeMomentVideoFallback = require(script.FFlagLuaAppHomeMomentVideoFallback),
	FFlagLuaAppVideoLoadFailureFallback = FFlagLuaAppVideoLoadFailureFallback,
	FFlagLuaAppVideoPlayerTrimAndMusic = require(script.FFlagLuaAppVideoPlayerTrimAndMusic),
	FFlagLuaAppHomeMomentVideoPrecedence = require(script.FFlagLuaAppHomeMomentVideoPrecedence),
	FFlagLuaAppEdpMomentVideo = require(script.FFlagLuaAppEdpMomentVideo),
	FFlagLuaAppDiscoveryMomentVideoTelemetry = require(script.FFlagLuaAppDiscoveryMomentVideoTelemetry),
	FFlagLuaAppEdpMediaGalleryAutoAdvance = require(script.FFlagLuaAppEdpMediaGalleryAutoAdvance),
	FFlagFixNonVisibleEdpVideoPlayback = game:DefineFastFlag("FixNonVisibleEdpVideoPlayback", false),
	FFlagLuaAppEdpMediaGalleryPreloadImage = require(script.FFlagLuaAppEdpMediaGalleryPreloadImage),
	FFlagLuaAppEdpMediaGalleryFullScreen = require(script.FFlagLuaAppEdpMediaGalleryFullScreen),
	FFlagLuaAppEdpMediaGalleryRedesignTelemetry = require(script.FFlagLuaAppEdpMediaGalleryRedesignTelemetry),
	FStringLuaAppEdpAudioManufacturerDenyList = game:DefineFastString(
		"LuaAppEdpAudioManufacturerDenyList",
		"huawei,hwi"
	),
	FFlagLuaAppGameTileExtractGameDetailsCallback = require(script.FFlagLuaAppGameTileExtractGameDetailsCallback),
	FFlagLuaAppContinueSortInstantPlay = require(script.FFlagLuaAppContinueSortInstantPlay),
	FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint = require(
		script.FFlagLuaAppLegacyHomePersonalizedRecommendationsEntryPoint
	),
	FFlagLuaAppCollectionHeaderMenuFocusFix = game:DefineFastFlag("LuaAppCollectionHeaderMenuFocusFix", false),
	FFlagLuaAppEnablePlayButtonThrottle = game:DefineFastFlag("LuaAppEnablePlayButtonThrottle", false),
	FFlagLuaAppFixLaunchGameSourceParam = game:DefineFastFlag("LuaAppFixLaunchGameSourceParam", false),
	FFlagSduiActiveFriendsFooterTreatment = game:DefineFastFlag("SduiActiveFriendsFooterTreatment", false),
	FFlagSduiGameTileFixFacePileZIndex = game:DefineFastFlag("SduiGameTileFixFacePileZIndex", false),
	FFlagSduiLaunchExperienceCheckPlayabilityBeforeLaunch = game:DefineFastFlag(
		"SduiLaunchExperienceCheckPlayabilityBeforeLaunch",
		false
	),
	FFlagSduiUniverseItemConnectionsPlayed = game:DefineFastFlag("SduiUniverseItemConnectionsPlayed", false),
	FFlagLuaAppPlayButtonLoadingDurationTelemetry = game:DefineFastFlag(
		"LuaAppPlayButtonLoadingDurationTelemetry",
		false
	),
	FFlagLuaAppPlayLoadingClickTelemetryMobile = game:DefineFastFlag("LuaAppPlayLoadingClickTelemetryMobile", false),
	FIntLuaAppPlayButtonSecondaryButtonGap = game:DefineFastInt("LuaAppPlayButtonSecondaryButtonGap", 8),
	FFlagLuaAppPlayButtonWizardCloseDelay = game:DefineFastFlag("LuaAppPlayButtonWizardCloseDelay", false)
		and game:GetFastFlag("LuaAppPlayButtonAmpAgeCheckFlow"),
	FIntLuaAppPlayButtonThrottleTimeSeconds = require(script.FIntLuaAppPlayButtonThrottleTimeSeconds),
	FIntLuaAppPlayButtonWizardCloseDelayMs = game:DefineFastInt("LuaAppPlayButtonWizardCloseDelayMs", 4000),
	FIntSongDetailsRefreshIntervalSeconds = require(script.FIntSongDetailsRefreshIntervalSeconds),
	FIntLuaAppDelayImpressionsMaxUpdates = game:DefineFastInt("LuaAppDelayImpressionsMaxUpdates", 4),
	FIntGameGridFlexFeedItemTileNumPerFeed = game:DefineFastInt("GameGridFlexFeedItemTileNumPerFeed", 30),
	FIntLuaAppGameGridRevealMoreButtonGapPx = game:DefineFastInt("LuaAppGameGridRevealMoreButtonGapPx", 12),
	FFlagItemImpressionsAddGameMetadata = require(script.FFlagItemImpressionsAddGameMetadata),
	FFlagUnifiedLoggingCoerceMetadataFieldValues = require(script.FFlagUnifiedLoggingCoerceMetadataFieldValues),
	FFlagLuaAppUnifyPlayButtonTile = require(script.FFlagLuaAppUnifyPlayButtonTile),
	FFlagLuaAppUnifyPlayButtonTileIxp = require(script.FFlagLuaAppUnifyPlayButtonTileIxp),
	FFlagLuaAppUnifyPlayButtonMobileEdp = require(script.FFlagLuaAppUnifyPlayButtonMobileEdp),
	FFlagLuaAppUnifyPlayButtonNonMobileEdp = require(script.FFlagLuaAppUnifyPlayButtonNonMobileEdp),
	FFlagLuaAppUnifyPlayButtonAllSurfacesIxp = require(script.FFlagLuaAppUnifyPlayButtonAllSurfacesIxp),
	FFlagLuaAppMobileEdpPlayButtonPartialUnificationIXP = game:DefineFastFlag(
		"LuaAppMobileEdpPlayButtonPartialUnificationIXP",
		false
	),
	FFlagLuaAppJoinTextPlayableButton = game:DefineFastFlag("LuaAppJoinTextPlayableButton", false)
		or require(script.FFlagLuaAppUnifyPlayButtonAllSurfacesIxp),
	FFlagLuaAppIconPlayButton = game:DefineFastFlag("LuaAppIconPlayButton", false)
		or require(script.FFlagLuaAppUnifyPlayButtonAllSurfacesIxp),
	FFlagLuaAppPlayButtonLoadingSkeleton = game:DefineFastFlag("LuaAppPlayButtonLoadingSkeleton3", false)
		or require(script.FFlagLuaAppUnifyPlayButtonAllSurfacesIxp),
	FFlagLuaAppPlaytestTrustedFriendsRefetchPlayability = game:DefineFastFlag(
		"LuaAppPlaytestTrustedFriendsRefetchPlayability",
		false
	),
	FFlagLuaAppPlayButtonPrivatePT = fFlagLuaAppPlayButtonPrivatePT,
	FFlagLuaAppPlayButtonPrivatePTEnableSingleButton = fFlagLuaAppPlayButtonPrivatePTEnableSingleButton,
	FFlagLuaAppPlayButtonPrivatePTEnableDualButton = fFlagLuaAppPlayButtonPrivatePTEnableDualButton,
	FFlagLuaAppPrivatePlaytestEarlyTesting = game:DefineFastFlag("LuaAppPrivatePlaytestEarlyTesting", false),
	FFlagLuaAppPrivatePlaytestWithoutBuildMode = game:DefineFastFlag("LuaAppPrivatePlaytestWithoutBuildMode", false),
	FFlagLuaAppUseTokenHeightForPlayButton = game:DefineFastFlag("LuaAppUseTokenHeightForPlayButton", false),
	FFlagLuaAppTextOnlyPlayButton = game:DefineFastFlag("LuaAppTextOnlyPlayButton", false),
	FFlagLuaAppIconTextPlayButton = game:DefineFastFlag("LuaAppIconTextPlayButton", false),
	FFlagLuaAppUpdatePlayButtonText = game:DefineFastFlag("LuaAppUpdatePlayButtonText", false),
	FFlagLuaAppLogExposurePlayButtonUX = game:DefineFastFlag("LuaAppLogExposurePlayButtonUX", false),
	FFlagLuaAppPlayButtonOptOutFoundationButton = game:DefineFastFlag("LuaAppPlayButtonOptOutFoundationButton", false),
	FFlagLuaAppUnifiedPlayButtonSquadMenuDirection = game:DefineFastFlag(
		"LuaAppUnifiedPlayButtonSquadMenuDirection",
		false
	),
	FFlagLuaAppUsePrevalidatedVideoGamePlayability = game:DefineFastFlag(
		"LuaAppUsePrevalidatedVideoGamePlayability",
		false
	),
	FFlagLuaAppMigrateGameTileHoverFixes = game:DefineFastFlag("LuaAppMigrateGameTileHoverFixes", false),
	FFlagLuaAppScrollDetectorLifecycleHardening = game:DefineFastFlag("LuaAppScrollDetectorLifecycleHardening", false),
	FStringLuaEnabledSduiTreatmentTypes = require(script.FStringLuaEnabledSduiTreatmentTypes),
	FFlagLuaAppMigrateGameTileActiveFriendsHydrationFix = game:DefineFastFlag(
		"LuaAppMigrateGameTileActiveFriendsHydrationFix2",
		false
	),
	FFlagGameTileMigrateOffLegacyPresence = require(script.FFlagGameTileMigrateOffLegacyPresence),
	FFlagSongEdpCarouselIxp = require(script.FFlagSongEdpCarouselIxp),
	FFlagSongCarouselPropUpdate = require(script.FFlagSongCarouselPropUpdate),
	FFlagUpdateSongCarouselClipDefault = require(script.FFlagUpdateSongCarouselClipDefault),
	FFlagLuaAppGenreRatingFooter = game:DefineFastFlag("LuaAppGenreRatingFooter", false),
	FFlagLuaAppEnableStratusStreamingTestOnly = game:DefineFastFlag("LuaAppEnableStratusStreamingTestOnly", false),
	FFlagLuaAppStratusPassUniverseId = game:DefineFastFlag("LuaAppStratusPassUniverseId", false),
	FFlagLuaAppCloudClientPlayButtonOffer = game:DefineFastFlag("LuaAppCloudClientPlayButtonOffer2", false)
		and game:GetEngineFeature("CloudClientOfferTypeApi"),
	FFlagLuaAppRobloxRealitySurvey = game:DefineFastFlag("LuaAppRobloxRealitySurvey", false),
	FFlagInternalOnlyStratusBugReportEnabled = game:DefineFastFlag("InternalOnlyStratusBugReportEnabled", false)
		and game:GetEngineFeature("StratusBugReport"),
	FFlagLuaAppStratusBugReportAfterConnect = game:DefineFastFlag("LuaAppStratusBugReportAfterConnect", false)
		and game:GetEngineFeature("StratusBugReport"),
	FFlagLuaAppVideoServerDisplayWakeLock = game:DefineFastFlag("LuaAppVideoServerDisplayWakeLock", false)
		and game:GetEngineFeature("EnableDisplayWakeLock"),
	FFlagLuaAppWireAudioDeviceInputOnRequest = game:GetEngineFeature("RealtimeMediaRequestAudioInput"),
	FFlagUseAudioDeviceInputAddedSignal = game:DefineFastFlag("UseAudioDeviceInputAddedSignal", false)
		and game:GetEngineFeature("AudioDeviceInputAddedApiEnabled"),
	FFlagMicIndicatorRequiresVoiceDevice = game:DefineFastFlag("MicIndicatorRequiresVoiceDevice", false),
	FFlagFaeEnablesVoiceDevice = game:DefineFastFlag("FaeEnablesVoiceDevice", false),
	FFlagAgeCheckJoinIntentUnmutes = game:DefineFastFlag("AgeCheckJoinIntentUnmutes", false),
	FFlagHideMicWhileJoinVoiceShown = game:DefineFastFlag("HideMicWhileJoinVoiceShown", false),
	FFlagLuaAppUseExperienceLogoTrayInGameInfoList = game:DefineFastFlag(
		"LuaAppUseExperienceLogoTrayInGameInfoList",
		false
	),
	FFlagLuaAppSduiUpdateUserSettingsAction = game:DefineFastFlag("LuaAppSduiUpdateUserSettingsAction", false),
	FFlagSduiOpenAccountSettingsAction = require(script.FFlagSduiOpenAccountSettingsAction),
	FFlagBuildInspirationTab = require(script.FFlagBuildInspirationTab),
	FFlagLuaAppSduiPersonalizedRecommendationsEntryPoint = require(
		script.FFlagLuaAppSduiPersonalizedRecommendationsEntryPoint
	),
	FFlagLuaAppEnableHeroUnitV2 = require(script.FFlagLuaAppEnableHeroUnitV2),

	FFlagLuaAppFixSmallScreenFooterStatsOverlap = game:DefineFastFlag("LuaAppFixSmallScreenFooterStatsOverlap", false),
	FFlagLuaAppNarrowTileHideRating = game:DefineFastFlag("LuaAppNarrowTileHideRating2", false),
	FFlagLuaAppNonSduiEmphasisTileIarcRatingIcon = game:DefineFastFlag(
		"LuaAppNonSduiEmphasisTileIarcRatingIcon",
		false
	),
	FFlagLuaAppNonSduiStandardTileIarcRatingIcon = game:DefineFastFlag(
		"LuaAppNonSduiStandardTileIarcRatingIcon",
		false
	),
	FFlagLuaAppNarrowTileHidePlayerCount = game:DefineFastFlag("LuaAppNarrowTileHidePlayerCount2", false),
	FFlagLuaAppPlayableUxTreatment = game:DefineFastFlag("LuaAppPlayableUxTreatment", false),
	FFlagLuaAppMigrateGameTileFixConsoleMetadataText = game:DefineFastFlag(
		"LuaAppMigrateGameTileFixConsoleMetadataText",
		false
	),
	FFlagLuaAppEdpNonSduiBuildAttribution = require(script.FFlagLuaAppEdpNonSduiBuildAttribution),
	FFlagLuaAppEdpBackendV2HydrateLegacyIxp = require(script.FFlagLuaAppEdpBackendV2HydrateLegacyIxp),
	FFlagLuaAppEdpBackendV2SduiInterleaveDefault = require(script.FFlagLuaAppEdpBackendV2SduiInterleaveDefault),
	FFlagLuaAppEdpBackendV2SduiInterleaveIxp = require(script.FFlagLuaAppEdpBackendV2SduiInterleaveIxp),
	FFlagLuaAppEdpUseHidePlayWithRewardVisibilityVariable = require(
		script.FFlagLuaAppEdpUseHidePlayWithRewardVisibilityVariable
	),
	FFlagLuaAppExtendPlayWithRewardPeekView = require(script.FFlagLuaAppExtendPlayWithRewardPeekView),
	FFlagLuaAppEdpBackendV2LogFetchSuccessAndFailure = game:DefineFastFlag(
		"LuaAppEdpBackendV2LogFetchSuccessAndFailure2",
		false
	),
	FFlagLuaAppEdpBackendV2LogUniverseIdForEvents = game:DefineFastFlag(
		"LuaAppEdpBackendV2LogUniverseIdForEvents",
		false
	),
	FFlagLuaAppUpdateContentDescriptorsTranslation = game:DefineFastFlag(
		"LuaAppUpdateContentDescriptorsTranslation",
		false
	),
	FFlagLuaAppFixGamesListSortTokenExpiringTime = require(script.FFlagLuaAppFixGamesListSortTokenExpiringTime),
	FFlagLuaAppSupportHomeBackToTop = require(script.FFlagLuaAppSupportHomeBackToTop),
	FFlagLuaAppHomeGameCarouselRemount = require(script.FFlagLuaAppHomeGameCarouselRemount),
	FFlagLuaAppLogGameAttributionError = require(script.FFlagLuaAppLogGameAttributionError),
	FFlagLuaAppGameDetailsAttributionFix = require(script.FFlagLuaAppGameDetailsAttributionFix),
	FFlagLuaAppFixInlineSignalsReactPattern = game:DefineFastFlag("LuaAppFixInlineSignalsReactPattern", false),
	FFlagLuaAppLayoutParamsInContext = fFlagLuaAppLayoutParamsInContext,
	FFlagLuaAppSduiSeeAllLayoutParamsFix = game:DefineFastFlag("LuaAppSduiSeeAllLayoutParamsFix", false),
	FFlagLuaAppRfySignalApportioningIxp = fFlagLuaAppRfySignalApportioningIxp,
	FFlagLuaAppRfySignalApportioning = fFlagLuaAppLayoutParamsInContext
		and (game:DefineFastFlag("LuaAppRfySignalApportioning4", false) or fFlagLuaAppRfySignalApportioningIxp),
	FFlagLuaAppAddRequestIdToRfySignalApportioning = game:DefineFastFlag(
		"LuaAppAddRequestIdToRfySignalApportioning",
		false
	),
	FFlagLuaAppFixHomeGridPlaceholderFlowIssues = game:DefineFastFlag("LuaAppFixHomeGridPlaceholderFlowIssues", false),
	FFlagLuaAppEdpFetchLatencyTracking = require(script.FFlagLuaAppEdpFetchLatencyTracking),
	FFlagLuaAppGameDetailsEventsReportInvalidArgs = game:DefineFastFlag(
		"LuaAppGameDetailsEventsReportInvalidArgs",
		false
	),
	FFlagLuaAppAddUniverseIdToEngagementEvents = game:DefineFastFlag("LuaAppAddUniverseIdToEngagementEvents2", false),
	FFlagLuaAppInExperienceDetailsPrompt = game:DefineFastFlag("LuaAppInExperienceDetailsPrompt3", false)
		and game:GetEngineFeature("ExperienceDetailsPrompt"),
	FFlagLuaAppIedpOverlayAndNavigationFix = game:DefineFastFlag("LuaAppIedpOverlayAndNavigationFix", false)
		and game:GetFastFlag("LuaAppInExperienceDetailsPrompt3"),
	FFlagLuaAppIedpSendPoints = game:DefineFastFlag("LuaAppIedpSendPoints", false)
		and game:GetFastFlag("LuaAppInExperienceDetailsPrompt3"),
	FFlagLuaAppIedpFixPlayButton = game:DefineFastFlag("LuaAppIedpFixPlayButton", false),
	FFlagLuaAppAlignHeroUnitBottomRowCtaButton = game:DefineFastFlag("LuaAppAlignHeroUnitBottomRowCtaButton", false),
	FFlagLuaAppEnableReportExperience = require(script.FFlagLuaAppEnableReportExperience),
	FFlagLuaAppSuppressVideoDetectorDuringScroll = require(script.FFlagLuaAppSuppressVideoDetectorDuringScroll),
	FFlagLuaAppVideoViewportTargetedWinnerSubscription = require(
		script.FFlagLuaAppVideoViewportTargetedWinnerSubscription
	),
	FFlagLuaAppSuppressOneByTwoVideoDetectorDuringScroll = require(
		script.FFlagLuaAppSuppressOneByTwoVideoDetectorDuringScroll
	),
	FFlagLuaAppEnableNxMRoduxApportioning = FFlagLuaAppEnableNxMRoduxApportioning,
	FFlagLuaAppEnableNxMApportioningExtraLogging = require(script.FFlagLuaAppEnableNxMApportioningExtraLogging),
	FFlagLuaAppEnableOneByTwoTileFunnelTelemetry = require(script.FFlagLuaAppEnableOneByTwoTileFunnelTelemetry),
	FFlagLuaAppEnableOneByTwoTileFunnelTelemetrySdui = require(script.FFlagLuaAppEnableOneByTwoTileFunnelTelemetrySdui),
	FFlagLuaAppAddHasOneByTwoField = require(script.FFlagLuaAppAddHasOneByTwoField),
	FFlagLuaAppAddHasOneByTwoFieldSdui = require(script.FFlagLuaAppAddHasOneByTwoFieldSdui),
	FFlagLuaAppSduiHomeFeedStats = require(script.FFlagLuaAppSduiHomeFeedStats),
	FFlagLuaAppOneByTwoHoverIdleAutoplay = FFlagLuaAppOneByTwoHoverIdleAutoplay,
	FFlagLuaAppSponsoredGamePreviewVideo = require(script.FFlagLuaAppSponsoredGamePreviewVideo),
	FFlagLuaAppSponsoredTileFootnoteText = require(script.FFlagLuaAppSponsoredTileFootnoteText),
	FFlagLuaAppAdClickoutDeeplink = game:DefineFastFlag("LuaAppAdClickoutDeeplink", false),
	FFlagLuaAppRemoveOmniFeedDividersAndExtraPadding = game:DefineFastFlag(
		"LuaAppRemoveOmniFeedDividersAndExtraPadding",
		false
	),
	FFlagRobloxPlusUpsellRefreshOnComplete = game:DefineFastFlag("RobloxPlusUpsellRefreshOnComplete", false)
		and fFlagSduiDismissPromptAction,

	FFlagLuaAppSduiVerificationUpsellActions = game:DefineFastFlag("LuaAppSduiVerificationUpsellActions2", false),
	FFlagLuaAppDismissUnlockUpsell = game:DefineFastFlag("LuaAppDismissUnlockUpsell", false),
	FFlagSduiAgeCheckUpsellRaisePeekViewBriefHeight = game:DefineFastFlag(
		"SduiAgeCheckUpsellRaisePeekViewBriefHeight",
		false
	),
	FStringLuaAppSortsWithDividers = game:DefineFastString("LuaAppSortsWithDividers", "200000000, 200000001"),
	FFlagLuaAppUseSortsWithDividersFString = game:DefineFastFlag("LuaAppUseSortsWithDividersFString2", false),
	FFlagUseOmniFeedDividerOverrides = game:DefineFastFlag("UseOmniFeedDividerOverrides", false),
	FIntOmniFeedDividerHeightOverride = game:DefineFastInt("OmniFeedDividerHeightOverride", -1),
	FIntOmniFeedDividerPaddingOverride = game:DefineFastInt("OmniFeedDividerPaddingOverride", -1),
	FFlagLuaAppChartsFilterOptionTextTag = require(script.FFlagLuaAppChartsFilterOptionTextTag),
	FFlagEnableContextFeaturesForOmniRecommendations = game:DefineFastFlag(
		"EnableContextFeaturesForOmniRecommendations",
		false
	),
	FFlagSduiAllowNoConfigsBuilt = game:DefineFastFlag("SduiAllowNoConfigsBuilt", false),
	FFlagLuaAppWizardContainerBypassNavigationLock = game:DefineFastFlag(
		"LuaAppWizardContainerBypassNavigationLock",
		false
	),
	FFlagSduiTileThumbnailPadding = game:DefineFastFlag("SduiTileThumbnailPadding", false),
	FFlagSduiBannerComponent = game:DefineFastFlag("SduiBannerComponent", false),

	FFlagSduiSheetComponent = game:DefineFastFlag("SduiSheetComponent2", false),
	FFlagSduiSystemBannerComponent = game:DefineFastFlag("SduiSystemBannerComponent", false),
	FFlagSduiTabs = game:DefineFastFlag("SduiTabs", false),
	FFlagSduiReactionsComponent = game:DefineFastFlag("SduiReactionsComponent", false),
	FFlagSduiInteractableTileWrapper = game:DefineFastFlag("SduiInteractableTileWrapper", false),
	FFlagSduiSurfaceBannerScrollAwaySticky = game:DefineFastFlag("SduiSurfaceBannerScrollAwaySticky", false),

	FFlagSduiSurfaceBannerAlwaysMounted = game:DefineFastFlag("SduiSurfaceBannerAlwaysMounted", false),
	FFlagEnableHomepagePromptsForModalsAndBanners = require(script.FFlagEnableHomepagePromptsForModalsAndBanners),
	FFlagEdpGameLeavePromptsHandlerEnabled = require(script.FFlagEdpGameLeavePromptsHandlerEnabled),
	FFlagEdpOpenPromptsHandlerEnabled = require(script.FFlagEdpOpenPromptsHandlerEnabled),
	FFlagChatPushUpsellPromptsEnabled = require(script.FFlagChatPushUpsellPromptsEnabled),
	FStringChatPushUpsellLegacyCustomPromptName = game:DefineFastString(
		"ChatPushUpsellLegacyCustomPromptName",
		"PushNotificationsUpsellChatLegacy"
	),
	FFlagNotificationStreamPromptsHandlerEnabled = require(script.FFlagNotificationStreamPromptsHandlerEnabled),
	FFlagEventRsvpPushUpsellEnabled = require(script.FFlagEventRsvpPushUpsellEnabled),
	FFlagPromptsEdpOpenReplaceOnFetch = game:DefineFastFlag("PromptsEdpOpenReplaceOnFetch", false),
	FFlagEdpGameLeavePromptsPassPinShortcutAvailable = game:DefineFastFlag(
		"EdpGameLeavePromptsPassPinShortcutAvailable",
		false
	),
	FFlagEdpGameLeavePromptsPassCustomAppEntryPointAutoJoin = game:DefineFastFlag(
		"EdpGameLeavePromptsPassCustomAppEntryPointAutoJoin",
		false
	),
	FFlagEdpGameLeavePromptsPassIsRecentInstall = game:DefineFastFlag("EdpGameLeavePromptsPassIsRecentInstall", false),
	FFlagEdpGameLeavePromptsPassOsVersion = game:DefineFastFlag("EdpGameLeavePromptsPassOsVersion", false),
	FFlagEdpGameLeavePromptsPassIsCoplaySession = game:DefineFastFlag("EdpGameLeavePromptsPassIsCoplaySession", false),
	FIntEdpGameLeavePromptsRecentInstallWindowDays = game:DefineFastInt(
		"EdpGameLeavePromptsRecentInstallWindowDays",
		7
	),
	FIntEdpGameLeavePromptsFirstLaunchMaxEntries = game:DefineFastInt("EdpGameLeavePromptsFirstLaunchMaxEntries", 50),
	FFlagPromptsHandlerCoachmarkEnabled = require(script.FFlagPromptsHandlerCoachmarkEnabled),
	FFlagPromptsCoachmarkImpressionOnShow = game:DefineFastFlag("PromptsCoachmarkImpressionOnShow", false),
	FFlagPromptsImpressionUsesTitle = require(script.FFlagPromptsImpressionUsesTitle),
	FFlagPromptsVideoSheetSupport = game:DefineFastFlag("PromptsVideoSheetSupport", false)
		and FFlagLuaAppVideoAutoplayPause
		and FFlagLuaAppOneByTwoHoverIdleAutoplay
		and FFlagLuaAppVideoLoadFailureFallback,

	FFlagHomePagePromptsHandlerEnabled = require(script.FFlagHomePagePromptsHandlerEnabled),

	FFlagHomePromptsHandlerRestrictPromptStyles = game:DefineFastFlag("HomePromptsHandlerRestrictPromptStyles", false),
	FStringHomePromptsHandlerPromptStyles = game:DefineFastString(
		"HomePromptsHandlerPromptStyles",
		"Modal,Card,Banner,Tooltip,CardContainer,Coachmark,GlobalBanner,SurfaceBanner,SystemBanner,Deferred"
	),
	FFlagPushNotificationsUpsellPassClientAttributesToPrompts = require(
		script.FFlagPushNotificationsUpsellPassClientAttributesToPrompts
	),
	FFlagPromptsHandlerFetchOncePerSession = require(script.FFlagPromptsHandlerFetchOncePerSession),
	FIntPromptsHandlerSessionTimeoutMs = require(script.FIntPromptsHandlerSessionTimeoutMs),
	FFlagPushNotificationsUpsellHomePromptsExperiment = require(
		script.FFlagPushNotificationsUpsellHomePromptsExperiment
	),
	FStringPushNotificationsUpsellHomePromptsExperimentLayer = game:DefineFastString(
		"PushNotificationsUpsellHomePromptsExperimentLayer",
		"Notifications.Push.NotificationPrompt"
	),
	FStringPushNotificationsUpsellHomePromptsExperimentParameter = game:DefineFastString(
		"PushNotificationsUpsellHomePromptsExperimentParameter",
		"variantName"
	),
	FStringPushNotificationsUpsellHomePromptsControlValue = game:DefineFastString(
		"PushNotificationsUpsellHomePromptsControlValue",
		"control"
	),
	FStringPushNotificationsUpsellHomeCustomPromptName = game:DefineFastString(
		"PushNotificationsUpsellHomeCustomPromptName",
		"PushNotificationsUpsellHome"
	),
	FFlagHomepagePromptsPaddingFix = require(script.FFlagHomepagePromptsPaddingFix),
	FFlagDisableHomePageUpsellCardFeedItem = game:DefineFastFlag("DisableHomePageUpsellCardFeedItem", false),
	FFlagSduiGameItemsComponent = game:DefineFastFlag("SduiGameItemsComponent", false),
	FFlagSduiToggleGamePassVote = game:DefineFastFlag("SduiToggleGamePassVote", false)
		and FFlagDataHydrationAccountReset
		and fFlagLuaAppSduiPageEntryPointSnackbar,

	FFlagSduiListComponents = game:DefineFastFlag("SduiListComponents", false),
	FFlagSduiAccordionComponent = game:DefineFastFlag("SduiAccordionComponent", false),
	FFlagSduiContentRowTrailingHover = game:DefineFastFlag("SduiContentRowTrailingHover2", false),
	FFlagSduiSettingsFocusRef = game:DefineFastFlag("SduiSettingsFocusRef", false),
	FFlagLuaAppSduiSearchAutocompleteSuggestionComponent = fFlagLuaAppSduiSearchAutocompleteSuggestionComponent,
	FFlagLuaAppSduiSearchAutocomplete = game:DefineFastFlag("LuaAppSduiSearchAutocomplete2", false)
		and fFlagLuaAppSduiSearchAutocompleteSuggestionComponent,

	FFlagSduiSupportRatingNoPercent = game:DefineFastFlag("SduiSupportRatingNoPercent", false),
	FFlagSduiUniverseOnlyFetchFetchableFields = game:DefineFastFlag("SduiUniverseOnlyFetchFetchableFields", false),
	FFlagEnableSearchGameItemOwnershipUpdate = game:DefineFastFlag("EnableSearchGameItemOwnershipUpdate", false),

	FFlagEnableCampaignGameItemPurchaseLocation = game:DefineFastFlag("EnableCampaignGameItemPurchaseLocation", false),
	FFlagEnableEdpPreviewPurchaseSurface = game:DefineFastFlag("EnableEdpPreviewPurchaseSurface2", false),
	FFlagSduiRemoveGamePassFromInventory = game:DefineFastFlag("SduiRemoveGamePassFromInventory", false),
	FFlagEnableExperienceStorePurchaseSurface = game:DefineFastFlag("EnableExperienceStorePurchaseSurface", false),
	FFlagSduiLocalFeedFilter = game:DefineFastFlag("SduiLocalFeedFilter", false),

	FFlagUserLibrary = game:DefineFastFlag("UserLibraryDev", false),
	FFlagLuaAppSduiHomeUserInfo = game:DefineFastFlag("LuaAppSduiHomeUserInfo", false),
	FFlagFixSduiEdpTtiPeekCategory = game:DefineFastFlag("FixSduiEdpTtiPeekCategory", false),
	FFlagEnableGameItemDetailsSdui = game:DefineFastFlag("EnableGameItemDetailsSduiDev", false),
	FFlagEnableOpenGameItemDetailsAction = game:DefineFastFlag("EnableOpenGameItemDetailsAction", false),
	FFlagLuaAppDevStoreSeeAllAdvertiseOpenGameItemDetails = game:DefineFastFlag(
		"LuaAppDevStoreSeeAllAdvertiseOpenGameItemDetails",
		false
	),
	FFlagLuaAppAdvertiseExperienceStorePurchaseSurface = game:DefineFastFlag(
		"LuaAppAdvertiseExperienceStorePurchaseSurface",
		false
	),
	FFlagSduiDismissPromptAction = fFlagSduiDismissPromptAction,
	FFlagSduiMilestoneCountActions = fFlagSduiMilestoneCountActions,
	FFlagLuaAppSduiMovePromptsActions = fFlagLuaAppSduiMovePromptsActions,
	FFlagSduiDismissPromptPageScope = fFlagSduiDismissPromptPageScope,
	FFlagSduiNavigate = game:DefineFastFlag("SduiNavigate", false),
	FFlagSduiConditionalPropsAppPolicyCondition = game:DefineFastFlag("SduiConditionalPropsAppPolicyCondition", false),
	FFlagSduiHostedDependencies = fFlagSduiHostedDependencies,
	FFlagInitializeSduiForInExperience = fFlagInitializeSduiForInExperience,
	FFlagSduiDefineUnreadRuntimeFlags = fFlagSduiDefineUnreadRuntimeFlags,
	FFlagSduiComponentsUseFoundationTokens = game:DefineFastFlag("SduiComponentsUseFoundationTokens", false),
	FFlagOptionalNavigation = game:DefineFastFlag("OptionalNavigation", false),
	FFlagLuaAppDevStoreSeeAllForceRefreshOnNavigate = game:DefineFastFlag(
		"LuaAppDevStoreSeeAllForceRefreshOnNavigate",
		false
	),
	FFlagEnableExperienceDetailsBottomSheet = fFlagEnableExperienceDetailsBottomSheet,
	FFlagEnableExperienceDetailsBottomSheetTopBar = game:DefineFastFlag(
		"EnableExperienceDetailsBottomSheetTopBar",
		false
	) and fFlagEnableExperienceDetailsBottomSheet,
	FFlagEnableMotionJitterMetric = game:DefineFastFlag("EnableMotionJitterMetric2", false),

	FFlagLuaAppEdpBottomSheetPeekViewEvents = game:DefineFastFlag("LuaAppEdpBottomSheetPeekViewEvents2", false),
	FFlagSduiGameTileUseFooterComponentAsDefault = game:DefineFastFlag(
		"SduiGameTileUseFooterComponentAsDefault",
		false
	),
	FFlagLuaAppSduiGameTileFooterTrailingComponent = game:DefineFastFlag(
		"LuaAppSduiGameTileFooterTrailingComponent",
		false
	),
	FFlagLuaAppSduiTileHoverAndFocusThumbnailOverlay = game:DefineFastFlag(
		"LuaAppSduiTileHoverAndFocusThumbnailOverlay",
		false
	),
	FFlagSduiBadgeShape = game:DefineFastFlag("SduiBadgeShape", false),
	FStringLuaAppDevStoreSeeAllSduiIxpLayer = game:DefineFastString(
		"LuaAppDevStoreSeeAllSduiIxpLayer",
		"PlayerApp.DevStoreSeeAllPage.Exposure"
	),
	FFlagSduiRevealTextComponentEnabled = game:DefineFastFlag("SduiRevealTextComponentEnabled", false),
	FFlagSduiTooltipComponentEnabled = game:DefineFastFlag("SduiTooltipComponentEnabled", false),
	FFlagSduiShimmerTextComponentEnabled = game:DefineFastFlag("SduiShimmerTextComponentEnabled", false),
	FFlagSduiCustomFormEnabled = game:DefineFastFlag("SduiCustomFormEnabled", false),
	FFlagCustomFormFindFeedEntryForms = game:DefineFastFlag("CustomFormFindFeedEntryForms", false),
	FFlagSduiMarkdownTextComponentEnabled = game:DefineFastFlag("SduiMarkdownTextComponentEnabled", false),
	FFlagSduiMarkdownRobloxProfile = game:DefineFastFlag("SduiMarkdownRobloxProfile", false),

	FFlagSduiMarkdownRecycledInlineLayout = game:DefineFastFlag("SduiMarkdownRecycledInlineLayout", false),
	FFlagEnableGroupsSdui = fFlagEnableGroupsSdui,
	FFlagMigrateSduiButton = game:DefineFastFlag("MigrateSduiButton", false),
	FFlagMigrateSduiChip = game:DefineFastFlag("MigrateSduiChip", false),
	FFlagMigrateSduiIcon = game:DefineFastFlag("MigrateSduiIcon", false),
	FFlagMigrateSduiSkeleton = game:DefineFastFlag("MigrateSduiSkeleton", false),

	GetFFlagEnableUnifiedWebViews = require(script.GetFFlagEnableUnifiedWebViews),
	GetFFlagEnableVRWrapperTransparency = require(script.GetFFlagEnableVRWrapperTransparency),
	getFFlagOffNetworkAnalytics = require(script.getFFlagOffNetworkAnalytics),
	getFFlagSoothsayerCheckForContactImporter = require(script.getFFlagSoothsayerCheckForContactImporter),
	getFFlagMigrateSocialNetworking = require(script.getFFlagMigrateSocialNetworking),
	GetFFlagShareGetPlatformTargetImpl = require(script.GetFFlagShareGetPlatformTargetImpl),
	isNewFriendsEndpointsEnabled = require(script.isNewFriendsEndpointsEnabled),
	GetFFlagHideConnectPageWebViewItemsForVR = require(script.GetFFlagHideConnectPageWebViewItemsForVR),
	GetFFlagEnableVRChartsTab = require(script.GetFFlagEnableVRChartsTab),
	GetFFlagPhoneVerificationWebviewShouldBeFullscreen = require(
		script.GetFFlagPhoneVerificationWebviewShouldBeFullscreen
	),
	getFFlagDebugLuaAppAlwaysUseGamepad = require(script.getFFlagDebugLuaAppAlwaysUseGamepad),
	FFlagVCWasDisabledFromMenuOpen = require(script.FFlagVCWasDisabledFromMenuOpen),
	GetFFlagDisableCDLQrCodeForMaquettes = require(script.GetFFlagDisableCDLQrCodeForMaquettes),
	GetFFlagUseEnablePremiumUserFeaturesAppPolicy = require(script.GetFFlagUseEnablePremiumUserFeaturesAppPolicy),
	GetFFlagInviteListRerank = require(script.GetFFlagInviteListRerank),
	getFFlagUserProfilesDataLoaderEnabled = require(script.getFFlagUserProfilesDataLoaderEnabled),
	GetFFlagLuaIdentityGetPhoneNumber = require(script.getFFlagLuaIdentityGetPhoneNumber),
	GetFFlagLuaIdentityGetSMSOTP = require(script.getFFlagLuaIdentityGetSMSOTP),
	GetFFlagLuaIdentityVerifySNA = require(script.getFFlagLuaIdentityVerifySNA),
	GetFFlagExpDetailsUseSelectionBumpers = require(script.GetFFlagExpDetailsUseSelectionBumpers),
	GetFFlagEnableNotApprovedCheckBoxTextABTest = require(script.GetFFlagEnableNotApprovedCheckBoxTextABTest),
	GetFFlagUseCommunitiesTranslation = require(script.GetFFlagUseCommunitiesTranslation),
	GetFFlagEnableNotApprovedForeshadowingConsequenceABTest = require(
		script.GetFFlagEnableNotApprovedForeshadowingConsequenceABTest
	),
	GetFFlagEnablePlatformEvidence = require(script.GetFFlagEnablePlatformEvidence),
	GetFIntPlatformEvidenceRolloutPercent = require(script.GetFIntPlatformEvidenceRolloutPercent),
	GetFFlagLuaAppEnableDesktopDualLoginABTest = require(script.GetFFlagLuaAppEnableDesktopDualLoginABTest),
	GetFFlagEnableSocialContextToast = require(script.GetFFlagEnableSocialContextToast),
	GetFFlagGameSettingsCameraModeFixEnabled = require(script.GetFFlagGameSettingsCameraModeFixEnabled),
	GetFFlagEnableMaquettesShortLinkCDLInstructions = require(script.GetFFlagEnableMaquettesShortLinkCDLInstructions),
	GetFFlagHideContextualButtonBasedOnStateForVR = require(script.GetFFlagHideContextualButtonBasedOnStateForVR),
	GetFFlagEnableAccessBlockAtAppContainerLevel = require(script.GetFFlagEnableAccessBlockAtAppContainerLevel),
	GetFFlagEnableShortLinkCodeForVRCDL = require(script.GetFFlagEnableShortLinkCodeForVRCDL),
	GetFFlagSelfViewVisibilityFix = require(script.GetFFlagSelfViewVisibilityFix),
	GetFFlagSelfViewCameraSettings = require(script.GetFFlagSelfViewCameraSettings),
	GetFFlagSuggestedCalleeBugFixEnabled = require(script.GetFFlagSuggestedCalleeBugFixEnabled),
	GetFFlagDSAIllegalContentReporting = require(script.GetFFlagDSAIllegalContentReporting),
	GetFFlagDSAConsequenceTransparency = require(script.GetFFlagDSAConsequenceTransparency),
	GetFFlagDSALuaGeoGateBEDUIDevMode = require(script.GetFFlagDSALuaGeoGateBEDUIDevMode),
	GetFFlagDSAVRSkipFrontendGeoCheck = require(script.GetFFlagDSAVRSkipFrontendGeoCheck),
	GetFIntLuaAppThrottleRefreshPlayabilityIntervalSeconds = require(
		script.GetFIntLuaAppThrottleRefreshPlayabilityIntervalSeconds
	),
	FFlagPeekViewFixBriefHeightLayoutRace = require(script.FFlagPeekViewFixBriefHeightLayoutRace),
	FFlagPeekViewFixFullHeightLayoutRace = game:DefineFastFlag("PeekViewFixFullHeightLayoutRace", false),
	GetFFlagPreventSuperBriefPeekViewClose = require(script.GetFFlagPreventSuperBriefPeekViewClose),
	GetFFlagTenFootUiSupportSortHeaderTooltip = require(script.GetFFlagTenFootUiSupportSortHeaderTooltip),
	GetFFlagLuaAppFixSelectionCursor = require(script.GetFFlagLuaAppFixSelectionCursor),
	GetFFlagEnableTextFieldContentType = require(script.GetFFlagEnableTextFieldContentType),
	GetFFlagEnableAuthStatefulTextInputUpdates = require(script.GetFFlagEnableAuthStatefulTextInputUpdates),
	GetFFlagAuthBirthdayBarFoundationColors = require(script.GetFFlagAuthBirthdayBarFoundationColors),
	GetFFlagUseUpdatedVNGAgreementsWorkflow = require(script.GetFFlagUseUpdatedVNGAgreementsWorkflow),
	FFlagVngLogoutGlobalAppSessionsOnConversion = require(script.FFlagVngLogoutGlobalAppSessionsOnConversion),
	GetFStringVNGWebshopUrl = require(script.GetFStringVNGWebshopUrl),
	FFlagPartyVoiceBlockSync = require(script.FFlagPartyVoiceBlockSync),
	GetFFlagEnablePartyVoiceVolumeOnlyWhenInEligibleParty = require(
		script.GetFFlagEnablePartyVoiceVolumeOnlyWhenInEligibleParty
	),
	FFlagStandardizeSafetyIcon = require(script.FFlagStandardizeSafetyIcon),

	GetFFlagOpenVngTosForVngRobuxUpsell = require(script.GetFFlagOpenVngTosForVngRobuxUpsell),
	GetFStringVNGTosUrl = require(script.GetFStringVNGTosUrl),
	GetFFlagEnableCrossExpVoice = require(script.GetFFlagEnableCrossExpVoice),
	FIntPartyVoiceUndeafenDelayMS = game:DefineFastInt("PartyVoiceUndeafenDelayMS", 0),
	GetFFlagEnableCrossExperienceVoiceCaptureMute = require(script.GetFFlagEnableCrossExperienceVoiceCaptureMute),
	getFFlagJoinCrossExpVoiceWithPartyId = require(script.getFFlagJoinCrossExpVoiceWithPartyId),
	getFFlagEnableCrossExpVoiceMemoryCheck = require(script.getFFlagEnableCrossExpVoiceMemoryCheck),
	GetFFlagEnableAndroidWidgetsLuaIXP = require(script.GetFFlagEnableAndroidWidgetsLuaIXP),
	GetFFlagEnableIOSUIRefactorLuaIXP = require(script.GetFFlagEnableIOSUIRefactorLuaIXP),
	GetFIntPeekViewTransitionDelayTiming = require(script.GetFIntPeekViewTransitionDelayTiming),
	FFlagLuaAppHomeVngAppUpsell = require(script.FFlagLuaAppHomeVngAppUpsell),
	FFlagVngAppUpsellPcLayout = require(script.FFlagVngAppUpsellPcLayout),
	FFlagEnableDeactivatedUserReactivation = require(script.FFlagEnableDeactivatedUserReactivation),
	GetFFlagEnableCrossDeviceLoginUsingQRCodes = require(script.GetFFlagEnableCrossDeviceLoginUsingQRCodes),
	GetFFlagLuaAppUsingSecurityQuestionsForLuaLogin = require(script.GetFFlagLuaAppUsingSecurityQuestionsForLuaLogin),
	GetFFlagEnableLoginAccountSelector = require(script.GetFFlagEnableLoginAccountSelector),
	GetFFlagEnableContinueRecovery = require(script.GetFFlagEnableContinueRecovery),
	GetFFlagEnableLuafiedRecoveryFlow = require(script.GetFFlagEnableLuafiedRecoveryFlow),
	GetFFlagEnableAutoLoginAfterRecovery = require(script.GetFFlagEnableAutoLoginAfterRecovery),
	GetFFlagEnableSavePasswordAfterRecovery = require(script.GetFFlagEnableSavePasswordAfterRecovery),
	GetFFlagEnableIosAuthServiceLuaIXP = require(script.GetFFlagEnableIosAuthServiceLuaIXP),
	GetFIntAccountRecoverySecondsBetweenResends = require(script.GetFIntAccountRecoverySecondsBetweenResends),
	FFlagEnableLuaAccountSwitch = require(script.FFlagEnableLuaAccountSwitch),
	FFlagUseGenericAccountSwitchSignOutCopy = game:DefineFastFlag("UseGenericAccountSwitchSignOutCopy", false),
	GetFFlagShowInvoluntarilySignedOutAccounts = require(script.GetFFlagShowInvoluntarilySignedOutAccounts),
	GetFIntAccountSwitcherAccountLimit = require(script.GetFIntAccountSwitcherAccountLimit),
	FFlagEnableAccountSwitcherExternalIdentityButtons = game:DefineFastFlag(
		"EnableAccountSwitcherExternalIdentityButtons",
		false
	),
	FFlagAddMenuNavigationToggleDialog = require(script.FFlagAddMenuNavigationToggleDialog),
	FFlagLuaEnableDidSwitchAccount = require(script.FFlagLuaEnableDidSwitchAccount),
	FFlagAccountSwitchRelaunchFallback = require(script.FFlagAccountSwitchRelaunchFallback),
	GetFIntAccountSwitchRelaunchFallbackSeconds = require(script.GetFIntAccountSwitchRelaunchFallbackSeconds),
	GetFFlagEnableVoiceSignal = require(script.GetFFlagEnableVoiceSignal),
	GetFFlagVoiceChatClientRewriteMasterLua = require(script.GetFFlagVoiceChatClientRewriteMasterLua),
	GetFStringVNGDownloadNowUrl = require(script.GetFStringVNGDownloadNowUrl),
	GetFFlagEnableAuthsecImageUpdate = require(script.GetFFlagEnableAuthsecImageUpdate),
	FFlagLuafiedWechatQQLogin = require(script.FFlagLuafiedWechatQQLogin),
	FFlagAXMigrateSaveOutfitPromptFromRoactGamepad = require(script.FFlagAXMigrateSaveOutfitPromptFromRoactGamepad),
	FFlagAXMigrateAdjustAccessoryViewToFocusNavigation = require(
		script.FFlagAXMigrateAdjustAccessoryViewToFocusNavigation
	),
	GetFFlagLuaEnableShowUpsellMethod = require(script.GetFFlagLuaEnableShowUpsellMethod),
	GetFFlagLuaAppEnableAndroidPushUpsell = require(script.GetFFlagLuaAppEnableAndroidPushUpsell),
	GetFStringVoiceUpsellLayer = require(script.GetFStringVoiceUpsellLayer),
	GetFFlagEnableInExpPhoneVoiceUpsellEntrypoints = require(script.GetFFlagEnableInExpPhoneVoiceUpsellEntrypoints),
	GetFFlagShowDevicePermissionsModal = require(script.GetFFlagShowDevicePermissionsModal),
	GetFFlagDisplayServerChannel = require(script.GetFFlagDisplayServerChannel),
	FFlagShowConfirmationScreenForOOAP = require(script.FFlagShowConfirmationScreenForOOAP),
	GetFFlagPackagifySettingsShowSignal = require(script.GetFFlagPackagifySettingsShowSignal),
	GetFFlagNotificationModalSetMenuIsOpen = require(script.GetFFlagNotificationModalSetMenuIsOpen),
	FFlagEnableLuaLogReporterMultipleLogs = require(script.FFlagEnableLuaLogReporterMultipleLogs),
	FFlagLowCogsBannerExperiment = require(script.FFlagLowCogsBannerExperiment),
	FFlagEnableTopSongsSort = require(script.FFlagEnableTopSongsSort),
	GetFStringTopSongsSortExploreApiPageType = require(script.GetFStringTopSongsSortExploreApiPageType),
	FFlagSquadLaunchExperienceMobileFix = require(script.FFlagSquadLaunchExperienceMobileFix),
	FFlagLuaAppGameImpressionsMobileAdsId = game:DefineFastFlag("LuaAppGameImpressionsMobileAdsId", false),
	FFlagLuaAppGameImpressionsAddUnifiedFields = game:DefineFastFlag("LuaAppGameImpressionsAddUnifiedFields", false),
	FFlagLuaAppSduiGameDwell = game:DefineFastFlag("LuaAppSduiGameDwell", false),
	FFlagLuaAppSduiGameDwellDeferSend = game:DefineFastFlag("LuaAppSduiGameDwellDeferSend", false),
	FFlagLuaAppAddAnalyticsDataToSeeAllImpressions = require(script.FFlagLuaAppAddAnalyticsDataToSeeAllImpressions),
	FFlagLuaAppGameDetailEventMobileAdsId = game:DefineFastFlag("LuaAppGameDetailEventMobileAdsId", false),
	FFlagLuaAppSduiPassSortSubId = game:DefineFastFlag("LuaAppSduiPassSortSubId", false),
	FFlagSduiForwardAnalyticsDataToGameClick = game:DefineFastFlag("SduiForwardAnalyticsDataToGameClick", false),
	FFlagSduiFixSearchTelemetry = game:DefineFastFlag("SduiFixSearchTelemetry", false),
	FFlagLuaAppGamePlayIntentEventMobileAdsId = game:DefineFastFlag("LuaAppGamePlayIntentEventMobileAdsId", false),
	FFlagAddAbuseReportOffsetForLandscape = require(script.FFlagAddAbuseReportOffsetForLandscape),
	FFlagReplacePlayerIconRoduxWithSignal = require(script.FFlagReplacePlayerIconRoduxWithSignal),
	FFlagEnableInExperienceAvatarSwitcher = require(script.FFlagEnableInExperienceAvatarSwitcher),
	FFlagChromeWindowSignalConstraintsToggle = require(script.FFlagChromeWindowSignalConstraintsToggle),
	FFlagRemoveAvatarSwitcherIfUnsupported = require(script.FFlagRemoveAvatarSwitcherIfUnsupported),
	FFlagAvatarWorkshopReplacesAvatarSwitcher = require(script.FFlagAvatarWorkshopReplacesAvatarSwitcher),
	FFlagLuaAppsServerTriggeredModals = require(script.FFlagLuaAppsServerTriggeredModals),
	FFlagEnableSduiV2HomepagePrompts = require(script.FFlagEnableSduiV2HomepagePrompts),
	FFlagAXEnableHomeTryOnComplexView = require(script.FFlagAXEnableHomeTryOnComplexView),
	FFlagAXFixPurchaseSurfaceLogging = require(script.FFlagAXFixPurchaseSurfaceLogging),
	FFlagAXFixClickItemDetailsSurfaceLogging = require(script.FFlagAXFixClickItemDetailsSurfaceLogging),
	FFlagAXBackgroundsInAvatarThumbnails = require(script.FFlagAXBackgroundsInAvatarThumbnails),
	FFlagAXBackgroundsInAvatarBustThumbnails = require(script.FFlagAXBackgroundsInAvatarBustThumbnails),
	FFlagAXBackgroundsInHeadshotThumbnails = require(script.FFlagAXBackgroundsInHeadshotThumbnails),
	FFlagAXBackgroundsInOutfitThumbnails = require(script.FFlagAXBackgroundsInOutfitThumbnails),
	GetFFlagProfileFrameThumbnailEnabled = require(script.GetFFlagProfileFrameThumbnailEnabled),
	FFlagFontFacePlayerList = game:DefineFastFlag("FontFacePlayerList", false),
	FFlagRenameHelpToControls = game:DefineFastFlag("RenameHelpToControls", false),
	FFlagFixMoreSubMenuTitleFlash = require(script.FFlagFixMoreSubMenuTitleFlash),
	FFlagEnableHeaderBarButtonsUpdate = require(script.FFlagEnableHeaderBarButtonsUpdate),
	FFlagEnableAndroidTvAppPolicies = require(script.FFlagEnableAndroidTvAppPolicies),
	FFlagUsesCancelSearchAppPolicy = require(script.FFlagUsesCancelSearchAppPolicy),
	FFlagFixAppNavContainerShortcutBarHeight = require(script.FFlagFixAppNavContainerShortcutBarHeight),
	FFlagEnableStickyShortcutBarOnAllPlatforms = game:DefineFastFlag("EnableStickyShortcutBarOnAllPlatforms", false),
	FFlagUnifyShortcutBarUnifiedIXPExposure = game:DefineFastFlag("UnifyShortcutBarUnifiedIXPExposure", false),
	FFlagUnifyShortcutBarQA = game:DefineFastFlag("UnifyShortcutBarQA", false),
	FFlagUnifyShortcutBarFixImpressions = game:DefineFastFlag("UnifyShortcutBarFixImpressions", false),
	FFlagGamepadIconSupportCheck = require(script.FFlagGamepadIconSupportCheck),
	FFlagAllowAmpV2FeatureAccessCall = game:DefineFastFlag("AllowAmpV2FeatureAccessCall", false),
	FFlagCTAChangeMorePageFlyoutButtonText = require(script.FFlagCTAChangeMorePageFlyoutButtonText),
	FFlagSendLogOutClickTelemetry = require(script.FFlagSendLogOutClickTelemetry),
	FFlagCTAChangeMorePageFlyoutButtonTextIxpEnabled = require(script.FFlagCTAChangeMorePageFlyoutButtonTextIxpEnabled),
	FFlagRenameMessagesToInbox = require(script.FFlagRenameMessagesToInbox),
	FFlagRenameMessagesToInboxIxpEnabled = require(script.FFlagRenameMessagesToInboxIxpEnabled),

	GetFFlagFixUsernameValidationAlreadyInUse = require(script.GetFFlagFixUsernameValidationAlreadyInUse),
	GetFFlagFixUsernameValidationBackendCriteria = require(script.GetFFlagFixUsernameValidationBackendCriteria),
	FFlagAllowCurrentUsernameOnSignup = require(script.FFlagAllowCurrentUsernameOnSignup),
	GetFFlagPasswordErrorSimple = require(script.GetFFlagPasswordErrorSimple),
	GetFStringAuthenticationErrorCode = require(script.GetFStringAuthenticationErrorCode),
	GetFStringAuthenticationErrorCodeAlternative = require(script.GetFStringAuthenticationErrorCodeAlternative),
	GetFFlagTriggerLogoutOnAuthErrorCode = require(script.GetFFlagTriggerLogoutOnAuthErrorCode),
	GetFFlagEnableReferredPlayerJoinRemoteEvent = require(script.GetFFlagEnableReferredPlayerJoinRemoteEvent),
	GetFFlagEnableReferredPlayerJoinRemoteEventForAll = require(
		script.GetFFlagEnableReferredPlayerJoinRemoteEventForAll
	),
	GetFIntMaxReferredPlayerJoinToasts = require(script.GetFIntMaxReferredPlayerJoinToasts),
	GetFIntReferredPlayerJoinRemoteEventTimeout = require(script.GetFIntReferredPlayerJoinRemoteEventTimeout),
	FFlagLuaEnableCustomizedInviteLandingPage = require(script.FFlagLuaEnableCustomizedInviteLandingPage),
	FFlagLuaEnableCustomizedInviteLandingPageForTesting = require(
		script.FFlagLuaEnableCustomizedInviteLandingPageForTesting
	),
	FFlagLuaEnableLandingPageTTIMeasurements = require(script.FFlagLuaEnableLandingPageTTIMeasurements),
	FStringLuaLoginRevampIxpLayer = require(script.FStringLuaLoginRevampIxpLayer),
	GetFFlagEnableMultiPageSignup = require(script.GetFFlagEnableMultiPageSignup),
	GetFFlagEnableMultiPageSignupV2Updates = require(script.GetFFlagEnableMultiPageSignupV2Updates),
	FFlagEnableKoreaKISACompliance = require(script.FFlagEnableKoreaKISACompliance),
	FFlagKISAUserAgreementsRedesign = require(script.FFlagKISAUserAgreementsRedesign),
	FFlagEnableKISAConsentModalization = require(script.FFlagEnableKISAConsentModalization),
	FFlagSignUpTrackFailedRequest = require(script.FFlagSignUpTrackFailedRequest),
	FFlagSignUpPasswordCopyV2 = require(script.FFlagSignUpPasswordCopyV2),
	GetFFlagLuaAppEnable10ftSignUpView = require(script.GetFFlagLuaAppEnable10ftSignUpView),
	FIntSignupMinimumAge = require(script.FIntSignupMinimumAge),
	FFlagEnableMetaSignupMinimumAgePolicy = require(script.FFlagEnableMetaSignupMinimumAgePolicy),
	FStringLuaMultiPageSignupIxpLayer = require(script.FStringLuaMultiPageSignupIxpLayer),
	FFlagEnableAuthAnalyticsPrintDebuggingDev = require(script.FFlagEnableAuthAnalyticsPrintDebuggingDev),
	FFlagEnableCallingLogoutOnResetIXP = require(script.FFlagEnableCallingLogoutOnResetIXP),
	FFlagWaitForBtidIxpBeforeAuthEntry = require(script.FFlagWaitForBtidIxpBeforeAuthEntry),
	FFlagLogBtidIxpReadyTimeAtAuthEntry = require(script.FFlagLogBtidIxpReadyTimeAtAuthEntry),
	FFlagEnableMultipageSignupNonInteractiveUserAgreementsPage = require(
		script.FFlagEnableMultipageSignupNonInteractiveUserAgreementsPage
	),
	GetFFlagEnableSignupFoundationText = require(script.GetFFlagEnableSignupFoundationText),
	GetFIntExclusiveFallbackExclusiveUnderageCutoffForMultiPageSignup = require(
		script.GetFIntExclusiveFallbackExclusiveUnderageCutoffForMultiPageSignup
	),
	FFlagLuaEnableLoginAndSignupDifferentiatedStatusValues = require(
		script.FFlagLuaEnableLoginAndSignupDifferentiatedStatusValues
	),
	FFlagApplyLaunchContextForNewAccountSwitches = require(script.FFlagApplyLaunchContextForNewAccountSwitches),
	FFlagEnableLogoutV3 = require(script.FFlagEnableLogoutV3),
	FFlagAddReasonToEveryLogout = require(script.FFlagAddReasonToEveryLogout),
	FFlagEnableUpdatedLogoutUpsellModal = require(script.FFlagEnableUpdatedLogoutUpsellModal),
	GetFFlagEnableConfirmSignOutV2 = require(script.GetFFlagEnableConfirmSignOutV2),
	FFlagPreHomePageRoutingEnabled = require(script.FFlagPreHomePageRoutingEnabled),
	FFlagPasskeyUpsellEnabled = require(script.FFlagPasskeyUpsellEnabled),
	FFlagEnableAddAuthMethodPagePasskeyNudgeDirectionalExperiment = require(
		script.FFlagEnableAddAuthMethodPagePasskeyNudgeDirectionalExperiment
	),
	FFlagEnableFaceIDTextOnAddAuthMethodPage = require(script.FFlagEnableFaceIDTextOnAddAuthMethodPage),
	FFlagEnableAddAuthMethodPageEmailSignup = require(script.FFlagEnableAddAuthMethodPageEmailSignup),
	FFlagEnableAddAuthMethodPageFoundationalizeHeader = require(
		script.FFlagEnableAddAuthMethodPageFoundationalizeHeader
	),
	FFlagEnableAddAuthMethodPageFoundationalizeParagraph = require(
		script.FFlagEnableAddAuthMethodPageFoundationalizeParagraph
	),
	FFlagEnablePostAuthRoutingInAllCases = require(script.FFlagEnablePostAuthRoutingInAllCases),
	FFlagPasskeyUpsellFilteringEnabled = require(script.FFlagPasskeyUpsellFilteringEnabled),
	GetFFlagLuaAppSignupPasskeyAvailabilityPreflight = require(script.GetFFlagLuaAppSignupPasskeyAvailabilityPreflight),
	FFlagTutorialUpsellEnabled = require(script.FFlagTutorialUpsellEnabled),
	GetFFlagEnableStorePreviousAccountData = require(script.GetFFlagEnableStorePreviousAccountData),
	FFlagEnablePasskeyLoginErrorLogging = require(script.FFlagEnablePasskeyLoginErrorLogging),
	FFlagEnableLastLoginMethodTracking = require(script.FFlagEnableLastLoginMethodTracking),
	FFlagUseIsAvailableCheckForIOSKeychainFetch = require(script.FFlagUseIsAvailableCheckForIOSKeychainFetch),
	FFlagEnableMagicLogin = require(script.FFlagEnableMagicLogin),
	FFlagEnableRecordLogin = require(script.FFlagEnableRecordLogin),
	FFlagFixPreviousAccountsListEntries = game:DefineFastFlag("FixPreviousAccountsListEntries", false),
	FFlagDisableMemStorageServicePasswordEvent = require(script.FFlagDisableMemStorageServicePasswordEvent),
	FFlagLuaAppSkipDuplicateIosPasswordSavePrompt = require(script.FFlagLuaAppSkipDuplicateIosPasswordSavePrompt),
	FFlagRefreshAuthSessionAfterLanguageChange = require(script.FFlagRefreshAuthSessionAfterLanguageChange),
	GetFFlagEnableAccountCarouselEvents = require(script.GetFFlagEnableAccountCarouselEvents),
	FFlagEnableConfirmSignifierOnSignUpPage = require(script.FFlagEnableConfirmSignifierOnSignUpPage),
	FFlagFoundationStylingOnSignUp = require(script.FFlagFoundationStylingOnSignUp),
	GetFFlagKeystoreAutoLoginAvailable = require(script.GetFFlagKeystoreAutoLoginAvailable),
	GetFFlagEnableAuditForSinglePageSignUp = require(script.GetFFlagEnableAuditForSinglePageSignUp),
	GetFFlagEnableAuditForSso = require(script.GetFFlagEnableAuditForSso),
	GetFFlagAuthCollapsingValidatorFoundationInput = require(script.GetFFlagAuthCollapsingValidatorFoundationInput),
	FFlagAuthValidatorStyleOverrides = require(script.FFlagAuthValidatorStyleOverrides),
	FFlagAuthValidatorRebindTextBoxRef = require(script.FFlagAuthValidatorRebindTextBoxRef),
	FFlagAuthStrictNilGuards = require(script.FFlagAuthStrictNilGuards),
	FFlagSignupFoundationFields3 = require(script.FFlagSignupFoundationFields3),
	FFlagSignupFoundationPasswordField3 = require(script.FFlagSignupFoundationPasswordField3),
	FFlagEnablePioneerFoundationSignupLogin = require(script.FFlagEnablePioneerFoundationSignupLogin),
	FFlagEnableWebViewStateTracker = require(script.FFlagEnableWebViewStateTracker),
	FIntScaleBrazilContentRatingBadge = require(script.FIntScaleBrazilContentRatingBadge),
	FFlagEnablePWManagerSignupCheck = require(script.FFlagEnablePWManagerSignupCheck),
	FFlagAuthTextInputHideEmptyErrorLabel = require(script.FFlagAuthTextInputHideEmptyErrorLabel),
	FFlagModalTextInputHideErrorWhenEmpty = require(script.FFlagModalTextInputHideErrorWhenEmpty),
	FFlagEnableSilentUpgradeOnSignUp = require(script.FFlagEnableSilentUpgradeOnSignUp),
	GetFFlagSignUpBirthdayRefactorNestedDefinition = require(script.GetFFlagSignUpBirthdayRefactorNestedDefinition),
	GetFFlagSignUpBirthdayPickerRequireManualSelection = require(
		script.GetFFlagSignUpBirthdayPickerRequireManualSelection
	),
	GetFFlagSignUpBirthdayPickerShowAgeCalculator = require(script.GetFFlagSignUpBirthdayPickerShowAgeCalculator),
	GetFIntSignUpBirthdayPickerManualSelectVariantOverride = require(
		script.GetFIntSignUpBirthdayPickerManualSelectVariantOverride
	),
	FIntSinglePageSignupMinimumAge = require(script.FIntSinglePageSignupMinimumAge),
	GetFFlagSignUpBirthdayPickerRemoveBottomBarOffset = require(
		script.GetFFlagSignUpBirthdayPickerRemoveBottomBarOffset
	),
	GetFFlagEnableBirthdayOverlayAnalytics = require(script.GetFFlagEnableBirthdayOverlayAnalytics),
	FFlagEnable2SVRecovery = game:DefineFastFlag("Enable2SVRecovery7", false),
	FFlagEmitPasskeyRegistrationSourceOnFinish = require(script.FFlagEmitPasskeyRegistrationSourceOnFinish),

	isAppNavEnabled = require(script.isAppNavEnabled),
	GetFFlagLuaAppFixAppNavHeaderIconsAlignment = require(script.GetFFlagLuaAppFixAppNavHeaderIconsAlignment),
	FFlagShrinkAppNavBar = require(script.FFlagShrinkAppNavBar),
	FFlagAppNavTelemetryLogger = game:DefineFastFlag("AppNavTelemetryLogger", false),
	FFlagSubTabNavigationTTITracking = game:DefineFastFlag("SubTabNavigationTTITracking", false),
	FFlagLuaAppNavTTIMeasurementV2 = game:DefineFastFlag("LuaAppNavTTIMeasurementV2", false),
	FFlagFixNavigateToCatalogMetric = game:DefineFastFlag("FixNavigateToCatalogMetric", false),
	FFlagAppIaScrollAway = require(script.FFlagAppIaScrollAway),
	FFlagAppIaScrollAwayGuac = require(script.FFlagAppIaScrollAwayGuac),
	FFlagAppIaScrollAwayFixSocial = require(script.FFlagAppIaScrollAwayFixSocial),
	FFlagAppIaScrollAwayPinHeader = require(script.FFlagAppIaScrollAwayPinHeader),
	FFlagAppIaScopedScrollAway = require(script.FFlagAppIaScopedScrollAway),
	FFlagEnableSubTabForSpatial = game:DefineFastFlag("EnableSubTabForSpatial", false),
	FIntLuaAppSubTabTopPadding = game:DefineFastInt("LuaAppSubTabTopPadding", 0),
	FFlagEnableScrollAwayContentScrollableFix = require(script.FFlagEnableScrollAwayContentScrollableFix),
	FFlagEnableSubTabOverride = require(script.FFlagEnableSubTabOverride),
	FFlagAppIaHomeSubTab = require(script.FFlagAppIaHomeSubTab),
	FFlagLuaAppIaHomeSubTab = require(script.FFlagLuaAppIaHomeSubTab),
	FFlagAppIaHomeSubTabAnalytics = require(script.FFlagAppIaHomeSubTabAnalytics),
	FFlagAppIaHomeSubTabScrollAwayFull = game:DefineFastFlag("AppIaHomeSubTabScrollAwayFull", false),
	FFlagAppIaHomeCampaignSubTab = require(script.FFlagAppIaHomeCampaignSubTab),
	FFlagAppIaHomeShowCampaignTab = require(script.FFlagAppIaHomeShowCampaignTab),
	FFlagAppIaHomeCampaignDeepLink = require(script.FFlagAppIaHomeCampaignDeepLink),
	FFlagCampaignDeepLinkRefreshEligibility = require(script.FFlagCampaignDeepLinkRefreshEligibility),
	FFlagCampaignHideTabAtEnd = require(script.FFlagCampaignHideTabAtEnd),
	FFlagAppIaHomeCampaignTabNewBadge = require(script.FFlagAppIaHomeCampaignTabNewBadge),
	FFlagSubTabRemoveFlyoutDependency = game:DefineFastFlag("SubTabRemoveFlyoutDependency", false),
	FFlagSubTabSizeSmall = game:DefineFastFlag("SubTabSizeSmall", false),
	FFlagSubTabHideChartsForNonArgo = require(script.FFlagSubTabHideChartsForNonArgo),
	FFlagEnableIsChartsInSubTab = game:DefineFastFlag("EnableIsChartsInSubTab", false),
	FFlagEnableDrawerAnimatingHook = game:DefineFastFlag("EnableDrawerAnimatingHook", false),
	FFlagEnableArgus = require(script.FFlagEnableArgus),
	FFlagArgoEnableMoments = require(script.FFlagArgoEnableMoments),
	FFlagEnableClassicThemeHeaderBackground = game:DefineFastFlag("EnableClassicThemeHeaderBackground", false),
	FFlagAppChatMomentShareCardNavigation = game:DefineFastFlag("AppChatMomentShareCardNavigation", false),
	FFlagAppIaStatusBar = require(script.FFlagAppIaStatusBar),
	FFlagLuaAppUseDeviceSafeInsetsForAppContainer = game:DefineFastFlag(
		"LuaAppUseDeviceSafeInsetsForAppContainer3",
		false
	),
	FFlagFixNavigationInsetsOnHiddenTabBar = game:DefineFastFlag("FixNavigationInsetsOnHiddenTabBar", false),
	FFlagFixOverlayTopInsetForDeviceSafeInsets = game:DefineFastFlag("FixOverlayTopInsetForDeviceSafeInsets2", false),
	FFlagFixHomeHeaderForDeviceSafeInsets = game:DefineFastFlag("FixHomeHeaderForDeviceSafeInsets", false),
	FFlagFixNavRailForDeviceSafeInsets = game:DefineFastFlag("FixNavRailForDeviceSafeInsets", false),

	GetFFlagGateEducationalPopupVisibilityViaGUAC = require(script.GetFFlagGateEducationalPopupVisibilityViaGUAC),
	GetFFlagGateLeaderboardPlayerDropdownViaGUAC = require(script.GetFFlagGateLeaderboardPlayerDropdownViaGUAC),
	GetFFlagVngTOSRevisedEnabled = require(script.GetFFlagVngTOSRevisedEnabled),
	GetFFlagLuaAppEnableOpenTypeSupport = require(script.GetFFlagLuaAppEnableOpenTypeSupport),
	GetFFlagLuaAppEnableOpenTypeSignUpPageFix = require(script.GetFFlagLuaAppEnableOpenTypeSignUpPageFix),
	GetFFlagLuaAppEnableOpenTypeIGMFix = require(script.GetFFlagLuaAppEnableOpenTypeIGMFix),
	FFlagChangeSocialGraphLifecycleEvent = require(script.FFlagChangeSocialGraphLifecycleEvent),

	FFlagLuaAppFixSDPLayout = require(script.FFlagLuaAppFixSDPLayout),
	GetFFlagAudioPlayerCanSkipTracks = require(script.GetFFlagAudioPlayerCanSkipTracks),
	GetFFlagChromeMusicWindowTopbarReappearsOnGamepad = require(
		script.GetFFlagChromeMusicWindowTopbarReappearsOnGamepad
	),
	GetFFlagSongDetailsPageDesignPass = require(script.GetFFlagSongDetailsPageDesignPass),

	GetFFlagEnableAffiliateLinksQualifiedSignUpTracking = require(
		script.GetFFlagEnableAffiliateLinksQualifiedSignUpTracking
	),
	GetFFlagEdpPlayerFeedbackEnabled = require(script.GetFFlagEdpPlayerFeedbackEnabled),
	GetFFlagEdpPlayerFeedbackLogIXPExposure = require(script.GetFFlagEdpPlayerFeedbackLogIXPExposure),
	GetFFlagEdpPlayerFeedbackCommentsOnly = require(script.GetFFlagEdpPlayerFeedbackCommentsOnly),
	GetFFlagEdpPlayerFeedbackPromptTitleOnly = require(script.GetFFlagEdpPlayerFeedbackPromptTitleOnly),
	GetFStringEdpPlayerFeedbackServiceRoute = require(script.GetFStringEdpPlayerFeedbackServiceRoute),
	GetFFlagDebugEnableUnibarDummyIntegrations = require(script.GetFFlagDebugEnableUnibarDummyIntegrations),
	GetFFlagUnibarLuaOcclusionMetrics = require(script.GetFFlagUnibarLuaOcclusionMetrics),
	GetFIntIconSelectionTimeout = require(script.GetFIntIconSelectionTimeout),
	GetFIntLuaUIOcclusionMetricsReportingPeriodSeconds = require(
		script.GetFIntLuaUIOcclusionMetricsReportingPeriodSeconds
	),
	GetFFlagChromeCentralizedConfiguration = require(script.GetFFlagChromeCentralizedConfiguration),

	FFlagVirtualCursorInputSink = require(script.FFlagVirtualCursorInputSink),

	FFlagEnableConsoleExpControls = require(script.FFlagEnableConsoleExpControls),
	FFlagUnibarMenuOpenSelectionIXP = require(script.FFlagUnibarMenuOpenSelectionIXP),
	FFlagEnableInExperienceHandheldControls = require(script.FFlagEnableInExperienceHandheldControls),
	FFlagExperienceMenuGamepadExposureEnabled = require(script.FFlagExperienceMenuGamepadExposureEnabled),
	FFlagUnibarMenuOpenHamburgerGamepadIXP = require(script.FFlagUnibarMenuOpenHamburgerGamepadIXP),
	FFlagReduceTopBarInsetsWhileHidden = require(script.FFlagReduceTopBarInsetsWhileHidden),
	FFlagChromeChatGamepadSupportFix = require(script.FFlagChromeChatGamepadSupportFix),
	FFlagShowUnibarOnVirtualCursor = require(script.FFlagShowUnibarOnVirtualCursor),
	FFlagEnablePlaytestModeUnibar = game:DefineFastFlag("EnablePlaytestModeUnibar2", false),
	FFlagPlaytestModeTooltipOncePerWeek = game:DefineFastFlag("PlaytestModeTooltipOncePerWeek", false),
	FFlagPlaytestModeTooltipOnlyPrivateTesters = game:DefineFastFlag("PlaytestModeTooltipOnlyPrivateTesters", false),
	FFlagEnableTeamTestLua = require(script.FFlagEnableTeamTestLua),
	FIntUnpublishedPlaytestModeTooltipDisplayLimit = game:DefineFastInt(
		"UnpublishedPlaytestModeTooltipDisplayLimit",
		1
	),
	FFlagAddSwitchTabHintsToIEM = require(script.FFlagAddSwitchTabHintsToIEM),

	FFlagConsoleChatUseChromeFocusUtils = require(script.FFlagConsoleChatUseChromeFocusUtils),

	FFlagInExperienceReportClosingBugfix = require(script.FFlagInExperienceReportClosingBugfix),
	FFlagChromeShortcutAddRespawnLeaveToIEM = require(script.FFlagChromeShortcutAddRespawnLeaveToIEM),
	FFlagChromeShortcutRemoveLeaveOnRespawnPage = require(script.FFlagChromeShortcutRemoveLeaveOnRespawnPage),
	FFlagChromeShortcutRemoveRespawnOnLeavePage = require(script.FFlagChromeShortcutRemoveRespawnOnLeavePage),
	FFlagChromeShortcutChatOpenKeyboard = require(script.FFlagChromeShortcutChatOpenKeyboard),
	FFlagEnableSchedulerFlagOverrides = require(script.FFlagEnableSchedulerFlagOverrides),
	GetReactSchedulerIXPConfig = require(script.GetReactSchedulerIXPConfig),
	GetSchedulerFlagOverrides = require(script.GetSchedulerFlagOverrides),
	GetFFlagDisableLegacyChatSimpleUnreadMessageCount = require(
		script.GetFFlagDisableLegacyChatSimpleUnreadMessageCount
	),
	FFlagIEMTabFocusNav = require(script.FFlagIEMTabFocusNav),
	FFlagInExperienceUseAppStyleProvider = game:DefineFastFlag("InExperienceUseAppStyleProvider", false),
	FStringReactSchedulingContext = require(script.FStringReactSchedulingContext),
	FFlagEnableMorePageExitButtonSupport = require(script.FFlagEnableMorePageExitButtonSupport),
	FFlagEnableMorePageDirectionalLayoutRolloutFix = require(script.FFlagEnableMorePageDirectionalLayoutRolloutFix),

	FFlagEnableSideSheetWidgets = require(script.FFlagEnableSideSheetWidgets),
	FFlagAddInviteFriendsIntegration = require(script.FFlagAddInviteFriendsIntegration),
	FFlagHidePeoplePageInviteFriends = require(script.FFlagHidePeoplePageInviteFriends),
	FFlagSideSheetUnifiedMenuOrder = game:DefineFastFlag("SideSheetUnifiedMenuOrder", false),
	FFlagDebugEnablePioneerUX = require(script.FFlagDebugEnablePioneerUX),
	FFlagEnableExpressSignup = require(script.FFlagEnableExpressSignup),
	FFlagEnablePioneerLandingPageLayout = require(script.FFlagEnablePioneerLandingPageLayout),
	FFlagEnablePioneerPostAuthGameJoin = require(script.FFlagEnablePioneerPostAuthGameJoin),
	FFlagPioneerPreLaunchPlayabilityCheck = require(script.FFlagPioneerPreLaunchPlayabilityCheck),
	FFlagEnablePioneerAgeRestrictedInterstitial = require(script.FFlagEnablePioneerAgeRestrictedInterstitial),
	FFlagPioneerBlockedViewForIneligibleUsers = require(script.FFlagPioneerBlockedViewForIneligibleUsers),
	FFlagPioneerRejoinAfterLeave = require(script.FFlagPioneerRejoinAfterLeave),
	FFlagPioneerDeferPlayabilityDenialsToJoin = require(script.FFlagPioneerDeferPlayabilityDenialsToJoin),
	FFlagPioneerLeaveOnInExpFaeDownAge = require(script.FFlagPioneerLeaveOnInExpFaeDownAge),
	FFlagPioneerLeaveLogsOut = require(script.FFlagPioneerLeaveLogsOut),
	FFlagPioneerLandingSsoLaunchesApp = require(script.FFlagPioneerLandingSsoLaunchesApp),
	FFlagPioneerBackgroundFillsDeviceInsets = require(script.FFlagPioneerBackgroundFillsDeviceInsets),
	FFlagEnableAccountIneligibleLoginModal = require(script.FFlagEnableAccountIneligibleLoginModal),
	FFlagSkipAccountSwitchRelaunchForPioneerLogin = require(script.FFlagSkipAccountSwitchRelaunchForPioneerLogin),
	GetFStringPioneerLaunchPlaceId = require(script.GetFStringPioneerLaunchPlaceId),
	FFlagIntegrateTraversalHistoryInSideSheet = game:DefineFastFlag("IntegrateTraversalHistoryInSideSheet2", false),
	FFlagMoveTraversalButtonToSideSheet = game:DefineFastFlag("MoveTraversalButtonToSideSheet", false),
	FFlagUseAnimateScrollViewToSelectionHelper = game:DefineFastFlag("UseAnimateScrollViewToSelectionHelper", false),

	FFlagEnableWhatsNew = game:DefineFastFlag("EnableWhatsNew3", false),

	FFlagEnableInExperienceShop = require(script.FFlagEnableInExperienceShop),
	FFlagEnableMenuTrailingBadge = require(script.FFlagEnableMenuTrailingBadge),
	FFlagEnableCustomTextInMenuTrailingBadge = require(script.FFlagEnableCustomTextInMenuTrailingBadge),
	FFlagShowOfferBadge = require(script.FFlagShowOfferBadge),
	FFlagOfferNotifyOnGlobalIcon = require(script.FFlagOfferNotifyOnGlobalIcon),
	FFlagOfferNineDotActivityIndicator = require(script.FFlagOfferNineDotActivityIndicator),
	FFlagHideOfferNotificationsWhenShopEmpty = require(script.FFlagHideOfferNotificationsWhenShopEmpty),

	FFlagEnableNotificationsBuyModalSurface = game:DefineFastFlag("EnableNotificationsBuyModalSurface", false),
	EngineFeatureEnablePurchasePayload = game:GetEngineFeature("EnablePurchasePayload"),
	FFlagEnableBonusJwtInShop = require(script.FFlagEnableBonusJwtInShop),
	FFlagUseGetGamePassOwnershipApi = require(script.FFlagUseGetGamePassOwnershipApi),

	FFlagSkipBuyDelayForExperienceShop = game:DefineFastFlag("SkipBuyDelayForExperienceShop", false),
	FFlagHideHeaderForBuyRobuxInExperienceShop = game:DefineFastFlag("HideHeaderForBuyRobuxInExperienceShop", false),
	FFlagEnableBuyRobuxNextJS = game:DefineFastFlag("EnableBuyRobuxNextJS", false),
	FFlagBuyRobuxLatencyIxpEnabled = require(script.FFlagBuyRobuxLatencyIxpEnabled),
	FFlagEnableBuyRobuxSdui = game:DefineFastFlag("EnableBuyRobuxSdui", false),
	FFlagEnableBuyRobuxNewRouting = require(script.FFlagEnableBuyRobuxNewRouting),
	FFlagEnableBuyRobuxNewRoutingInExperience = game:DefineFastFlag("EnableBuyRobuxNewRoutingInExperience", false),
	FFlagBypassBuyRobuxSduiSupportForWebRouting = game:DefineFastFlag("BypassBuyRobuxSduiSupportForWebRouting", false),
	FStringPaymentsBuyRobuxLayer = game:DefineFastString("PaymentsBuyRobuxLayer", ""),

	UpsellSuggestionsAPIMaxPackages = game:DefineFastInt("UpsellSuggestionsAPIMaxPackagesV3", 1),
	FFlagEnableUpsellSuggestionsAnalyticsId = game:DefineFastFlag("EnableUpsellSuggestionsAnalyticsId", false),

	FFlagEnablePlayWithRewardComponent = require(script.FFlagEnablePlayWithRewardComponent),
	FFlagEnablePlayWithRewardNonPeekviewEdp = require(script.FFlagEnablePlayWithRewardNonPeekviewEdp),
	FFlagPlayWithRewardClearOnExperienceLeave = require(script.FFlagPlayWithRewardClearOnExperienceLeave),
	FFlagPlayWithRewardCoachmarkOverlayFix = game:DefineFastFlag("PlayWithRewardCoachmarkOverlayFix", false),
	FFlagEnableLargerLaunchAfterPurchasePlayIcon = game:DefineFastFlag(
		"EnableLargerLaunchAfterPurchasePlayIcon",
		false
	),
	FFlagUpdatePriceTelemetry = require(script.FFlagUpdateUnifiedPurchasePriceTelemetry),
	FFlagEnableReportingFlowForDevSubs = require(script.FFlagEnableReportingFlowForDevSubs),
	FFlagEnableReportingFlowForExperienceShop = game:DefineFastFlag("EnableReportingFlowForExperienceShop2", false),
	FFlagAbuseReportAttributes = require(script.FFlagAbuseReportAttributes),
	FFlagEnableMomentsCommentReporting = require(script.FFlagEnableMomentsCommentReporting),
	FFlagMomentsAvatarLookTryOn = game:DefineFastFlag("MomentsAvatarLookTryOn", false),
	FFlagMomentsAvatarRecommendationActions = game:DefineFastFlag("MomentsAvatarRecommendationActions", false),
	FFlagMomentsHideOfficialContentLabel = game:DefineFastFlag("MomentsHideOfficialContentLabel", false),
	FFlagAXEnableUnifiedLoggingAvatarMoment = game:DefineFastFlag("AXEnableUnifiedLoggingAvatarMoment2", false),
	FFlagEnableMomentsCommentBlocking = game:DefineFastFlag("EnableMomentsCommentBlocking", false),
	FFlagMomentsBlockingModalInOverlay = game:DefineFastFlag("MomentsBlockingModalInOverlay", false),
	FFlagMomentsCommentsListCountRefresh = game:DefineFastFlag("MomentsCommentsListCountRefresh", false),
	FFlagEnableUnifiedPurchaseFlowForDevSubs = require(script.FFlagEnableUnifiedPurchaseFlowForDevSubs),
	FFlagEnableDevProductPendingProductsLimitExceededInUnifiedPurchase = require(
		script.FFlagEnableDevProductPendingProductsLimitExceededInUnifiedPurchase
	),
	FFlagHideDevSubsPriceIfSubscribed = require(script.FFlagHideDevSubsPriceIfSubscribed),
	FFlagEnableDevSubsFastFollowFixes = require(script.FFlagEnableDevSubsFastFollowFixes),
	FFlagAddCursorProviderToPurchasePromptApp = require(script.FFlagAddCursorProviderToPurchasePromptApp),
	FFlagAXEnableInspectAndBuyBulkPurchase = require(script.FFlagAXEnableInspectAndBuyBulkPurchase),
	FFlagAXEnableTimedOptionsServerScript = require(script.FFlagAXEnableTimedOptionsServerScript),
	FIntBulkPurchaseThrottleLimit = require(script.FIntBulkPurchaseThrottleLimit),
	FIntBulkPurchaseRequestLimit = require(script.FIntBulkPurchaseRequestLimit),
	FFlagEnableInspectAndBuyV2RootFlag = require(script.FFlagEnableInspectAndBuyV2RootFlag),
	FFlagEnableSystemTrayModals = require(script.FFlagEnableSystemTrayModals),
	FFlagDebugAlwaysShowSystemTrayModal = require(script.FFlagDebugAlwaysShowSystemTrayModal),
	FFlagFilterOutShopOnlyItemsOnBulkPurchase = require(script.FFlagFilterOutShopOnlyItemsonBulkPurchase),
	FFlagSkipCompletionModalForMarketplace = require(script.FFlagSkipCompletionModalForMarketplace),
	FFlagUnifiedPurchaseSupportRefetchingLooksAfterUpsell = require(
		script.FFlagUnifiedPurchaseSupportRefetchingLooksAfterUpsell
	),
	FFlagUnifiedPurchaseFlowMarketplaceUIImprovements = require(
		script.FFlagUnifiedPurchaseFlowMarketplaceUIImprovements
	),
	FFlagLuaAppSupportDeviceSafeInsets = game:GetEngineFeature("DeviceSafeInsetsSupportLuaApp"),
	FFlagUnifiedPurchaseAddSkeleton = require(script.FFlagUnifiedPurchaseAddSkeleton),
	FFlagEnableFetchCartPricingDuringInExperience = require(script.FFlagEnableFetchCartPricingDuringInExperience),
	FFlagAXFetchCartPricingDuringInExperienceExposure = require(
		script.FFlagAXFetchCartPricingDuringInExperienceExposure
	),
	FStringAXFetchCartPricingDuringInExperienceLayerName = require(
		script.FStringAXFetchCartPricingDuringInExperienceLayerName
	),
	FFlagEnableInExperienceOfferExpiryBadge = require(script.FFlagEnableInExperienceOfferExpiryBadge),
	FFlagEnableMarketplacePurchaseDeepLinkAttribution = require(
		script.FFlagEnableMarketplacePurchaseDeepLinkAttribution
	),
	GetFFlagDiscountInfoForSubscriptionPurchaseModalLua = require(
		script.GetFFlagDiscountInfoForSubscriptionPurchaseModalLua
	),
	FFlagRemoveCentralOverlayScrimForUnifiedPurchaseModal = require(
		script.FFlagRemoveCentralOverlayScrimForUnifiedPurchaseModal
	),
	FFlagAXFixHomeAvatarsUnifiedPurchase = require(script.FFlagAXFixHomeAvatarsUnifiedPurchase),
	FFlagAXFixSplitPaneHomeTryOnReset = game:DefineFastFlag("AXFixSplitPaneHomeTryOnReset", false),
	FFlagAXDiscoveryItemPurchaseAttribution = require(script.FFlagAXDiscoveryItemPurchaseAttribution),
	FFlagAXOwnMarketplaceTryOnAction = require(script.FFlagAXOwnMarketplaceTryOnAction),
	FFlagAndroidPasswordSuggestionExperimentEnrollmentBypass = require(
		script.FFlagAndroidPasswordSuggestionExperimentEnrollmentBypass
	),
	FFlagMarketplaceOffersOptOutRoot = require(script.FFlagMarketplaceOffersOptOutRoot),
	FFlagPurchasePromptFetchCartPricingForLooks = require(script.FFlagPurchasePromptFetchCartPricingForLooks),
	FFlagOffersOnlyAffordableLock = require(script.FFlagOffersOnlyAffordableLock),
	FFlagPurchasePromptUnifiedEventsUseOfferAdjustedPrice = require(
		script.FFlagPurchasePromptUnifiedEventsUseOfferAdjustedPrice
	),
	FFlagAXSupportRentalPurchaseInUnifiedProductPurchaseFlow = require(
		script.FFlagAXSupportRentalPurchaseInUnifiedProductPurchaseFlow
	),
	FFlagLuaAppsEnablePromptVIPServerPurchase = require(script.FFlagLuaAppsEnablePromptVIPServerPurchase),
	FFlagEnableGetIsVipServerOwnerRemote = require(script.FFlagEnableGetIsVipServerOwnerRemote),
	FFlagLuaAppEnableNativePurchaseFinishedV2Signals = require(script.FFlagLuaAppEnableNativePurchaseFinishedV2Signals),
	FFlagEnableBlackbirdUpsellImpressionGating = require(script.FFlagEnableBlackbirdUpsellImpressionGating),
	FFlagBlackbirdUpsellGateResalePurchaseType = require(script.FFlagBlackbirdUpsellGateResalePurchaseType),
	FIntBlackbirdUpsellMinPriceForDiscountInclusive = require(script.FIntBlackbirdUpsellMinPriceForDiscountInclusive),
	FIntBlackbirdUpsellMaxPriceForDiscountInclusive = require(script.FIntBlackbirdUpsellMaxPriceForDiscountInclusive),
	FFlagEnableSubscriptionUpsellUnifiedPurchaseEventTelemetry = require(
		script.FFlagEnableSubscriptionUpsellUnifiedPurchaseEventTelemetry
	),
	FFlagAddOnRobloxSubscriptionUpsellSuccessCallbackToUnifiedPurchaseModal = require(
		script.FFlagAddOnRobloxSubscriptionUpsellSuccessCallbackToUnifiedPurchaseModal
	),
	FFlagPurchasePromptSubtitleForTimedOptions = require(script.FFlagPurchasePromptSubtitleForTimedOptions),
	FFlagPurchaseModalTimedOptionExtension = require(script.FFlagPurchaseModalTimedOptionExtension),
	FFlagIntegrateDiscountsWithEDP = require(script.FFlagIntegrateDiscountsWithEDP),
	FFlagAddPurchaseOptionForProvidingBalance = require(script.FFlagAddPurchaseOptionForProvidingBalance),
	FFlagUnifiedPurchasePassInProductInfoEDP = require(script.FFlagUnifiedPurchasePassInProductInfoEDP),
	FFlagAddPerformanceMetricsToUnifiedPurchaseModal = require(script.FFlagAddPerformanceMetricsToUnifiedPurchaseModal),
	FIntLegacyPurchaseFPSTrackingTimeout = game:DefineFastInt("FIntLegacyPurchaseFPSTrackingTimeout", 2),
	FFlagEnableNotificationsDeeplink = require(script.FFlagEnableNotificationsDeeplink),
	FIntTTIUnifiedPurchaseSamplingRate = game:DefineFastInt("TTIUnifiedPurchaseSamplingRate", 1),
	FFlagAddCenterDialogForUnifiedPurchaseModal = require(script.FFlagAddCenterDialogForUnifiedPurchaseModal),
	FFlagShipUnifiedPurchaseInExperience = require(script.FFlagShipUnifiedPurchaseInExperience),
	FFlagAddUnifiedPurchaseFlowTTIToEDP = game:DefineFastFlag("AddUnifiedPurchaseFlowTTIToEDP", false),
	FFlagShipUnifiedPurchaseFlowToPaidAccess = require(script.FFlagShipUnifiedPurchaseFlowToPaidAccess),
	FFlagFixInactiveChildStateForwarding = game:DefineFastFlag("FixInactiveChildStateForwarding", false),
	FFlagFixSelectionWithWebViews = game:DefineFastFlag("FixSelectionWithWebViews", false),
	FFlagAvatarJointUpgradeInUA = require(script.FFlagAvatarJointUpgradeInUA),

	FFlagLuaAppCompositionAlways = fFlagLuaAppCompositionAlways,
	FFlagLuaAppUseFrameBoundsImpressions = game:DefineFastFlag("LuaAppUseFrameBoundsImpressions", false),
	FFlagLuaAppUseScreenFillBoundsForFrameBoundsImpressions = game:DefineFastFlag(
		"LuaAppUseScreenFillBoundsForFrameBoundsImpressions",
		false
	),
	FFlagLuaAppCompositionAppChat = game:DefineFastFlag("LuaAppCompositionAppChat", false)
		or fFlagLuaAppCompositionAlways,

	FFlagLuaAppCompositionPlayerGrid = game:DefineFastFlag("LuaAppCompositionPlayerGrid", false)
		or fFlagLuaAppCompositionAlways,

	FFlagLuaAppCompositionLegacyLayout = game:DefineFastFlag("LuaAppCompositionLegacyLayout", false),
	FFlagLuaAppCompositionSearch = game:DefineFastFlag("LuaAppCompositionSearch", false),
	FFlagUnifiedPurchaseOptimizeTTIMarketplace = require(script.FFlagUnifiedPurchaseOptimizeTTIMarketplace),
	FFlagUseSignalsForAccountSecurityPrompt = fFlagUseSignalsForAccountSecurityPrompt,
	FFlagUseSignalsForSearchBar = fFlagUseSignalsForSearchBar,
	FFlagUseSignalsForAuthenticationStatus = fFlagUseSignalsForAuthenticationStatus,
	FFlagUseSignalsForGlobalContextMenuInset = fFlagUseSignalsForGlobalContextMenuInset,
	FFlagUseSignalsForCountryCode = fFlagUseSignalsForCountryCode,
	FFlagUseSignalsForSiteMessage = fFlagUseSignalsForSiteMessage,
	FFlagUseSignalsForStartup = fFlagUseSignalsForStartup,
	FFlagUseSignalsForScreenGuiBlur = fFlagUseSignalsForScreenGuiBlur,
	FFlagUseSignalsForGameInvitesStatus = fFlagUseSignalsForGameInvitesStatus,
	FFlagUseSignalsForIsLocalUserUnder13 = fFlagUseSignalsForIsLocalUserUnder13,
	FFlagUseSignalsForPlatform = fFlagUseSignalsForPlatform,
	FFlagUseSignalsForAppTopBanner = fFlagUseSignalsForAppTopBanner,
	FFlagUseSignalsForDeviceOrientation = fFlagUseSignalsForDeviceOrientation,
	FFlagUseSignalsForRobuxVirtualItem = fFlagUseSignalsForRobuxVirtualItem,
	FFlagUseNavigationSelectors = game:DefineFastFlag("UseNavigationSelectors", false),
	FFlagInlineRichTextUseWebViewService = require(script.FFlagInlineRichTextUseWebViewService),
	FFlagInlineRichTextSkipPlaintextEscape = require(script.FFlagInlineRichTextSkipPlaintextEscape),
	FFlagFixCrossExperienceVoiceExecutePrint = game:DefineFastFlag("FixCrossExperienceVoiceExecutePrint", false),

	FFlagEnableNewBackpack = require(script.FFlagEnableNewBackpack),
	FFlagBackpackResponsiveUnits = game:DefineFastFlag("BackpackResponsiveUnits", false),
	FFlagStudioDeviceSimVRSwitchFixes = game:DefineFastFlag("StudioDeviceSimVRSwitchFixes", false),
	FFlagEnableShareSheet = game:DefineFastFlag("EnableShareSheetForBuild", false),
	FFlagShowSwitchServerButton = require(script.FFlagShowSwitchServerButton),
	FFlagSideSheetOpenPeoplePage = require(script.FFlagSideSheetOpenPeoplePage),
	FFlagKeepSideSheetOpenBesideMenu = require(script.FFlagKeepSideSheetOpenBesideMenu),
	FFlagDeferPeoplePageContentsBesideSideSheet = game:DefineFastFlag("DeferPeoplePageContentsBesideSideSheet", false),

	FFlagEnableLoginV2Modalization = game:DefineFastFlag("EnableLoginV2Modalization19", false),
	FFlagLoginV2FullFlowDevOverride = game:DefineFastFlag("LoginV2FullFlowDevOverride", false),
	FFlagLoginV2ModalFocusNavigation = game:DefineFastFlag("LoginV2ModalFocusNavigation", false),
	FFlagLoginV2SubmitOnKeyboardReturn = game:DefineFastFlag("LoginV2SubmitOnKeyboardReturn", false),

	FFlagExternalIdentityAccessChallengeSupport = game:DefineFastFlag("ExternalIdentityAccessChallengeSupport", false),
	FFlagExternalIdentityEppPasskeyRequired = game:DefineFastFlag("ExternalIdentityEppPasskeyRequired", false),
	FFlagLuaAppSsoLinkCandidate = game:DefineFastFlag("LuaAppSsoLinkCandidate", false),

	FFlagAccountSwitcherFocusNavigation = game:DefineFastFlag("AccountSwitcherFocusNavigation", false),
	FFlagAccountSwitcherForceDarkAuthTheme = game:DefineFastFlag("AccountSwitcherForceDarkAuthTheme", false),
	FFlagEnableAccountSwitchSsoLogin = game:DefineFastFlag("EnableAccountSwitchSsoLogin", false),
	FFlagFixLoginV2AccountSwitchOverlaySoftLock = game:DefineFastFlag("FixLoginV2AccountSwitchOverlaySoftLock", false),
	FFlagRemoveUnusedConnectionStateRoduxSlice = require(script.FFlagRemoveUnusedConnectionStateRoduxSlice),
	FFlagRemoveUnusedFriendCountRoduxSlice = require(script.FFlagRemoveUnusedFriendCountRoduxSlice),
	FFlagRemoveUnusedSignUpInfoRoduxSlice = require(script.FFlagRemoveUnusedSignUpInfoRoduxSlice),
	FFlagRemoveUnusedUsersAsyncRoduxSlice = require(script.FFlagRemoveUnusedUsersAsyncRoduxSlice),

	FFlagEnableRobloxSubscriptionEventListener = require(script.FFlagEnableRobloxSubscriptionEventListener),
	FFlagSduiSubscriptionCellPostPurchaseSync = game:DefineFastFlag("SduiSubscriptionCellPostPurchaseSync", false),
	FFlagSubscriptionPurchaseModalLiveStatus = game:DefineFastFlag("SubscriptionPurchaseModalLiveStatus", false),
	FFlagAppIconSelectionPage = customAppIconStorageKey,
	FFlagSubscriptionSheetCampaignLocalizations = require(script.FFlagSubscriptionSheetCampaignLocalizations),

	FFlagRobloxSubscriptionOnboardingSheet = game:DefineFastFlag("RobloxSubscriptionOnboardingSheet2", false)
		and require(script.FFlagSubscriptionSheetCampaignLocalizations),
	FFlagRobloxSubscriptionOnboardingSnackbar = game:DefineFastFlag("RobloxSubscriptionOnboardingSnackbar", false),

	FFlagPlusSubscribeDeepLinkIncludeUpgrades = game:DefineFastFlag("PlusSubscribeDeepLinkIncludeUpgrades2", false)
		and require(script.FFlagPlusMembershipConfigChangeCheck),
	FFlagPlusMembershipConfigChangeCheck = require(script.FFlagPlusMembershipConfigChangeCheck),
	FFlagOnboardingSheetLayout = game:DefineFastFlag("OnboardingSheetLayout", false),
	FFlagOnboardingSheetCompactHero = game:DefineFastFlag("OnboardingSheetCompactHero", false),

	FFlagReplaceMissingDesignTokens = require(script.FFlagReplaceMissingDesignTokens),

	FFlagEnableCoreContentAccountType = require(script.FFlagEnableCoreContentAccountType),
	FFlagMomentsRespectAccountTheme = game:DefineFastFlag("MomentsRespectAccountTheme", false),
	FFlagSubscriptionPurchaseFollowsAppTheme = game:DefineFastFlag("SubscriptionPurchaseFollowsAppTheme", false),
	FFlagSeedAccountThemeFromDisk = game:DefineFastFlag("SeedAccountThemeFromDisk", false)
		and game:GetEngineFeature("UserIdToAccountThemeMapKeyAvailable"),
	FFlagAppThemeChristmas2026 = require(script.FFlagAppThemeChristmas2026),
	FFlagAppThemeChristmas2026ForAll = require(script.FFlagAppThemeChristmas2026ForAll),
	FFlagMomentsDarkAppNavBar = game:DefineFastFlag("MomentsDarkAppNavBar", false),
	FFlagAppNavBarPerItemThemeOverride = fFlagAppNavBarPerItemThemeOverride,
	FFlagAmpV2WizardParentModeNavTheme = fFlagAmpV2WizardParentModeNavTheme,
	FFlagEnableCoreContentThemeVRScene = game:DefineFastFlag("EnableCoreContentThemeVRScene", false),
	FFlagEnableFlyoutUncheckedBadge = require(script.FFlagEnableFlyoutUncheckedBadge),
	FFlagEnableNonFlyoutUncheckedBadge = require(script.FFlagEnableNonFlyoutUncheckedBadge),
	FFlagFlyoutFilterWebViewsAndBrowserLinks = game:DefineFastFlag("FlyoutFilterWebViewsAndBrowserLinks", false),
	FFlagFlyoutKeepSwitchAccountBottomButton = game:DefineFastFlag("FlyoutKeepSwitchAccountBottomButton", false),
	FFlagFlyoutSidePanelUseProfileFrameThumbnail = require(script.FFlagFlyoutSidePanelUseProfileFrameThumbnail),
	FFlagEnableChartsInFlyout = require(script.FFlagEnableChartsInFlyout),
	GetFFlagKeepDarkThemeOverrideWhenLoggedOut = require(script.GetFFlagKeepDarkThemeOverrideWhenLoggedOut),
	FFlagUseDefaultOverrideColorsFor10ftModels = game:DefineFastFlag("UseDefaultOverrideColorsFor10ftModels", false),
	FFlagDeviceLevelThemeRespectForceTheme = game:DefineFastFlag("DeviceLevelThemeRespectForceTheme", false),

	GetFFlagEnablePlatformRestrictedEventReceiver = require(script.GetFFlagEnablePlatformRestrictedEventReceiver),
	GetFFlagFixPlatformRestrictedHomeClobber = require(script.GetFFlagFixPlatformRestrictedHomeClobber),
	GetFFlagLuaAppPlatformRestrictionVPC = require(script.GetFFlagLuaAppPlatformRestrictionVPC),
	FFlagLuaAppBirthdayComplianceGate = require(script.FFlagLuaAppBirthdayComplianceGate),

	FFlagSocialCarouselShareQREnabled = require(script.FFlagSocialCarouselShareQREnabled),
	FFlagSocialCarouselShareQRBackToAddFriends = require(script.FFlagSocialCarouselShareQRBackToAddFriends),
	FFlagPresenceLocationType = require(script.FFlagPresenceLocationType),
	FFlagSocialCarouselBuildPresence = require(script.FFlagSocialCarouselBuildPresence),
	FFlagCoplayHistoryGameJoinCard = require(script.FFlagCoplayHistoryGameJoinCard),
	FFlagBuildTabUsesCanViewBuild = require(script.FFlagBuildTabUsesCanViewBuild),

	FFlagAppDebugPanel = require(script.FFlagAppDebugPanel),
	FFlagAppDebugTagAnnotation = require(script.FFlagAppDebugTagAnnotation),

	FFlagAppNavMyStatsTab = game:DefineFastFlag("AppNavMyStatsTab3", false),
	FFlagEnableBuildTabOverride = game:DefineFastFlag("EnableBuildTabOverride", false),
	FFlagBuildAgentAdCampaignCard = game:DefineFastFlag("BuildAgentAdCampaignCard4", false),
	FFlagBuildFTUXChipInfiniteScroll = game:DefineFastFlag("BuildFTUXChipInfiniteScroll", false),
	FFlagBuildAgentAdCampaignRefreshEligibility = game:DefineFastFlag("BuildAgentAdCampaignRefreshEligibility", false),
	FFlagBuildAgentAdCampaignToolCallStatusFallback = game:DefineFastFlag(
		"BuildAgentAdCampaignToolCallStatusFallback",
		false
	),
	FFlagBuildAdsFundedNotCreatedError = game:DefineFastFlag("BuildAdsFundedNotCreatedError", false),
	FFlagBuildExperienceLibrary = game:DefineFastFlag("BuildExperienceLibrary5", false)
		and game:GetEngineFeature("IsTeamCreateViewerEnabled"),
	FFlagBuildExperienceWorldJoystick = game:DefineFastFlag("BuildExperienceWorldJoystick", false),
	FFlagBuildExperienceLibraryAppTheme = game:DefineFastFlag("BuildExperienceLibraryAppTheme", false),
	FFlagBuildExperienceHideNavBarOnSubPages = game:DefineFastFlag("BuildExperienceHideNavBarOnSubPages", false),
	FFlagConnectionRelaunchBuildPlaytest = game:DefineFastFlag("ConnectionRelaunchBuildPlaytest", false),
	FFlagEnableBuildAdPromotion = fFlagEnableBuildAdPromotion,
	FFlagBuildAdUpsell = buildAppStorageKey,
	FFlagBuildAdsNotificationRouting = game:DefineFastFlag("BuildAdsNotificationRouting", false) and buildAppStorageKey,
	FFlagBuildExperienceAnalytics = game:DefineFastFlag("BuildExperienceAnalytics", false),
	FFlagBuildExperienceUnreadService = fFlagBuildExperienceUnreadService,
	FFlagBuildExperienceUnreadDotPolish = game:DefineFastFlag("BuildExperienceUnreadDotPolish", false)
		and fFlagBuildExperienceUnreadService,

	FFlagBuildExperienceSuggestedContentRating = game:DefineFastFlag("BuildExperienceSuggestedContentRating", false),

	FFlagBuildExperienceUnreadMetrics = game:DefineFastFlag("BuildExperienceUnreadMetrics", false)
		and fFlagBuildExperienceUnreadService,

	FFlagBuildComingSoon = fFlagBuildComingSoon,
	FFlagBuildNewUserWithDotOnBuildTab = game:DefineFastFlag("BuildNewUserWithDotOnBuildTab", false)
		and fFlagBuildComingSoon
		and game:GetEngineFeature("BuildAppStorageKey"),
	FFlagBuildExperienceAdvancedPreviewSpecs = game:DefineFastFlag("BuildExperienceAdvancedPreviewSpecs", false),
	FFlagBuildExperienceManageGamePass = game:DefineFastFlag("BuildExperienceManageGamePass", false),
	FFlagBuildExperienceGamePassRemoveFromInventory = game:DefineFastFlag(
		"BuildExperienceGamePassRemoveFromInventory",
		false
	),
	FFlagBuildExperienceManageSubscription = game:DefineFastFlag("BuildExperienceManageSubscription", false),
	FFlagBuildExperienceManageMonetizationTool = game:DefineFastFlag("BuildExperienceManageMonetizationTool", false),
	FFlagBuildExperienceInGameCaptureToChat = game:DefineFastFlag("BuildExperienceInGameCaptureToChat", false),
	FFlagBuildExperienceInGameShell = fFlagBuildExperienceInGameShell,
	FFlagBuildExperienceInGameShellComposer = game:DefineFastFlag("BuildExperienceInGameShellComposer", false)
		and fFlagBuildExperienceInGameShell,

	FFlagBuildExperienceInstanceSelection = game:DefineFastFlag("BuildExperienceInstanceSelection", false),
	FFlagBuildExperienceRemoveDevProductPriceCap = game:DefineFastFlag(
		"BuildExperienceRemoveDevProductPriceCap",
		false
	),
	FFlagComposerHeader = game:DefineFastFlag("ComposerHeader", false),
	FFlagBuildExperiencePromptFailureTelemetry = game:DefineFastFlag("BuildExperiencePromptFailureTelemetry2", false),
	FFlagBuildExperienceHistoryPollTelemetry = game:DefineFastFlag("BuildExperienceHistoryPollTelemetry", false),

	FFlagAppBloxComposerLatestReturnHandler = game:DefineFastFlag("AppBloxComposerLatestReturnHandler", false),
	FFlagBuildWithGroups = game:DefineFastFlag("BuildWithGroups3", false),
	FFlagMyStatsMediaSelector = game:DefineFastFlag("MyStatsMediaSelector3", false),

	FFlagAndroidTVExitWithB = game:DefineFastFlag("AndroidTVExitWithB2", false)
		and game:GetEngineFeature("PTFBackButtonAlwaysAsButtonB"),

	FFlagEnableMeTabProfile = fFlagEnableMeTabProfile,
	FFlagEnableMeTabMarketplaceNav = fFlagEnableMeTabMarketplaceNav,
	FFlagRenameAvatarToMe = game:DefineFastFlag("RenameAvatarToMe", false),
	FFlagEnableBottomNavOnMarketplace = game:DefineFastFlag("EnableBottomNavOnMarketplace_v3", false)
		or fFlagEnableMeTabMarketplaceNav,

	FFlagStackedBottomNavMarketplaceCTA = game:DefineFastFlag("StackedBottomNavMarketplaceCTA", false)
		or fFlagEnableMeTabMarketplaceNav,

	FFlagRemoveBottomNavOnLookDetails = game:DefineFastFlag("RemoveBottomNavOnLookDetails", false),
	FFlagAXHideBottomNavForEditProfileImage = game:DefineFastFlag("AXHideBottomNavForEditProfileImage", false),
	FFlagIncreaseMarketplaceContentHeight = game:DefineFastFlag("IncreaseMarketplaceContentHeight", false)
		or fFlagEnableMeTabMarketplaceNav,

	FFlagIncreaseLoadingScreenOrder = require(script.FFlagIncreaseLoadingScreenOrder),
	FFlagEnableLuaAppsFollowUserId = require(script.FFlagEnableLuaAppsFollowUserId),
	FIntAutoJoinNewServerTimeMs = require(script.FIntAutoJoinNewServerTimeMs),
	FIntLoadingScreenQueuedStateButtonClickThrottleHundredthsPercent = require(
		script.FIntLoadingScreenQueuedStateButtonClickThrottleHundredthsPercent
	),
	FFlagFlyoutNavigationInMarketplace = game:DefineFastFlag("FlyoutNavigationInMarketplace", false)
		or fFlagEnableMeTabMarketplaceNav,

	FFlagLuaAppSduiStreamingFirstDataTiming = require(script.FFlagLuaAppSduiStreamingFirstDataTiming),
	FFlagMediaGalleryVideoVisiblePercent = game:DefineFastFlag("MediaGalleryVideoVisiblePercent", false),
	FFlagSduiApiStoreUpdateInputData = game:DefineFastFlag("SduiApiStoreUpdateInputData", false),
	FFlagSduiEdpTemplatePrewarm = fFlagSduiEdpTemplatePrewarm,
	FFlagSduiLaunchTemplatePrewarm = fFlagSduiLaunchTemplatePrewarm,
	FFlagSduiExtendedCapabilitiesPrompts = fFlagSduiExtendedCapabilitiesPrompts,
	FFlagSduiSrpShowNavOnNewSearch = game:DefineFastFlag("SduiSrpShowNavOnNewSearch", false),
	FFlagAXEnableProfileTab = game:DefineFastFlag("AXEnableProfileTab_1", false) or fFlagEnableMeTabProfile,
	FFlagAXSaveManagerOutsideAX = require(script.FFlagAXSaveManagerOutsideAX),
	FFlagAXPPEReturnToEntrySurface = game:DefineFastFlag("AXPPEReturnToEntrySurface", false),
	FFlagProfileMomentsFeedRootRoute = fFlagProfileMomentsFeedRootRoute,
	FFlagProfileMomentsFeedAboveSplitPane = game:DefineFastFlag("ProfileMomentsFeedAboveSplitPane", false)
		and fFlagEnableSplitPane
		and fFlagProfileMomentsFeedRootRoute
		and not fFlagProfileRenderAvatarMoments,
	FFlagCoreUiMigrateUIBloxToFoundation = require(script.FFlagCoreUiMigrateUIBloxToFoundation),

	FFlagTiltLoadingScreenDismissOnLoaded = game:DefineFastFlag("TiltLoadingScreenDismissOnLoaded", false),
	FFlagLoadingScreenSharedUniverseId = game:DefineFastFlag("LoadingScreenSharedUniverseId", false),
	FFlagEnableTiltLoadingScreen = require(script.FFlagEnableTiltLoadingScreen),
	FFlagTTIEventStreamPlaySessionContext = require(script.FFlagTTIEventStreamPlaySessionContext),
	FFlagLoadingScreenMilestones = game:DefineFastFlag("LoadingScreenMilestones2", false),
	FFlagLoadingScreenControlMilestones = game:DefineFastFlag("LoadingScreenControlMilestones", false),
	FFlagLoadingScreenRatingBadge = game:DefineFastFlag("LoadingScreenRatingBadge", false),
	FFlagTiltLoadingScreenConsoleHints = require(script.FFlagTiltLoadingScreenConsoleHints),
	FFlagTiltLoadingScreenEnterExitHold = require(script.FFlagTiltLoadingScreenEnterExitHold),
	FFlagTiltLoadingScreenNoRootCanvasGroup = require(script.FFlagTiltLoadingScreenNoRootCanvasGroup),

	FFlagLuaAppEnableInExperienceDataModelStreamStarter = require(
		script.FFlagLuaAppEnableInExperienceDataModelStreamStarter
	),

	FFlagEnablePinnedShortcutsOnHomeScreenLua = game:DefineFastFlag("EnablePinnedShortcutsOnHomeScreenLua2", false),
	FFlagSduiPinShortcutAction = game:DefineFastFlag("SduiPinShortcutAction", false),
	FFlagEdpPinnedShortcutsLogExposure = game:DefineFastFlag("EdpPinnedShortcutsLogExposure", false),
	FStringEdpPinnedShortcutsIxpLayer = game:DefineFastString(
		"EdpPinnedShortcutsIxpLayer",
		"Social.ExperienceDetailsContextualMenu"
	),
	FFlagSduiOpenIncomingTransferUpsellAction = game:DefineFastFlag("SduiOpenIncomingTransferUpsellAction", false),
	FFlagSduiResetHoverOnExperienceLaunch = game:DefineFastFlag("SduiResetHoverOnExperienceLaunch", false),
	FFlagResetHoverTileOnGameLeave = game:DefineFastFlag("ResetHoverTileOnGameLeave", false),
	FFlagAXFixBottomNavCTAHeight = game:DefineFastFlag("AXFixBottomNavCTAHeight", false),
	FFlagSignalsRegistryOwnedFanout = fFlagSignalsRegistryOwnedFanout,
	FFlagUnifyConsoleSettingsPage = game:DefineFastFlag("UnifyConsoleSettingsPage9", false),
	FFlagFixDoubleBackNav = game:DefineFastFlag("FixDoubleBackNav", false),
	FFlagEnableFocusNavTelemetry = game:DefineFastFlag("EnableFocusNavTelemetry", false),
	FFlagEnableSettingsTelemetry = game:DefineFastFlag("EnableSettingsTelemetry", false),
	FFlagDeferInExperienceRbxmDownload = game:GetEngineFeature("DeferInExperienceRbxmDownload"),
	FFlagEnableDeferredAssetManagerService = game:GetEngineFeature("EnableDeferredAssetManagerService"),
	FFlagCustomTitleBarM1Enabled = game:GetEngineFeature("CustomTitleBarM1Enabled"),
	FFlagAddSDUIEditProfileFramesAction = game:DefineFastFlag("AddSDUIEditProfileFramesAction", false),
	FFlagLuaSupportMicroGamepadPreferredInput = game:DefineFastFlag("LuaSupportMicroGamepadPreferredInput", false),
	FFlagPinShortcutEnableOnCompleteCallback = game:GetEngineFeature("PinShortcutEnableOnCompleteCallback"),
	FFlagAddPinExperienceTargetDestinationGUACPolicy = game:DefineFastFlag(
		"AddPinExperienceTargetDestinationGUACPolicy",
		false
	),
	FFlagEnableGameJoinEarlyAccess = game:DefineFastFlag("EnableGameJoinEarlyAccess", false),
	FFlagEnablePlusReferralDashboard = require(script.FFlagEnablePlusReferralDashboard),
	FFlagEnablePlusReferralFlyoutEntry = require(script.FFlagEnablePlusReferralFlyoutEntry),
	FFlagEnablePlusReferralDashboardDeepLink = require(script.FFlagEnablePlusReferralDashboardDeepLink),
	FFlagEnableTimespentAuditPage = game:DefineFastFlag("EnableTimespentAuditPage", false),

	FFlagEnableNonCollectiblePurchaseCountersLua = game:DefineFastFlag(
		"EnableNonCollectiblePurchaseCountersLua",
		false
	),
	FFlagEnablePlusReferralLandingSheet = require(script.FFlagEnablePlusReferralLandingSheet),
	FFlagEnablePlusReferralRecipientFlyoutEntry = require(script.FFlagEnablePlusReferralRecipientFlyoutEntry),
	FIntPlusReferralRewardRobux = require(script.FIntPlusReferralRewardRobux),
	FFlagEnablePlusReferralEntrypointTelemetry = require(script.FFlagEnablePlusReferralEntrypointTelemetry),
	FFlagFixPlusReferralButtonLayout = require(script.FFlagFixPlusReferralButtonLayout),
	FFlagEnableCommunitiesHttpDeepLink = game:DefineFastFlag("EnableCommunitiesHttpDeepLink2", false)
		and game:GetEngineFeature("ExternalOriginOnlyUrlRegistration"),
	FFlagEnablePlusWebviewDeepLink = require(script.FFlagEnablePlusWebviewDeepLink),
	FFlagResponsiveUnitsDeprecateTenFoot = game:DefineFastFlag("ResponsiveUnitsDeprecateTenFoot", false),
	FFlagSpawnEffectFirstTimeTooltip = require(script.FFlagSpawnEffectFirstTimeTooltip),
	FFlagHomeFriendNamesUseUserProfileHydration = require(script.FFlagHomeFriendNamesUseUserProfileHydration),
	FFlagAppChatEnableReactions = game:DefineFastFlag("AppChatEnableReactions", false),
	FFlagGameInviteInExpJoinCta3 = game:DefineFastFlag("GameInviteInExpJoinCta3", false),
	FFlagGameInviteEnableJoinForPioneer = game:DefineFastFlag("GameInviteEnableJoinForPioneer", false),
	FFlagGameInviteHidePresenceOnLegacyList = game:DefineFastFlag("GameInviteHidePresenceOnLegacyList", false),
	FFlagGameInviteLegacyListJoin = game:DefineFastFlag("GameInviteLegacyListJoin", false),
	FFlagInviteFriendsListAddEmptyState = game:DefineFastFlag("InviteFriendsListAddEmptyState", false),
	FFlagPioneerHideOtherGameInvites = game:DefineFastFlag("PioneerHideOtherGameInvites", false),
	FFlagPioneerHideOnlinePresenceToast = game:DefineFastFlag("PioneerHideOnlinePresenceToast", false),
	FFlagAllowGrayUnsupportedFeatures = game:DefineFastFlag("AllowGrayUnsupportedFeatures", false),
	FFlagNavigationCallbackParam = game:DefineFastFlag("NavigationCallbackParam", false),
	FFlagUseUIOverlayForCloudPlay = game:DefineFastFlag("UseUIOverlayForCloudPlay", false),
	FFlagLandingPageConsoleButtonVariants = game:DefineFastFlag("LandingPageConsoleButtonVariants", false),
	FFlagFriendsDeepLinkInitialFilter = require(script.FFlagFriendsDeepLinkInitialFilter),
	FFlagAppCompositionContainerWidth = game:DefineFastFlag("AppCompositionContainerWidth", false),
	FFlagAgeVerificationFocusNav = game:DefineFastFlag("AgeVerificationFocusNav", false),
	FFlagFriendsDeepLinkScrollToCandidates = require(script.FFlagFriendsDeepLinkScrollToCandidates),
	FFlagFriendsDeepLinkUseConnectionsHub = require(script.FFlagFriendsDeepLinkUseConnectionsHub),
	FFlagFriendsLandingRefreshKeepsFilter = game:DefineFastFlag("FriendsLandingRefreshKeepsFilter", false),
	FFlagAlignSideSheetWindowCloseRight = game:DefineFastFlag("AlignSideSheetWindowCloseRight", false),

	FFlagRecycledInlineLayoutLinkedText = game:DefineFastFlag("RecycledInlineLayoutLinkedText", false),
	FFlagFlyoutMediumBottomActionButtons = game:DefineFastFlag("FlyoutMediumBottomActionButtons", false),
	FFlagThemeAssetsFromTokens = game:DefineFastFlag("ThemeAssetsFromTokens", false),
	FFlagAccountSettingsQrDialogFocusNavigation = require(script.FFlagAccountSettingsQrDialogFocusNavigation),
	FFlagEnableExperienceInviteCard = game:DefineFastFlag("EnableExperienceInviteCard", false),
	FFlagEnableExperienceInviteCardJoinAnalytics = game:DefineFastFlag(
		"EnableExperienceInviteCardJoinAnalytics",
		false
	),
	FFlagGameJoinRatingContextParams = require(script.FFlagGameJoinRatingContextParams),
	FFlagUAFocusEntryArrowsOnly = game:DefineFastFlag("UAFocusEntryArrowsOnly", false),
	FFlagLuaAppPlayButtonShowedMaturityRating = game:DefineFastFlag("LuaAppPlayButtonShowedMaturityRating2", false),
	FFlagEnableParentalControlsBarChart = game:DefineFastFlag("EnableParentalControlsBarChart", false),
	FFlagLuaProfileWebParity = game:DefineFastFlag("LuaProfileWebParity_DEV", false),
	FFlagEnablePartyInvitePromptToast = game:DefineFastFlag("EnablePartyInvitePromptToast", false),
}