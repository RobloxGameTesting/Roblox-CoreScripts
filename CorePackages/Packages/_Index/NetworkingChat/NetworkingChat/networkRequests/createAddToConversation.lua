local Package = script.Parent.Parent
local networkingChatTypes = require(Package.networkingChatTypes)
local CHAT_URL = require(Package.CHAT_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST({ Name = "AddToConversation" }, function(callback, participantUserIds, conversationId)
		return callback(CHAT_URL):path("v2"):path("add-to-conversation"):body({
			participantUserIds = participantUserIds,
			conversationId = conversationId,
		}):setStatusIds({ conversationId })
	end)
end