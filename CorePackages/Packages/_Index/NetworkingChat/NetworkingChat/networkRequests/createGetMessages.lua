local Package = script.Parent.Parent
local networkingChatTypes = require(Package.networkingChatTypes)
local CHAT_URL = require(Package.CHAT_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET(
		{ Name = "GetMessages" },
		function(callback, conversationId, pageSize, exclusiveStartMessageId)
			return callback(CHAT_URL):path("v2"):path("get-messages"):queryArgs({
				conversationId = conversationId,
				pageSize = pageSize,
				exclusiveStartMessageId = exclusiveStartMessageId,
			}):setStatusIds({ conversationId })
		end
	)
end