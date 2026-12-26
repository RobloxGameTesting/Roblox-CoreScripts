local ExpChat = script:FindFirstAncestor("ExpChat")
local isUserChatEnabled = require(ExpChat.isUserChatEnabled)

return function(kind: string)
	return isUserChatEnabled(kind) or kind == "NoOne"
end