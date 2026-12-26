local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local React = require(parent.React)
local InputHandlers = require(parent.InputHandlers)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local useFocusRoot = FocusNavigationUtils.useFocusRoot
local useFocusOnMount = FocusNavigationUtils.useFocusOnMount
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useMostRecentOrDefaultFocusBehavior = ReactFocusNavigation.useMostRecentOrDefaultFocusBehavior

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function useTransferSheetFocus(callback)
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
	})
	local mostRecentOrDefaultFocusBehavior, v = useMostRecentOrDefaultFocusBehavior(focusRoot)
	local focusOnMount = useFocusOnMount(mostRecentOrDefaultFocusBehavior)

	return v, focusOnMount
end

return useTransferSheetFocus