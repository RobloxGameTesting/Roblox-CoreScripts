-- 4 of 4 functions are the same as in ReactFocusNavigation 2.2.0 (Roblox/focus-navigation, MIT) and take their names from there

local Packages = script.Parent.Parent
local React = require(Packages.React)
local FocusNavigation = require(Packages.FocusNavigation)

local FocusNavigationContext = require(script.Parent.FocusNavigationContext)

local function useEventDispatched(callback)
	local focusNavigationService = React.useContext(FocusNavigationContext)
	local callbackRef = React.useRef(callback)
	callbackRef.current = callback

	React.useEffect(function()
		if focusNavigationService then
			local subscription = focusNavigationService.eventDispatched:subscribe(function(dispatchedEvent)
				if dispatchedEvent then
					callbackRef.current(dispatchedEvent)
				end
			end)

			return function()
				subscription:unsubscribe()
			end
		end

		return nil
	end, { focusNavigationService })
end

return useEventDispatched