local AppChat = script:FindFirstAncestor("AppChat")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local types = require(AppChat.types)
local SharedFlags = require(parent.SharedFlags)

local Logger = require(parent.Loggers).Logger
local AppChatLogger = require(AppChat.Logger)
local getRoactChatStackNavigator = require(AppChat.getRoactChatStackNavigator)

local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local useHeaderBarHeight = Foundation.Hooks.useHeaderBarHeight
local rootNavigator
local rootNavigator2
local getFFlagAppChatRemoveDynamicRequires = require(AppChat.Flags.getFFlagAppChatRemoveDynamicRequires)
local flag = not getFFlagAppChatRemoveDynamicRequires()
local usePageSideMargin = require(parent.CollectionViews).usePageSideMargin

if not flag then
	rootNavigator = require(AppChat.Navigators.Compact.rootNavigator)
	rootNavigator2 = require(AppChat.Navigators.Wide.rootNavigator)
end

local AnalyticsProvider = require(AppChat.LegacyAnalytics.AnalyticsProvider)
local ChatPlacementContext = require(AppChat.Contexts.ChatPlacementContext)
local LuaAppNavigationContextProvider = require(AppChat.LuaAppNavigationContextProvider)

local setTabBarVisible = require(parent.AppTabBarRodux).Actions.SetTabBarVisible
local RoactChatAnalyticsProvider = require(AppChat.Analytics.RoactChatAnalyticsProvider)
local AppTelemetryLayer = require(AppChat.Telemetry.Layers.AppTelemetryLayer)

local FFlagAppChatPerfTracking = require(AppChat.Flags.FFlagAppChatPerfTracking)
local AppChatPerfTracker = require(AppChat.Telemetry.AppChatPerfTracker)

local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)
local UserInputService = game:GetService("UserInputService")
local memo = React.memo
local useCallback = React.useCallback
local useChatIsVisible = require(AppChat.Hooks.useChatIsVisible)
local useCurrentSquadParentChannelId = require(parent.SquadsCore.Hooks).useCurrentSquadParentChannelId
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useEffect = React.useEffect
local useIsVoiceConnected = require(parent.CrossExperienceVoice).Hooks.useIsVoiceConnected
local usePartyChatReactiveFeatureRestriction = require(AppChat.Hooks.usePartyChatReactiveFeatureRestriction)
local useRef = React.useRef
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useStyle = require(parent.UIBlox).Core.Style.useStyle
local useRobloxLocale = require(AppChat.Hooks.useRobloxLocale)
local FFlagAppChatReactivePaneLayoutOnRotation = SharedFlags.FFlagAppChatReactivePaneLayoutOnRotation
local FFlagKeepSideSheetOpenBesideMenu = SharedFlags.FFlagKeepSideSheetOpenBesideMenu
local layerCollectorProvider = require(parent.UIBlox).Core.Layout.LayerCollector.LayerCollectorProvider
local AppChatNetworking = require(parent.AppChatNetworking)
local InteractionFeedback = require(parent.InteractionFeedback)
local HapticFeedbackConfig = require(AppChat.Utils.HapticFeedback).HapticFeedbackConfig

local createConversation = require(AppChat.Conversations.Thunks.createConversation)
local fetchLatestConversationDetails = require(AppChat.Conversations.Thunks.fetchLatestConversationDetails)
local FFlagAppChatRefreshHistoryOnPush = SharedFlags.FFlagAppChatRefreshHistoryOnPush

local preparePushHistoryRefresh =
	if FFlagAppChatRefreshHistoryOnPush then require(AppChat.Conversations.Thunks.preparePushHistoryRefresh) else nil

local rootedChatDetailsNavigation = require(AppChat.Navigators.rootedChatDetailsNavigation)

local EnumScreens = require(script.Parent.EnumScreens)

local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled
local GetFFlagEnableCrossExpVoice = require(parent.SharedFlags).GetFFlagEnableCrossExpVoice
local FFlagAppChatReactiveFeatureRestrictions = SharedFlags.FFlagAppChatReactiveFeatureRestrictions

local EnteredChatFromEntryPoint = require(AppChat.Actions.EnteredChatFromEntryPoint)
local NavigateIntoChat = require(AppChat.Actions.NavigateIntoChat)

