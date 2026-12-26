local Package = script.Parent.Parent
local networkingChatTypes = require(Package.networkingChatTypes)
local CHAT_URL = require(Package.CHAT_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST({ Name = "SendMessage" }, function(callback, message, conversationId, decorators)
		return callback(CHAT_URL):path("v2"):path("send-message"):body({
			message = message,
			conversationId = conversationId,
			decorators = decorators,
		}):setStatusIds({ conversationId })
	end)
end