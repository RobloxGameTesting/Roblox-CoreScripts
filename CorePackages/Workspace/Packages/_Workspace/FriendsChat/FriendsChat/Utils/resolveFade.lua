local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)

local function resolveFade(p: number, value)
	if type(value) == "number" then
		return p + value * (1 - p)
	elseif value ~= nil then
		return value:map(function(value: number)
			return p + value * (1 - p)
		end)
	end
	return p
end

return resolveFade