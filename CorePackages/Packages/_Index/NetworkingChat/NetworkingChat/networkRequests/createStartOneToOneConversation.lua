local Package = script.Parent.Parent
local networkingChatTypes = require(Package.networkingChatTypes)
local CHAT_URL = require(Package.CHAT_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST({ Name = "StartOneToOneConversation" }, function(callback, participantUserId)
		return callback(CHAT_URL):path("v2"):path("start-one-to-one-conversation"):body({
			participantUserId = participantUserId,
		}):setStatusIds({ participantUserId })
	end)
end