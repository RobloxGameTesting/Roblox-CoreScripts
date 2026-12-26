local Package = script.Parent.Parent
local networkingChatTypes = require(Package.networkingChatTypes)
local CHAT_URL = require(Package.CHAT_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST({ Name = "MarkAsRead" }, function(callback, conversationId, endMessageId)
		return callback(CHAT_URL):path("v2"):path("mark-as-read"):body({
			conversationId = conversationId,
			endMessageId = endMessageId,
		}):setStatusIds({ conversationId })
	end)
end