local SHARELINKS_URL = require(script.Parent.Parent.SHARELINKS_URL)
local networkingShareLinkTypes = require(script.Parent.Parent.networkingShareLinkTypes)
local Packages = script:FindFirstAncestor("Packages")
local tutils = require(Packages.tutils)

local HttpService = game:GetService("HttpService")

return function(p)
	local roduxNetworking = p.roduxNetworking

	local post = roduxNetworking.POST(
		{ Name = "get-or-create-link" },
		function(callback, p)
			local copy = tutils.deepCopy(p)
			copy.linkType = nil

			return callback(SHARELINKS_URL):path("v1"):path("get-or-create-link"):body({
				linkType = p.linkType,
				data = if next(copy) ~= nil then HttpService:JSONEncode(copy) else nil,
			})
		end
	)

	if p.useMockedResponse then
		post.Mock.clear()
		post.Mock.reply(function()
			return { responseBody = { linkId = "42685" } }
		end)
	end

	return post
end