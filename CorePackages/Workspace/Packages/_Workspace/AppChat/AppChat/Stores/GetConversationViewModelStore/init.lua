local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Signals = require(parent.Signals)

local GetConversationStore = require(AppChat.Stores.GetConversationStore)
local GetConversationMessageStore = require(AppChat.Stores.GetConversationMessageStore)
local GetConversationMessageListStore = require(AppChat.Stores.GetConversationMessageListStore)
local createConversationViewModelStore = require(script.createConversationViewModelStore)

return Signals.createComputed(function()
	local conversationStore = GetConversationStore(false)
	local conversationMessageStore = GetConversationMessageStore(false)
	local conversationMessageListStore = GetConversationMessageListStore(false)
	return createConversationViewModelStore(conversationStore, conversationMessageStore, conversationMessageListStore)
end)