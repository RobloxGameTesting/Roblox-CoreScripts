local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local React = require(parent.React)

local useStore = require(MomentsCommon.Hooks.useStore)

local function useDispatch()
	local store = useStore()

	local callback = React.useCallback(function(...)
		return store:dispatch(...)
	end, { store })

	return callback
end

return useDispatch