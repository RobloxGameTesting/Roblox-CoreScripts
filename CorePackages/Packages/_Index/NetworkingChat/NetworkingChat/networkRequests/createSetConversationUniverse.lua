local Package = script.Parent.Parent
local networkingChatTypes = require(Package.networkingChatTypes)
local CHAT_URL = require(Package.CHAT_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST({ Name = "SetConversationUniverse" }, function(callback, conversationId, universeId)
		return callback(CHAT_URL):path("v2"):path("set-conversation-universe"):body({
			conversationId = conversationId,
			universeId = universeId,
		}):setStatusIds({ conversationId })
	end)
end