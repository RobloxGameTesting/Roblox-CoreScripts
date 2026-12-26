local HttpService = game:GetService("HttpService")

local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppCommonLib = require(parent.AppCommonLib)
local AppNavBar = require(parent.AppNavBar)
local VisibilityControl = AppNavBar.VisibilityControl
local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local Components = require(parent.FriendsLanding.Components)
local React = require(parent.React)
local RoactRodux = require(parent.RoactRodux)
local SharedFlags = require(parent.SharedFlags)
local useThemeBackground = require(parent.ThemeBackground).useThemeBackground
local UIBlox = require(parent.UIBlox)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useEffectOnMount = require(parent.RoactUtils).Hooks.useEffectOnMount
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local useNavigation = require(parent.Navigation).useNavigation
local usePrevious = require(parent.RoactUtils).Hooks.usePrevious
local AppPage = require(parent.RobloxAppEnums).AppPage

local ChatLoadingContainer = require(script.Parent.ChatLoading.ChatLoadingContainer)
local ChatLandingTelemetryEvents = require(script.Parent.ChatLandingTelemetryEvents)
local ConversationGroupsEntryContainer = require(script.Parent.ConversationGroupsEntryContainer)
local ConversationListWithTopBar = require(script.Parent.ConversationListWithTopBar)
local result = require(script.Parent.Logger):new(script.Name)
local NoConversationsLanding = require(script.Parent.NoConversationsLanding)
local mapDispatchToProps = require(script.Parent.mapDispatchToProps)

local ChatLandingTelemetryLayer = require(AppChat.Telemetry.Layers.ChatLandingTelemetryLayer)
local ChatLandingTelemetryState = require(AppChat.Contexts.TelemetryState.ChatLandingTelemetryState)
local compose = require(AppChat.SocialLibraries).RoduxTools.compose
local ConversationChannels = require(AppChat.Models.ConversationChannels)
local createConversation = require(AppChat.Conversations.Thunks.createConversation)
local CreateConversationError = require(AppChat.Analytics.Enums.CreateConversationError)
local EmptyStateType = require(AppChat.Analytics.Enums.EmptyStateType)
local EnumScreens = require(AppChat.EnumScreens)
local EventNames = require(AppChat.Analytics.EventNames)
local fetchConversationsByPage = require(AppChat.Conversations.Thunks.fetchConversationsByPage)
local getConversationTitle = require(AppChat.Conversations.getConversationTitle)
local getOtherParticipants = require(AppChat.Conversations.getOtherParticipants)
local parseCreateConversationErrors = require(AppChat.Conversations.Thunks.parseCreateConversationErrors)
local RoactPaginator = require(AppChat.SocialLibraries).RoactPaginator
local useAnalytics = require(AppChat.Analytics.useAnalytics)
local useChatPlacementContext = require(AppChat.Contexts.ChatPlacementContext).useChatPlacementContext
local useChatIsVisible = require(AppChat.Hooks.useChatIsVisible)
local useAppChatIsWideMode = require(AppChat.Hooks.useAppChatIsWideMode)
local useIsAppLoaded = require(AppChat.Hooks.useIsAppLoaded)
local useIsChatEnabled = require(AppChat.Hooks.useIsChatEnabled)
local useChatSettingsRetrievalStatus = require(AppChat.Hooks.useChatSettingsRetrievalStatus)
local useIsExternalNavigationAvailable = require(AppChat.Hooks.useIsExternalNavigationAvailable)
local useIsGroupChatEnabled = require(AppChat.Hooks.useIsGroupChatEnabled)
local useIsInExperience = require(AppChat.Hooks.useIsInExperience)
local useIsUserPending = require(AppChat.Hooks.useIsUserPending)
local useIsChatEnabledFromReason = require(AppChat.Hooks.useIsChatEnabledFromReason)
local analyticsUseAnalytics = require(AppChat.Analytics.useAnalytics)
local useTelemetry = require(AppChat.Telemetry.useTelemetry)

