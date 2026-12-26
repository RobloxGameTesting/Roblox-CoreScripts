-- 3 of 4 functions are the same as in ReactFocusNavigation 2.2.0 (Roblox/focus-navigation, MIT) and take their names from there; others: the main chunk

local ReactUtils = script:FindFirstAncestor("ReactUtils")

local parent = ReactUtils.Parent
local React = require(parent.React)

local function forwardRefValue(ref, value) -- 2 equivalent calls inferred from this helper
	if type(ref) == "function" then
		ref(value)
	elseif type(ref) == "table" then
		ref.current = value
	end
end

local function useComposedRef(baseRef, innerRef)
	local composedRef = React.useCallback(function(value)
		forwardRefValue(baseRef, value) -- inferred equivalent call

		forwardRefValue(innerRef, value) -- inferred equivalent call
	end, { baseRef, innerRef })

	return composedRef
end

return useComposedRef