local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local React = require(parent.React)

local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useDefaultFocusBehavior = require(parent.ReactFocusNavigation).useDefaultFocusBehavior
local useAppFocusRoot = FocusNavigationUtils.useAppFocusRoot

local composeRefs = require(script.Parent.composeRefs)
local useScrollNavigationBindings = require(script.Parent.useScrollNavigationBindings)

local function useFocusNavigationRefs(surfaceIdentifier, p)
	local defaultFocusBehavior = useDefaultFocusBehavior()
	local scrollNavigationBindings = useScrollNavigationBindings({ includeDiscreteScroll = false })
	local appFocusRoot = useAppFocusRoot({
		surfaceIdentifier = surfaceIdentifier,
		customEventHandlers = {
			[FocusNavigationEventNameEnum.NavigateBack] = { handler = InputHandlers.onRelease(p) },
		},
		isAutoFocusRoot = true,
	})

	local refs = React.useMemo(function()
		return composeRefs(appFocusRoot, defaultFocusBehavior, scrollNavigationBindings)
	end, { appFocusRoot, defaultFocusBehavior, scrollNavigationBindings })

	return refs
end

return useFocusNavigationRefs