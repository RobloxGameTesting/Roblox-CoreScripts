local ExpChat = script:FindFirstAncestor("ExpChat")

local GetMessagesStore = require(ExpChat.Stores.GetMessagesStore)

return function(p)
	local messagesStore = GetMessagesStore(false)
	messagesStore.handleLegacyBubbleCreated(p)
end