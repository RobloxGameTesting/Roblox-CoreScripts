local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpRequest = require(parent.HttpRequest)

local FavoritesUrlBuilder = require(script.Parent.FavoritesUrlBuilder)

local function fetchFavorite(p: string)
	local favoriteUrl = FavoritesUrlBuilder.buildFavoriteUrl(p)

	local config = HttpRequest.config({
		requestFunction = function(p: string, p2: string, p3)
			return HttpRequest.requestFunctions.HttpRbxApi(p, p2, p3)
		end,
	})

	return config(favoriteUrl, "GET")
end

return fetchFavorite