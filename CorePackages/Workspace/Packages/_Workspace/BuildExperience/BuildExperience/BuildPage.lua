local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local FFlagBuildExperienceModelPicker = require(BuildExperience.Flags.FFlagBuildExperienceModelPicker)
local prepareBuildModelSelectionTarget = require(BuildExperience.Chat.prepareBuildModelSelectionTarget)
local GetBuildModelSelectionStore = require(BuildExperience.Stores.GetBuildModelSelectionStore)

local Foundation = require(parent.Foundation)
local Navigation = require(parent.Navigation)
local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)
local SharedFlags = require(parent.SharedFlags)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local FullscreenPageWithSafeArea = require(parent.AppBlox).FullscreenPageWithSafeArea
local Loading = Foundation.Loading
local OverlayProvider = Foundation.OverlayProvider
local View = Foundation.View
local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local useNavigationFocus = Navigation.useNavigationFocus

local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local InputSize = Foundation.Enums.InputSize
local SignalsReact = require(parent.SignalsReact)
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore
local BuildPageHeader = require(script.Parent.Components.BuildPageHeader.BuildPageHeader)
local BuildChatPage = require(script.Parent.Components.BuildChatPage.BuildChatPage)
local ChatSheet = require(script.Parent.Components.ChatSheet.ChatSheet)
local FFlagBuildExperienceLibrary = SharedFlags.FFlagBuildExperienceLibrary
local openLibrary = require(script.Parent.utils.openLibrary)
local SearchPageContainer = require(script.Parent.Components.SearchPage.SearchPageContainer)
local SearchEmptyState = require(script.Parent.Components.SearchEmptyState.SearchEmptyState)
local SubagentStatus = require(script.Parent.Components.SubagentStatus)
local MyCreationsTab = require(script.Parent.Components.MyCreationsTab.MyCreationsTab)
local ExperienceResultsList = require(script.Parent.Components.MyCreationsTab.ExperienceResultsList)

local ExperienceResultsLoadingSkeleton = require(script.Parent.Components.MyCreationsTab.ExperienceResultsLoadingSkeleton)
local useMyCreationsResults = require(script.Parent.Components.MyCreationsTab.useMyCreationsResults)
local BuildOverflowMenuScreens = require(script.Parent.Components.BuildPillMenu.BuildOverflowMenuScreens)
local FFlagBuildExperienceMonetizationNativeUI = require(script.Parent.Flags.FFlagBuildExperienceMonetizationNativeUI)
local OverflowMenuPageShell = require(script.Parent.Components.BuildPillMenu.OverflowMenuPageShell)
local PrivateInvitesPickerHost = require(script.Parent.Components.PrivateInvitesPicker.PrivateInvitesPickerHost)
local CreatorCreditPageContainer = require(script.Parent.Components.CreatorCreditSheet.CreatorCreditPageContainer)

local CreatorCreditBalanceChipContainer = require(script.Parent.Components.CreatorCreditSheet.CreatorCreditBalanceChip.CreatorCreditBalanceChipContainer)
local AdsStatsView = require(script.Parent.Components.Ads.AdsStatsView)
local useAdsStatsPageViewModel = require(script.Parent.Components.Ads.useAdsStatsPageViewModel)
local AdsManagerMenuButton = require(script.Parent.Components.Ads.AdsManagerMenuButton)
local AdCampaignCreatedToast = require(script.Parent.Components.Ads.AdCampaignCreatedToast)

require(script.Parent.Chat.chatTypes)
local useSessionSummary = require(script.Parent.Chat.useSessionSummary)
local useScrollPerformanceTracker = require(script.Parent.Telemetry.useScrollPerformanceTracker)

local snapPoints = { 0.5, 1 }
local FFlagBuildAdUpsell = require(script.Parent.Flags.FFlagBuildAdUpsell)

local FFlagBuildExperienceSuggestedContentRating = require(script.Parent.Flags.FFlagBuildExperienceSuggestedContentRating)
local FFlagBuildInspirationTab = require(script.Parent.Flags.FFlagBuildInspirationTab)
local FFlagBuildChatCardCarousel = require(script.Parent.Flags.FFlagBuildChatCardCarousel)
local FFlagEnableBuildAdPromotion = require(script.Parent.Flags.FFlagEnableBuildAdPromotion)

require(script.Parent.Stores.GetBuildOverflowMenuStore.createBuildOverflowMenuStore)
local GetBuildExperienceRefreshStore = require(script.Parent.Stores.GetBuildExperienceRefreshStore)
local GetSearchQueryStore = require(script.Parent.Stores.GetSearchQueryStore)
require(script.Parent.Stores.GetSearchQueryStore.createSearchQueryStore)
local BuildNavigationParams = require(script.Parent.utils.BuildNavigationParams)
local resumeBuildChat = require(script.Parent.utils.resumeBuildChat)
local useBuildPageLayout = require(script.Parent.utils.useBuildPageLayout)
local useManageBuildNavBarVisibility = require(script.Parent.utils.useManageBuildNavBarVisibility)
local useOnScreenKeyboardVisible = require(script.Parent.utils.useOnScreenKeyboardVisible)
local FFlagBuildPublishNavigationSheet = require(script.Parent.Flags.FFlagBuildPublishNavigationSheet)
local FFlagBuildPublishSheetReturnOnBack = require(script.Parent.Flags.FFlagBuildPublishSheetReturnOnBack)
local FFlagBuildExperiencePrivateInvites = require(script.Parent.Flags.FFlagBuildExperiencePrivateInvites)
local FFlagBuildExperienceEventContextTelemetry = require(script.Parent.Flags.FFlagBuildExperienceEventContextTelemetry)
local FFlagBuildExperienceFTUXLandingCard = require(script.Parent.Flags.FFlagBuildExperienceFTUXLandingCard)
local GetBuildUserHistoryStore = require(script.Parent.Stores.GetBuildUserHistoryStore)

