local SQUAD_URL = require(script.Parent.Parent.SQUAD_URL)
local networkingSquadTypes = require(script.Parent.Parent.networkingSquadTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking
	local get = roduxNetworking.GET("GetExperienceInvite", function(callback, p)
		return callback(SQUAD_URL)
			:path("group-up")
			:path("v1")
			:path("get-experience-invite-status")
			:queryArgs({
				membershipEntityId = p.membershipEntityId,
				experienceInviteId = p.experienceInviteId,
			})
	end)

	return get
end