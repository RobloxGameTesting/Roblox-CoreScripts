local RunService = game:GetService("RunService")
local FocusNavigationUtils = script:FindFirstAncestor("FocusNavigationUtils")
local UserInputService = game:GetService("UserInputService")
local SessionService = game:GetService("SessionService")
local parent = FocusNavigationUtils.Parent
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local MessageBus = require(parent.MessageBus).MessageBus
local Navigation = require(parent.Navigation)
local Responsive = require(parent.Responsive)
local SessionType = require(parent.Sessionization).SessionType
local useLastInputMethod = require(FocusNavigationUtils.useLastInputMethod)
local useLastInputMode = require(FocusNavigationUtils.useLastInputMode)
local useFocusGuiObject = ReactFocusNavigation.useFocusGuiObject
local useFocusedGuiObject = ReactFocusNavigation.useFocusedGuiObject
local useRegistryEntry = require(FocusNavigationUtils.FocusNavigableSurfaceRegistry).useRegistryEntry
local useRegistryEntries = require(FocusNavigationUtils.FocusNavigableSurfaceRegistry).useRegistryEntries
local FocusNavigableSurfaceIdentifierEnum = require(FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum)
local useAutoFocus = require(FocusNavigationUtils.useAutoFocus)
local useDescendantHasFocus = require(FocusNavigationUtils.useDescendantHasFocus)
local useAnyDescendantHasFocus = require(FocusNavigationUtils.useAnyDescendantHasFocus)
local isFocusInContainer = require(FocusNavigationUtils.isFocusInContainer)
local GlobalFocusTelemetry = require(FocusNavigationUtils.GlobalFocusTelemetry)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType

local duration = game:DefineFastInt("AutoFocusFailsafeThreshold", 5)
local SharedFlags = require(parent.SharedFlags)
local FFlagAppIaHomeSubTab = SharedFlags.FFlagAppIaHomeSubTab
local FFlagLuaAppResponsiveEnginePreferredInput = SharedFlags.FFlagLuaAppResponsiveEnginePreferredInput
local FFlagSearchAllRegistryEntriesForAutoFocus = SharedFlags.FFlagSearchAllRegistryEntriesForAutoFocus
local FFlagFixGlobalFocusPriority = require(script.Parent.FFlagFixGlobalFocusPriority)

local FFlagGamepadDisconnectAutoFocusSuppression = require(script.Parent.Flags.FFlagGamepadDisconnectAutoFocusSuppression)
local FFlagFixStaleGlobalFocus = SharedFlags.FFlagFixStaleGlobalFocus

local set = {
	[Enum.UserInputType.MouseButton1] = true,
	[Enum.UserInputType.MouseButton2] = true,
	[Enum.UserInputType.MouseButton3] = true,
	[Enum.UserInputType.Touch] = true,
}

local subscriber = MessageBus.Subscriber.new()

local function gameLeaveMessageValidator(p): boolean
	return typeof(p) == "table"
end

local function createGlobalFocusFailureDetection(callback) -- 1 equivalent call inferred from this helper
	local flag = false
	local elapsed = 0
	local heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed > duration and not flag then
			callback()
			flag = true
			elapsed = 0
		end
	end)
	return heartbeatConnection
end

local function createGameLeaveSubscription(callback)
	local messageId = MessageBus.getMessageId("Game", "onGameLeave")
	local thread

	subscriber:subscribe({
		mid = messageId,
		validateParams = gameLeaveMessageValidator,
	}, function(_)
		thread = task.delay(duration, function()
			callback()
		end)
	end)

	local function unsubscribe()
		subscriber:unsubscribeWithMsgId(messageId)
		if thread then
			task.cancel(thread)
		end
	end

	return { unsubscribe = unsubscribe }
end