local FFlagBuildExperienceMyCreationsLongPressMenu = require(script.Parent.Flags.FFlagBuildExperienceMyCreationsLongPressMenu)
local FFlagBuildExperiencePreviewsTab = require(script.Parent.Flags.FFlagBuildExperiencePreviewsTab)
local FFlagBuildExperienceStepList = require(script.Parent.Flags.FFlagBuildExperienceStepList)
local FFlagBuildUpdatedSearchUXForGA = require(script.Parent.Flags.FFlagBuildUpdatedSearchUXForGA)

local GetBuildHomeTabStore =
	if FFlagBuildExperiencePreviewsTab then require(script.Parent.Stores.GetBuildHomeTabStore) else nil

local useThemeBackground = require(parent.ThemeBackground).useThemeBackground
local FFlagBuildWithGroups = require(script.Parent.Flags.FFlagBuildWithGroups)

local BuildHomeTabsContainer = if FFlagBuildExperiencePreviewsTab
	then require(script.Parent.Components.BuildHomeTabs.BuildHomeTabsContainer)
	else nil

local BUILD_HOME_TAB = if FFlagBuildInspirationTab
	then require(script.Parent.Stores.GetBuildHomeTabStore.createBuildHomeTabStore).BUILD_HOME_TAB
	else nil

local BuildInspirationConstants
if FFlagBuildInspirationTab then
	BuildInspirationConstants = require(script.Parent.Inspiration.BuildInspirationConstants)
end

local BuildInspirationSeeMorePage =
	if FFlagBuildInspirationTab then require(script.Parent.Inspiration.BuildInspirationSeeMorePage) else nil

local registerBuildSduiActions =
	if FFlagBuildInspirationTab then require(script.Parent.registerBuildSduiActions) else nil

local FFlagEnableBuildTabOverride = SharedFlags.FFlagEnableBuildTabOverride
local FFlagBuildExperienceHomeTelemetry = require(script.Parent.Flags.FFlagBuildExperienceHomeTelemetry)
local FFlagBuildExperienceAnalytics = SharedFlags.FFlagBuildExperienceAnalytics
local FFlagBuildExperienceHideNavBarOnSubPages = SharedFlags.FFlagBuildExperienceHideNavBarOnSubPages
local FFlagBuildExperienceChatOpenTelemetry = require(script.Parent.Flags.FFlagBuildExperienceChatOpenTelemetry)
local FFlagBuildExperienceChatOpenId = require(script.Parent.Flags.FFlagBuildExperienceChatOpenId)
local FFlagBuildExperiencePageImpressions = require(script.Parent.Flags.FFlagBuildExperiencePageImpressions)
local useBuildPageImpression = require(BuildExperience.Telemetry.useBuildPageImpression)
local getCreatorCreditUsageImpressionParameters = require(BuildExperience.Telemetry.getCreatorCreditUsageImpressionParameters)
local FFlagBuildExperienceAdsAndRobuxTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceAdsAndRobuxTelemetry)
local FFlagBuildExperienceComposerDictation = require(BuildExperience.Flags.FFlagBuildExperienceComposerDictation)
local GetAdsCampaignDeepLinkStore = require(BuildExperience.Stores.GetAdsCampaignDeepLinkStore)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local FFlagBuildExperienceUnreadMetrics = require(BuildExperience.Flags.FFlagBuildExperienceUnreadMetrics)
local v = FFlagBuildAdUpsell or FFlagBuildExperienceMonetizationNativeUI
local flag = not FFlagEnableBuildTabOverride
local BuildEligibilityDialog = require(script.Parent.Components.BuildEligibilityDialog)
local useBuildPageEligibility = require(script.Parent.useBuildPageEligibility)
local BuildComingSoonView = require(script.Parent.Components.BuildComingSoon.BuildComingSoonView)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local FFlagBuildComingSoon = require(script.Parent.Flags.FFlagBuildComingSoon)

local PublishSheetController = if FFlagBuildPublishNavigationSheet
	then require(script.Parent.Components.PublishSheet.PublishSheetController)
	else nil

local useTTINavigationTracking = require(parent.TTINavigationTracking).useTTINavigationTracking

if FFlagBuildExperienceUnreadMetrics then
	require(BuildExperience.Telemetry.registerUnreadStoreReporter)()
end

local v2 = CreatorAgentChat.FFlagBuildExperienceGameListLiveHeader and FFlagBuildExperienceStepList

local v3 = {
	BuildHome = BuildNavigationParams.BUILD_HOME_SCREEN,
	BuildChat = BuildNavigationParams.BUILD_CHAT_SCREEN,
	BuildSearch = "BuildSearch",
	BuildAgents = "BuildAgents",
	BuildAgentDetails = "BuildAgentDetails",
	BuildCreatorCredit = "BuildCreatorCredit",
	BuildGetUsers = "BuildGetUsers",
	BuildInspirationSeeMore = if FFlagBuildInspirationTab then BuildInspirationConstants.SeeMoreScreen else nil,
}

local function shouldShowSearchEmptyState(draftQuery: string, results) -- 2 equivalent calls inferred from this helper
	return draftQuery == "" or draftQuery ~= results.query or results.isSettledNoResults
end

local function findGroup(liveSubagentTaskState, subagentTaskGroupName: string?) -- 1 equivalent call inferred from this helper
	if liveSubagentTaskState == nil or subagentTaskGroupName == nil then
		return nil
	end

	for _, group in liveSubagentTaskState.groups do
		if group.name == subagentTaskGroupName then
			return group
		end
	end

	return nil
end

local function useLiveSubagentTaskState(navigation)
	local target = BuildNavigationParams.getTarget(navigation)
	assert(target ~= nil, "Agent pages require a build target")
	local creatorAgentChatStore = CreatorAgentChat.getCreatorAgentChatStore()
	local signalState
	if FFlagBuildExperienceModelPicker then
		signalState = SignalsReact.useSignalState(LocalUserIdStore.getCurrentUserId)
	end
	local session = React.useMemo(function()
		return creatorAgentChatStore.getSessionForProject(target.universeId, target.placeId, target.sessionId)
	end, { creatorAgentChatStore, target.universeId, target.placeId, target.sessionId, signalState })
	local subagentTaskState = useSessionSummary(session).subagentTaskState

	return subagentTaskState or BuildNavigationParams.getSubagentTaskState(navigation)
