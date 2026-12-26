local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Http = require(parent.Http)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local Url = Http.Url

local urlBuilder = UrlBuilder.new({
	base = Url.GAME_URL,
	path = "v1/games/favorites",
})

local function buildFavoriteUrl(universeId: string)
	return UrlBuilder.new({
		base = Url.GAME_URL,
		path = "v1/games/{universeId}/favorites",
	})({ universeId = universeId })
end

local urlBuilder2 = UrlBuilder.new({
	base = Url.GAME_URL,
	path = "v1/games/favorites/update",
})

local function buildFavoriteUpdateUrl(universeId: string)
	return UrlBuilder.new({
		base = Url.GAME_URL,
		path = "v1/games/{universeId}/favorites",
	})({ universeId = universeId })
end

return {
	buildFavoriteUrl = buildFavoriteUrl,
	buildFavoriteUpdateUrl = buildFavoriteUpdateUrl,
	FAVORITE_URL = urlBuilder,
	FAVORITE_UPDATE_URL = urlBuilder2,
}