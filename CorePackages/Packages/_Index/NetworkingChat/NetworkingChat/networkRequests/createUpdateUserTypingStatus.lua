local Package = script.Parent.Parent
local networkingChatTypes = require(Package.networkingChatTypes)
local CHAT_URL = require(Package.CHAT_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST({ Name = "UpdateUserTypingStatus" }, function(callback, conversationId, isTyping)
		return callback(CHAT_URL):path("v2"):path("update-user-typing-status"):body({
			conversationId = conversationId,
			isTyping = isTyping,
		}):setStatusIds({ conversationId })
	end)
end