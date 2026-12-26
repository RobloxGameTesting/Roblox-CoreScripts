local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local Conversation = require(AppChat.Models.Conversation)
local FFlagAppChatEnableU13ChatOptIn = require(parent.SharedFlags).FFlagAppChatEnableU13ChatOptIn

return function(p): boolean
	if not FFlagAppChatEnableU13ChatOptIn then
		return false
	end
	if not p then
		return false
	end

	return p.userOptedIntoChatMessages == Conversation.UserOptedIntoChatMessagesStatus.NotOptedIn
end