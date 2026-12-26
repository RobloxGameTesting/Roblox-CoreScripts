local Package = script.Parent.Parent

local API_URL = require(Package.API_URL)
local networkingShareLinkTypes = require(Package.networkingShareLinkTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	local post = roduxNetworking.POST("resolve", function(callback, p)
		return callback(API_URL):path("deeplinks"):path("v2"):path("resolve"):body({
			linkId = p.linkId,
			skipFilterCheck = p.skipFilterCheck,
		})
	end)

	return post
end