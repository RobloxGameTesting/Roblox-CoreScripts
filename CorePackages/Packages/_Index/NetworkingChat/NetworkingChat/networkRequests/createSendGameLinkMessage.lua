local Package = script.Parent.Parent
local networkingChatTypes = require(Package.networkingChatTypes)
local CHAT_URL = require(Package.CHAT_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST(
		{ Name = "SendGameLinkMessage" },
		function(callback, universeId, conversationId, decorators)
			return callback(CHAT_URL):path("v2"):path("send-game-link-message"):body({
				universeId = universeId,
				conversationId = conversationId,
				decorators = decorators,
			}):setStatusIds({ conversationId })
		end
	)
end