end

local function useOpenBuildChat(navigation, p: string?)
	return React.useCallback(function(target, p2: string?)
		if FFlagBuildExperienceModelPicker then
			target = prepareBuildModelSelectionTarget(target)
		end
		if FFlagBuildExperienceChatOpenId then
			target = table.clone(target)
			target.chatOpenId = game:GetService("HttpService"):GenerateGUID(false)
		end
		if FFlagBuildExperienceChatOpenTelemetry then
			sendBuildExperienceEvent("CHAT_OPEN", {
				universeId = target.universeId,
				placeId = target.placeId,
				conversationId = if FFlagBuildExperienceEventContextTelemetry then target.sessionId else nil,
				chatOpenId = target.chatOpenId,
			}, {
				isNewGame = tostring(target.isNewGameTarget == true),
				context = if FFlagBuildExperienceEventContextTelemetry then p2 or p else nil,
			})
		end
		navigation.navigate(v3.BuildChat, { target = target })
	end, { navigation, if FFlagBuildExperienceEventContextTelemetry then p else nil })
end

local function useHomeConfigurationPages(navigation)
	local publishSheetTarget, setPublishSheetTarget = React.useState(nil)
	local isPublishSheetOpen, setIsPublishSheetOpen = React.useState(false)
	local onClosePublishSheet = React.useCallback(function()
		setIsPublishSheetOpen(false)
	end, {})
	local navigateToPublishSubPage = React.useCallback(function(p: string, target)
		navigation.navigate(p, { target = target })
	end, { navigation })
	local onOpenConfigurationPage = React.useCallback(function(key, target)
		if FFlagBuildPublishNavigationSheet and key == "publish" then
			setPublishSheetTarget(target)
			setIsPublishSheetOpen(true)
			return
		end
		local entry = BuildOverflowMenuScreens.SCREEN_BY_PAGE[key]
		if entry == nil then
			return
		end
		navigation.navigate(entry, { target = target })
	end, { navigation })
	return {
		onOpenConfigurationPage = onOpenConfigurationPage,
		publishSheetTarget = publishSheetTarget,
		isPublishSheetOpen = isPublishSheetOpen,
		onClosePublishSheet = onClosePublishSheet,
		navigateToPublishSubPage = navigateToPublishSubPage,
	}
end

local function BuildMonetizationScreen(props)
	local navigation = props.navigation
	local target = BuildNavigationParams.getTarget(navigation)
	local state, setState = React.useState(false)
	local flag = target ~= nil
	local onComposerActivated = React.useCallback(function()
		if flag then
			setState(true)
		end
	end, { flag })
	local onClose = React.useCallback(function()
		setState(false)
	end, {})

	React.useEffect(function()
		if not state then
			return
		end
		local listener = navigation.addListener(RoactNavigation.Events.WillBlur, onClose)
		return function()
			listener.remove()
		end
	end, { state, navigation, onClose })

	return React.createElement(React.Fragment, nil, {
		Page = React.createElement(BuildOverflowMenuScreens.BuildMonetizationScreen, {
			navigation = navigation,
			onComposerActivated = onComposerActivated,
		}),
		Chat = if state and target ~= nil
			then React.createElement(ChatSheet, {
				autoFocusComposer = true,
				defaultSnapPointIndex = 1,
				isOpen = true,
				onClose = onClose,
				placeId = target.placeId,
				sessionId = target.sessionId,
				snapPoints = snapPoints,
				universeId = target.universeId,
			})
			else nil,
	})
end

