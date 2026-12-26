local ContextActionService = game:GetService("ContextActionService")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")

local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")
local parent = InExperienceSideSheet.Parent

local Chrome = require(parent.Chrome)
local CoreScriptsCommon = require(parent.CoreScriptsCommon)
local Display = require(parent.Display)
local Drawer = require(parent.Drawer)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local isPioneerLaunch = require(parent.PioneerUtils).isPioneerLaunch
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local Responsive = require(parent.Responsive)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local SwitchServer = require(parent.SwitchServer)

local Divider = Foundation.Divider
local DrawerContainer = Drawer.DrawerContainer
local ExperienceDetailsRow = require(InExperienceSideSheet.Components.ExperienceDetailsRow)
local Footer = require(InExperienceSideSheet.Components.Footer)
local UserProfileRow = require(InExperienceSideSheet.Components.UserProfileRow)
local ScrollView = Foundation.ScrollView
local SideSheetWidgetList = require(InExperienceSideSheet.Components.SideSheetWidgetList)
local VerticalList = require(InExperienceSideSheet.Components.VerticalList)
local View = Foundation.View
local FocusRoot = FocusNavigationUtils.FocusRoot
local useLastInputMode = FocusNavigationUtils.useLastInputMode

local AnalyticsConstants = require(InExperienceSideSheet.Analytics.AnalyticsConstants)
local SidesheetAnalytics = require(InExperienceSideSheet.Analytics.SidesheetAnalytics)

local useDrawerShouldMount = Drawer.Hooks.useDrawerShouldMount
local useScaledValue = Foundation.Hooks.useScaledValue
local useStyleSheet = Foundation.Hooks.useStyleSheet
local useTokens = Foundation.Hooks.useTokens
local useBackgroundStyle = require(InExperienceSideSheet.Hooks.useBackgroundStyle)
local useSideSheetFocusNavScrollViewAnimation = require(InExperienceSideSheet.Hooks.useSideSheetFocusNavScrollViewAnimation)

local Constants = require(InExperienceSideSheet.Common.Constants)

local GetIntegrationsStore = require(InExperienceSideSheet.Stores.GetIntegrationsStore)
local GetSideSheetConfigStore = require(InExperienceSideSheet.Stores.GetSideSheetConfigStore)
local GetSwitchServerStore = SwitchServer.GetSwitchServerStore

local wrapWithProviders = require(InExperienceSideSheet.Utils.wrapWithProviders)
local closePeoplePageOpenedWithSideSheet = require(InExperienceSideSheet.Utils.closePeoplePageOpenedWithSideSheet)
local registerInGameMenuPeoplePageActions = require(InExperienceSideSheet.Utils.registerInGameMenuPeoplePageActions)
local getDidSideSheetOpenWithPeoplePage = require(InExperienceSideSheet.Utils.getDidSideSheetOpenWithPeoplePage)
local getHasRoomForPeoplePage = require(InExperienceSideSheet.Utils.getHasRoomForPeoplePage)
local getIsPeoplePageOpen = require(InExperienceSideSheet.Utils.getIsPeoplePageOpen)
local getSideSheetVisibility = require(InExperienceSideSheet.Utils.getSideSheetVisibility)
local nextWrappedInteger = require(parent.AppCommonLib).nextWrappedInteger
local toggleSideSheet = require(InExperienceSideSheet.Utils.toggleSideSheet)

