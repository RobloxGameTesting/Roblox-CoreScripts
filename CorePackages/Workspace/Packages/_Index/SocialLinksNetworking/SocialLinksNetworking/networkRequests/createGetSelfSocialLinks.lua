local parent = script.Parent.Parent
local API_URL = require(parent.API_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET("GetSelfSocialLinks", function(callback, p)
		return callback(API_URL):path("v1"):path("promotion-channels"):queryArgs({
			alwaysReturnUrls = p.alwaysReturnUrls,
			filterLink = p.filterLink,
		})
	end)
end