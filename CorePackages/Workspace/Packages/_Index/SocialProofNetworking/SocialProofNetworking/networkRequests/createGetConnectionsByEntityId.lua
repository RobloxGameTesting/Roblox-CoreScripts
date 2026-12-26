local SocialProofNetworking = script:FindFirstAncestor("SocialProofNetworking")
local SOCIAL_PROOF_URL = require(SocialProofNetworking.SOCIAL_PROOF_URL)
local types = require(SocialProofNetworking.types)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST("GetConnectionsByEntityId", function(callback, data)
		local body = callback(SOCIAL_PROOF_URL)
			:path("social-proof-api")
			:path("v1")
			:path("social-proof")
			:path("entity")
			:path("connections")
			:body({
				entityId = data.entityId,
				entityType = data.entityType,
				connectionType = data.connectionType,
				cursor = data.cursor,
			})
		return body
	end)
end