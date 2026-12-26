local Package = script.Parent.Parent
local parent = Package.Parent

local API_URL = require(Package.API_URL)
local networkingShareLinkTypes = require(Package.networkingShareLinkTypes)
local tutils = require(parent.tutils)

local HttpService = game:GetService("HttpService")

return function(p)
	local roduxNetworking = p.roduxNetworking

	local post = roduxNetworking.POST("get-or-create-link", function(callback, p)
		local copy = tutils.deepCopy(p)
		copy.linkType = nil

		return callback(API_URL):path("sharelinks"):path("v1"):path("get-or-create-link"):body({
			linkType = p.linkType,
			data = if next(copy) ~= nil then HttpService:JSONEncode(copy) else nil,
		})
	end)

	if p.useMockedResponse then
		post.Mock.clear()
		post.Mock.reply(function()
			return { responseBody = { linkId = "42685" } }
		end)
	end

	return post
end