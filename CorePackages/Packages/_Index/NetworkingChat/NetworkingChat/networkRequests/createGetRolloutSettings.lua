local Package = script.Parent.Parent
local networkingChatTypes = require(Package.networkingChatTypes)
local CHAT_URL = require(Package.CHAT_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET({ Name = "GetRolloutSettings" }, function(callback, p)
		return callback(CHAT_URL):path("v2"):path("get-rollout-settings"):expandedQueryArgsWithIds("featureNames", p)
	end)
end