local function BuildHomeScreen(props)
	local screenProps = props.screenProps or {}
	local navigation = props.navigation
	local buildPageLayout = useBuildPageLayout()
	local isFocused = useNavigationFocus()
	local tokens = buildPageLayout.tokens
	local localization = useLocalization({
		fallbackExperienceName = LocalizationStrings.BUILD_ASSISTANT_FALLBACK_NAME,
	})
	local fallbackExperienceName = localization.fallbackExperienceName

	local onOpenChat = useOpenBuildChat(navigation, FFlagBuildExperienceEventContextTelemetry and "my_creations" or nil)
	local homeConfigurationPages
	if FFlagBuildExperienceMyCreationsLongPressMenu then
		homeConfigurationPages = useHomeConfigurationPages(navigation)
	end
	local publishSheetTarget = if homeConfigurationPages ~= nil then homeConfigurationPages.publishSheetTarget else nil
	local hasThemeBackground = useThemeBackground() ~= nil

	if FFlagBuildExperienceFTUXLandingCard then
		React.useEffect(function()
			GetBuildUserHistoryStore().refresh()
		end, {})
	end

	React.useEffect(
		function()
			if FFlagBuildAdUpsell then
				local adsCampaignDeepLinkStore = GetAdsCampaignDeepLinkStore(false)
				if screenProps.resumeRequestId then
					local universeId = if screenProps.adsCampaignIntent then screenProps.universeId else nil
					local result = adsCampaignDeepLinkStore.begin(screenProps.resumeRequestId, universeId)
					if result and universeId ~= nil then
						sendBuildExperienceEvent(
							"AD_CAMPAIGN_DEEP_LINK_RECEIVED",
							{ universeId = screenProps.universeId },
							{ requestId = screenProps.resumeRequestId }
						)
					end
				else
					local request = adsCampaignDeepLinkStore.getRequest(false)
					if request ~= nil then
						adsCampaignDeepLinkStore.finish(request.id)
					end
				end
			end
			return resumeBuildChat({
				universeId = screenProps.universeId,
				sessionId = screenProps.sessionId,
				creatorAgentChatStore = screenProps.creatorAgentChatStore,
				configurationStore = screenProps.configurationStore,
				fallbackExperienceName = fallbackExperienceName,
				onOpenChat = if FFlagBuildExperienceEventContextTelemetry
					then function(p)
						onOpenChat(p, "deep_link")
					end
					else onOpenChat,
			})
		end,
		{
			onOpenChat,
			screenProps.universeId,
			screenProps.sessionId,
			screenProps.resumeRequestId,
			if FFlagBuildAdUpsell then screenProps.adsCampaignIntent else nil,
			screenProps.creatorAgentChatStore,
			screenProps.configurationStore,
			fallbackExperienceName,
		}
	)

	local searchQueryStore = screenProps.searchQueryStore or GetSearchQueryStore()

	local isGames
	if (FFlagBuildUpdatedSearchUXForGA or v2) and FFlagBuildExperiencePreviewsTab then
		isGames = GetBuildHomeTabStore().useTab() == "Games"
	end

	local onOpenSearch = React.useCallback(function()
		if FFlagBuildExperienceHomeTelemetry then
			sendBuildExperienceEvent("SEARCH_OPEN", {}, { context = "home_header" })
		end

		searchQueryStore.beginSearch()
		if not FFlagBuildUpdatedSearchUXForGA then
			navigation.navigate(v3.BuildSearch, { searchQueryStore = searchQueryStore })
		end
	end, { navigation, searchQueryStore })

	local flag = true
	local onOpenInspirationSeeMore
	if FFlagBuildInspirationTab then
		flag = GetBuildHomeTabStore().useTab() == BUILD_HOME_TAB.Games

		onOpenInspirationSeeMore = React.useCallback(function(sort: string)
			navigation.navigate(v3.BuildInspirationSeeMore, { sort = sort })
		end, { navigation })
	end

	local gamesContent = React.createElement(MyCreationsTab, {
		LayoutOrder = 3,
		creatorAgentChatStore = screenProps.creatorAgentChatStore,
		configurationStore = screenProps.configurationStore,
		searchStore = screenProps.searchStore,
		searchQueryStore = screenProps.searchQueryStore,
		isActiveTab = isGames,
		isFocused = isFocused,
		autoOpenNewGame = screenProps.universeId == nil and screenProps.sessionId == nil and flag,
		onOpenChat = onOpenChat,
		onOpenConfigurationPage =
			if homeConfigurationPages ~= nil then homeConfigurationPages.onOpenConfigurationPage else nil,
	})

	return React.createElement(FullscreenPageWithSafeArea, {
		BackgroundColor3 = tokens.Color.Surface.Surface_0.Color3,
		BackgroundTransparency = if hasThemeBackground then 1 else tokens.Color.Surface.Surface_0.Transparency,
		includeBottomBar = buildPageLayout.shouldIncludeBottomBar,
		includeStatusBar = true,
	}, {
		Page = React.createElement(View, {
			tag = {
				["col align-x-center size-full"] = true,
				["bg-surface-0"] = not hasThemeBackground,
			},
		}, {
			Header = React.createElement(BuildPageHeader, {
				LayoutOrder = 1,
				height = buildPageLayout.topBarHeight,
				isFocused = if FFlagBuildUpdatedSearchUXForGA then isFocused else nil,
				searchQueryStore = searchQueryStore,
				onOpenSearch = onOpenSearch,
			}),
			Content = React.createElement(
				View,
				{ LayoutOrder = 2, ZIndex = 4, tag = "col align-x-center fill gap-small size-full-0" },
				{
					SearchBarContainer = nil,
					MyCreations = if FFlagBuildExperiencePreviewsTab
						then React.createElement(BuildHomeTabsContainer, {
							LayoutOrder = 3,
							gamesContent = gamesContent,
							isFocused = isFocused,
							searchStore = screenProps.searchStore,
							searchQueryStore = searchQueryStore,
							onOpenChat = if FFlagBuildInspirationTab then onOpenChat else nil,
							onOpenInspirationSeeMore = onOpenInspirationSeeMore,
						})
						else gamesContent,
				}
			),
		}),

		PublishSheet = if FFlagBuildPublishNavigationSheet and homeConfigurationPages ~= nil and publishSheetTarget ~= nil and publishSheetTarget.universeId ~= nil
			then React.createElement(PublishSheetController, {
				isOpen = homeConfigurationPages.isPublishSheetOpen,
				target = publishSheetTarget,
				onClose = homeConfigurationPages.onClosePublishSheet,
				navigateToSubPage = homeConfigurationPages.navigateToPublishSubPage,
				isCovered = if FFlagBuildPublishSheetReturnOnBack then not isFocused else nil,
			})
			else nil,
	})
end

local function BuildHomeOrComingSoonScreen(props)
	local appPolicy = UniversalAppPolicy.useAppPolicy(function(p)
		return p.getCanViewBuildComingSoon()
	end)
	if appPolicy then
		return React.createElement(BuildComingSoonView)
	end
	return React.createElement(BuildHomeScreen, props)
end

local function BuildSearchResults(props)
	local draftQuery = props.searchQueryStore.useDraftQuery()
	local current = props.closingSnapshot.current
	local results = if current ~= nil then current.results else props.results
	local v
	if current ~= nil then
		v = current.showEmptyState
	else
		v = shouldShowSearchEmptyState(draftQuery, results) -- inferred equivalent call
	end

	if v then
		return React.createElement(SearchEmptyState, { testId = "SearchPage.EmptyState" })
	end

	return React.createElement(ExperienceResultsList, {
		items = results.items,
		hasDisplayedItems = #results.displayedItems > 0,
		hasDisplayedResult = results.hasDisplayedResult,
		hasPendingSummary = results.hasPendingSummary,
		listStatus = results.listStatus,
		failedLoadMore = results.failedLoadMore,
		retryLoadMore = results.retryLoadMore,
		loadError = results.loadError,
		onOpenChat = props.onOpenChat,
		onRowOpened = results.acknowledgeGame,
		testIdPrefix = "SearchPage",
	})
end

