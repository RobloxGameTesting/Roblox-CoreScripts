local GAMES_URL = require(script.Parent.Parent.GAMES_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET({ Name = "GetExperiencesProductInfo" }, function(callback, p)
		return callback(GAMES_URL)
			:path("v1")
			:path("games")
			:path("games-product-info")
			:expandedQueryArgsWithIds("universeIds", p)
	end)
end