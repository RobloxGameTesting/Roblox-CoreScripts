local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local React = require(parent.React)

local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useDefaultFocusBehavior = require(parent.ReactFocusNavigation).useDefaultFocusBehavior
local useFocusRoot = FocusNavigationUtils.useFocusRoot

local composeRefs = require(script.Parent.composeRefs)
local useScrollNavigationBindings = require(script.Parent.useScrollNavigationBindings)

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function useInExpFocusNavigationRefs(surfaceIdentifier, p, flag: boolean?, flag2: boolean?)
	local defaultFocusBehavior = useDefaultFocusBehavior()
	local scrollNavigationBindings = useScrollNavigationBindings()

	local focusRoot = useFocusRoot({
		surfaceIdentifier = surfaceIdentifier,
		eventHandlers = {
			[FocusNavigationEventNameEnum.NavigateBack] = { handler = InputHandlers.onRelease(p) },
		},

		eventMap = eventMap,
		isFocusable = flag2 == nil or flag2,
		isAutoFocusRoot = flag == nil or flag,
	})

	local refs = React.useMemo(function()
		return composeRefs(focusRoot, defaultFocusBehavior, scrollNavigationBindings)
	end, { focusRoot, defaultFocusBehavior, scrollNavigationBindings })

	return refs
end

return useInExpFocusNavigationRefs