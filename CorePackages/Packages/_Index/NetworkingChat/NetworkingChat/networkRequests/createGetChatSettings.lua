local Package = script.Parent.Parent
local networkingChatTypes = require(Package.networkingChatTypes)
local CHAT_URL = require(Package.CHAT_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET({ Name = "GetChatSettings" }, function(callback)
		return callback(CHAT_URL):path("v2"):path("chat-settings")
	end)
end