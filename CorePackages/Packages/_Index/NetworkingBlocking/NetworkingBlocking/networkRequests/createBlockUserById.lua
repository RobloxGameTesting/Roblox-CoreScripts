local parent = script.Parent.Parent
local ACCOUNT_SETTINGS_URL = require(parent.ACCOUNT_SETTINGS_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST({ Name = "BlockUserById" }, function(callback, p)
		return callback(ACCOUNT_SETTINGS_URL, { currentUserId = p.currentUserId }):path("v1")
			:path("users")
			:id(p.userId)
			:path("block")
			:body({})
	end)
end