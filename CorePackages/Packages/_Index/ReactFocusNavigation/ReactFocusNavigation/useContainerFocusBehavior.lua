-- 4 of 4 functions are the same as in ReactFocusNavigation 2.2.0 (Roblox/focus-navigation, MIT) and take their names from there

local Packages = script.Parent.Parent
local React = require(Packages.React)
local FocusNavigation = require(Packages.FocusNavigation)

local FocusNavigationContext = require(script.Parent.FocusNavigationContext)
local useComposedRef = require(script.Parent.useComposedRef)
local useEventLifecycleRef = require(script.Parent.useEventLifecycleRef)

local function useContainerFocusBehavior(behavior, innerRef)
	local focusNavigationService = React.useContext(FocusNavigationContext)

	local bindCallback = React.useCallback(function(instance)
		if focusNavigationService then
			assert(instance:IsA("GuiObject"), "FocusBehaviors can only be applied to GuiObjects")
			focusNavigationService:registerFocusBehavior(instance, behavior)
		end
	end, { focusNavigationService, behavior })

	local unbindCallback = React.useCallback(function(instance)
		if focusNavigationService then
			assert(instance:IsA("GuiObject"), "FocusBehaviors can only be applied to GuiObjects")
			focusNavigationService:deregisterFocusBehavior(instance, behavior)
		end
	end, { focusNavigationService, behavior })

	local lifecycleRef = useEventLifecycleRef(bindCallback, unbindCallback)
	return useComposedRef(lifecycleRef, innerRef)
end

return useContainerFocusBehavior