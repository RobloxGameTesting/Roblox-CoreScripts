local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local React = require(parent.React)

return function(callback)
	local dispatch = useDispatch()

	return React.useMemo(function()
		return callback(dispatch)
	end, { dispatch, callback })
end