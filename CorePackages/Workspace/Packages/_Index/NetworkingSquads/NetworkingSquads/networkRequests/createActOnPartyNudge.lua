local SQUAD_URL = require(script.Parent.Parent.SQUAD_URL)
local networkingSquadTypes = require(script.Parent.Parent.networkingSquadTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	local post = roduxNetworking.POST("ActOnPartyNudge", function(callback, data)
		return callback(SQUAD_URL):path("group-up"):path("v1"):path("act-on-party-nudge"):body({
			action = data.action,
			nudgeId = data.nudgeId,
			squadId = data.squadId,
			leaveExisting = data.leaveExisting,
			partyAttemptId = data.partyAttemptId,
			squadLocation = data.squadLocation,
			parentChannelId = data.parentChannelId,
			universeId = if game.GameId > 0 then game.GameId else nil,
			placeId = if game.PlaceId > 0 then game.PlaceId else nil,
			gameInstanceId = if game.JobId ~= "" then game.JobId else nil,
		})
	end)

	return post
end