local function BuildSearchScreen(props)
	local screenProps = props.screenProps or {}
	local navigation = props.navigation
	local buildPageLayout = useBuildPageLayout()
	local navigationFocus = useNavigationFocus()
	local onScreenKeyboardVisible = useOnScreenKeyboardVisible()
	local param = navigation.getParam("searchQueryStore") or screenProps.searchQueryStore or GetSearchQueryStore()
	local signalBinding = SignalsReact.useSignalBinding(param.getDraftQuery)
	local localization = useLocalization({ searchbarPlaceholder = "Feature.Build.Label.SearchGames" })

	local onOpenChat = useOpenBuildChat(
		navigation,
		FFlagBuildExperienceEventContextTelemetry and "search_results" or nil
	)
	local results = useMyCreationsResults({
		creatorAgentChatStore = screenProps.creatorAgentChatStore,
		configurationStore = screenProps.configurationStore,
		searchStore = screenProps.searchStore,
		searchQueryStore = param,
		isFocused = navigationFocus,
	})
	local ref = React.useRef(nil)
	local current = ref.current
	local query = signalBinding:map(function(value: string)
		local current = ref.current
		return if current ~= nil then current.query else value
	end)
	local results2 = if current ~= nil then current.results else results
	local ref2 = React.useRef(nil)
	useScrollPerformanceTracker("LuaApp_Build_Search_Scroll", ref2)
	local createFooter = React.useCallback(function()
		if not results2.isLoadingMore then
			return nil
		end

		return React.createElement(ExperienceResultsLoadingSkeleton, {
			LayoutOrder = 1,
			index = 1,
			testIdPrefix = "SearchPage",
		})
	end, { results2.isLoadingMore })
	local onBack = React.useCallback(function()
		local draftQuery = param.getDraftQuery()
		ref.current = {
			query = draftQuery,
			results = results,
			showEmptyState = shouldShowSearchEmptyState(draftQuery, results), -- inferred equivalent call
		}
		param.endSearch()
		navigation.goBack()
	end, { ref, navigation, results, param })

	React.useEffect(function()
		param.beginSearch()
		return param.endSearch
	end, { param })

	return React.createElement(FullscreenPageWithSafeArea, {
		BackgroundColor3 = buildPageLayout.tokens.Color.Surface.Surface_0.Color3,
		BackgroundTransparency = buildPageLayout.tokens.Color.Surface.Surface_0.Transparency,
		includeBottomBar = buildPageLayout.shouldIncludeBottomBar and not onScreenKeyboardVisible,
		includeStatusBar = true,
	}, {
		Page = React.createElement(SearchPageContainer, {
			ref = ref2,
			createFooter = createFooter,
			onBack = onBack,
			onCanvasPositionChangedCallback = results2.loadMoreIfNeeded,
			onCanvasSizeChangedCallback = results2.loadMoreIfNeeded,
			refresh = results2.refresh,
			searchBarProps = {
				clear = param.clear,
				onFocusGained = param.beginSearch,
				placeholder = localization.searchbarPlaceholder,
				query = query,
				setQuery = param.setQuery,
				shouldFocus = navigationFocus,
			},
			showEmptyState = false,
		}, {
			ExperienceResults = React.createElement(BuildSearchResults, {
				closingSnapshot = ref,
				onOpenChat = onOpenChat,
				results = results,
				searchQueryStore = param,
			}),
		}),
	})
end

