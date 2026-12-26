local NotificationService = game:GetService("NotificationService")
local Players = game:GetService("Players")

local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppCommonLib = require(parent.AppCommonLib)
local FormFactor = require(parent.FormFactor)
local React = require(parent.React)
local RealtimeDelivery = require(parent.RealtimeDelivery)
local Responsive = require(parent.Responsive)
local RoactUtils = require(parent.RoactUtils)
local SharedFlags = require(parent.SharedFlags)
local Foundation = require(parent.Foundation)
local IconSize = Foundation.Enums.IconSize
local IconButton = Foundation.IconButton
local IconName = Foundation.Enums.IconName
local ButtonSize = Foundation.Enums.ButtonSize
local ButtonVariant = Foundation.Enums.ButtonVariant
local Loading = Foundation.Loading
local useSignalState = require(parent.SignalsReact).useSignalState

local SetFormFactor = FormFactor.Actions.SetFormFactor

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

local AppChatEntryPoint = require(AppChat.AppChatEntryPoint)
local ChatEventReceiver = require(AppChat.Components.EventReceivers.ChatEventReceiver)
local ChatExternalEventReceiver = require(AppChat.App.Components.ChatExternalEventReceiver)
local ChatPlacementContext = require(AppChat.Contexts.ChatPlacementContext)
local InExperienceAppChatModal = require(AppChat.App.InExperienceAppChatModal)
local useParentContainerExtents = require(AppChat.Contexts.ParentContainer.useParentContainerExtents)
local Container = require(AppChat.Components.ExternalNavigationHandler.Container)
local useExternalNavigationByScreen = require(AppChat.Hooks.useExternalNavigationByScreen)
local useAppChatIsWideMode = require(AppChat.Hooks.useAppChatIsWideMode)
local useIsChatBesideSideSheet = require(AppChat.App.useIsChatBesideSideSheet)

local ParentContainerContext = require(AppChat.Contexts.ParentContainer.ParentContainerContext)

local LocalPlayer = Players.LocalPlayer
local RobloxEventReceiver = RealtimeDelivery.RobloxEventReceiver
local Signal = AppCommonLib.Signal
local SquadAppChatEventReceiver = require(parent.SquadsCore.Components).SquadAppChatEventReceiver
local useMemo = React.useMemo
local useState = React.useState
local useEffect = React.useEffect
local useCallback = React.useCallback
local useContext = React.useContext
local useRef = React.useRef

local defineFastInt = game:DefineFastInt("AppChatInExperienceMountMinLoadingTimeMs", 0)

local FFlagAppChatInExpSelectChatMembersMobileHeight = require(AppChat.Flags.FFlagAppChatInExpSelectChatMembersMobileHeight)
local FFlagSquadAppChatRTNFix = SharedFlags.FFlagSquadAppChatRTNFix
local FFlagKeepSideSheetOpenBesideMenu = SharedFlags.FFlagKeepSideSheetOpenBesideMenu
local FIntAppChatWideBreakpointMinHeight = require(AppChat.Flags.FIntAppChatWideBreakpointMinHeight)
local FIntAppChatWideBreakpointMinWidth = require(AppChat.Flags.FIntAppChatWideBreakpointMinWidth)
local PartyPageCarouselExperimentation = require(parent.SocialExperiments).PartyPageCarouselExperimentation
local FFlagDebugAppChatEnableDomLocators = require(AppChat.Flags.FFlagDebugAppChatEnableDomLocators)
local GetRootedNavigationStore = require(AppChat.Stores.GetRootedNavigationStore)
local DomLocators = require(AppChat.Utils.DomLocators)

local function hasRoomForWideChat(vector: Vector2): boolean -- 3 equivalent calls inferred from this helper
	return vector.Y > 0
		and vector.X >= vector.Y
		and vector.X >= FIntAppChatWideBreakpointMinWidth
		and vector.Y >= FIntAppChatWideBreakpointMinHeight
end

local function getEnumScreens() -- 1 equivalent call inferred from this helper
	return require(AppChat.EnumScreens)
end

