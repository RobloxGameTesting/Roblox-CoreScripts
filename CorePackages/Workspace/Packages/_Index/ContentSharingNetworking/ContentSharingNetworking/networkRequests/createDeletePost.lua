local parent = script.Parent.Parent
local API_URL = require(parent.API_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST("DeletePost", function(callback, p)
		return callback(API_URL)
			:path("posts-api")
			:path("v1")
			:path("content-posts")
			:path("delete")
			:id(p.postId)
			:body({})
	end)
end