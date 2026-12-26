local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local React = require(parent.React)

local function useGetAndSetRef(p)
	local ref = React.useRef(p)
	local callback = React.useCallback(function()
		return ref.current
	end, {})
	local callback2 = React.useCallback(function(current)
		if typeof(current) == "function" then
			ref.current = current(ref.current)
		else
			ref.current = current
		end
	end, {})

	return callback, callback2
end
return useGetAndSetRef