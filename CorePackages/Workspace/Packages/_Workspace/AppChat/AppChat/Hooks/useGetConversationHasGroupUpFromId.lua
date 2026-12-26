local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local getDeepValue = require(AppChat.Utils.getDeepValue)

return function(p: string)
	return useSelector(function(p2)
		return getDeepValue(p2, `ChatAppReducer.Conversations.{p}.hasGroupUp`)
	end)
end