local Package = script.Parent.Parent
local networkingChatTypes = require(Package.networkingChatTypes)
local CHAT_URL = require(Package.CHAT_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET({ Name = "GetLatestMessages" }, function(callback, p, pageSize)
		return callback(CHAT_URL):path("v2"):path("multi-get-latest-messages"):queryArgs({
			pageSize = pageSize,
		}):expandedQueryArgsWithIds("conversationIds", p)
	end)
end