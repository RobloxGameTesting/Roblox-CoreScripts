local SessionService = game:GetService("SessionService")

local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local Responsive = require(parent.Responsive)
local UIBlox = require(parent.UIBlox)
local UserLib = require(parent.UserLib)
local RoactUtils = require(parent.RoactUtils)
local SocialCommon = require(parent.SocialCommon)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local Constants = UIBlox.App.Style.Constants

local AppSessionService = require(parent.RoactServiceTags).AppSessionService
local RoactServices = require(parent.RoactServices).RoactServices

local GetAppLoadedStore = require(AppChat.Stores.GetAppLoadedStore)
local EnteredChatFromEntryPoint = require(AppChat.Actions.EnteredChatFromEntryPoint)

local InExperienceAppChatContainer = require(AppChat.App.InExperienceAppChatContainer)
local useIsChatBesideSideSheet = require(AppChat.App.useIsChatBesideSideSheet)
local getAllFriendsAsync = require(AppChat.Conversations.Thunks.getAllFriendsAsync)
local getLocalUserFriendsCount = require(AppChat.Conversations.Thunks.getLocalUserFriendsCount)
local GetLocalUser = UserLib.Thunks.GetLocalUser

local LayerCollectorProvider = UIBlox.Core.Layout.LayerCollector.LayerCollectorProvider

local AppChatToastManagerInExp = require(AppChat.App.AppChatToastManagerInExp)
local AppChatPersistentEventReceivers = require(AppChat.Components.EventReceivers.AppChatPersistentEventReceivers)
local useIsAppChatVisible = require(AppChat.App.Hooks.useIsAppChatVisible)
local usePreventExperienceControls = require(AppChat.App.Hooks.usePreventExperienceControls)
local useAppChatUpdateSession = require(AppChat.Hooks.useAppChatUpdateSession)
local usePartyChatReactiveFeatureRestriction = require(AppChat.Hooks.usePartyChatReactiveFeatureRestriction)

local Style = require(parent.Style)
local UiModeStyleProvider = Style.UiModeStyleProvider
local DesignTokenProvider = Style.DesignTokenProvider
local SquadEventReceiver = require(parent.SquadsCore.SquadEventReceiver)
local SquadOverlay = require(parent.SquadsCore.SquadOverlay)

local useParentContainerVisibilitySignal = require(AppChat.App.Hooks.useParentContainerVisibilitySignal)
local ParentContainerContext = require(AppChat.Contexts.ParentContainer.ParentContainerContext)
local Foundation = require(parent.Foundation)
local ColorMode = Foundation.Enums.ColorMode
local OverlayHost = require(AppChat.Components.OSA.OverlayHost)

local defineFastFlag = game:DefineFastFlag("DebugAppChatDisplayOnJoin", false)
local defineFastInt = game:DefineFastInt("AppChatInExperienceDisplayOrder", 5)
local FFlagAppChatReactiveFeatureRestrictions = require(parent.SharedFlags).FFlagAppChatReactiveFeatureRestrictions
local FFlagKeepSideSheetOpenBesideMenu = require(parent.SharedFlags).FFlagKeepSideSheetOpenBesideMenu
local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled
local FFlagAppChatGateInExpSquadEventReceiver = require(AppChat.Flags.FFlagAppChatGateInExpSquadEventReceiver)
local FFlagFriendsCallingClientGate_DEV = require(parent.SharedFlags).FFlagFriendsCallingClientGate_DEV

local AppChatOpenConversationEventReceiver = if FFlagFriendsCallingClientGate_DEV
	then require(AppChat.Components.EventReceivers.AppChatOpenConversationEventReceiver)
	else nil

local GetFFlagAppChatInExpToastSnoozeMenuDismissFix = require(parent.SharedFlags).GetFFlagAppChatInExpToastSnoozeMenuDismissFix
local PartyPageCarouselExperimentation = require(parent.SocialExperiments).PartyPageCarouselExperimentation
local FFlagEnableAppChatSnoozeMenuFocus = require(parent.SharedFlags).FFlagEnableAppChatSnoozeMenuFocus
local isSideSheetEnabled = require(parent.InExperienceSideSheetUtils.isSideSheetEnabled)
local FFlagEnableDrawerAnimatingHook = require(parent.SharedFlags).FFlagEnableDrawerAnimatingHook

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local FocusRoot = FocusNavigationUtils.FocusRoot
local InputHandlers = require(parent.InputHandlers)

