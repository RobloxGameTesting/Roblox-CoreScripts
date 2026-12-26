local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local UserInputService = game:GetService("UserInputService")

local InputHandlers = require(parent.InputHandlers)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local useDescendantHasFocus = FocusNavigationUtils.useDescendantHasFocus
local useAutoFocus = FocusNavigationUtils.useAutoFocus
local useLastInputMode = FocusNavigationUtils.useLastInputMode

local Constants = require(script.Parent.Constants)
local Types = require(script.Parent.Types)
local pagerNavigation = require(script.Parent.pagerNavigation)
local FFlagMomentsContextualMenuFocusNavigation = require(Moments.Flags.FFlagMomentsContextualMenuFocusNavigation)

local PREVIOUS_EVENT = pagerNavigation.PREVIOUS_EVENT
local NEXT_EVENT = pagerNavigation.NEXT_EVENT
local KEYBOARD_KEY_EVENTS = pagerNavigation.KEYBOARD_KEY_EVENTS

local function isBlockingOverlay(ancestor, state): boolean -- 5 equivalent calls inferred from this helper
	if ancestor == nil then
		return false
	end
	if state == nil then
		return true
	end
	return ancestor ~= state and not state:IsDescendantOf(ancestor)
end

local function useHasBlockingOverlaySurface(state)
	local useRegistryEntry = FocusNavigationUtils.FocusNavigableSurfaceRegistry.useRegistryEntry
	local registryEntry = useRegistryEntry(FocusNavigableSurfaceIdentifierEnum.ModerationOverlay)
	local registryEntry2 = useRegistryEntry(FocusNavigableSurfaceIdentifierEnum.CentralOverlay)
	local registryEntry3 = useRegistryEntry(FocusNavigableSurfaceIdentifierEnum.ContextualMenu)
	local registryEntry4 = useRegistryEntry(FocusNavigableSurfaceIdentifierEnum.PopUp)
	local registryEntry5 = useRegistryEntry(FocusNavigableSurfaceIdentifierEnum.PeekView)

	return isBlockingOverlay(registryEntry, state) -- inferred equivalent call
		or isBlockingOverlay(registryEntry2, state) -- inferred equivalent call
		or isBlockingOverlay(registryEntry3, state) -- inferred equivalent call
		or isBlockingOverlay(registryEntry4, state) -- inferred equivalent call
		or isBlockingOverlay(registryEntry5, state) -- inferred equivalent call
end

local function usePagerInputNavigation(data)
	local active = data.active
	local keyboardNavigation = data.keyboardNavigation

	local ref = React.useRef(data.goNext)
	ref.current = data.goNext
	local ref2 = React.useRef(data.goPrevious)
	ref2.current = data.goPrevious

	local state, setState = React.useState(nil)
	local descendantHasFocus = useDescendantHasFocus(state)

	local hasBlockingOverlaySurface = false
	if FFlagMomentsContextualMenuFocusNavigation then
		hasBlockingOverlaySurface = useHasBlockingOverlaySurface(state)
	end

	local autoFocus = useAutoFocus({ state }, 0.1)

	local isFocus = useLastInputMode() == "Focus"
	local v = active
		and state ~= nil
		and not descendantHasFocus
		and isFocus
		and not (FFlagMomentsContextualMenuFocusNavigation and hasBlockingOverlaySurface)
	React.useEffect(function()
		local result
		if v then
			result = autoFocus()
		end
		return function()
			if result then
				result.cancel()
			end
		end
	end, { v, autoFocus })

	local eventMap = React.useMemo(function()
		return pagerNavigation.buildEventMap(active, keyboardNavigation)
	end, { active, keyboardNavigation })

	local result = React.useMemo(function()
		return {
			[PREVIOUS_EVENT] = {
				handler = InputHandlers.onRelease(function()
					ref2.current()
				end),
			},
			[NEXT_EVENT] = {
				handler = InputHandlers.onRelease(function()
					ref.current()
				end),
			},
		}
	end, {})

	local eventMap2 = ReactFocusNavigation.useEventMap(eventMap)
	local eventHandlerMap = ReactFocusNavigation.useEventHandlerMap(result, eventMap2)

	React.useEffect(function()
		if not active or not descendantHasFocus then
			return
		end
		local lastTime = 0
		local inputChangedConnection = UserInputService.InputChanged:Connect(function(input)
			if input.KeyCode ~= Enum.KeyCode.Thumbstick1 then
				return
			end
			local thumbstickDirection = pagerNavigation.thumbstickDirection(
				input.Position.Y,
				Constants.THUMBSTICK_THRESHOLD
			)
			if thumbstickDirection == nil then
				return
			end
			local now = os.clock()
			if now - lastTime < Constants.THUMBSTICK_COOLDOWN_SECONDS then
				return
			end
			lastTime = now
			if thumbstickDirection == "previous" then
				ref2.current()
			else
				ref.current()
			end
		end)
		return function()
			inputChangedConnection:Disconnect()
		end
	end, { active, descendantHasFocus })

	React.useEffect(function()
		if
			not active
			or keyboardNavigation ~= "global"
			or FFlagMomentsContextualMenuFocusNavigation and hasBlockingOverlaySurface
		then
			return
		end

		local inputBeganConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed: boolean)
			if gameProcessed then
				return
			end
			local keyboardKeyEvent = KEYBOARD_KEY_EVENTS[input.KeyCode]
			if keyboardKeyEvent == PREVIOUS_EVENT then
				ref2.current()
			elseif keyboardKeyEvent == NEXT_EVENT then
				ref.current()
			end
		end)
		return function()
			inputBeganConnection:Disconnect()
		end
	end, { active, keyboardNavigation, hasBlockingOverlaySurface })

	return React.useCallback(function(p)
		eventHandlerMap(p)
		setState(p)
	end, { eventHandlerMap })
end

return usePagerInputNavigation