local GAMES_URL = require(script.Parent.Parent.GAMES_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET({ Name = "GetExperiencesDetails" }, function(callback, p)
		return callback(GAMES_URL)
			:path("v1")
			:path("games")
			:expandedQueryArgsWithIds("universeIds", p)
	end)
end