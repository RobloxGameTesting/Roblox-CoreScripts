local parent = script.Parent.Parent
local API_URL = require(parent.API_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST("BlockUserById", function(callback, p)
		return callback(API_URL, { currentUserId = p.currentUserId }):path("user-blocking-api")
			:path("v1")
			:path("users")
			:id(p.userId)
			:path("block-user")
			:body({})
	end)
end