local PlayabilityRodux = script:FindFirstAncestor("PlayabilityRodux")
local parent = PlayabilityRodux.Parent

local Url = require(parent.Http).Url

return function(callback, list)
	assert(type(list) == "table", "GamesMultigetPlayabilityStatus request expects universeId to be a table")

	local text = table.concat(list, ",")
	local text2 = string.format("%s/v1/games/multiget-playability-status?universeIds=%s", Url.GAME_URL, text)

	return callback(text2, "GET")
end