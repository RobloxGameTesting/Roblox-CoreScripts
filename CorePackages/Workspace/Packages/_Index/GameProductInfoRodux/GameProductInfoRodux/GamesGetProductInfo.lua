local GameProductInfoRodux = script:FindFirstAncestor("GameProductInfoRodux")
local parent = GameProductInfoRodux.Parent
local Url = require(parent.Http).Url

return function(callback, list)
	assert(type(list) == "table", "GamesGetProductInfo request expects universeIds to be a table")
	assert(#list > 0, "GamesGetProductInfo request expects universeIds count to be greater than 0")
	assert(
		#list <= 100,
		"GamesGetProductInfo request expects universeIds count to not exceed " .. 100
	)

	local text = table.concat(list, ",")
	local text2 = string.format("%sv1/games/games-product-info?universeIds=%s", Url.GAME_URL, text)

	return callback(text2, "GET")
end