local AppChat = script:FindFirstAncestor("AppChat")

local useAppPolicy = require(AppChat.Hooks.useAppPolicy)
local useIsChatEnabled = require(AppChat.Hooks.useIsChatEnabled)

return function()
	local appPolicy = useAppPolicy(function(p)
		return p.getChatHeaderSearch()
	end)
	local isChatEnabled = useIsChatEnabled()

	return appPolicy and isChatEnabled or false
end