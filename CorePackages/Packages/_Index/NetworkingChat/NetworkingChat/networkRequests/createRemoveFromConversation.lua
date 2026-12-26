local Package = script.Parent.Parent
local networkingChatTypes = require(Package.networkingChatTypes)
local CHAT_URL = require(Package.CHAT_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST(
		{ Name = "RemoveFromConversation" },
		function(callback, participantUserId, conversationId)
			return callback(CHAT_URL):path("v2"):path("remove-from-conversation"):body({
				participantUserId = participantUserId,
				conversationId = conversationId,
			}):setStatusIds({ conversationId })
		end
	)
end