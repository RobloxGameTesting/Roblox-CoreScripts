-- 3 of 3 functions are the same as in ReactFocusNavigation 2.2.0 (Roblox/focus-navigation, MIT) and take their names from there

local Packages = script.Parent.Parent
local React = require(Packages.React)
local FocusNavigation = require(Packages.FocusNavigation)

local FocusNavigationContext = require(script.Parent.FocusNavigationContext)

local function useDispatchSyntheticEvent()
	local focusNavigationService = React.useContext(FocusNavigationContext)

	local dispatcher = React.useCallback(
		function(eventName: string, target, customEventData)
			if not focusNavigationService then
				if _G.__DEV__ then
					warn("useDispatchSyntheticEvent: No FocusNavigationService available in context")
				end
				return false
			end

			assert(target:IsA("GuiObject"), "Synthetic events must be dispatched on GuiObjects")

			return focusNavigationService:dispatchSyntheticEvent(eventName, target, customEventData)
		end,
		{ focusNavigationService }
	)

	return dispatcher
end

return useDispatchSyntheticEvent