local getFFlagFixChatsBottomInsetBackgroundColor = require(AppChat.Flags.getFFlagFixChatsBottomInsetBackgroundColor)
local FFlagAppChatFoundationHeaderBar = require(AppChat.Flags.FFlagAppChatFoundationHeaderBar)

local GetOverlayStore = require(AppChat.Stores.GetOverlayStore)
local navigateWithOsaGate = require(AppChat.Utils.navigateWithOsaGate)
local FFlagAppChatShowOSAOnPageEntry = SharedFlags.FFlagAppChatShowOSAOnPageEntry
local FFlagEnableHeaderBarButtonsUpdate = SharedFlags.FFlagEnableHeaderBarButtonsUpdate
local FFlagLuaAppCompositionAppChat = SharedFlags.FFlagLuaAppCompositionAppChat
local FFlagChatPushUpsellPromptsEnabled = SharedFlags.FFlagChatPushUpsellPromptsEnabled

local useSignalState = require(parent.SignalsReact).useSignalState
local GetLastEntryPointStore = require(AppChat.Stores.GetLastEntryPointStore)

local Constants = require(AppChat.Constants)

local NAV_BAR_WITH_FACEPILE_SIZE = Constants.NAV_BAR_WITH_FACEPILE_SIZE

local v = {
	logger = Logger,
	navigateToLuaAppPages = nil,
	parameters = nil,
	rnBypassActionSignal = nil,
	setActiveConversationId = nil,
	setBackButtonEnabled = nil,
	setTabBarVisible = function() end,
	setInitialConversationId = function(_) end,
	wideMode = false,
	notificationCount = 0,
	navigateToRootStack = nil,
	androidBackButtonSignal = nil,
	initialConversationId = "",
	requestedRoute = nil,
	chatPlacement = ChatPlacementContext.Enum.Unknown,
}

local function useReactivePaneRestore(node)
	local ref = useRef(if node.parameters then node.parameters.conversationId else nil)
	local callback = useCallback(function(p)
		ref.current = p

		local setActiveConversationId = node.setActiveConversationId
		if setActiveConversationId then
			setActiveConversationId(p)
		end
	end, { node.setActiveConversationId })

	local ref2 = useRef(node.navigateToRootStack)
	ref2.current = node.navigateToRootStack
	local callback2 = useCallback(function(...)
		local current = ref2.current
		if current then
			current(...)
		end
	end, {})

	local v = if node.navigateToRootStack then callback2 else node.navigateToRootStack

	return ref, callback, v
end

