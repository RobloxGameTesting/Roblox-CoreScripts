local GAMES_URL = require(script.Parent.Parent.GAMES_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET(
		{ Name = "GetExperienceMedia" },
		function(callback, p)
			return callback(GAMES_URL):path("v2"):path("games"):id(p):path("media")
		end
	)
end