local function useGlobalFocusHandler(flag: boolean?)
	local lastInputMethod = useLastInputMethod()
	local focusGuiObject = useFocusGuiObject()
	local current = useFocusedGuiObject()
	local ref = React.useRef(current)
	local ref2 = React.useRef(false)
	local lastInputMode = useLastInputMode()
	local isFocus = lastInputMode == "Focus"
	local preferredInput = if FFlagLuaAppResponsiveEnginePreferredInput then Responsive.usePreferredInput() else nil

	React.useEffect(function()
		if current ~= nil and ref.current == nil then
			SessionService:SetSession(
				SessionType.StructuralIdentifier.Level1,
				SessionType.StructuralIdentifier.FocusNavigation,
				lastInputMethod
			)
			ref.current = current
		end
		if current ~= nil and ref2.current then
			GlobalFocusTelemetry.sendAutoFocusRecoveryCounter()
			ref2.current = false
		end
	end, { current })

	React.useEffect(
		function()
			local lastInputTypeChangedConnection = UserInputService.LastInputTypeChanged:Connect(function(lastInputType)
				local v
				if FFlagLuaAppResponsiveEnginePreferredInput then
					v = preferredInput ~= Responsive.Input.Directional and set[lastInputType]
				else
					v = set[lastInputType]
				end
				if v then
					if ref.current ~= nil then
						SessionService:RemoveSession(SessionType.StructuralIdentifier.FocusNavigation)
						ref.current = nil
					end

					focusGuiObject(nil)
				end
			end)

			return function()
				lastInputTypeChangedConnection:Disconnect()
			end
		end,
		if FFlagLuaAppResponsiveEnginePreferredInput then { focusGuiObject, preferredInput } else { focusGuiObject }
	)

	local navigation = Navigation.useNavigation()
	local state = if navigation then navigation.state else nil
	local current2 = if state then state.index else nil
	local ref3 = React.useRef(current2)
	React.useEffect(function()
		if isFocus and ref3.current ~= nil and current2 ~= nil and ref3.current < current2 then
			if not FFlagFixStaleGlobalFocus then
				ref3.current = current2
			end
			focusGuiObject(nil)
		end
		if FFlagFixStaleGlobalFocus then
			ref3.current = current2
		end
	end, { current2, isFocus })

	local ref4 = React.useRef(nil)
	local ref5 = React.useRef(nil)

	local currentRouteState = Navigation.getCurrentRouteState(navigation)
	local routeName = if currentRouteState then currentRouteState.routeName else nil

	React.useEffect(function()
		if routeName ~= ref4.current then
			ref5.current = ref4.current
			ref4.current = routeName
		end
	end, { routeName })

	local globalNavBar = useRegistryEntry(FocusNavigableSurfaceIdentifierEnum.NavBar)
	local routerView = useRegistryEntry(FocusNavigableSurfaceIdentifierEnum.RouterView)
	local centralOverlay = useRegistryEntry(FocusNavigableSurfaceIdentifierEnum.CentralOverlay)
	local moderationOverlay = useRegistryEntry(FocusNavigableSurfaceIdentifierEnum.ModerationOverlay)
	local popUp = useRegistryEntry(FocusNavigableSurfaceIdentifierEnum.PopUp)
	local contextualMenu = useRegistryEntry(FocusNavigableSurfaceIdentifierEnum.ContextualMenu)
	local searchBar = useRegistryEntry(FocusNavigableSurfaceIdentifierEnum.SearchBar)
	local peekView = useRegistryEntry(FocusNavigableSurfaceIdentifierEnum.PeekView)
	local subRouterView = useRegistryEntry(FocusNavigableSurfaceIdentifierEnum.SubRouterView)
	local auxiliaryView = useRegistryEntry(FocusNavigableSurfaceIdentifierEnum.Auxiliary)

	local headerView =
		if FFlagAppIaHomeSubTab then useRegistryEntry(FocusNavigableSurfaceIdentifierEnum.HeaderView) else nil

	local registryEntry = useRegistryEntry(FocusNavigableSurfaceIdentifierEnum.Drawer)
	local result = useSelector(function(p)
		return p.CentralOverlay.OverlayType
	end)
	local flag2 = false
	if FFlagGamepadDisconnectAutoFocusSuppression then
		flag2 = result == CentralOverlayType.GamepadDisconnected and moderationOverlay == nil
	end

	local current3 = React.useMemo(
		function()
			local list = {}
			if moderationOverlay then
				table.insert(list, moderationOverlay)
			elseif centralOverlay then
				table.insert(list, centralOverlay)
			elseif contextualMenu then
				table.insert(list, contextualMenu)
			elseif popUp then
				table.insert(list, popUp)
			elseif peekView then
				table.insert(list, peekView)
			elseif registryEntry then
				table.insert(list, registryEntry)
			else
				if routerView then
					table.insert(list, routerView)
				end
				if subRouterView then
					table.insert(list, subRouterView)
				end
				if globalNavBar then
					table.insert(list, globalNavBar)
				end
				if searchBar then
					table.insert(list, searchBar)
				end
				if auxiliaryView then
					table.insert(list, auxiliaryView)
				end
				if FFlagAppIaHomeSubTab and headerView then
					table.insert(list, headerView)
				end
			end
			return list
		end,
		{
			moderationOverlay,
			routerView,
			globalNavBar,
			centralOverlay,
			contextualMenu,
			popUp,
			peekView,
			subRouterView,
			auxiliaryView,
			if FFlagAppIaHomeSubTab then headerView else nil,
			searchBar,
			registryEntry,
		}
	)

	local autoFocus = useAutoFocus(current3, 0.1)

	local descendantHasFocus = useDescendantHasFocus(globalNavBar)
	local descendantHasFocus2 = useDescendantHasFocus(routerView)
	local anyDescendantHasFocus
	if FFlagSearchAllRegistryEntriesForAutoFocus then
		local registryEntries = useRegistryEntries(FocusNavigableSurfaceIdentifierEnum.RouterView)
		anyDescendantHasFocus = useAnyDescendantHasFocus(registryEntries)
	end
	local descendantHasFocus3 = useDescendantHasFocus(centralOverlay)
	local descendantHasFocus4 = useDescendantHasFocus(moderationOverlay)
	local descendantHasFocus5 = useDescendantHasFocus(contextualMenu)
	local descendantHasFocus6 = useDescendantHasFocus(popUp)
	local descendantHasFocus7 = useDescendantHasFocus(searchBar)
	local descendantHasFocus8 = useDescendantHasFocus(subRouterView)
	local descendantHasFocus9 = useDescendantHasFocus(auxiliaryView)
	local descendantHasFocus10 = useDescendantHasFocus(peekView)
	local descendantHasFocus11 = if FFlagAppIaHomeSubTab then useDescendantHasFocus(headerView) else false
	local descendantHasFocus12 = useDescendantHasFocus(registryEntry)

	local v
	if moderationOverlay then
		v = descendantHasFocus4
	elseif centralOverlay then
		v = descendantHasFocus3
	elseif contextualMenu then
		v = descendantHasFocus5
	elseif popUp then
		v = descendantHasFocus6
	elseif peekView then
		v = descendantHasFocus10
	elseif registryEntry then
		v = descendantHasFocus12
	else
		v = descendantHasFocus
			or (if FFlagSearchAllRegistryEntriesForAutoFocus then anyDescendantHasFocus else descendantHasFocus2)
			or descendantHasFocus7
			or descendantHasFocus8
			or descendantHasFocus9
			or FFlagAppIaHomeSubTab and descendantHasFocus11
	end

	local ref6 = React.useRef(current3)

	local v2
	if FFlagFixStaleGlobalFocus then
		v2 = nil
	elseif moderationOverlay and not descendantHasFocus4 then
		v2 = true
	elseif centralOverlay and not descendantHasFocus3 then
		v2 = true
	elseif contextualMenu and not descendantHasFocus5 then
		v2 = true
	elseif popUp and not descendantHasFocus6 then
		v2 = true
	elseif peekView and not descendantHasFocus10 then
		v2 = true
	elseif registryEntry and not descendantHasFocus12 then
		v2 = true
	elseif routerView and not descendantHasFocus2 then
		v2 = true
	elseif subRouterView and not descendantHasFocus8 then
		v2 = true
	elseif globalNavBar and not descendantHasFocus then
		v2 = true
	elseif searchBar and not descendantHasFocus7 then
		v2 = true
	elseif auxiliaryView and not descendantHasFocus9 then
		v2 = true
	elseif FFlagAppIaHomeSubTab and headerView and not descendantHasFocus11 then
		v2 = true
	else
		v2 = false
	end

	if not FFlagFixStaleGlobalFocus and FFlagFixGlobalFocusPriority then
		if moderationOverlay then
			v2 = not descendantHasFocus4
		elseif centralOverlay then
			v2 = not descendantHasFocus3
		elseif contextualMenu then
			v2 = not descendantHasFocus5
		elseif popUp then
			v2 = not descendantHasFocus6
		elseif peekView then
			v2 = not descendantHasFocus10
		elseif registryEntry then
			v2 = not descendantHasFocus12
		elseif routerView then
			v2 = not descendantHasFocus2
		elseif subRouterView then
			v2 = not descendantHasFocus8
		elseif globalNavBar then
			v2 = not descendantHasFocus
		elseif searchBar then
			v2 = not descendantHasFocus7
		elseif auxiliaryView then
			v2 = not descendantHasFocus9
		elseif FFlagAppIaHomeSubTab and headerView then
			v2 = not descendantHasFocus11
		else
			v2 = false
		end
	end
	React.useEffect(
		function()
			local v = v2
			if FFlagFixStaleGlobalFocus then
				local entry = current3[1]
				v = entry ~= nil and not isFocusInContainer(entry)
			end

			if preferredInput == Responsive.Input.Directional and ref6.current ~= current3 and not flag and v then
				focusGuiObject(nil)
			end

			ref6.current = current3
		end,
		{
			current3,
			preferredInput,
			flag,
			v2,
			focusGuiObject,
		}
	)

	local v3 = (
		FFlagLuaAppResponsiveEnginePreferredInput and preferredInput == Responsive.Input.Directional
		or isFocus
	)
		and not v
		and not flag
		and not flag2
	React.useEffect(function()
		local result2
		local globalFocusFailureDetection

		local function setAutoFocusing() -- 2 equivalent calls inferred from this helper
			if result2 then
				result2.cancel()
			end
			result2 = autoFocus()
		end

		if v3 then
			setAutoFocusing() -- inferred equivalent call
			globalFocusFailureDetection = createGlobalFocusFailureDetection(function() -- inferred equivalent call
				GlobalFocusTelemetry.sendAutoFocusFailureCounter(current3)
				GlobalFocusTelemetry.sendAutoFocusFailureEvent(
					current,
					ref6.current,
					current3,
					{
						moderationOverlay = moderationOverlay,
						centralOverlay = centralOverlay,
						contextualMenu = contextualMenu,
						popUp = popUp,
						peekView = peekView,
						routerView = routerView,
						subRouterView = subRouterView,
						globalNavBar = globalNavBar,
						searchBar = searchBar,
						auxiliaryView = auxiliaryView,
						headerView = headerView,
					},
					ref5.current,
					ref4.current,
					result
				)
				ref2.current = true
				setAutoFocusing() -- inferred equivalent call
			end)
		end
		local gameLeaveSubscription

		if v3 then
			gameLeaveSubscription = createGameLeaveSubscription(setAutoFocusing)
		end

		return function()
			if result2 then
				result2.cancel()
			end
			if gameLeaveSubscription then
				gameLeaveSubscription.unsubscribe()
			end
			if globalFocusFailureDetection then
				globalFocusFailureDetection:Disconnect()
			end
		end
	end, { v3, autoFocus, current3, current })
end

return useGlobalFocusHandler