local SQUAD_URL = require(script.Parent.Parent.SQUAD_URL)
local networkingSquadTypes = require(script.Parent.Parent.networkingSquadTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	local post = roduxNetworking.POST("ReinviteToSquad", function(callback, p)
		return callback(SQUAD_URL):path("group-up"):path("v1"):path("reinvite"):body({
			groupUpId = p.squadId,
		})
	end)

	return post
end