local function BuildChatScreen(props)
	local navigation = props.navigation
	local target = BuildNavigationParams.getTarget(navigation)

	local initialPrompt
	if FFlagBuildExperienceAnalytics then
		initialPrompt = BuildNavigationParams.getInitialPrompt(navigation)
	end

	local buildExperienceRefreshStore = GetBuildExperienceRefreshStore()
	local buildPageLayout = useBuildPageLayout()

	local v4 = not (
		v
		or FFlagBuildExperienceAdsAndRobuxTelemetry
		or FFlagBuildPublishSheetReturnOnBack
		or FFlagBuildExperienceComposerDictation
		or FFlagBuildExperienceSuggestedContentRating
		or FFlagBuildChatCardCarousel
	)
		or useNavigationFocus()

	local onScreenKeyboardVisible = useOnScreenKeyboardVisible()
	local state, setState = React.useState(false)
	local isOpen, setIsOpen = React.useState(false)

	if FFlagBuildExperienceModelPicker then
		local signalState = SignalsReact.useSignalState(LocalUserIdStore.getCurrentUserId)

		React.useLayoutEffect(function()
			if target ~= nil and (tonumber(signalState) or 0) > 0 then
				local target2 = prepareBuildModelSelectionTarget(target)
				if target2 ~= target then
					navigation.setParams({ target = target2 })
				end
			end
		end, { signalState, target, navigation })
		local modelSelectionDraftId = if target ~= nil then target.modelSelectionDraftId else nil
		React.useEffect(function()
			return function()
				if modelSelectionDraftId ~= nil then
					GetBuildModelSelectionStore(false).discardDraft(modelSelectionDraftId)
				end
			end
		end, { modelSelectionDraftId })
	end

	local onClose = React.useCallback(function()
		if FFlagBuildWithGroups and target ~= nil and target.isNewGameTarget == true and target.universeId ~= nil then
			local GetMyCreationsFilterStore = require(script.Parent.Stores.GetMyCreationsFilterStore)
			GetMyCreationsFilterStore().setFilter({ games = "MyGames" })
			if FFlagBuildExperiencePreviewsTab then
				GetBuildHomeTabStore().setTab("Games")
			end
		end

		navigation.goBack()
	end, { navigation, target })

	local ref = if FFlagBuildPublishSheetReturnOnBack then React.useRef(nil) else nil
	local onClose2 = React.useCallback(function()
		setIsOpen(false)
		if FFlagBuildPublishSheetReturnOnBack then
			local current = ref.current
			ref.current = nil
			if current ~= nil then
				current()
			end
		end
	end, {})

	local onOpenConfigurationPage = React.useCallback(function(key, current)
		if FFlagBuildPublishNavigationSheet and key == "publish" then
			if FFlagBuildPublishSheetReturnOnBack then
				ref.current = current
			end
			setIsOpen(true)
			return
		end
		local entry = BuildOverflowMenuScreens.SCREEN_BY_PAGE[key]
		if entry == nil then
			return
		end
		navigation.navigate(entry, { target = target })
	end, { navigation, target })

	local onOpenInvitePicker = React.useCallback(function()
		setState(true)
	end, {})
	local onClose3 = React.useCallback(function()
		setState(false)
	end, {})

	local onOpenInviteManagement = React.useCallback(function()
		navigation.navigate(BuildOverflowMenuScreens.Screens.BuildPlaytestInviteManagement, {
			target = target,
		})
	end, { navigation, target })
	local onOpenLibrary
	if FFlagBuildExperienceLibrary then
		onOpenLibrary = React.useCallback(function(p: string?)
			local placeId = if target ~= nil then target.placeId else nil
			if placeId ~= nil then
				openLibrary(placeId, p)
			end
		end, { target })
	end

	local onInvitesSent = React.useCallback(function()
		setState(false)
		if FFlagBuildExperiencePrivateInvites then
			onOpenInviteManagement()
		end
	end, { onOpenInviteManagement })
	local onOpenAgentsPage = React.useCallback(function()
		navigation.navigate(v3.BuildAgents, { target = target })
	end, { navigation, target })
	local onOpenCreatorCreditPage = React.useCallback(function(value)
		navigation.navigate(v3.BuildCreatorCredit, {
			target = target,
			entryContext = if FFlagBuildExperienceAdsAndRobuxTelemetry then value or "overflow_menu" else nil,
		})
	end, { navigation, target })

	local navigateToSubPage = React.useCallback(function(p: string, target)
		navigation.navigate(p, { target = target })
	end, { navigation })
	local onOpenGetUsersPage
	if FFlagEnableBuildAdPromotion then
		onOpenGetUsersPage = React.useCallback(function()
			navigation.navigate(v3.BuildGetUsers, { target = target })
		end, { navigation, target })
	end
	local onNavigateToResolvedTarget = React.useCallback(function(target)
		navigation.setParams({ target = target })
		buildExperienceRefreshStore.bumpRefreshTick()
	end, { navigation, buildExperienceRefreshStore })

	local page
	if target ~= nil then
		page = React.createElement(BuildChatPage, {
			target = target,
			onOpenLibrary = onOpenLibrary,
			initialPrompt = initialPrompt,
			onClose = onClose,
			onOpenAgentsPage = onOpenAgentsPage,
			onOpenCreatorCreditPage = onOpenCreatorCreditPage,
			onOpenGetUsersPage = onOpenGetUsersPage,
			onOpenConfigurationPage = onOpenConfigurationPage,
			onOpenInvitePicker = onOpenInvitePicker,
			onOpenInviteManagement = onOpenInviteManagement,
			onNavigateToResolvedTarget = onNavigateToResolvedTarget,
			isFocused = if v then v4 else nil,
			isFocusedForCardTelemetry = if FFlagBuildExperienceAdsAndRobuxTelemetry then v4 else nil,
			isDictationSurfaceVisible = if FFlagBuildExperienceComposerDictation then v4 else nil,
			isFocusedForRatingDots = if FFlagBuildExperienceSuggestedContentRating then v4 else nil,
			isFocusedForCarousel = if FFlagBuildChatCardCarousel then v4 else nil,
		})
	end

	local universeId = if target ~= nil then target.universeId else nil

	return React.createElement(React.Fragment, nil, {
		Page = React.createElement(FullscreenPageWithSafeArea, {
			BackgroundColor3 = buildPageLayout.tokens.Color.Surface.Surface_0.Color3,
			BackgroundTransparency = buildPageLayout.tokens.Color.Surface.Surface_0.Transparency,
			includeBottomBar = buildPageLayout.shouldIncludeBottomBar and not onScreenKeyboardVisible,
			includeStatusBar = true,
		}, { Page = page }),
		Picker = if state and universeId ~= nil
			then React.createElement(PrivateInvitesPickerHost, {
				universeId = universeId,
				onClose = onClose3,
				onInvitesSent = onInvitesSent,
			})
			else nil,

		PublishSheet = if FFlagBuildPublishNavigationSheet and target ~= nil and target.universeId ~= nil
			then React.createElement(PublishSheetController, {
				isOpen = isOpen,
				target = target,
				onClose = onClose2,
				navigateToSubPage = navigateToSubPage,
				isCovered = if FFlagBuildPublishSheetReturnOnBack then not v4 else nil,
			})
			else nil,
	})
end

local function BuildInspirationSeeMoreScreen(props)
	local navigation = props.navigation
	local buildPageLayout = useBuildPageLayout()
	local onOpenChat = useOpenBuildChat(navigation)
	local onClose = React.useCallback(function()
		navigation.goBack()
	end, { navigation })

	return React.createElement(FullscreenPageWithSafeArea, {
		BackgroundColor3 = buildPageLayout.tokens.Color.Surface.Surface_0.Color3,
		BackgroundTransparency = buildPageLayout.tokens.Color.Surface.Surface_0.Transparency,
		includeBottomBar = buildPageLayout.shouldIncludeBottomBar,
		includeStatusBar = true,
	}, {
		Page = React.createElement(BuildInspirationSeeMorePage, {
			sort = navigation.getParam("sort"),
			onClose = onClose,
			onOpenChat = onOpenChat,
		}),
	})
end

local function BuildAgentsScreen(props)
	local navigation = props.navigation
	local buildPageLayout = useBuildPageLayout()
	local liveSubagentTaskState = useLiveSubagentTaskState(navigation)
	local localization = useLocalization({ agents = LocalizationStrings.SUBAGENT_STATUS_AGENTS })
	local agents = localization.agents

	local onClose = React.useCallback(function()
		navigation.goBack()
	end, { navigation })
	local onAgentActivated = React.useCallback(function(p)
		navigation.navigate(v3.BuildAgentDetails, {
			target = BuildNavigationParams.getTarget(navigation),
			subagentTaskGroupName = p.name,
		})
	end, { navigation })

	local content = React.createElement(SubagentStatus.AgentsList, {
		groups = if liveSubagentTaskState ~= nil then liveSubagentTaskState.groups else {},
		onAgentActivated = onAgentActivated,
		testId = "BuildPage.AgentsList",
	})

	return React.createElement(FullscreenPageWithSafeArea, {
		BackgroundColor3 = buildPageLayout.tokens.Color.Surface.Surface_0.Color3,
		BackgroundTransparency = buildPageLayout.tokens.Color.Surface.Surface_0.Transparency,
		includeBottomBar = buildPageLayout.shouldIncludeBottomBar,
		includeStatusBar = true,
	}, {
		Page = React.createElement(OverflowMenuPageShell, {
			title = agents,
			onClose = onClose,
			content = content,
			scrollPerformanceIntervalName = "LuaApp_Build_Agents_Scroll",
			testId = "BuildPage.AgentsPage",
		}),
	})