local FFlagAppChatPerfTracking = require(AppChat.Flags.FFlagAppChatPerfTracking)
local FFlagAppChatMessageTTIMilestones = require(AppChat.Flags.FFlagAppChatMessageTTIMilestones)
local AppChatPerfTracker = require(AppChat.Telemetry.AppChatPerfTracker)
local FFlagAppChatConsoleFocusFixes = require(AppChat.Flags.FFlagAppChatConsoleFocusFixes)
local FFlagAppChatServerSideConversationSearch = require(AppChat.Flags.FFlagAppChatServerSideConversationSearch)
local FFlagAppChatSearchSendPlacement = require(AppChat.Flags.FFlagAppChatSearchSendPlacement)
local FFlagAppChatSkipSearchWhenChatDisabled = require(AppChat.Flags.FFlagAppChatSkipSearchWhenChatDisabled)

local useCallback = React.useCallback
local useEffect = React.useEffect

local IsVRAppBuild = AppCommonLib.IsVRAppBuild

local useTokens = Foundation.Hooks.useTokens
local useStyle = UIBlox.Core.Style.useStyle
local useTextSizeOffset = UIBlox.Core.Style.useTextSizeOffset

local NoFriendsView = Components.NoFriendsView

local FFlagAppIaScrollAway = SharedFlags.FFlagAppIaScrollAway
local FFlagEnableScrollAwayContentScrollableFix = SharedFlags.FFlagEnableScrollAwayContentScrollableFix
local FFlagSignalsNavP3hMisc = SharedFlags.FFlagSignalsNavP3hMisc
local FFlagSignalsNavDeferProjection = SharedFlags.FFlagSignalsNavDeferProjection

local useSignalsEffect = if FFlagSignalsNavDeferProjection then require(parent.RobloxAppHooks).useSignalsEffect else nil

local isChatVisible =
	if FFlagSignalsNavDeferProjection then require(AppChat.Utils.getIsChatVisibleNow).isChatVisible else nil

local getFFlagChatTabHideGroupsLinkOnVR = require(AppChat.Flags.getFFlagChatTabHideGroupsLinkOnVR)
local GetTopBarStore = require(AppChat.Stores.GetTopBarStore)
local PartyPageCarouselExperimentation = require(parent.SocialExperiments).PartyPageCarouselExperimentation
local SquadQuickStartExperimentation = require(parent.SocialExperiments).SquadQuickStartExperimentation
local useCanAccessParty = require(parent.Squads.useCanAccessParty)
local useConversationList = require(AppChat.Hooks.useConversationList)
local useConversationSearchListProps = require(AppChat.Hooks.useConversationSearchListProps)
local useChatSearchSession = require(AppChat.Hooks.useChatSearchSession)
local FFlagAppChatSearchSessionTelemetry = require(AppChat.Flags.FFlagAppChatSearchSessionTelemetry)
local FFlagAppChatVisibleIsInConversation = require(AppChat.Flags.FFlagAppChatVisibleIsInConversation)
local getIsInConversationForTelemetry = require(script.Parent.Utils.getIsInConversationForTelemetry)
local FFlagAppChatConversationLoadRetry = require(AppChat.Flags.FFlagAppChatConversationLoadRetry)

local placeId = if game.PlaceId > 0 then tostring(game.PlaceId) else nil
local gameId = if game.GameId > 0 then tostring(game.GameId) else nil

local v = {
	topBarHeight = 0,
	isShowingFilterBox = false,
	navigateToSquadLobby = function() end,
}

local function finishChatLandingTTIIfReady(isInteractive: boolean, numElementsRendered: number) -- 1 equivalent call inferred from this helper
	if isInteractive and AppChatPerfTracker.isActive(AppChatPerfTracker.Events.ChatLandingTTI) then
		AppChatPerfTracker.finish(AppChatPerfTracker.Events.ChatLandingTTI, {
			numElementsRendered = numElementsRendered,
		})
	end
end

