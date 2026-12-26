local RoactUtils = script:FindFirstAncestor("RoactUtils")
local parent = RoactUtils.Parent
local React = require(parent.React)

local useStore = require(script.Parent.useStore)

local function useDispatch()
	local store = useStore()

	local callback = React.useCallback(function(...)
		return store:dispatch(...)
	end, { store })

	return callback
end

return useDispatch