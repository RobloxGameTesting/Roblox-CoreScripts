local parent = script.Parent.Parent
local API_URL = require(parent.API_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET("GetBlockedUsers", function(callback, data)
		return callback(API_URL, {
			currentUserId = data and data.currentUserId or nil,
		}):path("user-blocking-api")
			:path("v1")
			:path("users")
			:path("get-blocked-users")
			:queryArgs({
				cursor = data and data.cursor or nil,
				count = data and data.count or nil,
			})
	end)
end