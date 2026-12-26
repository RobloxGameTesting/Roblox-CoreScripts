local Package = script.Parent.Parent
local networkingChatTypes = require(Package.networkingChatTypes)
local CHAT_URL = require(Package.CHAT_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST({ Name = "RenameGroupConversation" }, function(callback, conversationId, newTitle)
		return callback(CHAT_URL):path("v2"):path("rename-group-conversation"):body({
			conversationId = conversationId,
			newTitle = newTitle,
		}):setStatusIds({ conversationId })
	end)
end