local ReactUtils = script:FindFirstAncestor("ReactUtils")

local React = require(ReactUtils.Parent.React)
local useRefToState = require(ReactUtils.useRefToState)

local function useEventCallback(callback)
	local refToState = useRefToState(callback)
	return React.useCallback(function(...)
		return refToState.current(...)
	end, {})
end

return useEventCallback