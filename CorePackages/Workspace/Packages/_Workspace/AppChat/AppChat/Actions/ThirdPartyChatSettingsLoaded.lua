local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(status)
	return { status = status }
end)