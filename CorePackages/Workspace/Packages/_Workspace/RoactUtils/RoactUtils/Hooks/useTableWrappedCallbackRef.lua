local RoactUtils = script:FindFirstAncestor("RoactUtils")
local parent = RoactUtils.Parent

local React = require(parent.React)

local function useTableWrappedCallbackRef(p)
	local ref = React.useRef(nil)

	React.useImperativeHandle(p, function()
		return ref.current
	end)

	return ref
end

return useTableWrappedCallbackRef