local Package = script.Parent.Parent
local networkingChatTypes = require(Package.networkingChatTypes)
local CHAT_URL = require(Package.CHAT_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST({ Name = "StartGroupConversation" }, function(callback, p, title)
		return callback(CHAT_URL):path("v2"):path("start-group-conversation"):body({
			participantUserIds = p,
			title = title,
		}):setStatusIds(p)
	end)
end