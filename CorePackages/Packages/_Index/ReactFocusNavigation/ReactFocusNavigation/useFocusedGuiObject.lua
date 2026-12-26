-- 3 of 3 functions are the same as in ReactFocusNavigation 2.2.0 (Roblox/focus-navigation, MIT) and take their names from there

local Packages = script.Parent.Parent
local React = require(Packages.React)

local FocusNavigationContext = require(script.Parent.FocusNavigationContext)

local function useCurrentFocus()
	local focusNavigationService = React.useContext(FocusNavigationContext)

	local initialValue = if focusNavigationService then focusNavigationService.focusedGuiObject:getValue() else nil
	local focusedGuiObject, setFocusedGuiObject = React.useState(initialValue)
	React.useEffect(function()
		if focusedGuiObject ~= initialValue then
			setFocusedGuiObject(initialValue)
		end

		if focusNavigationService then
			local subscription = focusNavigationService.focusedGuiObject:subscribe(setFocusedGuiObject)

			return function()
				subscription:unsubscribe()
			end
		end

		return nil
	end, { focusNavigationService })

	return focusedGuiObject
end

return useCurrentFocus