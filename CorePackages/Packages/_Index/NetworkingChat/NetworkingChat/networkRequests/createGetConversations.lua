local Package = script.Parent.Parent
local networkingChatTypes = require(Package.networkingChatTypes)
local CHAT_URL = require(Package.CHAT_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET({ Name = "GetConversations" }, function(callback, p)
		return callback(CHAT_URL):path("v2"):path("get-conversations"):expandedQueryArgsWithIds("conversationIds", p)
	end)
end