end

local function BuildAgentDetailsScreen(props)
	local navigation = props.navigation
	local buildPageLayout = useBuildPageLayout()
	local liveSubagentTaskState = useLiveSubagentTaskState(navigation)
	local subagentTaskGroupName = BuildNavigationParams.getSubagentTaskGroupName(navigation)
	local group = findGroup(liveSubagentTaskState, subagentTaskGroupName) -- inferred equivalent call
	local localization = useLocalization({ agents = LocalizationStrings.SUBAGENT_STATUS_AGENTS })
	local agents = localization.agents

	local onClose = React.useCallback(function()
		navigation.goBack()
	end, { navigation })

	local content
	if group ~= nil then
		content = React.createElement(SubagentStatus.AgentDetailsList, {
			group = group,
			testId = "BuildPage.AgentDetailsList",
		})
	else
		content = React.createElement(View, { tag = "size-full" })
	end

	return React.createElement(FullscreenPageWithSafeArea, {
		BackgroundColor3 = buildPageLayout.tokens.Color.Surface.Surface_0.Color3,
		BackgroundTransparency = buildPageLayout.tokens.Color.Surface.Surface_0.Transparency,
		includeBottomBar = buildPageLayout.shouldIncludeBottomBar,
		includeStatusBar = true,
	}, {
		Page = React.createElement(OverflowMenuPageShell, {
			title = subagentTaskGroupName or agents,
			onClose = onClose,
			content = content,
			scrollPerformanceIntervalName = "LuaApp_Build_AgentDetails_Scroll",
			testId = "BuildPage.AgentDetailsPage",
		}),
	})
end

local function BuildCreatorCreditScreen(props)
	local navigation = props.navigation
	if FFlagBuildExperiencePageImpressions then
		useBuildPageImpression(
			"creator-credit-ai-usage",
			BuildNavigationParams.getTarget(navigation),
			nil,
			if FFlagBuildExperienceAdsAndRobuxTelemetry then getCreatorCreditUsageImpressionParameters(BuildNavigationParams.getUsageEntryContext(navigation)) else nil
		)
	end

	local buildPageLayout = useBuildPageLayout()
	local localization = useLocalization({
		pageTitle = LocalizationStrings.CREATOR_CREDIT_PAGE_TITLE,
	})
	local pageTitle = localization.pageTitle

	local onClose = React.useCallback(function()
		navigation.goBack()
	end, { navigation })

	local content = React.createElement(CreatorCreditPageContainer, nil)

	return React.createElement(FullscreenPageWithSafeArea, {
		BackgroundColor3 = buildPageLayout.tokens.Color.Surface.Surface_0.Color3,
		BackgroundTransparency = buildPageLayout.tokens.Color.Surface.Surface_0.Transparency,
		includeBottomBar = buildPageLayout.shouldIncludeBottomBar,
		includeStatusBar = true,
	}, {
		Page = React.createElement(OverflowMenuPageShell, {
			title = pageTitle,
			onClose = onClose,
			content = content,
			headerTrailing = React.createElement(CreatorCreditBalanceChipContainer),
			scrollPerformanceIntervalName = "LuaApp_Build_CreatorCredit_Scroll",
			testId = "BuildPage.CreatorCreditPage",
		}),
	})
end

local function BuildGetUsersScreen(props)
	local navigation = props.navigation
	local buildPageLayout = useBuildPageLayout()
	local target = BuildNavigationParams.getTarget(navigation)
	local universeId = if target ~= nil then target.universeId else nil
	if FFlagBuildExperiencePageImpressions then
		useBuildPageImpression("get-users", target)
	end

	local localization = useLocalization({ pageTitle = LocalizationStrings.ADS_STATS_PAGE_TITLE })
	local pageTitle = localization.pageTitle

	local onClose = React.useCallback(function()
		navigation.goBack()
	end, { navigation })

	local adsStatsPageViewModel = useAdsStatsPageViewModel(universeId)
	local content = React.createElement(AdsStatsView, adsStatsPageViewModel)
	local gui, setGui = React.useState(nil)

	local disableScrolling = not adsStatsPageViewModel.isLoading
		and not adsStatsPageViewModel.isFailed
		and not adsStatsPageViewModel.hasCampaigns

	local footer
	if not adsStatsPageViewModel.isLoading and not adsStatsPageViewModel.isFailed then
		footer = React.createElement(
			View,
			{ tag = "col size-full-0 auto-y", testId = "BuildPage.GetUsers.Footer" },
			{
				ToastAnchor = React.createElement(View, {
					LayoutOrder = 1,
					ref = setGui,
					tag = "size-full-0",
					testId = "BuildPage.GetUsers.ToastAnchor",
				}),
				Actions = React.createElement(
					View,
					{
						LayoutOrder = 2,
						tag = "row size-full-0 auto-y padding-y-medium",
						testId = "BuildPage.GetUsers.Actions",
					},
					{
						Create = React.createElement(Button, {
							text = adsStatsPageViewModel.createButtonText,

							icon = if adsStatsPageViewModel.createButtonIsExternal
								then IconName.ArrowUpRightFromSquare
								else nil,
							size = InputSize.Large,
							variant = ButtonVariant.Emphasis,
							fillBehavior = FillBehavior.Fill,
							width = UDim.new(1, 0),
							isLoading = adsStatsPageViewModel.isPromotionCreatePending,
							onActivated = adsStatsPageViewModel.onCreatePrimary,
							testId = "BuildPage.GetUsers.Create",
						}),
					}
				),
			}
		)
	end

	return React.createElement(FullscreenPageWithSafeArea, {
		BackgroundColor3 = buildPageLayout.tokens.Color.Surface.Surface_0.Color3,
		BackgroundTransparency = buildPageLayout.tokens.Color.Surface.Surface_0.Transparency,
		includeBottomBar = buildPageLayout.shouldIncludeBottomBar,
		includeStatusBar = true,
	}, {
		Page = React.createElement(OverflowMenuPageShell, {
			title = pageTitle,
			onClose = onClose,
			content = content,
			footer = footer,
			disableScrolling = disableScrolling,
			headerTrailing = React.createElement(AdsManagerMenuButton, {
				universeId = universeId,
				testId = "BuildPage.GetUsersPage.AdsManagerMenu",
			}),
			scrollPerformanceIntervalName = "LuaApp_Build_GetUsers_Scroll",
			testId = "BuildPage.GetUsersPage",
		}),
		SuccessToast = if adsStatsPageViewModel.showCreateSuccessToast and gui ~= nil
			then React.createElement(OverlayProvider, { gui = gui }, {
				Toast = React.createElement(AdCampaignCreatedToast, {
					onClose = adsStatsPageViewModel.onDismissCreateSuccessToast,
					testId = "BuildPage.GetUsers.SuccessToast",
					title = adsStatsPageViewModel.createSuccessToastText,
				}),
			})
			else nil,
	})
