local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local RealtimeDelivery = require(parent.RealtimeDelivery)

local Constants = require(script.Parent.Constants)
local PlatformChatConversationTypes = require(script.Parent.PlatformChatConversationTypes)

local function useRealtimePlatformChatConversation(callback, p)
	RealtimeDelivery.useRealtimeNamespace(Constants.PlatformChatConversation.Namespace, callback, p)
end

return useRealtimePlatformChatConversation