function AppChatEntryPoint(p)
	local joined = Cryo.Dictionary.join(v, p)
	local placementInExperience = ChatPlacementContext.isPlacementInExperience(joined.chatPlacement)
	if FFlagAppChatReactiveFeatureRestrictions then
		usePartyChatReactiveFeatureRestriction(joined.isVisible and not placementInExperience)
	end
	local tokens = useTokens()
	if flag then
		rootNavigator = require(AppChat.Navigators.Compact.rootNavigator)
		rootNavigator2 = require(AppChat.Navigators.Wide.rootNavigator)
	end

	local v2 = useSelector(useCallback(function(p)
		return p.LocalUserId
	end, {})) or joined.localUserId
	local v3 = useSelector(useCallback(function(p)
		return p.GlobalGuiInset
	end, {})) or { bottom = 0 }
	local entryPoint = useSignalState(GetLastEntryPointStore(false).getLastEntryPoint)

	local dispatch = useDispatch()

	useEffect(function()
		dispatch(AppChatNetworking.rodux.GetChatLandingModal.API(placementInExperience)):catch(function(err)
			AppChatLogger:warning("Error in GetChatLandingModal request. Error: {}", tostring(err))
		end)
	end, { dispatch, v2, placementInExperience })

	local chatIsVisible = useChatIsVisible()

	local v4 = FFlagAppChatReactivePaneLayoutOnRotation or FFlagKeepSideSheetOpenBesideMenu and placementInExperience

	local reactivePaneRestore
	local setActiveConversationId, v5

	if v4 then
		reactivePaneRestore, setActiveConversationId, v5 = useReactivePaneRestore(joined)
	else
		setActiveConversationId = joined.setActiveConversationId
		v5 = joined.navigateToRootStack
	end

	local result = React.useMemo(function()
		local appContainer = RoactNavigation.createAppContainer(
			getRoactChatStackNavigator(
				joined.wideMode and rootNavigator2 or rootNavigator,
				v5,
				joined.androidBackButtonSignal,
				joined.androidBackButtonConnection
			)
		)

		local restoreParameters
		if reactivePaneRestore and reactivePaneRestore.current then
			restoreParameters = { conversationId = reactivePaneRestore.current }
		end

		return {
			container = appContainer,
			restoreParameters = restoreParameters,
		}
	end, {
		joined.wideMode,
		rootNavigator2,
		rootNavigator,
		v5,
		joined.androidBackButtonSignal,
		joined.androidBackButtonConnection,
		reactivePaneRestore,
	})

	local ref = useRef(nil)

	if not FFlagAppChatReactivePaneLayoutOnRotation and not placementInExperience and ref.current == nil then
		ref.current = RoactNavigation.createAppContainer(
			getRoactChatStackNavigator(
				joined.wideMode and rootNavigator2 or rootNavigator,
				joined.navigateToRootStack,
				joined.androidBackButtonSignal,
				joined.androidBackButtonConnection
			)
		)
	end

	local v6
	if placementInExperience or FFlagAppChatReactivePaneLayoutOnRotation then
		v6 = result.container
	else
		v6 = ref.current
	end

	local ref2 = useRef(false)
	local ref3 = useRef(nil)
	local ref4 = useRef(function(...) end)

	useEffect(function()
		if joined.logger then
			AppChatLogger:setParent(joined.logger)
		end
	end, { joined.logger })

	local callback = useCallback(function(p)
		if not ref2.current then
			return
		end

		if ref4.current then
			ref4.current(p)
		end
	end, { ref2, ref4 })

	local navigateToLuaAppPages = joined.navigateToLuaAppPages
	useEffect(function()
		local overlayStore = GetOverlayStore(false)
		overlayStore.setOverlayDefaultProps({
			onViewUserProfile =
				if navigateToLuaAppPages then navigateToLuaAppPages[EnumScreens.ViewUserProfile] else nil,
		})
	end, { navigateToLuaAppPages })

	local callback2 = useCallback(function(conversationId)
		return RoactNavigation.Actions.navigate({
			routeName = EnumScreens.ChatConversation,
			params = { conversationId = conversationId },
		})
	end, {})
	local callback3 = useCallback(function(conversationId, extraParams)
		local actions = {
			RoactNavigation.Actions.navigate({
				routeName = EnumScreens.ChatConversation,
				params = { conversationId = conversationId },
			}),
			RoactNavigation.Actions.navigate({
				routeName = EnumScreens.SquadLobby,
				params = {
					conversationId = conversationId,
					extraParams = extraParams,
				},
			}),
		}

		if joined.wideMode then
			return RoactNavigation.Actions.navigate({
				routeName = EnumScreens.ChatLanding,
				params = { conversationId = conversationId },
				action = RoactNavigation.StackActions.reset({
					index = 2,
					actions = actions,
				}),
			})
		end

		table.insert(
			actions,
			1,
			RoactNavigation.Actions.navigate({ routeName = EnumScreens.ChatLanding })
		)

		return RoactNavigation.Actions.navigate({
			routeName = EnumScreens.ChatLandingStack,
			params = { conversationId = conversationId },
			action = RoactNavigation.StackActions.reset({
				index = 3,
				actions = actions,
			}),
		})
	end, { joined.wideMode })

	local callback4 = useCallback(function(p)
		return dispatch(createConversation("one_to_one", { p }))
	end, { dispatch })

	local fetchLatestConversationDetails2 = useCallback(function(p: string)
		return dispatch(fetchLatestConversationDetails(p))
	end, { dispatch })

	local externalDispatchConnector = useCallback(
		function(callback)
			ref4.current = callback
			if not joined.updateExternalNavigationForScreen then
				return function()
					ref4.current = nil
				end
			end
			local updateExternalNavigationForScreen = joined.updateExternalNavigationForScreen

			if GetFFlagIsSquadEnabled() then
				updateExternalNavigationForScreen(function(p)
					local conversationId = p.conversationId
					local omit = Cryo.Dictionary.omit(p, "conversationId")
					if FFlagAppChatShowOSAOnPageEntry then
						navigateWithOsaGate({
							conversationId = conversationId,
							dispatch = dispatch,
							onAccepted = function()
								callback(callback3(conversationId, omit))
							end,
							requireMultiUserForU13 = true,
						})
					else
						callback(callback3(conversationId, omit))
					end
				end, EnumScreens.SquadLobby)
			end

			updateExternalNavigationForScreen(function(params)
				if not params or not params.conversationId then
					return
				end

				if rootedChatDetailsNavigation.tryNavigateToRootedChatDetails({
					callback = callback,
					dispatch = dispatch,
					fetchLatestConversationDetails = fetchLatestConversationDetails2,
				}, params) then
					return
				end

				callback(RoactNavigation.Actions.navigate({
					routeName = EnumScreens.ChatDetails,
					params = params,
				}))
			end, EnumScreens.ChatDetails)

			updateExternalNavigationForScreen(function(data)
				local conversationId = data and data.conversationId
				if conversationId then
					local fn = if FFlagAppChatRefreshHistoryOnPush and data.isPushNotification
						then dispatch(preparePushHistoryRefresh(conversationId))
						else nil

					if FFlagAppChatShowOSAOnPageEntry then
						navigateWithOsaGate({
							conversationId = conversationId,
							dispatch = dispatch,
							afterAcceptedWithDetails = if FFlagAppChatRefreshHistoryOnPush then fn else nil,
							onAccepted = function()
								if FFlagAppChatPerfTracking then
									AppChatPerfTracker.start(AppChatPerfTracker.Events.ChatConversationTTI, {
										conversationId = conversationId,
									})
								end
								callback(callback2(conversationId))
							end,
						})
						return
					end
					if FFlagAppChatPerfTracking then
						AppChatPerfTracker.start(AppChatPerfTracker.Events.ChatConversationTTI, {
							conversationId = conversationId,
						})
					end
					fetchLatestConversationDetails2(conversationId)
						:andThen(function(flag)
							AppChatLogger:info(
								"Successfully fetched conversation details for conversationId {} for external navigation",
								conversationId
							)
							callback(callback2(conversationId))
							if FFlagAppChatRefreshHistoryOnPush and fn and flag then
								fn()
							end
						end)
						:catch(function(err)
							AppChatLogger:warning(
								"Error in fetchLatestConversationDetails request before navigate to conversation. error: {}",
								tostring(err)
							)
							if FFlagAppChatPerfTracking then
								AppChatPerfTracker.cancel(AppChatPerfTracker.Events.ChatConversationTTI, {
									conversationId = conversationId,
								})
							end
						end)

					return
				end

				local userId = data and data.userId
				if not userId then
					return
				end
				spawn(function()
					callback4(userId)
						:andThen(function(p)
							if FFlagAppChatPerfTracking then
								AppChatPerfTracker.start(AppChatPerfTracker.Events.ChatConversationTTI, {
									conversationId = p.id,
								})
							end
							AppChatLogger:info(
								"Successfully fetched conversation details for userId {} for external navigation",
								userId
							)
							if FFlagAppChatShowOSAOnPageEntry then
								navigateWithOsaGate({
									conversationId = p.id,
									dispatch = dispatch,
									onAccepted = function()
										callback(callback2(p.id))
									end,
								})
							else
								callback(callback2(p.id))
							end
						end)
						:catch(function(err)
							AppChatLogger:warning(
								"Error in CreateConversation request before navigate to conversation. error: {}",
								tostring(err)
							)
						end)
				end)
			end, EnumScreens.ChatConversation)

			updateExternalNavigationForScreen(function(params)
				callback(RoactNavigation.Actions.navigate({
					routeName = EnumScreens.ChatLanding,
					params = params,
				}))
				if joined.wideMode then
					callback(RoactNavigation.Actions.navigate({
						routeName = EnumScreens.EmptyConversation,
					}))
				end
			end, EnumScreens.ChatLanding)

			return function()
				updateExternalNavigationForScreen(nil, EnumScreens.ChatLanding)
				updateExternalNavigationForScreen(nil, EnumScreens.ChatDetails)
				updateExternalNavigationForScreen(nil, EnumScreens.ChatConversation)
				if GetFFlagIsSquadEnabled() then
					updateExternalNavigationForScreen(nil, EnumScreens.SquadLobby)
				end
				ref4.current = nil
			end
		end,
		{
			ref4,
			callback4,
			dispatch,
			fetchLatestConversationDetails2,
			callback2,
			callback3,
			joined.updateExternalNavigationForScreen,
			joined.wideMode,
		}
	)

	local callback5 = useCallback(function(event)
		if ref3.current then
			ref3.current:disconnect()
			ref3.current = nil
		end

		if event then
			ref3.current = event:connect(callback)
		end
	end, { ref3, callback })

	useEffect(function()
		ref2.current = true
		callback5(joined.rnBypassActionSignal)

		return function()
			ref2.current = false
			callback5(nil)

			dispatch(EnteredChatFromEntryPoint())
		end
	end, {})

	useEffect(function()
		if joined.initialConversationId and joined.initialConversationId ~= "" and placementInExperience then
			dispatch(NavigateIntoChat({
				screen = EnumScreens.ChatConversation,
				params = { userId = v2, conversationId = joined.initialConversationId },
			}))
			joined.setInitialConversationId("")
		end

		return function() end
	end, { dispatch, v2, joined.initialConversationId, joined.setInitialConversationId })

	useEffect(function()
		if joined.requestedRoute and placementInExperience then
			dispatch(NavigateIntoChat(joined.requestedRoute))
			if joined.clearRequestedRoute then
				joined.clearRequestedRoute()
			end
		end

		return function() end
	end, {
		dispatch,
		placementInExperience,
		joined.requestedRoute,
		joined.clearRequestedRoute,
	})

	local conversationId
	local isVoiceConnected
	if GetFFlagIsSquadEnabled() then
		conversationId = useCurrentSquadParentChannelId()
		if GetFFlagEnableCrossExpVoice() then
			isVoiceConnected = useIsVoiceConnected()
		end
	end

	useEffect(function()
		if
			GetFFlagIsSquadEnabled()
			and placementInExperience
			and joined.initialConversationId == ""
			and joined.requestedRoute == nil
			and conversationId
		then
			if GetFFlagEnableCrossExpVoice() and isVoiceConnected then
				dispatch(NavigateIntoChat({
					screen = EnumScreens.SquadLobby,
					params = { userId = v2, conversationId = conversationId },
				}))
			else
				dispatch(NavigateIntoChat({
					screen = EnumScreens.ChatConversation,
					params = { userId = v2, conversationId = conversationId },
				}))
			end
		end
	end, {})

	useEffect(function()
		callback5(joined.rnBypassActionSignal)
	end, { joined.rnBypassActionSignal, callback5 })

	local pageSideMargin = usePageSideMargin(v6.current, FFlagLuaAppCompositionAppChat)
	local result2 = React.useMemo(function()
		return {
			outer = if placementInExperience then 12 else pageSideMargin,
			inner = if placementInExperience then 12 else pageSideMargin,
			default = 12,
		}
	end, { pageSideMargin, placementInExperience })

	local headerBarHeight = if FFlagAppChatFoundationHeaderBar then useHeaderBarHeight() else nil

	local style = useStyle()

	local setTabBarVisible2 = useCallback(function(tabBarVisible)
		dispatch(setTabBarVisible(tabBarVisible))
	end, { dispatch })

	local topBarHeight = if FFlagAppChatFoundationHeaderBar
		then headerBarHeight
		else math.max(
			UserInputService.NavBarSize.Y,
			if tokens then tokens.Size.Size_1400 else NAV_BAR_WITH_FACEPILE_SIZE
		)
	local size_100 = if FFlagEnableHeaderBarButtonsUpdate then tokens.Size.Size_100 else nil
	local renderChatLandingPrompts = if FFlagChatPushUpsellPromptsEnabled then joined.renderChatLandingPrompts else nil
	local function createScreenProps()
		return {
			navigateToLuaAppPages = joined.navigateToLuaAppPages,
			topBarHeight = topBarHeight,
			wideMode = joined.wideMode,
			isInExperience = placementInExperience,
			isVisible = joined.isVisible,
			notificationCount = joined.notificationCount,
			appChatOuterPadding = result2.outer,
			appChatInnerPadding = result2.inner,
			appChatDefaultPadding = result2.default,
			topBarUtilityIconSideMargin = size_100,
			showSearchRow = placementInExperience,
			navigateToRootStack = joined.navigateToRootStack,
			navigateToAddFriends = joined.navigateToAddFriends,
			renderChatLandingPrompts = renderChatLandingPrompts,
		}
	end

	local screenProps
	if FFlagAppChatFoundationHeaderBar then
		screenProps = React.useMemo(createScreenProps, {
			joined.navigateToLuaAppPages,
			topBarHeight,
			joined.wideMode,
			placementInExperience,
			joined.isVisible,
			joined.notificationCount,
			result2,
			size_100,
			placementInExperience,
			joined.navigateToRootStack,
			joined.navigateToAddFriends,
			renderChatLandingPrompts,
		})
	else
		screenProps = createScreenProps()
	end

	local navigation = React.createElement(v6, {
		externalDispatchConnector = externalDispatchConnector,
		parameters = if v4 then result.restoreParameters else joined.parameters,
		setActiveConversationId = setActiveConversationId,
		setBackButtonEnabled = joined.setBackButtonEnabled,
		setTabBarVisible = setTabBarVisible2,
		chatIsVisible = chatIsVisible,
		screenProps = screenProps,
	})

	local navigation2 = React.createElement(LuaAppNavigationContextProvider, {
		navigateToLuaAppPages = joined.navigateToLuaAppPages,
		dispatch = dispatch,
	}, { navigation = navigation })

	local value = React.useMemo(function()
		return { chatPlacement = joined.chatPlacement }
	end, { joined.chatPlacement })

	local navigation3 = React.createElement(ChatPlacementContext.Provider, { value = value }, {
		navigation = navigation2,
	})
	local navigation4 = React.createElement(
		InteractionFeedback.InteractionFeedbackContext.Provider,
		{ value = HapticFeedbackConfig },
		{ navigation = navigation3 }
	)

	if not placementInExperience then
		navigation4 = React.createElement(layerCollectorProvider, {}, { navigation = navigation4 })
	end

	local locale = useRobloxLocale()

	local playSessionId = RbxAnalyticsService:GetPlaySessionId()
	local currentSquadId = if GetFFlagIsSquadEnabled()
		then useSelector(function(p)
			local currentSquad = p.Squad and p.Squad.Squad and p.Squad.Squad.currentSquad
			return if currentSquad and currentSquad.squadId then currentSquad.squadId else nil
		end)
		else nil

	local value2 = React.useMemo(function()
		return {
			context = "platformChat",
			locale = locale,
			entryPoint = entryPoint or "unknown",
			userId = v2,
			playSessionId = playSessionId,
			currentSquadId = currentSquadId,
			placement = joined.chatPlacement,
		}
	end, { locale, entryPoint, v2, playSessionId, currentSquadId, joined.chatPlacement })

	local element = React.createElement(AnalyticsProvider, {
		localUserId = v2,
		entryPoint = entryPoint,
	}, {
		telemetry = React.createElement(AppTelemetryLayer.Provider, { value = value2 }, {
			navigation = navigation4,
			BottomInsetBackground = if v3.bottom > 0
				then React.createElement("Frame", {
					BackgroundColor3 = if getFFlagFixChatsBottomInsetBackgroundColor()
						then style.Theme.BackgroundDefault.Color
						else style.Theme.NavigationBar.Color,
					BackgroundTransparency = if getFFlagFixChatsBottomInsetBackgroundColor()
						then style.Theme.BackgroundDefault.Transparency
						else style.Theme.NavigationBar.Transparency,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 0, 1, 0),
					Size = UDim2.new(1, 0, 0, v3.bottom),
					ZIndex = 3,
				})
				else nil,
		}),
	})

	if FFlagAppChatPerfTracking then
		useEffect(function()
			AppChatPerfTracker.setSharedContext({
				placement = joined.chatPlacement,
				entryPoint = entryPoint,
				hasActiveParty = currentSquadId ~= nil,
			})
		end, { joined.chatPlacement, entryPoint, currentSquadId })
	end

	return React.createElement(RoactChatAnalyticsProvider, { entryPoint = entryPoint }, { element })
end

return memo(AppChatEntryPoint)