local notificationSnoozeMenuVisibleSignal = require(parent.ToastNotification).Signals.NotificationSnoozeMenuVisibleSignal
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local Drawer = require(parent.Drawer)
local useDrawerVisible = Drawer.Hooks.useDrawerVisible
local useDrawerAnimating = Drawer.Hooks.useDrawerAnimating

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

function wrapWithFocusRoot(children, eventHandlers, state)
	return React.createElement(FocusRoot, {
		eventHandlers = eventHandlers,
		eventMap = eventMap,
		isAutoFocusRoot = not FFlagEnableAppChatSnoozeMenuFocus or state,
		isIsolated = true,
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
	}, children)
end

function InExperienceAppChat()
	local ref = React.useRef(nil)
	local dispatch = useDispatch()
	local isAppChatVisible, hideAppChat = useIsAppChatVisible(defineFastFlag)
	local parentContainer = React.useContext(ParentContainerContext)
	local showParentContainer = parentContainer.showParentContainer
	local hideParentContainer = parentContainer.hideParentContainer
	local updateCurrentSquadId = parentContainer.updateCurrentSquadId
	local visibilitySignal = parentContainer.visibilitySignal
	local requestedRouteSignal = parentContainer.requestedRouteSignal
	local getRequestedRoute = parentContainer.getRequestedRoute
	local clearRequestedRoute = parentContainer.clearRequestedRoute
	local initialConversationId, setInitialConversationId = React.useState("")
	local requestedRoute, setRequestedRoute = React.useState(getRequestedRoute())
	local state, setState = React.useState(true)

	local isChatBesideSideSheet = if FFlagKeepSideSheetOpenBesideMenu then useIsChatBesideSideSheet() else false
	local drawerVisible, drawerAnimating
	if isSideSheetEnabled and FFlagEnableDrawerAnimatingHook then
		drawerVisible = useDrawerVisible()
		drawerAnimating = useDrawerAnimating()
	end
	useParentContainerVisibilitySignal()
	useAppChatUpdateSession(isAppChatVisible)
	usePreventExperienceControls(isAppChatVisible)
	if FFlagAppChatReactiveFeatureRestrictions then
		usePartyChatReactiveFeatureRestriction(isAppChatVisible)
	end

	React.useEffect(function()
		if isAppChatVisible then
			GetAppLoadedStore(false).setAppLoaded(true)
			dispatch(getAllFriendsAsync())

			if PartyPageCarouselExperimentation.getPartyPageCarouselEnabled() then
				dispatch(getLocalUserFriendsCount())
			end
		end
	end, { dispatch, isAppChatVisible })

	React.useEffect(function()
		dispatch(GetLocalUser())
	end, { dispatch })
	React.useEffect(function()
		local connection = visibilitySignal:connect(function(flag)
			if not flag and ref.current then
				ref.current.Enabled = false
			end
		end)

		return function()
			connection:disconnect()
		end
	end, { visibilitySignal })

	React.useEffect(function()
		local connection = requestedRouteSignal:connect(function(p)
			setRequestedRoute(p)
		end)

		return function()
			connection:disconnect()
		end
	end, { requestedRouteSignal })

	if GetFFlagIsSquadEnabled() then
		local result = useSelector(function(p)
			local currentSquad = p.Squad and p.Squad.Squad and p.Squad.Squad.currentSquad
			return if currentSquad and currentSquad.squadId then currentSquad.squadId else ""
		end)

		React.useEffect(function()
			updateCurrentSquadId(result)
		end, { result, updateCurrentSquadId })
	end

	local v = if GetFFlagIsSquadEnabled()
		then useSelector(function(p)
			return p.Squad.SquadPrompt.arguments
		end)
		else nil

	local eventHandlers = React.useMemo(function()
		local byNavigateBack = {}
		byNavigateBack[FocusNavigationEventNameEnum.NavigateBack] = {
			handler = InputHandlers.onRelease(function(object)
				hideParentContainer()
				object:cancel()
			end),
		}
		return byNavigateBack
	end, { hideParentContainer })

	local appPolicy = useAppPolicy(function(p)
		return p.getCanAccessParty()
	end)

	local promptType = GetFFlagIsSquadEnabled() and v and v.promptType

	if FFlagEnableAppChatSnoozeMenuFocus then
		React.useEffect(function()
			local connection = notificationSnoozeMenuVisibleSignal:connect(function(p)
				setState(not p.visible)
			end)
			return function()
				connection:disconnect()
			end
		end, {})
	end

	local navigateToChat = React.useCallback(function(p: string, p2)
		local function openLegacyAppChat() -- 1 equivalent call inferred from this helper
			showParentContainer()
			setInitialConversationId(p)
			dispatch(
				EnteredChatFromEntryPoint(
					if FFlagFriendsCallingClientGate_DEV and p2 then p2 else SocialCommon.Enums.ChatEntryPointNames.ToastInExp
				)
			)
		end
		return parentContainer.openFriendsChatConversation(p):andThen(function(p)
			if not p then
				openLegacyAppChat() -- inferred equivalent call
			end
			return p
		end)
	end, {
		dispatch,
		parentContainer.openFriendsChatConversation,
		showParentContainer,
	})

	if isSideSheetEnabled and FFlagEnableDrawerAnimatingHook then
		React.useEffect(function()
			setState(not drawerVisible and not drawerAnimating)
		end, { drawerVisible, drawerAnimating })
	end

	local currentAppPolicy = appPolicy
	if FFlagAppChatGateInExpSquadEventReceiver then
		currentAppPolicy = GetFFlagIsSquadEnabled() and appPolicy
	end

	local displayOrder = defineFastInt
	local insets = Enum.ScreenInsets.CoreUISafeInsets
	if isAppChatVisible and isChatBesideSideSheet then
		displayOrder = require(parent.InExperienceSideSheetStore.Constants).FriendsChatDisplayOrder

		insets = Enum.ScreenInsets.DeviceSafeInsets
	end

	local children = {
		SquadEventReceiver = if currentAppPolicy then React.createElement(SquadEventReceiver) else nil,
		AppChatPersistentEventReceivers = React.createElement(AppChatPersistentEventReceivers, {
			isInExperience = true,
		}),
		AppChatToastManagerInExp = React.createElement(AppChatToastManagerInExp, {
			hideAllChatToasts = if GetFFlagAppChatInExpToastSnoozeMenuDismissFix() then nil else isAppChatVisible,
			isAppChatVisible = if GetFFlagAppChatInExpToastSnoozeMenuDismissFix() then isAppChatVisible else nil,
			navigateToChat = navigateToChat,
		}),
		AppChatOpenConversationEventReceiver = if AppChatOpenConversationEventReceiver
			then React.createElement(AppChatOpenConversationEventReceiver, {
				navigateToChat = navigateToChat,
			})
			else nil,

		AppChatContainer = React.createElement(UiModeStyleProvider, {
			style = {
				themeName = ColorMode.Dark,
				fontName = Constants.FontName.Gotham,
			},
		}, {
			React.createElement(DesignTokenProvider, { tokenMappers = {} }, {
				AppChatScreenGui = if isAppChatVisible or promptType
					then React.createElement(
						"ScreenGui",
						{
							ResetOnSpawn = false,
							ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
							ScreenInsets = insets,
							DisplayOrder = displayOrder,
							ref = ref,
						},
						wrapWithFocusRoot({
							SquadOverlay = if promptType then React.createElement(SquadOverlay) else nil,
							AppChat = if isAppChatVisible
								then React.createElement(LayerCollectorProvider, {}, {
									containerRef = React.createElement(
										Responsive.ContainerRef.Provider,
										{ value = ref },
										{
											React.createElement(RoactServices.ServiceProvider, {
												services = { [AppSessionService] = SessionService },
											}, {
												InExperienceAppChatContainer = React.createElement(InExperienceAppChatContainer, {
													hideAppChat = hideAppChat,
													initialConversationId = initialConversationId,
													setInitialConversationId = setInitialConversationId,
													requestedRoute = requestedRoute,
													clearRequestedRoute = clearRequestedRoute,
												}),
											}),
										}
									),
								})
								else nil,
						}, eventHandlers, state)
					)
					else nil,
			}),
		}),
	}

	children.OverlayHost = React.createElement(OverlayHost, {
		providers = {
			{ class = Foundation.FoundationProvider, props = { colorMode = ColorMode.Dark } },
		},
	})

	return React.createElement(React.Fragment, {}, children)
end

return InExperienceAppChat