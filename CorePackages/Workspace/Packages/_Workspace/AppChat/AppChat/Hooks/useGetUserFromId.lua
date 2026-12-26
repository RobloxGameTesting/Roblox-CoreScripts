local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

return function(key: string?)
	return useSelector(function(p)
		return if key then p.Users[key] else nil
	end)
end