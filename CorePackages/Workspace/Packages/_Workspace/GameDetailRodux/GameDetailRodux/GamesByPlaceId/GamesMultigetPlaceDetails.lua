local GameDetailRodux = script:FindFirstAncestor("GameDetailRodux")
local parent = GameDetailRodux.Parent

local Url = require(parent.Http).Url

return function(callback, placeIds)
	local v = { placeIds = placeIds }

	local queryString = Url:makeQueryString(v)
	local text = string.format("%s/v1/games/multiget-place-details?%s", Url.GAME_URL, queryString)

	return callback(text, "GET")
end