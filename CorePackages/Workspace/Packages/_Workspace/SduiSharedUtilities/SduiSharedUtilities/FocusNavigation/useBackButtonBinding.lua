local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local NavigateBackBindings = require(script.Parent.NavigateBackBindings)
local useOnNavigateBack = NavigateBackBindings.useOnNavigateBack

local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local navigateBacks = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function useBackButtonBinding(callback)
	local state, setState = React.useState(nil)

	local eventMap = ReactFocusNavigation.useEventMap(navigateBacks)
	local onNavigateBack = useOnNavigateBack(callback, eventMap)

	React.useEffect(function()
		if onNavigateBack then
			onNavigateBack(state)
		end
	end, { onNavigateBack, state })

	return setState
end

return useBackButtonBinding