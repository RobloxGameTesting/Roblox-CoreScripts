local Package = script.Parent.Parent
local networkingChatTypes = require(Package.networkingChatTypes)
local CHAT_URL = require(Package.CHAT_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST({ Name = "MarkAsSeen" }, function(callback, p)
		return callback(CHAT_URL):path("v2"):path("mark-as-seen"):body({
			conversationsToMarkSeen = p,
		}):setStatusIds(p)
	end)
end