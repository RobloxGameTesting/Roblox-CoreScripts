local parent = script.Parent.Parent
local API_URL = require(parent.API_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST("SetUserProfileSettings", function(callback, p)
		return callback(API_URL)
			:path("user-profile-api")
			:path("v1")
			:path("user")
			:path("profiles")
			:path("settings")
			:body({
				userProfileSettings = { isInExperienceNameEnabled = p.isInExperienceNameEnabled },
			})
	end)
end