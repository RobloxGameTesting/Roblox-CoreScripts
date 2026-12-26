local SHARELINKS_URL = require(script.Parent.Parent.SHARELINKS_URL)
local networkingShareLinkTypes = require(script.Parent.Parent.networkingShareLinkTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	local post = roduxNetworking.POST(
		{ Name = "resolve-link" },
		function(callback, p)
			return callback(SHARELINKS_URL):path("v1"):path("resolve-link"):body({
				linkType = p.linkType,
				linkId = p.linkId,
			})
		end
	)

	if p.useMockedResponse then
		post.Mock.clear()
		post.Mock.reply(function()
			return {
				responseBody = {
					experienceInviteData = {
						instanceId = "ABCDEF",
						inviterId = 46430379,
						placeId = 1818,
						status = "Valid",
						universeId = 13058,
					},
				},
			}
		end)
	end

	return post
end