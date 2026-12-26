-- 3 of 3 functions are the same as in ReactFocusNavigation 2.2.0 (Roblox/focus-navigation, MIT) and take their names from there

local Packages = script.Parent.Parent
local React = require(Packages.React)

local function useEventLifecycleRef(bind, unbind)
	local previousValue = React.useRef(nil)
	local ref = React.useCallback(function(value)
		if previousValue.current and unbind then
			unbind(previousValue.current)
		end
		if value then
			bind(value)
		end
		previousValue.current = value
	end, { bind, unbind })

	return ref
end

return useEventLifecycleRef