function ChatLandingContainer(p)
	local joined = Cryo.Dictionary.join(v, p)

	local analytics = useAnalytics()
	local chatPlacementContext = useChatPlacementContext()
	local dispatch = useDispatch()
	local isChatEnabled = useIsChatEnabled()
	local isGroupChatEnabled = useIsGroupChatEnabled()
	local privacySettingsEnabled = useIsChatEnabledFromReason("privacySettingsEnabled")
	local globalRulesEnabled = useIsChatEnabledFromReason("globalRulesEnabled")
	local thirdPartyPrivacySettingsEnabled = useIsChatEnabledFromReason("thirdPartyPrivacySettingsEnabled")
	local isInExperience = useIsInExperience()
	local isWideMode = useAppChatIsWideMode(isInExperience)

	if FFlagAppChatPerfTracking and FFlagAppChatMessageTTIMilestones and AppChatPerfTracker.Hooks then
		local eventName = AppChatPerfTracker.getEventName(AppChatPerfTracker.Events.ChatLandingTTI) or ""

		AppChatPerfTracker.Hooks.useTTIRenderAndMountedTracking(eventName)
	end

	local appLoaded = useIsAppLoaded()
	local localUserId = useLocalUserId()
	local navigation = useNavigation()
	local hasThemeBackground = useThemeBackground() ~= nil
	local style = useStyle()
	local textSizeOffset = useTextSizeOffset()
	local analytics2 = analyticsUseAnalytics()
	local tokens = if FFlagAppChatConsoleFocusFixes then useTokens() else nil

	local yOffset
	if FFlagAppChatConsoleFocusFixes then
		yOffset = tokens.Size.Size_1600 + 2 * textSizeOffset
	else
		yOffset = 64 + 2 * textSizeOffset
	end

	local screenProps = navigation.getScreenProps("navigateToLuaAppPages", {})

	local conversationList = useConversationList(true)
	local items = conversationList.items
	local listStatus = conversationList.listStatus
	local isFetchingConversations = listStatus.isFetchingConversations == true
	local flag = #items > 0
	local oldestConversationIsFetched = listStatus.oldestConversationIsFetched == true

	local flag2 = false
	local flag3 = false
	if FFlagAppChatConversationLoadRetry then
		local isFetchingNextPage = listStatus.isFetchingNextPage == true
		flag2 = listStatus.isFetchingConversations == true and not isFetchingNextPage
		flag3 = listStatus.error ~= nil and listStatus.hasFetchedInitialPage ~= true and not flag2
	end

	local conversationSearchListProps = false
	local v2 = {}
	if FFlagAppChatServerSideConversationSearch then
		local isShowingFilterBox = joined.isShowingFilterBox == true
		if FFlagAppChatSkipSearchWhenChatDisabled then
			isShowingFilterBox = isShowingFilterBox and isChatEnabled
		end

		conversationSearchListProps, v2 = useConversationSearchListProps(
			joined.filterText,
			isShowingFilterBox,
			localUserId,
			isGroupChatEnabled,
			joined.navigateToConversation,
			if FFlagAppChatSearchSendPlacement then chatPlacementContext.chatPlacement else nil
		)
	end

	if FFlagAppChatSearchSessionTelemetry then
		local v3 = joined.isShowingFilterBox == true
			and joined.filterText ~= nil
			and joined.filterText:match("%S") ~= nil
		if FFlagAppChatServerSideConversationSearch and FFlagAppChatSkipSearchWhenChatDisabled then
			v3 = v3 and isChatEnabled
		end

		useChatSearchSession(v3, FFlagAppChatServerSideConversationSearch)
	end

	local previous = usePrevious(isChatEnabled)
	useEffect(function()
		result:debug(
			"Comparing previousIsChatEnabled ({}) --> isChatEnabled ({})",
			previous,
			isChatEnabled
		)

		if previous ~= nil and previous ~= isChatEnabled and isChatEnabled then
			result:info("Chat has become enabled, fetching conversations")
			dispatch(fetchConversationsByPage())
		end
	end, { dispatch, isChatEnabled, previous })

	local itemList, pendingConversationCount, unfilteredConversationCount = React.useMemo(function()
		local count = 0
		local count2 = 0
		local result = {}
		for _, item in items do
			local v
			if item.otherParticipants == nil then
				v = Cryo.Dictionary.join(item, {
					otherParticipants = getOtherParticipants(item, localUserId),
				})
			else
				v = item
			end

			if useIsUserPending(v) then
				count += 1
			end
			if v.moderationType == ConversationChannels.ModerationType.TrustedComms then
				count2 += 1
			end
			local conversationTitle = getConversationTitle(v)

			if isGroupChatEnabled or v.conversationType ~= "MultiUserConversation" then
				table.insert(
					result,
					Cryo.Dictionary.join(v, { title = conversationTitle })
				)
			end
		end

		return result, count, count2
	end, { items, isGroupChatEnabled, localUserId })

	local telemetry = useTelemetry(ChatLandingTelemetryLayer.Context)
	local ref = React.useRef(telemetry.emit)
	ref.current = telemetry.emit
	local function fn(...)
		ref.current(...)
	end
	local setState = ChatLandingTelemetryState.useSetState()

	useEffect(function()
		setState(function(p)
			return Cryo.Dictionary.join(p, {
				chatLandingListCount = #itemList,
				pendingConversationCount = pendingConversationCount,
				unfilteredConversationCount = unfilteredConversationCount,
			})
		end)
	end, { #itemList, pendingConversationCount, unfilteredConversationCount, setState })

	useEffectOnMount(function()
		telemetry.emit(ChatLandingTelemetryEvents.ScreenRendered, { isChatEnabled = isChatEnabled })
	end)

	local localization = useLocalization({
		chatUnavailableWithUser = "Feature.Chat.Message.ChatUnavailableWithUser",
		networkErrorText = "Feature.Toast.NetworkingError.SomethingIsWrong",
		conversationLoadError = FFlagAppChatConversationLoadRetry and "CommonUI.Messages.Response.PageError" or nil,

		refresh = FFlagAppChatConversationLoadRetry and "CommonUI.Controls.Action.Refresh" or nil,
	})

	local callback = useCallback(function()
		if PartyPageCarouselExperimentation.getPartyPageCarouselEnabled() then
			local guid = HttpService:GenerateGUID(false)

			analytics.fireAnalyticsEvent(EventNames.ChatLandingPartyQuickStartButtonClicked, {
				clickLocation = chatPlacementContext.chatPlacement,
				partyAttemptId = guid,
				placeId = placeId,
				universeId = gameId,
			})

			navigation.navigate(EnumScreens.QuickStartSquadInviteFriends, { uuid = guid })
		end
	end, { analytics, chatPlacementContext, navigation, placeId, gameId })

	local callback2 = useCallback(function(p)
		if PartyPageCarouselExperimentation.getPartyPageCarouselEnabled() then
			dispatch(
				createConversation(
					"one_to_one",
					{ p },
					analytics2,
					"navigateToConversationFromSocialCarousel"
				)
			)
				:andThen(function(p)
					if FFlagAppChatPerfTracking then
						AppChatPerfTracker.start(AppChatPerfTracker.Events.ChatConversationTTI, {
							conversationId = p.id,
						})
					end
					navigation.navigate(EnumScreens.ChatConversation, { conversationId = p.id })
				end)
				:catch(function(err)
					local toastTitle
					if parseCreateConversationErrors(err) == "participant_chat_disabled" then
						toastTitle = localization.chatUnavailableWithUser
					else
						toastTitle = localization.networkErrorText
					end

					navigation.navigate(EnumScreens.RoactChatToast, {
						toastProps = {
							toastContent = { toastTitle = toastTitle },
						},
					})

					if analytics2 then
						analytics2.fireAnalyticsEvent(EventNames.NewConversationCreated, {
							createConversationResult = CreateConversationError.FetchConversationError,
						})
					end
				end)
		end
	end, { dispatch, localization, parseCreateConversationErrors, navigation, analytics2 })

	local empty = Cryo.isEmpty(itemList)
	local isChatLoading = useChatSettingsRetrievalStatus() ~= "Done"
		or empty and isFetchingConversations
		or empty and flag

	local flag4 = false
	local flag5 = false
	local contentScrollable = false
	local isExternalNavigationAvailable = useIsExternalNavigationAvailable({
		EnumScreens.AddFriends,
		EnumScreens.PrivacySettings,
		EnumScreens.Groups,
	})

	local scrollAwayEnabled = FFlagAppIaScrollAway and not isInExperience and AppNavBar.getScrollAwayEnabled()

	local canAccessParty = useCanAccessParty()
	local isPartyQuickStartEnabled = SquadQuickStartExperimentation.getPartyQuickStartChangesEnabled()
		and canAccessParty

	local currentIsChatLoading = isChatLoading
	if FFlagAppChatConversationLoadRetry and isChatEnabled and not conversationSearchListProps and empty then
		currentIsChatLoading = currentIsChatLoading or flag2
	end
	local chatContainer

	if currentIsChatLoading then
		chatContainer = React.createElement(ChatLoadingContainer, {
			topBarHeight = joined.topBarHeight,
			pageHeaderText = joined.pageHeaderText,
			cellHeight = yOffset,
			cellWidth = 375,
			topPadding = if FFlagAppIaScrollAway and scrollAwayEnabled then joined.topBarHeight else nil,
			pageBackgroundTransparency = if hasThemeBackground then 1 else nil,
		})

		flag4 = true
	elseif
		FFlagAppChatConversationLoadRetry
		and isChatEnabled
		and not conversationSearchListProps
		and empty
		and appLoaded
		and not isFetchingConversations
		and flag3
	then
		chatContainer = React.createElement(Foundation.Empty, {
			text = localization.conversationLoadError,
			button = {
				text = localization.refresh,
				onActivated = joined.onRetryConversations,
			},
		})
		flag4 = true
	elseif
		not isChatEnabled
		or not conversationSearchListProps and empty and appLoaded and not isFetchingConversations
	then
		if isChatEnabled then
			chatContainer = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundColor3 = style.Theme.BackgroundDefault.Color,
				BackgroundTransparency = if hasThemeBackground then 1 else style.Tokens.Color.None.Transparency,
				BorderSizePixel = 0,
			}, {
				NoFriendsView = React.createElement(NoFriendsView, {
					pageRenderReport = function()
						telemetry.emit(ChatLandingTelemetryEvents.ChatEmptyStateScreenRendered, {
							emptyStateType = EmptyStateType.NoFriendsView,
						})
					end,
					openAddFriendsPage = function()
						telemetry.emit(ChatLandingTelemetryEvents.ChatAddFriendsBtnClicked, {})
						screenProps[AppPage.CoHubAddConnections]()
					end,
					noFriendsHeaderKey = "Feature.Chat.Label.AddFriends",
					noFriendsTextLabelKey = "Feature.Chat.Text.NoFriends",
					addFriendsBtnLabelKey = "Feature.Chat.Label.AddFriends",
					addFriendsBtnEnabled = isExternalNavigationAvailable[EnumScreens.AddFriends],
				}),
			})

			flag4 = true
		else
			chatContainer = React.createElement(NoConversationsLanding, {
				chatEnabled = isChatEnabled,
				privacySettingsEnabled = privacySettingsEnabled,
				globalRulesEnabled = globalRulesEnabled,
				thirdPartyPrivacySettingsEnabled = thirdPartyPrivacySettingsEnabled,
				canNavigateToPrivacySettings = isExternalNavigationAvailable[EnumScreens.PrivacySettings],
				canNavigateToAddFriends = isExternalNavigationAvailable[EnumScreens.AddFriends],
				onCallToAction = function(kind: string)
					if kind == "privacy" then
						joined.navigateToPrivacy()
					elseif kind == "friends" then
						telemetry.emit(ChatLandingTelemetryEvents.ChatAddFriendsBtnClicked, {})
						screenProps[AppPage.CoHubAddConnections]()
					end
				end,
				fireRenderEvent = function(kind: string)
					local emptyStateType
					if kind == "friends" then
						emptyStateType = EmptyStateType.NoFriendsView
					elseif kind == "privacy" then
						emptyStateType = EmptyStateType.ChatSettingsDisabledView
					elseif kind == "regional" then
						emptyStateType = EmptyStateType.ChatUnavailableRegionView
					else
						emptyStateType = EmptyStateType.EmptyConversationList
					end

					telemetry.emit(ChatLandingTelemetryEvents.ChatEmptyStateScreenRendered, {
						emptyStateType = emptyStateType,
					})
				end,
			})
		end
	else
		local text = `conversationListWithTopBar{joined.filterText}`

		flag4 = true
		flag5 = true
		contentScrollable = true

		chatContainer = React.createElement(
			ConversationListWithTopBar,
			Cryo.Dictionary.join(joined, {
				filterText = joined.isShowingFilterBox and joined.filterText or nil,
				key = text,
				itemList = itemList,
				appLoaded = appLoaded,
				localUserId = localUserId,
				conversationsIsFetching = isFetchingConversations,
				oldestConversationIsFetched = oldestConversationIsFetched,
				entryHeight = yOffset,
				isInExperience = isInExperience,
				isWideMode = isWideMode,
				navigateToConversationFromUserId =
					if PartyPageCarouselExperimentation.getPartyPageCarouselEnabled() then callback2 else nil,

				navigateToQuickStartSquadInviteFriends =
					if PartyPageCarouselExperimentation.getPartyPageCarouselEnabled() then callback else nil,

				showGroupsLink = isExternalNavigationAvailable[EnumScreens.Groups],
				canvasTopPadding = if FFlagAppIaScrollAway and scrollAwayEnabled then joined.topBarHeight else nil,
				pageBackgroundTransparency = if hasThemeBackground then 1 else nil,
				canAccessParty = canAccessParty,
				isPartyQuickStartEnabled = isPartyQuickStartEnabled,
			}, v2)
		)
	end

	if FFlagAppIaScrollAway and FFlagEnableScrollAwayContentScrollableFix then
		useEffect(function()
			if not scrollAwayEnabled then
				return
			end
			VisibilityControl.setContentScrollable(contentScrollable)
		end, { contentScrollable, scrollAwayEnabled })
	end

	if getFFlagChatTabHideGroupsLinkOnVR() and IsVRAppBuild() then
		flag4 = true
	end

	useEffect(function()
		if isInExperience then
			GetTopBarStore(false).setScreenTopBar(EnumScreens.ChatLanding, {
				rightHidden = not flag5,
			})
		end
	end, { flag5, isInExperience })

	local current
	if not flag4 and isExternalNavigationAvailable[EnumScreens.Groups] then
		current = React.createElement(React.Fragment, nil, {
			UIPadding = if FFlagAppIaScrollAway and scrollAwayEnabled
				then React.createElement("UIPadding", {
					PaddingTop = UDim.new(0, joined.topBarHeight),
				})
				else nil,

			groupsLink = React.createElement(ConversationGroupsEntryContainer, {
				entryHeight = yOffset,
			}),
			chatFrame = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, -yOffset),
				Position = UDim2.new(0, 0, 0, yOffset),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			}, { chatContainer = chatContainer }),
		})
	else
		current = chatContainer
	end

	local chatIsVisible = useChatIsVisible()

	React.useEffect(function()
		if chatIsVisible then
			fn(ChatLandingTelemetryEvents.AppChatVisible, {
				isChatEnabled = isChatEnabled,
				isChatLoading = isChatLoading,
				isInConversation =
					if FFlagAppChatVisibleIsInConversation then getIsInConversationForTelemetry(navigation) else nil,
			})
		end
	end, { chatIsVisible, isChatEnabled, isChatLoading })

	if FFlagAppChatPerfTracking then
		React.useEffect(function()
			if not chatIsVisible then
				return
			end

			local v = not currentIsChatLoading and isChatEnabled
			result:debug(
				"TTI Ready Check (ChatLanding): isLoading={}, isChatEnabled={}, itemCount={}, ready={}",
				currentIsChatLoading,
				isChatEnabled,
				#itemList,
				v
			)
			if v and AppChatPerfTracker.isActive(AppChatPerfTracker.Events.ChatLandingTTI) then
				AppChatPerfTracker.finish(AppChatPerfTracker.Events.ChatLandingTTI, {
					numElementsRendered = #itemList,
				})
			end
		end, { chatIsVisible, currentIsChatLoading, isChatEnabled, #itemList })

		if FFlagSignalsNavDeferProjection then
			local current2 = {
				isInteractive = not currentIsChatLoading and isChatEnabled,
				numElementsRendered = #itemList,
			}
			local ref2 = React.useRef(current2)

			if chatIsVisible then
				ref2.current = current2
			end
			useSignalsEffect(isChatVisible, function(flag: boolean)
				if flag then
					local current = ref2.current
					finishChatLandingTTIIfReady(current.isInteractive, current.numElementsRendered) -- inferred equivalent call
				end
			end)
		end
	end
	local ref2 = React.useRef({
		isChatEnabled = isChatEnabled,
		isChatLoading = isChatLoading,
	})
	React.useEffect(function()
		ref2.current = {
			isChatEnabled = isChatEnabled,
			isChatLoading = isChatLoading,
		}
	end, { isChatEnabled, isChatLoading })

	useEffect(function()
		return function()
			if chatIsVisible then
				fn(ChatLandingTelemetryEvents.AppChatClosed, ref2.current)
			end
		end
	end, { chatIsVisible })

	if FFlagSignalsNavP3hMisc then
		local ref3 = React.useRef(nil)
		if chatIsVisible or ref3.current == nil then
			ref3.current = current
		end
		return ref3.current
	end

	return current
end

local function paginatorParameters()
	return { pageSize = 30 }
end

local result2 = compose(
	RoactRodux.connect(nil, mapDispatchToProps),
	RoactPaginator.connect(paginatorParameters)
)(ChatLandingContainer)

local function PaginatorPropsBridge(props)
	local entry = props[RoactPaginator.loadNext]
	local entry2 = props[RoactPaginator.loadPrevious]
	local onPaginatorReady = props.onPaginatorReady
	React.useLayoutEffect(function()
		onPaginatorReady({
			[RoactPaginator.loadNext] = entry,
			[RoactPaginator.loadPrevious] = entry2,
		})
	end, { entry, entry2, onPaginatorReady })
	return nil
end

local result3 = compose(
	RoactRodux.connect(nil, mapDispatchToProps),
	RoactPaginator.connect(paginatorParameters)
)(PaginatorPropsBridge)

local result4 = RoactRodux.connect(nil, mapDispatchToProps)(ChatLandingContainer)

local function ChatLandingContainerWithRetry(p)
	local state, setState = React.useState(0)
	local ref = React.useRef({})
	local onRetryConversations = useCallback(function()
		setState(function(x)
			return x + 1
		end)
	end, {})
	local onPaginatorReady = useCallback(function(current)
		ref.current = current
	end, {})
	local callback = useCallback(function(...)
		local fn = ref.current[RoactPaginator.loadNext]
		if fn then
			return fn(...)
		end
		return nil
	end, {})
	local callback2 = useCallback(function(...)
		local fn = ref.current[RoactPaginator.loadPrevious]
		if fn then
			return fn(...)
		end
		return nil
	end, {})

	return React.createElement(React.Fragment, nil, {
		Paginator = React.createElement(result3, {
			key = state,
			onPaginatorReady = onPaginatorReady,
		}),
		Landing = React.createElement(
			result4,
			Cryo.Dictionary.join(p, {
				[RoactPaginator.loadNext] = callback,
				[RoactPaginator.loadPrevious] = callback2,
				onRetryConversations = onRetryConversations,
			})
		),
	})
end

return if FFlagAppChatConversationLoadRetry then ChatLandingContainerWithRetry else result2