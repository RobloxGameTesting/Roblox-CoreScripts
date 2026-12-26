-- 4 of 4 functions are the same as in ReactFocusNavigation 2.2.0 (Roblox/focus-navigation, MIT) and take their names from there

local Packages = script.Parent.Parent
local React = require(Packages.React)
local FocusNavigation = require(Packages.FocusNavigation)

local FocusNavigationContext = require(script.Parent.FocusNavigationContext)
local useComposedRef = require(script.Parent.useComposedRef)
local useEventLifecycleRef = require(script.Parent.useEventLifecycleRef)

local function useEventHandler(eventName: string, handler, phase, innerRef)
	local focusNavigationService = React.useContext(FocusNavigationContext)

	local bindCallback = React.useCallback(function(instance)
		if focusNavigationService then
			assert(instance:IsA("GuiObject"), "Event handlers can only be applied to GuiObjects")
			focusNavigationService:registerEventHandler(instance, eventName, handler, phase)
		end
	end, { focusNavigationService, eventName, handler, phase })

	local unbindCallback = React.useCallback(function(instance)
		if focusNavigationService then
			assert(instance:IsA("GuiObject"), "Event handlers can only be applied to GuiObjects")
			focusNavigationService:deregisterEventHandler(instance, eventName, handler, phase)
		end
	end, { focusNavigationService, eventName, handler, phase })

	local lifecycleRef = useEventLifecycleRef(bindCallback, unbindCallback)
	return useComposedRef(lifecycleRef, innerRef)
end

return useEventHandler