end

local list = {
	{
		[v3.BuildHome] = {
			screen = if FFlagBuildComingSoon then BuildHomeOrComingSoonScreen else BuildHomeScreen,
		},
	},
	{
		[v3.BuildChat] = { screen = BuildChatScreen },
	},
	{
		[BuildOverflowMenuScreens.Screens.BuildPublish] = {
			screen = BuildOverflowMenuScreens.BuildPublishScreen,
		},
	},
	{
		[BuildOverflowMenuScreens.Screens.BuildSettings] = {
			screen = BuildOverflowMenuScreens.BuildSettingsScreen,
		},
	},
	{
		[BuildOverflowMenuScreens.Screens.BuildAudience] = {
			screen = BuildOverflowMenuScreens.BuildAudienceScreen,
		},
	},
	{
		[BuildOverflowMenuScreens.Screens.BuildPlaytestInviteManagement] = {
			screen = BuildOverflowMenuScreens.BuildPlaytestInviteManagementScreen,
		},
	},
	{
		[BuildOverflowMenuScreens.Screens.BuildTitleDescription] = {
			screen = BuildOverflowMenuScreens.BuildTitleDescriptionScreen,
		},
	},
	{
		[BuildOverflowMenuScreens.Screens.BuildVersionTitleDescription] = {
			screen = BuildOverflowMenuScreens.BuildVersionTitleDescriptionScreen,
		},
	},
	{
		[BuildOverflowMenuScreens.Screens.BuildMediaSelection] = {
			screen = BuildOverflowMenuScreens.BuildMediaSelectionScreen,
		},
	},
	{
		[v3.BuildAgents] = { screen = BuildAgentsScreen },
	},
	{
		[v3.BuildAgentDetails] = { screen = BuildAgentDetailsScreen },
	},
	{
		[v3.BuildCreatorCredit] = { screen = BuildCreatorCreditScreen },
	},
}
if FFlagBuildExperienceMonetizationNativeUI then
	table.insert(list, {
		[BuildOverflowMenuScreens.Screens.BuildMonetization] = { screen = BuildMonetizationScreen },
	})
end
if FFlagBuildExperienceAnalytics then
	table.insert(list, {
		[BuildOverflowMenuScreens.Screens.BuildStats] = {
			screen = BuildOverflowMenuScreens.BuildStatsScreen,
		},
	})
end

if FFlagEnableBuildAdPromotion then
	table.insert(list, {
		[v3.BuildGetUsers] = { screen = BuildGetUsersScreen },
	})
end
if FFlagBuildInspirationTab then
	table.insert(list, {
		[v3.BuildInspirationSeeMore] = { screen = BuildInspirationSeeMoreScreen },
	})
end
table.insert(list, {
	[v3.BuildSearch] = { screen = BuildSearchScreen },
})

local robloxStackNavigator = RoactNavigation.createRobloxStackNavigator(list, {
	initialRouteName = v3.BuildHome,
})

local function BuildPage(props)
	useTTINavigationTracking("NavigateTo_" .. props.navigation.state.routeName)
	if FFlagBuildInspirationTab then
		React.useEffect(function()
			registerBuildSduiActions()
		end, {})
	end

	local param = props.navigation.getParam("extraProps", {})
	local buildPageEligibility = useBuildPageEligibility.useBuildPageEligibility(flag)
	if FFlagBuildExperienceHideNavBarOnSubPages then
		useManageBuildNavBarVisibility(props.navigation, v3.BuildHome)
	end
	if buildPageEligibility.canEnterBuild then
		return React.createElement(robloxStackNavigator, {
			navigation = props.navigation,
			screenProps = param,
		})
	end
	if buildPageEligibility.status == useBuildPageEligibility.Status.Ineligible then
		return React.createElement(BuildEligibilityDialog, {
			variant = useBuildPageEligibility.Status.Ineligible,
			onDismiss = buildPageEligibility.onDialogDismiss,
		})
	elseif buildPageEligibility.status == useBuildPageEligibility.Status.Error then
		return React.createElement(BuildEligibilityDialog, {
			variant = useBuildPageEligibility.Status.Error,
			onDismiss = buildPageEligibility.onDialogDismiss,
		})
	elseif buildPageEligibility.status == useBuildPageEligibility.Status.Refreshing then
		return React.createElement(
			View,
			{ tag = "col align-x-center align-y-center size-full", testId = "BuildPage.EligibilityLoading" },
			{
				Spinner = React.createElement(Loading, { size = IconSize.Large }),
			}
		)
	end

	return React.createElement(View, {
		tag = "size-full",
		testId = "BuildPage.EligibilityPrompting",
	})
end

local BuildPageScreen = React.Component:extend("BuildPageScreen")

function BuildPageScreen:render()
	return React.createElement(BuildPage, self.props)
end

BuildPageScreen.router = robloxStackNavigator.router

return BuildPageScreen