local Flags = require(InExperienceSideSheet.Flags)
local SharedFlags = require(parent.SharedFlags)
local FFlagKeepSideSheetOpenBesideMenu = Flags.FFlagKeepSideSheetOpenBesideMenu
local FFlagSideSheetOpenPeoplePage = Flags.FFlagSideSheetOpenPeoplePage
local FFlagSideSheetOpenPeoplePageRestoreChat = Flags.FFlagSideSheetOpenPeoplePageRestoreChat
local FFlagSideSheetFullWidthScrollView = Flags.FFlagSideSheetFullWidthScrollView
local FFlagMoveTraversalButtonToSideSheet = SharedFlags.FFlagMoveTraversalButtonToSideSheet
local FFlagSideSheetUnifiedMenuOrder = SharedFlags.FFlagSideSheetUnifiedMenuOrder
local FFlagEnableSideSheetWidgets = SharedFlags.FFlagEnableSideSheetWidgets
local FFlagEnableWhatsNew = SharedFlags.FFlagEnableWhatsNew
local FFlagUseAnimateScrollViewToSelectionHelper = SharedFlags.FFlagUseAnimateScrollViewToSelectionHelper
local FFlagShowSwitchServerButton = SharedFlags.FFlagShowSwitchServerButton
local FIntSideSheetLoadBehavior = Flags.FIntSideSheetLoadBehavior
local v = FFlagEnableSideSheetWidgets or isPioneerLaunch()
local flag = FIntSideSheetLoadBehavior ~= Constants.SideSheetLoadBehavior.Startup

local whatsNewAnchor = if FFlagEnableWhatsNew then require(parent.WhatsNew).WhatsNewAnchor else nil
local SwitchServerTelemetry = SwitchServer.SwitchServerTelemetry

local list = {
	Enum.KeyCode.Left,
	Enum.KeyCode.Right,
	Enum.KeyCode.Up,
	Enum.KeyCode.Down,
	Enum.KeyCode.W,
	Enum.KeyCode.A,
	Enum.KeyCode.S,
	Enum.KeyCode.D,
}

local v2 = {
	TraversalButton = -2,
	TraversalDivider = -1,
	ExperienceDetails = 0,
	HeaderDivider = 1,
	TopWidgets = 2,
	PrimaryList = if v then 3 else 2,
	ListDivider = if v then 4 else 3,
	SecondaryList = if v then 5 else 4,
	BottomWidgets = if v then 6 else 5,
}

local SideSheet = {}

local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local MouseIconOverrideService = CoreScriptsCommon.MouseIconOverrideService

local usePreferredInput = Responsive.usePreferredInput

local function getDeviceSafePadding(p)
	return Display.GetDisplayStore(p).getDeviceSafePadding(p)
end

local function getIsMenuShownBesideSideSheet(p)
	return GetSideSheetConfigStore(false).getIsMenuShownBesideSideSheet(p)
end

local function getIsWindowShownBesideSideSheet(p): boolean
	return GetSideSheetConfigStore(false).getWindowShownBesideSideSheet(p) ~= nil
end

local function getAboveFoldIntegrations(p)
	return GetIntegrationsStore(p).getAboveFoldIntegrations(p)
end

local function getBelowFoldIntegrations(p)
	return GetIntegrationsStore(p).getBelowFoldIntegrations(p)
end

local function getScrollableContentTopWidgetIntegrations(p)
	return GetIntegrationsStore(p).getScrollableContentTopWidgetIntegrations(p)
end

local function getScrollableContentBottomWidgetIntegrations(p)
	return GetIntegrationsStore(p).getScrollableContentBottomWidgetIntegrations(p)
end

local useFocusGuiObject = require(parent.ReactFocusNavigation).useFocusGuiObject

