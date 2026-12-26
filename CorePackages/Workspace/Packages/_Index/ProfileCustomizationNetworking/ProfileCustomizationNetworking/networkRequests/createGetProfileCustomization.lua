local parent = script.Parent.Parent
local API_URL = require(parent.API_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST("GetProfileCustomization", function(callback, p)
		local v = {
			profileEntities = { p.profileEntity },
		}

		return callback(API_URL)
			:path("profile-platform-api")
			:path("v1")
			:path("profiles")
			:path("customization")
			:path("get")
			:body(v)
	end)
end