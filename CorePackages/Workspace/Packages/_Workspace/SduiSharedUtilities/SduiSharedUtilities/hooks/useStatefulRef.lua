local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent
local React = require(parent.React)

local function useStatefulRef(callback)
	local state, setState = React.useState(nil)
	local callback2 = React.useCallback(function(current)
		if typeof(callback) == "function" then
			callback(current)
		elseif typeof(callback) == "table" then
			callback.current = current
		end
		setState(current)
	end, { callback })
	return state, callback2
end
return useStatefulRef