local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local InputHandlers = require(parent.InputHandlers)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local NavigateBackBindings = {}

local function useOnNavigateBack(onNavigateBack, p)
	local callback = React.useCallback(
		InputHandlers.onRelease(function(object)
			object:cancel()
			onNavigateBack()
		end),
		{ onNavigateBack }
	)

	return ReactFocusNavigation.useEventHandler(
		FocusNavigationEventNameEnum.NavigateBack,
		callback,
		nil,
		p
	)
end

NavigateBackBindings.useOnNavigateBack = useOnNavigateBack

function NavigateBackBindings.OnNavigateBackWrapper(props)
	local ref = useOnNavigateBack(props.onNavigateBack)

	return React.createElement("Frame", {
		ref = ref,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, props.children)
end

return NavigateBackBindings