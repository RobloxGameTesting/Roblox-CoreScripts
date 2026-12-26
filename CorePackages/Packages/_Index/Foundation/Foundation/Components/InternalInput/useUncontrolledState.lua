local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local function useUncontrolledState(flag: boolean?, callback)
	local state, setState = React.useState(flag or false)
	React.useEffect(function()
		if flag ~= nil then
			setState(flag)
		end
	end, { flag })

	local callback2 = React.useCallback(function(flag2: boolean)
		if flag == nil then
			setState(flag2)
		end
		callback(flag2)
	end, { flag, callback })

	return state, callback2
end

return useUncontrolledState