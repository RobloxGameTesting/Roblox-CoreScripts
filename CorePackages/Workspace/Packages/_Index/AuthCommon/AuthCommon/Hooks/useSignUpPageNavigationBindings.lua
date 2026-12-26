local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local FFlagEnableConfirmSignifierOnSignUpPage = require(parent.SharedFlags).FFlagEnableConfirmSignifierOnSignUpPage

local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local v = {
	[Enum.KeyCode.ButtonA] = FocusNavigationEventNameEnum.Confirm,
	[Enum.KeyCode.Return] = FocusNavigationEventNameEnum.Confirm,
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function useSignUpPageNavigationBindings(callback)
	local v2 = if callback then { callback } else {}
	local handler = React.useCallback(function(object)
		object:cancel()

		if object.eventData and object.eventData.KeyCode == Enum.KeyCode.None then
			return
		end
		if callback then
			callback()
		end
	end, v2)

	if FFlagEnableConfirmSignifierOnSignUpPage then
		local eventMap = ReactFocusNavigation.useEventMap(v)
		local result = React.useMemo(function()
			return {
				[FocusNavigationEventNameEnum.NavigateBack] = { handler = handler },
				[FocusNavigationEventNameEnum.Confirm] = {
					handler = InputHandlers.onRelease(function() end),
				},
			}
		end, {})

		return ReactFocusNavigation.useEventHandlerMap(result, eventMap)
	end

	local eventHandler = ReactFocusNavigation.useEventHandler(FocusNavigationEventNameEnum.NavigateBack, handler)

	return eventHandler
end

return useSignUpPageNavigationBindings