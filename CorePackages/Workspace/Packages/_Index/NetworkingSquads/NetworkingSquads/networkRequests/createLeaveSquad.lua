local SQUAD_URL = require(script.Parent.Parent.SQUAD_URL)
local networkingSquadTypes = require(script.Parent.Parent.networkingSquadTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	local post = roduxNetworking.POST("LeaveSquad", function(callback, p)
		return callback(SQUAD_URL):path("group-up"):path("v1"):path("leave"):body({
			groupUpId = p.squadId,
		})
	end)

	if p.useMockedResponse then
		post.Mock.clear()
		post.Mock.reply(function()
			return { responseBody = {} }
		end)
	end

	return post
end