return function(props)
	local dispatch = useDispatch()
	local hideParentContainer = useContext(ParentContainerContext).hideParentContainer
	local activeConversationId, setActiveConversationId = useState(0)
	local navigationByScreen, updateExternalNavigationForScreen = useExternalNavigationByScreen()
	local signal = useMemo(function()
		return Signal.new()
	end, {})

	local robloxEventReceiver = useMemo(function()
		return RobloxEventReceiver.new(NotificationService)
	end, {})

	local ref = React.useRef(nil)

	local orientation = Responsive.useOrientation()
	local isWide = Responsive.useResponsive({
		{
			Key = "wide",
			minWidth = FIntAppChatWideBreakpointMinWidth,
			minHeight = FIntAppChatWideBreakpointMinHeight,
		},
	}) == "wide"

	local v = not FFlagAppChatInExpSelectChatMembersMobileHeight or useAppChatIsWideMode(true)

	if
		not FFlagAppChatInExpSelectChatMembersMobileHeight
		and (orientation == Responsive.Keys.Portrait or not isWide)
	then
		v = false
	end
	local rooted = props.requestedRoute ~= nil
		and props.requestedRoute.screen == getEnumScreens().ChatDetails -- inferred equivalent call
		and props.requestedRoute.params ~= nil
		and props.requestedRoute.params.rooted == true
	local ref2 = useRef(false)
	if rooted then
		ref2.current = true
	end

	local parentContainerExtents, v2 = useParentContainerExtents()

	local isChatBesideSideSheet = if FFlagKeepSideSheetOpenBesideMenu then useIsChatBesideSideSheet() else false
	local v3 = false
	if FFlagKeepSideSheetOpenBesideMenu then
		local state, setState = useState(function()
			return hasRoomForWideChat(parentContainerExtents:getValue()) -- inferred equivalent call
		end)

		useEffect(function()
			setState(hasRoomForWideChat(parentContainerExtents:getValue())) -- inferred equivalent call
			return React.__subscribeToBinding(parentContainerExtents, function(vector: Vector2)
				setState(hasRoomForWideChat(vector)) -- inferred equivalent call
			end)
		end, { parentContainerExtents })
		v3 = state
	end

	local v4 = if isChatBesideSideSheet then v3 else v
	local wideMode = not ref2.current and v4

	local signalState = useSignalState(GetRootedNavigationStore(false).getIsNavigationPending)

	useEffect(function()
		if PartyPageCarouselExperimentation.getAppChatFormFactorEnabled() then
			if wideMode then
				dispatch(SetFormFactor(FormFactor.Enums.FormFactor.WIDE))
			else
				dispatch(SetFormFactor(FormFactor.Enums.FormFactor.COMPACT))
			end
		end
	end, { wideMode, dispatch })

	local isDefaultKey = orientation == Responsive.DefaultKey
	local state, setState = useState(isDefaultKey)
	local ref3 = useRef(os.clock())

	local callback = useCallback(function()
		props.hideAppChat()
		hideParentContainer()
	end, { hideParentContainer, props.hideAppChat })

	useEffect(function()
		if not isDefaultKey then
			local elapsed = os.clock() - ref3.current
			local duration = defineFastInt / 1000

			if elapsed < duration then
				delay(duration - elapsed, function()
					setState(false)
				end)
			else
				setState(false)
			end
		end
	end, { isDefaultKey, setState })

	local appChatEntryPoint = React.createElement(AppChatEntryPoint, {
		setActiveConversationId = setActiveConversationId,
		localUserId = if LocalPlayer then LocalPlayer.UserId else nil,
		chatPlacement = ChatPlacementContext.Enum.InExperienceDefault,
		isVisible = true,
		initialConversationId = props.initialConversationId,
		setInitialConversationId = props.setInitialConversationId,
		requestedRoute = props.requestedRoute,
		clearRequestedRoute = props.clearRequestedRoute,
		wideMode = wideMode,
		navigateToRootStack = callback,
		updateExternalNavigationForScreen = updateExternalNavigationForScreen,
	})

	return React.createElement(React.Fragment, {}, {
		AppChatWindow = React.createElement("Frame", {
			Name = FFlagKeepSideSheetOpenBesideMenu and "AppChatWindow" or nil,
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 1,

			ClipsDescendants = if isChatBesideSideSheet then true else nil,
			Size = parentContainerExtents:map(function(vector: Vector2)
				return UDim2.fromOffset(vector.X, vector.Y)
			end),
			Position = v2:map(function(vector: Vector2)
				return UDim2.fromOffset(vector.X, vector.Y)
			end),
			ref = ref,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
			containerRef = React.createElement(Responsive.ContainerRef.Provider, { value = ref }, {
				AppChatContent = if state
					then (if signalState then nil else React.createElement(Loading, {
						size = IconSize.Large,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
					}))
					else React.createElement("Frame", {
						Name = "AppChatContent",
						[React.Tag] = "data-testid=app-chat-content",
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
						Visible = not signalState,
					}, { AppChatEntryPoint = appChatEntryPoint }),
				LoadingOverlay = if signalState
					then React.createElement("Frame", {
						Name = "AppChatLoadingOverlay",
						[React.Tag] = "data-testid=app-chat-loading-overlay",
						Active = true,
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
						ZIndex = 2,
					}, {
						Spinner = React.createElement(Loading, {
							size = IconSize.Large,
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.fromScale(0.5, 0.5),
						}),
						BackButton = React.createElement(IconButton, {
							icon = IconName.ChevronLargeLeft,
							size = ButtonSize.XSmall,
							variant = ButtonVariant.Utility,
							AnchorPoint = Vector2.new(0, 0),
							Position = UDim2.fromOffset(12, 12),
							ZIndex = 3,
							onActivated = callback,
							testId = if FFlagDebugAppChatEnableDomLocators
								then DomLocators.appChatLoadingOverlayBackButton()
								else nil,
						}),
					})
					else nil,
			}),
		}),

		ChatEventReceiver = React.createElement(ChatEventReceiver, {
			robloxEventReceiver = robloxEventReceiver,
			rnBypassActionSignal = signal,
			activeConversationId = tostring(activeConversationId),
		}),
		ChatExternalEventReceiver = React.createElement(ChatExternalEventReceiver, {
			robloxEventReceiver = robloxEventReceiver,
			localUserId = if LocalPlayer then LocalPlayer.UserId else nil,
		}),
		ExternalNavigationHandler = React.createElement(Container, {
			navigationByScreen = navigationByScreen,
		}),
		SquadAppChatEventReceiver =
			if FFlagSquadAppChatRTNFix then React.createElement(SquadAppChatEventReceiver) else nil,
	})
end