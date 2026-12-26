-- 3 of 3 functions are the same as in ReactFocusNavigation 2.2.0 (Roblox/focus-navigation, MIT) and take their names from there

local Packages = script.Parent.Parent
local React = require(Packages.React)
local FocusNavigation = require(Packages.FocusNavigation)

local FocusNavigationContext = require(script.Parent.FocusNavigationContext)

local function useActiveEventMap()
	local focusNavigationService = React.useContext(FocusNavigationContext)

	local initialValue = if focusNavigationService then focusNavigationService.activeEventMap:getValue() else {}
	local activeEventMap, setActiveEventMap = React.useState(initialValue)
	React.useEffect(function()
		if activeEventMap ~= initialValue then
			setActiveEventMap(initialValue)
		end

		if focusNavigationService then
			local subscription = focusNavigationService.activeEventMap:subscribe(setActiveEventMap)

			return function()
				subscription:unsubscribe()
			end
		end

		return nil
	end, { focusNavigationService })

	return activeEventMap
end

return useActiveEventMap