local root
local function SideSheetContent(props)
	local scaledValue = useScaledValue(320)
	local styleSheet = useStyleSheet()

	local tokens = if FFlagSideSheetFullWidthScrollView or FFlagMoveTraversalButtonToSideSheet then useTokens() else nil

	local backgroundStyle = useBackgroundStyle()
	local signalState = SignalsReact.useSignalState(getDeviceSafePadding)
	local drawerShouldMount = useDrawerShouldMount()

	local signalState2 = if FFlagSideSheetOpenPeoplePage or FFlagKeepSideSheetOpenBesideMenu
		then SignalsReact.useSignalState(getSideSheetVisibility)
		else false

	local signalState3
	if FFlagSideSheetOpenPeoplePage then
		signalState3 = SignalsReact.useSignalState(getIsPeoplePageOpen)
	else
		signalState3 = false
	end

	local signalState4
	if FFlagSideSheetOpenPeoplePage then
		signalState4 = SignalsReact.useSignalState(getDidSideSheetOpenWithPeoplePage)
	else
		signalState4 = false
	end

	local v3 = signalState4 and signalState2 and signalState3
	local allowRightFocusEscape = v3

	local signalState5 =
		if FFlagKeepSideSheetOpenBesideMenu then SignalsReact.useSignalState(getHasRoomForPeoplePage) else false

	local signalState6
	if FFlagKeepSideSheetOpenBesideMenu then
		signalState6 = SignalsReact.useSignalState(getIsMenuShownBesideSideSheet)
	else
		signalState6 = false
	end

	local signalState7 =
		if FFlagKeepSideSheetOpenBesideMenu then SignalsReact.useSignalState(getIsWindowShownBesideSideSheet) else false

	if FFlagKeepSideSheetOpenBesideMenu then
		allowRightFocusEscape = allowRightFocusEscape or signalState2 and (signalState6 or signalState7)
		v3 = allowRightFocusEscape or signalState2 and signalState5
	end

	local signalState8 = SignalsReact.useSignalState(getScrollableContentTopWidgetIntegrations)
	local v4 = v and #signalState8 > 0

	local onDrawerClosedAnalytics = React.useCallback(function(p)
		SidesheetAnalytics.logSidesheetClosed(p.source)
	end, {})

	local v5 = if flag and getSideSheetVisibility(false) then false else nil

	local ref = React.useRef(v5)
	local focusGuiObject = useFocusGuiObject()
	local lastInputMode = useLastInputMode()
	local callback = React.useCallback(function(p)
		if lastInputMode == "Focus" and ref.current == false then
			ref.current = true
			focusGuiObject(p)
		end
	end, { focusGuiObject, lastInputMode })

	local ref2 = React.useRef(false)

	local ref3 = if FFlagSideSheetOpenPeoplePageRestoreChat then React.useRef(nil) else nil

	local ref4 = if FFlagSideSheetOpenPeoplePageRestoreChat then React.useRef(false) else nil

	local ref5 = if FFlagSideSheetOpenPeoplePageRestoreChat then React.useRef(0) else nil

	local ref6 = React.useRef(false)
	local preferredInput = usePreferredInput()

	local ref7 = React.useRef(false)

	React.useEffect(function()
		local effect = Signals.createEffect(function(p)
			local sideSheetVisibility = getSideSheetVisibility(p)

			if
				FFlagSideSheetOpenPeoplePageRestoreChat
				and props.ChatSelector
				and sideSheetVisibility
				and not ref3.current
				and not ref4.current
			then
				local visibility = props.ChatSelector:GetVisibility()
				if GuiService.MenuIsOpen and not visibility then
					ref2.current = UserSettings().GameSettings.ChatVisible
				else
					ref2.current = visibility
				end
			end

			GuiService:SetMenuIsOpen(sideSheetVisibility, "InExperienceSideSheet")

			if FFlagSideSheetOpenPeoplePageRestoreChat and props.ChatSelector then
				if sideSheetVisibility then
					ref5.current = nextWrappedInteger(ref5.current)
					ref4.current = false
					if ref3.current then
						ref3.current:Disconnect()
						ref3.current = nil
					end
					props.ChatSelector:SetVisible(false)
				elseif ref2.current and not ref3.current and not ref4.current then
					local function restoreChat() -- 2 equivalent calls inferred from this helper
						if ref3.current then
							ref3.current:Disconnect()
						end
						ref3.current = nil
						ref4.current = false
						props.ChatSelector:SetVisible(true)
						ref2.current = false
					end

					if GuiService.MenuIsOpen then
						ref3.current = GuiService.MenuClosed:Once(function()
							local current = ref5.current
							ref4.current = true
							if ref3.current then
								ref3.current:Disconnect()
								ref3.current = nil
							end
							task.defer(function()
								if ref5.current ~= current or getSideSheetVisibility() then
									ref4.current = false
									return
								end
								restoreChat() -- inferred equivalent call
							end)
						end)
					else
						restoreChat() -- inferred equivalent call
					end
				end
			end
		end)

		return function()
			effect()
			if FFlagSideSheetOpenPeoplePageRestoreChat then
				ref5.current = nextWrappedInteger(ref5.current)
				ref4.current = false
			end
			if FFlagSideSheetOpenPeoplePageRestoreChat and ref3.current then
				ref3.current:Disconnect()
				ref3.current = nil
			end

			if GuiService.MenuIsOpen then
				GuiService:SetMenuIsOpen(false, "InExperienceSideSheet")
			end
		end
	end, { if FFlagSideSheetOpenPeoplePageRestoreChat then props.ChatSelector else nil })

	React.useEffect(function()
		local effect = Signals.createEffect(function(p)
			local sideSheetVisibility = getSideSheetVisibility(p)

			if not FFlagSideSheetOpenPeoplePageRestoreChat and props.ChatSelector then
				if sideSheetVisibility then
					ref2.current = props.ChatSelector:GetVisibility()
					props.ChatSelector:SetVisible(false)
				elseif ref2.current then
					props.ChatSelector:SetVisible(true)
					ref2.current = false
				end
			end

			local isPointer = preferredInput == Responsive.Input.Pointer
			if isPointer then
				if sideSheetVisibility and not ref6.current then
					MouseIconOverrideService.push("InExperienceSideSheet", Enum.OverrideMouseIconBehavior.ForceShow)
					ref6.current = true
				elseif not sideSheetVisibility and ref6.current then
					MouseIconOverrideService.pop("InExperienceSideSheet")
					ref6.current = false
				end
			end
			if sideSheetVisibility then
				if not flag or not ref.current then
					ref.current = false
				end
			else
				ref.current = nil
			end

			if
				sideSheetVisibility
				and (FFlagShowSwitchServerButton or isPioneerLaunch())
				and GetSwitchServerStore(p).shouldEnableSwitchServer(p)
				and not ref7.current
			then
				ref7.current = true
				SwitchServerTelemetry.sendSwitchServerButtonActions({ event_type = "impression" })
			end
		end)

		local visibilityStateChangedConnection
		if props.ChatSelector then
			visibilityStateChangedConnection = props.ChatSelector.VisibilityStateChanged:connect(function(flag)
				if getSideSheetVisibility() and flag then
					ref2.current = false
				end
			end)
		end

		return function()
			effect()
			if visibilityStateChangedConnection ~= nil then
				visibilityStateChangedConnection:disconnect()
			end
		end
	end, { props.ChatSelector, preferredInput })
	React.useEffect(function()
		ContextActionService:BindCoreAction(
			"SideSheetBlockInputAction",
			function(_, userInputState, _)
				if userInputState ~= Enum.UserInputState.Begin then
					return Enum.ContextActionResult.Pass
				end
				if ref.current ~= nil then
					return Enum.ContextActionResult.Sink
				end
				return Enum.ContextActionResult.Pass
			end,
			false,
			unpack(list)
		)

		ContextActionService:BindCoreAction(
			"SideSheetSinkR2Action",
			function(_, _, _)
				if getSideSheetVisibility() then
					return Enum.ContextActionResult.Sink
				end
				return Enum.ContextActionResult.Pass
			end,
			false,
			Enum.KeyCode.ButtonR2
		)

		ContextActionService:BindCoreAction(
			"SideSheetCloseAction",
			function(_, userInputState, _)
				if
					(FFlagSideSheetOpenPeoplePage or FFlagKeepSideSheetOpenBesideMenu)
					and userInputState ~= Enum.UserInputState.Begin
				then
					return Enum.ContextActionResult.Pass
				end
				if getSideSheetVisibility() then
					toggleSideSheet(false)
					return Enum.ContextActionResult.Sink
				end
				return Enum.ContextActionResult.Pass
			end,
			false,
			Enum.KeyCode.ButtonB,
			Enum.KeyCode.ButtonStart
		)

		return function()
			ContextActionService:UnbindCoreAction("SideSheetBlockInputAction")
			ContextActionService:UnbindCoreAction("SideSheetSinkR2Action")
			ContextActionService:UnbindCoreAction("SideSheetCloseAction")
		end
	end, {})

	local sideSheetFocusNavScrollViewAnimation
	if FFlagUseAnimateScrollViewToSelectionHelper then
		sideSheetFocusNavScrollViewAnimation = useSideSheetFocusNavScrollViewAnimation()
	end

	local leftOffset
	if FFlagKeepSideSheetOpenBesideMenu then
		leftOffset = math.max(0, signalState.left - Constants.MenuScreenMargin)
	else
		leftOffset = signalState.left
	end
	local top = signalState.top
	local bottom = signalState.bottom

	if FFlagSideSheetOpenPeoplePage or FFlagKeepSideSheetOpenBesideMenu then
		React.useEffect(function()
			GetSideSheetConfigStore(false).setSideSheetDrawerWidth(scaledValue)
		end, { scaledValue })
	end

	if FFlagSideSheetOpenPeoplePage then
		React.useEffect(function()
			if not signalState2 then
				return nil
			end
			return function()
				closePeoplePageOpenedWithSideSheet()
			end
		end, { signalState2 })
	end

	if FFlagKeepSideSheetOpenBesideMenu then
		React.useEffect(function()
			return require(InExperienceSideSheet.Utils.publishClaimedWindowArea)()
		end, {})

		React.useEffect(function()
			if not signalState2 then
				return nil
			end
			return function()
				registerInGameMenuPeoplePageActions.closeMenuShownBesideSideSheet()
				registerInGameMenuPeoplePageActions.closeWindowShownBesideSideSheet()
			end
		end, { signalState2 })

		React.useEffect(function()
			if signalState2 and signalState7 and not signalState5 then
				GetSideSheetConfigStore(false).setWindowShownBesideSideSheet(nil)
				toggleSideSheet(false)
				SidesheetAnalytics.logSidesheetClosed(AnalyticsConstants.Source.NoRoom)
			end
		end, { signalState5, signalState2, signalState7 })
	end

	if not drawerShouldMount then
		return nil
	end

	local headerRow
	if isPioneerLaunch() then
		headerRow = React.createElement(UserProfileRow, { layoutOrder = v2.ExperienceDetails })
	else
		headerRow = React.createElement(ExperienceDetailsRow, { layoutOrder = v2.ExperienceDetails })
	end

	local children = {
		Padding = if FFlagSideSheetFullWidthScrollView
			then React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, tokens.Padding.XLarge),
				PaddingRight = UDim.new(0, tokens.Padding.XLarge),
			})
			else nil,

		TraversalButton = if FFlagMoveTraversalButtonToSideSheet and props.TraversalButton
			then React.createElement(props.TraversalButton, { layoutOrder = v2.TraversalButton })
			else nil,

		TraversalDivider = if FFlagMoveTraversalButtonToSideSheet and props.TraversalButton
			then React.createElement(View, {
				Size = UDim2.new(1, 0, 0, tokens.Stroke.Standard),
				LayoutOrder = v2.TraversalDivider,
				testId = "side-sheet-traversal-divider",
			}, {
				DividerBleed = React.createElement(View, {
					Position = UDim2.fromOffset(-tokens.Padding.XLarge, 0),
					Size = UDim2.new(1, tokens.Padding.XLarge * 2, 1, 0),
					testId = "side-sheet-traversal-divider-bleed",
				}, { Divider = React.createElement(Divider) }),
			})
			else nil,

		HeaderRow = headerRow,
		HeaderDivider = if v4
			then nil
			else React.createElement(View, {
				tag = "size-full-0 auto-y",
				LayoutOrder = v2.HeaderDivider,
			}, { Divider = React.createElement(Divider) }),
		TopWidgets = if v
			then React.createElement(SideSheetWidgetList, {
				integrationsGetter = getScrollableContentTopWidgetIntegrations,
				layoutOrder = v2.TopWidgets,
				placement = Chrome.Enums.SideSheetPlacement.ScrollableContentTop,

				firstIntegrationToFocusCallback = if v4 then callback else nil,
			})
			else nil,

		AboveFoldList = React.createElement(VerticalList, {
			layoutOrder = v2.PrimaryList,
			integrationsGetter = getAboveFoldIntegrations,
			firstIntegrationToFocusCallback = if not v4 and not FFlagSideSheetUnifiedMenuOrder then callback else nil,

			allowRightFocusEscape = allowRightFocusEscape,
		}),
		FoldDivider = if FFlagSideSheetUnifiedMenuOrder
			then nil
			else React.createElement(View, {
				tag = "size-full-0 auto-y padding-y-xxlarge",
				LayoutOrder = v2.ListDivider,
			}, { Divider = React.createElement(Divider) }),
		BelowFoldList = React.createElement(VerticalList, {
			layoutOrder = v2.SecondaryList,
			integrationsGetter = getBelowFoldIntegrations,
			firstIntegrationToFocusCallback = if FFlagSideSheetUnifiedMenuOrder and not v4 then callback else nil,

			allowRightFocusEscape = allowRightFocusEscape,
		}),
		BottomWidgets = if v
			then React.createElement(SideSheetWidgetList, {
				integrationsGetter = getScrollableContentBottomWidgetIntegrations,
				layoutOrder = v2.BottomWidgets,
				placement = Chrome.Enums.SideSheetPlacement.ScrollableContentBottom,
			})
			else nil,
	}

	local element = React.createElement(
		View,
		{ tag = "col size-full" },
		{
			ScrollableContent = React.createElement(ScrollView, {
				tag = {
					["fill size-full-0"] = true,
					["padding-x-xlarge"] = not FFlagSideSheetFullWidthScrollView,
				},
				scroll = {
					ScrollingDirection = Enum.ScrollingDirection.Y,
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					CanvasSize = UDim2.fromScale(0, 0),
				},
				layout = {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
				},
				LayoutOrder = 1,
				selection = { Selectable = false },
				scrollingFrameRef =
					if FFlagUseAnimateScrollViewToSelectionHelper then sideSheetFocusNavScrollViewAnimation else nil,
			}, children),
			Footer = React.createElement(Footer, { layoutOrder = 2 }),
		}
	)

	if FFlagEnableWhatsNew then
		element = React.createElement(
			whatsNewAnchor,
			{ anchorId = "sideSheet", tag = "size-full" },
			{ SideSheetPanel = element }
		)
	end

	return React.createElement(
		DrawerContainer,
		{
			displayOrder = Constants.SideSheetDisplayOrder,
			menuWidth = scaledValue,
			leftOffset = leftOffset,
			topOffset = top,
			bottomOffset = bottom,
			backgroundStyle = backgroundStyle,
			onDrawerClosedAnalytics = onDrawerClosedAnalytics,
			allowOutsideInteraction =
				if FFlagSideSheetOpenPeoplePage or FFlagKeepSideSheetOpenBesideMenu then v3 else nil,

			scrimIsModal = not FFlagSideSheetOpenPeoplePage and not FFlagKeepSideSheetOpenBesideMenu or not v3,
		},
		{
			FoundationStyleLink = React.createElement("StyleLink", { StyleSheet = styleSheet }), React.createElement(
				FocusRoot,
				{
					surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
					isIsolated = true,
					frameProps = if allowRightFocusEscape
						then { SelectionBehaviorRight = Enum.SelectionBehavior.Escape }
						else nil,
				},
				{ Content = element }
			),
		}
	)
end

function SideSheet.createSideSheet(p, props, p2)
	if not root then
		local inExperienceSideSheet = Instance.new("Folder")
		inExperienceSideSheet.Name = "InExperienceSideSheet"
		inExperienceSideSheet.Parent = CoreGui

		local result = wrapWithProviders({
			SideSheetContent = React.createElement(SideSheetContent, props),
		}, p, p2)

		root = ReactRoblox.createRoot(inExperienceSideSheet)
		root:render(result)
	end

	return root
end

return SideSheet