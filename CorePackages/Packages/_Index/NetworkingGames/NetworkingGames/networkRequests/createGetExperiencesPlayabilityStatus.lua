local GAMES_URL = require(script.Parent.Parent.GAMES_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET({ Name = "GetExperiencesPlayabilityStatus" }, function(callback, p)
		return callback(GAMES_URL)
			:path("v1")
			:path("games")
			:path("multiget-playability-status")
			:expandedQueryArgsWithIds("universeIds", p)
	end)
end