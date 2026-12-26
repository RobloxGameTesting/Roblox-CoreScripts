-- 2 of 3 functions are the same as in ReactFocusNavigation 2.2.0 (Roblox/focus-navigation, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent
local React = require(Package.React)
local FocusNavigationUtils = require(Package.FocusNavigationUtils)

local warn = FocusNavigationUtils.mockableWarn

local FocusNavigationContext = require(script.Parent.FocusNavigationContext)

local function useFocusGuiObject()
	local focusNavigationService = React.useContext(FocusNavigationContext)

	return React.useCallback(function(target, silent: boolean?)
		if focusNavigationService then
			focusNavigationService:focusGuiObject(target, not not silent)
		elseif _G.__DEV__ then
			warn(
				[[
Could not capture focus with no FocusNavigationService.

Introduce a ReactFocusNavigation.FocusNavigationProvider above this component in the tree and provide it with a value returned from FocusNavigationService.new(...)]]
			)
		end
	end, { focusNavigationService })
end

return useFocusGuiObject