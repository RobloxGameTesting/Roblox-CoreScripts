local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

return function()
	return useSelector(function(p)
		return p.Users
	end)
end