local ExpChat = script:FindFirstAncestor("ExpChat")

local GetMessagesStore = require(ExpChat.Stores.GetMessagesStore)

return function(a: string, b: string)
	local messagesStore = GetMessagesStore(false)
	messagesStore.handleLegacyBubbleTextUpdated(a, b)
end