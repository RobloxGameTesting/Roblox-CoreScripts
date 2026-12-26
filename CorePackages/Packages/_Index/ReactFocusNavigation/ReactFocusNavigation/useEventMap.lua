-- 4 of 4 functions are the same as in ReactFocusNavigation 2.2.0 (Roblox/focus-navigation, MIT) and take their names from there

local Packages = script.Parent.Parent
local React = require(Packages.React)
local FocusNavigation = require(Packages.FocusNavigation)

local FocusNavigationContext = require(script.Parent.FocusNavigationContext)
local useComposedRef = require(script.Parent.useComposedRef)
local useEventLifecycleRef = require(script.Parent.useEventLifecycleRef)

local function useEventMap(eventMap, innerRef)
	local focusNavigationService = React.useContext(FocusNavigationContext)

	local bindCallback = React.useCallback(function(instance)
		if focusNavigationService then
			assert(instance:IsA("GuiObject"), "EventMaps can only be mapped to GuiObjects")
			focusNavigationService:registerEventMap(instance, eventMap)
		end
	end, { focusNavigationService, eventMap })

	local unbindCallback = React.useCallback(function(instance)
		if focusNavigationService then
			assert(instance:IsA("GuiObject"), "EventMaps can only be mapped to GuiObjects")
			focusNavigationService:deregisterEventMap(instance, eventMap)
		end
	end, { focusNavigationService, eventMap })

	local lifecycleRef = useEventLifecycleRef(bindCallback, unbindCallback)
	return useComposedRef(lifecycleRef, innerRef)
end

return useEventMap