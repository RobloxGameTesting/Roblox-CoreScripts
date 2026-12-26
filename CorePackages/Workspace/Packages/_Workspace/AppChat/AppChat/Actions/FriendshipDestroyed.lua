local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator("AppChat." .. script.Name, function(p)
	return p
end)