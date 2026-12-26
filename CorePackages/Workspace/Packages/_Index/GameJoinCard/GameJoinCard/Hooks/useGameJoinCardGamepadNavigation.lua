local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local React = require(parent.React)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useFocusOnMount = FocusNavigationUtils.useFocusOnMount
local useFocusRoot = FocusNavigationUtils.useFocusRoot
local useMostRecentOrDefaultFocusBehavior = ReactFocusNavigation.useMostRecentOrDefaultFocusBehavior

local Types = require(GameJoinCard.Components.Actions.Types)

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function useGameJoinCardGamepadNavigation(callback, isFocusable: boolean)
	local eventHandlers = React.useMemo(function()
		local byNavigateBack = {}
		byNavigateBack[FocusNavigationEventNameEnum.NavigateBack] = {
			handler = InputHandlers.onRelease(function(object)
				callback()
				object:cancel()
			end),
		}
		return byNavigateBack
	end, { callback })

	local focusRoot = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		eventMap = eventMap,
		eventHandlers = eventHandlers,
		isAutoFocusRoot = true,
		shouldRestoreFocus = false,
		isFocusable = isFocusable,
	})
	local mostRecentOrDefaultFocusBehavior, rootRef = useMostRecentOrDefaultFocusBehavior(focusRoot)
	local focusOnMount = useFocusOnMount(mostRecentOrDefaultFocusBehavior)

	return {
		rootRef = rootRef,
		primaryButtonFocusRef = if isFocusable then focusOnMount else mostRecentOrDefaultFocusBehavior,
	}
end

local function assignPrimaryFocusRef(list, focusRef)
	if list == nil or focusRef == nil or list[1] == nil then
		return list
	end

	local clone = table.clone(list)
	local clone2 = table.clone(list[1])
	clone2.focusRef = focusRef
	clone[1] = clone2
	return clone
end

return {
	useGameJoinCardGamepadNavigation = useGameJoinCardGamepadNavigation,
	assignPrimaryFocusRef = assignPrimaryFocusRef,
}