local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent

local InputHandlers = require(parent.InputHandlers)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local React = require(parent.React)

local navigateBacks = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function useCloseWithBackButton(p, callback)
	local result = React.useMemo(function()
		return InputHandlers.onRelease(function(object)
			if callback then
				callback()
				object:cancel()
			end
		end)
	end, { callback })

	local eventMap = ReactFocusNavigation.useEventMap(navigateBacks, p)
	local eventHandler = ReactFocusNavigation.useEventHandler(
		FocusNavigationEventNameEnum.NavigateBack,
		result,
		nil,
		eventMap
	)
	return eventHandler
end

return useCloseWithBackButton