local Package = script.Parent.Parent

local API_URL = require(Package.API_URL)
local networkingShareLinkTypes = require(Package.networkingShareLinkTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	local post = roduxNetworking.POST("get-metadata", function(callback, p)
		return callback(API_URL):path("sharelinks"):path("v1"):path("get-metadata"):body({
			linkType = p.linkType,
			linkId = p.linkId,
		})
	end)

	if p.useMockedResponse then
		post.Mock.clear()
		post.Mock.reply(function()
			return {
				responseBody = { data = '{ "universeId": 123, "placeId": 456 }' },
			}
		end)
	end

	return post
end