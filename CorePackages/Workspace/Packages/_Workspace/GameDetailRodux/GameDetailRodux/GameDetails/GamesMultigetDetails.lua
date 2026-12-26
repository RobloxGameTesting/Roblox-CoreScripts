local GameDetailRodux = script:FindFirstAncestor("GameDetailRodux")
local parent = GameDetailRodux.Parent

local Url = require(parent.Http).Url

return function(callback, list)
	assert(type(list) == "table", "GamesMultigetDetails request expects universeIds to be a table")

	if #list == 0 or #list > 100 then
		error("GamesMultigetDetails request expects universeIds count between 1-100")
	end

	local text = table.concat(list, ",")
	local text2 = string.format("%sv1/games?universeIds=%s", Url.GAME_URL, text)

	return callback(text2, "GET")
end