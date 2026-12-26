local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpRequest = require(parent.HttpRequest)
local HttpService = game:GetService("HttpService")
local FavoritesUrlBuilder = require(script.Parent.FavoritesUrlBuilder)

local function requestUpdateFavorite(p: string, isFavorited: boolean)
	local favoriteUpdateUrl = FavoritesUrlBuilder.buildFavoriteUpdateUrl(p)

	local postBody = HttpService:JSONEncode({ isFavorited = isFavorited })

	local config = HttpRequest.config({
		requestFunction = function(p: string, p2: string, p3)
			return HttpRequest.requestFunctions.HttpRbxApi(p, p2, p3)
		end,
	})

	return config(favoriteUpdateUrl, "POST", { postBody = postBody })
end

return requestUpdateFavorite